extends Control
## Identical design coordinates for the printed face and the upright action buttons.
const WIDTH := 750.0
const BODY := 30
const INK := Color("#211d30")
const PAPER := Color("#fff9ee")
var move: Dictionary
var ability := false
var body_font: Font
var heading := FontVariation.new()
var icons: Dictionary
var ruled := true
var density := 1.0
var damage_color:=INK
var rules_ink:=INK
var rules_outline:=PAPER
func body_only() -> bool:
	return not ability and str(move.get("name","")).is_empty() and str(move.get("cost","")).is_empty() and str(move.get("damage","")).is_empty()

const WRAP := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE

func body_width() -> float:
	return WIDTH / density - 30

func bind(value: Dictionary,is_ability: bool,font: Font,symbols: Dictionary,light_rules:=false) -> void:
	move = value
	ability = is_ability
	body_font = font
	heading.base_font = font
	heading.variation_embolden = .38
	icons = symbols
	rules_ink=Color.WHITE if light_rules else INK
	rules_outline=INK if light_rules else PAPER
	damage_color=INK
	if move.has("preview_damage"):
		var delta:=int(move.preview_damage)-str(move.get("damage","")).to_int()
		damage_color=Color("#c7353e") if delta>0 else (Color("#278356") if delta<0 else INK)
	mouse_filter = MOUSE_FILTER_IGNORE
	queue_redraw()

func content_height() -> float:
	if move.is_empty(): return 0
	if move.get("ability_action",false): return 72
	if body_only():
		return density*(24+body_font.get_multiline_string_size(move.text,HORIZONTAL_ALIGNMENT_LEFT,body_width(),BODY,-1,WRAP).y)
	if str(move.text).strip_edges().is_empty(): return density * (72 + body_font.get_height(BODY))
	return density * (74 + body_font.get_multiline_string_size(move.text,HORIZONTAL_ALIGNMENT_LEFT,body_width(),BODY,-1,WRAP).y)

func lettering(type: Font,at: Vector2,text: String,px: int,color: Color) -> void:
	draw_string_outline(type,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,2,rules_outline)
	draw_string(type,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func _draw() -> void:
	if move.is_empty(): return
	var k := size.x/WIDTH * density
	var width := WIDTH / density
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE*k)
	if move.get("ability_action",false):
		var color:=INK if not move.get("disabled",false) else Color("596474")
		draw_string(heading,Vector2(0,50),move.name,HORIZONTAL_ALIGNMENT_CENTER,int(width),41,color)
		return
	if body_only():
		var at:=Vector2(14,12+body_font.get_ascent(BODY))
		draw_multiline_string_outline(body_font,at,move.text,HORIZONTAL_ALIGNMENT_LEFT,body_width(),BODY,-1,2 if rules_ink==Color.WHITE else 1,rules_outline,WRAP)
		draw_multiline_string(body_font,at,move.text,HORIZONTAL_ALIGNMENT_LEFT,body_width(),BODY,-1,rules_ink,WRAP)
		return
	if ruled:
		draw_polyline(PackedVector2Array([Vector2(0,4),Vector2(18,0),Vector2(width,3)]),Color(.27,.22,.34,.54),3,true)
	var gx:=bool(move.get("is_gx_attack",false)) or str(move.name).ends_with("GX")
	if gx:
		var band:=PackedVector2Array([Vector2(0,11),Vector2(width,11),Vector2(width-20,58),Vector2(0,58)])
		draw_polygon(band,PackedColorArray([Color("#174371"),Color("#10274f"),Color("#17476b"),Color("#287fac")]))
		draw_line(Vector2(2,11),Vector2(width,11),Color("#84d6ec"),2,true)
	var x := 8
	if ability:
		# Shear a true rounded capsule; the silver bevel and text share its transform.
		var matrix := Transform2D(Vector2(k,0),Vector2(-.23*k,k),Vector2(16,0)*k)
		draw_set_transform_matrix(matrix)
		var badge := StyleBoxFlat.new()
		badge.bg_color = Color("ad2535")
		badge.border_color = Color("d7d8df")
		badge.set_border_width_all(4)
		badge.set_corner_radius_all(21)
		draw_style_box(badge,Rect2(6,9,142,44))
		draw_string(heading,Vector2(6,43),"特性",HORIZONTAL_ALIGNMENT_CENTER,142,30,Color.WHITE)
		draw_set_transform(Vector2.ZERO,0,Vector2.ONE*k)
	else:
		var cost:=str(move.cost)
		var paid: PackedByteArray=move.get("energy_paid",PackedByteArray())
		for i in cost.length():
			var symbol:=cost.substr(i,1)
			var tint:=Color.WHITE if paid.is_empty() or paid[i]!=0 else Color(.30,.32,.35,.65)
			if icons.has(symbol): draw_texture_rect(icons[symbol],Rect2(x,11,38,38),false,tint)
			else: lettering(body_font,Vector2(x,48),symbol,28,rules_ink)
			x += 39
	var damage := str(move.get("damage",""))
	var printed:=""
	if move.has("preview_damage"):
		printed=damage+" → "
		damage=str(move.preview_damage)
	var w := heading.get_string_size(damage,HORIZONTAL_ALIGNMENT_LEFT,-1,45).x
	var original_width:=heading.get_string_size(printed,HORIZONTAL_ALIGNMENT_LEFT,-1,28).x
	var left := maxi(157,x+12)
	var px := 41
	while px>16 and heading.get_string_size(move.name,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width-28-w-original_width-left:
		px -= 1
	if gx: draw_string(heading,Vector2(left,50),move.name,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color.WHITE)
	else: lettering(heading,Vector2(left,50),move.name,px,Color("922336") if ability else rules_ink)
	var right:=width-(19. if gx else 14.)
	if not printed.is_empty(): lettering(heading,Vector2(right-w-original_width,48),printed,28,Color.WHITE if gx else rules_ink)
	var ink:=damage_color if move.has("preview_damage") else (Color.WHITE if gx else rules_ink)
	if gx and (not move.has("preview_damage") or damage_color==INK): ink=Color.WHITE
	if gx: draw_string(heading,Vector2(right-w,50),damage,HORIZONTAL_ALIGNMENT_LEFT,-1,45,ink)
	else: lettering(heading,Vector2(right-w,50),damage,45,ink)
	var body_pos := Vector2(14,65+body_font.get_ascent(BODY))
	draw_multiline_string_outline(body_font,body_pos,move.text,HORIZONTAL_ALIGNMENT_LEFT,body_width(),BODY,-1,2 if rules_ink==Color.WHITE else 1,rules_outline,WRAP)
	draw_multiline_string(body_font,body_pos,move.text,HORIZONTAL_ALIGNMENT_LEFT,body_width(),BODY,-1,rules_ink,WRAP)
