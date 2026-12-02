extends Control

const Packs=preload("res://PackCollection.gd")
const Wrapper=preload("res://FoilWrapper.gd")
const REVEAL=preload("res://PackReveal.gdshader")
const Seal=preload("res://RaritySeal.gd")
const AURA=preload("res://PackAura.gdshader")
const GUIDE=preload("res://PackGuide.gdshader")
const CARD_POS:=Vector2(75,327)
const CARD_SIZE:=Vector2(390,546)
var host: Control
var packs: Packs
var series:=0
var pack_size:=5
var quantity:=1
var result_page:=0
var reward:=false
var batch_rank:=0
var stage:=Control.new()
var audio:=preload("res://PackSound.gd").new()
var wrapper: Wrapper
var animation: Tween
var busy:=false
var mode:="shop"
var card_holder: Control
var face: Control
var drag_start:=Vector2.ZERO
var cursor:=0
var cut_prompt: Label
var cut_back: Button
var dim: ColorRect
var guide: ColorRect
var adventure_credit_coins:=0
var previous_quit_on_back:=true

func setup(lobby: Control,collection: Packs, adventure_reward:=false) -> void:
	host=lobby
	packs=collection
	reward=adventure_reward
	if reward:
		previous_quit_on_back=get_tree().quit_on_go_back
		get_tree().quit_on_go_back=false
		get_window().go_back_requested.connect(back_to_route,CONNECT_DEFERRED)
	add_child(audio)
	add_child(stage)
	stage.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	if packs.pending(reward).is_empty(): shop()
	else:
		var saved:=packs.pending(reward)
		series=int(saved.series)
		pack_size=int(saved.get("pack_size",5))
		quantity=int(saved.get("quantity",1))
		if int(saved.seen)==saved.pulls.size() and not saved.has("cursor"): results()
		else: view_card(int(saved.get("cursor",maxi(0,int(saved.seen)-1))))

func _exit_tree() -> void:
	if not reward: return
	get_tree().quit_on_go_back=previous_quit_on_back
	if get_window().go_back_requested.is_connected(back_to_route):
		get_window().go_back_requested.disconnect(back_to_route)

func _unhandled_key_input(event: InputEvent) -> void:
	if reward and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		back_to_route()

func back_to_route() -> void:
	if not is_inside_tree(): return
	if host.overlay.get_child_count()>0: host.reset(host.overlay)
	else: return_to_adventure()

func clear_stage(next: String) -> void:
	if animation and animation.is_valid(): animation.kill()
	host.reset(stage)
	stage.scale=Vector2.ONE
	stage.modulate=Color.WHITE
	mode=next
	busy=false
	wrapper=null
	face=null

func text(parent: Control,value: String,x: int,y: int,w: int,h: int,px: int,color:=Color("#394e69"),bold:=false) -> Label:
	var label: Label=host.label(parent,value,x,y,w,h,px,color,bold)
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter=MOUSE_FILTER_IGNORE
	return label

func soft_button(parent: Control,title: String,x: int,y: int,w: int,h: int,cb: Callable) -> Button:
	var button: Button=host.button(parent,title,x,y,w,h,cb)
	button.add_theme_font_size_override("font_size",19)
	var skin: StyleBoxFlat=host.skin(Color("#f5fcffca"),h/2)
	skin.border_color=Color("#b2cfdf")
	skin.set_border_width_all(1)
	button.add_theme_stylebox_override("normal",skin)
	return button

func studio(deep:=false) -> void:
	var gradient:=Gradient.new()
	gradient.offsets=PackedFloat32Array([0.,.58,1.])
	gradient.colors=PackedColorArray([Color("#ebfbff"),Color("#cfdef1"),Color("#92adc9") if deep else Color("#b8cce1")])
	var tex:=GradientTexture2D.new()
	tex.gradient=gradient
	tex.width=256
	tex.height=512
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(.52,.47)
	tex.fill_to=Vector2(1.,1.09)
	var bg: TextureRect=host.picture(stage,tex,0,0,540,1200)
	bg.stretch_mode=TextureRect.STRETCH_SCALE

func cover(index: int,large:=false) -> Texture2D:
	return load("res://assets/packs/%s%s.png"%[Packs.SERIES[index].set,"-25" if large else ""])

func shop() -> void:
	clear_stage("shop")
	studio()
	soft_button(stage,"‹ 返回",16,27,86,48,return_to_adventure if reward else host.home)
	text(stage,"开包 · %d 包"%packs.adventure_packs() if reward else "补充包",138,21,264,62,30,host.NAVY,true)
	if not reward: soft_button(stage,"收藏",435,27,86,48,host.open_owned_gallery)
	if not packs.readable:
		text(stage,"收藏存档读取失败",20,480,500,50,25)
		return
	var fronts: Array[TextureRect]=[]
	if not reward:
		var picker:=HSlider.new()
		host.place(stage,picker,103,117,334,65)
		picker.max_value=1
		picker.step=1
		picker.value=int(pack_size==25)
		picker.name="PackFormat"
		picker.self_modulate.a=0.
		var track:=Panel.new()
		host.place(picker,track,0,0,334,65)
		track.mouse_filter=MOUSE_FILTER_IGNORE
		track.add_theme_stylebox_override("panel",host.skin(Color("#c2d4e2"),32))
		var thumb:=Panel.new()
		host.place(picker,thumb,4+int(picker.value)*163,4,163,57)
		thumb.mouse_filter=MOUSE_FILTER_IGNORE
		thumb.add_theme_stylebox_override("panel",host.skin(Color("#f6fbff"),29))
		text(picker,"5 张装",4,4,163,57,21,host.NAVY)
		text(picker,"25 张装",167,4,163,57,21,host.NAVY)
		picker.value_changed.connect(func(value: float):
			pack_size=25 if value>0 else 5
			thumb.create_tween().tween_property(thumb,"position:x",4+int(value)*163,.13).set_trans(Tween.TRANS_SINE)
			for i in fronts.size(): fronts[i].texture=cover(i,pack_size==25))
	elif packs.adventure_packs()==0:
		text(stage,"没有待开的补充包",30,270,480,80,25)
		return
	for i in Packs.SERIES.size():
		var cfg: Dictionary=Packs.SERIES[i]
		var y:=217+i*247
		var tile: Button=host.button(stage,cfg.name,34,y,472,227,select_series.bind(i))
		tile.add_theme_color_override("font_color",Color.TRANSPARENT)
		tile.add_theme_color_override("font_hover_color",Color.TRANSPARENT)
		tile.add_theme_color_override("font_pressed_color",Color.TRANSPARENT)
		tile.add_theme_stylebox_override("normal",host.skin(Color("#f6fbffcb"),17))
		var pic: TextureRect=host.picture(tile,cover(i,pack_size==25),16,9,125,208)
		fronts.append(pic)
		pic.rotation_degrees=-3
		text(tile,"横空出世 · "+cfg.name,153,65,278,65,37,Color(cfg.ink),true)
		var owned:=0
		for c: Dictionary in packs.pools[i]:
			if packs.counts(reward).has(c.id): owned+=1
		text(tile,("已解锁  %d / %d" if reward else "已收藏  %d / %d")%[owned,packs.pools[i].size()],150,143,280,34,17)
	if reward and quantity>packs.adventure_packs(): quantity=1
	for i in 3:
		var count: int=[1,5,10][i]
		var pick:=soft_button(stage,"%d 包"%count,36+i*158,988,152,58,select_quantity.bind(count))
		pick.disabled=reward and count>packs.adventure_packs()
		if count==quantity: pick.add_theme_stylebox_override("normal",host.skin(Color("c3e2e9"),12))
	soft_button(stage,"商品与收录",163,1070,214,58,rates)

func select_series(index: int) -> void:
	if busy: return
	busy=true
	series=index
	stage.pivot_offset=Vector2(270,600)
	animation=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	animation.tween_property(stage,"scale",Vector2(.88,.88),.19)
	animation.tween_property(stage,"modulate:a",0.,.19)
	animation.chain().tween_callback(inspection)

func rates() -> void:
	var body: Panel=host.dialog("横空出世 · 配包",700)
	var message:="5 张装至少一闪；25 张装至少五闪。每个实体包推进一次保底，批量开包逐包结算。\n\nRR 最长 5 包，S 10 包，SR 15 包，SSR 20 包，UR 25 包。三系列共用进度，抽中单独重置。\n\n保底外，5 张装以 1/30、25 张装以 1/6 尝试抽取编外卡。以上为游戏模拟配率。"
	if reward: message="每包 5 张，前 4 张从该系列收录随机抽取。第 5 张为反闪或 RR 及以上稀有度。包装系列可自由选择。"
	var info: Label=host.label(body,message,27,78,396,337,20)
	info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	for i in 3:
		soft_button(body,Packs.SERIES[i].name+" · 收录",17+i*141,421,131,52,series_preview.bind(i))
	soft_button(body,"关闭",126,531,195,56,host.reset.bind(host.overlay))

func series_preview(index: int) -> void:
	var cfg: Dictionary=Packs.SERIES[index]
	var body: Panel=host.dialog("横空出世 · "+cfg.name,475)
	for i in 3:
		var card: Dictionary=host.by_id[cfg.featured[i]]
		var tile: Button=host.button(body,"",16+i*141,114,132,186,inspect.bind(card))
		print_on(tile,card,132,186)
	soft_button(body,"关闭",125,373,196,56,host.reset.bind(host.overlay))

func inspect(card: Dictionary) -> void:
	host.original=false
	host.detail_editable=false
	host.detail_in_deck=false
	host.detail_return=host.reset.bind(host.overlay)
	host.card_detail(card,reward)

func spawn_pouch(rect: Rect2,cutting: bool) -> void:
	wrapper=Wrapper.new()
	wrapper.print_texture=cover(series,pack_size==25)
	wrapper.stack_size=quantity
	wrapper.ink=Color(Packs.SERIES[series].ink)
	wrapper.cutting=cutting
	host.place(stage,wrapper,rect.position.x,rect.position.y,rect.size.x,rect.size.y)

func inspection() -> void:
	clear_stage("inspect")
	studio()
	soft_button(stage,"‹ 返回",16,27,86,48,shop)
	spawn_pouch(Rect2(0,231,540,689),false)
	wrapper.yaw=-6. if quantity>1 else -13.
	wrapper.pitch=5. if quantity>1 else -4.
	wrapper.pose()
	wrapper.inspect_tapped.connect(begin_cut)
	wrapper.modulate.a=0.
	animation=create_tween()
	animation.tween_property(wrapper,"modulate:a",1.,.18)

func select_quantity(count: int) -> void:
	quantity=count
	shop()

func begin_cut() -> void:
	if busy or mode!="inspect": return
	var from_rect:=wrapper.get_rect()
	var previous_yaw:=wrapper.yaw
	var previous_pitch:=wrapper.pitch
	clear_stage("cut")
	studio()
	cut_back=soft_button(stage,"‹ 返回",16,27,86,48,func(): if not busy: inspection())
	cut_prompt=text(stage,"沿封线划开 %d 包"%quantity if quantity>1 else "沿封线从左向右滑动",35,347,470,65,25)
	var target:=Rect2(-57.5,544,655,836)
	spawn_pouch(target,true)
	wrapper.torn.connect(open_pack)
	wrapper.cut_changed.connect(update_cut)
	dim=host.surface(stage,Color(0.015,.027,.058,0),0,0,540,1200)
	var seam:=wrapper.seal_line()
	guide=host.surface(stage,Color.WHITE,wrapper.position.x+seam.position.x,wrapper.position.y+seam.position.y-23.,seam.size.x,46)
	var mat:=ShaderMaterial.new()
	mat.shader=GUIDE
	guide.material=mat
	busy=true
	wrapper.locked=true
	wrapper.position=from_rect.position
	wrapper.size=from_rect.size
	wrapper.yaw=previous_yaw
	wrapper.pitch=previous_pitch
	wrapper.recenter()
	guide.modulate.a=0.
	cut_prompt.modulate.a=0.
	animation=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	animation.tween_property(wrapper,"position",target.position,.34)
	animation.tween_property(wrapper,"size",target.size,.34)
	animation.tween_property(cut_prompt,"modulate:a",1.,.24)
	animation.chain().tween_property(guide,"modulate:a",1.,.17)
	animation.chain().tween_callback(func(): busy=false; wrapper.locked=false)

func update_cut(value: float) -> void:
	dim.color.a=value*.76
	guide.material.set_shader_parameter("cut",value)

func error_note() -> void:
	var body: Panel=host.dialog("收藏保存失败",265)
	soft_button(body,"返回重试",95,138,255,52,host.reset.bind(host.overlay))

func open_pack() -> void:
	if busy or mode!="cut": return
	if not packs.open(series,pack_size,quantity,reward):
		wrapper.locked=false
		wrapper.returning=true
		error_note()
		return
	busy=true
	audio.cue("tear")
	batch_rank=0
	for pull: Dictionary in packs.pending(reward).pulls:
		batch_rank=maxi(batch_rank,rank_of(host.by_id[pull.id]))
		if reward:
			var converted:=int(pull.get("converted_coins",0))
			adventure_credit_coins+=converted
	show_aura(batch_rank,false)
	var back: TextureRect=host.picture(stage,preload("res://assets/back.jpg"),94,662,352,493)
	stage.move_child(back,wrapper.get_index())
	back.pivot_offset=back.size*.5
	animation=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	animation.tween_property(wrapper,"position:y",1270.,.51).set_ease(Tween.EASE_IN)
	animation.tween_property(guide,"modulate:a",0.,.14)
	animation.tween_property(cut_prompt,"modulate:a",0.,.16)
	animation.tween_property(cut_back,"modulate:a",0.,.16)
	animation.tween_property(dim,"modulate:a",0.,.32)
	animation.tween_property(back,"position",CARD_POS-Vector2(0,29),.42).set_ease(Tween.EASE_OUT)
	animation.tween_property(back,"size",CARD_SIZE,.42)
	animation.chain().tween_property(back,"position",CARD_POS,.17)
	animation.chain().tween_callback(view_card.bind(0,true))

func print_on(parent: Control,card: Dictionary,w: int,h: int) -> Control:
	var live: Control=host.make_face(card)
	parent.add_child(live)
	live.mouse_filter=MOUSE_FILTER_IGNORE
	live.size=live.FACE
	live.scale=Vector2(w,h)/live.FACE
	live.bind(host.template_data(card),host.theme.default_font)
	return live

func badge(parent: Control,x: int,y: int,small:=false,new_art:=false) -> void:
	var label:=text(parent,"新外观" if new_art else "NEW",x,y,52 if small else 70,23 if small else 32,14 if small else 19,Color.WHITE,true)
	label.add_theme_stylebox_override("normal",host.skin(Color("#ef5687"),16))

func rank_of(card: Dictionary) -> int:
	return maxi(0,Seal.RANKS.find(str(card.rarity).trim_suffix("★")))

func show_aura(rank: int,fade: bool) -> void:
	var glow: ColorRect=host.surface(stage,Color.WHITE,0,0,540,1200)
	var material:=ShaderMaterial.new()
	material.shader=AURA
	material.set_shader_parameter("tint",Color(Seal.COLORS[rank]))
	material.set_shader_parameter("tier",float(rank))
	glow.material=material
	if fade:
		var pulse:=glow.create_tween()
		pulse.tween_interval(.72)
		pulse.tween_property(glow,"modulate:a",0.,.55)
		pulse.tween_callback(glow.queue_free)

func rarity_marks(card: Dictionary) -> void:
	var emblem:=Seal.new()
	emblem.grade=str(card.rarity).trim_suffix("★")
	emblem.reverse=card.reverse
	emblem.mouse_filter=MOUSE_FILTER_IGNORE
	host.place(stage,emblem,76,899,161 if card.reverse else 109,42)

func view_card(index: int,first:=false) -> void:
	var seen:=int(packs.pending(reward).seen)
	if not packs.view_card(index,reward):
		error_note()
		return
	clear_stage("cards")
	cursor=index
	studio(true)
	var pull: Dictionary=packs.pending(reward).pulls[index]
	var card: Dictionary=host.by_id[pull.id]
	if first: show_aura(batch_rank,true)
	elif index>=seen: show_aura(rank_of(card),true)
	card_holder=Control.new()
	host.place(stage,card_holder,CARD_POS.x,CARD_POS.y,CARD_SIZE.x,CARD_SIZE.y)
	card_holder.pivot_offset=CARD_SIZE*.5
	face=print_on(card_holder,card,390,546)
	card_holder.gui_input.connect(card_input)
	if int(pull.copies)==1 and int(pull.get("converted_coins",0))==0:
		badge(stage,CARD_POS.x-4,CARD_POS.y-37,false,pull.get("new_art",false))
	if int(pull.get("converted_coins",0))>0: text(stage,"重复卡已折为 %d 金币"%int(pull.converted_coins),60,944,420,38,21)
	rarity_marks(card)
	if reward: soft_button(stage,"‹ 返回冒险",16,27,152,48,return_to_adventure)
	if quantity>1:
		text(stage,"第 %d / %d 包"%[floori(float(cursor)/pack_size)+1,quantity],324,898,150,42,18)
	arrow("‹",1,-1)
	arrow("›",473,1)
	text(stage,"%d  /  %d"%[cursor+1,packs.pending(reward).pulls.size()],178,1001,184,40,18)
	soft_button(stage,"开封结果　»",330,1094,175,63,skip)
	if first or index>=seen:
		var foil:=packs.is_foil(card)
		audio.cue("foil" if foil else "flip")
		animation=create_tween()
		if foil:
			var light:=ColorRect.new()
			light.name="FoilReveal"
			host.place(card_holder,light,0,0,390,546)
			light.mouse_filter=MOUSE_FILTER_IGNORE
			var mat:=ShaderMaterial.new()
			mat.shader=REVEAL
			mat.set_shader_parameter("metal",Color("#addccb") if card.reverse else Color("#b9c4ff") if card.rarity=="RR" else Color("#f2d493"))
			light.material=mat
			animation.set_parallel(true)
			animation.tween_method(func(v: float): mat.set_shader_parameter("reveal",v),0.,1.,.95)
			animation.tween_method(func(v: float): face.set_tilt(Vector2(v,v*.3)), -.55,.35,.95)
			animation.chain().tween_callback(light.queue_free)
		else:
			card_holder.scale=Vector2(.06,.98)
			animation.tween_property(card_holder,"scale",Vector2.ONE,.22).set_trans(Tween.TRANS_SINE)

func arrow(symbol: String,x: int,direction: int) -> void:
	var btn: Button=host.button(stage,symbol,x,552,66,101,navigate.bind(direction))
	btn.flat=true
	btn.add_theme_font_size_override("font_size",61)
	for state in ["normal","pressed","hover","focus","disabled"]:
		btn.add_theme_stylebox_override(state,StyleBoxEmpty.new())
		btn.add_theme_color_override("font_"+("color" if state=="normal" else state+"_color"),Color.WHITE)
	btn.disabled=direction<0 and cursor==0
	btn.self_modulate.a=.35 if btn.disabled else .98
	if not btn.disabled:
		var pulse:=btn.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		pulse.tween_property(btn,"self_modulate:a",.49,.65)
		pulse.tween_property(btn,"self_modulate:a",.98,.65)

func card_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed: drag_start=event.global_position
		else:
			var d: Vector2=event.global_position-drag_start
			if absf(d.x)>42 and absf(d.x)>absf(d.y): navigate(1 if d.x<0 else -1)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		face.set_tilt(((event.position/CARD_SIZE)-Vector2(.5,.5))*1.3)

func navigate(direction: int) -> void:
	if mode!="cards": return
	var next:=cursor+direction
	if next>=packs.pending(reward).pulls.size(): skip()
	elif next>=0: view_card(next)

func skip() -> void:
	if not packs.reveal(packs.pending(reward).pulls.size(),reward):
		error_note()
		return
	results()

func results() -> void:
	clear_stage("results")
	studio()
	text(stage,"开封结果 · %d 张"%packs.pending(reward).pulls.size(),40,81,460,71,30,host.NAVY,true)
	var stripe: ColorRect=host.surface(stage,Color.WHITE,0,157,540,5)
	var mat:=ShaderMaterial.new()
	mat.shader=GUIDE
	stripe.material=mat
	var groups: Dictionary={}
	var converted:=0
	for pull: Dictionary in packs.pending(reward).pulls:
		converted+=int(pull.get("converted_coins",0))
		if not groups.has(pull.id): groups[pull.id]={"count":0,"is_new":false}
		groups[pull.id].count+=1
		if int(pull.copies)==1 and int(pull.get("converted_coins",0))==0:
			groups[pull.id].is_new=true
			groups[pull.id].new_art=pull.get("new_art",false)
	if converted>0: text(stage,"重复卡折合 +%d 金币"%converted,35,167,470,36,20,host.TEAL)
	var ids:=groups.keys()
	ids.sort_custom(func(a,b):
		var ar:=rank_of(host.by_id[a])
		var br:=rank_of(host.by_id[b])
		return int(a)<int(b) if ar==br else ar>br)
	var rare:=ids.filter(func(id): return rank_of(host.by_id[id])>=3)
	var ordinary:=ids.slice(rare.size())
	var rare_pages:=ceili(rare.size()/9.)
	var pages:=rare_pages+ceili(ordinary.size()/9.)
	result_page=clampi(result_page,0,pages-1)
	var high:=result_page<rare_pages
	var section: Array=rare if high else ordinary
	var start: int=(result_page if high else result_page-rare_pages)*9
	var visible_count:=mini(9,section.size()-start)
	text(stage,"高稀有度" if high else "普通与反闪",35,10,470,61,23,host.TEAL)
	for i in visible_count:
		var id: String=section[start+i]
		var card: Dictionary=host.by_id[id]
		var group: Dictionary=groups[id]
		var col:=i%3
		var row_length:=mini(3,visible_count-i+col)
		var x:=roundi((540-(row_length*166-22))*.5)+col*166
		var y:=(488 if visible_count<=3 else (392 if visible_count<=6 else 214))+floori(i/3.)*231
		var tile: Button=host.button(stage,"",x,y,144,203,inspect.bind(card))
		tile.name="Print"+str(card.id)
		print_on(tile,card,144,203)
		if group.is_new: badge(tile,-3,-16,true,group.new_art)
		var count:=text(tile,"×%d"%group.count,0,182,60,24,16,Color.WHITE,true)
		count.add_theme_stylebox_override("normal",host.skin(Color("#41536de8"),4))
	if pages>1:
		soft_button(stage,"‹ 上页",60,965,115,52,turn_page.bind(-1)).disabled=result_page==0
		text(stage,"%d / %d"%[result_page+1,pages],185,965,170,52,20)
		soft_button(stage,"下页 ›",365,965,115,52,turn_page.bind(1)).disabled=result_page+1==pages
	if reward:
		soft_button(stage,"返回冒险",44,1090,205,65,finish.bind(false))
		soft_button(stage,"继续开包",270,1090,225,65,finish_adventure_pack).disabled=packs.adventure_packs()==0
		return
	soft_button(stage,"查看收藏",44,1090,165,65,finish.bind(true))
	soft_button(stage,"继续",239,1090,257,65,finish.bind(false))

func turn_page(delta: int) -> void:
	result_page+=delta
	results()

func finish(collection: bool) -> void:
	if not packs.finish(reward):
		error_note()
		return
	result_page=0
	if collection: host.open_owned_gallery()
	elif reward: return_to_adventure()
	else: shop()

func finish_adventure_pack() -> void:
	if not packs.finish(true):
		error_note()
		return
	result_page=0
	shop()

func return_to_adventure() -> void:
	host.adventure_room(false,adventure_credit_coins)
