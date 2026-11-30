extends SceneTree
const Match = preload("res://Match.gd")

func _initialize() -> void: call_deferred("run")

func snapshot(game: Match) -> Array:
	var state:=game.gsm.game_state
	var result: Array=[state.turn_number,state.current_player_index,int(state.phase)]
	for p: PlayerState in state.players:
		for zone: Array in [p.deck,p.hand,p.prizes,p.discard_pile]:
			var ids: Array=[]
			for card: CardInstance in zone: ids.append(card.card_data.get_uid())
			result.append(ids)
		result.append(p.active_pokemon.get_pokemon_name())
	return result

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	var spec: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data.json"))
	if args[0]=="write":
		var game:=Match.new(spec,false,{}, {"seed":9637,"deck":{},"actions":[]})
		for i in 30:
			var pending:=game.gsm.get_pending_decision_snapshot()
			if pending.get("kind")=="choose_starting_player": assert(game.act("first",pending.owner_player_index,true))
			elif pending.get("kind")=="mulligan_extra_draw": assert(game.act("bonus",pending.owner_player_index,0))
			else: break
		for side in 2:
			for card: CardInstance in game.gsm.game_state.players[side].hand:
				if card.is_basic_pokemon(): assert(game.act("lead",side,card)); break
		assert(game.act("ready",0))
		for i in 16: assert(game.act("end",game.gsm.game_state.current_player_index))
		var file:=FileAccess.open(args[1],FileAccess.WRITE)
		file.store_var({"seed":game.battle_seed,"deck":game.chosen,"actions":game.journal,"expected":snapshot(game)})
		file.close()
		print("LEGACY_SAVE_WRITTEN turn=",game.gsm.game_state.turn_number)
		game.dispose()
	else:
		var file:=FileAccess.open(args[1],FileAccess.READ)
		var saved: Dictionary=file.get_var(false)
		file.close()
		var game:=Match.new(spec,false,{},saved)
		if not game.restored or snapshot(game)!=saved.expected:
			push_error("LEGACY_RESUME_FAILED")
			quit(1)
			return
		print("LEGACY_RESUME_PASS turn=",game.gsm.game_state.turn_number)
		game.dispose()
	quit()
