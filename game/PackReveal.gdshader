shader_type canvas_item;
uniform float reveal;
uniform vec4 metal : source_color;
void fragment() {
	vec2 q=abs(UV-.5)-vec2(.464,.474);
	float rim=length(max(q,vec2(0.)))+min(max(q.x,q.y),0.)-.026;
	float phase=UV.x+.54*UV.y-mix(-.22,1.8,reveal);
	float band=exp(-phase*phase*115.);
	float fine=exp(-phase*phase*2600.);
	COLOR=vec4(metal.rgb,(.23*band+.12*fine)*(1.-smoothstep(-.006,0.,rim))*sin(3.14159*reveal));
}
