extends SceneTree

const Lobby = preload("res://Lobby.gd")
const Match = preload("res://Match.gd")
const Store = preload("res://LocalStore.gd")
var board: Control
var output := ""
var checks := 0
var failed := false

func _initialize() -> void: call_deferred("run")

func check(value: bool, description: String) -> void:
	if not value:
		failed=true
		push_error("A_TOUCH_FAILED "+description)
		quit(1)
		assert(value,description)
	checks+=1

func settle() -> void:
	await process_frame
	await process_frame

func snap(name: String) -> void:
	await settle()
	if DisplayServer.get_name()=="headless": return
	RenderingServer.force_draw(true)
	root.get_texture().get_image().save_png(output.path_join(name+".png"))

func wait_idle() -> void:
	for i in 150:
		await create_timer(.1).timeout
		if not board.busy: return
	check(false,"attack presentation completes")

func find(parent: Node, text: String) -> Button:
	for item: Button in parent.find_children("*","Button",true,false):
		if item.text.begins_with(text) and item.is_visible_in_tree(): return item
	check(false,"missing visible button "+text)
	return null

func tap_at(at: Vector2) -> void:
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.position=at
		event.global_position=at
		event.pressed=pressed
		root.push_input(event,true)
	await settle()

func tap(button: Button) -> void:
	var ancestor:=button.get_parent()
	while ancestor!=null and not ancestor is ScrollContainer: ancestor=ancestor.get_parent()
	if ancestor is ScrollContainer: ancestor.ensure_control_visible(button); await settle()
	check(not button.disabled,"enabled touch target "+button.text)
	await tap_at(button.get_global_rect().get_center())

func toss_player_coin() -> void:
	for i in 100:
		var coin: Control=board.modal.find_child("AttackCoin",true,false)
		if coin!=null:
			await create_timer(.15).timeout
			check(not coin.tossing,"the first attack coin waits for player input")
			await tap(find(board.modal,"抛硬币"))
			check(coin.tossing,"player input starts the first attack coin")
			return
		await create_timer(.04).timeout
	check(false,"the attack opens the coin prompt")

func take(p: PlayerState, uid: String) -> CardInstance:
	for card: CardInstance in p.deck:
		if card.card_data.get_uid()==uid:
			p.deck.erase(card)
			return card
	check(false,"fixture card "+uid)
	return null

func put_hand(p: PlayerState, uid: String) -> CardInstance:
	var card := take(p,uid)
	p.hand.append(card)
	return card

func fixture() -> void:
	if board.game: board.game.dispose()
	board.game=Match.new(board.spec,false,board.spec.theme_deck)
	var game: Match=board.game
	for i in 30:
		var pending:=game.gsm.get_pending_decision_snapshot()
		if pending.get("kind")=="choose_starting_player": game.act("first",pending.owner_player_index,pending.owner_player_index==0)
		elif pending.get("kind")=="mulligan_extra_draw": game.act("bonus",pending.owner_player_index,0)
		else: break
	var state:=game.gsm.game_state
	state.phase=GameState.GamePhase.MAIN
	state.turn_number=5
	state.current_player_index=0
	for side in 2:
		var p:=state.players[side]
		p.deck.append_array(p.hand)
		p.hand.clear()
		p.active_pokemon=PokemonSlot.new()
		p.active_pokemon.pokemon_stack.append(take(p,"CSM1DC_028"))
		p.active_pokemon.turn_played=1
		var bench:=PokemonSlot.new()
		bench.pokemon_stack.append(take(p,"CSM1DC_043"))
		bench.turn_played=1
		p.bench.append(bench)
		var prizes: Array[CardInstance]=[]
		for j in 6: prizes.append(p.deck.pop_back())
		p.set_prizes(prizes)
	board.busy=false
	board.dealt=true
	board.coin_revealed=true
	board.field_choice.clear()
	board.selected_energy=null
	board.refresh()

func run() -> void:
	create_timer(90).timeout.connect(func(): push_error("A_TOUCH_TIMEOUT"); quit(1))
	if not OS.get_user_data_dir().contains("yf-ptcg-a-theme-test"):
		check(false,"isolated test save directory"); return
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	DirAccess.remove_absolute(Store.BATTLE)
	DirAccess.remove_absolute(Store.DECKS)
	var lobby:=Lobby.new()
	root.add_child(lobby)
	lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await settle()
	await tap(find(lobby.page,"卡牌图鉴"))
	await tap(lobby.deck_button)
	await tap(find(lobby.overlay,"预组库"))
	await snap("01-presets")
	await tap(find(lobby.overlay,"喷火龙GX成长"))
	check(lobby.total()==60,"preset loads sixty")
	await snap("02-theme-deck")
	await tap(find(lobby.overlay,"保存"))
	await tap(find(lobby.overlay,"设为出战"))
	check(Store.read(Store.DECKS).active=="喷火龙GX成长","touch activates persistent deck")
	await tap(find(lobby.overlay,"‹ 返回"))
	await tap(find(lobby.overlay,"卡牌图鉴"))
	await tap(find(lobby.page,"‹ 返回"))
	await snap("03-home-active")
	check(find(lobby.page,"训练家冒险").position.y<find(lobby.page,"自由对战").position.y,"adventure and free battles have separate rows")
	await tap(find(lobby.page,"自由对战"))
	check(find(lobby.page,"继续对战").disabled,"new free battle has no prior save to resume")
	await tap(find(lobby.page,"开始新对战"))
	board=lobby.board
	board.testing=true
	check(board.game.chosen.get("CSM1aC_004")==3 and board.game.opponent_deck.get("CSM1aC_004")==3,"normal entry loads chosen player and theme AI decks")
	var first_seed: int=board.game.battle_seed
	board.game.checkpoint()
	lobby.leave()
	await tap(find(lobby.page,"自由对战"))
	await tap(find(lobby.page,"开始新对战"))
	await tap(find(lobby.overlay,"返回"))
	await tap(find(lobby.page,"继续对战"))
	board=lobby.board
	board.testing=true
	check(board.game.battle_seed==first_seed,"canceling a new game preserves the free battle to resume")
	fixture()
	var p: PlayerState=board.game.gsm.game_state.players[0]
	var evolution:=put_hand(p,"CSM1DC_029")
	board.refresh()
	await settle()
	await tap(board.hand_buttons[evolution])
	check(board.field_choice.is_empty() and evolution in p.hand,"tap cannot play an evolution")
	await snap("04-evolution-target")
	board.focus.close_card(); await settle()
	await board.test_drag(evolution,board.board_buttons[p.active_pokemon].get_global_rect().get_center(),output)
	await create_timer(1.2).timeout
	check(p.active_pokemon.get_pokemon_name()=="火恐龙","touch evolves on actual board")
	check(not board.busy,"evolution arrival completes")
	board.game.gsm.game_state.turn_number=7
	var gx:=put_hand(p,"CSM1aC_004")
	board.refresh()
	await settle()
	var source: Vector2=board.hand_buttons[gx].get_global_rect().get_center()
	var target: Vector2=board.board_buttons[p.active_pokemon].get_global_rect().get_center()
	var down:=InputEventMouseButton.new()
	down.button_index=MOUSE_BUTTON_LEFT
	down.pressed=true
	down.position=source
	down.global_position=source
	root.push_input(down,true)
	var motion:=InputEventMouseMotion.new()
	motion.button_mask=MOUSE_BUTTON_MASK_LEFT
	motion.position=target
	motion.relative=target-source
	motion.global_position=target
	root.push_input(motion,true)
	var up:=InputEventMouseButton.new()
	up.button_index=MOUSE_BUTTON_LEFT
	up.position=target
	up.global_position=target
	root.push_input(up,true)
	await create_timer(1.2).timeout
	check(p.active_pokemon.get_pokemon_name()=="喷火龙GX","drag evolves on actual board")
	for i in 5: p.active_pokemon.attached_energy.append(take(p,"CSM1DC_FIR"))
	board.refresh()
	await settle()
	await tap(board.board_buttons[board.game.gsm.game_state.players[0].active_pokemon])
	check(board.focus.gx_skill.visible and not board.focus.gx_skill.disabled,"third GX move selectable")
	check(not board.focus.retreat.disabled,"retreat selectable")
	await snap("05-gx-three-attacks")
	await tap(board.focus.retreat)
	await snap("06-retreat-energy")
	var choices: Array[Button]=[]
	for item: Button in board.modal.find_children("*","Button",true,false):
		if item.text=="基本火能量": choices.append(item)
	await tap(choices[0])
	await tap(find(board.modal,"基本火能量"))
	await tap(find(board.modal,"选择上场宝可梦"))
	check(board.field_choice.kind=="retreat","retreat highlights actual bench")
	await snap("07-retreat-target")
	await tap(board.board_buttons[p.bench[0]])
	check(p.active_pokemon.get_pokemon_name()=="火斑喵","touch retreat switches active")
	check(p.bench[0].attached_energy.size()==3,"touch retreat discards two chosen energies")
	await wait_idle()
	fixture()
	p=board.game.gsm.game_state.players[0]
	var potion:=put_hand(p,"CSM1DC_237")
	p.active_pokemon.damage_counters=40
	board.refresh()
	await settle()
	var potion_at: Vector2=board.hand_buttons[potion].get_global_rect().get_center()
	var press:=InputEventMouseButton.new()
	press.button_index=MOUSE_BUTTON_LEFT
	press.pressed=true
	press.position=potion_at
	press.global_position=potion_at
	root.push_input(press,true)
	await create_timer(.45).timeout
	press.pressed=false
	root.push_input(press,true)
	await settle()
	check(board.focus.visible and str(board.focus.record.attacks[0].text).contains("30"),"trainer inspection shows actual rule text")
	await snap("08-potion-inspect")
	board.focus.close_card()
	await settle()
	await board.test_drag(potion,board.board_buttons[p.active_pokemon].get_global_rect().get_center(),output)
	check(p.active_pokemon.damage_counters==10,"touch Potion heals selected target")
	await wait_idle()
	var nest:=put_hand(p,"CSM1DC_247")
	board.refresh()
	await settle()
	await board.test_drag(nest,Vector2(250,690),output)
	await snap("08-nest-search")
	await tap(find(board.modal,"小火龙"))
	await tap(find(board.modal,"确认"))
	check(p.bench.size()==2,"touch Nest Ball benches selected card")
	await wait_idle()
	var switch_card:=put_hand(p,"CSM1DC_257")
	board.refresh()
	await settle()
	await board.test_drag(switch_card,board.board_buttons[p.bench[1]].get_global_rect().get_center(),output)
	await snap("09-switch-target")
	check(p.active_pokemon.get_pokemon_name()=="小火龙","touch Switch chooses actual bench")
	await wait_idle()
	var hau:=put_hand(p,"CSM1DC_295")
	board.refresh()
	await settle()
	var count:=p.hand.size()
	await tap(board.hand_buttons[hau])
	check(hau in p.hand and count==p.hand.size(),"tap Hau does not spend it")
	board.focus.close_card(); await settle()
	await board.test_drag(hau,Vector2(250,690),output)
	check(p.hand.size()==count+2 and board.busy,"drag Hau draws three with a flight")
	await wait_idle()
	var logged:=false
	for action in board.game.gsm.action_log:
		if action.data.get("card_links",{}).get("哈乌","")==hau.card_data.get_uid(): logged=true
	check(logged,"Hau log links to the played printing")
	await snap("10-main-after-trainers")
	fixture()
	p=board.game.gsm.game_state.players[0]
	p.active_pokemon.pokemon_stack.append(take(p,"CSM1DC_029"))
	p.active_pokemon.pokemon_stack.append(take(p,"CSM1aC_004"))
	for i in 3: p.active_pokemon.attached_energy.append(take(p,"CSM1DC_FIR"))
	board.refresh()
	await wait_idle()
	await settle()
	await tap(board.board_buttons[board.game.gsm.game_state.players[0].active_pokemon])
	await tap(board.focus.gx_skill)
	await wait_idle()
	check(board.game.gsm.gx_used[0] and not board.busy,"touch GX resolves and consumes allowance")
	board.game.gsm.game_state.current_player_index=0
	board.game.gsm.game_state.turn_number=7
	board.game.gsm.game_state.phase=GameState.GamePhase.MAIN
	board.refresh()
	await settle()
	await tap(board.board_buttons[board.game.gsm.game_state.players[0].active_pokemon])
	check(board.focus.gx_skill.disabled,"used GX is visibly disabled")
	await snap("11-gx-used")
	board.focus.close_card()
	fixture()
	p=board.game.gsm.game_state.players[0]
	p.active_pokemon.pokemon_stack.append(take(p,"CSM1DC_029"))
	p.active_pokemon.pokemon_stack.append(take(p,"CSM1aC_004"))
	for i in 5: p.active_pokemon.attached_energy.append(take(p,"CSM1DC_FIR"))
	var enemy: PlayerState=board.game.gsm.game_state.players[1]
	enemy.active_pokemon.pokemon_stack.append(take(enemy,"CSM1DC_029"))
	enemy.active_pokemon.pokemon_stack.append(take(enemy,"CSM1aC_004"))
	board.refresh()
	await wait_idle()
	await settle()
	await tap(board.board_buttons[board.game.gsm.game_state.players[0].active_pokemon])
	await tap(board.focus.unused_skill)
	check(board.game.interaction!=null and board.game.interaction.current_step().id=="a_discard_own_energy","Crimson Storm asks for selected Fire Energy")
	for i in 3: await tap(find(board.modal,"基本火能量"))
	await tap(find(board.modal,"确认"))
	await wait_idle()
	check(board.game.gsm.get_pending_decision_snapshot().get("count")==2,"touch Crimson Storm requests two prizes")
	await snap("12-gx-two-prizes")
	for i in 2:
		var first: Button
		for item: Button in board.modal.find_children("*","Button",true,false):
			if not item.disabled: first=item; break
		await tap(first)
	check(p.prizes.size()==4,"touch collects both GX prizes")
	if not failed: print("A_TOUCH_PASS checks=",checks)
	lobby.queue_free()
	await settle()
	quit(1 if failed else 0)
