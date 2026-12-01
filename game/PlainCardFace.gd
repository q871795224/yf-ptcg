extends "res://LayeredFace.gd"
## Framed horizontal illustrations on an affinity-coloured face.
const ART := Rect2(38,153,764,473)
const RULES_TOP := 654.
const RULES_BOTTOM := 1075.
# A centered seal and mirrored side rows, after the Chinese Sun & Moon reverse prints.
# Horizontal pitch, vertical pitch, side glyph radius, alternate-row offset (face pixels).
const REVERSE_REPEAT := {
	"G":Vector4(138,134,64,0), "R":Vector4(138,128,67,12),
	"W":Vector4(137,130,65,20), "L":Vector4(133,124,60,15),
	"P":Vector4(137,130,67,0), "F":Vector4(133,132,69,0),
	"D":Vector4(138,129,64,16), "M":Vector4(133,135,59,8),
	"Y":Vector4(142,137,66,17), "N":Vector4(141,134,66,25),
	"C":Vector4(134,132,63,0)
}
var foil_window: TextureRect
var artwork: Texture2D
var affinity := Color.WHITE
var code := ""
var board_face := false

func _ready() -> void:
	display_font.variation_embolden=.38
	var shader:=Shader.new()
	shader.code="""shader_type canvas_item;
#include "res://PrintFoil.gdshaderinc"
uniform vec4 tint : source_color;
uniform float angle;
uniform bool reverse_print;
uniform vec4 repeat_layout;
uniform bool grass;
uniform sampler2D emblem : filter_linear;
float stamp_ink(vec2 offset,float radius,bool center) {
	vec2 uv=offset/(2.*radius)+.5;
	vec4 symbol=texture(emblem,clamp(uv,vec2(0.),vec2(1.)));
	float dark=symbol.a*(1.-smoothstep(.035,.22,max(max(symbol.r,symbol.g),symbol.b)));
	return (1.-smoothstep(.97,1.,length(offset)/radius))*(center ? 1.-dark : dark);
}
float grain(vec2 p) {
	return sin(p.x*.021+sin(p.y*.015)*2.)*sin(p.y*.024+sin(p.x*.019));
}
void fragment(){
	vec2 p=UV*vec2(840.,1174.);
	vec2 q=abs(p-vec2(420.,587.))-vec2(382.,549.);
	float edge=38.-length(max(q,vec2(0.)))-min(max(q.x,q.y),0.);
	float foil=.5+.5*cos(UV.x*8.-UV.y*6.+angle);
	vec3 silver=mix(vec3(.43,.49,.55),vec3(.99,.98,.91),foil);
	float shoulder=pow(abs(2.*UV.x-1.),2.4);
	vec3 light=grass ? vec3(.86,.91,.30) : mix(tint.rgb,vec3(1.,.97,.92),.43);
	vec3 base=grass ? vec3(.47,.73,.23) : tint.rgb*.83;
	float wash=clamp(.46+.25*sin(UV.x*3.4+UV.y*2.)+.15*grain(p)+.05*grain(p*2.7),0.,1.);
	vec3 pigment=mix(base,light,wash);
	float stamp=0.;
	if (reverse_print) {
		vec2 local=p-vec2(420.,855.);
		float main_radius=150.;
		// Fold at the vertical axis so the symbols on either side are balanced.
		float row=floor(local.y/repeat_layout.y+.5);
		float offset=mod(abs(row),2.)*repeat_layout.w;
		float side_x=abs(local.x)-205.-offset;
		float column=floor(side_x/repeat_layout.x+.5);
		vec2 cell=vec2(side_x-column*repeat_layout.x,local.y-row*repeat_layout.y);
		float side=column>=0. ? stamp_ink(cell,repeat_layout.z,false) : 0.;
		float center=stamp_ink(local,main_radius,true);
		stamp=max(center,side*smoothstep(main_radius+4.,main_radius+12.,length(local)));
		stamp*=smoothstep(625.,647.,p.y)*(1.-smoothstep(1064.,1085.,p.y));
		vec3 foil_base=grass ? vec3(.15,.53,.30) : tint.rgb*.62;
		float grazed=exp(-pow((UV.x+.62*UV.y-.71-tilt.x*.63+tilt.y*.23)*4.3,2.));
		pigment=mix(pigment,foil_base,.12);
		pigment=mix(pigment,light,stamp*(.065+.25*grazed));
	} else {
		float motif=texture(TEXTURE,fract(UV*vec2(1.7,1.45))).g;
		pigment*=1.-.055*shoulder*(1.-motif);
	}
	if (finish == REVERSE || finish == SATIN) {
		pigment=print_reflection(pigment,UV,.38+.60*stamp);
	}
	vec3 c=mix(silver,pigment,smoothstep(13.,17.,edge));
	c=mix(c,vec3(.32,.24,.21),.68*(1.-smoothstep(.5,2.,abs(edge-16.))));
	c=mix(c,vec3(1.),.75*(1.-smoothstep(.6,1.8,abs(edge-21.))));
	COLOR=vec4(c,clamp(edge,0.,1.));
}"""
	surface.shader=shader
	art_plate.material=surface
	art_plate.size=FACE
	art_plate.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art_plate.mouse_filter=MOUSE_FILTER_IGNORE
	art_plate.show_behind_parent=true
	add_child(art_plate)

# Only illustration-foil prints need an extra draw. Local vertex coordinates
# keep the light aligned even when the art is an AtlasTexture cut from a scan.
func bind_window_finish(kind: int) -> void:
	if kind not in [Finish.HOLO,Finish.SHINY,Finish.SATIN]:
		if foil_window: foil_window.hide()
		return
	if not foil_window:
		foil_window=TextureRect.new()
		var shader:=Shader.new()
		shader.code="""shader_type canvas_item;
#include "res://PrintFoil.gdshaderinc"
uniform vec4 art_rect;
varying vec2 face_uv;
void vertex() {
	face_uv=(art_rect.xy+VERTEX)/vec2(840.,1174.);
}
void fragment() {
	vec4 ink=texture(TEXTURE,UV);
	COLOR=vec4(print_reflection(ink.rgb,face_uv,1.),ink.a);
}"""
		var mat:=ShaderMaterial.new()
		mat.shader=shader
		mat.set_shader_parameter("art_rect",Vector4(ART.position.x,ART.position.y,ART.size.x,ART.size.y))
		foil_window.material=mat
		foil_window.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		foil_window.mouse_filter=MOUSE_FILTER_IGNORE
		foil_window.position=ART.position
		foil_window.size=ART.size
		add_child(foil_window)
	foil_window.texture=artwork
	foil_window.material.set_shader_parameter("finish",kind)
	foil_window.show()

func set_tilt(value: Vector2) -> void:
	super.set_tilt(value)
	if foil_window and foil_window.visible: foil_window.material.set_shader_parameter("tilt",value)

func bind(value: Dictionary,typeface: Font) -> void:
	card=display_record(value)
	font=typeface
	display_font.base_font=font
	code=card.energy_type
	affinity=Color("#ed8352") if code=="R" else Color(str(TINT.get(code,"db97bb")))
	var pattern:="C" if code=="Y" else code
	art_plate.texture=load("res://assets/pattern_"+pattern+".png")
	surface.set_shader_parameter("tint",affinity)
	surface.set_shader_parameter("grass",code=="G")
	surface.set_shader_parameter("repeat_layout",REVERSE_REPEAT.get(code,REVERSE_REPEAT.C))
	surface.set_shader_parameter("emblem",symbols.get(code,symbols.C))
	surface.set_shader_parameter("reverse_print",card.get("reverse",false) and card.card_type=="Pokemon" and symbols.has(code))
	artwork=card.get("artwork_texture")
	if artwork==null: artwork=preload("res://CardArt.gd").read(card.illustration)
	var finish:=print_finish(card)
	surface.set_shader_parameter("finish",finish)
	bind_window_finish(finish)
	for row in move_rows:
		remove_child(row)
		row.queue_free()
	move_rows.clear()
	if not battle_focus:
		var entries: Array=card.abilities+card.attacks
		for i in entries.size():
			var row:=MoveRow.new()
			row.bind(entries[i],i<card.abilities.size(),font,symbols)
			row.ruled=false
			add_child(row)
			move_rows.append(row)
		var bottom:=RULES_BOTTOM-(37. if str(card.name).ends_with("GX") else 0.)
		var used:=fit_rows(bottom-RULES_TOP)
		var extra:=maxf(0.,bottom-RULES_TOP-used)/maxi(1,entries.size())
		var y:=RULES_TOP
		for row in move_rows:
			row.position=Vector2(45,y+extra*.48)
			row.size=Vector2(MoveRow.WIDTH,row.content_height())
			y+=row.size.y+extra
	queue_redraw()

func _draw() -> void:
	if card.is_empty(): return
	var dark:=Color("#762e25") if code=="R" else affinity.darkened(.58)
	var title_band:=PackedVector2Array([Vector2(28,50),Vector2(51,29),Vector2(790,29),Vector2(811,50),Vector2(811,122),Vector2(788,138),Vector2(28,138)])
	draw_polygon(title_band,PackedColorArray([dark.darkened(.24),dark.darkened(.12),dark.lightened(.25),dark.lightened(.20),dark,dark.darkened(.08),dark.darkened(.2)]))
	draw_line(Vector2(32,138),Vector2(786,138),PEARL,3,true)
	var tag: String=card.get("tag","基础")
	var title_x:=146
	if tag in ["物品","Item"]:
		title_x=54
	else:
		draw_rect(Rect2(48,59,79,39),affinity.lightened(.62))
		draw_string(display_font,Vector2(48,88),tag,HORIZONTAL_ALIGNMENT_CENTER,79,fit_size(font,tag,25,78),INK)
	var px:=fit_size(display_font,card.name,56,438)
	draw_string(display_font,Vector2(title_x,105),card.name,HORIZONTAL_ALIGNMENT_LEFT,-1,px,PEARL)
	if not battle_focus and not board_face and card.card_type=="Pokemon":
		var hp:=str(int(card.get("remaining",card.hp)))
		draw_string(display_font,Vector2(562,99),"HP",HORIZONTAL_ALIGNMENT_RIGHT,40,27,PEARL)
		draw_string(display_font,Vector2(606,106),hp,HORIZONTAL_ALIGNMENT_RIGHT,120,53,PEARL)
		energy_icon(code,Vector2(739,57),51)
	draw_rect(ART.grow(6),Color("#685644"))
	draw_rect(ART.grow(3),PEARL)
	if not foil_window or not foil_window.visible: draw_texture_rect(artwork,ART,false)
	if battle_focus: return
	for i in range(1,move_rows.size()):
		var previous:=move_rows[i-1]
		var y: float=(previous.position.y+previous.size.y*previous.scale.y+move_rows[i].position.y)*.5
		draw_line(Vector2(51,y),Vector2(789,y),Color(dark,.37),2,true)
		draw_line(Vector2(51,y+3),Vector2(789,y+3),Color(PEARL,.6),2,true)
	if card.card_type=="Pokemon":
		if str(card.name).ends_with("GX"):
			draw_string(display_font,Vector2(48,1074),"宝可梦GX昏厥时，对手拿取2张奖赏卡。",HORIZONTAL_ALIGNMENT_CENTER,744,21,INK)
		draw_rect(Rect2(36,1091,768,56),Color(affinity.lightened(.68),.78))
		draw_footer()
