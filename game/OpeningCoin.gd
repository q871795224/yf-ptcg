extends SubViewportContainer
signal tossed
signal landed
var disk:=MeshInstance3D.new()
var winner:=0
var tossing:=false
var press_y:=0.
var tracking:=false
var gravity:=Vector3.ZERO
var previous_peak:=Vector3.ZERO
var peak_age:=1.
var age:=0.
var last_direction:=1.

func _ready() -> void:
	stretch=true
	mouse_filter=MOUSE_FILTER_STOP
	var view:=SubViewport.new()
	view.own_world_3d=true
	view.transparent_bg=true
	view.gui_disable_input=true
	add_child(view)
	var camera:=Camera3D.new()
	camera.position.z=1.24
	camera.fov=28
	view.add_child(camera)
	view.add_child(disk)
	disk.mesh=preload("res://assets/coin.obj")
	disk.rotation.x=1.34
	var shader:=Shader.new()
	shader.code="""shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D heads:source_color;
uniform sampler2D tails:source_color;
varying float height;
void vertex(){height=VERTEX.y;}
void fragment(){
	vec3 base=height>.005?texture(heads,vec2(1.)-UV).rgb:texture(tails,UV).rgb;
	if(height<-.004) base=mix(vec3(.18,.21,.25),vec3(.72,.78,.82),smoothstep(.002,.22,base.r));
	float sheen=pow(max(0.,dot(normalize(NORMAL),normalize(vec3(-.4,.4,1.)))),9.);
	ALBEDO=base*(.78+.22*abs(NORMAL.z))+vec3(1.,.88,.54)*(.03+.19*sheen);
}"""
	var mat:=ShaderMaterial.new()
	mat.shader=shader
	mat.set_shader_parameter("heads",preload("res://assets/coin-heads.png"))
	mat.set_shader_parameter("tails",preload("res://assets/coin-tails.png"))
	disk.material_override=mat

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			tracking=true
			press_y=event.position.y
		elif tracking:
			tracking=false
			if absf(event.position.y-press_y)>48: toss(signf(press_y-event.position.y))
	elif tracking and event is InputEventScreenDrag and absf(event.position.y-press_y)>48:
		tracking=false
		toss(signf(press_y-event.position.y))
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			tracking=true
			press_y=event.position.y
		elif tracking:
			tracking=false
			if absf(event.position.y-press_y)>48: toss(signf(press_y-event.position.y))
	elif tracking and event is InputEventMouseMotion and absf(event.position.y-press_y)>48:
		tracking=false
		toss(signf(press_y-event.position.y))

func _process(delta: float) -> void:
	if OS.get_name()=="Android": sample_acceleration(Input.get_accelerometer(),delta)

func sample_acceleration(sample: Vector3,delta: float) -> void:
	if tossing or sample.is_zero_approx(): return
	if age==0.: gravity=sample
	age+=delta
	peak_age+=delta
	gravity=gravity.lerp(sample,1.-exp(-delta*4.))
	var change:=sample-gravity
	if age<.65 or change.length()<13.: return
	if peak_age>.075 and peak_age<.55 and change.normalized().dot(previous_peak)<-.55:
		toss(1.)
	elif peak_age>.55:
		peak_age=0.
		previous_peak=change.normalized()

func toss(direction: float) -> void:
	if tossing: return
	tossing=true
	tossed.emit()
	last_direction=1. if direction>=0. else -1.
	var landing:=PI*.5+(PI if winner==1 else 0.)
	var target:=disk.rotation.x+last_direction*TAU*4+wrapf(landing-disk.rotation.x,-PI,PI)
	var t:=create_tween()
	t.tween_property(disk,"rotation:x",target,1.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_method(func(p:float): disk.position.y=last_direction*.115*sin(PI*p); disk.rotation.z=last_direction*.14*sin(TAU*p),0.,1.,1.2)
	t.tween_interval(.36)
	t.tween_callback(func(): landed.emit())
