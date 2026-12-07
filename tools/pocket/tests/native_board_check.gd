extends SceneTree

const Board = preload("res://Board.gd")
const Catalog = preload("res://LaunchCatalog.gd")
const Starters = preload("res://AdventureStarters.gd")
const Route = preload("res://AdventureRoute.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if not await check_mulligan(1, [9, 7]): return
	if not await check_mulligan(8, [7, 8]): return
	if not await check_mulligan(19, [7, 7]): return
	if not await play_case({"seed": 21}): return
	var own := Starters.deck(0, Starters.PARTNERS[0])
	if not await play_case({"seed": 21, "deck": counts_by_uid(own),
			"opponent": counts_by_uid(Route.gx_decks[0].cards)}): return
	quit()

func check_mulligan(seed: int, expected_hands: Array) -> bool:
	var deck := {"CSM1DC_004": 4, "CSM1DC_FIR": 56}
	var opening := {"seed": seed, "deck": deck, "opponent": deck}
	var board := Board.new()
	board.testing = true
	board.resume_data = opening
	root.add_child(board)
	board.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var start := board.game.gsm.get_pending_decision_snapshot()
	board.coin_revealed = true
	board.choose_first(int(start.owner_player_index), int(start.owner_player_index) == 0)
	while board.busy and not board.game.gsm.get_pending_decision_snapshot().is_empty():
		await process_frame
	if not opening_hands_match(board, expected_hands):
		return fail("incorrect automatic opening hands for seed %d: %s, pending=%s, journal=%s, native=%s" % [
			seed, [board.game.hand_count(0), board.game.hand_count(1)],
			board.game.gsm.get_pending_decision_snapshot(), board.game.journal, board.game.native_error])
	if seed == 1:
		# A journal saved before the automatic draw must grant the bonus once on restore.
		while board.busy: await process_frame
		board.resume_data = opening.merged({"actions": [board.game.journal.front()], "coin": true})
		board.new_match()
		board.refresh()
		if not opening_hands_match(board, expected_hands) or board.game.journal.size() != 2:
			return fail("opening bonus was not journaled once after resume")
	while board.busy: await process_frame
	board.queue_free()
	await process_frame
	return true

func opening_hands_match(board: Control, expected_hands: Array) -> bool:
	var game: Board.Practice = board.game
	return game.native != null and game.native_error.is_empty() and game.gsm.get_pending_decision_snapshot().is_empty() \
		and [game.hand_count(0), game.hand_count(1)] == expected_hands

func counts_by_uid(counts: Dictionary) -> Dictionary:
	var result := {}
	for card: Dictionary in Catalog.gallery():
		if counts.has(card.id): result[card.uid] = counts[card.id]
	return result

func play_case(opening: Dictionary) -> bool:
	var board := Board.new()
	board.testing = true
	board.resume_data = opening
	root.add_child(board)
	board.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var game := board.game
	if game.native == null or not game.native_error.is_empty():
		return fail("native opening: " + game.native_error)

	var start: Dictionary = game.gsm.get_pending_decision_snapshot()
	board.coin_revealed = true
	board.choose_first(int(start.owner_player_index), int(start.owner_player_index) == 0)
	while board.busy: await process_frame
	if not game.gsm.get_pending_decision_snapshot().is_empty() or not game.native_error.is_empty():
		return fail("opening did not automatically resolve: " + game.native_error)

	board.dealt = true
	var hand := game.gsm.game_state.players[0].hand
	var basic: CardInstance = hand.filter(func(card: CardInstance) -> bool: return card.is_basic_pokemon()).front()
	if not game.act("lead", 0, basic):
		return fail("lead: " + game.native_error)
	board.finish_opening()
	while board.busy: await process_frame
	if game.gsm.game_state.turn_number == 0 or not game.native_error.is_empty():
		return fail("finish opening: " + game.native_error)
	if not check_staged_action(game):
		return fail("abandon a staged turn without committing its effects")

	for _action in 600:
		var state := game.gsm.game_state
		if state.is_game_over(): break
		if _action == 20:
			if not resume_match(game):
				return fail("a new battle resumes and accepts the next action at the same position")
			continue
		var pending := game.gsm.get_pending_decision_snapshot()
		var actor := int(pending.get("owner_player_index", state.current_player_index))
		if game.interaction != null: actor = game.interaction.chooser()
		var action := game.opponent_action_v1(actor)
		if not game.apply_ai_action(actor, action):
			return fail("turn %d action %s: %s" % [state.turn_number, action.kind, game.native_error])

	board.render_board()
	var result: Dictionary = game.native.position.phase
	if result.kind != "won" or int(result.side) != game.gsm.game_state.winner_index:
		return fail("both engines reach the same result")
	var previous := JSON.stringify(game.native.position)
	if game.native.advance(game.journal.size() - 1, game.journal.back()):
		return fail("duplicate command must be rejected")
	if JSON.stringify(game.native.position) != previous:
		return fail("a rejected command changes the visible position")
	print("NATIVE_BOARD_PASS actions=%d winner=%d" % [game.journal.size(), int(result.side)])
	game = null
	hand = []
	basic = null
	board.queue_free()
	await process_frame
	return true

func fail(message: String) -> bool:
	push_error(message)
	quit(1)
	return false

func check_staged_action(game: Board.Practice) -> bool:
	var native := game.native
	var position := native.position.duplicate(true)
	var side := int(position.actor)
	if not native.allows(side,"end") or not native.prepare(game.journal.size(), ["end", side, 0, 0]):
		return false
	var reply: Dictionary = JSON.parse_string(native.session.call("command", '{"kind":"position"}'))
	var unchanged: bool = reply.position == position and native.position == position and native.staged_position != position
	return native.resolve(false) and unchanged and native.position == position and native.allows(side,"end")

func resume_match(game: Board.Practice) -> bool:
	var path := "user://native-board-test-%d.save" % Time.get_ticks_usec()
	game.save_path = path
	game.persistent = true
	game.checkpoint()
	game.persistent = false
	var saved := Board.Practice.Store.read(path)
	if not saved.is_empty(): DirAccess.remove_absolute(path)
	if saved.is_empty() or saved.has("winner"): return false
	var resumed := Board.Practice.new(game.battle_spec, false, {}, saved)
	var matches := resumed.restored and resumed.start_native() and resumed.native.position == game.native.position
	if matches:
		var side := int(game.native.position.actor)
		var game_action := game.opponent_action_v1(side)
		var resumed_action := resumed.opponent_action_v1(side)
		matches = game.apply_ai_action(side, game_action) and resumed.apply_ai_action(side, resumed_action)
		matches = matches and resumed.native.position == game.native.position
	resumed.dispose()
	return matches
