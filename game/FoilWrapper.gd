extends Control
## The two heat seals, illustration and lettering are printed on one foil surface.
signal torn
var portrait: Texture2D
var title: String
var tint:=Color.WHITE
var gold:=Color.WHITE
var typeface: Font
var start_x:=0.
var tracking:=false
var tear:=0.
var opened:=false
var lip:=0.
var gleam:=.0
var charge:=0.
var drag_amount:=0.

func _process(delta: float) -> void:
	if tracking:
		charge=minf(1.,charge+delta/.62)
		tear=maxf(drag_amount,charge*.8)
	gleam=fmod(gleam+delta*(.14+.5*charge),1.)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if opened: return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			tracking=true
			charge=0.
			drag_amount=0.
			start_x=event.position.x
		else:
			var ready:=tracking and charge>=.98
			tracking=false
			charge=0.
			tear=0.
			if ready: torn.emit()
		accept_event()
	elif tracking and event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		drag_amount=clampf(absf(event.position.x-start_x)/(size.x*.60),0,1)
		tear=maxf(tear,drag_amount)
		if drag_amount>=1.:
			tracking=false
			torn.emit()
		accept_event()

func _draw() -> void:
	var w:=size.x
	var h:=size.y
	if not portrait or not typeface or w<=0 or h<=0: return
	draw_set_transform(Vector2(size.x*.012,-.9)*charge,sin(gleam*TAU)*.006*charge,Vector2(1.-.023*charge,1.+.009*charge))
	var paper:=Rect2(0,0,w,h)
	draw_rect(paper,tint)
	var area:=Rect2(0,h*.12,w,h*.65)
	var source:=Rect2(Vector2.ZERO,portrait.get_size())
	var crop_width:=minf(source.size.x,source.size.y*area.size.aspect())
	source.position.x=(source.size.x-crop_width)*.5
	source.size.x=crop_width
	var crop_height:=minf(source.size.y,crop_width/area.size.aspect())
	source.position.y=(source.size.y-crop_height)*.40
	source.size.y=crop_height
	draw_texture_rect_region(portrait,area,source)
	# Vary opacity continuously across the transition from ink to the illustration.
	var end_y:=area.end.y
	draw_polygon(PackedVector2Array([Vector2(0,end_y-80),Vector2(w,end_y-110),Vector2(w,end_y),Vector2(0,end_y)]),PackedColorArray([Color(tint,0),Color(tint,0),tint,tint]))
	for i in 8:
		var opacity:=.13*(1.-float(i)/8.)
		draw_line(Vector2(2+i*2,0),Vector2(2+i*2,h),Color(1,1,1,opacity),2)
		draw_line(Vector2(w-2-i*2,0),Vector2(w-2-i*2,h),Color(.04,.06,.10,opacity),2)
	for side in [0.,w-6.]:
		draw_rect(Rect2(side,0,6,h),Color("#f6eee14a"))
	draw_string(typeface,Vector2(19,h*.805),title,HORIZONTAL_ALIGNMENT_LEFT,-1,56,Color("#fff9ed"))
	draw_string(typeface,Vector2(22,h*.895),"强化包   /   5 张",HORIZONTAL_ALIGNMENT_LEFT,-1,18,gold.lightened(.2))
	var band:=lerpf(-w*.55,w*1.6,gleam)
	draw_polygon(PackedVector2Array([Vector2(band-40,0),Vector2(band,0),Vector2(band-140,h),Vector2(band-190,h)]),PackedColorArray([Color("#ffffff00"),Color("#ffffff23"),Color("#ffffff23"),Color("#ffffff00")]))
	var seal:=h*.073
	draw_rect(Rect2(0,h-seal,w,seal),tint.lightened(.12))
	draw_set_transform(Vector2(lip*22,-lip*58),lip*.13,Vector2.ONE)
	draw_rect(Rect2(0,0,w,seal),tint.lightened(.18))
	for x in range(1,int(w),6):
		draw_line(Vector2(x,1),Vector2(x+2,seal-3),Color(gold,.66),1.3)
	draw_line(Vector2(0,seal),Vector2(w,seal),Color(gold,.77),2.)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	for x in range(1,int(w),6):
		draw_line(Vector2(x,h-seal+3),Vector2(x+2,h-2),Color(gold,.52),1.2)
	if charge>0.:
		for i in 4:
			draw_line(Vector2(0,seal+3),Vector2(w*charge,seal+3),Color(gold,.08*charge),14.-i*3,true)
	if tear>0.:
		draw_line(Vector2(0,seal+3),Vector2(w*tear,seal+3),Color("#fffbe8"),3,true)

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		tracking=false
		charge=0.
		tear=0.
