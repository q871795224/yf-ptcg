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
	var count: int=[1,2,3,4,1,2,3,1][rank]
	for i in count:
		var center:=Vector2(14+i*19,21)
		if rank==7:
			draw_colored_polygon(PackedVector2Array([center+Vector2(-11,-6),center+Vector2(-5,-2),center+Vector2(0,-11),center+Vector2(5,-2),center+Vector2(11,-6),center+Vector2(8,8),center+Vector2(-8,8)]),ink)
		else:
			facet(center,10.,4 if rank<4 else 5, .78 if rank<4 else .45,ink)
	if reverse:
		facet(Vector2(19*count+15,16),5.,4,.36,Color("#5d989f"))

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
