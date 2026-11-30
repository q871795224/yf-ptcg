shader_type canvas_item;
render_mode unshaded;
uniform vec4 tint : source_color;
uniform float tier;
uniform float strength = 1.0;
void fragment() {
	vec2 p=(UV-vec2(0.5,0.50))*vec2(1.0,2.1);
	float radius=length(p);
	float angle=atan(p.y,p.x+0.00001);
	float halo=exp(-pow((radius-.37)*4.8,2.0));
	float rays=pow(abs(cos(angle*(3.0+tier)+TIME*.29)),6.0+tier);
	float ring=exp(-abs(radius-.34-.018*sin(TIME*2.2))*62.0);
	float light=(halo*(.18+.52*rays)+ring*.32)*smoothstep(.11,.31,radius);
	COLOR=vec4(mix(tint.rgb,vec3(1.0),rays*.36),light*strength);
}
