extends ColorRect

func bind(polygons: Array[PackedVector2Array],green:=false) -> void:
	mouse_filter=MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var shader:=Shader.new()
	shader.code="""shader_type canvas_item;
uniform vec2 corners[24];
uniform int count;
uniform bool green;
uniform vec2 extent;
void fragment(){
	vec2 p=UV*extent;
	float d=1e4;
	for(int i=0;i<6;i++){
		if(i>=count) break;
		float edge=1e4; float inside=1.;
		for(int j=0;j<4;j++){
			vec2 a=corners[i*4+j],v=corners[i*4+(j+1)%4]-a,w=p-a;
			edge=min(edge,length(w-v*clamp(dot(w,v)/max(dot(v,v),.001),0.,1.)));
			if(v.x*w.y-v.y*w.x<0.) inside=-1.;
		}
		d=min(d,-inside*edge);
	}
	float pulse=.5-.5*cos(TIME*2.65);
	float rim=(1.-smoothstep(1.4,2.1,abs(d-2.)))*(.63+.37*pulse);
	float halo=exp(-abs(d-2.)/4.)*(.21+.28*pulse);
	float shade=(green?.12:.49)*smoothstep(0.,2.,d);
	float a=max(shade,max(rim,halo));
	vec3 color=vec3(.035,.16+.11*pulse,1.);
	COLOR=vec4(mix(vec3(.10,.13,.17),color,max(rim,halo)/max(a,.001)),a);
}"""
	var mat:=ShaderMaterial.new()
	mat.shader=shader
	var corners:=PackedVector2Array()
	for poly in polygons: corners.append_array(poly)
	corners.resize(24)
	mat.set_shader_parameter("corners",corners)
	mat.set_shader_parameter("count",polygons.size())
	mat.set_shader_parameter("green",green)
	mat.set_shader_parameter("extent",size)
	material=mat
