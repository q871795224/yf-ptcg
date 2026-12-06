extends "res://tests/standard_a_theme_check.gd"

const Catalog = preload("res://LaunchCatalog.gd")
const SPREAD := "水流分裂"

func run() -> void:
	var args := OS.get_cmdline_user_args()
	check(args.size() == 2, "pass schedule and result paths")
	var schedule: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	if schedule.get("require_rust_kernel", false):
		check(ClassDB.class_exists("PtcgV21Planner") and RuleValidator.attack_energy_bridge != null
			and DamageCalculator.damage_bridge != null and ClassDB.class_exists("PtcgSearchState"),
			"load the required Rust kernel")
	spec = Catalog.battle_spec()
	if schedule.has("jobs"):
		run_jobs(schedule, args[1])
		return
	var rows := []
	var size := int(schedule.seeds_per_phase)
	for phase in ["development", "holdout"]:
		var base := int(schedule.seed) + (0 if phase == "development" else size)
		for candidate: String in schedule.candidates:
			for opponent: String in schedule.opponents:
				for seed_value in range(base, base + size):
					for side in 2:
						var own: Dictionary = schedule.candidates[candidate]
						var other: Dictionary = schedule.opponents[opponent]
						var decks := [own, other] if side == 0 else [other, own]
						var row := play(decks, side, seed_value, schedule.lead)
						row.merge({"candidate": candidate, "opponent": opponent, "side": side,
							"seed": seed_value, "phase": phase})
						rows.append(row)
						if failed: return
			print("MILOTIC_PILOT ",phase," ",candidate," games=",rows.size())
			await process_frame
	finish(rows, args[1])

func run_jobs(schedule: Dictionary, output_path: String) -> void:
	var rows := []
	for job: Dictionary in schedule.jobs:
		var own: Dictionary = schedule.decks[job.candidate]
		var other: Dictionary = schedule.decks[job.opponent]
		var side := int(job.candidate_side)
		var decks := [own, other] if side == 0 else [other, own]
		print("LEAGUE_JOB ", int(job.id), " ", job.candidate, " ", job.opponent, " seed=", int(job.seed), " side=", side)
		var trace_replay: bool = job.get("trace_replay", false)
		var started := Time.get_ticks_usec()
		var row := play(decks, side, int(job.seed), schedule.lead,
			bool(schedule.get("track_lead", false)), schedule.get("tracked_cores", []),
			bool(schedule.get("track_card_usage", false)), job.get("ai_versions", [1, 1]), trace_replay)
		if trace_replay:
			row["game_time_usec"] = Time.get_ticks_usec() - started
			row["rust_planner_loaded"] = ClassDB.class_exists("PtcgV21Planner")
		if failed: return
		row["id"] = int(job.id)
		rows.append(row)
	finish(rows, output_path)

func finish(rows: Array, path: String) -> void:
	var output := FileAccess.open(path, FileAccess.WRITE)
	check(output != null, "open result file")
	output.store_string(JSON.stringify({"godot": Engine.get_version_info().string, "matches": rows}) + "\n")
	print("MILOTIC_PILOT_PASS games=", rows.size(), " checks=", checked)
	quit(0)

func play(decks: Array, side: int, seed_value: int, lead_uid: String, track_lead := false,
		tracked_cores: Array = [], track_card_usage := false, ai_versions: Array = [1, 1], trace_replay := false) -> Dictionary:
	var game := Match.new(spec, false, decks[0],
		{"deck": decks[0], "opponent": decks[1], "seed": seed_value, "actions": []})
	game.ai_versions = [int(ai_versions[0]), int(ai_versions[1])]
	check(game.restored, "valid decks start")
	opening(game)
	var state := game.gsm.game_state
	var seen := [{}, {}]
	var used := [{}, {}]
	if track_card_usage:
		record_card_zones(state, seen, used)
	for player_index in 2:
		var player: PlayerState = state.players[player_index]
		for card: CardInstance in player.hand.duplicate():
			if not card.is_basic_pokemon(): continue
			if player.active_pokemon == null: check(game.act("lead", player_index, card), "choose lead")
			elif player.bench.size() < 3: check(game.act("reserve", player_index, card), "set up bench")
	check(game.act("ready", 0), "opening completed")
	if track_card_usage:
		record_card_zones(state, seen, used)

	var result := {"first_evolved_turn": null, "first_spread_turn": null, "spread_uses": 0,
		"bench_damage": 0, "bench_knockouts": 0, "bench_prizes": 0}
	var bench_before: Dictionary = {}
	var first_core_attacks := [{}, {}]
	var declared_attacks := [{}, {}]
	var track_attacks := track_lead or not tracked_cores.is_empty()
	var attack_turn := -1
	var decision_time := [0, 0]
	var decision_count := [0, 0]
	for tick in 2500:
		if state.is_game_over(): break
		var pending := game.gsm.get_pending_decision_snapshot()
		var actor: int = game.interaction.chooser() if game.interaction != null \
			else pending.get("owner_player_index", state.current_player_index)
		var started := Time.get_ticks_usec()
		var action := game.opponent_action(actor)
		decision_time[actor] += Time.get_ticks_usec() - started
		decision_count[actor] += 1
		check(not action.is_empty(), "AI supplies an action at turn %d" % state.turn_number)
		var turn := state.turn_number
		var log_start := game.gsm.action_log.size()
		if track_attacks and turn != attack_turn:
			declared_attacks = [{}, {}]
			attack_turn = turn
		if track_attacks and action.kind in ["attack", "granted_attack"]:
			var attacker: PokemonSlot = state.players[actor].active_pokemon
			var uid := attacker.get_card_data().get_uid()
			declared_attacks[actor] = {}
			if action.kind == "attack" and ((track_lead and uid == lead_uid) or uid in tracked_cores):
				declared_attacks[actor] = {"uid": uid, "name": attacker.get_card_data().attacks[action.index].name}
			elif action.kind == "granted_attack" and uid in tracked_cores:
				var granted := game.gsm.effect_processor.get_granted_attacks(attacker, state)
				declared_attacks[actor] = {"uid": uid, "name": granted[action.index].name}
		if not track_attacks and actor == side and action.kind == "attack":
			var active: PokemonSlot = state.players[side].active_pokemon
			if active.get_card_data().get_uid() == lead_uid \
					and active.get_card_data().attacks[action.index].name == SPREAD:
				bench_before.clear()
				for target: PokemonSlot in state.players[1 - side].bench:
					bench_before[target.get_instance_id()] = {
						"damage": target.damage_counters,
						"hp": game.gsm.effect_processor.get_effective_max_hp(target, state),
						"name": target.get_pokemon_name()}
		check(apply_action(game, actor, action), "AI action accepted: %s at turn %d" % [action.kind, turn])
		check(game.gsm.count_player_total_cards(0) == 60 and game.gsm.count_player_total_cards(1) == 60,
			"both decks conserve cards")
		if track_card_usage:
			record_card_zones(state, seen, used)
			for entry: GameAction in game.gsm.action_log.slice(log_start):
				var trainer: String = entry.data.get("presentation_trainer", "")
				if not trainer.is_empty():
					used[entry.player_index][trainer] = true
		if track_attacks:
			for entry: GameAction in game.gsm.action_log.slice(log_start):
				if entry.action_type != GameAction.ActionType.ATTACK: continue
				var attacker := entry.player_index
				var declared: Dictionary = declared_attacks[attacker]
				if not declared.is_empty() and entry.data.attack_name == declared.name:
					if not first_core_attacks[attacker].has(declared.uid):
						first_core_attacks[attacker][declared.uid] = turn
				declared_attacks[attacker] = {}
			continue
		if result.first_evolved_turn == null:
			for slot: PokemonSlot in state.players[side].get_all_pokemon():
				if slot.get_card_data().get_uid() == lead_uid: result.first_evolved_turn = turn
		for entry: GameAction in game.gsm.action_log.slice(log_start):
			if entry.action_type != GameAction.ActionType.ATTACK or entry.player_index != side \
					or entry.data.attack_name != SPREAD: continue
			if result.first_spread_turn == null: result.first_spread_turn = turn
			result.spread_uses += 1
			var counters: Dictionary = entry.data.presentation_counters
			var knockout_names := []
			for instance_id: int in bench_before:
				var before: Dictionary = bench_before[instance_id]
				var after := int(counters.get(instance_id, before.damage))
				if after <= before.damage: continue
				result.bench_damage += after - before.damage
				if after >= before.hp: knockout_names.append(before.name)
			for logged: GameAction in game.gsm.action_log.slice(log_start):
				if logged.action_type == GameAction.ActionType.KNOCKOUT and logged.player_index == 1 - side \
						and logged.data.pokemon_name in knockout_names:
					knockout_names.erase(logged.data.pokemon_name)
					result.bench_knockouts += 1
					result.bench_prizes += int(logged.data.prize_count)
			bench_before.clear()
	check(state.is_game_over(), "match terminates")
	result.merge({"winner": state.winner_index, "turns": state.turn_number, "redraws": game.redraws[side]})
	if track_lead:
		result["first_lead_attack"] = [first_core_attacks[0].get(lead_uid), first_core_attacks[1].get(lead_uid)]
	if not tracked_cores.is_empty():
		result["first_core_attacks"] = first_core_attacks
	if 2 in game.ai_versions:
		result["decision_time_usec"] = decision_time
		result["decision_count"] = decision_count
	if track_card_usage:
		result["card_usage"] = [
			{"seen_in_hand": seen[0].keys(), "used": used[0].keys()},
			{"seen_in_hand": seen[1].keys(), "used": used[1].keys()},
		]
	if trace_replay:
		result["replay_sha256"] = JSON.stringify(game.journal).sha256_text()
		result["ending"] = Match.result(state)
		result["rng_events"] = game.gsm.random_event_port.event_cursor()
	game.dispose()
	return result

func record_card_zones(state: GameState, seen: Array, used: Array) -> void:
	for side in 2:
		var player: PlayerState = state.players[side]
		for card: CardInstance in player.hand:
			seen[side][card.card_data.get_uid()] = true
		for slot: PokemonSlot in player.get_all_pokemon():
			for card: CardInstance in slot.pokemon_stack:
				used[side][card.card_data.get_uid()] = true
			for card: CardInstance in slot.attached_energy:
				used[side][card.card_data.get_uid()] = true
			for card: CardInstance in slot.attached_tools:
				used[side][card.card_data.get_uid()] = true
	if state.stadium_card != null:
		used[state.stadium_owner_index][state.stadium_card.card_data.get_uid()] = true

func apply_action(game: Match, side: int, a: Dictionary) -> bool:
	if game.ai_versions[side] == 2:
		return game.apply_ai_action(side, a)
	match a.kind:
		"bench", "evolve", "trainer": return game.act(a.kind, side, a.card, a.get("slot"), a.get("choices", []))
		"energy": return game.act("attach", side, a.card, a.slot)
		"declare": return game.act("declare_" + a.action, side, a.get("card", a.get("index", 0)), a.get("slot"))
		"effect_choice": return game.act("effect_choice", side, a.token, null, a.choices)
		"attack": return game.act("declare_attack", side, a.index)
		"granted_attack": return game.act("declare_granted_attack", side, a.index)
		"prize": return game.act("prize", side, a.index)
		"replace": return game.act("promote", side, 0, a.slot)
		"retreat": return game.act("retreat", side, 0, a.slot, a.choices)
		"end": return game.act("end", side)
	return false
