extends "a_advanced_touch_check.gd"

func run() -> void:
	create_timer(100).timeout.connect(func(): push_error("FEEDBACK_TIMEOUT"); quit(1))
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	board=preload("res://Board.gd").new()
	board.testing=true
	root.add_child(board)
	board.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fixture()
	await settle()
	var state: GameState=board.game.gsm.game_state
	for side in 2:
		for slot: PokemonSlot in state.players[side].get_all_pokemon():
			await tap(board.board_buttons[slot])
			check(board.focus.visible,"tap opens field inspection")
			check(board.planes[board.slot_index(slot,side)].visible,"inspection retains original field card on either side")
			board.focus.close_card()
			await settle()
	var card:=add_card("CSM1DC_249")
	board.refresh(); await settle()
	await tap(board.hand_buttons[card])
	check(board.focus.visible and board.hand_buttons[card].modulate.a==1.,"hand tap opens floating card without removing original")
	check(card in state.players[0].hand and board.game.interaction==null,"hand inspection cannot accidentally play trainer")
	await snap("feedback-hand-inspection")
	board.focus.close_card(); await settle()
	var at: Vector2=board.hand_buttons[card].get_global_rect().get_center()
	board.pointer(at,true); await create_timer(.48).timeout; board.pointer(at,false); await settle()
	check(board.focus.visible and not board.focus.skill_mode,"hand long press uses the same floating inspection")
	board.focus.close_card(); await settle()
	var record: Dictionary=board.records.CSM1DC_077
	check(not record.has("full_print") and record.artwork_texture is AtlasTexture,"ordinary Primarina GX uses the Chinese template and clean high-resolution art window")
	board.open_focus(CardData.from_dict(record),null,true,false,card)
	await snap("feedback-primarina-template")
	board.focus.close_card()
	fixture(); state=board.game.gsm.game_state
	state.players[0].active_pokemon.damage_counters=20
	var potion:=add_card("CSM1DC_237")
	board.refresh(); await settle()
	await tap(board.hand_buttons[potion])
	check(not board.focus.play_card.disabled,"inspected playable card has an explicit use action")
	await tap(board.focus.play_card)
	board.effect_choices.pick_slot(state.players[0].active_pokemon)
	await wait_idle()
	check(state.players[0].active_pokemon.damage_counters==0 and potion in state.players[0].discard_pile,"explicit use from inspection resolves the real trainer effect")
	replace(state.players[0].active_pokemon,"CSM1DC_070")
	attach(state.players[0].active_pokemon,"CSM1DC_WAT")
	board.refresh(); await settle()
	var turn:=state.turn_number
	await tap(find(board.hud,"攻击")); await tap(board.focus.detail_attack)
	check(state.turn_number==turn and board.game.interaction==null,"empty public recovery warns before spending turn")
	check(find(board.modal,"仍然使用").is_visible_in_tree(),"legal empty attack remains an explicit option")
	await snap("feedback-empty-target")
	await tap(find(board.modal,"返回选招"))
	board.focus.close_card(); await settle()
	check(state.turn_number==turn,"returning from warning preserves turn")
	discard("CSM1DC_075")
	check(board.attack_warning(0).is_empty(),"matching Water Pokemon removes empty-recovery warning")
	fixture(); state=board.game.gsm.game_state
	state.players[0].active_pokemon.status_conditions.confused=true
	board.refresh(); await settle()
	var icon: Control=board.hud.find_child("ConfusionIcon",true,false)
	check(icon!=null,"confusion has a rotating icon")
	var phase: float=icon.phase
	await create_timer(.15).timeout
	check(icon.phase>phase,"confusion icon rotates")
	await snap("feedback-confusion")
	fixture(); state=board.game.gsm.game_state
	var before:=state.players[0].active_pokemon
	var replacement:=state.players[0].bench[0]
	card=add_card("CSM1DC_257") # Pokemon Switch
	check(card.get_name()=="宝可梦交替","switch fixture")
	board.refresh(); await settle()
	board.select_hand(card)
	check(board.game.interaction!=null,"Switch requests actual Bench choice")
	board.effect_choices.pick_slot(replacement)
	check(state.players[0].active_pokemon==replacement and board.busy,"Switch resolves and queues public presentation")
	await create_timer(.4).timeout
	check(board.get_node_or_null("TrainerIntro")!=null,"accepted trainer plays a central reveal")
	await snap("feedback-trainer-intro")
	for frame in 100:
		if board.modal.find_children("SwitchCard*","TextureRect",true,false).size()==2: break
		await create_timer(.02).timeout
	check(board.modal.find_children("SwitchCard*","TextureRect",true,false).size()==2,"both actual cards travel during switching")
	await snap("feedback-switch")
	await wait_idle()
	check(state.players[0].active_pokemon==replacement and before in state.players[0].bench,"visual switching leaves engine result intact")
	fixture(); state=board.game.gsm.game_state
	state.current_player_index=1
	var opponent_card:=CardInstance.create(root.get_node("CardDatabase").get_card("CSM1DC","295"),1)
	state.players[1].deck.pop_back()
	state.players[1].hand.append(opponent_card)
	board.refresh()
	check(board.game.act("declare_trainer",1,opponent_card),"opponent trainer accepted by engine")
	board.refresh(); await create_timer(.35).timeout
	check(board.has_node("TrainerIntro"),"opponent trainer shares the same reveal")
	await wait_idle()
	check(opponent_card in state.players[1].discard_pile,"opponent reveal preserves committed discard")
	for side in 2:
		fixture(); state=board.game.gsm.game_state
		var victim:=state.players[side].active_pokemon
		victim.damage_counters=999
		board.game.gsm._handle_knockout(side,victim,true)
		check(state.players[side].active_pokemon==null,"engine resolves knockout")
		board.refresh()
		await create_timer(.25).timeout
		check(board.busy and board.modal.find_child("KnockoutCard",true,false)!=null,"either side gets a falling-card knockout")
		await snap("feedback-knockout-%d"%side)
		await wait_idle()
		check(victim.get_top_card() in state.players[side].discard_pile,"knockout finishes in actual discard")
	fixture()
	board.busy=true
	board.show_attack_coins([true,false,true])
	var results: GridContainer
	for frame in 150:
		results=board.modal.find_child("CoinResults",true,false)
		if results!=null and results.get_child_count()==3: break
		await create_timer(.02).timeout
	check(results!=null and results.get_child_count()==3,"all actual coin faces remain together after the last toss")
	check(results.get_child(0).get_meta("heads") and not results.get_child(1).get_meta("heads"),"face icons preserve ordered outcomes")
	await create_timer(.5).timeout
	check(is_instance_valid(results) and results.is_visible_in_tree(),"results stay visible long enough to read")
	await snap("feedback-coins")
	await create_timer(1.).timeout
	board.busy=false
	board.game.chosen.clear()
	board.show_match_intro(); await settle()
	check(board.has_node("MatchIntro"),"prebattle has a dedicated VS screen")
	await snap("feedback-vs")
	if not failed: print("BATTLE_FEEDBACK_PASS checks=",checks)
	board.queue_free(); await settle(); quit(1 if failed else 0)
