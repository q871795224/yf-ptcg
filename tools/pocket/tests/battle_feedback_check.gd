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
	board.pointer(at,true)
	for i in 45:
		if board.focus.visible: break
		await create_timer(.025).timeout
	check(board.focus.visible and board.held and not board.focus.skill_mode,"hand long press opens the same inspection before release")
	board.pointer(at,false)
	await settle()
	check(board.focus.visible,"releasing the long press leaves the card open")
	board.focus.close_card(); await settle()
	var record: Dictionary=board.records.CSM1DC_077
	check(record.get("full_art",false) or record.has("full_print"),"Primarina GX retains complete full-card composition")
	board.open_focus(CardData.from_dict(record),null,true,false,card)
	await snap("feedback-primarina-complete")
	board.focus.close_card()
	fixture(); state=board.game.gsm.game_state
	state.players[0].active_pokemon.damage_counters=20
	var potion:=add_card("CSM1DC_237")
	board.refresh(); await settle()
	await tap(board.hand_buttons[potion])
	check(board.focus.visible and not board.focus.find_children("*","Button",true,false).any(func(item: Button): return item.text=="使用此卡"),"hand inspection has no play button")
	board.focus.close_card()
	await settle()
	await board.test_drag(potion,board.board_buttons[state.players[0].active_pokemon].get_global_rect().get_center(),output)
	if board.game.interaction!=null: board.effect_choices.pick_slot(state.players[0].active_pokemon)
	await wait_idle()
	check(state.players[0].active_pokemon.damage_counters==0 and potion in state.players[0].discard_pile,"dragging from the hand still resolves the Trainer effect")
	replace(state.players[0].active_pokemon,"CSM1DC_070")
	attach(state.players[0].active_pokemon,"CSM1DC_WAT")
	board.refresh(); await settle()
	var turn:=state.turn_number
	await tap(find(board.hud,state.players[0].active_pokemon.get_card_data().attacks[0].name))
	check(state.turn_number==turn and board.game.interaction==null,"empty public recovery warns before spending turn")
	check(find(board.modal,"仍然使用").is_visible_in_tree(),"legal empty attack remains an explicit option")
	await snap("feedback-empty-target")
	await tap(find(board.modal,"返回选招"))
	board.focus.close_card(); await settle()
	check(state.turn_number==turn,"returning from warning preserves turn")
	discard("CSM1DC_075")
	check(board.attack_warning(0).is_empty(),"matching Water Pokemon removes empty-recovery warning")
	var opposite:=state.players[1]
	state.current_player_index=1
	replace(opposite.active_pokemon,"CSM1DC_070")
	opposite.active_pokemon.attached_energy.append(CardInstance.create(state.players[0].active_pokemon.attached_energy[0].card_data,1))
	check(board.game.opponent_action().kind=="end","AI passes instead of repeatedly using Rescue with no legal targets")
	var recover: CardData=root.get_node("CardDatabase").get_card("CSM1DC","075")
	opposite.discard_pile.append(CardInstance.create(recover,1))
	check(board.game.opponent_action().kind=="attack","AI can still use Rescue when it can recover a Water Pokemon")
	await energy_removal()
	check(preload("res://LayeredFace.gd").effect_text("保留这一项。 在自己的回合只可以将1张竞技场卡放到战斗区旁。如果有别的名称的竞技场卡被放入场上，则将此卡放入弃牌区。","Stadium")=="保留这一项。","stadium face removes only the common reminder")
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
		if side==1:
			check(board.modal.find_children("*","Label",true,false).any(func(item: Label): return item.text=="选择 1 张奖赏卡"),"knockout prompts the player to select their prize")
		check(victim.get_top_card() in state.players[side].discard_pile,"knockout finishes in actual discard")
	fixture()
	state=board.game.gsm.game_state
	var active:=state.players[0].active_pokemon
	replace(active,"CSM1aC_118")
	board.refresh()
	await settle()
	var instruct:=find(board.hud,"号令")
	var unavailable:=find(board.hud,"精神强念")
	var disabled_style:=unavailable.get_theme_stylebox("disabled") as StyleBoxFlat
	check(unavailable.disabled and disabled_style.bg_color.s<0.15,"unavailable attacks use the gray button style")
	check(instruct.text=="号令" and not instruct.disabled,"active Oranguru has a usable named ability")
	await tap(instruct)
	await wait_idle()
	await settle()
	check(state.players[0].hand.size()==3 and find(board.hud,"号令").disabled,"Instruct draws to three and then becomes unavailable")
	await snap("feedback-instruct-disabled")
	await tap(board.board_buttons[active])
	check(board.focus.primary_row.move.name=="号令" and board.focus.detail_attack.disabled,"floating card names the same disabled ability")
	var weakness: Panel=board.focus.defenses.get_child(0)
	var resistance: Panel=board.focus.defenses.get_child(1)
	check(weakness.visible and weakness.get_child(1).texture==board.energy_icons.F and weakness.get_child(2).text=="×2","Oranguru shows Fighting weakness by retreat")
	check(not resistance.visible,"missing resistance has no badge")
	await snap("feedback-instruct-inspection")
	board.focus.close_card()
	var enemy:=state.players[1].active_pokemon
	replace(enemy,"CSM1DC_078")
	board.refresh()
	await settle()
	await tap(board.board_buttons[enemy])
	check(resistance.visible and resistance.get_child(1).texture==board.energy_icons.M and resistance.get_child(2).text=="-20","Pikachu shows its printed Metal resistance")
	await snap("feedback-resistance")
	board.focus.close_card()
	await settle()
	fixture()
	state=board.game.gsm.game_state
	active=state.players[0].active_pokemon
	replace(active,"CSM1DC_117")
	replace(state.players[1].active_pokemon,"CSM1DC_028")
	board.refresh()
	await settle()
	check(find(board.hud,"啄").disabled and find(board.hud,"飞弹针").disabled,"actual attack buttons are individually disabled without energy")
	attach(active,"CSM1DC_PSY"); attach(active,"CSM1DC_WAT")
	board.refresh()
	await settle()
	var expected: Array[bool]=[true,false,true,false]
	board.game.gsm.coin_flipper.install(expected)
	await tap(find(board.hud,"飞弹针"))
	var coin: Control
	for frame in 120:
		coin=board.modal.find_child("AttackCoin",true,false)
		if coin!=null: break
		await create_timer(.02).timeout
	check(coin!=null and coin.size==Vector2(360,352),"the throw uses the original large viewport")
	await snap("feedback-coin-throw")
	await toss_player_coin()
	var results: Control
	for frame in 230:
		results=board.modal.find_child("CoinResults",true,false)
		if results!=null and results.get_child_count()==4: break
		await create_timer(.02).timeout
	check(results!=null and results.get_child_count()==4,"all four actual coin faces remain together")
	check(board.planes[0].visible and not board.has_node("AttackIntro"),"attacker is visible while coin results are shown")
	for i in expected.size():
		var result_icon:=results.get_child(i) as TextureRect
		check(result_icon.get_meta("heads")==expected[i] and result_icon.material!=null,"ordered result uses a round mask")
	await create_timer(.3).timeout
	await snap("feedback-pin-missile-coins")
	await wait_idle()
	check(state.players[1].active_pokemon.damage_counters==20 and board.game.gsm.coin_flipper.consumed==expected,"two heads deal 20 damage with no presentation reroll")
	fixture()
	var owner: PlayerState=board.game.gsm.game_state.players[0]
	var nest:=add_card("CSM1DC_247")
	for candidate: CardInstance in owner.deck.duplicate():
		if not candidate.is_energy():
			owner.deck.erase(candidate)
			owner.discard_pile.append(candidate)
	var energy_name:=owner.deck[0].get_name()
	var bench_size:=owner.bench.size()
	board.refresh(); await settle()
	await board.test_drag(nest,Vector2(250,690),output)
	await tap(find(board.modal,energy_name))
	await tap(find(board.modal,"×"))
	check(board.effect_choices.selected.is_empty(),"viewing an ineligible card in the empty Nest Ball search does not select it")
	await tap(find(board.modal,"继续"))
	await wait_idle()
	check(nest in owner.discard_pile and owner.bench.size()==bench_size and board.game.interaction==null,"the empty Nest Ball search closes without benching anything")
	var pile: Sprite3D=board.piles[3]
	var bounds: Rect2=board.table.bounds(pile)
	board.table.pile_face(pile,ImageTexture.create_from_image(Image.create_empty(602,831,false,Image.FORMAT_RGB8)))
	var resized: Rect2=board.table.bounds(pile)
	check(bounds.position.distance_to(resized.position)<.01 and bounds.size.distance_to(resized.size)<.01,"new discard face keeps its displayed and clickable bounds")

	fixture()
	state=board.game.gsm.game_state
	active=state.players[0].active_pokemon
	replace(active,"CSM1DC_040")
	attach(active,"CSM1DC_PSY"); attach(active,"CSM1DC_WAT"); attach(active,"CSM1DC_324")
	board.refresh()
	await settle()
	await tap(board.board_buttons[active])
	var focus: Control=board.focus
	var attached: Rect2=focus.attached.get_global_rect()
	var retreat: Rect2=focus.retreat_cost.get_global_rect()
	var energy_first: Rect2=focus.attached.get_child(0).get_global_rect()
	var energy_last: Rect2=focus.attached.get_child(-1).get_global_rect()
	check(focus.retreat_cost.get_child_count()==3 and retreat.position.x>focus.retreat.global_position.x+50,"three retreat icons have their own space after the label")
	check(absf(energy_first.merge(energy_last).get_center().x-attached.get_center().x)<2.,"four attached energy icons sit in the center of their frame")
	await snap("feedback-retreat-energy")
	board.focus.close_card()
	await opening_case(1)
	await opening_case(2)
	board.game.chosen.clear()
	check(not board.has_node("MatchIntro"),"battle has no extra prebattle confirmation page")
	if not failed: print("BATTLE_FEEDBACK_PASS checks=",checks)
	board.queue_free(); await settle(); quit(1 if failed else 0)


func energy_removal() -> void:
	fixture()
	var state: GameState=board.game.gsm.game_state
	var source:=state.players[0].active_pokemon
	var target:=state.players[1].active_pokemon
	replace(source,"CSM1DC_047")
	for i in 3:
		attach(source,"CSM1DC_FIR")
		state.players[1].deck.pop_back()
		target.attached_energy.append(CardInstance.create(source.attached_energy[0].card_data,1))
	board.refresh()
	await settle()
	await tap(find(board.hud,"熊熊燃烧"))
	check(board.game.interaction==null and source.attached_energy.size()==2 and target.attached_energy.size()==2,"mandatory removal auto-selects equivalent basic energy on each side")
	for i in 150:
		if board.modal.find_child("EnergyExit*",true,false)!=null: break
		await create_timer(.025).timeout
	check(board.modal.find_children("EnergyExit*","TextureRect",true,false).size()==2,"energy removal animates once from each side")
	await create_timer(.30).timeout
	await snap("feedback-energy-removal")
	await wait_idle()
	fixture()
	state=board.game.gsm.game_state
	source=state.players[0].active_pokemon
	target=state.players[1].active_pokemon
	replace(source,"CSM1DC_047")
	for i in 2: attach(source,"CSM1DC_FIR")
	state.players[1].deck.pop_back()
	state.players[1].deck.pop_back()
	target.attached_energy.append(CardInstance.create(source.attached_energy[0].card_data,1))
	target.attached_energy.append(CardInstance.create(root.get_node("CardDatabase").get_card("CSM1DC","WAT"),1))
	board.refresh()
	await settle()
	await tap(find(board.hud,"熊熊燃烧"))
	check(board.game.interaction!=null and target.attached_energy.size()==2,"mixed energy types still require a player choice")
	board.finish_effect_choice(board.game.interaction.token,[1])
	await wait_idle()
	check(target.attached_energy.size()==1 and target.attached_energy[0].card_data.energy_provides=="R","mixed selection removes the chosen energy only")

func opening_case(wanted: int) -> void:
	var selected_seed:=-1
	for seed_value in range(250):
		var spec: Dictionary=board.spec
		var match_game:=Match.new(spec,false,{},{"seed":seed_value,"deck":spec.theme_deck,"opponent":spec.theme_deck})
		for i in 10:
			var pending:=match_game.gsm.get_pending_decision_snapshot()
			if pending.get("kind")=="choose_starting_player": match_game.act("first",pending.owner_player_index,pending.owner_player_index==0)
			elif pending.get("kind")=="mulligan_extra_draw": match_game.act("bonus",pending.owner_player_index,0)
			else: break
		var hand:=match_game.gsm.game_state.players[0].hand
		if hand.filter(func(card: CardInstance): return match_game.gsm.can_setup_card(0,card)).size()==wanted:
			selected_seed=seed_value
			board.resume_data={"seed":seed_value,"deck":spec.theme_deck,"opponent":spec.theme_deck,"actions":match_game.journal}
		match_game.dispose()
		if selected_seed>=0: break
	check(selected_seed>=0,"find a normal shuffled setup with %d legal cards"%wanted)
	board.new_match()
	await wait_idle()
	var state: GameState=board.game.gsm.game_state
	if wanted==1:
		check(state.phase==GameState.GamePhase.MAIN and state.players[0].active_pokemon!=null and state.players[0].bench.is_empty(),"single legal starter automatically starts battle without bench placement")
	else:
		check(board.opening_ready() and state.players[0].active_pokemon==null,"two legal starters wait for manual placement")
