extends Control
## Orbiting stars below HP; a stable backing keeps the state legible in motion.
var phase:=0.

func _ready() -> void:
	mouse_filter=MOUSE_FILTER_IGNORE
	tooltip_text="混乱"

func _process(delta: float) -> void:
	phase=fmod(phase+delta*1.8,TAU)
	queue_redraw()

func _draw() -> void:
	var centre:=size*.5
	draw_style_box(backing(),Rect2(Vector2.ZERO,size))
	for i in 3:
		var angle:=phase+TAU*i/3.
		var point:=centre+Vector2(cos(angle)*size.x*.31,sin(angle)*size.y*.23)
		var star:=PackedVector2Array()
		for j in 10:
			star.append(point+Vector2.from_angle(-PI*.5+TAU*j/10.)*(4.5 if j%2==0 else 1.9))
		draw_colored_polygon(star,Color("#ffe491"))

func backing() -> StyleBoxFlat:
	var box:=StyleBoxFlat.new()
	box.bg_color=Color("#493e67df")
	box.set_corner_radius_all(8)
	return box
