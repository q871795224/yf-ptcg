extends Control

const Adventure=preload("res://AdventureRoom.gd")
var route_edit:=false
const Face=preload("res://LayeredFace.gd")
const Board=preload("res://Board.gd")
const MovePreviewBoard=preload("res://MovePreviewBoard.gd")
const Packs=preload("res://PackCollection.gd")
const ADVENTURE_DECK:="user://a-adventure-deck-v1.save"
var packs: Packs
var adventure_edit:=false
const Store=preload("res://LocalStore.gd")
const NAVY:=Color("#344759")
const PAPER:=Color("#e8f2f6")
const TEAL:=Color("#477998")
const CollectionScroll=preload("res://CollectionScroll.gd")
const CollectionGrid=preload("res://CollectionGrid.gd")
const CollectionOrder=preload("res://CollectionOrder.gd")
const COLLECTION_PAGE_SIZE:=9
const GX_PRIZE_RULE := "当宝可梦GX【昏厥】时，对手可拿取2张奖赏卡。"
const GX_ATTACK_REMINDER := "[对战中，己方的GX招式只能使用1次。]"
var page:=Control.new()
var overlay:=Control.new()
var board: Board
var catalog: Array
var collection_groups: Array
var collection_page:=0
var versions: Dictionary={}
var presets: Array
var chosen_preset: Dictionary={}
var inspector: SubViewportContainer
var original:=false
var by_id: Dictionary={}
var library: Dictionary
var working: Dictionary={}
var editing:=""
var dirty:=false
var term:=""
var kind:="全部类别"
var element:="全部属性"
var subset:="全部卡牌"
var card_tag:="全部标签"
var matches_list: Array=[]
var entries: Control
var status: Label
var deck_button: Button
var panel_title: FontVariation
var scene_name:="home"
var named: LineEdit
var updater:=preload("res://AppUpdater.gd").new()
var update_visible:=false
var update_progress: Label
var update_tick:=0.0
var gallery_editing := false
var deck_mode := "library"
var detail_editable := false
var detail_in_deck := false
var detail_return: Callable
var gallery_scroll: ScrollContainer
var deck_scroll := 0
var draft_name := ""
var image_cache: Dictionary = {}
const SUPPORTER_REMINDER := "在自己的回合只可以使用1张支援者卡。"

func _ready() -> void:
	var theme_local:=Theme.new()
	theme_local.default_font=preload("res://assets/font.ttf")
	theme=theme_local
	panel_title=FontVariation.new()
	panel_title.base_font=theme_local.default_font
	panel_title.variation_embolden=.65
	catalog=preload("res://LaunchCatalog.gd").gallery()
	collection_groups=CollectionOrder.groups(catalog)
	for c: Dictionary in catalog:
		by_id[c.id]=c
		if not versions.has(c.group): versions[c.group]=[]
		versions[c.group].append(c)
	packs=Packs.new(catalog)
	presets=JSON.parse_string(FileAccess.get_file_as_string("res://presets.json"))
	library=Store.read(Store.DECKS)
	if not library.has("lists"): library={"lists":{},"active":""}
	for layer in [page,overlay]:
		add_child(layer)
		layer.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		layer.mouse_filter=MOUSE_FILTER_IGNORE
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--match-check="):
			launch({},false)
			return
	add_child(updater)
	updater.changed.connect(func():
		if update_visible: show_update()
	)
	home()

func reset(node: Control) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()

func place(parent: Control,node: Control,x: float,y: float,w: float,h: float) -> void:
	parent.add_child(node)
	node.position=Vector2(x,y)
	node.size=Vector2(w,h)

func surface(parent: Control,color: Color,x: int,y: int,w: int,h: int) -> ColorRect:
	var item:=ColorRect.new()
	item.color=color
	item.mouse_filter=MOUSE_FILTER_IGNORE
	place(parent,item,x,y,w,h)
	return item

func label(parent: Control,value: String,x: int,y: int,w: int,h: int,px: int,color:=NAVY,strong:=false) -> Label:
	var item:=Label.new()
	item.text=value
	item.clip_text=true
	item.add_theme_font_size_override("font_size",px)
	item.add_theme_color_override("font_color",color)
	if strong: item.add_theme_font_override("font",panel_title)
	place(parent,item,x,y,w,h)
	return item

func skin(fill: Color,rad:=12) -> StyleBoxFlat:
	var style:=StyleBoxFlat.new()
	style.bg_color=fill
	style.set_corner_radius_all(rad)
	return style

func style_button(item: Button,primary:=false) -> void:
	for state in ["normal","hover","pressed","disabled"]:
		var color:=TEAL if primary else Color("#ffffffd9")
		if state=="pressed" or state=="hover": color=color.darkened(.1)
		if state=="disabled": color=Color("#d9e4eb")
		item.add_theme_stylebox_override(state,skin(color))
		item.add_theme_color_override("font_color" if state=="normal" else "font_"+state+"_color",Color("#8d9999") if state=="disabled" else (Color.WHITE if primary else NAVY))
	item.add_theme_font_size_override("font_size",19)
	item.focus_mode=Control.FOCUS_NONE

func button(parent: Control,value: String,x: int,y: int,w: int,h: int,act: Callable,primary:=false) -> Button:
	var item:=Button.new()
	item.text=value
	style_button(item,primary)
	place(parent,item,x,y,w,h)
	item.pressed.connect(act)
	return item

func picture(parent: Control,tex: Texture2D,x: int,y: int,w: int,h: int,cover:=false) -> TextureRect:
	var item:=TextureRect.new()
	item.mouse_filter=MOUSE_FILTER_IGNORE
	item.texture=tex
	item.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	item.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	place(parent,item,x,y,w,h)
	return item

func style_input(field: LineEdit) -> void:
	var background:=skin(Color("#ffffffd9"),16)
	background.content_margin_left=12
	field.add_theme_stylebox_override("normal",background)
	field.add_theme_color_override("font_color",NAVY)
	field.add_theme_color_override("font_placeholder_color",Color("#526666"))
	field.add_theme_color_override("caret_color",TEAL)
	field.add_theme_font_size_override("font_size",20)

func resume_match() -> void:
	var saved:=Store.read(Store.BATTLE)
	if not saved.has("seed") or not saved.get("actions") is Array or not saved.get("deck") is Dictionary:
		var body:=dialog("存档无法读取",310)
		button(body,"返回自由对战",28,155,395,58,free_battle_menu)
		return
	launch(saved,true)

const HOME_ART:=[
	preload("res://assets/CSM1DC_028-art.png"),
	preload("res://assets/CSM1DC_022-art.png"),
	preload("res://assets/CSM1DC_001-art.png"),
	preload("res://assets/CSM1DC_043-art.png"),
]
const HOME_ART_FOCUS:=[.50,.50,.63,.38]
var home_intro_played:=false

func home_crop(index: int) -> Texture2D:
	var art: Texture2D=HOME_ART[index]
	var extent:=Vector2(float(art.get_height())*540./656.,art.get_height())
	var left:=clampf(art.get_width()*HOME_ART_FOCUS[index]-extent.x*.5,0.,art.get_width()-extent.x)
	var crop:=AtlasTexture.new()
	crop.atlas=art
	crop.region=Rect2(Vector2(left,0),extent)
	crop.filter_clip=true
	return crop

func home() -> void:
	scene_name="home"
	route_edit=false
	adventure_edit=false
	gallery_editing=false
	reset(page)
	reset(overlay)
	var background:=Color("#edf5ef")
	surface(page,background,0,0,540,1200)
	var hero:=picture(page,home_crop(0),0,0,540,656,true)
	var incoming:=picture(page,home_crop(1),0,0,540,656,true)
	incoming.modulate.a=0.
	var fade:=Gradient.new()
	fade.offsets=PackedFloat32Array([0.,.57,1.])
	fade.colors=PackedColorArray([Color(background,0.),Color(background,.38),background])
	var gradient:=GradientTexture2D.new()
	gradient.gradient=fade
	gradient.fill_to=Vector2(0,1)
	var blend:=picture(page,gradient,0,492,540,165)
	blend.stretch_mode=TextureRect.STRETCH_SCALE
	var carousel:=Timer.new()
	carousel.wait_time=6.5
	hero.add_child(carousel)
	carousel.timeout.connect(func():
		var current:=int(hero.get_meta("slide",0))
		var next:=posmod(current+1,HOME_ART.size())
		incoming.texture=home_crop(next)
		var transition:=hero.create_tween()
		transition.tween_property(incoming,"modulate:a",1.,.68).set_trans(Tween.TRANS_SINE)
		transition.tween_callback(func():
			hero.texture=incoming.texture
			hero.set_meta("slide",next)
			incoming.modulate.a=0.))
	carousel.start()
	label(page,"宝可梦卡牌对战",34,639,480,72,47,Color("#203e3b"),true)
	var actions: Array[Button]=[]
	var adventure:=button(page,"训练家冒险",36,745,468,80,adventure_room.bind(true),true)
	for state in ["normal","hover","pressed"]:
		var color:=Color("#266855") if state=="normal" else Color("#215b4a")
		adventure.add_theme_stylebox_override(state,skin(color,18))
	adventure.add_theme_font_size_override("font_size",28)
	actions.append(adventure)
	actions.append(button(page,"自由对战",36,844,468,64,free_battle_menu))
	actions.append(button(page,"卡牌图鉴",36,925,224,64,gallery))
	actions.append(button(page,"开包",280,925,224,64,pack_room))
	actions.append(button(page,"检查更新",36,1029,224,55,func():
		update_visible=true
		show_update()
		updater.check_update()
	))
	actions.append(button(page,"退出游戏",280,1029,224,55,func(): get_tree().quit()))
	label(page,"版本 "+str(updater.config.get("version_name","")),38,1112,462,34,16,TEAL)
	if not home_intro_played:
		home_intro_played=true
		for i in actions.size():
			actions[i].modulate.a=0.
			actions[i].create_tween().tween_property(actions[i],"modulate:a",1.,.29).set_delay(.07*i).set_trans(Tween.TRANS_SINE)

func free_battle_menu() -> void:
	scene_name="free_battle"
	reset(page)
	reset(overlay)
	collection_background(page,"自由对战",home)
	var panel:=collection_panel(page,24,156,492,172)
	var active:=str(library.active)
	label(panel,"当前出战牌组",27,29,438,40,20,TEAL)
	label(panel,"火草练习牌组" if active.is_empty() else active,27,77,438,56,27,NAVY,true)
	var last:=button(page,"继续对战",32,388,476,73,resume_match,true)
	last.disabled=not FileAccess.file_exists(Store.BATTLE)
	button(page,"开始新对战",32,496,476,63,begin)

func adventure_room(from_home:=false, pack_coins:=0) -> void:
	route_edit=false
	adventure_edit=false
	gallery_editing=false
	var room:=show_adventure_room(from_home)
	if pack_coins>0:
		room.credit(0,pack_coins)

func show_adventure_room(from_home:=false) -> Adventure:
	reset(page)
	reset(overlay)
	scene_name="adventure"
	var room:=Adventure.new()
	place(page,room,0,0,540,1200)
	room.setup(self,from_home)
	return room

func edit_route_deck() -> void:
	route_edit=true
	adventure_edit=true
	working=packs.state.adventure.deck.duplicate()
	editing="冒险出战牌组 %d"%int(packs.state.adventure.get("slot",1))
	draft_name=editing
	dirty=false
	deck_scroll=0
	edit_deck()

func choose_route_deck() -> void:
	var room: Control=page.get_child(0)
	if not dirty:
		room.deck_slots()
		return
	var body:=dialog("保存牌组修改？",330)
	room.modal_back=edit_deck
	button(body,"继续编辑",24,106,403,52,edit_deck)
	button(body,"不保存",24,183,190,55,func():
		edit_route_deck()
		room.deck_slots()
	)
	button(body,"保存",230,183,197,55,save_list.bind(false,room.deck_slots),true)

func pack_room(reward:=false) -> void:
	scene_name="packs"
	reset(page)
	reset(overlay)
	var room:=preload("res://PackRoom.gd").new()
	place(page,room,0,0,540,1200)
	room.setup(self,packs,reward)

func open_owned_gallery() -> void:
	adventure_edit=false
	gallery_editing=false
	term=""
	kind="全部类别"
	element="全部属性"
	subset="已收藏"
	gallery()

func edit_adventure_deck() -> void:
	adventure_edit=true
	working=Store.read(ADVENTURE_DECK).get("cards",{}).duplicate()
	editing="收藏牌组"
	draft_name=editing
	dirty=false
	deck_scroll=0
	edit_deck()

func owns_route_deck(deck: Dictionary) -> bool:
	for id: String in deck:
		if not by_id.has(id) or deck[id]>packs.deck_copies(by_id[id],true): return false
	return true

func available_copies(card: Dictionary) -> int:
	return packs.deck_copies(card,route_edit)

func begin() -> void:
	if FileAccess.file_exists(Store.BATTLE):
		var body:=dialog("开始新对战",380)
		label(body,"将替换上次未结束的对局。",30,103,404,58,21)
		button(body,"返回",28,213,180,55,func(): reset(overlay))
		button(body,"开始新局",239,213,185,55,func(): launch({},true),true)
	else: launch({},true)

func launch(saved: Dictionary,persist: bool,save_path:=Store.BATTLE) -> void:
	if saved.is_empty() and not str(library.active).is_empty() and (not library.lists.has(library.active) or not deck_ready(library.lists[library.active])):
		var body := dialog("出战牌组需要调整",348)
		label(body,"请在图鉴中检查牌组并重新设为出战。",24,106,410,70,18)
		button(body,"打开图鉴",28,213,395,55,gallery)
		return
	reset(page)
	reset(overlay)
	scene_name="battle"
	board=Board.new()
	board.save_path=save_path
	if save_path==Adventure.BATTLE:
		var run: Dictionary=packs.state.adventure
		board.battle_names=[run.player_name,Adventure.trainer_name(run)]
		board.battle_portraits=[str(run.get("player_portrait","red")),Adventure.trainer_portrait(run)]
	board.local_game=persist
	board.resume_data=saved
	if library.lists.has(library.active): board.chosen_deck=counts_by_uid(library.lists[library.active])
	board.leave_board.connect(leave)
	add_child(board)
	board.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	if not board.game.restored:
		leave()
		var body:=dialog("无法恢复这局对战",348)
		label(body,"可以返回主菜单开始新局。",30,110,400,45,19)
		button(body,"返回",30,204,392,55,func(): reset(overlay))

func leave() -> void:
	var from_route:=is_instance_valid(board) and board.save_path==Adventure.BATTLE
	if is_instance_valid(board):
		remove_child(board)
		board.queue_free()
		board=null
	if from_route: adventure_room()
	else: home()

func dialog(title: String,height: int,width:=452) -> Panel:
	reset(overlay)
	var shade:=surface(overlay,Color("#112b40b8"),0,0,540,1200)
	shade.mouse_filter=MOUSE_FILTER_STOP
	var body:=Panel.new()
	body.add_theme_stylebox_override("panel",skin(PAPER,20))
	place(shade,body,(540-width)*.5,(1200-height)*.5,width,height)
	label(body,title,27,20,398,58,29,NAVY,true)
	return body

func collection_background(parent: Control, title: String, back: Callable, action: String="", act: Callable=Callable()) -> Label:
	var wash := TextureRect.new()
	var gradient := Gradient.new()
	gradient.set_color(0,Color("#edf6f8"))
	gradient.set_color(1,Color("#dbe8f2"))
	var texture := GradientTexture2D.new()
	texture.gradient=gradient
	texture.fill_from=Vector2.ZERO
	texture.fill_to=Vector2.ONE
	wash.texture=texture
	wash.mouse_filter=MOUSE_FILTER_IGNORE
	place(parent,wash,0,0,540,1200)
	button(parent,"‹ 返回",16,27,85,48,back)
	var heading:=label(parent,title,111,28,318 if action.is_empty() else 304,50,29,NAVY,true)
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if not action.is_empty(): button(parent,action,434,27,90,48,act,true)
	var line:=TextureRect.new()
	var spectrum:=Gradient.new()
	spectrum.colors=PackedColorArray([Color("#5ec9c0"),Color("#b7d9d8"),Color("#e4dfad"),Color("#e6b9a9")])
	var strip:=GradientTexture2D.new()
	strip.gradient=spectrum
	line.texture=strip
	line.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	line.mouse_filter=MOUSE_FILTER_IGNORE
	place(parent,line,0,93,540,3)
	return heading

func collection_panel(parent: Control,x: int,y: int,w: int,h: int) -> Panel:
	var panel:=Panel.new()
	var style:=skin(Color("#ffffff94"),22)
	style.set_border_width_all(1)
	style.border_color=Color("#ffffffb8")
	style.shadow_color=Color("#607a9226")
	style.shadow_size=9
	style.shadow_offset=Vector2(0,5)
	panel.add_theme_stylebox_override("panel",style)
	place(parent,panel,x,y,w,h)
	return panel

func collection_tabs(parent: Control, decks: bool) -> void:
	var tabs:=collection_panel(parent,14,114,512,76)
	var album:=button(tabs,"卡牌图鉴",10,10,240,56,gallery,not decks)
	set_tab_icon(album,false)
	var saved:=button(tabs,"我的牌组",261,10,240,56,deck_panel,decks)
	set_tab_icon(saved,true)
	if not decks: deck_button=saved

func set_tab_icon(tab: Button, deck: bool) -> void:
	tab.icon=collection_icon(deck)
	var gap:=10
	tab.add_theme_constant_override("h_separation",gap)
	var text_width:=tab.get_theme_font("font").get_string_size(tab.text,HORIZONTAL_ALIGNMENT_LEFT,-1,tab.get_theme_font_size("font_size")).x
	var inset:=floorf((tab.size.x-text_width-tab.icon.get_width()-gap)*.5)
	for state in ["normal","hover","pressed","disabled"]:
		var style: StyleBox=tab.get_theme_stylebox(state).duplicate()
		style.content_margin_left=inset
		style.content_margin_right=inset
		tab.add_theme_stylebox_override(state,style)

func collection_icon(deck: bool) -> Texture2D:
	var paths:='<rect x="5" y="2" width="15" height="20" rx="2"/><rect x="8" y="6" width="9" height="12" rx="1"/><path d="M2 6v16q0 2 2 2h13"/>'
	if deck: paths='<path d="M3 6l10-4 9 5v15l-10 4-9-5zM3 6l9 5 10-4M12 11v15"/><circle cx="12" cy="17" r="3"/>'
	var image:=Image.new()
	image.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="26" height="28" viewBox="0 0 26 28"><g fill="none" stroke="#91adbf" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">'+paths+'</g></svg>')
	return ImageTexture.create_from_image(image)

func choose(parent: Control,values: Array,selected: String,x: int,w: int,act: Callable) -> void:
	var trigger:=button(parent,selected+"  ⌄",x,280,w,44,func():
		var rows:=ceili(values.size()/3.)
		var body:=dialog(str(values[0]),210+rows*72)
		for i in values.size():
			var value: String=values[i]
			button(body,value,21+(i%3)*139,98+floori(i/3.)*72,131,58,func():
				act.call(value)
				gallery()
			,value==selected)
		button(body,"关闭",135,105+rows*72,180,52,func(): reset(overlay))
	)
	trigger.add_theme_font_size_override("font_size",16)

func gallery() -> void:
	scene_name="gallery"
	reset(overlay)
	reset(page)
	var collected:=subset=="已收藏" and not gallery_editing
	var action:="完成" if gallery_editing else ("组牌" if collected else "")
	collection_background(page,"添加卡牌" if gallery_editing else ("我的收藏" if collected else "自己的卡牌"),edit_deck if gallery_editing else home,action,edit_deck if gallery_editing else edit_adventure_deck)
	if gallery_editing:
		var summary:=collection_panel(page,14,114,512,76)
		label(summary,editing if not editing.is_empty() else "新牌组",17,14,331,48,20,NAVY,true)
		button(summary,"查看牌组",356,13,142,49,edit_deck)
	else: collection_tabs(page,false)
	var search:=LineEdit.new()
	style_input(search)
	search.placeholder_text="搜索卡牌"
	search.text=term
	search.clear_button_enabled=true
	place(page,search,18,211,504,53)
	search.text_changed.connect(func(value: String): term=value.strip_edges(); filter_cards())
	choose(page,["全部类别","宝可梦","训练家"]+CollectionOrder.TRAINERS+["能量"],kind,18,155,func(v): kind=v)
	choose(page,["全部属性"]+CollectionOrder.ELEMENTS,element,182,148,func(v): element=v)
	if gallery_editing:
		choose(page,["全部标签","GX 卡"],card_tag,339,183,func(v): card_tag=v)
		status=null
	else:
		choose(page,["全部卡牌","已收藏"],subset,339,183,func(v): subset=v)
		status=label(page,"",22,1127,496,31,17,TEAL)
		status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	entries=Control.new()
	var top:=336 if gallery_editing else 344
	place(page,entries,14,top,512,1165-top)
	filter_cards()

func card_grid(parent: Control, values: Array, area: Rect2, pick: Callable, counts: Dictionary={}, caption:=Callable()) -> ScrollContainer:
	var scroll:=CollectionScroll.new()
	place(parent,scroll,area.position.x,area.position.y,area.size.x,area.size.y)
	var content:=CollectionGrid.new()
	scroll.add_child(content)
	content.configure(scroll,values,card_tile.bind(pick,counts,caption))
	return scroll

func card_tile(card: Dictionary,pick: Callable,counts: Dictionary,caption:=Callable()) -> Button:
	var item:=Button.new()
	item.custom_minimum_size=Vector2(164,217)
	item.size=Vector2(164,217)
	item.mouse_filter=MOUSE_FILTER_PASS
	item.set_meta("card_id",str(card.id))
	item.tooltip_text=card.name
	item.add_theme_stylebox_override("normal",skin(Color("#ffffff80"),9))
	item.add_theme_stylebox_override("pressed",skin(Color("#bdd4e6"),9))
	item.add_theme_stylebox_override("hover",skin(Color("#ffffffc0"),9))
	item.pressed.connect(pick.bind(card))
	item.ready.connect(thumbnail.bind(item,card))
	var count:=int(counts.get(card.id,0))
	var badge_text:=str(caption.call(card)) if caption.is_valid() else ("×%d"%count if count>0 else "")
	if not badge_text.is_empty():
		var badge:=Panel.new()
		badge.mouse_filter=MOUSE_FILTER_IGNORE
		badge.add_theme_stylebox_override("panel",skin(Color("#3e638f"),11))
		var w:=80 if caption.is_valid() else 52
		place(item,badge,160-w,178,w,32)
		label(badge,badge_text,4,0,w-7,31,18,Color.WHITE,true).mouse_filter=MOUSE_FILTER_IGNORE
	return item

func print_image(key: String,small: bool=false) -> Texture2D:
	var cache_key:=key+("#small" if small else "")
	if image_cache.has(cache_key): return image_cache[cache_key]
	var bytes:=FileAccess.get_file_as_bytes("res://print_art/"+key+".bin")
	var img:=Image.new()
	if img.load_webp_from_buffer(bytes)!=OK:
		push_error("Missing print artwork "+key)
		return null
	if small:
		var ratio:=minf(1.,minf(320./img.get_width(),448./img.get_height()))
		img.resize(maxi(1,roundi(img.get_width()*ratio)),maxi(1,roundi(img.get_height()*ratio)),Image.INTERPOLATE_LANCZOS)
	var texture:=ImageTexture.create_from_image(img)
	# Keep the mobile texture cache bounded while browsing the entire catalog.
	if image_cache.size()>=24: image_cache.erase(image_cache.keys()[0])
	image_cache[cache_key]=texture
	return texture

func make_face(card: Dictionary) -> Face:
	if card.full_art or card.has("collection_print"): return preload("res://LayeredFace.gd").new()
	if card.kind=="能量": return preload("res://EnergyFace.gd").new()
	return preload("res://PlainCardFace.gd").new()

func thumbnail(item: Button,card: Dictionary,rect:=Rect2(4,3,156,211)) -> TextureRect:
	var viewport:=SubViewport.new()
	viewport.disable_3d=true
	viewport.transparent_bg=true
	viewport.size=Vector2i(248,347)
	viewport.size_2d_override=Vector2i(840,1174)
	viewport.size_2d_override_stretch=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	item.add_child(viewport)
	var face:=make_face(card)
	viewport.add_child(face)
	face.size=face.FACE
	face.bind(template_data(card,true),theme.default_font)
	var image:=picture(item,viewport.get_texture(),rect.position.x,rect.position.y,rect.size.x,rect.size.y)
	item.move_child(image,0)
	return image

func filter_cards() -> void:
	matches_list.clear()
	var seen: Dictionary={}
	var owned:=packs.counts() if subset=="已收藏" else {}
	var query:=term.to_lower()
	for c: Dictionary in catalog:
		if kind in ["物品","宝可梦道具","支援者","竞技场"]:
			if c.sub!=kind: continue
		elif kind!="全部类别" and c.kind!=kind: continue
		if element!="全部属性" and c.element!=element: continue
		if gallery_editing and card_tag=="GX 卡" and (c.kind!="宝可梦" or not str(c.name).ends_with("GX")): continue
		if not query.is_empty() and not query in (str(c.name)+" "+str(c.uid)).to_lower(): continue
		if subset=="已收藏" and not owned.has(c.id): continue
		if adventure_edit and available_copies(c)==0: continue
		if not route_edit and subset!="已收藏" and seen.has(c.group): continue
		seen[c.group]=true
		matches_list.append(c)
	if gallery_editing:
		reset(entries)
		gallery_scroll=card_grid(entries,matches_list,Rect2(Vector2.ZERO,entries.size),open_detail)
		gallery_scroll.blocked_by_overlay=overlay
		if matches_list.is_empty(): label(entries,"没有符合条件的卡",106,247,320,80,23)
		return
	gallery_scroll=null
	status.text=("%d 个已收藏版本" if subset=="已收藏" else "%d 种卡牌")%matches_list.size()
	if subset=="已收藏": status.text+="　金币 %d"%int(packs.state.get("coins",0))
	order_collection_matches()
	show_collection_page()

func order_collection_matches() -> void:
	var matching: Dictionary={}
	for card: Dictionary in matches_list: matching[card.id]=true
	matches_list.clear()
	collection_page=0
	for family: Array in collection_groups:
		for card: Dictionary in family:
			if matching.has(card.id): matches_list.append(card)

func show_collection_page() -> void:
	reset(entries)
	if matches_list.is_empty():
		var unowned:=subset=="已收藏" and packs.counts().is_empty()
		label(entries,"还没有开过卡包" if unowned else "没有符合条件的卡",106,247,320,80,23)
		if unowned: button(entries,"去开包",154,338,200,54,pack_room,true)
		return
	var first:=collection_page*COLLECTION_PAGE_SIZE
	var visible:=matches_list.slice(first,first+COLLECTION_PAGE_SIZE)
	var pages:=ceili(matches_list.size()/float(COLLECTION_PAGE_SIZE))
	var counts:=packs.counts() if subset=="已收藏" else {}
	for i in visible.size():
		var tile:=card_tile(visible[i],open_detail,counts)
		place(entries,tile,(i%3)*172,floori(i/3.0)*231,164,217)
	if pages==1: return
	button(entries,"‹ 上页",9,719,125,52,turn_collection_page.bind(-1)).disabled=collection_page==0
	var number:=label(entries,"%d / %d"%[collection_page+1,pages],146,719,220,52,20,NAVY,true)
	number.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	button(entries,"下页 ›",378,719,125,52,turn_collection_page.bind(1)).disabled=collection_page==pages-1

func turn_collection_page(delta: int) -> void:
	collection_page+=delta
	show_collection_page()

func total() -> int:
	var n:=0
	for count: int in working.values(): n+=count
	return n

func counts_by_uid(deck: Dictionary) -> Dictionary:
	var counts: Dictionary={}
	for id: String in deck:
		var uid: String=by_id[id].uid
		counts[uid]=int(counts.get(uid,0))+int(deck[id])
	return counts

func name_count(card: Dictionary) -> int:
	var n:=0
	for id: String in working:
		if by_id[id].name==card.name: n+=working[id]
	return n

func open_detail(card: Dictionary) -> void:
	original=false
	detail_editable=gallery_editing
	detail_in_deck=false
	detail_return=reset.bind(overlay)
	if gallery_editing:
		var previous_scroll:=gallery_scroll.scroll_vertical
		detail_return=func():
			reset(overlay)
			filter_cards()
			gallery_scroll.set_deferred("scroll_vertical",previous_scroll)
	card_detail(card)

func open_deck_card(card: Dictionary) -> void:
	if is_instance_valid(gallery_scroll): deck_scroll=gallery_scroll.scroll_vertical
	original=false
	detail_editable=deck_mode=="edit"
	detail_in_deck=true
	detail_return=func(): deck_contents(detail_editable)
	card_detail(card)

func template_data(card: Dictionary,small: bool=false) -> Dictionary:
	var data: Dictionary=card.rules.duplicate(true)
	data.name=card.name
	data.reverse=card.reverse
	data.rarity=card.rarity
	data.full_art=card.full_art
	if card.has("full_print"): data.full_print=card.full_print
	if card.has("collection_print"):
		data.full_print="res://print_art/"+card.collection_print+".bin"
		data.artwork_texture=print_image(card.collection_print,small)
	data.stage={"1阶进化":"Stage 1","2阶进化":"Stage 2"}.get(card.sub,card.sub)
	data.uid=card.uid
	data.tag=card.sub
	data.card_type="Pokemon" if card.kind=="宝可梦" else ("Basic Energy" if card.sub=="基本能量" else card.kind)
	data.energy_provides=data.energy_type
	if card.has("reference"): data.reference="res://print_art/"+str(card.reference)+".bin"
	for key: String in ["cn_original","cn_url"]:
		if card.has(key): data[key]=card[key]
	if not data.has("full_print") and card.sub!="基本能量" and card.has("artwork"):
		data.artwork_texture=print_image(card.artwork+"-art",small)
	if card.has("foil"):
		data.foil_relief=load("res://assets/foil/"+str(card.foil)+".png")
	var gx:bool=card.kind=="宝可梦" and str(card.name).ends_with("GX")
	if gx:
		for move: Dictionary in data.attacks:
			if str(move.name).ends_with("GX"):
				move.text=str(move.text).trim_suffix(GX_ATTACK_REMINDER).strip_edges()
	data.rule=Face.effect_text(str(data.rule), card.sub)
	if data.rule!="" and (card.kind!="能量" or data.full_art) and not (gx and data.rule==GX_PRIZE_RULE):
		data.attacks.append({"name":"" if card.kind=="训练家" else "规则","cost":"","damage":"","text":data.rule})
	return data

func detail_version(next: Dictionary,reward_view: bool) -> void:
	original=original and (next.has("reference") or next.has("cn_original"))
	card_detail(next,reward_view)

func inspect_card(card: Dictionary) -> Control:
	for child in overlay.get_children():
		if child.get_script()==preload("res://CardInspect.gd"):
			overlay.remove_child(child)
			child.queue_free()
	var view:=preload("res://CardInspect.gd").new()
	overlay.add_child(view)
	view.setup(template_data(card),make_face(card),theme.default_font)
	return view

func card_detail(card: Dictionary,reward_view:=false) -> void:
	var body:=inspect_card(card)
	body.dismissed.connect(func(): if detail_return.is_valid(): detail_return.call())
	var prints: Array=versions[card.group]
	if adventure_edit or (scene_name=="gallery" and subset=="已收藏"):
		prints=prints.filter(func(c): return available_copies(c)>0 if adventure_edit else packs.counts().has(c.id))
		if card not in prints: prints.append(card)
	var idx:=prints.find(card)
	inspector=body.floating
	original=original and body.original.visible
	body.original.set_pressed_no_signal(original)
	if original: body.switch_face(true)
	body.original.toggled.connect(func(value): original=value)
	var prev:=button(body,"‹",24,925,69,54,detail_version.bind(prints[posmod(idx-1,prints.size())],reward_view))
	var next:=button(body,"›",447,925,69,54,detail_version.bind(prints[(idx+1)%prints.size()],reward_view))
	prev.disabled=prints.size()==1
	next.disabled=prev.disabled
	var indicator:=label(body,"版本 %d / %d"%[idx+1,prints.size()],107,925,326,54,21)
	indicator.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label(body,str(card.rarity) if card.playable else str(card.rarity)+" · 对战效果待接入",25,887,480,35,17,TEAL)
	var count:=int(working.get(card.id,0))
	if reward_view:
		var ownership: String="基本能量自由添加" if card.sub=="基本能量" else ("已解锁此版本" if packs.deck_copies(card,true)>0 else "此版本未解锁")
		label(body,ownership,25,992,480,42,20)
	elif adventure_edit:
		var ownership: String
		if card.sub=="基本能量":
			ownership="基本能量自由添加"
		else:
			ownership="已解锁此版本" if available_copies(card)>0 else "此版本未解锁"
		label(body,ownership if gallery_editing else "牌组 %d 张　·　%s"%[count,ownership],25,992,480,42,20)
	elif not gallery_editing and (detail_editable or detail_in_deck): label(body,"本版本 %d 张　·　牌组 %d / 60"%[count,total()],25,992,480,42,20)
	elif not gallery_editing and packs.counts().has(card.id): label(body,"已收藏 %d 张"%int(packs.counts()[card.id]),25,992,480,42,20)
	if detail_editable:
		button(body,"−",26,1064,75,58,change.bind(card,-1)).disabled=count==0
		button(body,"＋",112,1064,75,58,change.bind(card,1),true).disabled=not card.playable or total()>=60 or (adventure_edit and count>=available_copies(card)) or (card.sub!="基本能量" and name_count(card)>=4)
	if scene_name=="gallery" and not (gallery_editing or detail_in_deck or reward_view) and card.kind=="宝可梦":
		button(body,"试放招式",25,1064,166,58,open_move_preview.bind(card))
	button(body,"完成",346,1064,170,58,body.dismiss)

func open_move_preview(card: Dictionary) -> void:
	var uid: PackedStringArray=str(card.uid).rsplit("_",false,1)
	var record: Dictionary=card.rules.merged({
		"name":card.name,"card_type":"Pokemon","set_code":uid[0],"card_index":uid[1]
	},true)
	var preview:=MovePreviewBoard.new()
	preview.selected_card=CardData.from_dict(record)
	preview.selected_face=template_data(card)
	page.hide()
	overlay.hide()
	overlay.process_mode=Node.PROCESS_MODE_DISABLED
	preview.leave_board.connect(func():
		remove_child(preview)
		preview.queue_free()
		page.show()
		overlay.show()
		overlay.process_mode=Node.PROCESS_MODE_INHERIT
	)
	add_child(preview)
	preview.set_anchors_and_offsets_preset(PRESET_FULL_RECT)

func change(card: Dictionary,delta: int) -> void:
	if delta>0 and not card.playable: return
	var count:=int(working.get(card.id,0))+delta
	if delta>0 and adventure_edit and count>available_copies(card): return
	if count<0 or (delta>0 and (total()>=60 or (card.sub!="基本能量" and name_count(card)>=4))): return
	if count==0: working.erase(card.id)
	else: working[card.id]=count
	dirty=true
	card_detail(card)

func deck_panel() -> void:
	adventure_edit=false
	gallery_editing=false
	deck_mode="library"
	reset(overlay)
	collection_background(overlay,"我的牌组",gallery,"新建",func(): switch_deck(""))
	collection_tabs(overlay,true)
	label(overlay,"%d 套牌组"%library.lists.size(),24,214,310,43,19,TEAL)
	button(overlay,"预组库",389,213,130,46,preset_panel)
	var scroll:=CollectionScroll.new()
	place(overlay,scroll,18,282,504,876)
	var stack:=VBoxContainer.new()
	stack.add_theme_constant_override("separation",14)
	stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(stack)
	for key: String in library.lists:
		var deck: Dictionary=library.lists[key]
		var row:=Button.new()
		style_button(row)
		row.custom_minimum_size=Vector2(500,166)
		row.mouse_filter=MOUSE_FILTER_PASS
		row.set_meta("deck_name",key)
		stack.add_child(row)
		row.pressed.connect(switch_deck.bind(key))
		var ids:=deck.keys()
		for i in mini(2,ids.size()):
			var c: Dictionary=by_id[ids[i]]
			thumbnail(row,c,Rect2(16+i*35,18+i*5,87,122))
		label(row,key,163,25,322,43,23,NAVY,true).mouse_filter=MOUSE_FILTER_IGNORE
		var n:=0
		for count: int in deck.values(): n+=count
		label(row,"%d / 60"%n,164,78,158,34,18,TEAL).mouse_filter=MOUSE_FILTER_IGNORE
		if library.active==key:
			label(row,"当前出战",163,115,286,30,16,TEAL,true).mouse_filter=MOUSE_FILTER_IGNORE
	if library.lists.is_empty():
		label(stack,"还没有保存的牌组",0,0,500,150,24).custom_minimum_size=Vector2(500,150)
		var start:=Button.new()
		start.text="从预组开始"
		style_button(start,true)
		start.custom_minimum_size=Vector2(500,64)
		stack.add_child(start)
		start.pressed.connect(preset_panel)

func deck_breakdown() -> String:
	var counts:={"宝可梦":0,"训练家":0,"能量":0}
	for id: String in working:
		var c: Dictionary=by_id[id]
		counts[c.kind]+=int(working[id])
	return "宝可梦 %d     训练家 %d     能量 %d"%[counts["宝可梦"],counts["训练家"],counts["能量"]]

func edit_deck() -> void:
	if route_edit and scene_name=="gallery": show_adventure_room()
	gallery_editing=false
	deck_contents(true)

func deck_contents(edit: bool=false) -> void:
	if route_edit: page.get_child(0).modal_back=Callable()
	deck_mode="edit" if edit else "overview"
	gallery_editing=false
	reset(overlay)
	collection_background(overlay,"编辑牌组" if edit else "牌组总览",leave_deck,"保存" if edit else "编辑",func():
		if edit: save_list(false)
		else: edit_deck()
	)
	named=LineEdit.new()
	style_input(named)
	named.placeholder_text="牌组名称"
	named.text=draft_name
	place(overlay,named,20,116,412,55)
	if edit and adventure_edit:
		named.hide()
		label(overlay,editing,22,113,343,58,27,NAVY,true)
		if route_edit: button(overlay,"切换牌组",384,116,136,53,choose_route_deck)
	elif edit:
		named.text_changed.connect(func(value): draft_name=value; dirty=true)
	else:
		named.hide()
		label(overlay,editing,22,113,420,58,27,NAVY,true)
		button(overlay,"•••",445,118,73,47,deck_actions)
	label(overlay,"%d / 60"%total(),437,181,84,34,19,TEAL,true)
	label(overlay,deck_breakdown(),23,181,407,34,18,TEAL)
	var values: Array=[]
	for category in ["宝可梦","训练家","能量"]:
		for id: String in working:
			if by_id[id].kind==category: values.append(by_id[id])
	gallery_scroll=card_grid(overlay,values,Rect2(14,242,512,817),open_deck_card,working)
	gallery_scroll.set_deferred("scroll_vertical",deck_scroll)
	if values.is_empty(): label(overlay,"从卡池中添加卡牌",126,484,312,60,24,TEAL)
	if edit:
		button(overlay,"添加卡牌",20,1094,500,65,func():
			gallery_editing=true
			term=""
			kind="全部类别"
			element="全部属性"
			subset="全部卡牌"
			card_tag="全部标签"
			gallery()
		,true)
	else:
		var active: bool=library.active==editing
		var activate:=button(overlay,"当前出战牌组" if active else "设为出战",20,1094,500,65,func(): save_list(true),true)
		activate.disabled=active or not deck_ready(working)

func leave_deck() -> void:
	if dirty:
		if is_instance_valid(named): draft_name=named.text
		var body:=dialog("保存牌组修改？",330)
		button(body,"继续编辑",24,106,403,52,edit_deck)
		button(body,"不保存",24,183,190,55,func(): dirty=false; leave_saved_deck())
		button(body,"保存",230,183,197,55,func(): save_list(false),true)
	else: leave_saved_deck()

func leave_saved_deck() -> void:
	if route_edit: adventure_room()
	elif adventure_edit: open_owned_gallery()
	else: deck_panel()

func deck_actions() -> void:
	var body:=dialog("牌组操作",360)
	button(body,"复制牌组",24,105,403,56,func():
		editing+=" 副本"
		while library.lists.has(editing): editing+=" 副本"
		draft_name=editing
		dirty=true
		edit_deck()
	)
	button(body,"重命名",24,179,403,56,edit_deck)
	button(body,"返回",24,253,403,56,func(): deck_contents())

func preset_panel() -> void:
	var body:=dialog("预组库",997)
	label(body,"简中 A 池预组 · 选择后可编辑与设为出战",24,80,408,48,18,TEAL)
	var list:=ScrollContainer.new()
	place(body,list,24,144,404,730)
	var stack:=VBoxContainer.new()
	list.add_child(stack)
	stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for i in range(-1,presets.size()):
		var row:=Button.new()
		style_button(row)
		row.custom_minimum_size.y=78
		row.add_theme_font_size_override("font_size",17)
		stack.add_child(row)
		if i==-1:
			row.text="火草练习　·　可出战"
			row.pressed.connect(switch_deck.bind("@starter"))
		else:
			var item: Dictionary=presets[i]
			var availability := "可出战" if deck_ready(item.cards) else "收藏配方 · 效果待接入"
			row.text=("#%d　"%item.rank if item.rank else "")+item.name+"\n"+availability
			row.pressed.connect(func(): chosen_preset=item; switch_deck("@preset"))
	button(body,"返回",130,901,192,55,deck_panel)

func switch_deck(key: String) -> void:
	if dirty:
		var body:=dialog("放弃当前未保存的编辑？",310)
		button(body,"继续编辑",26,148,184,58,edit_deck)
		button(body,"切换",236,148,184,58,load_list.bind(key),true)
	else: load_list(key)

func load_list(key: String) -> void:
	working={}
	editing=""
	if key=="@preset":
		working=chosen_preset.cards.duplicate()
		editing=chosen_preset.name
		while library.lists.has(editing): editing+=" 副本"
		dirty=true
	elif key=="@starter":
		var spec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data.json"))
		var counts: Dictionary = spec.legacy_deck
		var seen: Dictionary={}
		for c: Dictionary in catalog:
			if counts.has(c.uid) and not seen.has(c.uid):
				seen[c.uid]=true
				working[c.id]=counts[c.uid]
		dirty=true
	elif not key.is_empty():
		editing=key
		working=library.lists[key].duplicate()
		dirty=false
	else: dirty=false
	draft_name=editing
	deck_scroll=0
	deck_contents(key.is_empty() or key.begins_with("@"))

func deck_notice(message: String) -> void:
	var body:=dialog(message,250)
	button(body,"返回牌组",24,132,403,56,func(): deck_contents(deck_mode=="edit"))

func save_list(activate: bool,route_next:=Callable()) -> void:
	if route_edit:
		if not owns_route_deck(working):
			deck_notice("含未解锁的卡牌或基本能量不足")
			return
		if not deck_ready(working):
			deck_notice("出战牌组需满 60 张并符合规则")
			return
		var next:=packs.state.duplicate(true)
		next.adventure.deck=working.duplicate()
		if not packs.commit(next):
			deck_notice("冒险牌组保存失败")
			return
		dirty=false
		if route_next.is_valid(): route_next.call()
		else: adventure_room()
		return
	if adventure_edit:
		if not Store.write(ADVENTURE_DECK,{"cards":working}):
			deck_notice("保存失败，请检查存储空间")
			return
		dirty=false
		open_owned_gallery()
		return
	var key: String=(named.text if is_instance_valid(named) else draft_name).strip_edges()
	draft_name=key
	if key.is_empty() or key=="@starter":
		deck_notice("请填写牌组名称")
		return
	if library.lists.has(key) and editing!=key:
		deck_notice("已有同名牌组，请换个名称")
		return
	if activate and not deck_ready(working):
		deck_notice("牌组需满 60 张并符合出战规则")
		return
	var next:=library.duplicate(true)
	next.lists[key]=working.duplicate()
	if not editing.is_empty() and editing!=key and next.lists.has(editing):
		next.lists.erase(editing)
		if next.active==editing: next.active=key
	if activate: next.active=key
	elif next.active==key and not deck_ready(working): next.active=""
	if not Store.write(Store.DECKS,next):
		deck_notice("保存失败，请检查存储空间")
		return
	library=next
	editing=key
	draft_name=key
	dirty=false
	deck_contents(false)

func deck_ready(deck: Dictionary) -> bool:
	var count := 0
	var basics := 0
	var names: Dictionary = {}
	for id: String in deck:
		if not by_id.has(id) or not (deck[id] is int or deck[id] is float) or int(deck[id])!=deck[id] or deck[id]<=0: return false
		var card: Dictionary = by_id[id]
		if not card.playable: return false
		count += deck[id]
		if card.kind=="宝可梦" and card.sub=="基础": basics += deck[id]
		if card.sub!="基本能量":
			names[card.name]=int(names.get(card.name,0))+deck[id]
			if names[card.name]>(1 if card.get("prism_star",false) else 4): return false
	return count==60 and basics>0

func close_update() -> void:
	update_visible=false
	updater.cancel()
	reset(overlay)
	update_progress=null

func show_update() -> void:
	var body:=dialog("游戏更新",710)
	label(body,"当前版本  "+str(updater.config.get("version_name","")),26,85,402,35,18,TEAL)
	if not updater.info.is_empty():
		label(body,"最新版本  "+str(updater.info.version_name),26,122,240,35,20,NAVY,true)
		button(body,"发行说明",292,122,132,38,func(): OS.shell_open(str(updater.info.release_page)))
	var message:=str(updater.message)
	if not updater.delta_issue.is_empty(): message+="\n差分不可用 · "+updater.delta_issue
	var text:=label(body,message,26,174,402,85,20)
	text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	text.clip_text=false
	update_progress=label(body,"",26,266,402,35,17,TEAL)
	var scroll:=ScrollContainer.new()
	place(body,scroll,26,311,400,224)
	var notes:=Label.new()
	notes.text=str(updater.info.get("notes","更新不会清除已保存的牌组和对战进度。"))
	notes.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	notes.custom_minimum_size.x=375
	notes.add_theme_color_override("font_color",NAVY)
	notes.add_theme_font_size_override("font_size",18)
	scroll.add_child(notes)
	var action:=button(body,"检查更新",230,565,194,57,updater.check_update,true)
	var show_full_download:=false
	if updater.state=="content_available":
		action.text="下载内容补丁"
		action.pressed.disconnect(updater.check_update)
		action.pressed.connect(updater.download_content)
	elif updater.state in ["ready","permission","installing"]:
		action.text="继续安装" if updater.state!="ready" else "安装更新"
		action.pressed.disconnect(updater.check_update)
		action.pressed.connect(updater.install_update)
	elif updater.state=="available" or updater.state=="error" and not updater.info.is_empty():
		action.text="下载并安装" if OS.get_name()=="Android" else "下载 APK"
		action.pressed.disconnect(updater.check_update)
		action.pressed.connect(updater.download_update)
		show_full_download=updater.offers_delta()
		if not updater.delta_issue.is_empty():
			action.text="下载完整包 %.1f MB" % (updater.info.size/1048576.)
		if show_full_download:
			action.text="差分更新 %.1f MB" % (updater.info.delta.size/1048576.)
			button(body,"下载完整包 %.1f MB" % (updater.info.size/1048576.),26,625,205,38,
				func(): updater.download_update(true))
	action.disabled=updater.busy()
	button(body,"取消下载" if updater.busy() else "关闭",26,565,188,57,close_update)
	var content_update:=updater.state in ["content_available","content_ready"]
	label(body,"内容补丁在游戏内应用。" if content_update else "安装由 Android 系统确认，原有存档会保留。",26,664 if show_full_download else 642,402,44,15,TEAL)
	if updater.cached_download_size()>0 and not updater.busy():
		update_progress.size.x=250
		button(body,"清理安装包",292,264,132,38,updater.clear_download)
	update_download_progress()

func update_download_progress() -> void:
	if not is_instance_valid(update_progress): return
	if updater.state!="downloading":
		update_progress.text="安装包缓存  %.1f MB" % (updater.cached_download_size()/1048576.) if updater.cached_download_size()>0 else ""
		return
	var progress:=updater.progress()
	var total:=int(progress.total)
	var downloaded:=int(progress.downloaded)
	if total<1024: update_progress.text="%d / %d B"%[downloaded,total]
	else: update_progress.text="%.1f / %.1f MB  ·  %d%%" % [downloaded/1048576.,total/1048576.,mini(100,int(downloaded*100./maxi(1,total)))]

func _process(delta: float) -> void:
	if not update_visible: return
	update_tick+=delta
	if update_tick>=.2:
		update_tick=0.
		update_download_progress()
