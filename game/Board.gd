extends Control
signal leave_board
var chosen_deck: Dictionary={}
var resume_data: Dictionary={}
var local_game:=false
var save_path:=Practice.Store.BATTLE

const Practice = preload("res://Match.gd")
const Coin = preload("res://OpeningCoin.gd")
const Table = preload("res://Table3D.gd")
const Glow = preload("res://SelectionGlow.gd")
const LillieEffect = preload("res://AEffects.gd").Lillie
const Health = preload("res://BoardHealth.gd")
const Focus = preload("res://CardFocus.gd")
const Arrival = preload("res://CardArrival.gd")
var focus := Focus.new()
var hand_buttons := {}
var board_buttons := {}
var hand_origin: Rect2
var pressed_card: CardInstance
var dragged_card: CardInstance
var drag_art: TextureRect
var drop_polygons: Array[PackedVector2Array] = []
var dealt:=false
var coin_revealed:=false
var pan_hand:=false
var pan_start:=0
var board_fronts: Dictionary={}
var drop_slots: Array[PokemonSlot] = []
var hand_scroller: ScrollContainer
var hold := Timer.new()
var press_at := Vector2.ZERO
var inspect_action: Callable
var held := false
var arrival_slot: PokemonSlot
var arrival_energy := false
var game: Practice
var table := Table.new()
var hud := Control.new()
var modal := Control.new()
var planes: Array[Sprite3D] = []
var glows := {}
var piles: Array[Sprite3D] = []
var typeface: Font
var back: Texture2D
const PlainFace = preload("res://PlainCardFace.gd")
var records := {}
var fronts := {}
var spec: Dictionary
var selected_energy: CardInstance
var field_choice: Dictionary = {}
const Choices=preload("res://EffectChoices.gd")
var effect_choices:=Choices.new(self)
var pending_attack_visual: Dictionary={}
var focus_actions: Array=[]
var energy_icons: Dictionary=PlainFace.ENERGY.merged({"Y":preload("res://assets/e-fairy.png")})
var drop_light: ColorRect
var toast_until := 0
var log_open := false
var capture_dir := ""
var recorded_intros := {}
var message := "":
	set(value):
		message=value
		toast_until=Time.get_ticks_msec()+2400
var busy := false
var testing := false
var ai_timer := Timer.new()
var hand_scroll := 0

var battle_names:=["玩家1","玩家2"]
var battle_portraits:=["red","blue"]
var presentation:=preload("res://BoardPresentation.gd").new(self)
var focused_slot: PokemonSlot
const Status=preload("res://StatusInfo.gd")

func _ready() -> void:
	Engine.max_fps = 60
	spec = preload("res://LaunchCatalog.gd").battle_spec()
	typeface = load("res://assets/font.ttf")
	var ui_theme := Theme.new()
	ui_theme.default_font = typeface
	theme = ui_theme
	back = load("res://assets/back.jpg")
	prepare_faces()
	add_child(table)
	add_child(hud)
	add_child(modal)
	for layer: Control in [hud,modal]:
		layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 12: planes.append(table.add_card(back))
	for side in [-1,1]:
		for i in 2:
			var top: Texture2D = back if i==0 else texture(get_node("/root/CardDatabase").get_card("CSM1cC","212"))
			piles.append(table.add_pile(top,Vector2(270+214*side,576+side*(134+i*150)),30 if i==0 else 5,.06*side))
	ai_timer.one_shot = true
	add_child(ai_timer)
	ai_timer.timeout.connect(ai_step)
	add_child(focus)
	focus.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	focus.dismissed.connect(refresh)
	focus.chose_attack.connect(focus_action)
	focus.chose_retreat.connect(begin_retreat)
	focus.chose_tools.connect(func(): show_tools(focused_slot))
	focus.chose_status.connect(func(): show_status(focused_slot))
	hold.one_shot=true
	hold.wait_time=.38
	add_child(hold)
	hold.timeout.connect(inspect_held)
	new_match()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--match-check="):
			testing = true
			call_deferred("selfcheck",arg.trim_prefix("--match-check="))

func new_match(staged := false) -> void:
	ai_timer.stop()
	if game: game.dispose()
	game = Practice.new(spec,staged,chosen_deck,resume_data)
	resume_data={}
	if not game.restored: return
	if not staged and ("--rust-battle" in OS.get_cmdline_user_args() or
			(OS.has_feature("android") and FileAccess.file_exists(Practice.NativeMatch.RULES_PATH))):
		game.start_native()
	game.save_path=save_path
	game.persistent=local_game and not staged
	game.checkpoint()
	dealt=staged or game.gsm.game_state.phase!=GameState.GamePhase.SETUP or game.gsm.game_state.players[0].active_pokemon!=null
	coin_revealed=game.coin_shown
	busy=false
	selected_energy = null
	field_choice.clear()
	pending_attack_visual.clear()
	hand_scroll = 0
	log_open=false
	message=""
	refresh()

func _exit_tree() -> void:
	if game: game.dispose()

func clear(layer: Control) -> void:
	for child in layer.get_children():
		layer.remove_child(child)
		child.queue_free()

func box(color: Color, radius: int = 12) -> StyleBoxFlat:
	var result := StyleBoxFlat.new()
	result.bg_color = color
	result.set_corner_radius_all(radius)
	return result

func caption(parent: Control, value: String, rect: Rect2, px: int, dark := false) -> Label:
	var node := Label.new()
	node.text = value
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.add_theme_font_size_override("font_size",px)
	node.add_theme_color_override("font_color",Color("#18354b") if dark else Color.WHITE)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	return node

func button(parent: Control,value: String,rect: Rect2,act: Callable,transparent := false) -> Button:
	var node := Button.new()
	node.text = value
	node.focus_mode = Control.FOCUS_NONE
	node.add_theme_font_size_override("font_size",18)
	for state in ["normal","hover","pressed","disabled"]:
		var fill:=Color("#eff7f9") if state=="normal" else Color("#d2e8ed")
		var skin:=box(Color.TRANSPARENT if transparent else fill,24)
		if not transparent:
			skin.border_color=Color("#98b1bd")
			skin.set_border_width_all(1)
			skin.shadow_color=Color("#37576536")
			skin.shadow_size=3
			node.add_theme_color_override("font_color",Color("#284650"))
			node.add_theme_color_override("font_hover_color",Color("#193e4d"))
			node.add_theme_color_override("font_pressed_color",Color("#123443"))
		node.add_theme_stylebox_override(state,skin)
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	if act.is_valid(): node.pressed.connect(act)
	return node

func art(parent: Control, texture: Texture2D, rect: Rect2) -> TextureRect:
	var image := TextureRect.new()
	image.texture = texture
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(image)
	image.position = rect.position
	image.size = rect.size
	return image

var thumbnails: Dictionary={}

func prepare_faces() -> void:
	for record: Dictionary in spec.cards:
		var uid: String=record.set_code+"_"+record.card_index
		records[uid]=record.duplicate(true)
		records[uid].uid=uid
		if record.card_type in ["Item","Supporter","Tool","Stadium","Special Energy"]:
			records[uid].attacks=[{"name":record.tag,"text":record.description,"cost":"","damage":""}]

	var gallery:=preload("res://LaunchCatalog.gd").gallery()
	for card: Dictionary in gallery:
		if not records.has(card.uid): continue
		var record: Dictionary=records[card.uid]
		# The engine stores a card number. Use its regular printing when variants share it.
		if card.reverse and record.has("cn_url"): continue
		record.id=card.id
		record.cn_url=card.cn_url
		if card.has("cn_original"): record.cn_original=card.cn_original
		if card.has("reference"): record.reference="res://print_art/"+str(card.reference)+".bin"
		if not card.has("full_print") and not card.has("generated_illustration"): continue
		if card.has("full_print"): record.full_print=card.full_print
		record.rarity=card.rarity
		if card.has("foil"): record.foil_relief=load("res://assets/foil/"+str(card.foil)+".png")

func thumbnail(card: CardData) -> Texture2D:
	var uid:=card.get_uid()
	if fronts.has(uid): return fronts[uid]
	if not thumbnails.has(uid): thumbnails[uid]=make_face(records[uid],false,true)
	return thumbnails[uid]


func make_face(record: Dictionary,board: bool,small:=false) -> Texture2D:
	var viewport:=SubViewport.new()
	viewport.disable_3d=true
	viewport.transparent_bg=true
	viewport.size=Vector2i(PlainFace.FACE)
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(viewport)
	var face: Control
	if record.card_type=="Basic Energy":
		face=preload("res://EnergyFace.gd").new()
		# Hand and drag sprites share one small animated face per energy type. Inspection has its own full-size view.
		viewport.size_2d_override=Vector2i(PlainFace.FACE)
		viewport.size_2d_override_stretch=true
		viewport.size=Vector2i(320,447)
		viewport.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
	elif record.has("full_print") or record.get("full_art",false):
		face=preload("res://LayeredFace.gd").new()
	else:
		var framed:=PlainFace.new()
		framed.board_face=board
		face=framed
	if small:
		viewport.size_2d_override=Vector2i(PlainFace.FACE)
		viewport.size_2d_override_stretch=true
		viewport.size=Vector2i(188,263)
		viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	viewport.add_child(face)
	face.size=PlainFace.FACE
	var display := record.duplicate(true)
	if record.card_type in ["Item","Supporter","Tool","Stadium","Special Energy"]:
		display.attacks = [{"name":record.tag, "text":record.description, "cost":"", "damage":""}]
	face.bind(display,typeface)
	return viewport.get_texture()

func texture(card: CardData) -> Texture2D:
	var uid:=card.get_uid()
	var record: Dictionary=records[uid].duplicate(true)
	if card.field_pokemon_hp>0 and card.card_type=="Pokemon":
		record.merge(card.to_dict(),true)
		uid+=":field"
	if not fronts.has(uid): fronts[uid]=make_face(record,false)
	return fronts[uid]

func player_input() -> bool:
	return game.interaction==null and not busy and not focus.visible and game.is_main_turn(0)

var draw_game: Practice
var draw_cursor:=0
var pending_draws: Array[Dictionary]=[]
var shuffle_counts: Array[int]=[0,0]
var opening_bonus_message:=""

var automatic_energy_token: Array=[]

func refresh() -> void:
	if not busy and play_pending_attack_coins():
		return
	if not busy and presentation.pending():
		presentation.play()
		return
	if not busy and game.interaction!=null:
		var key: Array=[game.interaction.get_instance_id(),game.interaction.token]
		var choice:=game.automatic_energy_choice()
		if key!=automatic_energy_token and not choice.is_empty():
			automatic_energy_token=key
			finish_effect_choice(game.interaction.token,choice)
			return
	var log_: Array=game.gsm.action_log
	if game!=draw_game:
		draw_game=game
		draw_cursor=log_.size()
		pending_draws.clear()
		opening_bonus_message=""
		for side in 2: shuffle_counts[side]=game.gsm.game_state.players[side].shuffle_count
	for entry: GameAction in log_.slice(draw_cursor):
		if entry.action_type==GameAction.ActionType.DRAW_CARD and entry.turn_number>0:
			pending_draws.append({"side":entry.player_index,"ids":entry.data.get("card_instance_ids",[])})
	draw_cursor=log_.size()
	if not busy:
		var shuffled: Array[int]=[]
		for side in 2:
			var player:=game.gsm.game_state.players[side]
			if player.shuffle_count>shuffle_counts[side] and player.deck.size()>1:
				shuffled.append(side)
			shuffle_counts[side]=player.shuffle_count
		if not shuffled.is_empty():
			animate_shuffles(shuffled)
			return
		while not pending_draws.is_empty():
			var batch: Dictionary=pending_draws.pop_front()
			var drawn: Array=game.gsm.game_state.players[batch.side].hand.filter(func(c): return c.instance_id in batch.ids)
			if not drawn.is_empty():
				animate_draws(drawn,batch.side)
				return
		var opening:=game.gsm.get_pending_decision_snapshot()
		if opening.get("kind")=="mulligan_extra_draw":
			var side:=int(opening.owner_player_index)
			var player:=game.gsm.game_state.players[side]
			var before:=player.hand.size()
			if game.act("bonus",side,int(opening.mulligan_count)):
				var drawn:=player.hand.size()-before
				if drawn>0:
					opening_bonus_message=("对手重抽，你额外抽了 %d 张" if side==0 else "你重抽，对手额外抽了 %d 张")%drawn
	render_board()

func render_board() -> void:
	effect_choices.sync()
	hand_buttons.clear()
	board_buttons.clear()
	clear(hud)
	clear(modal)
	for plane in planes: plane.hide()
	if not game.native_error.is_empty():
		ai_timer.stop()
		caption(hud,"对战校验失败",Rect2(70,460,400,48),28,true)
		caption(hud,game.native_error,Rect2(30,515,480,48),16,true)
		button(hud,"返回菜单",Rect2(145,580,250,54),func(): leave_board.emit())
		return
	var state := game.gsm.game_state
	for side in 2:
		var p := state.players[side]
		var base := 6*side
		var pos_y := 719 if side==0 else 427
		if p.active_pokemon: draw_slot(side,p.active_pokemon,base,Vector2(270,pos_y),166)
		for i in p.bench.size():
			draw_slot(side,p.bench[i],base+1+i,Vector2(270+(i-(p.bench.size()-1)*.5)*87,892 if side==0 else 254),80)
		var offset := (1-side)*2
		for pile in 2:
			var plane := piles[offset+pile]
			var count := game.deck_count(side) if pile==0 else p.discard_pile.size()
			plane.visible = count>0
			if pile==1 and count>0: table.pile_face(plane,texture(p.discard_pile.back().card_data))
			var rect := table.bounds(plane)
			if state.phase==GameState.GamePhase.SETUP and count==0: continue
			if pile==1 and player_input(): button(hud,"",rect,show_discard.bind(side),true)
			caption(hud,("%s %d" % ["牌库" if pile==0 else "弃牌",count]),Rect2(rect.get_center().x-47,rect.end.y,94,27),14,true)
		if state.phase==GameState.GamePhase.SETUP: continue
		var prize_x := 19 if side==0 else 346
		var prize_y := 1139 if side==0 else 8
		var meter:=preload("res://PrizeMeter.gd").new()
		meter.remaining=game.prizes_remaining(1-side)
		meter.side=side
		meter.set_meta("board_side",side)
		meter.set_meta("prize_owner",1-side)
		hud.add_child(meter)
		meter.position=Vector2(prize_x,prize_y)
		meter.size=Vector2(175,30)
	var enemy_hand := game.hand_count(1)
	for i in (mini(8,enemy_hand) if dealt else 0):
		var shift := i-(mini(8,enemy_hand)-1)*.5
		var image := art(hud,back,Rect2(237+shift*26,56-shift*shift,65,90))
		image.set_meta("enemy_hand_index",i)
		image.pivot_offset = image.size*.5
		image.rotation_degrees = -shift*5
	var pending := game.gsm.get_pending_decision_snapshot()
	var count_text := "对手手牌  %d" % enemy_hand
	var replacing: bool=pending.get("kind")=="send_out" and pending.get("owner_player_index")==0
	var notice:=caption(hud,count_text,Rect2(34,151,472,34),16,true)
	notice.visible=dealt
	notice.set_meta("turn_message",true)
	if replacing or (message!="" and Time.get_ticks_msec()<toast_until):
		notice.text="点选发光的备战宝可梦" if replacing else message
		notice.add_theme_color_override("font_color",Color.WHITE)
		notice.add_theme_stylebox_override("normal",box(Color("#334957db"),16))
		if not replacing:
			var fade:=notice.create_tween()
			fade.tween_interval(maxf(0.,(toast_until-Time.get_ticks_msec())*.001-.25))
			fade.tween_property(notice,"modulate:a",0.,.25)
			fade.tween_callback(func():
				notice.text=count_text
				notice.remove_theme_stylebox_override("normal")
				notice.add_theme_color_override("font_color",Color("#18354b"))
				notice.modulate.a=1.
			)
	if state.phase==GameState.GamePhase.MAIN and not busy: button(hud,"记录",Rect2(91,14,72,36),show_log)
	if game.turn_number()>0: caption(hud,"第 %d 回合"%game.turn_number(),Rect2(10,52,82,28),14,true)
	if local_game and not busy: button(hud,"菜单",Rect2(12,14,72,36),func(): leave_board.emit())
	if not game.save_ok: caption(hud,"本局存档写入失败",Rect2(100,184,340,38),18,true)
	draw_hand(state.players[0])
	if state.stadium_card!=null: draw_stadium()
	if state.is_game_over():
		if game.winner()==0: victory_screen()
		else: defeat_screen(state.win_reason)
	elif game.interaction!=null and not busy:
		if pending_attack_visual.is_empty() and game.interaction.kind in ["attack","granted_attack"]:
			pending_attack_visual=attack_visual(game.interaction.owner,game.interaction.action_index,game.interaction.kind=="granted_attack")
		if game.interaction.chooser()==0: effect_choices.show()
		elif not testing and ai_timer.is_stopped(): ai_timer.start(.55)
	elif state.phase==GameState.GamePhase.SETUP:
		opening_panel(pending)
	elif not pending.is_empty() and pending.owner_player_index==0:
		prompt_decision(pending)
	elif player_input():
		if not field_choice.is_empty():
			button(hud,"取消选择",Rect2(389,609,135,48),cancel_energy)
		elif selected_energy:
			button(hud,"取消附能",Rect2(389,609,135,48),cancel_energy)
		else:
			var active: PokemonSlot=state.players[0].active_pokemon
			if active!=null:
				var abilities:=active.get_card_data().abilities
				for i in abilities.size():
					var action:=field_ability(active,i)
					board_move_button(abilities[i].name,i,perform_field_ability.bind(action),action.allowed,action.reason)
				for i in active.get_card_data().attacks.size():
					var move: Dictionary=active.get_card_data().attacks[i]
					board_move_button(move.name,abilities.size()+i,attack.bind(0,i),game.can_attack(0,i),game.gsm.get_attack_unusable_reason(0,i))
			button(hud,"结束回合",Rect2(390,628,118,46),confirm_end)
	elif not testing and not busy and ai_timer.is_stopped():
		ai_timer.start(.68)

	if log_open and state.phase==GameState.GamePhase.MAIN and not state.is_game_over(): show_log()
	else: log_open=false
	presentation.rendered()

func victory_screen() -> void:
	var layer:=ColorRect.new()
	modal.add_child(layer)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.color=Color("162b42")
	var wash:=GradientTexture2D.new()
	wash.gradient=Gradient.new()
	wash.gradient.colors=PackedColorArray([Color("162b42"),Color("2c5860"),Color("162b42")])
	wash.fill_to=Vector2(0,1)
	var background:=art(layer,wash,Rect2(0,0,540,1200))
	background.stretch_mode=TextureRect.STRETCH_SCALE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var line:=ColorRect.new()
	line.color=Color("ddc78a")
	line.position=Vector2(173,531)
	line.size=Vector2(194,2)
	layer.add_child(line)
	var title:=caption(layer,"胜利",Rect2(23,386,494,126),76)
	title.add_theme_color_override("font_color",Color("fff1bc"))
	if save_path==Practice.Store.BATTLE:
		button(layer,"再来一局",Rect2(73,607,394,62),new_match)
		if local_game: button(layer,"主菜单",Rect2(73,685,394,62),func(): leave_board.emit())
	elif local_game:
		button(layer,"领取奖励",Rect2(73,607,394,62),func(): leave_board.emit())

func defeat_screen(reason: String) -> void:
	var layer:=board_ribbon("败北",413)
	match reason:
		"对手无宝可梦","对手无宝可梦可派出": reason="我方没有可上场的宝可梦"
		"拿完奖赏卡": reason="对手领取了全部奖赏卡"
		"deck_out": reason="我方牌库已空"
	caption(layer,reason,Rect2(24,475,492,53),21)
	if save_path==Practice.Store.BATTLE: button(layer,"再来一局",Rect2(165,548,210,50),new_match)
	if local_game: button(layer,"返回冒险" if save_path!=Practice.Store.BATTLE else "主菜单",Rect2(165,615,210,48),func(): leave_board.emit())

func board_move_button(title: String,index: int,action: Callable,allowed: bool,reason: String) -> void:
	var pick:=button(hud,title,Rect2(18,628+index*49,157,44),action)
	pick.disabled=not allowed
	pick.tooltip_text=reason
	pick.clip_text=true
	pick.add_theme_stylebox_override("disabled",box(Color("c9d3db"),24))
	pick.add_theme_color_override("font_disabled_color",Color("4c5f70"))

func show_log() -> void:
	log_open=true
	var layer:=board_ribbon("对战记录",327,true)
	var lines:=RichTextLabel.new()
	layer.add_child(lines)
	lines.position=Vector2(43,418)
	lines.size=Vector2(454,460)
	lines.add_theme_font_size_override("normal_font_size",18)
	lines.meta_clicked.connect(func(uid): preview_card(layer,CardData.from_dict(records[uid])))
	var events:=game.gsm.action_log.duplicate()
	events.reverse()
	for event: GameAction in events:
		if event.description.is_empty(): continue
		var desc:=event.description
		if event.player_index==1 and event.action_type in [GameAction.ActionType.DRAW_CARD,GameAction.ActionType.TAKE_PRIZE]:
			desc="玩家2抽牌" if event.action_type==GameAction.ActionType.DRAW_CARD else "玩家2领取奖赏卡"
		lines.add_text("第 %d 回合  ·  "%event.turn_number)
		var links: Dictionary=event.data.get("card_links",{})
		var offset:=0
		while offset<desc.length():
			var pos:=desc.length()
			var token:=""
			var uid: String=""
			for key: String in links.keys()+["玩家1","玩家2","玩家 1","玩家 2"]:
				var found:=desc.find(key,offset)
				if found>=0 and (found<pos or (found==pos and key.length()>token.length())):
					pos=found
					token=key
					uid=links.get(key,"")
			lines.add_text(desc.substr(offset,pos-offset))
			if token.is_empty(): break
			if not uid.is_empty():
				lines.push_meta(uid)
				lines.push_color(Color("#8fe3ff"))
				lines.add_text(token)
				lines.pop()
				lines.pop()
			else: lines.add_text(battle_names[0 if token.ends_with("1") else 1])
			offset=pos+token.length()
		lines.add_text("\n\n")
	button(layer,"返回棋盘",Rect2(175,883,190,48),func(): log_open=false; refresh())

func remaining_hp(slot: PokemonSlot) -> int:
	return game.gsm.effect_processor.get_effective_remaining_hp(slot,game.gsm.game_state)

func use_stadium() -> void:
	if not player_input(): return
	var card:=game.gsm.game_state.stadium_card
	if card==null: return
	var view:=preview_card(modal,card.card_data)
	view.dismissed.connect(refresh)
	if game.can_use_stadium(0):
		button(view,"使用竞技场效果",Rect2(138,1010,264,54),func(): game.act("declare_stadium",0); refresh())

func draw_stadium() -> void:
	var card:=game.gsm.game_state.stadium_card
	var tile:=button(hud,"",Rect2(18,524,60,84),use_stadium,true)
	tile.name="StadiumCard"
	tile.disabled=not player_input()
	art(tile,thumbnail(card.card_data),Rect2(0,0,60,84))
	caption(hud,"竞技场",Rect2(7,496,82,27),13,true)
	var name_label:=caption(hud,card.get_name(),Rect2(4,608,89,23),12,true)
	name_label.clip_text=true

func draw_slot(side: int,slot: PokemonSlot,index: int,center: Vector2,width: float) -> void:
	var plane := planes[index]
	var uid:=slot.get_card_data().get_uid()
	var field_record: Dictionary=records[uid].duplicate(true)
	if slot.get_card_data().field_pokemon_hp>0:
		field_record.merge(slot.get_card_data().to_dict(),true)
		uid+=":field"
	if not board_fronts.has(uid): board_fronts[uid]=make_face(field_record,true)
	plane.texture = board_fronts[uid]
	table.pose(plane,center,width)
	plane.show()
	if arrival_slot==slot and not arrival_energy:
		plane.hide()
		return
	if not glows.has(index):
		glows[index] = Glow.on_card(plane,.8)
	var pending:=game.gsm.get_pending_decision_snapshot()
	var replaceable: bool=not busy and side==0 and pending.get("kind")=="send_out" and pending.owner_player_index==0 and slot in pending.bench
	var effect_target:=slot in effect_choices.field_targets()
	glows[index].visible = effect_target or replaceable or side==0 and player_input() and (slot in field_choice.get("slots",[]) if not field_choice.is_empty() else selected_energy!=null or slot==game.gsm.game_state.players[0].active_pokemon)
	var rect := table.bounds(plane)
	var hp := Health.new()
	hp.set_meta("slot_id",slot.get_instance_id())
	hp.bind(typeface)
	hud.add_child(hp)
	hp.position = rect.position+Vector2(rect.size.x*.56,-3)
	hp.size = Vector2(rect.size.x*.43,rect.size.y*.15)
	var health := game.field_health(side,slot)
	hp.update_value(health.x,health.y)
	var attached:=slot.attached_energy.duplicate()
	if slot==arrival_slot and arrival_energy: attached.pop_back()
	attached.erase(effect_choices.reserved_energy(slot))
	if not attached.is_empty():
		var badge:=Panel.new()
		hud.add_child(badge)
		badge.mouse_filter=MOUSE_FILTER_IGNORE
		badge.position=Vector2(rect.position.x,rect.end.y-16)
		var types: Dictionary={}
		for energy: CardInstance in attached:
			var code:=game.gsm.effect_processor.get_energy_type(energy,game.gsm.game_state)
			types[code]=int(types.get(code,0))+game.gsm.effect_processor.get_energy_colorless_count(energy,game.gsm.game_state)
		var badge_width:=34 if rect.size.x<100 else 46
		badge.size=Vector2(types.size()*badge_width,23)
		var x:=0
		for code: String in types:
			art(badge,energy_icons.get(code,energy_icons["C"]),Rect2(x+1,2,18,18))
			caption(badge,str(types[code]),Rect2(x+18,0,badge_width-18,23),14)
			x+=badge_width
		badge.set_meta("slot_id",slot.get_instance_id())
		badge.add_theme_stylebox_override("panel",box(Color("#164552ed"),9))
	if effect_target:
		var selected_text:=effect_choices.assignment_label(slot)
		if not selected_text.is_empty():
			var assigned:=caption(hud,selected_text,Rect2(rect.position+Vector2(0,rect.size.y*.5-12),Vector2(rect.size.x,28)),15)
			assigned.add_theme_stylebox_override("normal",box(Color("#164552ed"),7))
		board_buttons[slot]=button(hud,"",rect,effect_choices.pick_slot.bind(slot),true)
	elif replaceable:
		board_buttons[slot]=button(hud,"",rect,replace_slot.bind(slot),true)
	elif player_input():
		var pick:=button(hud,"",rect,Callable(),true)
		var inspect:=open_focus.bind(slot.get_card_data(),slot,false,false)
		card_gesture(pick,inspect,select_slot.bind(slot) if side==0 else open_focus.bind(slot.get_card_data(),slot,false,true))
		board_buttons[slot]=pick
	draw_slot_badges(slot,rect,index%6==0)

func draw_slot_badges(slot: PokemonSlot,rect: Rect2,active_slot: bool) -> void:
	var side_y:=minf(rect.position.y+6,600.)
	var conditions:=Status.active(slot)
	if not conditions.is_empty():
		var confused: bool=slot.status_conditions.get("confused",false)
		var words:=PackedStringArray()
		for key: String in conditions:
			if key!="confused": words.append(Status.BADGES[key])
		var text_width:=float(words.size()*20+4) if not words.is_empty() else 0.
		var width:=text_width+(32. if confused else 0.)
		var at:=Vector2(rect.position.x-width-5,side_y) if active_slot else rect.position-Vector2(0,25)
		var status_button:=button(hud,"",Rect2(at,Vector2(width,23)),show_status.bind(slot),true)
		status_button.name="StatusBadge%d"%slot.get_instance_id()
		status_button.set_meta("slot_id",slot.get_instance_id())
		status_button.tooltip_text=Status.names(slot)
		status_button.disabled=not player_input()
		if confused:
			var dizzy:=preload("res://ConfusionIcon.gd").new()
			status_button.add_child(dizzy)
			dizzy.name="ConfusionIcon"
			dizzy.size=Vector2(32,23)
		if not words.is_empty():
			var label:=caption(status_button," ".join(words),Rect2(32 if confused else 0,0,text_width,23),13)
			label.add_theme_stylebox_override("normal",box(Color("#4b3659ed"),7))
	var tools:=slot.get_attached_tools()
	if not tools.is_empty():
		var tool: CardInstance=tools[0]
		var suffix: String=" +%d"%(tools.size()-1) if tools.size()>1 else ""
		var at:=Vector2(rect.end.x+5,side_y) if active_slot else Vector2(rect.position.x,rect.end.y+3)
		var width:=minf(128.,532.-at.x) if active_slot else rect.size.x
		var badge:=button(hud,"",Rect2(at,Vector2(width,25)),show_tools.bind(slot))
		badge.name="ToolBadge%d"%slot.get_instance_id()
		badge.set_meta("slot_id",slot.get_instance_id())
		badge.tooltip_text=tool.get_name()+suffix
		badge.disabled=not player_input()
		var crop:=tool_thumbnail(tool.card_data)
		if crop: art(badge,crop,Rect2(3,3,19,19)).name="ToolThumbnail"
		var left:=25 if crop else 4
		var label:=caption(badge,tool.get_name()+suffix,Rect2(left,0,width-left-3,25),12,true)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS

func tool_thumbnail(card: CardData) -> AtlasTexture:
	var record: Dictionary=records[card.get_uid()]
	var path:=str(record.get("full_print",record.get("illustration","")))
	if path.is_empty(): return null
	var source:=preload("res://CardArt.gd").read(path)
	if source==null: return null
	var square:=Vector2.ONE*minf(source.get_width(),source.get_height())*.62
	var crop:=AtlasTexture.new()
	crop.atlas=source
	crop.region=Rect2((source.get_size()-square)*.5,square)
	crop.filter_clip=true
	return crop

func show_tools(slot: PokemonSlot,index:=0) -> void:
	if slot==null or not player_input(): return
	var tools:=slot.get_attached_tools()
	if tools.is_empty(): return
	clear(modal)
	var current: CardInstance=tools[posmod(index,tools.size())]
	var view:=preview_card(modal,current.card_data)
	view.dismissed.connect(refresh)
	if tools.size()>1:
		button(view,"‹",Rect2(55,1010,75,54),show_tools.bind(slot,index-1))
		button(view,"›",Rect2(410,1010,75,54),show_tools.bind(slot,index+1))

func show_status(slot: PokemonSlot) -> void:
	if slot==null or not player_input(): return
	var view:=preview_card(modal,slot.get_card_data())
	var text:=PackedStringArray()
	for key: String in Status.active(slot): text.append(str(Status.NAMES[key])+"："+str(Status.RULES[key]))
	if game.gsm.effect_processor.preserves_evolution_status(game.gsm.game_state): text.append("虚无之海：进化、退化时仍保留状态。")
	view.notes("\n\n".join(text))
	view.dismissed.connect(refresh)

func draw_hand(p: PlayerState) -> void:
	var scroll := ScrollContainer.new()
	hand_scroller=scroll
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hud.add_child(scroll)
	scroll.position = Vector2(12,970)
	scroll.size = Vector2(516,160)
	if not dealt: return
	var fan:=Control.new()
	scroll.add_child(fan)
	var spacing:=minf(87.,410./maxi(1,p.hand.size()-1)) if p.hand.size()<=7 else 69.
	var span:=(p.hand.size()-1)*spacing+102.
	fan.custom_minimum_size=Vector2(maxf(span,516.),158)
	for i in p.hand.size():
		var card:=p.hand[i]
		var bias:=clampf((i-(p.hand.size()-1)*.5)*.32,-1.,1.)
		var pick:=button(fan,"",Rect2(maxf(0,(516.-span)*.5)+i*spacing,9.+5.*bias*bias,102,142),Callable(),true)
		pick.pivot_offset=pick.size*.5
		pick.rotation=bias*.115
		if (selected_energy==card or field_choice.get("card")==card):
			pick.position.y-=7
			pick.rotation=0
			pick.z_index=1
		art(pick,texture(card.card_data),Rect2(Vector2.ZERO,pick.size))
		if (selected_energy==card or field_choice.get("card")==card):
			var glow:=Glow.new()
			glow.attach(pick,1.,7)
		hand_buttons[card]=pick
		var setup:=opening_ready() and not busy and game.gsm.can_setup_card(0,card) and (not p.active_pokemon or p.bench.size()<5)
		pick.disabled=not player_input() and not opening_ready()
		if setup:
			var ring:=Glow.new()
			ring.attach(pick,1.,6)
			pick.set_meta("opening_card",card)
		if not effect_choices.evolution_pairs().is_empty() and game.interaction.chooser()==0:
			pick.disabled=card not in effect_choices.evolution_cards()
			pick.modulate.a=.45 if pick.disabled else 1.
			if not pick.disabled:
				var ring:=Glow.new()
				ring.attach(pick,1.,7)
				pick.pressed.connect(effect_choices.choose_evolution_card.bind(card))
			continue
		if effect_choices.on_hand():
			var index: int=effect_choices.step().items.find(card)
			pick.disabled=index<0
			if pick.disabled:
				pick.modulate.a=.52
			else:
				var glow:=Glow.new()
				glow.attach(pick,.8,7)
				var ordinal: int=effect_choices.selected.find(index)
				if ordinal>=0:
					var mark:=caption(pick,str(ordinal+1),Rect2(6,5,28,28),17)
					mark.add_theme_stylebox_override("normal",box(Color("#186495"),14))
				pick.button_down.connect(func(): held=false)
				pick.pressed.connect(func(): if not held: effect_choices.pick(index))
			continue
		if player_input() and hand_playable(card) and not (selected_energy==card or field_choice.get("card")==card):
			var glow:=Glow.new()
			glow.attach(pick,1.,7,Glow.BONUS if hand_has_bonus(card) else Glow.PLAYABLE)
			pick.position.y-=4
		var inspect:=open_focus.bind(card.card_data,null,true,false,card)
		card_gesture(pick,inspect,select_hand.bind(card),card)
	scroll.set_deferred("scroll_horizontal",hand_scroll)
	scroll.get_h_scroll_bar().value_changed.connect(func(value: float): hand_scroll=int(value))

func card_gesture(pick: Button,inspect: Callable,tap: Callable, card: CardInstance=null) -> void:
	pick.button_down.connect(func():
		if not player_input() and not opening_ready(): return
		held=false
		pressed_card=card
		inspect_action=inspect
		hold.start()
	)
	pick.button_up.connect(hold.stop)
	pick.pressed.connect(func():
		if held: return
		if card:
			if player_input() or opening_ready(): inspect.call()
			return
		if player_input(): tap.call()
	)

func inspect_held() -> void:
	if (not player_input() and not opening_ready()) or not inspect_action.is_valid(): return
	held=true
	pressed_card=null
	inspect_action.call()

func _input(event: InputEvent) -> void:
	if modal.get_child_count()>0: return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			press_at=event.position
			pan_hand=false
			pan_start=hand_scroll
		else:
			pan_hand=false
			hold.stop()
			pressed_card=null
			if dragged_card:
				finish_drag(event.position)
				# Let the original button receive button-up. held suppresses tap.
	elif event.is_action_pressed("ui_cancel") and dragged_card:
		cancel_drag()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		if pan_hand:
			hand_scroller.scroll_horizontal=pan_start+roundi(press_at.x-event.position.x)
			get_viewport().set_input_as_handled()
		elif dragged_card:
			move_drag(event.position)
			get_viewport().set_input_as_handled()
		elif (not hold.is_stopped() or (event.button_mask & MOUSE_BUTTON_MASK_LEFT and is_instance_valid(hand_scroller) and hand_scroller.get_global_rect().has_point(press_at) and not focus.visible)) and press_at.distance_to(event.position)>15.:
			hold.stop()
			held=true
			var offset: Vector2=event.position-press_at
			if absf(offset.x)>absf(offset.y) and hand_scroller.get_global_rect().has_point(press_at):
				pan_hand=true
				hand_scroller.scroll_horizontal=pan_start-roundi(offset.x)
			elif pressed_card and offset.y < -8. and (absf(offset.y)>=absf(offset.x)*.6 or hand_scroller.get_h_scroll_bar().max_value<=hand_scroller.size.x):
				start_drag(pressed_card,event.position)
			pressed_card=null

func projected_zone(center: Vector2,extent: Vector2,plane: Sprite3D=null) -> PackedVector2Array:
	var poly:=PackedVector2Array()
	for corner: Vector2 in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
		var point:=center+corner*extent*.5
		var world:=table.to_global(table.table_point(point.x,point.y,3))
		if plane:
			var local:=plane.texture.get_size()*.5*corner
			world=plane.to_global(Vector3(local.x,-local.y,0.))
		poly.append(table.camera.unproject_position(world))
	return poly

func setup_zone() -> PackedVector2Array:
	if not game.gsm.game_state.players[0].active_pokemon:
		return projected_zone(Vector2(270,719),Vector2(167,217))
	return projected_zone(Vector2(270,892),Vector2(462,115))

func hand_playable(card: CardInstance) -> bool:
	if game.gsm.can_use_hand_ability(0,card): return true
	if card.is_energy(): return game.can_attach(0,card)
	if card.is_basic_pokemon(): return game.can_bench(0,card)
	if card.card_data.card_type=="Tool" or card.card_data.stage in ["Stage 1","Stage 2"]: return not game.field_targets(0,card).is_empty()
	if card.card_data.card_type=="Stadium": return game.gsm.rule_validator.can_play_stadium(game.gsm.game_state,0,card,game.gsm.effect_processor)
	return game.can_train(0,card)

# Yellow means a playable card can gain an extra effect in the current state.
func hand_has_bonus(card: CardInstance) -> bool:
	if card.card_data.card_type!="Supporter": return false
	var effect:=game.gsm.effect_processor.get_effect(card.card_data.effect_id)
	return effect is LillieEffect and effect.bonus_draws(card,game.gsm.game_state)

func start_drag(card: CardInstance,at: Vector2) -> void:
	var p:=game.gsm.game_state.players[0]
	if opening_ready() and not busy and game.gsm.can_setup_card(0,card) and (not p.active_pokemon or p.bench.size()<5):
		drop_polygons.append(setup_zone())
		drop_slots.append(null)
	elif not player_input(): return
	elif card.is_energy() and game.can_attach(0,card):
		for slot: PokemonSlot in (game.field_targets(0,card) if game.native != null else [p.active_pokemon]+p.bench):
			drop_polygons.append(projected_zone(Vector2.ZERO,Vector2.ZERO,planes[slot_index(slot,0)]))
			drop_slots.append(slot)
	elif not game.field_targets(0,card).is_empty() and (card.card_data.stage in ["Stage 1","Stage 2"] or game.can_train(0,card) or card.card_data.card_type=="Tool"):
		for slot: PokemonSlot in game.field_targets(0,card):
			drop_polygons.append(projected_zone(Vector2.ZERO,Vector2.ZERO,planes[slot_index(slot,0)]))
			drop_slots.append(slot)
	elif card.is_basic_pokemon() and game.can_bench(0,card):
		drop_polygons.append(projected_zone(Vector2(270,892),Vector2(462,115)))
		drop_slots.append(null)
	elif hand_playable(card):
		drop_polygons.append(PackedVector2Array([Vector2(14,210),Vector2(526,210),Vector2(526,945),Vector2(14,945)]))
		drop_slots.append(null)
	else: return
	drop_light=preload("res://DropLight.gd").new()
	add_child(drop_light)
	drop_light.bind(drop_polygons,opening_ready())
	for glow in glows.values(): glow.hide()
	dragged_card=card
	hand_buttons[card].modulate.a=.2
	drag_art=art(self,texture(card.card_data),Rect2(at,Vector2(107,148)))
	drag_art.pivot_offset=drag_art.size*.5
	drag_art.rotation=-.06
	move_drag(at)

func move_drag(at: Vector2) -> void:
	drag_art.position=at-Vector2(drag_art.size.x*.5,drag_art.size.y*.65)

func cancel_drag() -> void:
	held=true
	if dragged_card and hand_buttons.has(dragged_card): hand_buttons[dragged_card].modulate.a=1.
	dragged_card=null
	if is_instance_valid(drag_art): drag_art.queue_free()
	if is_instance_valid(drop_light): drop_light.queue_free()
	if player_input():
		for slot: PokemonSlot in board_buttons:
			if slot.pokemon_stack.back().owner_index==0:
				glows[slot_index(slot,0)].visible=slot in field_choice.get("slots",[]) if not field_choice.is_empty() else selected_energy!=null or slot==game.gsm.game_state.players[0].active_pokemon
	drop_polygons.clear()
	drop_slots.clear()

func finish_drag(at: Vector2) -> void:
	var card:=dragged_card
	var drop:=drag_art.get_rect()
	var index:=-1
	for i in drop_polygons.size():
		if Geometry2D.is_point_in_polygon(at,drop_polygons[i]): index=i
	var target: PokemonSlot=drop_slots[index] if index>=0 else null
	cancel_drag()
	if index<0: return
	if opening_ready():
		place_opening(card,drop)
		return
	if not player_input(): return
	if target:
		hand_origin=drop
		if card.card_data.card_type in ["Item","Supporter","Tool"]:
			play_trainer(card,target)
			if game.interaction!=null and not effect_choices.is_energy_transfer(): effect_choices.pick_slot(target)
			return
		if card.is_energy(): selected_energy=card
		else: field_choice={"kind":"evolve", "card":card, "slots":game.field_targets(0,card)}
		select_slot(target)
	else: select_hand(card,drop)

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(hold):
		hold.stop()
		pressed_card=null
		if dragged_card: cancel_drag()

func open_focus(cd: CardData,slot: PokemonSlot,from_hand: bool,moves: bool,hand_card: CardInstance=null) -> void:
	if not player_input() and not (from_hand and opening_ready()): return
	focused_slot=slot
	var record: Dictionary=records[cd.get_uid()].duplicate(true)
	if slot!=null and cd.field_pokemon_hp>0: record.merge(cd.to_dict(),true)
	if slot:
		var health := game.field_health(slot.get_top_card().owner_index,slot)
		record.remaining=health.x
		record.hp=health.y
	else: record.remaining=cd.hp
	if slot:
		record.status_text=Status.names(slot)
		var names:=PackedStringArray()
		for tool: CardInstance in slot.get_attached_tools(): names.append(tool.get_name())
		record.tools_text=" / ".join(names)
	record.on_field=slot!=null
	record.attached_energy=[]
	if slot:
		for card: CardInstance in slot.attached_energy:
			var processor:=game.gsm.effect_processor
			var code:=processor.get_energy_type(card,game.gsm.game_state)
			for n in processor.get_energy_colorless_count(card,game.gsm.game_state): record.attached_energy.append(code)
	var allowed: Array=[]
	focus_actions.clear()
	if from_hand and hand_card!=null and game.gsm.can_use_hand_ability(0,hand_card):
		record.attacks=[{"name":str(cd.abilities[0].name),"ability_action":true}]
		record.attack_reasons=[""]
		allowed.append(true)
		focus_actions.append({"kind":"hand_ability","card":hand_card})
	if moves:
		var own: bool=slot.pokemon_stack.back().owner_index==0
		record.attack_reasons=[]
		var displayed: Array=[]
		for i in cd.abilities.size():
			displayed.append({"name":str(cd.abilities[i].name),"ability_action":true})
			var action:=field_ability(slot,i)
			allowed.append(action.allowed)
			record.attack_reasons.append(action.reason)
			focus_actions.append(action)
		for i in cd.attacks.size():
			var move: Dictionary=record.attacks[i].duplicate()
			move.merge(game.gsm.rule_validator.attack_energy_display(slot,cd.attacks[i],game.gsm.effect_processor,game.gsm.game_state),true)
			if own and slot==game.gsm.game_state.players[0].active_pokemon and not str(move.get("damage","")).is_empty():
				move.preview_damage=game.gsm.get_attack_preview_damage(0,i)
			displayed.append(move)
			var active:=slot==game.gsm.game_state.players[0].active_pokemon
			allowed.append(active and game.can_attack(0,i))
			record.attack_reasons.append(game.gsm.get_attack_unusable_reason(0,i) if active else ("战斗场的宝可梦才能使用招式" if own else "对手的宝可梦"))
			focus_actions.append({"kind":"attack","index":i,"slot":slot})
		record.attacks=displayed
	for node in hud.get_children():
		if node is Button and not node.text.is_empty(): node.hide()
		elif node.has_meta("turn_message"): node.hide()
	focus.present(record,texture(cd),allowed)
	focus.retreat.disabled=not moves or slot!=game.gsm.game_state.players[0].active_pokemon or not game.can_retreat(0)
	focus.retreat.tooltip_text=game.gsm.rule_validator.get_retreat_unusable_reason(game.gsm.game_state,0,game.gsm.effect_processor) if moves else ""

func slot_index(slot: PokemonSlot,side: int) -> int:
	var p:=game.gsm.game_state.players[side]
	return 6*side if slot==p.active_pokemon else 6*side+1+p.bench.find(slot)

func board_ribbon(title: String,y: int,long_panel:=false) -> ColorRect:
	clear(modal)
	var layer:=ColorRect.new()
	modal.add_child(layer)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.color=Color(.11,.17,.24,.19)
	var panel:=Panel.new()
	layer.add_child(panel)
	panel.position=Vector2(-10,y-10)
	panel.size=Vector2(560,630 if long_panel else 205)
	var surface:=box(Color("#263d50ed"),12)
	surface.border_color=Color("#b1dbdc")
	surface.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel",surface)
	caption(layer,title,Rect2(20,y,500,53),28)
	return layer

func select_hand(card: CardInstance, drop := Rect2()) -> void:
	if not player_input() or card not in game.gsm.game_state.players[0].hand: return
	hand_origin=drop if drop.has_area() else hand_buttons[card].get_global_rect()
	var deployed := false
	selected_energy = null
	field_choice.clear()
	if card.card_data.stage in ["Stage 1","Stage 2"]:
		var targets := game.field_targets(0,card)
		if targets.is_empty(): message="当前没有可进化的宝可梦，进场和进化当回合不能再次进化"
		else:
			field_choice={"kind":"evolve", "card":card, "slots":targets}
			message="选择发光的宝可梦进化"
	elif card.card_data.card_type in ["Item","Supporter","Tool","Stadium"]:
		play_trainer(card)
		return
	elif card.is_energy():
		if game.can_attach(0,card):
			selected_energy=card
			message="选择我方宝可梦附着能量"
		else: message="本回合已经附过能量"
	elif game.can_bench(0,card) and game.act("bench",0,card):
		message="%s 进入备战区" % card.get_name()
		deployed=true
	else: message="备战区已满"
	if deployed: fly_to_slot(card,game.gsm.game_state.players[0].bench.back(),0)
	else: refresh()

func cancel_energy() -> void:
	selected_energy=null
	field_choice.clear()
	message="选择手牌或战斗宝可梦"
	refresh()

func fly_to_slot(card: CardInstance,slot: PokemonSlot,side: int) -> void:
	busy=true
	arrival_slot=slot
	arrival_energy=card.is_energy()
	refresh()
	var target:=table.bounds(planes[slot_index(slot,side)])
	var source:=hand_origin if side==0 else Rect2(236,55,69,96)
	var fx:=Arrival.new()
	add_child(fx)
	fx.landed.connect(func():
		arrival_slot=null
		refresh()
	)
	var tween:=fx.play(source,target,texture(card.card_data),arrival_energy,energy_icons.get(card.card_data.energy_provides,energy_icons["C"]),card.card_data.energy_provides=="R",spec.effect)
	await tween.finished
	fx.queue_free()
	arrival_slot=null
	busy=false
	refresh()

func select_slot(slot: PokemonSlot) -> void:
	if not player_input(): return
	if not field_choice.is_empty():
		if slot not in field_choice.slots: return
		var kind: String = field_choice.kind
		var card: CardInstance = field_choice.get("card")
		var accepted := game.act(kind,0,card if card!=null else 0,slot,field_choice.get("choices",[]))
		field_choice.clear()
		if accepted and kind=="evolve": fly_to_slot(card,slot,0)
		else: refresh()
	elif selected_energy:
		var card := selected_energy
		var accepted := game.act("attach",0,card,slot)
		if accepted:
			message=""
		selected_energy=null
		if accepted: fly_to_slot(card,slot,0)
		else: refresh()
	elif slot==game.gsm.game_state.players[0].active_pokemon:
		show_moves()
	else:
		open_focus(slot.get_card_data(),slot,false,true)

func show_moves() -> void:
	if not player_input(): return
	var slot := game.gsm.game_state.players[0].active_pokemon
	open_focus(slot.get_card_data(),slot,false,true)

func confirm_end() -> void:
	if not player_input(): return
	var p:=game.gsm.game_state.players[0]
	var options:=PackedStringArray()
	for card in p.hand:
		if card.is_energy() and game.can_attach(0,card) and "附能" not in options: options.append("附能")
	for i in p.active_pokemon.get_card_data().attacks.size():
		if game.can_attack(0,i):
			options.append("攻击")
			break
	if options.is_empty():
		end_player_turn()
		return
	var layer:=board_ribbon("还可以"+"、".join(options),480)
	button(layer,"继续行动",Rect2(65,573,175,50),refresh)
	button(layer,"结束回合",Rect2(300,573,175,50),end_player_turn)

func end_player_turn() -> void:
	if not player_input(): return
	game.act("end",0)
	message="我方结束回合"
	refresh()

func attack_visual(side: int,index: int,granted:=false) -> Dictionary:
	var slot:=game.gsm.game_state.players[side].active_pokemon
	var victim:=game.gsm.game_state.players[1-side].active_pokemon
	var move: Dictionary=game.gsm.effect_processor.get_granted_attacks(slot,game.gsm.game_state)[index] if granted else slot.get_card_data().attacks[index]
	var slots: Dictionary={}
	for seat in 2:
		for spot: PokemonSlot in game.gsm.game_state.players[seat].get_all_pokemon():
			slots[slot_index(spot,seat)]={"slot":spot,"hp":remaining_hp(spot),"counters":spot.damage_counters}
	var recipes: Array=spec.get("a_effects",{}).get(slot.get_card_data().effect_id,{}).get("attacks",[])
	var formula: Dictionary=recipes[index].get("damage",{}) if not granted and index<recipes.size() else {}
	var coin_start: int=game.gsm.coin_flipper.consumed.size() if "consumed" in game.gsm.coin_flipper else 0
	return {"coin_start":coin_start,"slots":slots,"formula":formula,"side":side,"index":index,"slot":slot,"victim":victim,"before_hp":remaining_hp(victim),"card":slot.get_card_data(),"move":move,"log_start":game.gsm.action_log.size(),"attacker_damage":slot.damage_counters,"was_confused":slot.status_conditions.confused}

func attack_warning(index: int) -> String:
	return game.empty_attack_reason(0,index)

func attack(side: int,index: int,granted:=false,confirmed:=false) -> void:
	if busy or (side==0 and not player_input()): return
	if side==0 and not granted and not confirmed:
		var warning:=attack_warning(index)
		if not warning.is_empty():
			var layer:=board_ribbon(warning,480)
			button(layer,"返回选招",Rect2(45,574,210,52),func(): refresh(); show_moves())
			button(layer,"仍然使用并结束回合",Rect2(272,574,233,52),attack.bind(side,index,granted,true))
			return
	var visual:=attack_visual(side,index,granted)
	game.last_damage=0
	if not game.act("declare_granted_attack" if granted else "declare_attack",side,index): return
	if game.interaction!=null and game.interaction.kind in ["attack","granted_attack"]:
		pending_attack_visual=visual
		refresh()
		return
	await animate_attack(visual)

func play_pending_attack_coins() -> bool:
	var interaction := game.interaction
	if interaction==null or interaction.owner!=0: return false
	if interaction.kind not in ["attack","granted_attack"]: return false
	if pending_attack_visual.is_empty():
		pending_attack_visual=attack_visual(0,interaction.action_index,interaction.kind=="granted_attack")
	var current := interaction.current_step()
	var flipper := game.gsm.coin_flipper
	var start := int(pending_attack_visual.get("coin_shown_until",pending_attack_visual.coin_start))
	var outcomes: Array = []
	for i in range(start,flipper.consumed.size()):
		var detail: Dictionary=flipper.details[i]
		if detail.get("effect_phase")!="confusion_check" and not (pending_attack_visual.has("victory_coin_token") and detail.get("victory_star",false)):
			outcomes.append(flipper.consumed[i])
	pending_attack_visual.coin_shown_until=flipper.consumed.size()
	if outcomes.is_empty():
		if pending_attack_visual.get("victory_coin_token",-1)==interaction.token: return false
		outcomes=current.get("a_coin_results",[])
		if outcomes.is_empty(): return false
		pending_attack_visual.victory_coin_token=interaction.token
	var manual: bool = not pending_attack_visual.get("player_tossed",false)
	pending_attack_visual.player_tossed=true
	present_pending_attack_coins(outcomes,manual)
	return true

func present_pending_attack_coins(outcomes: Array,manual: bool) -> void:
	busy=true
	ai_timer.stop()
	clear(modal)
	await show_attack_coins(outcomes,"",0,manual)
	busy=false
	refresh()

func animate_attack(visual: Dictionary) -> void:
	var coin_end:=attack_coin_end(visual)
	if visual.get("was_confused",false) and visual.slot.damage_counters>=int(visual.get("attacker_damage",0))+30 and not game.gsm.attack_completed(int(visual.side),int(visual.get("log_start",0))):
		busy=true
		var results: Array=game.gsm.coin_flipper.consumed.slice(visual.coin_start,coin_end)
		if not results.is_empty(): await show_attack_coins(results,"混乱判定",int(visual.side))
		presentation.coin_cursor=coin_end
		await play_impact({"plane":6*int(visual.side),"amount":30},visual.slots[6*int(visual.side)],str(visual.card.energy_type))
		message="混乱判定失败，受到 30 点伤害，本次招式未使出"
		busy=false
		refresh()
		return
	var side: int=visual.side
	var index: int=visual.index
	var slot: PokemonSlot=visual.slot
	var cd: CardData=visual.card
	var name_of_move: String=visual.move.name if visual.has("move") else cd.attacks[index].name
	var caster:=cd.name
	busy=true
	clear(modal)
	var outcomes: Array=[]
	var confusion: Array=[]
	var unrevealed: Array=[]
	var shown_until := int(visual.get("coin_shown_until",visual.coin_start))
	for i in range(int(visual.coin_start),coin_end):
		var detail: Dictionary=game.gsm.coin_flipper.details[i]
		var result: bool=game.gsm.coin_flipper.consumed[i]
		if detail.get("effect_phase")=="confusion_check":
			confusion.append(result)
		else:
			outcomes.append(result)
			if i>=shown_until and not (visual.has("victory_coin_token") and detail.get("victory_star",false)):
				unrevealed.append(result)
	if not confusion.is_empty(): await show_attack_coins(confusion,"混乱判定",side)
	var attacker := planes[6*side]
	var origin_rect:=table.bounds(attacker)
	var hidden: Array[Control]=[]
	for child in hud.get_children():
		if child.get_meta("slot_id",-1)==slot.get_instance_id():
			hidden.append(child)
			child.hide()
	for child in hud.get_children():
		if (child is Button and not child.text.is_empty()) or child.has_meta("turn_message"): child.hide()
	var intro:=preload("res://AttackIntro.gd").new()
	add_child(intro)
	attacker.hide()
	var lift:=intro.play(texture(cd),origin_rect,side,name_of_move,caster,Color(str(PlainFace.TINT[cd.energy_type])))
	if capture_dir!="" and not recorded_intros.has(side):
		recorded_intros[side]=true
		if side==0 and DisplayServer.get_name()!="headless": sample_attack(capture_dir)
		await get_tree().create_timer(.53).timeout
		await capture(capture_dir,"attack-intro-%d"%side)
	await lift.finished
	remove_child(intro)
	intro.queue_free()
	attacker.show()
	for child in hidden: child.show()
	if not unrevealed.is_empty(): await show_attack_coins(unrevealed,"",side,side==0 and not visual.get("player_tossed",false))
	presentation.coin_cursor=coin_end
	var hits:=attack_hits(visual,outcomes)
	var total:=0
	for hit: Dictionary in hits:
		total+=int(hit.amount)
		await play_impact(hit,visual.slots[hit.plane],str(cd.energy_type))
	var ko:=game.gsm.game_state.players[1-side].active_pokemon==null
	message=("%s 造成 %d 点伤害%s" % [name_of_move,total,"，击倒对手" if ko else ""]) if total>0 else ("%s · 招式结算完毕" % name_of_move)
	busy=false
	refresh()

func attack_coin_end(visual: Dictionary) -> int:
	for entry: GameAction in game.gsm.action_log.slice(visual.log_start):
		if entry.data.has("presentation_coin_end"): return int(entry.data.presentation_coin_end)
		if entry.data.has("presentation_coin_start"): return int(entry.data.presentation_coin_start)
	return game.gsm.coin_flipper.consumed.size()

func attack_hits(visual: Dictionary,outcomes: Array) -> Array[Dictionary]:
	var hits: Array[Dictionary]=[]
	var totals: Dictionary={}
	var end_counters: Dictionary={}
	var active:=6*(1-int(visual.side))
	for entry: GameAction in game.gsm.action_log.slice(visual.log_start):
		if entry.action_type in [GameAction.ActionType.TURN_END,GameAction.ActionType.TURN_START]: break
		if entry.action_type==GameAction.ActionType.ATTACK:
			end_counters=entry.data.get("presentation_counters",{})
			break
		if entry.action_type!=GameAction.ActionType.DAMAGE_DEALT: continue
		var plane:=active
		var targets: Array=entry.data.get("targets",[])
		if not targets.is_empty():
			var target: Dictionary=targets[0]
			plane=6*int(target.player_index)+(1+int(target.slot_index) if target.slot_kind=="bench" else 0)
		if not visual.slots.has(plane): continue
		var damage:=int(entry.data.damage)
		var parts:=1
		var formula: Dictionary=visual.formula
		if plane==active and targets.is_empty() and formula.get("kind","") in ["coin","coin_until_tails","coin_energy"] and formula.get("base",0)==0:
			var rolls:=outcomes.slice(0,int(formula.count)) if formula.has("count") else outcomes
			parts=clampi(rolls.count(true),1,maxi(1,damage/10))
		for i in parts:
			var amount:=floori(float(damage/10)/parts)*10+(10 if i<damage/10%parts else 0)
			if i==parts-1: amount+=damage%10
			hits.append({"plane":plane,"amount":amount})
		totals[plane]=int(totals.get(plane,0))+damage
	for plane: int in visual.slots:
		var saved: Dictionary=visual.slots[plane]
		var extra:=int(end_counters.get(saved.slot.get_instance_id(),saved.counters))-int(saved.counters)-int(totals.get(plane,0))
		if extra>0: hits.append({"plane":plane,"amount":extra})
	return hits

func play_impact(hit: Dictionary,saved: Dictionary,element: String,show_burst:=true) -> void:
	var plane:=planes[int(hit.plane)]
	var where:=table.bounds(plane).get_center()
	var burst: Node2D
	var effect: Tween
	if show_burst:
		burst=preload("res://AttackImpact.gd").new()
		hud.add_child(burst)
		burst.position=where
		effect=burst.play(element,spec.effect)
	else:
		effect=create_tween()
		effect.tween_interval(.47)
	var amount:=int(hit.amount)
	var number:=caption(hud,"−%d"%amount,Rect2(where-Vector2(76,49),Vector2(152,65)),39)
	number.set_meta("hit_plane",int(hit.plane))
	number.add_theme_color_override("font_color",Color.WHITE)
	number.add_theme_color_override("font_outline_color",Color("634a3a"))
	number.add_theme_constant_override("outline_size",6)
	var hp_bar: Health
	for child in hud.get_children():
		if child is Health and child.get_meta("slot_id",-1)==saved.slot.get_instance_id(): hp_bar=child
	saved.hp=maxi(0,int(saved.hp)-amount)
	var countdown: Tween
	if hp_bar and saved.hp<hp_bar.current: countdown=hp_bar.animate_loss(saved.hp)
	var start:=plane.position
	var tween:=create_tween()
	tween.tween_property(plane,"position",start+Vector3(7,0,5),.06)
	tween.tween_property(plane,"position",start-Vector3(5,0,0),.09)
	tween.tween_property(plane,"position",start,.10)
	tween.parallel().tween_property(number,"position:y",number.position.y-14.,.20)
	await effect.finished
	if countdown and countdown.is_running(): await countdown.finished
	number.queue_free()
	if burst: burst.queue_free()

func show_attack_coins(outcomes: Array,context: String="",side: int=-1,manual := false) -> void:
	var layer:=Control.new()
	modal.add_child(layer)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cloth:=Panel.new()
	cloth.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var style:=box(Color("#f3f5e7"),32)
	style.border_color=Color("#c8d5c5")
	style.set_border_width_all(3)
	style.shadow_color=Color("#324b585e")
	style.shadow_size=12
	cloth.add_theme_stylebox_override("panel",style)
	var columns:=mini(8,outcomes.size())
	var rows:=ceili(float(outcomes.size())/columns)
	var gap:=minf(53.,minf(452./columns,156./rows))
	var row_height:=ceilf(gap*rows)
	var top:=343.
	if side in [0,1]:
		var attacker_rect:=table.bounds(planes[6*side])
		top=clampf(attacker_rect.position.y-375. if side==0 else attacker_rect.end.y+12.,218.,600.)
	cloth.position=Vector2(28,top+345)
	cloth.size=Vector2(484,row_height+20)
	layer.add_child(cloth)
	if not context.is_empty(): caption(layer,context,Rect2(25,top-29,490,38),21,true)
	var coin:=Coin.new()
	coin.name="AttackCoin"
	coin.winner=0 if outcomes[0] else 1
	layer.add_child(coin)
	coin.z_index=1
	var coin_view:=coin.get_child(0) as SubViewport
	coin_view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	coin.position=Vector2(90,top)
	coin.size=Vector2(360,352)
	if manual:
		var prompt:=button(layer,"抛硬币",Rect2(180,top+339,180,48),coin.toss.bind(1.))
		prompt.z_index=2
		coin.tossed.connect(prompt.hide,CONNECT_ONE_SHOT)
	else:
		coin.toss(1.)
	await coin.landed
	var row:=Control.new()
	row.name="CoinResults"
	row.position=Vector2(44,top+355)
	row.size=Vector2(452,row_height)
	row.mouse_filter=Control.MOUSE_FILTER_IGNORE
	row.z_index=2
	layer.add_child(row)
	var mask:=ShaderMaterial.new()
	mask.shader=preload("res://RoundIcon.gdshader")
	for i in outcomes.size():
		if i>0:
			var target_angle:=PI*.5+(0. if outcomes[i] else PI)
			var settle_coin:=coin.create_tween()
			settle_coin.tween_property(coin.disk,"rotation:x",coin.disk.rotation.x+TAU*2+wrapf(target_angle-coin.disk.rotation.x,-PI,PI),.30)
			await settle_coin.finished
		var target:=Vector2((452-columns*gap)*.5+(i%columns)*gap,floorf(float(i)/columns)*gap)
		var extent:=Vector2.ONE*maxf(1.,gap-4)
		var result:=art(row,load("res://assets/coin-heads.png" if outcomes[i] else "res://assets/coin-tails.png"),Rect2(Vector2(199,-161),Vector2(54,54)))
		result.name="CoinResult%d"%i
		result.material=mask
		result.set_meta("heads",outcomes[i])
		var land:=result.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		land.tween_property(result,"position",target,.22)
		land.tween_property(result,"size",extent,.22)
		await land.finished
	await get_tree().create_timer(1.35).timeout
	layer.queue_free()

func opening_panel(pending: Dictionary) -> void:
	if busy: return
	var side:=int(pending.get("owner_player_index",0))
	match pending.get("kind",""):
		"choose_starting_player":
			if not coin_revealed:
				var coin:=Coin.new()
				coin.winner=side
				modal.add_child(coin)
				coin.position=Vector2(0,260)
				coin.size=Vector2(540,550)
				coin.landed.connect(func(): coin_revealed=true; game.coin_shown=true; game.checkpoint(); refresh())
				caption(hud,"上下滑动硬币，或摇一摇手机",Rect2(30,802,480,45),20,true)
			else:
				caption(hud,"正面 · 你选择先后手" if side==0 else "反面 · 对手选择先后手",Rect2(30,485,480,50),24,true)
				if side==0:
					button(hud,"先攻",Rect2(107,567,142,50),choose_first.bind(0,true))
					button(hud,"后攻",Rect2(292,567,142,50),choose_first.bind(0,false))
				elif not testing: ai_timer.start(.8)
		"mulligan_extra_draw":
			caption(hud,"开局额外抽牌未完成",Rect2(30,468,480,48),22,true)
		_:
			var active:=game.gsm.game_state.players[0].active_pokemon
			if not active and not opening_bonus_message.is_empty():
				caption(hud,opening_bonus_message,Rect2(22,492,496,40),19,true)
			if not dealt:
				deal_opening()
				return
			if auto_opening(): return
			caption(hud,"拖动基础宝可梦到战斗位" if not active else "可继续拖动宝可梦到备战区",Rect2(22,538,496,40),19,true)
			if game.gsm.game_state.players[0].bench.size()<5:
				var light:=preload("res://DropLight.gd").new()
				hud.add_child(light)
				var zones: Array[PackedVector2Array]=[setup_zone()]
				light.bind(zones,true)
				# Keep hand cards and their blue outlines at full brightness.
				hud.move_child(light,0)
				var region:=Polygon2D.new()
				region.polygon=zones[0]
				region.color=Color(.1,.28,1.,.05)
				hud.add_child(region)
			if active: button(hud,"开始对战",Rect2(383,627,137,48),finish_opening)

func auto_opening() -> bool:
	var own:=game.gsm.game_state.players[0]
	if own.active_pokemon:
		if own.bench.is_empty():
			var lead_only:=not own.hand.any(func(card: CardInstance): return game.gsm.can_setup_card(0,card))
			if lead_only:
				finish_opening()
				return true
		return false
	var legal:=own.hand.filter(func(card: CardInstance): return game.gsm.can_setup_card(0,card))
	if legal.size()!=1 or not game.act("lead",0,legal[0]): return false
	finish_opening()
	return true

func deal_opening() -> void:
	busy=true
	var opening_game:=game
	var parties:=game.gsm.game_state.players
	var shuffling:=create_tween().set_parallel()
	for side in 2:
		table.animate_shuffle(piles[(1-side)*2],parties[side].deck.size(),shuffling)
	await shuffling.finished
	if game!=opening_game: return
	var t:=create_tween()
	for i in maxi(parties[0].hand.size(),parties[1].hand.size()):
		for side in 2:
			if i>=parties[side].hand.size(): continue
			var source:=table.bounds(piles[2 if side==0 else 0])
			var n:=parties[side].hand.size()
			var gap:=minf(69.,410./maxi(1,n-1)) if side==0 else 25.
			var dest:=Vector2(270+(i-(n-1)*.5)*gap,1042 if side==0 else 92)
			var extent:=Vector2(96,134) if side==0 else Vector2(65,90)
			var card:=art(modal,texture(parties[0].hand[i].card_data) if side==0 else back,source)
			card.hide()
			t.tween_callback(card.show)
			t.tween_property(card,"position",dest-extent*.5,.12).set_trans(Tween.TRANS_SINE)
			t.parallel().tween_property(card,"size",extent,.12)
	await t.finished
	if game!=opening_game: return
	dealt=true
	busy=false
	refresh()

func choose_first(side: int,first: bool) -> void:
	if not coin_revealed: return
	if game.act("first",side,first): refresh()

func opening_ready() -> bool:
	return game.gsm.game_state.phase==GameState.GamePhase.SETUP and game.gsm.get_pending_decision_snapshot().is_empty() and dealt and not busy

func place_opening(card: CardInstance,source:=Rect2()) -> void:
	if not opening_ready(): return
	var p:=game.gsm.game_state.players[0]
	var from:=source if source.has_area() else (hand_buttons[card] as Button).get_global_rect()
	var first:=not p.active_pokemon
	var ok:=game.act("lead",0,card) if first else game.act("reserve",0,card)
	if ok:
		hand_origin=from
		fly_to_slot(card,p.active_pokemon if first else p.bench.back(),0)

func finish_opening() -> void:
	var state:=game.gsm.game_state
	if not opening_ready() or not state.players[0].active_pokemon: return
	var enemy:=state.players[1]
	for card: CardInstance in enemy.hand.duplicate():
		if not game.gsm.can_setup_card(1,card): continue
		if not enemy.active_pokemon: game.act("lead",1,card)
		else: game.act("reserve",1,card)
	if game.act("ready",0):
		message="双方各放六张奖赏，我方先攻，本回合不能攻击" if state.first_player_index==0 else "双方各放六张奖赏，对手先攻"
	refresh()

func prompt_decision(pending: Dictionary) -> void:
	var p := game.gsm.game_state.players[0]
	if pending.kind=="take_prize":
		var layer := board_ribbon("选择 %d 张奖赏卡" % int(pending.get("count",1)),520,p.get_prize_layout().size()>6)
		for i in p.get_prize_layout().size():
			var pick := button(layer,"已领取",Rect2(17+(i%6)*85,588+(i/6)*118,77,105),prize.bind(i))
			if p.get_prize_at_slot(i) and (game.native == null or game.native.allows(0,"take_prize",{"slot":i})):
				var card:=p.get_prize_at_slot(i)
				art(pick,texture(card.card_data) if card.face_up else back,Rect2(0,0,77,105))
			else: pick.disabled=true

func prize(index: int) -> void:
	if game.act("prize",0,index):
		message="奖赏加入手牌 · %s" % game.gsm.game_state.players[0].hand.back().get_name()
		refresh()

func replace_slot(slot: PokemonSlot) -> void:
	if game.act("promote",0,0,slot):
		message="%s 上场" % slot.get_pokemon_name()
		refresh()

func ai_step() -> void:
	if busy or log_open: return
	if game.gsm.game_state.phase==GameState.GamePhase.SETUP:
		var prompt:=game.gsm.get_pending_decision_snapshot()
		if prompt.get("owner_player_index")!=1: return
		if prompt.kind=="choose_starting_player" and coin_revealed: choose_first(1,false)
		return
	var a := game.opponent_action()
	if a.is_empty(): return
	match a.kind:
		"bench":
			if game.act("bench",1,a.card): message="对手将%s放入备战区" % a.card.get_name()
		"evolve":
			if game.act("evolve",1,a.card,a.slot): fly_to_slot(a.card,a.slot,1)
			return
		"trainer":
			if game.act("declare_trainer",1,a.card):
				message="对手使用了%s" % a.card.get_name()
		"trainer_target":
			if game.apply_ai_action(1,a):
				message="对手使用了%s" % a.card.get_name()
		"declare":
			game.act("declare_"+a.action,1,a.get("card",a.get("index",0)),a.get("slot"))
		"effect_choice":
			finish_effect_choice(a.token,a.choices,1)
			return
		"retreat":
			if game.act("retreat",1,0,a.slot,a.choices): message="对手撤退并派出%s" % a.slot.get_pokemon_name()
		"energy":
			if game.act("attach",1,a.card,a.slot): message=""
		"granted_attack":
			attack(1,a.index,true)
			return
		"attack":
			attack(1,a.index)
			return
		"end":
			game.act("end",1)
			message="对手结束回合，轮到你了"
		"prize":
			game.act("prize",1,a.index)
			message="对手领取一张奖赏卡"
		"replace":
			game.act("promote",1,0,a.slot)
			message="对手派出%s" % a.slot.get_pokemon_name()
	if a.kind=="energy": fly_to_slot(a.card,a.slot,1)
	elif a.kind=="bench": fly_to_slot(a.card,game.gsm.game_state.players[1].bench.back(),1)
	else: refresh()

func pointer(at: Vector2,pressed: bool) -> void:
	var event:=InputEventMouseButton.new()
	event.position=at
	event.global_position=at
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=pressed
	get_viewport().push_input(event,true)

func test_drag(card: CardInstance, to: Vector2, folder: String, capture_name := "") -> void:
	await get_tree().process_frame
	var start: Vector2=hand_buttons[card].get_global_rect().get_center()
	pointer(start,true)
	for pos: Vector2 in [start+Vector2(0,-28),to]:
		var motion:=InputEventMouseMotion.new()
		motion.position=pos
		motion.global_position=pos
		motion.relative=pos-start
		motion.button_mask=MOUSE_BUTTON_MASK_LEFT
		get_viewport().push_input(motion,true)
	if not capture_name.is_empty(): await capture(folder,capture_name)
	pointer(to,false)

func capture(folder: String, name_of_frame: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join(name_of_frame+".png"))

func sample_attack(folder: String) -> void:
	for i in 30:
		await capture(folder,"hit_%02d"%i)
		await get_tree().create_timer(.045).timeout

func sample_arrival(folder: String,prefix: String) -> void:
	if DisplayServer.get_name()=="headless": return
	for i in 13:
		await get_tree().create_timer(.06).timeout
		await capture(folder,prefix+"_%02d"%i)

func selfcheck(folder: String) -> void:
	capture_dir=folder
	new_match(true)
	var state := game.gsm.game_state
	var p := state.players[0]
	var checks := {}
	# A single fire energy on the active Litten pays for Bite.
	var litten_slot:=state.players[1].active_pokemon
	state.current_player_index=1
	state.first_player_index=1
	state.turn_number=1
	checks["litten_first_turn_blocked"]=not game.gsm.can_use_attack(1,0) and "先攻" in game.gsm.get_attack_unusable_reason(1,0)
	state.first_player_index=0
	state.turn_number=2
	checks["litten_second_player_bite"]=litten_slot.get_card_data().attacks[0].name=="咬住" and game.gsm.can_use_attack(1,0) and not game.gsm.can_use_attack(1,1)
	state.turn_number=4
	checks["litten_later_bite"]=game.gsm.can_use_attack(1,0)
	state.current_player_index=0
	state.turn_number=5
	confirm_end()
	checks["confirm_when_playable"]=modal.get_child_count()==1 and state.current_player_index==0
	refresh()
	var hp_test:=Health.new()
	hud.add_child(hp_test)
	hp_test.bind(typeface)
	hp_test.update_value(70,70)
	var loss:=hp_test.animate_loss(40)
	var shown: Array[int]=[]
	while loss.is_running():
		if shown.is_empty() or shown.back()!=hp_test.current: shown.append(hp_test.current)
		await get_tree().process_frame
	checks["hp_ticks_by_ten"]=shown==[70,60,50,40] and not hp_test.hurt and hp_test.scale==Vector2.ONE
	checks["60_cards_each"] = game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60
	await get_tree().process_frame
	var pick: Button=hand_buttons[p.hand[0]]
	var touch_at:=pick.get_global_rect().get_center()
	pointer(touch_at,true)
	await get_tree().create_timer(.42).timeout
	pointer(touch_at,false)
	var inspected:=focus.floating.layer as PlainFace
	checks["framed_illustration_only"]=inspected!=null and inspected.artwork.get_width()>=580 and inspected.artwork.get_width()>inspected.artwork.get_height() and texture(p.hand[0].card_data) is ViewportTexture
	checks["move_description_space"]=inspected.move_rows.size()==2 and inspected.move_rows[1].position.y-inspected.move_rows[0].position.y>=inspected.move_rows[0].content_height()
	checks["hold_hand_inspects_without_play"]=focus.visible and not focus.skill_mode and p.bench.size()==1
	await get_tree().create_timer(.22).timeout
	await capture(folder,"inspect")
	var before_yaw:=focus.floating.yaw
	focus.dragging=true
	var motion:=InputEventMouseMotion.new()
	motion.relative=Vector2(45,11)
	focus._input(motion)
	checks["inspection_rotates"]=focus.floating.yaw!=before_yaw
	focus.close_card()
	touch_at=board_buttons[p.bench[0]].get_global_rect().get_center()
	pointer(touch_at,true)
	await get_tree().create_timer(.42).timeout
	pointer(touch_at,false)
	checks["hold_bench_inspects"]=focus.visible and focus.record.name==p.bench[0].get_pokemon_name()
	var litten:=focus.floating.layer as PlainFace
	checks["pocket_litten_art"]=litten.artwork.get_size()==Vector2(616,384)
	await get_tree().create_timer(.22).timeout
	await capture(folder,"litten-05")
	focus.close_card()
	show_moves()
	checks["focus_matches_energy"]=focus.visible and focus.skill_mode and focus.attached.get_child_count()==1 and focus.unused_skill.disabled
	await get_tree().create_timer(.4).timeout
	await capture(folder,"moves")
	focus.close_card()
	var basic:=p.hand[0]
	await test_drag(basic,Vector2(265,202),folder)
	checks["invalid_drag_returns_card"]=basic in p.hand and p.bench.size()==1 and not focus.visible
	var bench_centre: Vector2=board_buttons[p.bench[0]].get_global_rect().get_center()
	await test_drag(basic,bench_centre+Vector2(82,0),folder,"drag-basic")
	checks["drag_plays_once"]=p.bench.size()==2 and basic not in p.hand
	await sample_arrival(folder,"bench")
	while busy: await get_tree().process_frame
	if p.bench.size()<2:
		print("DRAG_CHECK_FAILED ",checks)
		get_tree().quit(1)
		return
	await test_drag(p.hand.back(),board_buttons[p.bench[1]].get_global_rect().get_center(),folder,"drag-energy")
	checks["energy_on_chosen_bench"]=p.bench[1].attached_energy.size()==1 and arrival_slot==p.bench[1]
	await sample_arrival(folder,"energy")
	while busy: await get_tree().process_frame
	new_match(true)
	state=game.gsm.game_state
	p=state.players[0]
	await get_tree().process_frame
	touch_at=hand_buttons[p.hand[0]].get_global_rect().get_center()
	pointer(touch_at,true)
	pointer(touch_at,false)
	checks["tap_plays_without_dialog"]=not focus.visible and p.bench.size()==2
	while busy: await get_tree().process_frame
	checks["bench_from_hand"] = p.bench.size()==2
	await get_tree().process_frame
	touch_at=hand_buttons[p.hand[0]].get_global_rect().get_center()
	pointer(touch_at,true)
	pointer(touch_at,false)
	var target_point: Vector2=board_buttons[p.active_pokemon].get_global_rect().get_center()
	pointer(target_point,true)
	pointer(target_point,false)
	while busy: await get_tree().process_frame
	checks["attach_to_active"] = p.active_pokemon.attached_energy.size()==2
	if DisplayServer.get_name()!="headless":
		await get_tree().create_timer(.55).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(folder.path_join("midgame.png"))
	select_hand(p.hand[0])
	checks["second_energy_rejected"] = selected_energy==null
	testing=false
	show_moves()
	checks["both_attacks_available"]=not focus.unused_skill.disabled
	focus.unused_skill.pressed.emit()
	while busy: await get_tree().process_frame
	checks["second_attack_commits"]=game.last_damage==20
	for i in 300:
		if player_input(): break
		await get_tree().create_timer(.04).timeout
	checks["automatic_opponent_handoff"] = player_input() and state.turn_number==7
	testing=true
	new_match(true)
	var first_state:=game.gsm.game_state
	var first_player:=first_state.players[0]
	first_state.turn_number=1
	first_state.energy_attached_this_turn=true
	for card: CardInstance in first_player.hand.duplicate():
		if card.is_energy():
			first_player.hand.erase(card)
			first_player.discard_card(card)
	checks["optional_bench_available"]=game.can_bench(0,first_player.hand[0])
	confirm_end()
	checks["direct_end_without_action"]=first_state.current_player_index==1 and modal.get_child_count()==0
	new_match()
	state=game.gsm.game_state
	p=state.players[0]
	var copies: Dictionary={}
	for card in p.deck:
		var uid:=card.card_data.get_uid()
		copies[uid]=int(copies.get(uid,0))+1
	checks["deck_mix"]=copies.size()==11 and copies.get("CSM1DC_FIR")==12 and copies.get("CSM1DC_GRA")==12 and copies.values().count(4)==9
	var shake:=Coin.new()
	add_child(shake)
	shake.hide()
	shake.sample_acceleration(Vector3(0,9.8,0),.7)
	shake.sample_acceleration(Vector3(23,9.8,0),.02)
	shake.sample_acceleration(Vector3(0,9.8,0),.11)
	shake.sample_acceleration(Vector3(-23,9.8,0),.02)
	checks["deliberate_shake_starts_coin"]=shake.tossing
	shake.queue_free()
	var first_choice:=game.gsm.get_pending_decision_snapshot()
	checks["opening_choice"]=first_choice.get("kind")=="choose_starting_player" and p.deck.size()==60 and p.hand.is_empty()
	var coin:=modal.get_child(0) as Coin
	await get_tree().create_timer(.23).timeout
	await capture(folder,"coin-ready")
	coin.sample_acceleration(Vector3(0,9.8,0),.5)
	coin.sample_acceleration(Vector3(0,10,0),.4)
	checks["gentle_motion_ignored"]=not coin.tossing
	var center:=coin.get_global_rect().get_center()
	pointer(center,true)
	pointer(center+Vector2(0,-115),false)
	checks["swipe_starts_coin"]=coin.tossing
	await get_tree().create_timer(.46).timeout
	await capture(folder,"coin-air")
	while not coin_revealed: await get_tree().process_frame
	if first_choice.owner_player_index==0: choose_first(0,true)
	else: ai_step()
	while busy: await get_tree().process_frame
	checks["opening_hand"]=p.hand.size()>=7 and not p.active_pokemon
	await capture(folder,"opening")
	for card: CardInstance in p.hand.duplicate():
		if not card.is_basic_pokemon() or p.bench.size()>=5: continue
		await get_tree().process_frame
		var zone:=setup_zone()
		await test_drag(card,(zone[0]+zone[2])*.5,folder)
		while busy: await get_tree().process_frame
		if p.active_pokemon: break
	if not p.active_pokemon:
		print("OPENING_DRAG_FAILED")
		get_tree().quit(1)
		return
	finish_opening()
	checks["six_prizes_each"]=state.turn_number==1 and p.prizes.size()==6 and state.players[1].prizes.size()==6
	checks["both_revealed"]=p.active_pokemon.get_top_card().face_up and state.players[1].active_pokemon.get_top_card().face_up
	var own_turns := 0
	var ai_attacks := 0
	var picked := 0
	var promoted := 0
	for step in 550:
		if state.is_game_over(): break
		var before := game.gsm.get_pending_decision_snapshot()
		if not before.is_empty() and before.owner_player_index==0:
			if before.kind=="take_prize":
				for i in p.get_prize_layout().size():
					if p.get_prize_at_slot(i):
						prize(i)
						picked+=1
						break
			elif before.kind=="send_out":
				var pick_slot: PokemonSlot=before.bench[0]
				var spot: Vector2=board_buttons[pick_slot].get_global_rect().get_center()
				pointer(spot,true)
				pointer(spot,false)
				promoted+=1
			else: break
		elif state.current_player_index==1 or not before.is_empty():
			var a:=game.opponent_action()
			if a.is_empty(): break
			if a.kind=="attack": ai_attacks+=1
			ai_step()
			while busy: await get_tree().process_frame
		else:
			for card: CardInstance in p.hand.duplicate():
				if card.is_basic_pokemon() and game.can_bench(0,card):
					select_hand(card)
					while busy: await get_tree().process_frame
				elif card.is_energy() and game.can_attach(0,card):
					select_hand(card)
					var target := p.active_pokemon
					if target.attached_energy.size()>=2 and not p.bench.is_empty(): target=p.bench[0]
					select_slot(target)
					while busy: await get_tree().process_frame
			var best := -1
			for i in p.active_pokemon.get_card_data().attacks.size():
				if game.can_attack(0,i): best=i
			own_turns+=1
			if best>=0: await attack(0,best)
			else: end_player_turn()
	checks["played_from_opening"] = own_turns>=1
	checks["opponent_played"] = state.turn_number>=2
	checks["terminal_result"] = state.winner_index in [0,1] and not state.win_reason.is_empty()
	await capture(folder,"completed-battle")
	print("FULL_MATCH turns=",state.turn_number," winner=",state.winner_index," reason=",state.win_reason," prizes_left=",p.prizes.size(),"/",state.players[1].prizes.size())
	checks["game_over"] = state.is_game_over()
	checks["conserved"] = game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60
	for again: Button in modal.find_children("*","Button",true,false):
		if again.text=="再来一局":
			var at:=again.get_global_rect().get_center()
			pointer(at,true)
			pointer(at,false)
			break
	checks["replay_fresh_shuffle"]=game.gsm.game_state.turn_number==0 and game.gsm.game_state.players[0].deck.size()==60 and game.gsm.get_pending_decision_snapshot().get("kind")=="choose_starting_player"
	print("MIDGAME_CHECK ",JSON.stringify(checks)," player_turns=",own_turns," ai_attacks=",ai_attacks)
	get_tree().quit(1 if checks.values().has(false) else 0)

func play_trainer(card: CardInstance,source: PokemonSlot=null) -> void:
	var kind: String={"Tool":"tool","Stadium":"play_stadium"}.get(card.card_data.card_type,"trainer")
	if not game.act("declare_"+kind,0,card):
		message="当前无法使用这张牌，请检查回合限制、费用和合法目标"
	elif effect_choices.is_energy_transfer():
		message=""
		if source!=null:
			effect_choices.sync()
			effect_choices.pick_slot(source)
			return
	else:
		message="使用"+card.get_name()
	refresh()

func transfer_origin(slot: PokemonSlot) -> Rect2:
	var rect:=table.bounds(planes[slot_index(slot,0)])
	return Rect2(rect.position.x+2,rect.end.y-18,27,27)

func lift_transfer_energy(slot: PokemonSlot,energy: CardInstance) -> void:
	refresh()
	var rect:=transfer_origin(slot)
	var icon:=art(hud,energy_icons.get(energy.card_data.energy_provides,energy_icons["C"]),rect)
	icon.name="TransferEnergy"
	var tween:=icon.create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tween.tween_property(icon,"position",rect.position-Vector2(0,31),.31)
	tween.tween_property(icon,"modulate:a",0.,.31).set_delay(.14)
	tween.chain().tween_callback(icon.queue_free)

func animate_shuffles(sides: Array[int]) -> void:
	busy=true
	var shuffled_game:=game
	render_board()
	var shuffle:=create_tween().set_parallel()
	for side in sides:
		table.animate_shuffle(piles[(1-side)*2],game.gsm.game_state.players[side].deck.size(),shuffle)
	await shuffle.finished
	if game!=shuffled_game: return
	busy=false
	refresh()

func animate_draws(drawn: Array,side: int) -> void:
	busy=true
	render_board()
	var flight:=create_tween()
	var source:=table.bounds(piles[2 if side==0 else 0])
	var hand: Array=game.gsm.game_state.players[side].hand
	for card: CardInstance in drawn:
		var landing: Control=hand_buttons.get(card) if side==0 else null
		if side==1:
			var index:=hand.find(card)
			for node in hud.get_children():
				if node.get_meta("enemy_hand_index",-1)==index: landing=node; break
		var target:=landing.get_global_rect() if landing else Rect2(327,55,65,90)
		target.position.x=clampf(target.position.x,12,430)
		if landing: landing.modulate.a=0.
		var sprite:=art(modal,texture(card.card_data) if side==0 else back,source)
		sprite.set_meta("draw_side",side)
		sprite.hide()
		flight.tween_callback(sprite.show)
		var lifted:=source.position-Vector2(0,30)
		flight.tween_property(sprite,"position",lifted,.085).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		flight.tween_property(sprite,"position",target.position,.225).set_trans(Tween.TRANS_SINE)
		flight.parallel().tween_property(sprite,"size",target.size,.225)
		flight.tween_callback(sprite.hide)
		if landing: flight.tween_callback(landing.set_modulate.bind(Color.WHITE))
	flight.tween_callback(func(): busy=false; refresh())

func begin_retreat() -> void:
	if not player_input(): return
	var state := game.gsm.game_state
	if not game.can_retreat(0): return
	var p := state.players[0]
	var cost := game.gsm.effect_processor.get_effective_retreat_cost(p.active_pokemon,state)
	field_choice={"kind":"retreat", "slots":p.bench.duplicate(), "choices":[]}
	if cost==0:
		message="选择发光的备战宝可梦换上战斗场"
		refresh()
		return
	choose_retreat_energy(cost)

func choose_retreat_energy(cost: int) -> void:
	var layer := board_ribbon("撤退 · 选择提供 %d 个能量的卡牌" % cost,470,true)
	var energies: Array[CardInstance] = game.gsm.game_state.players[0].active_pokemon.attached_energy
	var scroll := ScrollContainer.new()
	layer.add_child(scroll)
	scroll.position=Vector2(30,535)
	scroll.size=Vector2(480,95)
	var row := HBoxContainer.new()
	scroll.add_child(row)
	for i in energies.size():
		var pick := Button.new()
		pick.text=("✓ " if i in field_choice.choices else "")+energies[i].get_name()
		pick.custom_minimum_size=Vector2(144,65)
		row.add_child(pick)
		pick.pressed.connect(func():
			if i in field_choice.choices: field_choice.choices.erase(i)
			elif field_choice.choices.size()<cost: field_choice.choices.append(i)
			choose_retreat_energy(cost)
		)
	button(layer,"取消",Rect2(40,660,180,48),cancel_energy)
	var confirm := button(layer,"选择上场宝可梦",Rect2(242,660,260,48),func(): message="选择发光的备战宝可梦换上战斗场"; refresh())
	var provided:=0
	for i: int in field_choice.choices: provided+=game.gsm.effect_processor.get_energy_colorless_count(energies[i],game.gsm.game_state)
	confirm.disabled=provided<cost
	for i: int in field_choice.choices:
		if provided-game.gsm.effect_processor.get_energy_colorless_count(energies[i],game.gsm.game_state)>=cost: confirm.disabled=true

func focus_action(index: int) -> void:
	if index<0 or index>=focus_actions.size(): return
	var action: Dictionary=focus_actions[index]
	if action.kind=="attack": attack(0,action.index)
	elif action.kind=="hand_ability":
		game.act("declare_hand_ability",0,action.card)
		refresh()
	else: perform_field_ability(action)

func field_ability(slot: PokemonSlot,index: int) -> Dictionary:
	var state:=game.gsm.game_state
	var processor:=game.gsm.effect_processor
	var action:={"kind":"ability","slot":slot,"index":index,"allowed":false,"reason":"对手的宝可梦"}
	if slot.get_top_card().owner_index!=0: return action
	var ability:=processor.get_ability_effect(slot,index,state)
	if ability!=null and ability.has_method("get_granted_attacks_for_target") and slot==state.players[0].active_pokemon:
		action.kind="granted_menu"
		action.allowed=not processor.get_granted_attacks(slot,state).is_empty()
		action.reason="" if action.allowed else "弃牌区没有可用的基础宝可梦招式"
	else:
		action.allowed=processor.can_use_ability(slot,state,index)
		action.reason=processor.get_ability_unusable_reason(slot,state,index)
	return action

func perform_field_ability(action: Dictionary) -> void:
	if not action.allowed or not player_input(): return
	if action.kind=="granted_menu": show_granted_attacks(action.slot)
	else:
		game.act("declare_ability",0,action.index,action.slot)
		refresh()

func preview_card(parent: Control,cd: CardData,action:=Callable()) -> Control:
	var view:=preload("res://CardInspect.gd").new()
	parent.add_child(view)
	var record: Dictionary=records[cd.get_uid()]
	var face: Control=preload("res://LayeredFace.gd").new() if record.has("full_print") or record.get("full_art",false) else (preload("res://EnergyFace.gd").new() if record.card_type=="Basic Energy" else PlainFace.new())
	view.setup(record,face,typeface)
	if action.is_valid(): button(view,"发动复原",Rect2(171,1010,198,57),action)
	return view

func card_sheet(title: String,compact:=false) -> Control:
	clear(modal)
	var sheet:=preload("res://CardSheet.gd").new()
	modal.add_child(sheet)
	sheet.setup(self,title,compact)
	return sheet

func show_discard(side: int) -> void:
	if not player_input(): return
	var sheet:=card_sheet("我方弃牌区" if side==0 else "对手弃牌区")
	var cards:=game.gsm.game_state.players[side].discard_pile
	if cards.is_empty(): caption(sheet,"弃牌区为空",Rect2(25,520,490,60),20,true)
	for i in range(cards.size()-1,-1,-1):
		var card: CardInstance=cards[i]
		var usable: bool=side==0 and game.gsm.can_use_a_discard_ability(side,card)
		var label:=("复原 · " if usable else "")+card.get_name()
		var revive:=func():
			game.act("declare_discard_ability",0,i)
			refresh()
		sheet.add_card(card.card_data,label,0,true,sheet.inspect.bind(card.card_data,revive if usable else Callable()))

	button(sheet,"返回牌桌",Rect2(170,1050,200,54),refresh)

func show_granted_attacks(slot: PokemonSlot) -> void:
	refresh()
	var layer:=board_ribbon("暗影狩猎 · 选择招式",560,true)
	var scroll:=ScrollContainer.new()
	layer.add_child(scroll)
	scroll.position=Vector2(24,625); scroll.size=Vector2(492,400)
	var list:=VBoxContainer.new()
	scroll.add_child(list)
	var attacks:=game.gsm.effect_processor.get_granted_attacks(slot,game.gsm.game_state)
	for i in attacks.size():
		var move: Dictionary=attacks[i]
		var pick:=Button.new()
		list.add_child(pick)
		pick.custom_minimum_size=Vector2(470,65)
		pick.text=str(move.get("display_label",move.name))
		for state_name in ["font_color","font_hover_color","font_pressed_color","font_disabled_color","font_focus_color"]: pick.add_theme_color_override(state_name,Color.TRANSPARENT)
		var shown:=move.duplicate(true)
		shown.name=str(move.get("display_label",move.name))
		shown.text=""
		if not str(move.get("damage","")).is_empty(): shown.preview_damage=game.gsm.get_granted_preview_damage(0,move)
		var row:=preload("res://MoveRow.gd").new()
		pick.add_child(row)
		row.position=Vector2(8,8)
		row.size=Vector2(454,49)
		row.ruled=false
		row.bind(shown,false,typeface,preload("res://LayeredFace.gd").ENERGY)
		pick.add_theme_font_size_override("font_size",18)
		pick.disabled=not game.gsm.rule_validator.can_use_granted_attack(game.gsm.game_state,0,slot,move,game.gsm.effect_processor)
		pick.tooltip_text=game.gsm.rule_validator.get_granted_attack_unusable_reason(game.gsm.game_state,0,slot,move,game.gsm.effect_processor)
		pick.pressed.connect(func(): attack(0,i,true))
	button(layer,"返回牌桌",Rect2(180,1070,180,48),refresh)

func finish_effect_choice(token: int,indices: Array,side:=0) -> void:
	var previous: RefCounted=game.interaction
	var transfer: Dictionary=effect_choices.step() if side==0 and effect_choices.is_energy_transfer() else {}
	var source: PokemonSlot=effect_choices.transfer_source
	if not game.act("effect_choice",side,token,null,indices):
		message="选择已失效，请重新选择"
		refresh()
		return
	if source!=null and not transfer.is_empty():
		var pair: Array=indices[0]
		var energy: CardInstance=transfer.source_items[pair[0]]
		var recipient: PokemonSlot=transfer.target_items[pair[1]]
		if energy in recipient.attached_energy:
			message="能量已转移"
			hand_origin=transfer_origin(source)
			fly_to_slot(energy,recipient,0)
			return
	if previous!=null and previous.kind in ["attack","granted_attack"] and previous!=game.interaction and not pending_attack_visual.is_empty():
		var visual:=pending_attack_visual.duplicate()
		pending_attack_visual.clear()
		animate_attack(visual)
	else: refresh()
