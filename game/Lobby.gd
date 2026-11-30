extends Control

const Face=preload("res://LayeredFace.gd")
const Board=preload("res://Board.gd")
const Store=preload("res://LocalStore.gd")
const NAVY:=Color("#172c40")
const PAPER:=Color("#f3f4ee")
const TEAL:=Color("#185e62")
const PER_PAGE:=9
const GX_PRIZE_RULE := "当宝可梦GX【昏厥】时，对手可拿取2张奖赏卡。"
const GX_ATTACK_REMINDER := "[对战中，己方的GX招式只能使用1次。]"
var page:=Control.new()
var overlay:=Control.new()
var board: Board
var catalog: Array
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
var page_index:=0
var term:=""
var kind:="全部类别"
var element:="全部属性"
var subset:="全部卡牌"
var matches_list: Array=[]
var entries: Control
var status: Label
var pagination: Label
var deck_button: Button
var panel_title: FontVariation
var scene_name:="home"
var named: LineEdit
var updater:=preload("res://AppUpdater.gd").new()
var update_visible:=false
var update_progress: Label
var update_tick:=0.0

func _ready() -> void:
	var theme_local:=Theme.new()
	theme_local.default_font=preload("res://assets/font.ttf")
	theme=theme_local
	panel_title=FontVariation.new()
	panel_title.base_font=theme_local.default_font
	panel_title.variation_embolden=.65
	catalog=JSON.parse_string(FileAccess.get_file_as_string("res://gallery.json"))
	for c: Dictionary in catalog:
		by_id[c.id]=c
		if not versions.has(c.group): versions[c.group]=[]
		versions[c.group].append(c)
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
		var color:=TEAL if primary else Color("#dfe6e2")
		if state=="pressed" or state=="hover": color=color.darkened(.1)
		if state=="disabled": color=Color("#dee1da")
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
	var background:=skin(Color("#e3eae6"),10)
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
		button(body,"返回主菜单",28,155,395,58,home)
		return
	launch(saved,true)

func home() -> void:
	scene_name="home"
	reset(page)
	reset(overlay)
	surface(page,PAPER,0,0,540,1200)
	picture(page,preload("res://assets/CSM1DC_043-art.png"),0,0,540,540,true)
	surface(page,TEAL,0,535,540,6)
	label(page,"宝可梦卡牌对战",34,558,480,79,47,NAVY,true)
	label(page,"简体中文首发  /  A 标卡池",38,644,465,40,20,TEAL)
	button(page,"开始对战",36,742,468,74,begin,true)
	var last:=button(page,"继续对战",36,830,468,69,resume_match)
	last.disabled=not FileAccess.file_exists(Store.BATTLE)
	button(page,"卡牌图鉴",36,918,468,69,gallery)
	button(page,"检查更新",36,1036,224,60,func():
		update_visible=true
		show_update()
		updater.check_update()
	)
	button(page,"退出游戏",280,1036,224,60,func(): get_tree().quit())
	label(page,"版本 "+str(updater.config.get("version_name","")),38,1110,462,34,16,TEAL)
	var active:=str(library.active)
	label(page,"当前牌组　"+("火草练习牌组" if active.is_empty() else active),38,694,462,34,17,TEAL)

func begin() -> void:
	if FileAccess.file_exists(Store.BATTLE):
		var body:=dialog("开始新对战",380)
		label(body,"将替换上次未结束的对局。",30,103,404,58,21)
		button(body,"返回",28,213,180,55,func(): reset(overlay))
		button(body,"开始新局",239,213,185,55,func(): launch({},true),true)
	else: launch({},true)

func launch(saved: Dictionary,persist: bool) -> void:
	if saved.is_empty() and not str(library.active).is_empty() and (not library.lists.has(library.active) or not deck_ready(library.lists[library.active])):
		var body := dialog("出战牌组需要调整",348)
		label(body,"请在图鉴中检查牌组并重新设为出战。",24,106,410,70,18)
		button(body,"打开图鉴",28,213,395,55,gallery)
		return
	reset(page)
	reset(overlay)
	scene_name="battle"
	board=Board.new()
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
	if is_instance_valid(board):
		remove_child(board)
		board.queue_free()
		board=null
	home()

func dialog(title: String,height: int,width:=452) -> Panel:
	reset(overlay)
	var shade:=surface(overlay,Color("#112b40b8"),0,0,540,1200)
	shade.mouse_filter=MOUSE_FILTER_STOP
	var body:=Panel.new()
	body.add_theme_stylebox_override("panel",skin(PAPER,20))
	place(shade,body,(540-width)*.5,(1200-height)*.5,width,height)
	label(body,title,27,20,398,58,29,NAVY,true)
	return body

func choose(parent: Control,values: Array,selected: String,x: int,w: int,act: Callable) -> void:
	button(parent,selected,x,180,w,52,func():
		var rows:=ceili(values.size()/3.)
		var body:=dialog(str(values[0]),210+rows*72)
		for i in values.size():
			var value: String=values[i]
			button(body,value,21+(i%3)*139,98+floori(i/3.)*72,131,58,func():
				act.call(value)
				page_index=0
				gallery()
			,value==selected)
		button(body,"关闭",135,105+rows*72,180,52,func(): reset(overlay))
	)

func gallery() -> void:
	scene_name="gallery"
	reset(overlay)
	reset(page)
	surface(page,PAPER,0,0,540,1200)
	label(page,"卡牌图鉴",18,26,220,63,36,NAVY,true)
	button(page,"主菜单",408,35,112,47,home)
	var search:=LineEdit.new()
	style_input(search)
	search.placeholder_text="搜索卡名或商品卡号"
	search.text=term
	search.clear_button_enabled=true
	search.add_theme_font_size_override("font_size",21)
	place(page,search,18,109,504,55)
	search.text_changed.connect(func(value: String): term=value.strip_edges(); page_index=0; filter_cards())
	choose(page,["全部类别","宝可梦","训练家","能量"],kind,18,155,func(v): kind=v)
	choose(page,["全部属性","草","火","水","雷","超","斗","恶","钢","妖","龙","无"],element,182,148,func(v): element=v)
	choose(page,["全部卡牌","已接入对战","牌组内"],subset,339,183,func(v): subset=v)
	status=label(page,"",20,242,510,37,17,TEAL)
	entries=Control.new()
	place(page,entries,14,293,512,695)
	button(page,"上一页",18,1000,132,50,func(): page_index=maxi(0,page_index-1); filter_cards())
	pagination=label(page,"",158,1000,224,50,18)
	pagination.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	button(page,"下一页",389,1000,133,50,func(): page_index+=1; filter_cards())
	deck_button=button(page,"",18,1081,504,72,deck_panel,true)
	filter_cards()

func print_image(key: String) -> Texture2D:
	var bytes:=FileAccess.get_file_as_bytes("res://print_art/"+key+".bin")
	var img:=Image.new()
	if img.load_webp_from_buffer(bytes)!=OK:
		push_error("Missing print artwork "+key)
		return null
	return ImageTexture.create_from_image(img)

func make_face(card: Dictionary) -> Face:
	if card.kind=="能量": return preload("res://EnergyFace.gd").new()
	if card.full_art: return preload("res://LayeredFace.gd").new()
	return preload("res://PlainCardFace.gd").new()

func thumbnail(item: Button,card: Dictionary) -> void:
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
	face.bind(template_data(card),theme.default_font)
	picture(item,viewport.get_texture(),4,3,156,211)

func filter_cards() -> void:
	reset(entries)
	matches_list.clear()
	var seen: Dictionary={}
	for c: Dictionary in catalog:
		if kind!="全部类别" and c.kind!=kind: continue
		if element!="全部属性" and c.element!=element: continue
		if subset=="已接入对战" and not c.playable: continue
		if subset=="牌组内" and not working.has(c.id): continue
		if not term.is_empty() and not term.to_lower() in (str(c.name)+" "+str(c.uid)).to_lower(): continue
		if seen.has(c.group): continue
		seen[c.group]=true
		matches_list.append(c)
	var pages:=maxi(1,ceili(matches_list.size()/float(PER_PAGE)))
	page_index=clampi(page_index,0,pages-1)
	status.text="%d 种卡"%matches_list.size()
	pagination.text="%d  /  %d"%[page_index+1,pages]
	deck_button.text=("我的牌组" if editing.is_empty() else editing)+"　 %d / 60"%total()
	for i in mini(PER_PAGE,matches_list.size()-PER_PAGE*page_index):
		var c: Dictionary=matches_list[page_index*PER_PAGE+i]
		var item:=button(entries,"",i%3*172,floori(i/3.)*230,164,217,open_detail.bind(c))
		thumbnail(item,c)
		var count:=0
		for v: Dictionary in versions[c.group]: count+=int(working.get(v.id,0))
		if versions[c.group].size()>1:
			var badge:=surface(item,NAVY,4,3,69,27)
			label(badge,"%d 版本"%versions[c.group].size(),5,0,64,27,14,Color.WHITE)
		if count>0:
			var tag:=surface(item,TEAL,104,177,54,32)
			label(tag,"×%d"%count,6,0,46,30,17,Color.WHITE,true)
	if matches_list.is_empty(): label(entries,"没有符合条件的卡",106,247,320,80,23)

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
	card_detail(card)

func template_data(card: Dictionary) -> Dictionary:
	var data: Dictionary=card.rules.duplicate(true)
	data.name=card.name
	data.reverse=card.reverse
	data.rarity=card.rarity
	data.full_art=card.full_art
	data.stage={"1阶进化":"Stage 1","2阶进化":"Stage 2"}.get(card.sub,card.sub)
	data.uid=card.uid
	data.tag=card.sub
	data.card_type="Pokemon" if card.kind=="宝可梦" else ("Basic Energy" if card.sub=="基本能量" else card.kind)
	data.energy_provides=data.energy_type
	if card.sub!="基本能量": data.artwork_texture=print_image(card.artwork+"-art")
	if card.has("foil"):
		data.foil_relief=load("res://assets/foil/"+str(card.foil)+".png")
	var gx:bool=card.kind=="宝可梦" and str(card.name).ends_with("GX")
	if gx:
		for move: Dictionary in data.attacks:
			if str(move.name).ends_with("GX"):
				move.text=str(move.text).trim_suffix(GX_ATTACK_REMINDER).strip_edges()
	if data.rule!="" and card.kind!="能量" and not (gx and data.rule==GX_PRIZE_RULE):
		data.attacks.append({"name":"规则","cost":"","damage":"","text":data.rule})
	return data

func card_detail(card: Dictionary) -> void:
	var body:=dialog(card.name,1054,524)
	var prints: Array=versions[card.group]
	var idx:=prints.find(card)
	var view:=preload("res://FloatingCard.gd").new()
	view.layer=make_face(card)
	place(body,view,6,70,512,727)
	view.fit_inspector(Vector2(512,727))
	inspector=view
	if original:
		view.present(print_image(card.reference),false)
	else:
		view.present(preload("res://assets/back.jpg"),false)
		view.use_layered(template_data(card),theme.default_font)
	var touch:=Control.new()
	place(body,touch,6,70,512,727)
	touch.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			view.turn(event.relative)
	)
	button(body,"查看模板" if original else "高清参考",342,18,158,54,func(): original=not original; card_detail(card))
	var prev:=button(body,"‹",24,799,69,54,card_detail.bind(prints[posmod(idx-1,prints.size())]))
	var next:=button(body,"›",431,799,69,54,card_detail.bind(prints[(idx+1)%prints.size()]))
	prev.disabled=prints.size()==1
	next.disabled=prev.disabled
	var indicator:=label(body,"版本 %d / %d"%[idx+1,prints.size()],99,799,326,54,21)
	indicator.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label(body,"%s　%s　·　%s"%[card.uid,card.rarity,"同插画英文版" if original else ("收录 "+card.id)],25,860,480,40,17,TEAL)
	var count:=int(working.get(card.id,0))
	label(body,"本版本 %d 张　·　牌组 %d / 60"%[count,total()],25,910,480,42,20)
	button(body,"−",26,971,75,58,change.bind(card,-1)).disabled=count==0
	button(body,"＋",112,971,75,58,change.bind(card,1),true).disabled=total()>=60 or (card.sub!="基本能量" and name_count(card)>=4)
	button(body,"完成",330,971,170,58,func(): reset(overlay); filter_cards())

func change(card: Dictionary,delta: int) -> void:
	var count:=int(working.get(card.id,0))+delta
	if count<0 or (delta>0 and (total()>=60 or (card.sub!="基本能量" and name_count(card)>=4))): return
	if count==0: working.erase(card.id)
	else: working[card.id]=count
	dirty=true
	card_detail(card)

func deck_panel() -> void:
	var body:=dialog("我的牌组",970)
	var picker:=OptionButton.new()
	style_button(picker)
	picker.add_item("切换已存牌组…")
	for key: String in library.lists: picker.add_item(key)
	place(body,picker,24,91,400,54)
	picker.item_selected.connect(func(i: int):
		if i>0: switch_deck(picker.get_item_text(i))
	)
	named=LineEdit.new()
	style_input(named)
	named.placeholder_text="给牌组命名"
	named.text=editing
	place(body,named,24,159,400,54)
	var listing:=ScrollContainer.new()
	place(body,listing,24,226,403,443)
	var stack:=VBoxContainer.new()
	stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	listing.add_child(stack)
	var basics:=0
	var pending:=0
	for id: String in working:
		var c: Dictionary=by_id[id]
		if c.sub=="基础" and c.kind=="宝可梦": basics+=working[id]
		if not c.playable: pending+=working[id]
		var row:=Button.new()
		row.text="%s　%s　×%d"%[c.name,c.uid,working[id]]
		row.custom_minimum_size.y=46
		style_button(row)
		stack.add_child(row)
		row.pressed.connect(open_detail.bind(c))
	var ready:=deck_ready(working)
	label(body,"%d / 60 张　·　%d 张基础宝可梦"%[total(),basics],24,676,405,45,20,NAVY,true)
	var note:=label(body,"可用于对战" if ready else ("含 %d 张待接入对战的牌"%pending if pending else "可保存草稿，满 60 张并含基础宝可梦可出战"),24,722,410,45,16,TEAL)
	button(body,"保存牌组",24,784,190,57,func(): save_list(false,note))
	button(body,"设为出战",230,784,194,57,func(): save_list(true,note),true).disabled=not ready
	button(body,"新建",24,864,112,54,switch_deck.bind(""))
	button(body,"预组库",145,864,130,54,preset_panel)
	button(body,"回图鉴",284,864,140,54,func(): reset(overlay); filter_cards())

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
		button(body,"继续编辑",26,148,184,58,deck_panel)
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
	deck_panel()

func save_list(activate: bool,note: Label) -> void:
	var key:=named.text.strip_edges()
	if key.is_empty() or key=="@starter":
		note.text="请填写牌组名称"
		return
	if library.lists.has(key) and editing!=key:
		note.text="已有同名牌组，请换个名称"
		return
	if activate and not deck_ready(working):
		note.text="牌组需满 60 张、符合张数限制并使用已接入的牌"
		return
	var next:=library.duplicate(true)
	next.lists[key]=working.duplicate()
	if activate: next.active=key
	elif next.active==key and not deck_ready(working): next.active=""
	if not Store.write(Store.DECKS,next):
		note.text="保存失败，请检查存储空间"
		return
	library=next
	editing=key
	dirty=false
	note.text="已设为出战，回主菜单开始新局" if activate else ("已保存，仍为当前出战牌组" if next.active==key else "已保存，点击「设为出战」可用于新局")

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
			if names[card.name]>4: return false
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
	var text:=label(body,updater.message,26,174,402,85,20)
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
	if updater.state in ["ready","permission","installing"]:
		action.text="继续安装" if updater.state!="ready" else "安装更新"
		action.pressed.disconnect(updater.check_update)
		action.pressed.connect(updater.install_update)
	elif updater.state=="available" or updater.state=="error" and not updater.info.is_empty():
		action.text="下载并安装" if OS.get_name()=="Android" else "下载 APK"
		action.pressed.disconnect(updater.check_update)
		action.pressed.connect(updater.download_update)
	action.disabled=updater.busy()
	button(body,"取消下载" if updater.busy() else "关闭",26,565,188,57,close_update)
	label(body,"安装由 Android 系统确认，原有存档会保留。",26,642,402,44,15,TEAL)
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
	update_progress.text="%.1f / %.1f MB  ·  %d%%" % [downloaded/1048576.,total/1048576.,mini(100,int(downloaded*100./maxi(1,total)))]

func _process(delta: float) -> void:
	if not update_visible: return
	update_tick+=delta
	if update_tick>=.2:
		update_tick=0.
		update_download_progress()
