extends "res://LayeredFace.gd"
## Energy stock has a silver masthead, a single focal image and, on special
## energy, a separate rules panel. The orb is shaded at card resolution.
const ENERGY_TINT := {"R":"ff5929","G":"63bf49","W":"358fde","L":"e5b733","P":"9759ac",
	"F":"b47747","D":"375864","M":"85939c","Y":"d56da3","C":"8493a3"}
# Tile order in the extracted energy motif sheet.
const MOTIFS := ["G","W","L","P","F","D","M","Y"]
var basic := false
var energy_code := ""
var rules_text := ""
var rules_px := 33
var panel_top := 835.

func _ready() -> void:
	display_font.variation_embolden=.38
	var shader:=Shader.new()
	shader.code="""shader_type canvas_item;
#include "res://PrintFoil.gdshaderinc"
uniform bool basic;
uniform bool fire;
uniform int motif_index;
uniform sampler2D motif_sheet : filter_linear, repeat_disable;
uniform sampler2D flame_sheet : filter_linear, repeat_disable;
float flame(vec2 uv,float age){
	if(any(lessThan(uv,vec2(0.))) || any(greaterThan(uv,vec2(1.)))) return 0.;
	float frame=mod(floor(age),16.);
	vec2 tile=vec2(mod(frame,2.),floor(frame/2.));
	return texture(flame_sheet,(tile+clamp(uv,vec2(.003,.009),vec2(.997,.991)))/vec2(2.,8.)).r;
}
float corona(vec2 v,float phase){
	// Wrap two offset bursts around the sides, from the bottom towards the crown.
	float angle=atan(abs(v.x),v.y);
	vec2 uv=vec2(angle/3.14159,(length(v)-.91)/.41);
	float clock=TIME*18.+phase+step(0.,v.x)*6.;
	return max(flame(uv,clock),.72*flame(uv,clock+8.));
}
uniform bool gold_stock;
uniform vec4 affinity : source_color;
uniform sampler2D illustration : source_color, filter_linear;
uniform vec4 source_region;
uniform float panel_y;
float motes(vec2 v){
	float ink=0.;
	vec2 tile=vec2(float(motif_index%4),float(motif_index/4));
	for(int i=0;i<5;i++){
		float k=float(i);
		float age=fract(TIME*(.13+.016*k)+.21*k);
		float side=mod(k,2.)*2.-1.;
		vec2 centre=vec2(side*(1.08+.20*sin(5.*age+2.*k)),.87-2.45*age);
		vec2 d=(v-centre)/(.16+.055*sin(k+age*3.));
		float a=.53*sin(TIME*.65+k);
		vec2 uv=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*d+.5;
		if(all(greaterThan(uv,vec2(0.))) && all(lessThan(uv,vec2(1.)))){
			ink+=texture(motif_sheet,(tile+uv)/vec2(4.,2.)).r*sin(age*3.14159);
		}
	}
	return ink;
}
void fragment(){
	vec2 p=UV*vec2(840.,1174.);
	vec2 q=abs(p-vec2(420.,587.))-vec2(383.,550.);
	float edge=37.-length(max(q,vec2(0.)))-min(max(q.x,q.y),0.);
	float sweep=.5+.5*cos(UV.x*7.-UV.y*4.+tilt.x*.8);
	vec3 silver=mix(vec3(.46,.52,.56),vec3(.95,.96,.93),sweep);
	vec3 hue=affinity.rgb;
	vec2 v=(p-vec2(420.,616.))/212.;
	float r=length(v);
	vec3 color;
	if (basic) {
		float bloom=exp(-r*r*.60);
		float shaft=.5+.5*cos(UV.x*7.+UV.y*4.);
		float veil=.5+.5*cos(13.*UV.x+7.*UV.y+2.*sin(UV.y*4.));
		color=mix(hue*.40,hue,.41+.42*bloom+.11*shaft+.06*veil);
		color+=vec3(.15,.10,.07)*exp(-1.2*r*r);
		color=mix(color,vec3(1.,.94,.82),.42*exp(-3.8*abs(r-1.02)));
		if(fire){
			float heat=corona(v,0.);
			color+=heat*vec3(.66,.36,.075);
			for(int i=0;i<6;i++){
				float seed=float(i);
				float rise=fract(TIME*(.192+.015*seed)+seed*.379);
				float x=sin(seed*4.23+.6)*(1.06+.16*rise)+.08*sin(rise*5.+seed);
				vec2 ember=v-vec2(x,-.24-1.72*rise);
				float spark=exp(-dot(ember*vec2(60.,30.),ember*vec2(60.,30.)));
				color+=vec3(1.,.71,.22)*spark*sin(rise*3.14159);
			}
		}
		if(!fire && motif_index>=0 && r>1.){
			color+=motes(v)*mix(hue,vec3(1.),.62)*.58;
		}
		if(r<1.){
			float z=sqrt(max(0.,1.-r*r));
			float light=clamp(dot(vec3(v,z),normalize(vec3(-.38,-.65,1.))),0.,1.);
			float gloss=exp(-12.*dot(v-vec2(-.32,-.51)-tilt*.18,v-vec2(-.32,-.51)-tilt*.18));
			vec3 enamel=mix(.33*hue,mix(hue,vec3(1.),.30),light)+.32*gloss;
			vec4 badge=texture(TEXTURE,clamp(v*.46+.5,vec2(0.),vec2(1.)));
			float glyph=badge.a*(1.-smoothstep(.04,.18,max(badge.r,max(badge.g,badge.b))));
			color=mix(enamel,vec3(.045,.050,.056)+light*.045,glyph);
		}
	} else {
		float y=clamp((p.y-145.)/max(1.,panel_y-145.),0.,1.);
		vec2 art_uv=vec2(clamp((p.x-18.)/804.,0.,1.),y);
		color=texture(illustration,source_region.xy+art_uv*source_region.zw).rgb;
		if(p.y>panel_y){
			color=mix(vec3(.91,.925,.91),vec3(.70,.76,.79),.36*UV.x+.17*UV.y);
			if(gold_stock) color=mix(color,vec3(.98,.86,.60),.34);
		}
	}
	color=print_reflection(color,UV,basic ? .85 : (p.y>panel_y ? .42 : .92));
	if(p.y<144.) color=mix(vec3(.76,.80,.80),vec3(.97,.97,.94),.24+.72*sweep);
	float lip=gold_stock ? .9 : .15;
	vec3 rim=mix(silver,vec3(.92,.70,.30)*( .71+.29*sweep),lip);
	COLOR=vec4(mix(rim,color,smoothstep(12.,16.,edge)),clamp(edge,0.,1.));
}"""
	surface.shader=shader
	art_plate.material=surface
	art_plate.size=FACE
	art_plate.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art_plate.mouse_filter=MOUSE_FILTER_IGNORE
	art_plate.show_behind_parent=true
	add_child(art_plate)

func bind(value: Dictionary,typeface: Font) -> void:
	card=value
	font=typeface
	display_font.base_font=font
	basic=card.card_type=="Basic Energy"
	energy_code=card.get("energy_provides","C")
	if not symbols.has(energy_code): energy_code="C"
	rules_text=str(card.get("rule","")).strip_edges().replace("\n\n","\n")
	rules_px=33
	while rules_px>24 and rules_height()>388.: rules_px-=1
	panel_top=clampf(1104.-rules_height()-62.,675.,902.)
	var kind:=print_finish(card)
	var region:=Rect2(0,0,1,1)
	art_plate.texture=symbols[energy_code]
	var art:Texture2D=card.get("artwork_texture")
	if art is AtlasTexture:
		var atlas:=art as AtlasTexture
		region=Rect2(atlas.region.position/atlas.atlas.get_size(),atlas.region.size/atlas.atlas.get_size())
		art=atlas.atlas
	elif card.get("full_art",false):
		# Full-art plates contain the undistorted image above their extended lower colours.
		region=Rect2(0,.075,1,.575)
	surface.set_shader_parameter("basic",basic)
	surface.set_shader_parameter("fire",basic and energy_code=="R")
	surface.set_shader_parameter("motif_sheet",preload("res://assets/energy-motifs.png"))
	surface.set_shader_parameter("motif_index",MOTIFS.find(energy_code))
	surface.set_shader_parameter("flame_sheet",preload("res://assets/effect.png"))
	surface.set_shader_parameter("gold_stock",kind==Finish.GOLD)
	surface.set_shader_parameter("affinity",Color(ENERGY_TINT.get(energy_code,"8493a3")))
	surface.set_shader_parameter("illustration",art if art else art_plate.texture)
	surface.set_shader_parameter("source_region",Vector4(region.position.x,region.position.y,region.size.x,region.size.y))
	surface.set_shader_parameter("finish",kind)
	surface.set_shader_parameter("panel_y",panel_top)
	queue_redraw()

func rules_height() -> float:
	if rules_text.is_empty(): return 0.
	return font.get_multiline_string_size(rules_text,HORIZONTAL_ALIGNMENT_LEFT,728,rules_px,-1,MoveRow.WRAP).y

func _draw() -> void:
	if card.is_empty(): return
	draw_string(display_font,Vector2(48,61),"ENERGY",HORIZONTAL_ALIGNMENT_LEFT,-1,29,Color("4b565e"))
	draw_line(Vector2(48,76),Vector2(790,76),Color("aab3b2"),2,true)
	draw_string(display_font,Vector2(49,126),card.name,HORIZONTAL_ALIGNMENT_LEFT,690,fit_size(display_font,card.name,44,690),INK)
	if basic: energy_icon(energy_code,Vector2(742,85),44)
	draw_line(Vector2(18,144),Vector2(822,144),Color("6a737a"),3,true)
	if not basic:
		draw_line(Vector2(19,panel_top),Vector2(821,panel_top),Color("8a9498"),4,true)
		draw_string(display_font,Vector2(54,panel_top+46),"特殊能量",HORIZONTAL_ALIGNMENT_LEFT,-1,27,Color("485764"))
		draw_multiline_string(font,Vector2(54,panel_top+63+font.get_ascent(rules_px)),rules_text,HORIZONTAL_ALIGNMENT_LEFT,728,rules_px,-1,INK,MoveRow.WRAP)
