extends SceneTree

const Practice = preload("res://Match.gd")
const Catalog = preload("res://LaunchCatalog.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2:
		push_error("Expected a deck archive and a report path")
		quit(1)
		return
	var input: Variant = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	if input is not Dictionary or input.get("decks") is not Dictionary or not input.decks.has("field/shenzhen-1"):
		push_error("Deck archive must include field/shenzhen-1")
		quit(1)
		return
	var roster: Dictionary = input.decks
	var spec := Catalog.battle_spec()
	var reference: Dictionary = roster["field/shenzhen-1"]
	var failures: Array = []
	var commands := 0
	var games := 0
	for name: String in roster:
		for side in 2:
			var decks := [roster[name], reference] if side == 0 else [reference, roster[name]]
			for seed_value in [3, 21]:
				var fight := Practice.new(spec, false, decks[0],
					{"deck":decks[0],"opponent":decks[1],"seed":seed_value})
				var issue := ""
				if not fight.restored: issue = "Godot opening rejected"
				elif not fight.start_native(): issue = fight.native_error
				else: issue = simulate(fight)
				if not issue.is_empty():
					failures.append({"deck":name,"side":side,"seed":seed_value,"error":issue,"actions":fight.journal.duplicate(true)})
					printerr(name, " side=", side, " seed=", seed_value, " ", issue)
				commands += fight.journal.size()
				games += 1
				fight.dispose()
		if games % 40 == 0: print("games=", games, " failures=", failures.size())
	var report := FileAccess.open(args[1], FileAccess.WRITE)
	if report == null:
		push_error("Could not open report path: " + args[1])
		quit(1)
		return
	report.store_string(JSON.stringify({"games":games,"commands":commands,"failures":failures}, "  "))
	report.close()
	print("NATIVE_LIVE_GX games=", games, " commands=", commands, " failures=", failures.size())
	quit(0 if failures.is_empty() else 1)

func simulate(fight: Practice) -> String:
	for i in 800:
		var state := fight.gsm.game_state
		if state.is_game_over(): return ""
		var pending := fight.gsm.get_pending_decision_snapshot()
		var actor := int(pending.get("owner_player_index", state.current_player_index))
		var accepted := false
		if pending.get("kind") == "choose_starting_player":
			accepted = fight.act("first", actor, actor == 0)
		elif pending.get("kind") == "mulligan_extra_draw":
			accepted = fight.act("bonus", actor, pending.mulligan_count)
		elif state.turn_number == 0:
			accepted = setup(fight)
		else:
			if fight.interaction != null: actor = fight.interaction.chooser()
			var action := fight.opponent_action_v1(actor)
			accepted = fight.apply_ai_action(actor, action)
			if not accepted:
				var choice: String = fight.interaction.current_step().id if fight.interaction != null else ""
				return "turn %s %s %s: %s / %s" % [state.turn_number, action.get("kind"), choice, fight.native_error, fight.native.error]
		if not accepted:
			return "%s: %s / %s" % [str(pending), fight.native_error, fight.native.error]
	return "limit reached"

func setup(fight: Practice) -> bool:
	for side in 2:
		var player := fight.gsm.game_state.players[side]
		if player.active_pokemon == null:
			for card: CardInstance in player.hand:
				if card.is_basic_pokemon(): return fight.act("lead", side, card)
	return fight.act("ready", 0)
