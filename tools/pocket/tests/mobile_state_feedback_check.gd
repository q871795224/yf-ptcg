extends "a_advanced_touch_check.gd"
const Meter=preload("res://PrizeMeter.gd")

func run() -> void:
	create_timer(100).timeout.connect(func(): push_error("MOBILE_STATE_TIMEOUT"); quit(1))
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	board=preload("res://Board.gd").new(); board.testing=true
	root.add_child(board); board.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fixture(); await settle()
	await coin_directions()
	await attachments_and_stadium()
	await prizes_and_conditions()
	await rare_candy()
	await hand_glows_and_shuffle()
	await energy_switch_and_discard_order()
	if not failed: print("MOBILE_STATE_FEEDBACK_PASS checks=",checks)
	board.queue_free(); await settle(); quit(1 if failed else 0)

func coin_directions() -> void:
	var coins: Array=[]
	for down in [false,true]:
		var coin:=preload("res://OpeningCoin.gd").new()
		root.add_child(coin); coin.size=Vector2(80,80); coin.winner=1 if down else 0
		var press:=InputEventScreenTouch.new(); press.position=Vector2(80,100); press.pressed=true
		coin._gui_input(press)
		var drag:=InputEventScreenDrag.new(); drag.position=Vector2(80,180 if down else 20)
		coin._gui_input(drag)
		check(coin.tossing and coin.last_direction==(-1. if down else 1.),"native touch follows upward and downward gesture")
		coins.append(coin)
	await create_timer(.2).timeout
	await settle()
	check(coins[0].disk.position.y>0 and coins[1].disk.position.y<0,"coin travel follows both swipe directions")
	await create_timer(1.4).timeout
	for coin in coins:
		var expected:=PI*.5+(PI if coin.winner==1 else 0.)
		check(absf(wrapf(coin.disk.rotation.x-expected,-PI,PI))<.001,"swipe direction preserves engine-selected face")
		coin.queue_free()
	var random:=preload("res://APlannedCoins.gd").new()
	var signals: Array=[]
	random.coin_flipped.connect(func(value): signals.append(value))
	random.install([true,false])
	check(random.flip() and not random.flip_with_metadata({"status_condition":"asleep"}),"planned outcomes work through both coin entry points")
	check(random.consumed==[true,false] and signals==[true,false] and random.details[1].status_condition=="asleep","metadata rolls enter presentation exactly once")

func attachments_and_stadium() -> void:
	fixture(); var state: GameState=board.game.gsm.game_state
	for side in 2:
		var slot:=state.players[side].active_pokemon
		var tool:=CardInstance.create(root.get_node("CardDatabase").get_card("CSM1DC","268"),side)
		state.players[side].deck.pop_back(); slot.attached_tools.append(tool)
		board.refresh(); await settle()
		var badge: Button=board.hud.get_node("ToolBadge%d"%slot.get_instance_id())
		check(badge.tooltip_text==tool.get_name() and badge.has_node("ToolThumbnail"),"attached tool displays its name and artwork crop")
		await tap(badge)
		check(board.modal.get_node("CardInspect").record.name==tool.get_name(),"attached tools are inspectable for either side")
		await snap("tools-side-%d"%side)
		await tap(find(board.modal,"×"))
		await tap(board.board_buttons[slot])
		check(board.focus.tools_card.visible and tool.get_name() in board.focus.tools_card.text,"card focus identifies its attached tool")
		await tap(board.focus.tools_card)
		await tap(find(board.modal,"×"))
		check(tool in slot.get_attached_tools(),"inspection keeps equipment attached")
	var sea:=CardInstance.create(root.get_node("CardDatabase").get_card("CSM1DC","316"),1)
	state.players[1].deck.pop_back(); state.stadium_card=sea; state.stadium_owner_index=1
	board.refresh(); await settle()
	check(board.hud.has_node("StadiumCard"),"stadium has a named card area")
	await tap(board.hud.get_node("StadiumCard"))
	check(board.game.interaction==null,"passive Sea opens explanation without creating a decision")
	check(board.modal.get_node("CardInspect").record.name==sea.get_name(),"stadium opens shared floating card")
	await snap("stadium-passive")
	await tap(find(board.modal,"×"))
	state.players[0].active_pokemon.status_conditions.poisoned=true
	board.refresh(); await settle()
	var own:=state.players[0].active_pokemon
	var status: Button=board.hud.get_node("StatusBadge%d"%own.get_instance_id())
	check(status.get_child(0).text=="毒" and status.get_global_rect().end.x<board.board_buttons[own].get_global_rect().position.x,"poison badge sits beside the Active card and reads 毒")
	await snap("board-status-and-tool-badges")
	await tap(status)
	check(board.modal.get_child_count()>0,"status badge opens actual rules")
	check(board.modal.get_node("CardInspect").find_children("*","RichTextLabel",true,false).size()==1,"status rules accompany the same floating Pokemon")
	await snap("status-rules")
	await tap(find(board.modal,"×"))

func prizes_and_conditions() -> void:
	fixture(); var state: GameState=board.game.gsm.game_state
	for i in 2: state.players[0].prizes.pop_back()
	state.players[1].prizes.pop_back()
	board.refresh()
	var meters: Dictionary={}
	for child in board.hud.get_children():
		if child is Meter: meters[child.side]=child
	check(meters[0].remaining==5 and meters[1].remaining==4,"side indicators track how many prizes the opposing player still needs")
	check(state.players[0].prizes.size()==4 and state.players[1].prizes.size()==5,"indicator placement leaves real prize ownership intact")
	await snap("prize-ownership")
	fixture(); state=board.game.gsm.game_state
	var own:=state.players[0].active_pokemon
	own.status_conditions.poisoned=true
	board.game.gsm.effect_processor.process_pokemon_check(state)
	check(own.damage_counters==10 and board.game.gsm.coin_flipper.consumed.is_empty(),"poison deals ten at checkup without a coin")
	fixture(); state=board.game.gsm.game_state; own=state.players[0].active_pokemon
	own.status_conditions.paralyzed=true
	board.game.gsm.effect_processor.process_pokemon_check(state)
	check(not own.status_conditions.paralyzed and board.game.gsm.coin_flipper.consumed.is_empty(),"paralysis expires at own turn end without a coin")
	fixture(); state=board.game.gsm.game_state; own=state.players[0].active_pokemon
	own.status_conditions.confused=true; attach(own,"CSM1DC_FIR")
	board.game.gsm.coin_flipper.install([false]); board.refresh()
	board.attack(0,0)
	await create_timer(.25).timeout
	check(board.busy and own.damage_counters==30,"confusion tails deals thirty and starts a visible result")
	await snap("confusion-coin")
	await wait_idle()
	check(state.players[1].active_pokemon.damage_counters==0 and board.game.gsm.coin_flipper.consumed==[false],"failed confused attack never hits enemy or rerolls presentation")
	fixture(); state=board.game.gsm.game_state; own=state.players[0].active_pokemon
	own.status_conditions.poisoned=true; own.status_conditions.asleep=true
	state.players[1].active_pokemon.status_conditions.burned=true
	board.game.gsm.coin_flipper.install([true,false]); board.refresh()
	board.end_player_turn(); await create_timer(.3).timeout
	check(board.busy and board.game.gsm.coin_flipper.consumed==[true,false],"sleep and burn checkup rolls are visible and ordered")
	await snap("checkup-coins")
	await wait_idle()
	check(own.damage_counters==10 and not own.status_conditions.asleep,"poison damage and successful wakeup both resolve")
	check(state.players[1].active_pokemon.damage_counters==20 and state.players[1].active_pokemon.status_conditions.burned,"burn damage occurs before failed recovery")

func rare_candy() -> void:
	for uid: String in ["CSM1DC_253","CSM1bC_123","CSM1bC_198"]:
		fixture(); var state: GameState=board.game.gsm.game_state
		var target:=state.players[0].active_pokemon
		var candy:=add_card(uid)
		var evolution:=add_card("CSM1aC_004")
		board.refresh(); await settle()
		await board.test_drag(candy,board.board_buttons[target].get_global_rect().get_center(),output)
		check(board.game.interaction!=null and board.modal.get_child_count()==0,"all Candy prints use real board and hand targets")
		check(not board.hand_buttons[evolution].disabled,"legal Stage 2 hand card glows for Candy")
		await snap("candy-board-"+uid)
		await tap(board.hand_buttons[evolution]); await wait_idle()
		check(target.get_top_card()==evolution and candy in state.players[0].discard_pile,"selected Stage 2 evolves the actual board card")
		check(state.turn_number==5 and target.pokemon_stack.size()==2,"Candy skips Stage 1 without ending turn")
	fixture(); var state: GameState=board.game.gsm.game_state
	var candy:=add_card("CSM1DC_253"); var evolution:=add_card("CSM1aC_004")
	board.refresh(); board.select_hand(candy); await settle()
	await tap(board.hand_buttons[evolution])
	check(board.game.interaction!=null,"source-first Candy waits for actual field target")
	await tap(find(board.hud,"取消进化"))
	check(candy in state.players[0].hand and evolution in state.players[0].hand and state.players[0].active_pokemon.pokemon_stack.size()==1,"cancelled Candy keeps both cards and original Pokemon")


func hand_glows_and_shuffle() -> void:
	const Glow = preload("res://SelectionGlow.gd")
	fixture()
	var state: GameState=board.game.gsm.game_state
	var player:=state.players[0]
	state.first_player_index=1
	state.turn_number=2
	var lillie:=add_card("CSM1bC_143")
	board.refresh()
	var pick: Button=board.hand_buttons[lillie]
	var border: Control=pick.get_child(1)
	check(border is Glow and border.material.get_shader_parameter("ink")==Glow.BONUS,"a playable first-turn Lillie print glows yellow")
	await snap("lillie-first-turn")
	state.turn_number=3
	board.refresh()
	pick=board.hand_buttons[lillie]
	check(pick.get_child(1).material.get_shader_parameter("ink")==Glow.PLAYABLE,"later Lillie turns use the regular blue glow")
	state.turn_number=2
	var deck:=player.deck.duplicate()
	player.deck.resize(6)
	board.refresh()
	pick=board.hand_buttons[lillie]
	check(pick.get_child(1).material.get_shader_parameter("ink")==Glow.PLAYABLE,"an exhausted deck that cannot supply bonus draws uses blue")
	player.deck.assign(deck)
	state.supporter_used_this_turn=true
	board.refresh()
	check(board.hand_buttons[lillie].get_child_count()==1,"a blocked Lillie has no glow")
	var table_children: int=board.table.get_child_count()
	player.shuffle_deck()
	var shuffled:=player.deck.duplicate()
	board.refresh()
	check(board.busy and board.table.get_child_count()==table_children+4,"an actual deck shuffle lifts four cards")
	await create_timer(.15).timeout
	var lifted: Sprite3D=board.table.get_child(table_children)
	check(lifted.visible and lifted.texture==board.back and lifted.pixel_size==board.piles[2].pixel_size,"shuffle lifts full-size card backs")
	await snap("deck-shuffle")
	await wait_idle()
	check(board.table.get_child_count()==table_children and player.deck==shuffled and lillie in player.hand,"shuffle animation preserves the resolved deck and hand")
	state.supporter_used_this_turn=false
	board.play_trainer(lillie)
	check(board.busy and player.hand==shuffled.slice(0,8),"first-turn Lillie draws eight in resolved deck order and starts the draw flight")
	await wait_idle()
	check(player.hand.size()==8 and lillie in player.discard_pile,"draw animation finishes with the actual hand and discard intact")


func energy_switch_and_discard_order() -> void:
	fixture()
	var player: PlayerState=board.game.gsm.game_state.players[0]
	var source:=player.active_pokemon
	var recipient:=player.bench[0]
	var item:=add_card("CSM1DC_232")
	attach(source,"CSM1DC_FIR")
	attach(source,"CSM1DC_GRA")
	var fire: CardInstance=source.attached_energy[0]
	var grass: CardInstance=source.attached_energy[1]
	board.refresh()
	await settle()
	await board.test_drag(item,board.board_buttons[source].get_global_rect().get_center(),output)
	await settle()
	check(board.modal.get_child_count()==1 and item in player.hand,"mixed source opens a floating energy picker without consuming the Item")
	check(board.effect_choices.field_targets().is_empty(),"recipient selection waits for an Energy choice")
	await snap("energy-switch-picker")
	await tap(find(board.modal,grass.get_name()))
	check(board.hud.has_node("TransferEnergy") and grass in source.attached_energy,"choosing Energy lifts its icon and preserves the attachment until a target is picked")
	check(board.effect_choices.field_targets()==[recipient],"only the other Pokemon is selectable")
	await tap(find(board.hud,"取消"))
	check(board.game.interaction==null and grass in source.attached_energy and item in player.hand,"cancel preserves the Item and attached Energy")
	source.attached_energy.erase(fire)
	player.discard_pile.append(fire)
	attach(source,"CSM1DC_GRA")
	board.refresh()
	await wait_idle()
	await settle()
	await board.test_drag(item,board.board_buttons[source].get_global_rect().get_center(),output)
	await settle()
	check(board.modal.get_child_count()==0 and board.hud.has_node("TransferEnergy") and board.effect_choices.field_targets()==[recipient],"matching Energy skips the picker and starts the lift")
	await tap(find(board.hud,"重选来源"))
	check(board.effect_choices.field_targets()==[source],"reselecting the source highlights only Pokemon with basic Energy")
	await tap(board.board_buttons[source])
	await snap("energy-switch-target")
	await tap(board.board_buttons[recipient])
	check(board.busy and grass in recipient.attached_energy and grass not in source.attached_energy and player.discard_pile.back()==item,"one recipient tap resolves the move and animates attachment")
	await wait_idle()
	var own_discard: Rect2=board.table.bounds(board.piles[3])
	await tap_at(own_discard.get_center())
	var sheet: Control=board.modal.get_child(0)
	check(sheet.grid.get_child(0).text==item.get_name() and sheet.grid.get_child(1).text==fire.get_name(),"discard browser shows the newest card above the oldest")
