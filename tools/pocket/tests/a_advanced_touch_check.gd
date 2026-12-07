extends "a_shared_touch_check.gd"

func contains_button(parent: Node,text: String) -> Button:
	for item: Button in parent.find_children("*","Button",true,false):
		if text in item.text and item.is_visible_in_tree(): return item
	check(false,"missing button containing "+text)
	return null

func tap_scroll(button: Button) -> void:
	var ancestor:=button.get_parent()
	while ancestor!=null and not ancestor is ScrollContainer: ancestor=ancestor.get_parent()
	if ancestor is ScrollContainer: ancestor.ensure_control_visible(button); await settle()
	await tap(button)

func replace(slot: PokemonSlot,uid: String) -> void:
	var parts:=uid.rsplit("_",true,1)
	slot.get_top_card().card_data=root.get_node("CardDatabase").get_card(parts[0],parts[1])

func attach(slot: PokemonSlot,uid: String) -> void:
	var card:=add_card(uid)
	board.game.gsm.game_state.players[0].hand.erase(card)
	slot.attached_energy.append(card)

func discard(uid: String) -> CardInstance:
	var card:=add_card(uid)
	var p: PlayerState=board.game.gsm.game_state.players[0]
	p.hand.erase(card); p.discard_pile.append(card)
	return card

func run() -> void:
	create_timer(160).timeout.connect(func(): push_error("A_ADVANCED_TOUCH_TIMEOUT"); quit(1))
	if not OS.get_user_data_dir().contains("yf-ptcg-a-theme-test"):
		check(false,"isolated UI saves"); return
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	DirAccess.remove_absolute(Store.BATTLE); DirAccess.remove_absolute(Store.DECKS)
	var lobby:=Lobby.new()
	root.add_child(lobby)
	lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await settle()
	await tap(find(lobby.page,"卡牌图鉴")); await tap(lobby.deck_button)
	await tap(find(lobby.overlay,"预组库"))
	var preset:=contains_button(lobby.overlay,"沙奈朵／仙子伊布")
	var scroll: ScrollContainer=preset.get_parent().get_parent()
	scroll.ensure_control_visible(preset); await settle(); await tap(preset)
	check(lobby.total()==60 and lobby.deck_ready(lobby.working),"historical Fairy preset is battle-ready")
	lobby.named.text="A461自存妖系"
	await tap(find(lobby.overlay,"保存")); await tap(find(lobby.overlay,"设为出战"))
	var expected: Dictionary=lobby.counts_by_uid(lobby.working)
	check(Store.read(Store.DECKS).active=="A461自存妖系","custom deck persists activation")
	lobby.queue_free(); await settle()
	lobby=Lobby.new(); root.add_child(lobby); lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await settle(); await snap("advanced-01-saved-deck-home")
	await tap(find(lobby.page,"自由对战"))
	await tap(find(lobby.page,"开始新对战"))
	board=lobby.board; board.testing=true
	check(board.game.chosen==expected and board.game.chosen!=board.spec.legacy_deck,"restart and normal Start use saved custom deck")
	fixture()
	var state: GameState=board.game.gsm.game_state
	var own:=state.players[0].active_pokemon
	replace(own,"CSM1DC_198")
	attach(own,"CSM1DC_FAI"); attach(own,"CSM1DC_324")
	state.players[1].active_pokemon.damage_counters=20
	board.refresh(); await settle(); await tap(board.board_buttons[board.game.gsm.game_state.players[0].active_pokemon])
	check(board.focus.record.attached_energy.size()==3,"focus displays all three real Energy units including Double Colorless")
	await snap("advanced-02-fairy-attacks")
	await tap(board.focus.unused_skill)
	await tap(board.board_buttons[state.players[1].active_pokemon])
	await tap(board.board_buttons[state.players[1].active_pokemon])
	check(board.effect_choices.assignment_label(state.players[1].active_pokemon)=="取出 2 个","counter source shows assigned amount on actual card")
	await snap("advanced-03-counter-source")
	await tap(find(board.hud,"确认"))
	await tap(board.board_buttons[state.players[1].bench[0]])
	await tap(board.board_buttons[state.players[1].bench[0]])
	await snap("advanced-04-counter-destination")
	await tap(find(board.hud,"确认")); await wait_idle()
	check(state.players[1].active_pokemon.damage_counters==0 and state.players[1].bench[0].damage_counters==20,"normal Magic Swap touch transfers selected counters")
	fixture(); state=board.game.gsm.game_state
	var darkrai:=discard("CSM1bC_086"); discard("CSM1DC_DAR")
	board.refresh(); await settle()
	await tap_at(board.table.bounds(board.piles[3]).get_center())
	await snap("advanced-05-discard-pile")
	var revival:=find(board.modal,"复原 · 达克莱伊GX")
	board.pointer(revival.get_global_rect().get_center(),true)
	await create_timer(.6).timeout
	board.pointer(revival.get_global_rect().get_center(),false)
	await settle()
	await tap_at(Vector2(18,160))
	check(darkrai in state.players[0].discard_pile,"inspecting the discard pile preserves the ability")
	await tap(revival)
	await tap(find(board.modal,"发动复原"))
	await snap("advanced-05-discard-revival")
	await tap(find(board.modal,"基本恶能量"))
	check(state.players[0].bench.back().get_top_card()==darkrai and state.players[0].bench.back().attached_energy.size()==1,"discard pile normal touch restores Darkrai with Energy")
	fixture(); state=board.game.gsm.game_state; own=state.players[0].active_pokemon
	replace(own,"CSM1cC_065"); discard("CSM1DC_042")
	attach(own,"CSM1DC_FIG"); attach(own,"CSM1DC_FIG")
	board.refresh(); await settle(); await tap(board.board_buttons[own]); await tap(board.focus.detail_attack)
	await snap("advanced-06-shadow-hunt")
	await tap(contains_button(board.modal,"逆鳞")); await wait_idle()
	check(state.current_player_index==1,"Shadow Hunt menu executes borrowed attack through normal touch")
	fixture(); state=board.game.gsm.game_state; own=state.players[0].active_pokemon
	replace(own,"CSM1DC_078"); replace(state.players[0].bench[0],"CSM1aC_022")
	attach(own,"CSM1DC_LIG")
	board.refresh(); await settle(); await tap(find(board.hud,board.game.gsm.game_state.players[0].active_pokemon.get_card_data().attacks[0].name))
	check(board.game.interaction!=null and board.game.interaction.current_step().id=="a_victory_choice","coin attack opens Victory Star through normal touch")
	await toss_player_coin()
	await wait_idle()
	await snap("advanced-07-victory-star")
	await tap(find(board.modal,"使用胜利之星重抛")); await wait_idle(); await snap("advanced-08-reroll-result")
	await tap(find(board.modal,"继续")); await wait_idle()
	check(state.shared_turn_flags.get("a_victory_star_used_0")==5,"reroll touch consumes Victory Star once per turn")
	fixture(); state=board.game.gsm.game_state
	var stadium:=add_card("CSM1DC_319")
	board.refresh(); await settle(); await board.test_drag(stadium,Vector2(250,690),output)
	await wait_idle()
	await tap(board.hud.get_node("StadiumCard"))
	await tap(find(board.modal,"使用竞技场效果"))
	check(board.game.interaction!=null and board.game.interaction.kind=="stadium","stadium board button opens deck search")
	await snap("advanced-09-stadium-search")
	await tap(find(board.modal,"不选并继续"))
	fixture(); state=board.game.gsm.game_state
	var source:=state.players[0].bench[0]
	replace(source,"CSM1bC_065")
	for uid: String in ["CSM1DC_GRA","CSM1DC_LIG"]:
		var card:=add_card(uid)
		state.players[0].hand.erase(card); state.players[0].deck.push_front(card)
	board.refresh(); await settle(); await tap(board.board_buttons[source]); await tap(board.focus.detail_attack)
	await tap_scroll(find(board.modal,"基本草能量")); await tap_scroll(find(board.modal,"基本雷能量")); await tap(find(board.modal,"确认"))
	check(board.game.interaction.current_step().ui_mode=="card_assignment","Strong Charge opens individual Energy assignment")
	await tap(find(board.hud,"基本草能量")); await tap(board.board_buttons[state.players[0].active_pokemon])
	await tap(find(board.hud,"基本雷能量")); await tap(board.board_buttons[source])
	await snap("advanced-10-energy-distribution")
	await tap(find(board.hud,"确认"))
	check(state.players[0].active_pokemon.attached_energy.size()==1 and source.attached_energy.size()==1,"normal Energy distribution assigns each card to selected field target")
	fixture()
	state=board.game.gsm.game_state
	own=state.players[0].active_pokemon
	replace(own,"CSM1DC_122")
	attach(own,"CSM1DC_FIG")
	attach(own,"CSM1DC_FIG")
	board.game.gsm.coin_flipper.install([true,false])
	board.refresh()
	await settle()
	await tap(board.board_buttons[board.game.gsm.game_state.players[0].active_pokemon])
	await tap(board.focus.detail_attack)
	await toss_player_coin()
	var result: Control
	for frame in 85:
		result=board.modal.find_child("CoinResults",true,false)
		if result!=null and result.get_child_count()==2: break
		await create_timer(.08).timeout
	check(result!=null and result.get_child_count()==2 and result.get_child(0).get_meta("heads")==true and result.get_child(1).get_meta("heads")==false and board.busy,"Double Chop presents both actual faces in order before impact")
	await create_timer(.65).timeout
	check(is_instance_valid(result) and result.is_visible_in_tree(),"both results remain readable")
	await snap("advanced-11-double-chop")
	await wait_idle()
	check(board.game.last_damage==30 and board.game.gsm.coin_flipper.consumed==[true,false],"one heads deals thirty with no presentation reroll")
	fixture()
	own=board.game.gsm.game_state.players[0].active_pokemon
	replace(own,"CSM1cC_178")
	board.refresh()
	board.open_focus(own.get_card_data(),own,false,false)
	var selected: Dictionary=board.records["CSM1cC_178"]
	check(selected.rarity=="SR" and board.focus.floating.layer.surface.get_shader_parameter("finish")==preload("res://LayeredFace.gd").Finish.ETCHED,"generated battle art keeps the original SR foil finish")
	check(board.focus.floating.layer.art_plate.texture==preload("res://CardArt.gd").read(selected.illustration) and board.focus.floating.front.texture is ViewportTexture,"battle SR GX uses its complete selected artwork under live foil")
	await tap(board.focus.face_switch)
	check(board.focus.face_switch.text=="中文卡面" and board.focus.floating.front.texture==preload("res://CardArt.gd").read(selected.reference),"switch opens the matching local English reference")
	await tap(board.focus.face_switch)
	check(board.focus.floating.front.texture is ViewportTexture,"switch returns to the generated Chinese template")
	board.focus.floating.turn(Vector2(9999,9999))
	check(is_equal_approx(board.focus.floating.yaw,.21) and is_equal_approx(board.focus.floating.pitch,.14),"battle positive tilt bounds")
	board.focus.floating.turn(Vector2(-9999,-9999))
	check(is_equal_approx(board.focus.floating.yaw,-.21) and is_equal_approx(board.focus.floating.pitch,-.14),"battle negative tilt bounds")
	board.focus.close_card()
	board.end_player_turn()
	var enemy_back:=false
	for sprite in board.modal.get_children():
		if sprite is TextureRect and sprite.get_meta("draw_side",-1)==1 and sprite.texture==board.back: enemy_back=true
	check(board.busy and enemy_back,"opponent turn starts with a face-down draw from the deck")
	await wait_idle()
	fixture()
	own=board.game.gsm.game_state.players[0].active_pokemon
	replace(own,"CSM1bC_069")
	attach(own,"CSM1DC_FIG"); attach(own,"CSM1DC_FIG")
	var shot: Dictionary=board.attack_visual(0,0)
	check(board.game.act("declare_attack",0,0),"Flying Flip enters through actual rules")
	check(board.attack_hits(shot,[])==[{"plane":6,"amount":20},{"plane":7,"amount":20}],"spread hits land separately on active and bench")
	fixture()
	own=board.game.gsm.game_state.players[0].active_pokemon
	replace(own,"CSM1DC_122")
	attach(own,"CSM1DC_FIG"); attach(own,"CSM1DC_FIG")
	board.game.gsm.coin_flipper.install([true,true])
	shot=board.attack_visual(0,0)
	check(board.game.act("declare_attack",0,0),"two-heads Double Chop resolves")
	check(board.attack_hits(shot,[true,true])==[{"plane":6,"amount":30},{"plane":6,"amount":30}],"two hits retain the engine's sixty damage")
	if not failed: print("A_ADVANCED_TOUCH_PASS checks=",checks)
	lobby.queue_free(); await settle(); quit(1 if failed else 0)
