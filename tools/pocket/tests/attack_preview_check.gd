extends "a_advanced_touch_check.gd"

func run() -> void:
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	board=preload("res://Board.gd").new(); board.testing=true
	root.add_child(board); board.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fixture()
	var state: GameState=board.game.gsm.game_state
	var own:=state.players[0].active_pokemon
	replace(own,"CSM1DC_070")
	attach(own,"CSM1DC_WAT"); attach(own,"CSM1DC_WAT")
	var enemy:=state.players[1].active_pokemon
	# Independent fixture; do not change the shared card database.
	enemy.get_top_card().card_data=CardData.from_dict(enemy.get_card_data().to_dict())
	enemy.get_card_data().weakness_energy=""
	enemy.get_card_data().resistance_energy=""
	while state.players[1].bench.size()<5:
		var extra:=PokemonSlot.new()
		extra.pokemon_stack.append(CardInstance.create(enemy.get_card_data(),1))
		state.players[1].bench.append(extra)
	var rolls: Array=board.game.gsm.coin_flipper.consumed.duplicate()
	board.refresh(); await settle(); await tap(board.board_buttons[board.game.gsm.game_state.players[0].active_pokemon])
	check(board.focus.secondary_row.move.damage=="20+" and board.focus.secondary_row.move.preview_damage==120,"Keldeo prints 20+ and predicts 20 + five Bench times 20 = 120")
	check(board.focus.secondary_row.damage_color==Color("#c7353e"),"increased damage is red")
	await snap("attack-preview-keldeo-120")
	board.focus.close_card(); await settle()
	state.players[1].bench.clear()
	board.refresh(); await settle(); await tap(board.board_buttons[board.game.gsm.game_state.players[0].active_pokemon])
	check(board.focus.secondary_row.move.preview_damage==20 and board.focus.secondary_row.damage_color==preload("res://MoveRow.gd").INK,"unchanged damage retains original ink")
	board.focus.close_card(); await settle()
	enemy.get_card_data().resistance_energy="W"; enemy.get_card_data().resistance_value="-20"
	board.refresh(); await settle(); await tap(board.board_buttons[board.game.gsm.game_state.players[0].active_pokemon])
	check(board.focus.secondary_row.move.preview_damage==0 and board.focus.secondary_row.damage_color==Color("#278356"),"resistance reduces predicted damage and colors it green")
	await snap("attack-preview-resistance")
	board.focus.close_card(); await settle()
	replace(own,"CSM1DC_005") # Three-coin formula: inspect repeatedly without consuming coins.
	for i in 3:
		board.open_focus(own.get_card_data(),own,false,true)
		board.focus.close_card(); await settle()
	check(board.game.gsm.coin_flipper.consumed==rolls,"damage inspection never consumes actual coin results")
	board.queue_free(); await settle()
	if not failed: print("ATTACK_PREVIEW_PASS checks=",checks)
	quit(1 if failed else 0)
