shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D print_map : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform bool reverse_side;
uniform vec4 ink : source_color;
uniform bool inspecting;

void fragment() {
	if (length((UV2-vec2(0.497,0.081))*vec2(1.0,1.95))<0.062) { discard; }
	float edge=smoothstep(0.48,0.50,abs(UV.x-0.5));
	float crimp=max(1.0-smoothstep(0.012,0.04,UV.y),smoothstep(0.945,0.97,UV.y));
	float ridge=0.5+0.5*cos(6.28318*(UV.x*76.0+UV.y*3.0));
	vec3 pigment=texture(print_map,UV).rgb;
	if (reverse_side) {
		float seam=1.0-smoothstep(0.020,0.028,abs(UV.x-0.57));
		float weld=0.5+0.5*cos(UV.x*3200.0);
		float fold=pow(1.0-smoothstep(0.0,0.18,min(UV.x,1.0-UV.x)),2.0);
		pigment=mix(vec3(0.54,0.60,0.65),ink.rgb,0.13)*(1.0-seam*(0.09+0.27*weld)-0.19*fold);
		pigment+=vec3(0.18)*(1.0-smoothstep(0.001,0.004,abs(abs(UV.x-0.57)-0.025)));
	}
	ALBEDO=pigment*(1.0-crimp*(0.07+0.17*ridge)-0.12*edge);
	if (inspecting) {
		float phase=mod(TIME,4.8)/1.65-.45;
		float satin=exp(-pow((UV.x+.46*UV.y-phase)*5.,2.));
		EMISSION=vec3(.135,.15,.16)*satin*(.25+.75*pigment);
	}
	METALLIC=reverse_side ? 0.54 : 0.18;
	ROUGHNESS=0.43+0.13*(1.0-ridge)*crimp;
	SPECULAR=0.39;
}
