extends Node3D
## World coordinates use one unit per nominal board pixel at the centre line.
var camera := Camera3D.new()
var pieces: Array[Sprite3D] = []

func _ready() -> void:
	add_child(camera)
	camera.near = 1
	camera.far = 8000
	camera.fov = 31
	camera.position = Vector3(0,-30,2165)
	camera.current = true
	var mat := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2400,2300)
	mat.mesh = quad
	mat.rotation.x = deg_to_rad(-22)
	mat.position.z = -4
	var shader := Shader.new()
	shader.code = """shader_type spatial;
render_mode unshaded;
void fragment() {
	vec2 p = (UV - vec2(0.5)) * vec2(2400.0,2300.0);
	float r = length(p);
	vec3 c = mix(vec3(.91,.91,.97),vec3(.64,.83,.94),smoothstep(80.,600.,r));
	if (abs(p.y)<7. || (r<95. && r>69.)) c=vec3(.96,.98,1.);
	if (r>598.) c = p.y<0. ? vec3(.91,.68,.64) : vec3(.43,.81,.86);
	if (r>607.) c=vec3(.96,.98,1.);
	if (r>616.) c=vec3(.66,.75,.85);
	if (r>621.) c=vec3(.85,.90,.97);
	ALBEDO=c;
}"""
	var material := ShaderMaterial.new()
	material.shader = shader
	mat.material_override = material
	add_child(mat)

func table_point(x: float,y: float,height: float) -> Vector3:
	var tilt := Basis(Vector3.RIGHT,deg_to_rad(-22))
	return tilt * Vector3(x-270,(570-y)*1.075,height)

func add_card(texture: Texture2D) -> Sprite3D:
	var card := Sprite3D.new()
	card.texture = texture
	card.pixel_size = 1
	card.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	card.render_priority = 1
	card.no_depth_test = false
	add_child(card)
	pieces.append(card)
	return card

func pose(card: Sprite3D, center: Vector2, width: float, height := 3.0, angle := 0.0) -> void:
	card.position = table_point(center.x,center.y,height)
	card.rotation = Vector3(deg_to_rad(-22),0,0)
	card.rotate_object_local(Vector3.UP,angle)
	card.scale = Vector3.ONE * width/card.texture.get_width()

func bounds(card: Sprite3D) -> Rect2:
	var half := card.texture.get_size()*.5
	var rect := Rect2(camera.unproject_position(card.to_global(Vector3(-half.x,half.y,0))),Vector2.ZERO)
	for uv in [Vector2(1,1),Vector2(-1,-1),Vector2(1,-1)]:
		rect = rect.expand(camera.unproject_position(card.to_global(Vector3(half.x*uv.x,half.y*uv.y,0))))
	return rect

func add_pile(texture: Texture2D, center: Vector2, count: int, turn: float) -> Sprite3D:
	var thickness := maxf(2,count*.5)
	var top := Sprite3D.new()
	top.texture = texture
	top.pixel_size = 1
	top.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	top.render_priority = 1
	add_child(top)
	pose(top,center,65,2+thickness)
	top.rotate_object_local(Vector3.BACK,turn)
	var body := MeshInstance3D.new()
	var box := BoxMesh.new()
	var depth := thickness/top.scale.x
	box.size = Vector3(texture.get_width()*.985,texture.get_height()*.985,depth)
	body.mesh = box
	body.position.z = -depth*.5-4
	var shader := Shader.new()
	shader.code = """shader_type spatial;
render_mode unshaded;
void fragment(){
	ALBEDO=mix(vec3(.48,.55,.64),vec3(.79,.83,.85),UV.y);
}"""
	var material := ShaderMaterial.new()
	material.shader = shader
	body.material_override = material
	top.add_child(body)
	return top


func animate_shuffle(top: Sprite3D,count: int,tween: Tween) -> void:
	var lift:=mini(4,count)
	var direction:=1. if top.position.x<0. else -1.
	for i in lift:
		var card:=Sprite3D.new()
		card.texture=top.texture
		card.pixel_size=top.pixel_size
		card.texture_filter=top.texture_filter
		card.render_priority=2
		card.transform=top.transform
		add_child(card)
		card.hide()
		var delay:=i*.055
		var offset:=Vector3(direction*(38.+i*13.),68.+i*13.,88.+i*9.)
		var tilt:=Vector3(-(.82+i*.12),0.,direction*(.14+i*.07))
		tween.tween_callback(card.show).set_delay(delay)
		tween.tween_method(func(progress: float):
			var arc:=sin(progress*PI)
			card.position=top.position+offset*arc
			card.rotation=top.rotation+tilt*arc
		,0.,1.,.36).set_delay(delay)
		tween.tween_callback(card.queue_free).set_delay(delay+.36)

func pile_face(top: Sprite3D,image: Texture2D) -> void:
	if top.texture==image: return
	# Keep the face and the stack body in the same world-space rectangle.
	var dimensions:=Vector2(top.texture.get_size())*top.pixel_size
	top.texture=image
	top.scale.x*=dimensions.x/image.get_width()
	top.scale.y*=dimensions.y/image.get_height()
	var body:=top.get_child(0) as MeshInstance3D
	var box:=body.mesh as BoxMesh
	body.scale.x=float(image.get_width())*.985/box.size.x
	body.scale.y=float(image.get_height())*.985/box.size.y
