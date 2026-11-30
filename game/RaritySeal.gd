extends Control
## Faceted foil emblems. The lettering always uses the actual printed grade.
const RANKS:=["C","U","R","RR","S","SR","SSR","UR"]
const COLORS:=["8599a6","5ea790","499ece","8177c6","d99c49","d37d91","8c83d9","e7b545"]
const POINTS:=[4,4,6,6,4,5,6,5]
var grade: String
var reverse: bool

func _draw() -> void:
	var rank:=maxi(0,RANKS.find(grade))
	var ink:=Color(COLORS[rank])
	var plate:=StyleBoxFlat.new()
	plate.bg_color=Color("#263345")
	plate.border_color=ink
	plate.set_border_width_all(1)
	plate.set_corner_radius_all(7)
	draw_style_box(plate,Rect2(Vector2.ZERO,size))
	if rank==7:
		var crown:=PackedVector2Array([Vector2(8,14),Vector2(18,20),Vector2(24,8),Vector2(30,20),Vector2(40,14),Vector2(35,31),Vector2(13,31)])
		draw_colored_polygon(crown,ink)
		draw_line(Vector2(14,34),Vector2(34,34),ink.lightened(.6),2,true)
		facet(Vector2(24,23),6.,4,.60,ink.lightened(.4))
	elif rank in [1,3,6]:
		facet(Vector2(18,24),10.,POINTS[rank],.53,ink.darkened(.08))
		facet(Vector2(31,17),12.,POINTS[rank],.48,ink)
	else:
		facet(Vector2(24,21),15.,POINTS[rank],.62 if rank<4 else .43,ink)
	var font:=get_theme_default_font()
	draw_string(font,Vector2(49,29),grade,HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("#f6f6fa"))
	if reverse:
		draw_string(font,Vector2(112,28),"反闪",HORIZONTAL_ALIGNMENT_LEFT,-1,15,ink.lightened(.45))

func facet(center: Vector2,radius_px: float,points: int,indent: float,ink: Color) -> void:
	var rim:=PackedVector2Array()
	for i in 2*points:
		var angle:=i*PI/points-PI*.5
		var radius:=radius_px*(1.0 if i%2==0 else indent)
		rim.append(center+Vector2(cos(angle),sin(angle))*radius)
	for i in rim.size():
		var shade:=ink.lightened(.6) if i<points else ink.darkened(.35)
		if i%2: shade=ink
		draw_colored_polygon(PackedVector2Array([center,rim[i],rim[(i+1)%rim.size()]]),shade)
	rim.append(rim[0])
	draw_polyline(rim,Color("#fff6d8"),1.1,true)
