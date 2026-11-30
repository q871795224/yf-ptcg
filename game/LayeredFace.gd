extends Control
## Reusable inspection face. Card data owns text and values; the catalog supplies artwork.
const ENERGY := {
	"R": preload("res://assets/e-huo.png"),
	"P": preload("res://assets/e-chao.png"),
	"M": preload("res://assets/e-gang.png"),
	"G": preload("res://assets/e-cao.png"),
	"W": preload("res://assets/e-shui.png"),
	"L": preload("res://assets/e-lei.png"),
	"F": preload("res://assets/e-dou.png"),
	"D": preload("res://assets/e-e.png"),
	"N": preload("res://assets/e-long.png"),
	"C": preload("res://assets/e-wu.png"),
}
const TINT := {
	"R":"e79269","P":"bd95ca","M":"9baebc","G":"98c485","W":"81badb",
	"L":"e8ce70","F":"ca986d","D":"8197a8","N":"adad77","C":"beb9b3","Y":"de83ad",
}
const FACE := Vector2(840,1174)
const INK := Color("#211d30")
const PEARL := Color("#fff9ee")
const MoveRow := preload("res://MoveRow.gd")
enum Finish { MATTE, REVERSE, HOLO, ETCHED, SHINY, GOLD, SATIN }
const PRINT_FINISH := {"RR":Finish.HOLO, "SR":Finish.ETCHED,
	"S":Finish.SHINY, "SSR":Finish.SHINY, "UR":Finish.GOLD}
var move_rows: Array[Control] = []
var battle_focus := false
var card: Dictionary
var font: Font
var display_font := FontVariation.new()
var art_plate := TextureRect.new()
var symbols := ENERGY.duplicate()
var portrait: Texture2D
var surface := ShaderMaterial.new()

static func effect_text(value: String, category: String) -> String:
	if category in ["支援者","Supporter"]:
		return value.replace("在自己的回合只可以使用1张支援者卡。","").replace("在自己的回合只可以使用 1 张支援者卡。","").strip_edges()
	if category in ["物品","Item","宝可梦道具","道具","Tool"]:
		return value.replace("在自己的回合可以使用任意张物品卡。","").replace("在本回合可以使用任意一张物品卡。","").strip_edges()
	return value

static func display_record(value: Dictionary) -> Dictionary:
	var result:=value.duplicate(true)
	var category:=str(result.get("tag",result.get("card_type","")))
	if category in ["宝可梦道具","Tool","道具"]: result.tag="道具"
	if category in ["物品","Item","支援者","Supporter","宝可梦道具","Tool","道具"] or result.get("card_type","") in ["Item","Supporter"]:
		for move: Dictionary in result.get("attacks",[]):
			move.text=effect_text(str(move.get("text","")),category)
			if str(move.get("name","")) in ["规则","支援者","物品","宝可梦道具","Tool","道具"]: move.name=""
	return result

static func print_finish(record: Dictionary) -> int:
	if record.get("reverse",false): return Finish.REVERSE
	return PRINT_FINISH.get(record.get("rarity",""),Finish.MATTE)

func _init() -> void:
	if ResourceLoader.exists("res://assets/e-fairy.png"):
		symbols["Y"]=load("res://assets/e-fairy.png")

func _ready() -> void:
	display_font.variation_embolden = 0.38
	var shader := Shader.new()
	shader.code = """shader_type canvas_item;
#include "res://PrintFoil.gdshaderinc"
uniform float angle;
uniform vec4 affinity : source_color;
uniform bool battle_focus;
uniform float rules_top;
uniform bool engraved = false;
uniform bool printed = false;
uniform float art_bottom = 0.;

// Sample as linear data. RG is the engraved slope, B selects the foil, A its colour travel.
uniform sampler2D foil_relief : filter_linear, repeat_disable;

vec3 engraved_print(vec3 ink, vec2 uv, float amount) {
	vec4 plate = texture(foil_relief,uv);
	vec2 slope = (plate.rg*255.-128.)/127.;
	vec3 n = normalize(vec3(.94*slope,1.));
	vec2 light_xy = vec2(.16,-.18)+tilt*1.18+(uv-vec2(.5,.40))*vec2(.72,.86);
	vec3 half_vector = normalize(vec3(light_xy,1.));
	float facing = max(0.,dot(n,half_vector));
	float crest = pow(facing,21.);
	float soft = pow(facing,4.);
	// Two narrow reflections travel at different angles through the fixed grooves.
	float phase = dot(n.xy,vec2(.53,.82))-.68*tilt.x+.49*tilt.y;
	float ribbon = exp(-16.*pow(phase+.13*sin(uv.y*5.),2.));
	float iridescence = clamp((plate.a*255.-48.)/207.,0.,1.);
	vec3 spectrum = .57+.43*cos(6.28318*(phase*.93+uv.y*.48+vec3(.03,.69,.35)));
	vec3 foil = mix(mix(vec3(.90,.92,.91),ink,.23),spectrum,iridescence);
	vec3 pigment = ink*(.76+.18*soft+.06*ribbon);
	vec3 shine = pigment + (1.-pigment)*foil*(.09*soft+.46*crest+.11*ribbon*crest);
	shine = mix(shine,shine*mix(vec3(1.),spectrum,.31),iridescence*ribbon);
	return mix(ink,shine,plate.b*amount);
}

void fragment() {
	vec2 p = UV * vec2(840.,1174.);
	vec2 q = abs(p-vec2(420.,587.)) - vec2(420.-41.,587.-41.);
	float d = length(max(q,vec2(0.))) + min(max(q.x,q.y),0.) - 41.;
	float edge = -d;
	vec3 art = texture(TEXTURE,UV).rgb;
	float sweep = .5+.5*cos(UV.x*9.-UV.y*12.+angle*2.);
	vec3 metal = mix(vec3(.43,.48,.60),vec3(.99,.97,.89),sweep);
	float prism = smoothstep(.78,1.,sweep)*min(1.,abs(sin(angle))*2.);
	metal += prism*(vec3(.08)+.10*cos(UV.y*12.+angle*3.+vec3(0.,2.1,4.2)));
	metal += .12*smoothstep(.72,1.,sin(edge*.72));
	if (art_bottom > 0.) {
		float sheen=.5+.5*cos(UV.x*6.-UV.y*4.+angle);
		float ribbon=exp(-pow((UV.x-.42*UV.y-.42+.24*sin(TIME*.75)+tilt.x*.31)*6.,2.));
		vec3 backing=mix(vec3(.57,.64,.69),mix(affinity.rgb,vec3(.94,.96,.97),.78),.34+.45*sheen);
		backing+=ribbon*vec3(.055,.055,.09);
		float page=smoothstep(.02,.043,UV.x)*(1.-smoothstep(.958,.98,UV.x));
		float top=smoothstep(.115,.143,UV.y);
		float foot=1.-smoothstep(.844,.878,UV.y);
		float veil=smoothstep(art_bottom-.03,art_bottom+.08,UV.y);
		vec3 foil=engraved ? engraved_print(art,UV,.72) : print_reflection(art,UV,.84);
		vec3 glazed=mix(foil,backing,.19*veil)+ribbon*vec3(.025,.025,.04);
		COLOR=vec4(mix(metal,mix(backing,glazed,page*top*foot),smoothstep(10.,15.,edge)),1.-smoothstep(-1.,0.,d));
	} else if (printed) {
		vec3 printed_ink= engraved ? engraved_print(art,UV,.55) : print_reflection(art,UV,.30);
		COLOR=vec4(printed_ink,1.-smoothstep(-1.,0.,d));
	} else {
	float bottom = smoothstep(rules_top-.14,rules_top+.02,UV.y)*(battle_focus ? .08 : .22);
	vec3 face = mix(art,mix(vec3(.96,.94,.97),affinity.rgb,.32),bottom);
	float glint = max(0.,1.-abs(UV.x + .32*UV.y-.67-.58*sin(angle))*13.);
	if (engraved) {
		float art_area = 1.-smoothstep(rules_top-.035,rules_top+.005,UV.y);
		face = engraved_print(face,UV,art_area);
	} else {
		face += vec3(.09,.075,.10)*glint*(1.-bottom);
		face = print_reflection(face, UV, 1.-bottom);
	}
	vec3 c = mix(metal,face,smoothstep(15.,17.,edge));
	c = mix(c,vec3(.27,.23,.34),.80*(1.-smoothstep(0.,1.6,abs(edge-15.))));
	c = mix(c,vec3(1.),.78*(1.-smoothstep(0.,1.4,abs(edge-19.))));
	COLOR = vec4(c,1.-smoothstep(-1.,0.,d));
	}
}"""
	surface.shader = shader
	art_plate.material = surface
	art_plate.size = FACE
	art_plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_plate.show_behind_parent = true
	add_child(art_plate)

func bind(value: Dictionary, typeface: Font) -> void:
	card = display_record(value)
	font = typeface
	display_font.base_font = font
	surface.set_shader_parameter("affinity",Color(str(TINT.get(card.energy_type,"beb9b3"))))
	surface.set_shader_parameter("battle_focus",battle_focus)
	surface.set_shader_parameter("finish",print_finish(card))
	var relief: Texture2D = card.get("foil_relief")
	surface.set_shader_parameter("engraved",relief != null)
	surface.set_shader_parameter("foil_relief",relief)
	var rebuilt: bool=card.get("gx_art_bottom",0.)>0.
	var printed:=not rebuilt and not str(card.get("full_print","")).is_empty()
	surface.set_shader_parameter("art_bottom",card.get("gx_art_bottom",0.))
	surface.set_shader_parameter("printed",printed)
	art_plate.texture = load(card.full_print) if printed else card.get("artwork_texture")
	if not art_plate.texture: art_plate.texture = preload("res://CardArt.gd").read(card.illustration)
	portrait = load(card.portrait) if card.has("portrait") else null
	for row in move_rows:
		remove_child(row)
		row.queue_free()
	move_rows.clear()
	var top := 1084.0
	if not battle_focus and not printed:
		var entries: Array = card.abilities + card.attacks
		for i in entries.size():
			var row := MoveRow.new()
			row.bind(entries[i],i<card.abilities.size(),font,symbols)
			add_child(row)
			move_rows.append(row)
		top -= fit_rows(minf(550.,1084.-FACE.y*float(card.get("gx_art_bottom",0.))-8.))
		var y := top
		for row in move_rows:
			row.position = Vector2(47,y)
			row.size = Vector2(MoveRow.WIDTH,row.content_height())
			y += row.size.y
	surface.set_shader_parameter("rules_top",top/FACE.y)
	queue_redraw()

# Reflow Chinese rules across the entire column before reducing their type size.
func fit_rows(space: float) -> float:
	var density := 1.
	while true:
		var used := 0.
		for row in move_rows:
			row.density = density
			used += row.content_height()
		if used <= space or density <= .35: return used
		density -= .035
	return 0.

func set_tilt(value: Vector2) -> void:
	surface.set_shader_parameter("angle",value.x+value.y*.4)
	surface.set_shader_parameter("tilt",value)

func ink(type: Font, at: Vector2, value: String, px: int, color := INK, outline := 2) -> void:
	draw_string_outline(type,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,outline,PEARL)
	draw_string(type,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func _draw() -> void:
	if card.is_empty() or (not str(card.get("full_print","")).is_empty() and not card.has("gx_art_bottom")): return
	var tint := Color(str(TINT.get(card.energy_type,"beb9b3")))
	# Sloped nameplate and a thin ember-coloured lip echo the printed ex frame.
	var plate := PackedVector2Array([Vector2(30,43),Vector2(56,26),Vector2(790,26),Vector2(810,48),Vector2(799,102),Vector2(482,102),Vector2(450,119),Vector2(29,119)])
	var pale := tint.lerp(PEARL,.49)
	draw_polygon(plate,PackedColorArray([pale,tint.lightened(.25),pale,pale,tint.lightened(.16),tint,pale,pale]))
	draw_polyline(PackedVector2Array([Vector2(29,119),Vector2(450,119),Vector2(482,102),Vector2(799,102)]),tint.darkened(.32),4,true)
	var evolved: bool = card.stage in ["Stage 1","Stage 2"]
	var tool: bool=card.get("tag","")=="道具"
	var left := 141 if evolved or tool else 54
	if evolved and portrait:
		draw_evolution(tint)
	elif evolved or tool:
		ink(display_font,Vector2(46,80),str(card.get("tag","进化")),23)
	var px := fit_size(display_font,str(card.name),56,570-left)
	ink(display_font,Vector2(left,96),str(card.name),px,INK,1)
	if battle_focus: return
	if card.get("card_type","Pokemon") != "Pokemon":
		return
	var hp_text := str(int(card.get("remaining",card.hp)))
	var hp_width := display_font.get_string_size(hp_text,HORIZONTAL_ALIGNMENT_LEFT,-1,62).x
	ink(display_font,Vector2(735-hp_width-47,87),"HP",25)
	ink(display_font,Vector2(728-hp_width,93),hp_text,62)
	energy_icon(str(card.energy_type),Vector2(741,41),53)
	draw_footer()

func fit_size(typeface: Font,text: String,start: int,width: float) -> int:
	var pixels := start
	while pixels > 16 and typeface.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x > width:
		pixels -= 1
	return pixels

func draw_evolution(tint: Color) -> void:
	# A stepped silver shoulder joins the stage tab and portrait to the top rim.
	var shoulder := PackedVector2Array([Vector2(21,60),Vector2(46,24),Vector2(159,24),Vector2(151,45),Vector2(126,62),Vector2(118,115),Vector2(91,149),Vector2(39,146),Vector2(21,119)])
	draw_polygon(shoulder,PackedColorArray([PEARL,Color("e4e4e1"),PEARL,Color("c8c9ce"),Color("999ca7"),Color("a4a4ae"),Color("777c86"),Color("c2c4cc"),PEARL]))
	var center := Vector2(73,99)
	draw_circle(center,45,Color("73747f"),true,-1,true)
	draw_circle(center,42,PEARL,true,-1,true)
	draw_circle(center,39,tint.lightened(.72),true,-1,true)
	if portrait:
		var points := PackedVector2Array()
		var uvs := PackedVector2Array()
		var region: Array = card.portrait_region
		for i in 48:
			var v := Vector2.from_angle(TAU*i/48)
			points.append(center+38*v)
			uvs.append(Vector2(region[0],region[1]) + (v*.5+Vector2(.5,.5))*Vector2(region[2],region[3]))
		draw_polygon(points,PackedColorArray([Color.WHITE]),uvs,portrait)
	var stage := "一阶进化" if card.stage == "Stage 1" else "二阶进化"
	ink(display_font,Vector2(40,50),stage,24,Color("433f4b"),1)

func energy_icon(code: String,pos: Vector2,width: float) -> void:
	if symbols.has(code):
		draw_texture_rect(symbols[code],Rect2(pos,Vector2.ONE*width),false)
	else:
		ink(font,pos+Vector2(0,width*.8),code,roundi(width*.7))

func draw_footer() -> void:
	draw_line(Vector2(52,1093),Vector2(786,1093),Color(1,1,1,.42),1.5,true)
	draw_line(Vector2(52,1091),Vector2(786,1091),Color(.25,.23,.31,.35),1.5,true)
	for pair in [["弱点","weakness",52],["抗性","resistance",312]]:
		var x: int = pair[2]
		ink(font,Vector2(x,1130),pair[0],26,INK,1)
		var code := str(card[pair[1]+"_energy"])
		if code.is_empty():
			ink(font,Vector2(x+85,1131),"—",29)
		else:
			energy_icon(code,Vector2(x+70,1102),35)
			ink(display_font,Vector2(x+113,1131),str(card[pair[1]+"_value"]),31)
	ink(font,Vector2(553,1130),"撤退",26,INK,1)
	var cost := int(card.retreat_cost)
	if cost == 0:
		ink(font,Vector2(630,1131),"0",30)
	for i in cost:
		energy_icon("C",Vector2(626+i*34,1103),33)
