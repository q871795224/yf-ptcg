extends Control
## White-backed digits and the bar cover the printed HP on small card faces.
var hurt := false
var current := 0
var maximum := 1
var font := FontVariation.new()

func bind(typeface: Font) -> void:
	font.base_font = typeface
	font.variation_embolden = .65
	mouse_filter = MOUSE_FILTER_IGNORE

func update_value(value: int, full: int) -> void:
	current = clampi(value,0,full)
	maximum = maxi(1,full)
	queue_redraw()

func animate_loss(after: int) -> Tween:
	var before:=current
	pivot_offset=size*.5
	z_index=4
	var t:=create_tween()
	t.tween_property(self,"scale",Vector2.ONE*1.62,.13).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func(): hurt=true; queue_redraw())
	var steps:=ceili(float(before-after)/10.)
	for i in steps:
		t.tween_interval(minf(.085,.55/maxi(1,steps)))
		t.tween_callback(update_value.bind(maxi(after,before-(i+1)*10),maximum))
	t.tween_interval(.12)
	t.tween_property(self,"scale",Vector2.ONE,.16)
	t.tween_callback(func(): hurt=false; z_index=0; queue_redraw())
	return t

func _draw() -> void:
	var k := size/Vector2(80,40)
	draw_set_transform(Vector2.ZERO,0,k)
	var value := str(current)
	draw_string_outline(font,Vector2(1,29),value,HORIZONTAL_ALIGNMENT_CENTER,78,33,6,Color.WHITE)
	draw_string(font,Vector2(1,29),value,HORIZONTAL_ALIGNMENT_CENTER,78,33,Color("c72d39") if hurt else Color("20272e"))
	var ratio := float(current)/maximum
	draw_rect(Rect2(6,32,68,5),Color("4b5263"))
	draw_rect(Rect2(6,32,68*ratio,5),Color("ce4955") if ratio<=.25 else Color("e3ab43") if ratio<=.5 else Color("64b85a"))
