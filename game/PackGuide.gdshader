shader_type canvas_item;
render_mode unshaded;
uniform float cut;
void fragment(){
	float y=abs(UV.y-.5);
	vec3 hue=.64+.36*cos(6.283185*(UV.x*.90-TIME*.21+vec3(.0,.33,.67)));
	float travel=mod(TIME,3.1)/.76*1.45-.18;
	float glint=exp(-pow((UV.x-travel)*17.,2.));
	float traced=1.-smoothstep(cut-.018,cut+.006,UV.x);
	float halo=exp(-y*9.);
	float core=1.-smoothstep(.045,.105,y);
	vec3 ink=mix(hue,vec3(1.),min(1.,glint+traced*.78));
	COLOR=vec4(ink,max(core,halo*(.58+.32*glint))*(1.-cut*.38*(1.-traced)));
}
