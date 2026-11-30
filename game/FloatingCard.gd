extends SubViewportContainer
## A transparent, native-resolution layer for the card lifted above the HUD.
var face_view := SubViewport.new()
const Face = preload("res://LayeredFace.gd")
var layer: Face
var view := SubViewport.new()
var camera := Camera3D.new()
var inspection_area := Vector2.ZERO
var pivot := Node3D.new()
var front := Sprite3D.new()
var back := Sprite3D.new()
var rounded_back := ShaderMaterial.new()
var pose_tween: Tween
var orbit_time := 0.0
var lighting_time := 0.0
var battle_tilt:=false
var yaw := 0.0
var pitch := 0.0

func _ready() -> void:
	set_process(false)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stretch = true
	add_child(view)
	if layer == null: layer=Face.new()
	face_view.size = Vector2i(layer.FACE)
	face_view.disable_3d = true
	face_view.transparent_bg = true
	face_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	view.add_child(face_view)
	face_view.add_child(layer)
	layer.size = layer.FACE
	view.own_world_3d = true
	view.transparent_bg = true
	view.gui_disable_input = true
	view.add_child(camera)
	camera.position.z = 8
	camera.fov = 32
	view.add_child(pivot)
	for face in [front,back]:
		pivot.add_child(face)
		face.pixel_size = 1
		face.double_sided = false
		face.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	back.texture = preload("res://assets/back.jpg")
	var reverse_shader := Shader.new()
	reverse_shader.code = """shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2D card_back : source_color, filter_linear;
void fragment() {
	vec2 q = abs((UV-0.5)*vec2(840.,1174.))-vec2(379.,546.);
	if (length(max(q,vec2(0.)))+min(max(q.x,q.y),0.) > 41.) discard;
	ALBEDO = texture(card_back,UV).rgb;
}"""
	rounded_back.shader = reverse_shader
	rounded_back.set_shader_parameter("card_back",back.texture)
	back.rotation.y = PI
	back.position.z = -.005

# The container normally rasterizes at logical UI resolution. Match the phone's
# screen pixels for the single inspected card while keeping the HUD in design units.
func fit_inspector(area: Vector2) -> void:
	inspection_area=area
	camera.fov=28.
	update_inspector_resolution()
	get_viewport().size_changed.connect(update_inspector_resolution)

func update_inspector_resolution() -> void:
	var parent_control:=get_parent() as Control
	var to_pixels:=get_viewport().get_final_transform()*parent_control.get_global_transform_with_canvas()
	var density:=clampf(to_pixels.get_scale().x,1.,2.5)
	size=(inspection_area*density).round()
	scale=inspection_area/size
	var face_width:=clampi(ceili(size.x),int(Face.FACE.x),1260)
	face_view.size_2d_override=Vector2i(Face.FACE)
	face_view.size_2d_override_stretch=true
	face_view.size=Vector2i(face_width,roundi(face_width*Face.FACE.y/Face.FACE.x))
	if front.texture==face_view.get_texture():
		set_front(front.texture)
		update_foil()

func replace_face(next: Face) -> void:
	face_view.remove_child(layer)
	layer.queue_free()
	layer=next
	face_view.add_child(layer)
	layer.size=Face.FACE

func present(texture: Texture2D, skill: bool) -> void:
	layer.battle_focus = skill
	orbit_time = 0
	pivot.position = Vector3.ZERO
	set_process(skill)
	set_front(texture)
	var back_scale:=minf(2.65/back.texture.get_width(),3.70/back.texture.get_height())
	back.scale=Vector3(back_scale,back_scale,1.)
	yaw = -0.16 if skill else 0.08
	pitch = -0.09 if skill else -0.04
	if pose_tween: pose_tween.kill()
	pivot.rotation = Vector3(pitch-.04,yaw+.06,.018)
	pivot.scale = Vector3.ONE*.82
	pose_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	pose_tween.tween_property(pivot,"rotation",Vector3(pitch,yaw,0),.18)
	pose_tween.tween_property(pivot,"scale",Vector3.ONE,.18)

func set_front(texture: Texture2D) -> void:
	back.material_override = rounded_back if texture == face_view.get_texture() else null
	front.texture = texture
	var factor:=minf(2.65/texture.get_width(),3.70/texture.get_height())
	front.scale=Vector3(factor,factor,1.)

func use_layered(card: Dictionary,font: Font) -> void:
	layer.bind(card,font)
	lighting_time = 0.
	set_process(true)
	set_front(face_view.get_texture())
	update_foil()

func update_foil() -> void:
	if front.texture == face_view.get_texture():
		var lamp := Vector2(.23*sin(orbit_time*1.2),.16*sin(orbit_time*.91))
		layer.set_tilt(Vector2(sin(yaw)*cos(pitch),sin(pitch))+lamp)
		layer.queue_redraw()
		face_view.render_target_update_mode = SubViewport.UPDATE_ONCE

func turn(delta: Vector2) -> void:
	if pose_tween: pose_tween.kill()
	pivot.scale = Vector3.ONE
	if battle_tilt:
		yaw=clampf(yaw+delta.x*.0035,-.21,.21)
		pitch=clampf(pitch+delta.y*.0027,-.14,.14)
	else:
		yaw+=delta.x*.009
		pitch=clampf(pitch+delta.y*.006,-1.,1.)
	pivot.rotation = Vector3(pitch,yaw,0)
	update_foil()

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	orbit_time += delta
	lighting_time += delta
	if lighting_time >= 1./30.:
		lighting_time = fmod(lighting_time,1./30.)
		update_foil()
	if not layer.battle_focus: return
	var t := orbit_time*1.85
	pivot.position = Vector3(.034*cos(t),.046*sin(t),.011*cos(t))
	if not pose_tween.is_running():
		pivot.rotation = Vector3(pitch+.012*sin(t),yaw+.022*cos(t),.026+.014*sin(t))
