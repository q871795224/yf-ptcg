extends ColorRect
## A common edge profile for screen-space controls and perspective card planes.
static var shader: Shader
static var spatial_shader: Shader
const PLAYABLE := Color(.055,.72,.99)
const BONUS := Color("#ffd34d")
const PROFILE := """
uniform vec4 ink : source_color = vec4(.055,.72,.99,1.);
vec4 glow(vec2 p, vec2 halfsize, float r, float unit, float gain, float time){
	vec2 q = abs(p)-halfsize+r;
	float d = (length(max(q,vec2(0.)))+min(max(q.x,q.y),0.)-r)/unit - 1.65;
	float t = fract(time/1.85);
	float blue = smoothstep(.04,.48,t)*(1.-smoothstep(.54,.79,t));
	float tail = smoothstep(.46,.57,t)*(1.-smoothstep(.63,.96,t));
	float halo = exp(-abs(d)/4.5);
	float rim = 1.-smoothstep(2.3,3.4,abs(d));
	float inner = (1.-smoothstep(1.,2.8,abs(d+4.8)));
	float a = gain*(.31*halo+(.70+.22*blue+.08*tail)*rim+.35*inner);
	return vec4(ink.rgb,clamp(a,0.,1.));
}
"""

static func on_card(card: Sprite3D, strength: float) -> MeshInstance3D:
	if not spatial_shader:
		spatial_shader = Shader.new()
		spatial_shader.code = "shader_type spatial;\nrender_mode unshaded, cull_disabled, depth_draw_never;\nuniform vec2 face; uniform float strength;\n"+PROFILE+"""
void fragment(){
	vec2 p=(UV-.5)*(face+vec2(104.));
	float unit=max(length(fwidth(p))*.707, .25);
	vec4 c=glow(p,face*.5,face.x*.052,unit,strength,TIME);
	ALBEDO=c.rgb; ALPHA=c.a;
}"""
	var mat := ShaderMaterial.new()
	mat.shader = spatial_shader
	mat.render_priority = 0
	mat.set_shader_parameter("face",card.texture.get_size())
	mat.set_shader_parameter("strength",strength)
	var quad := QuadMesh.new()
	quad.size = card.texture.get_size()+Vector2.ONE*104
	var ring := MeshInstance3D.new()
	ring.mesh = quad
	ring.material_override = mat
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	card.add_child(ring)
	return ring

func attach(target: Control, strength: float, radius: float, ink:=PLAYABLE) -> void:
	if not shader:
		shader = Shader.new()
		shader.code = "shader_type canvas_item;\nuniform vec2 extent; uniform float strength; uniform float radius; uniform float margin;\n"+PROFILE+"""
void fragment(){
	vec2 h=extent*.5-vec2(margin);
	COLOR=glow((UV-.5)*extent,h,min(radius,min(h.x,h.y)),max(.25,length(fwidth(UV*extent))*.707),strength,TIME);
}"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("strength",strength)
	mat.set_shader_parameter("ink",ink)
	material = mat
	mouse_filter = MOUSE_FILTER_IGNORE
	target.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var k := target.get_viewport_rect().size.x/540.0
	var margin := 14.*k
	offset_left = -margin
	offset_top = -margin
	offset_right = margin
	offset_bottom = margin
	mat.set_shader_parameter("radius",radius*k)
	mat.set_shader_parameter("margin",margin)
	resized.connect(func() -> void: mat.set_shader_parameter("extent",size))
	mat.set_shader_parameter("extent",size)
