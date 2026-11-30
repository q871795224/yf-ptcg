extends Control
## A two-sided, air-filled pouch, split along the seal so the peeled foil can lift independently.
signal inspect_tapped
signal cut_changed(value: float)
signal torn

const SHADER=preload("res://PackPouch.gdshader")
const HEIGHT:=3.85
const CAMERA_HEIGHT:=4.10
const CUT_V:=.126
const COLS:=48
const ROWS:=24
const TAP_DELAY:=.37
var print_texture: Texture2D
var stack_size:=1
var ink:=Color.WHITE
var cutting:=false
var locked:=false
var progress:=0.
var yaw:=0.
var pitch:=0.
var view:=SubViewport.new()
var pouch:=Node3D.new()
var materials: Array[ShaderMaterial]=[]
var held:=false
var moved:=false
var tapped_pouch:=false
var down_at:=Vector2.ZERO
var last_at:=Vector2.ZERO
var tap_timer:=Timer.new()
var reset_pose: Tween
var returning:=false

func _ready() -> void:
	view.size=Vector2i(740,944)
	view.transparent_bg=true
	view.own_world_3d=true
	view.msaa_3d=Viewport.MSAA_2X
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(view)
	var world:=WorldEnvironment.new()
	world.environment=Environment.new()
	world.environment.background_mode=Environment.BG_COLOR
	world.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color=Color("#fbfdff")
	world.environment.ambient_light_energy=.92
	view.add_child(world)
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect=Camera3D.KEEP_HEIGHT
	camera.size=camera_height()
	camera.position.y=camera_offset()
	camera.position.z=6.
	view.add_child(camera)
	for angles: Vector3 in [Vector3(-16,-28,0),Vector3(20,144,0)]:
		var light:=DirectionalLight3D.new()
		light.rotation_degrees=angles
		light.light_color=Color("#fff9ef") if angles.y<0 else Color("#bfdfff")
		light.light_energy=.54 if angles.y<0 else .72
		view.add_child(light)
	view.add_child(pouch)
	for side in 2:
		var face:=MeshInstance3D.new()
		face.mesh=make_mesh(side)
		var material:=ShaderMaterial.new()
		material.shader=SHADER
		material.set_shader_parameter("reverse_side",side==1)
		material.set_shader_parameter("inspecting",not cutting)
		material.set_shader_parameter("print_map",print_texture)
		material.set_shader_parameter("ink",ink)
		face.material_override=material
		materials.append(material)
		pouch.add_child(face)
		if stack_size>1:
			for layer in range(1,stack_size):
				var copy:=MeshInstance3D.new()
				copy.mesh=face.mesh
				copy.material_override=material
				# Aligned printed faces with a small exposed lip on each crimp.
				copy.position=Vector3(0.,layer*.012,-layer*.084)
				pouch.add_child(copy)
	var image:=TextureRect.new()
	image.texture=view.get_texture()
	image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	image.mouse_filter=MOUSE_FILTER_IGNORE
	add_child(image)
	image.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	tap_timer.one_shot=true
	tap_timer.wait_time=TAP_DELAY
	add_child(tap_timer)
	tap_timer.timeout.connect(func(): if not cutting and not locked and not held: inspect_tapped.emit())
	pose()

func make_mesh(side: int) -> ArrayMesh:
	var vertices:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var uvs:=PackedVector2Array()
	var physical_uv:=PackedVector2Array()
	var colors:=PackedColorArray()
	var indices:=PackedInt32Array()
	var sign_z:=1. if side==0 else -1.
	for section in 2:
		var start:=vertices.size()
		var rows:=6 if section==0 else ROWS
		for row in rows+1:
			var v:=lerpf(0.,CUT_V,float(row)/rows) if section==0 else lerpf(CUT_V,1.,float(row)/rows)
			for col in COLS+1:
				var u:=float(col)/COLS
				var breadth:=sin(PI*u)
				var length:=sin(PI*v)
				var depth:=(.038 if stack_size>1 else .145)*breadth*length
				var crimp:=(1.-smoothstep(0.,.075,minf(v,1.-v)))*sin(col*PI*.5)*.012
				vertices.append(Vector3((u-.5)*(2.-.044*length),(0.5-v)*HEIGHT,sign_z*(depth+crimp)))
				normals.append(Vector3(-.145*PI*.5*cos(PI*u)*length,.145*PI/HEIGHT*breadth*cos(PI*v),sign_z).normalized())
				uvs.append(Vector2(u if side==0 else 1.-u,v))
				physical_uv.append(Vector2(u,v))
				colors.append(Color(1. if section==0 else 0.,0,0))
		for row in rows:
			for col in COLS:
				var a:=start+row*(COLS+1)+col
				var b:=a+COLS+1
				if side==0: indices.append_array([a,a+1,b,a+1,b+1,b])
				else: indices.append_array([a,b,a+1,a+1,b,b+1])
	var arrays: Array=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_TEX_UV]=uvs
	arrays[Mesh.ARRAY_TEX_UV2]=physical_uv
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

func pose() -> void:
	pouch.rotation_degrees=Vector3(pitch,yaw,0.)
	pouch.position=pouch.transform.basis*Vector3(0.,0.,(stack_size-1)*.042)
	view.render_target_update_mode=SubViewport.UPDATE_ONCE if cutting else SubViewport.UPDATE_ALWAYS

func recenter() -> void:
	yaw=wrapf(yaw,-180.,180.)
	if reset_pose: reset_pose.kill()
	reset_pose=create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	reset_pose.tween_method(func(v: float): yaw=v; pose(),yaw,0.,.25)
	reset_pose.tween_method(func(v: float): pitch=v; pose(),pitch,0.,.25)

func camera_height() -> float:
	return CAMERA_HEIGHT+(.6 if cutting and stack_size>1 else 0.)

func camera_offset() -> float:
	return .24 if cutting and stack_size>1 else 0.

func seal_line() -> Rect2:
	var width_px:=size.x*2./(camera_height()*view.size.x/view.size.y)
	var y:=size.y*(.5+((CUT_V-.5)*HEIGHT+camera_offset())/camera_height())
	return Rect2((size.x-width_px)*.5,y,width_px,0.)

func set_cut(value: float) -> void:
	progress=clampf(value,0.,1.)

	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	cut_changed.emit(progress)

func _process(delta: float) -> void:
	if returning:
		set_cut(move_toward(progress,0.,delta*3.8))
		returning=progress>0.

func _gui_input(event: InputEvent) -> void:
	if locked: return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			down_at=event.position
			last_at=down_at
			moved=false
			if cutting:
				var seam:=seal_line()
				held=absf(down_at.x-seam.position.x)<=24. and absf(down_at.y-seam.position.y)<=29.
				if held:
					returning=false
					set_cut(0.)
			else:
				# The inspection surface accepts drags even with the pouch turned edge-on.
				var half_width:=seal_line().size.x*.5
				var projected:=half_width*(absf(cos(deg_to_rad(yaw)))+.145*absf(sin(deg_to_rad(yaw))))
				var extent:=Vector2(maxf(16.,projected),size.y*.5*HEIGHT/CAMERA_HEIGHT)
				tapped_pouch=Rect2(size*.5-extent,extent*2.).has_point(down_at)
				held=true
				if reset_pose: reset_pose.kill()
				if not tap_timer.is_stopped() or event.double_click:
					tap_timer.stop()
					moved=true
					recenter()
		else:
			if held and not cutting and not moved and tapped_pouch and not event.canceled: tap_timer.start()
			held=false
			if cutting: returning=progress>0. and not locked
		accept_event()
	elif held and event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		if cutting:
			var seam:=seal_line()
			if absf(event.position.y-seam.position.y)>36.:
				held=false
				returning=true
			else:
				set_cut((event.position.x-seam.position.x)/seam.size.x)
				if progress>=1.:
					held=false
					locked=true
					torn.emit()
		else:
			if down_at.distance_to(event.position)>7.: moved=true
			if moved and (not reset_pose or not reset_pose.is_running()):
				yaw=wrapf(yaw+(event.position.x-last_at.x)*.78,-180.,180.)
				pitch=clampf(pitch+(event.position.y-last_at.y)*.27,-24.,24.)
				pose()
		last_at=event.position
		accept_event()

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		held=false
		if is_instance_valid(tap_timer): tap_timer.stop()
		returning=cutting and not locked
