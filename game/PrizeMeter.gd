extends Panel

var remaining := 0
var phase := 0.
var side:=0

func _ready() -> void:
	mouse_filter=MOUSE_FILTER_IGNORE
	var tray:=StyleBoxFlat.new()
	tray.bg_color=Color("#53646ddc")
	tray.set_corner_radius_all(16)
	tray.border_color=Color("#ffffff75")
	tray.set_border_width_all(1)
	add_theme_stylebox_override("panel",tray)

func _process(delta: float) -> void:
	phase=fmod(phase+delta,4.8)
	queue_redraw()

func _draw() -> void:
	var caption:="对手还需 %d 张"%remaining if side==0 else "我方还需 %d 张"%remaining
	draw_string(get_theme_default_font(),Vector2(8,13),caption,HORIZONTAL_ALIGNMENT_CENTER,size.x-16,12,Color("#f0f7f5"))
	draw_set_transform(Vector2(4,18))
	if remaining>6:
		draw_string(get_theme_default_font(),Vector2(14,21),"奖赏卡  %d" % remaining,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#e8f2ed"))
		return
	for i in 6:
		var centre:=Vector2(17+i*25,15)
		draw_arc(centre,8,0,TAU,32,Color("#e8f2ed"),1.6,true)
		if i>=remaining: continue
		var pulse:=pow(maxf(0.,cos(phase*TAU/4.8-i*.12)),12)
		draw_circle(centre,10+pulse*2,Color(.48,1,.58,.15+.2*pulse),true,-1,true)
		draw_circle(centre,6.5,Color("#77eb88").lerp(Color("#d4ffb7"),pulse*.75),true,-1,true)
		draw_string(get_theme_default_font(),centre+Vector2(-8,4.4),str(i+1),HORIZONTAL_ALIGNMENT_CENTER,16,12,Color("#174d39"))
