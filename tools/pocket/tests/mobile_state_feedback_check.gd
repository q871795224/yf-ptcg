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
		await tap(board.hud.get_node("ToolBadge%d"%slot.get_instance_id()))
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
	await tap(board.hud.get_node("StatusBadge%d"%state.players[0].active_pokemon.get_instance_id()))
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
