extends Control

const Packs=preload("res://PackCollection.gd")
const Wrapper=preload("res://FoilWrapper.gd")
const Light=preload("res://PackLight.gd")
var host: Control
var packs: Packs
var series:=0
var stage:=Control.new()
var audio:=preload("res://PackSound.gd").new()
var display_wall: TextureRect
var shop_controls: Control
var wrapper: Wrapper
var effect: Light
var animation: Tween
var busy:=false
var mode:="shop"
var card_holder: Control
var face: Control
var night:=false
var tilt_origin:=Vector2.ZERO
var reveal_layer: TextureRect

func setup(lobby: Control,collection: Packs) -> void:
	host=lobby
	packs=collection
	add_child(audio)
	add_child(stage)
	stage.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	if packs.pending().is_empty(): shop()
	else:
		series=int(packs.pending().series)
		if int(packs.pending().seen)==5: results()
		else: stack()

func clear_stage(next: String) -> void:
	if animation and animation.is_valid(): animation.kill()
	host.reset(stage)
	mode=next
	busy=false
	face=null
	night=false

func line(value: String,y: int,px: int,ink: Color=Color("#314b5d")) -> Label:
	var label: Label=host.label(stage,value,18,y,504,px+22,px,Color("#f5f2e7") if night and ink==Color("#314b5d") else ink,true)
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter=MOUSE_FILTER_IGNORE
	return label

func background(title: String,action: String="",callback:=Callable()) -> void:
	host.collection_background(stage,title,host.home,action,callback)
	var halo:=Gradient.new()
	var light:=Color(Packs.SERIES[series].light)
	halo.colors=PackedColorArray([Color(light,.70),Color(light,0.)])
	var tex:=GradientTexture2D.new()
	tex.gradient=halo
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(.5,.5)
	tex.fill_to=Vector2(.96,.92)
	host.picture(stage,tex,-30,138,600,765,true)

func shop() -> void:
	clear_stage("shop")
	background("开包","收藏",host.open_owned_gallery)
	if not packs.readable:
		line("收藏存档读取失败",480,25)
		return
	var cfg: Dictionary=Packs.SERIES[series]
	var ink:=Color(cfg.ink)
	var gradient:=Gradient.new()
	gradient.offsets=PackedFloat32Array([0.,.51,1.])
	gradient.colors=PackedColorArray([ink.lightened(.26),ink.darkened(.27),Color("#0e1825")])
	var wall:=GradientTexture2D.new()
	wall.gradient=gradient
	wall.fill=GradientTexture2D.FILL_RADIAL
	wall.fill_from=Vector2(.42,.41)
	wall.fill_to=Vector2(.94,.95)
	display_wall=host.picture(stage,wall,0,184,540,595)
	display_wall.stretch_mode=TextureRect.STRETCH_SCALE
	shop_controls=Control.new()
	shop_controls.mouse_filter=MOUSE_FILTER_IGNORE
	host.place(stage,shop_controls,0,0,540,1200)
	for i in Packs.SERIES.size():
		host.button(shop_controls,Packs.SERIES[i].name,23+i*166,119,158,52,select_series.bind(i),i==series)
	var owned:=0
	for c: Dictionary in packs.pools[series]:
		if packs.counts().has(c.id): owned+=1
	var count_label: Label=host.label(shop_controls,"本包已收集   %d / %d"%[owned,packs.pools[series].size()],20,192,500,35,17,Color("#e0ebef"),true)
	count_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	wrapper=Wrapper.new()
	wrapper.portrait=host.print_image(host.by_id[cfg.cover].artwork+"-art")
	wrapper.typeface=host.panel_title
	wrapper.title=cfg.name
	wrapper.tint=Color(cfg.ink)
	wrapper.gold=Color(cfg.light)
	wrapper.tooltip_text="按住蓄力后松手，或横划撕开"
	host.place(stage,wrapper,105,251,322,450)
	wrapper.rotation_degrees=-3
	wrapper.torn.connect(open_pack)
	var hint: Label=host.label(shop_controls,"按住蓄力后松手，或横划撕开",18,726,504,40,19,Color("#e0ebef"))
	hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	host.button(shop_controls,"拆开这包",115,789,310,59,open_pack,true)
	host.label(shop_controls,"本包收录",28,887,226,38,22,host.NAVY,true)
	host.button(shop_controls,"查看配率",396,884,119,42,rates)
	for i in 3:
		var card: Dictionary=host.by_id[cfg.featured[i]]
		var preview: Button=host.button(shop_controls,"",26+i*165,943,156,190,inspect.bind(card))
		var pic: TextureRect=host.picture(preview,load(card.full_print),4,4,148,182)
		pic.tooltip_text=card.name
		preview.tooltip_text=card.name

func select_series(index: int) -> void:
	if busy: return
	series=index
	shop()

func rates() -> void:
	if busy: return
	var body: Panel=host.dialog("本包配率",536)
	var text:="每包 5 张，从所选系列中抽取。\n\n前 3 张　C 或 U\n第 4 张　U 或 R\n第 5 张　银蓝一星 · 反闪 75%\n　　　　 紫色二星 · RR 18%\n　　　　 金色三星 · S / SR / SSR / UR 合计 7%\n\n同档各印刷版本等概率，可重复。"
	var info: Label=host.label(body,text,24,80,405,320,19)
	info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	host.label(body,"游戏自定义配率 · 自由开包",24,398,403,38,17,host.TEAL)
	host.button(body,"关闭",128,453,192,52,host.reset.bind(host.overlay))

func inspect(card: Dictionary) -> void:
	if busy: return
	host.original=false
	host.detail_editable=false
	host.detail_in_deck=false
	host.detail_return=host.reset.bind(host.overlay)
	host.card_detail(card)

func rank_for(card: Dictionary) -> int:
	if card.rarity in Packs.SPECIAL: return 3
	if card.rarity=="RR": return 2
	return 1

func accent(rank: int) -> Color:
	return [Color("#91c5de"),Color("#ad99e7"),Color("#e9b54c")][rank-1]

func light_show(rank: int) -> void:
	effect=Light.new()
	effect.rank=rank
	effect.ink=accent(rank)
	host.place(stage,effect,0,0,540,1200)
	animation.parallel().tween_property(effect,"phase",1.,.67)

func error_note() -> void:
	var body: Panel=host.dialog("收藏保存失败",265)
	host.button(body,"返回重试",95,138,255,52,host.reset.bind(host.overlay))

func open_pack() -> void:
	if busy or mode!="shop": return
	if not packs.open(series):
		error_note()
		return
	busy=true
	wrapper.opened=true
	audio.cue("tear")
	var last: Dictionary=host.by_id[packs.pending().pulls[4].id]
	wrapper.gold=accent(rank_for(last))
	animation=create_tween()
	animation.tween_property(wrapper,"lip",1.,.65).set_trans(Tween.TRANS_SINE)
	animation.parallel().tween_property(wrapper,"rotation_degrees",2.,.52)
	animation.parallel().tween_property(wrapper,"position:y",319.,.46)
	animation.parallel().tween_property(shop_controls,"modulate:a",0.,.16)
	animation.parallel().tween_property(display_wall,"position:y",97.,.24)
	animation.parallel().tween_property(display_wall,"size:y",1103.,.24)
	light_show(rank_for(last))
	animation.tween_property(wrapper,"modulate:a",0.,.15)
	animation.tween_callback(stack)

func stack() -> void:
	clear_stage("stack")
	background(Packs.SERIES[series].name+" · 开包","速览",skip)
	var seen:=int(packs.pending().seen)
	line("已揭开  %d / 5"%seen,164,20)
	card_holder=Control.new()
	host.place(stage,card_holder,70,270,400,559)
	card_holder.pivot_offset=card_holder.size*.5
	for i in range(2,0,-1):
		if seen+i<5: host.picture(card_holder,preload("res://assets/back.jpg"),i*4,-i*5,400,559)
	var back: TextureRect=host.picture(card_holder,preload("res://assets/back.jpg"),0,0,400,559)
	back.name="FrontBack"
	card_holder.mouse_filter=MOUSE_FILTER_STOP
	card_holder.gui_input.connect(card_input)
	if seen>0:
		var previous: Dictionary=packs.pending().pulls[seen-1]
		show_face(host.by_id[previous.id])
		details(previous)
	line("点卡面翻牌，拖动查看反光" if seen else "点卡背翻开第一张",974,18)
	host.button(stage,"翻开下一张" if seen else "翻开第一张",111,1051,318,65,flip,true)

func card_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed: tilt_origin=event.position
		elif tilt_origin.distance_to(event.position)<14.: flip()
		card_holder.accept_event()
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT and is_instance_valid(face):
		face.set_tilt(((event.position/card_holder.size)-Vector2(.5,.5))*1.6)

func show_face(card: Dictionary) -> void:
	host.reset(card_holder)
	face=host.make_face(card)
	card_holder.add_child(face)
	face.mouse_filter=MOUSE_FILTER_IGNORE
	face.size=face.FACE
	face.scale=card_holder.size/face.FACE
	face.bind(host.template_data(card),host.theme.default_font)

func night_stage(rank: int) -> void:
	night=true
	host.surface(stage,Color("#182a3a"),0,97,540,1103)
	var halo:=Gradient.new()
	halo.colors=PackedColorArray([Color(accent(rank),.58),Color(accent(rank),0.)])
	var tex:=GradientTexture2D.new()
	tex.gradient=halo
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(.5,.5)
	tex.fill_to=Vector2(.95,.93)
	host.picture(stage,tex,-200,84,940,934,true)
	for i in 32:
		var x:=fmod(float(i*i*43+31),530.)
		var y:=165.+fmod(float(i*139),740.)
		var r:=2 if i%4 else 4
		host.surface(stage,Color(accent(rank),.42),x,y,r,r)

func details(pull: Dictionary) -> void:
	var card: Dictionary=host.by_id[pull.id]
	line(str(card.name),854,31)
	line(("%s   ·   首次收藏" if int(pull.copies)==1 else "%s   ·   持有 %d 张")%([card.rarity] if int(pull.copies)==1 else [card.rarity,int(pull.copies)]),914,18)

func flip() -> void:
	if busy or mode!="stack": return
	var seen:=int(packs.pending().seen)
	if seen==5:
		results()
		return
	var pull: Dictionary=packs.pending().pulls[seen]
	if not packs.reveal(seen+1):
		error_note()
		return
	clear_stage("flip")
	busy=true
	background(Packs.SERIES[series].name+" · 开包","速览",skip)
	var card: Dictionary=host.by_id[pull.id]
	var highlight:=seen==4
	var rank:=rank_for(card)
	if highlight: night_stage(rank)
	line("第 %d 张  /  5"%(seen+1),164,20)
	card_holder=Control.new()
	host.place(stage,card_holder,70,270,400,559)
	card_holder.pivot_offset=card_holder.size*.5
	host.picture(card_holder,preload("res://assets/back.jpg"),0,0,400,559)
	animation=create_tween()
	animation.tween_property(card_holder,"scale",Vector2(.035,.96),.14).set_trans(Tween.TRANS_QUAD)
	if highlight:
		animation.tween_callback(shadow_print.bind(card,rank))
		animation.tween_property(card_holder,"scale",Vector2(.95,.95),.15)
		animation.tween_interval(.26 if rank==1 else .44)
	if highlight:
		animation.tween_callback(audio.cue.bind("foil"))
		animation.tween_method(dissolve_shadow,0.,1.,.64).set_trans(Tween.TRANS_SINE)
		animation.parallel().tween_property(card_holder,"scale",Vector2.ONE,.50).set_trans(Tween.TRANS_SINE)
		light_show(rank)
		animation.tween_callback(reveal_layer_done)
	else:
		animation.tween_callback(show_face.bind(card))
		animation.tween_callback(audio.cue.bind("flip"))
		animation.tween_property(card_holder,"scale",Vector2.ONE,.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	animation.tween_callback(flip_done.bind(pull,highlight,rank))

func shadow_print(card: Dictionary,rank: int) -> void:
	show_face(card)
	# Align the reveal mask to this exact printing, including full-art cards and trainers.
	var print_texture: Texture2D=load(card.full_print) if card.has("full_print") else host.print_image(card.reference)
	reveal_layer=host.picture(card_holder,print_texture,0,0,400,559)
	reveal_layer.stretch_mode=TextureRect.STRETCH_SCALE
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://PackReveal.gdshader")
	mat.set_shader_parameter("metal",accent(rank))
	reveal_layer.material=mat

func dissolve_shadow(value: float) -> void:
	reveal_layer.material.set_shader_parameter("reveal",value)

func reveal_layer_done() -> void:
	reveal_layer.queue_free()

func flip_done(pull: Dictionary,highlight: bool,rank: int) -> void:
	busy=false
	mode="stack"
	details(pull)
	card_holder.gui_input.connect(card_input)
	if highlight: line("★".repeat(rank),968,28,accent(rank).lightened(.15))
	host.button(stage,"查看本包收获" if highlight else "翻开下一张",111,1051,318,65,flip,true)

func skip() -> void:
	if not packs.reveal(5):
		error_note()
		return
	results()

func results() -> void:
	clear_stage("results")
	background("本包收获")
	var newly:=0
	for pull: Dictionary in packs.pending().pulls:
		if int(pull.copies)==1: newly+=1
	line("5 张入藏  ·  %d 张首次收藏"%newly,136,26)
	for i in 5:
		var pull: Dictionary=packs.pending().pulls[i]
		var card: Dictionary=host.by_id[pull.id]
		var x:=20+(i%3)*168+(84 if i>=3 else 0)
		var y:=245+floori(i/3.)*305
		var tile: Button=host.button(stage,"",x,y,160,221,inspect.bind(card))
		host.thumbnail(tile,card)
		var caption: Label=host.label(stage,str(card.name),x,y+224,160,36,18,host.NAVY,true)
		caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		var copy: Label=host.label(stage,"首次收藏" if int(pull.copies)==1 else "第 %d 张"%int(pull.copies),x,y+259,160,30,15,host.TEAL)
		copy.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	host.button(stage,"查看收藏",27,977,230,64,finish.bind(true))
	host.button(stage,"再开一包",281,977,230,64,finish.bind(false),true)

func finish(collection: bool) -> void:
	if not packs.finish():
		error_note()
		return
	if collection: host.open_owned_gallery()
	else: shop()
