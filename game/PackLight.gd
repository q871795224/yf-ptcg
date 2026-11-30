extends Control
## All trails are driven by the same finite reveal tween.
var phase:=0.:
	set(value):
		phase=value
		queue_redraw()
var ink:=Color.WHITE
var rank:=1

func _ready() -> void:
	mouse_filter=MOUSE_FILTER_IGNORE

func _draw() -> void:
	if phase<=0.0 or phase>=1.0: return
	var alpha:=sin(phase*PI)
	if alpha<.06: return
	var star:=Vector2(lerpf(-35,556,phase),lerpf(530,185,phase))
	var tail:=Vector2(86,-52)
	draw_line(star-tail,star,Color(ink,alpha*.48),4,true)
	draw_line(star-tail*.6,star,Color.WHITE*Color(1,1,1,alpha),2,true)
	draw_circle(star,4.3,Color(ink,alpha))
	draw_line(star-Vector2(0,9),star+Vector2(0,9),Color(1,1,1,alpha),1.8,true)
	draw_line(star-Vector2(7,0),star+Vector2(7,0),Color(1,1,1,alpha),1.6,true)
	for i in 10+rank*6:
		var angle:=TAU*float(i)/float(10+rank*6)
		var center:=Vector2(270,572)+Vector2(cos(angle),sin(angle))*Vector2(185,262)*(1.+phase*.38)
		var radius:=(2.+float(i%4))*alpha
		if radius<.75: continue
		var points:=PackedVector2Array([center+Vector2(0,-radius*2),center+Vector2(radius*.7,0),center+Vector2(0,radius*2),center-Vector2(radius*.7,0)])
		draw_colored_polygon(points,Color(ink,alpha*.84))
