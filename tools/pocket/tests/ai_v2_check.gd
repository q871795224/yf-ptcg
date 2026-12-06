extends "res://tests/standard_a_theme_check.gd"

const Catalog = preload("res://LaunchCatalog.gd")
const Planner = preload("res://BattleAiV2.gd")

func run() -> void:
	spec = Catalog.battle_spec()
	var game := Match.new(spec, true)
	var state := game.gsm.game_state
	game.gsm.register_a_effects(spec)
	var player := state.players[0]
	var enemy := state.players[1]
	player.active_pokemon = game.make_slot(data("CSM1bC_034"), 0)
	player.active_pokemon.attached_energy.append(CardInstance.create(data("CSM1DC_GRA"), 0))
	var attacker := game.make_slot(data("CSM1bC_040"), 0)
	attacker.attached_energy.append(CardInstance.create(data("CSM1DC_GRA"), 0))
	player.bench.assign([attacker])
	player.hand.assign([CardInstance.create(data("CSM1DC_257"), 0)])
	player.set_prizes(player.prizes.slice(0, 2))
	enemy.active_pokemon = game.make_slot(data("CSM1DC_121"), 1)
	enemy.active_pokemon.damage_counters = 70
	game.gsm.gx_used[0] = true

	var legacy := game.opponent_action(0)
	check(legacy.kind == "attack", "V1 attacks from the current active slot")
	var journal_size := game.journal.size()
	var rng_cursor: int = game.gsm.random_event_port.event_cursor()
	var discarded := game.make_slot(data("CSM1DC_121"), 0)
	state.shared_turn_flags["test_numeric_keys"] = {42: [attacker, attacker.get_top_card(), discarded]}
	attacker.effects.append({"linked_slot": attacker, "targets": [attacker.get_top_card()]})
	var planner := Planner.new(game, 0)
	if ClassDB.class_exists("PtcgSearchState"):
		planner.prepare_native_state_copy()
		check(planner.native_state_copy != null, "search state uses Rust when staged")
	planner.unseen_own_cards.resize(player.deck.size() + player.prizes.size())
	var sampled := data("CSM1DC_WAT")
	planner.unseen_own_cards.fill(sampled)
	var peek := planner.fork(game)
	var copied_state: GameState = peek.gsm.game_state
	var linked: Array = copied_state.shared_turn_flags["test_numeric_keys"][42]
	var bench := copied_state.players[0].bench[0]
	check(bench != attacker and linked == [bench, bench.get_top_card(), null], "search remaps nested flags with numeric keys to cloned objects")
	check(bench.effects[0].linked_slot == bench and bench.effects[0].targets == [bench.get_top_card()],
		"search effects refer to the cloned board")
	check(copied_state.players[0].prize_layout[0] == copied_state.players[0].prizes[0],
		"search keeps prize references aligned")
	check(copied_state.players[0].deck[0].card_data == sampled and copied_state.players[0].prizes[0].card_data == sampled,
		"search uses the acting player's sampled unseen cards")
	check(player.deck[0].card_data != sampled and player.prizes[0].card_data != sampled,
		"search sampling leaves live cards untouched")
	check(copied_state.shared_turn_flags["_draw_effect_processor"] == peek.gsm.effect_processor,
		"search flags use the cloned match effect processor")
	check(copied_state.players[1].hand[0].card_data.card_type == "Unknown", "opponent hand is masked")
	check(copied_state.players[1].deck[0].card_data.card_type == "Unknown", "opponent draw order is masked")
	bench.effects.clear()
	check(not attacker.effects.is_empty(), "editing the search branch does not mutate live effects")
	copied_state.shared_turn_flags.erase("test_numeric_keys")
	attacker.effects.clear()
	state.shared_turn_flags.erase("test_numeric_keys")
	peek.dispose()
	game.ai_versions[0] = 2
	var planned := game.opponent_action(0)
	check(planned.kind == "trainer_target" and planned.slot == attacker, "V2 chooses switching to reach a winning attack")
	check(player.active_pokemon.get_card_data().get_uid() == "CSM1bC_034" and player.hand.size() == 1,
		"search leaves the real active slot and hand intact")
	check(game.journal.size() == journal_size and game.gsm.random_event_port.event_cursor() == rng_cursor,
		"search leaves the real journal and randomness intact")
	enemy.hand[0].card_data = data("CSM1DC_251")
	enemy.deck.reverse()
	check(game.opponent_action(0) == planned, "unrevealed opponent cards and draw order do not change the decision")
	check(game.apply_ai_action(0, planned), "V2 switch is legal on the real match")
	var attack := game.opponent_action(0)
	check(attack.kind == "attack" and game.apply_ai_action(0, attack), "V2 executes its attack")
	var remaining_prizes := player.prizes.size()
	var prize_prompt: Dictionary = game.gsm.get_pending_decision_snapshot()
	check(prize_prompt.get("kind") == "take_prize" and prize_prompt.get("count") == 2,
		"knocking out a GX made from the shared CardData awards two prizes")
	for _index in 2:
		check(game.apply_ai_action(0, game.opponent_action(0)), "V2 collects one of the winning prizes")
	check(remaining_prizes == 2 and player.prizes.is_empty(), "exactly two prize cards were collected")
	check(state.winner_index == 0, "the switch and attack win the game")
	game.dispose()
	target_damage_chooses_knockout()
	bench_reserves_room_for_better_plays()
	if failed:
		quit(1)
		return
	print("AI_V2_CHECK_PASS checks=", checked)
	quit(0)

func target_damage_chooses_knockout() -> void:
	var game := Match.new(spec, true)
	game.gsm.register_a_effects(spec)
	var state := game.gsm.game_state
	var player := state.players[0]
	var enemy := state.players[1]
	player.active_pokemon = game.make_slot(data("CSM1DC_200"), 0)
	player.active_pokemon.attached_energy.append(CardInstance.create(data("CSM1DC_GRA"), 0))
	enemy.active_pokemon = game.make_slot(data("CSM1DC_121"), 1)
	enemy.active_pokemon.damage_counters = enemy.active_pokemon.get_max_hp() - 20
	var healthy := game.make_slot(data("CSM1bC_040"), 1)
	enemy.bench.assign([healthy])

	var planner := Planner.new(game, 0)
	var root := planner.fork(game)
	var branch := planner.successor(root, 0, {"kind": "attack", "index": 0})
	check(branch.gsm.game_state.players[1].active_pokemon.get_pokemon_name() == healthy.get_pokemon_name(),
		"V2 search resolves targeted damage against the available knockout")
	branch.dispose()
	root.dispose()
	check(game.act("declare_attack", 0, 0), "target damage requests a target")
	check(game.opponent_action(0).get("choices") == [1], "V1 retains its original target preference")
	game.ai_versions[0] = 2
	var action := game.opponent_action(0)
	check(action.get("choices") == [0], "V2 targets the opponent in knockout range")
	check(game.apply_ai_action(0, action), "V2 commits the targeted attack")
	check(game.gsm.get_pending_decision_snapshot().get("count") == 2, "the targeted knockout awards two prizes")
	game.dispose()

func bench_reserves_room_for_better_plays() -> void:
	var game := Match.new(spec, true)
	game.gsm.register_a_effects(spec)
	var player := game.gsm.game_state.players[0]
	for _index in 3:
		player.bench.append(game.make_slot(data("CSM1aC_082"), 0))
	var basic := CardInstance.create(data("CSM1DC_176"), 0)
	player.hand.assign([basic])
	game.ai_versions[0] = 2
	check(game.can_bench(0, basic), "the low-impact Basic is legal in the last slot")
	check(game.opponent_action(0).get("kind") != "bench", "V2 keeps the last slot open when the Basic adds little")
	var attacker := CardInstance.create(data("CSM1aC_093"), 0)
	player.hand.append(attacker)
	var plan := game.opponent_action(0)
	check(plan.get("kind") == "bench" and plan.get("card") == attacker,
		"V2 spends the last slot on a stronger option")
	check(game.apply_ai_action(0, plan) and player.bench.size() == 5,
		"the bench valuation does not change the legal capacity")
	game.dispose()

func data(uid: String) -> CardData:
	for row in spec.cards:
		if row.set_code + "_" + row.card_index == uid:
			return CardData.from_dict(row)
	return null
