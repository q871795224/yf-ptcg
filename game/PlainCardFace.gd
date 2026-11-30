extends "res://LayeredFace.gd"
## Framed horizontal illustrations on an affinity-coloured face.
const ART := Rect2(38,153,764,473)
const RULES_TOP := 654.
const RULES_BOTTOM := 1075.
# Normalized centers in the visible rules field, with seal radii in face pixels.
const STAMPS := {
	"G":[Vector3(.27,.29,65),Vector3(.46,.48,100),Vector3(.66,.68,65),Vector3(.80,.84,36)],
	"R":[Vector3(.20,.80,50),Vector3(.35,.56,60),Vector3(.48,.25,92),Vector3(.61,.54,72),Vector3(.78,.79,48)],
	"W":[Vector3(.13,.49,43),Vector3(.27,.29,50),Vector3(.43,.28,64),Vector3(.58,.51,61),Vector3(.72,.72,50),Vector3(.86,.68,43)],
	"L":[Vector3(.66,.13,55),Vector3(.49,.34,67),Vector3(.35,.53,52),Vector3(.60,.51,55),Vector3(.44,.78,78)],
	"P":[Vector3(.49,.49,114),Vector3(.29,.25,32),Vector3(.21,.56,42),Vector3(.33,.81,48),Vector3(.65,.81,52),Vector3(.77,.45,57)],
	"F":[Vector3(.22,.80,67),Vector3(.42,.62,77),Vector3(.62,.44,87),Vector3(.80,.22,61)],
	"D":[Vector3(.28,.18,44),Vector3(.17,.43,56),Vector3(.20,.70,67),Vector3(.36,.84,74),Vector3(.60,.77,58),Vector3(.78,.54,40)],
	"M":[Vector3(.27,.29,72),Vector3(.72,.29,72),Vector3(.27,.74,72),Vector3(.72,.74,72)],
	"Y":[Vector3(.23,.45,46),Vector3(.39,.25,67),Vector3(.57,.45,101),Vector3(.72,.18,32),Vector3(.77,.65,45),Vector3(.42,.83,40)],
	"N":[Vector3(.17,.79,37),Vector3(.31,.65,49),Vector3(.50,.65,62),Vector3(.68,.50,75),Vector3(.65,.23,87)],
	"C":[Vector3(.18,.29,55),Vector3(.49,.29,55),Vector3(.81,.29,55),Vector3(.32,.73,55),Vector3(.66,.73,55)]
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
uniform vec3 stamps[8];
uniform int stamp_count;
uniform bool grass;
uniform sampler2D emblem : filter_linear;
float medallion(vec2 offset,float radius) {
	vec2 uv=offset/(2.*radius)+.5;
	vec4 symbol=texture(emblem,clamp(uv,vec2(0.),vec2(1.)));
	float dark=symbol.a*(1.-smoothstep(.035,.22,max(max(symbol.r,symbol.g),symbol.b)));
	return (1.-smoothstep(.97,1.,length(offset)/radius))*(1.-dark);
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
		for(int i=0;i<8;i++){
			if(i>=stamp_count) break;
			vec2 delta=p-vec2(stamps[i].x*840.,640.+stamps[i].y*430.);
			if(length(delta)<stamps[i].z) stamp=max(stamp,medallion(delta,stamps[i].z));
		}
		vec3 foil_base=grass ? vec3(.15,.53,.30) : tint.rgb*.62;
		pigment=mix(foil_base,light,.12+.22*wash+.43*stamp);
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
	var stamps:=PackedVector3Array(STAMPS.get(code,STAMPS.C))
	surface.set_shader_parameter("stamp_count",stamps.size())
	stamps.resize(8)
	surface.set_shader_parameter("stamps",stamps)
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
		var used:=fit_rows(RULES_BOTTOM-RULES_TOP)
		var extra:=maxf(0.,RULES_BOTTOM-RULES_TOP-used)/maxi(1,entries.size())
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
		draw_rect(Rect2(36,1091,768,56),Color(affinity.lightened(.68),.78))
		draw_footer()
