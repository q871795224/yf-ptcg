extends Control
var energy_icons: Dictionary=Face.ENERGY.merged({"Y":preload("res://assets/e-fairy.png")})
signal dismissed
signal chose_attack(index: int)
signal chose_retreat
signal chose_play
signal chose_tools
signal chose_status

var font: Font
var record: Dictionary
var detail: ColorRect
var skill_mode := false
var dragging := false
const Floating = preload("res://FloatingCard.gd")
var floating := Floating.new()
const Glow := preload("res://SelectionGlow.gd")
const Face := preload("res://LayeredFace.gd")
var glow_targets: Dictionary = {}
var energy_flash := ShaderMaterial.new()
var retreat: Button
var live_hp: Label
var hp_plate := Panel.new()
var hp_bar := ProgressBar.new()
var hp_type := TextureRect.new()
const MoveRow := preload("res://MoveRow.gd")
var primary_row := MoveRow.new()
var secondary_row := MoveRow.new()
var gx_row := MoveRow.new()
var gx_skill: Button
var action_surface := ColorRect.new()
var action_material := ShaderMaterial.new()
var hp_material := ShaderMaterial.new()
var energy_badge: Panel
var attached: HBoxContainer
var retreat_cost: HBoxContainer
var unused_skill: Button
var face_switch: Button
var detail_attack: Button
var play_card: Button
var tools_card: Button
var status_card: Button

func _ready() -> void:
	mouse_filter=MOUSE_FILTER_IGNORE
	font=load("res://assets/font.ttf")
	floating.battle_tilt=true
	floating.layer=preload("res://PlainCardFace.gd").new()
	build_detail()
	for control in [detail_attack,unused_skill,gx_skill]:
		register_glow(control,.8,12)
	hide()

func label(text: String, font_size: int) -> Label:
	var result := Label.new()
	result.text = text
	result.add_theme_font_size_override("font_size",font_size)
	result.add_theme_color_override("font_color",Color("4c607a"))
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(result)
	return result

func style(fill: Color) -> StyleBoxFlat:
	var result := StyleBoxFlat.new()
	result.bg_color = fill
	result.border_color = Color("a3ccdd")
	result.set_border_width_all(1)
	result.set_corner_radius_all(18)
	return result

func button(text: String, callback: Callable, parent: Node = null) -> Button:
	if parent == null: parent = self
	var result := Button.new()
	result.text = text
	result.add_theme_stylebox_override("normal",style(Color("f9fdff")))
	result.add_theme_stylebox_override("hover",style(Color("e0f4fb")))
	result.add_theme_stylebox_override("pressed",style(Color("b4dfed")))
	result.add_theme_color_override("font_color",Color("45607a"))
	result.add_theme_color_override("font_hover_color",Color("213d52"))
	result.add_theme_color_override("font_pressed_color",Color("213d52"))
	parent.add_child(result)
	if callback.is_valid(): result.pressed.connect(callback)
	return result

func place(control: Control, x: float, y: float, w: float, h: float) -> void:
	var k := size / Vector2(540,1200)
	control.position = Vector2(x,y)*k
	control.size = Vector2(w,h)*k

func layout() -> void:
	var k := size/Vector2(540,1200)
	var fs := minf(k.x,k.y)
	detail.size = size
	place(face_switch,359,141,151,52)
	place(play_card,150,1050,240,58)
	place(status_card,27,141,314,52)
	place(tools_card,27,202,486,45)
	if skill_mode:
		place(floating,135,510,385,612)
	else:
		place(floating,-30,184,600,846)
	place(hp_plate,374,551,124,56)
	place(live_hp,5,2,69,39)
	place(hp_type,82,8,36,36)
	place(hp_bar,14,43,61,7)
	live_hp.add_theme_font_size_override("font_size",roundi(27*fs))
	var move_top := 740. if gx_skill.visible else (847. if unused_skill.visible else 912.)
	for pair in [[detail_attack,primary_row],[unused_skill,secondary_row],[gx_skill,gx_row]]:
		var move_button: Button = pair[0]
		if not move_button.visible: continue
		var move_row: Control = pair[1]
		var row_width := 418.0
		var row_height: float = maxf(42,move_row.content_height()*row_width/MoveRow.WIDTH)
		place(move_button,73,move_top,440,row_height+12)
		place(move_row,11,6,row_width,row_height)
		move_top += row_height+20
	place(retreat,322,1040,188,44)
	place(energy_badge,45,1040,10+38*mini(7,attached.get_child_count()),44)
	energy_badge.clip_contents=true
	attached.position = Vector2(4,2)*k
	attached.size = Vector2(38*attached.get_child_count(),36)*k
	for row in [retreat_cost,attached]:
		row.add_theme_constant_override("separation",roundi(3*fs))
		for icon in row.get_children():
			if icon is TextureRect: icon.custom_minimum_size = Vector2.ONE*(32 if row == attached else 21)*fs
			if icon is Label: icon.add_theme_font_size_override("font_size",roundi(18*fs))
	retreat_cost.position = Vector2(16,13)*k
	retreat.add_theme_font_size_override("font_size",roundi(18*fs))
	refresh_glows()
	queue_redraw()

func build_detail() -> void:
	detail = ColorRect.new()
	detail.color = Color(.04,.08,.13,.97)
	detail.mouse_filter = Control.MOUSE_FILTER_STOP
	detail.visible = false
	add_child(detail)
	detail.add_child(floating)
	detail.gui_input.connect(focus_input)
	face_switch=button("",Callable(),detail)
	face_switch.toggle_mode=true
	face_switch.toggled.connect(switch_face)
	play_card=button("使用此卡",func(): close_card(); chose_play.emit(),detail)
	play_card.hide()
	tools_card=button("",func(): close_card(); chose_tools.emit(),detail)
	status_card=button("",func(): close_card(); chose_status.emit(),detail)
	detail_attack = button("",choose.bind(0),detail)
	var action_style := style(Color("ffd69e"))
	action_style.border_color = Color("ffedd0")
	action_style.set_border_width_all(3)
	action_style.shadow_color = Color("76512a55")
	action_style.shadow_size = 4
	for state in ["normal","hover","pressed"]:
		detail_attack.add_theme_stylebox_override(state,action_style)
	var pattern_shader := Shader.new()
	pattern_shader.code = """shader_type canvas_item;
uniform sampler2D pattern : source_color, repeat_enable, filter_linear;
uniform vec4 affinity : source_color;
uniform vec2 extent;
uniform bool disabled=false;
void fragment(){
	vec2 p=UV*extent;
	vec2 q=abs(p-extent*.5)-extent*.5+vec2(15.);
	float dist=length(max(q,vec2(0.)))+min(max(q.x,q.y),0.)-15.;
	vec3 tile=texture(pattern,p/vec2(260.,455.)).rgb;
	float edge=pow(abs(UV.x*2.-1.),2.);
	vec3 rich = affinity.rgb*vec3(1.,.83,.76);
	vec3 c=mix(rich,vec3(1.,.94,.80),.30+.58*UV.x+.16*sin(UV.y*3.14));
	c=mix(c,tile,.06+.21*edge);
	c=mix(c,vec3(.99,.88,.78),smoothstep(-5.,-2.,dist));
	if(disabled)c=vec3(dot(c,vec3(.299,.587,.114)))*vec3(.9,.93,.95);
	COLOR=vec4(c,1.-smoothstep(-1.5,0.,dist));
}"""
	action_material.shader = pattern_shader
	action_surface.material = action_material
	action_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail_attack.add_child(action_surface)
	action_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	action_surface.resized.connect(func() -> void: action_material.set_shader_parameter("extent",action_surface.size))
	primary_row.ruled = false
	secondary_row.ruled = false
	detail_attack.add_child(primary_row)
	detail_attack.add_theme_color_override("font_color",Color("193952"))
	unused_skill = button("",choose.bind(1),detail)
	for state in ["normal","hover","pressed"]:
		unused_skill.add_theme_stylebox_override(state,action_style)
	var second_surface := ColorRect.new()
	second_surface.material=action_material
	second_surface.mouse_filter=MOUSE_FILTER_IGNORE
	unused_skill.add_child(second_surface)
	second_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	unused_skill.add_child(secondary_row)
	secondary_row.modulate = Color("cdd3db")
	unused_skill.add_theme_stylebox_override("disabled",style(Color("cad5dd")))
	unused_skill.add_theme_color_override("font_disabled_color",Color("4c5f70"))
	gx_skill = button("",choose.bind(2),detail)
	for state in ["normal","hover","pressed","disabled"]:
		gx_skill.add_theme_stylebox_override(state,action_style)
	var gx_surface := ColorRect.new()
	gx_surface.material = action_material
	gx_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gx_skill.add_child(gx_surface)
	gx_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gx_row.ruled = false
	gx_skill.add_child(gx_row)
	retreat = button("撤退",func(): close_card(); chose_retreat.emit(),detail)
	retreat.disabled = true
	retreat.add_theme_stylebox_override("disabled",style(Color("c9d3db")))
	retreat.add_theme_color_override("font_disabled_color",Color("4c5f70"))
	hp_plate.mouse_filter = MOUSE_FILTER_IGNORE
	hp_plate.add_theme_stylebox_override("panel",style(Color("fbd2a3")))
	detail.add_child(hp_plate)
	var hp_surface := ColorRect.new()
	hp_material.shader = pattern_shader
	hp_surface.material = hp_material
	hp_surface.mouse_filter = MOUSE_FILTER_IGNORE
	hp_plate.add_child(hp_surface)
	hp_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hp_surface.resized.connect(func() -> void: hp_material.set_shader_parameter("extent",hp_surface.size))
	hp_type.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hp_type.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hp_type.mouse_filter = MOUSE_FILTER_IGNORE
	hp_plate.add_child(hp_type)
	hp_bar.mouse_filter = MOUSE_FILTER_IGNORE
	hp_bar.show_percentage = false
	hp_bar.add_theme_stylebox_override("background",style(Color("424554")))
	hp_bar.add_theme_stylebox_override("fill",style(Color("7cbe55")))
	hp_plate.add_child(hp_bar)
	live_hp = label("",32)
	live_hp.reparent(hp_plate)
	live_hp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	live_hp.add_theme_color_override("font_color",Color("273142"))
	live_hp.add_theme_color_override("font_outline_color",Color("fff7e9"))
	live_hp.add_theme_constant_override("outline_size",3)
	live_hp.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var flash_shader := Shader.new()
	flash_shader.code = """shader_type canvas_item;
void vertex(){ VERTEX.y -= 2.0*(1.-cos(TIME*1.745)); }
void fragment(){
	vec4 tex=texture(TEXTURE,UV);
	float p=fract(TIME/3.6);
	float gleam=.57*smoothstep(.28,.50,p)*(1.-smoothstep(.52,.83,p));
	COLOR=vec4(mix(tex.rgb,vec3(1.),gleam),tex.a);
}
"""
	energy_flash.shader = flash_shader
	energy_badge = Panel.new()
	energy_badge.mouse_filter = MOUSE_FILTER_IGNORE
	energy_badge.add_theme_stylebox_override("panel",style(Color("e2ddd48a")))
	detail.add_child(energy_badge)
	attached = icon_row(energy_badge)
	retreat_cost = icon_row(retreat)

func register_glow(control: Control,strength: float,radius: float) -> void:
	var glow := Glow.new()
	glow.attach(control,strength,radius)
	glow_targets[control] = glow

func refresh_glows() -> void:
	for control: Control in glow_targets:
		var enabled := control.is_visible_in_tree()
		if control is BaseButton:
			enabled = enabled and not control.disabled
		
		glow_targets[control].visible = enabled

func icon_row(parent: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(row)
	return row

func fill_energy(row: HBoxContainer, codes: Array) -> void:
	for child in row.get_children():
		row.remove_child(child)
		child.queue_free()
	for code in codes:
		var icon := TextureRect.new()
		icon.texture = energy_icons.get(code,energy_icons["C"])
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if row == attached: icon.material = energy_flash
		icon.mouse_filter = MOUSE_FILTER_IGNORE
		row.add_child(icon)

func cost_symbols(cost: String) -> Array:
	var result := []
	for symbol in cost: result.append(symbol)
	return result


func choose(index: int) -> void:
	close_card()
	chose_attack.emit(index)

func close_card() -> void:
	dragging=false
	floating.set_process(false)
	hide()
	dismissed.emit()

func focus_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		if floating.get_rect().has_point(event.position) and not skill_mode:
			dragging=true
		else: close_card()

func _input(event: InputEvent) -> void:
	if not visible: return
	if event is InputEventMouseMotion and dragging and not skill_mode:
		floating.turn(event.relative*540/size.x)
	elif event is InputEventMouseButton and not event.pressed: dragging=false
	elif event.is_action_pressed("ui_cancel"):
		close_card()
		get_viewport().set_input_as_handled()

static func present_alternate(host: Control,card: Dictionary,switch: Button,display: Callable) -> void:
	if card.has("full_print"):
		display.call(preload("res://CardArt.gd").read(card.reference))
		return
	switch.text="载入中文…"
	var uid: String=str(card.get("uid",str(card.get("set_code",""))+"_"+str(card.get("card_index",""))))
	preload("res://OriginalPrint.gd").show_chinese(host,card,func(tex):
		if switch.button_pressed and switch.get_meta("uid","")==uid:
			display.call(tex)
			switch.text="模板",func():
		if switch.button_pressed and switch.get_meta("uid","")==uid:
			if card.has("reference"):
				display.call(preload("res://CardArt.gd").read(card.reference))
				switch.text="英文参考 · 返回"
			else:
				switch.text="原版加载失败 · 返回")

func switch_face(original: bool) -> void:
	face_switch.text=preload("res://OriginalPrint.gd").switch_label(record,original)
	if original: present_alternate(self,record,face_switch,floating.set_front)
	else: floating.use_layered(record,font)

func present(value: Dictionary, front: Texture2D, allowed: Array) -> void:
	play_card.hide()
	tools_card.text="附着道具 · "+str(value.get("tools_text",""))
	tools_card.visible=not str(value.get("tools_text","")).is_empty()
	status_card.text="状态 · "+str(value.get("status_text",""))
	status_card.visible=not str(value.get("status_text","")).is_empty()
	record=value
	face_switch.set_pressed_no_signal(false)
	face_switch.set_meta("uid",str(value.get("set_code",""))+"_"+str(value.get("card_index","")))
	face_switch.text=preload("res://OriginalPrint.gd").switch_label(value,false)
	face_switch.visible=value.has("reference") or value.has("cn_url")
	skill_mode=not allowed.is_empty()
	var skill := skill_mode
	dragging=false
	detail.color = Color(.07,.12,.21,.45 if skill else .10)
	floating.show()
	var desired=preload("res://EnergyFace.gd") if record.card_type=="Basic Energy" else preload("res://PlainCardFace.gd")
	if record.has("full_print") or record.get("full_art",false): desired=Face
	if floating.layer.get_script()!=desired: floating.replace_face(desired.new())
	floating.present(front,skill)
	floating.use_layered(record,font)
	for control in [detail_attack,unused_skill,gx_skill,retreat,hp_plate,energy_badge]: control.visible=skill
	if skill:
		var moves: Array=record.attacks
		unused_skill.visible=moves.size()>1
		gx_skill.visible=moves.size()>2
		for i in moves.size():
			var row: Control=[primary_row,secondary_row,gx_row][i]
			var btn: Button=[detail_attack,unused_skill,gx_skill][i]
			var move: Dictionary = moves[i].duplicate()
			if move.get("is_gx_attack",false) and record.has("attack_reasons") and record.attack_reasons[i]=="本局已经使用过 GX 招式": move.name+=" · 已使用"
			row.bind(move,false,font,energy_icons)
			btn.disabled=not allowed[i]
			btn.tooltip_text=str(record.get("attack_reasons",[])[i]) if record.has("attack_reasons") else ""
			row.modulate=Color.WHITE
			btn.get_child(0).visible=true
			var surface: ColorRect=btn.get_child(0)
			var mat:=action_material.duplicate() as ShaderMaterial
			mat.set_shader_parameter("pattern",affinity_pattern(str(record.energy_type)))
			mat.set_shader_parameter("affinity",Color(str(Face.TINT[record.energy_type])) if allowed[i] else Color("#9a9fa8"))
			mat.set_shader_parameter("disabled",not allowed[i])
			surface.material=mat
			if not surface.resized.is_connected(update_extent.bind(surface)): surface.resized.connect(update_extent.bind(surface))
			update_extent(surface)
		var code: String=record.energy_type
		for mat in [action_material,hp_material]:
			mat.set_shader_parameter("pattern",affinity_pattern(code))
			mat.set_shader_parameter("affinity",Color(str(Face.TINT[code])))
		hp_bar.max_value=record.hp
		hp_bar.value=record.remaining
		live_hp.text=str(record.remaining)
		hp_type.texture=energy_icons[code]
		fill_energy(attached,record.attached_energy)
		energy_badge.visible=not record.attached_energy.is_empty()
		fill_energy(retreat_cost,cost_symbols("C".repeat(record.retreat_cost)))
	show()
	detail.show()
	layout()


func update_extent(surface: ColorRect) -> void:
	(surface.material as ShaderMaterial).set_shader_parameter("extent",surface.size)

func affinity_pattern(code: String) -> Texture2D:
	var path:="res://assets/pattern_"+code+".png"
	return load(path) if ResourceLoader.exists(path) else preload("res://assets/pattern_C.png")
