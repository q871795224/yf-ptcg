extends Control
## The player peels the metallic seal away from the stack inside the sleeve.
signal torn

const SEAL_SHADER=preload("res://PackSeal.gdshader")
const BACK=preload("res://assets/back.jpg")
var portrait: Texture2D
var title: String
var tint:=Color.WHITE
var gold:=Color.WHITE
var typeface: Font
var tracking:=false
var opened:=false
var lip:=0.
var charge:=0.
var tear:=0.
var start_x:=0.
var drag_amount:=0.
var forward:=true
var lamp:=.42
var clock:=0.
var seal:=ColorRect.new()
var metal:=ShaderMaterial.new()

func _ready() -> void:
	metal.shader=SEAL_SHADER
	seal.material=metal
	seal.mouse_filter=MOUSE_FILTER_IGNORE
	add_child(seal)

func _process(delta: float) -> void:
	clock+=delta
	if tracking:
		charge=minf(1.,charge+delta/.62)
		tear=maxf(drag_amount,charge*.52)
	elif not opened:
		tear=move_toward(tear,0.,delta*3.)
		lamp=lerpf(lamp,.49+.24*sin(clock*1.4),minf(1.,delta*4.))
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if opened: return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			tracking=true
			charge=0.
			drag_amount=0.
			start_x=event.position.x
			forward=start_x<size.x*.5
			lamp=clampf(start_x/size.x,0.,1.)
		else:
			var ready:=tracking and charge>=.98
			tracking=false
			charge=0.
			if ready: torn.emit()
		accept_event()
	elif tracking and event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		var distance: float=event.position.x-start_x
		if absf(distance)>4.: forward=distance>0.
		lamp=clampf(event.position.x/size.x,0.,1.)
		drag_amount=clampf(absf(distance)/(size.x*.60),0.,1.)
		tear=maxf(tear,drag_amount)
		if drag_amount>=1.:
			tracking=false
			torn.emit()
		accept_event()

func _draw() -> void:
	var w:=size.x
	var h:=size.y
	if not portrait or not typeface or w<=0 or h<=0: return
	var peel:=lerpf(tear,1.,lip) if opened else tear
	var seal_h:=h*.11
	var fall:=lip*lip*h*.41
	var tilt:=sin(clock*3.)*.009*charge
	var pos:=Vector2(0,fall)
	draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
	if peel>0.:
		# The stack rises behind the sleeve. Draw overlapping paper edges before the printed back.
		var top:=seal_h-6.-peel*seal_h-lip*h*.29
		var rect:=Rect2(w*.055,top,w*.89,h*.85)
		for i in range(3,0,-1):
			draw_rect(Rect2(rect.position+Vector2(i*1.4,-i*1.8),rect.size),Color("#dce7ed") if i%2 else Color("#425367"))
		draw_texture_rect(BACK,rect,false)
	draw_set_transform(pos,tilt,Vector2.ONE)
	var body:=Rect2(0,seal_h-1,w,h-seal_h+1)
	draw_rect(body,tint)
	var area:=Rect2(0,seal_h-1,w,h*.79)
	var source:=Rect2(Vector2.ZERO,portrait.get_size())
	var crop:=Vector2(minf(source.size.x,source.size.y*area.size.aspect()),0)
	crop.y=crop.x/area.size.aspect()
	source=Rect2((source.size-crop)*Vector2(.5,.42),crop)
	draw_texture_rect_region(portrait,area,source)
	# Printed ink fades into the illustration; foil ridges follow the long sides of the pouch.
	draw_polygon(PackedVector2Array([Vector2(0,h*.52),Vector2(w,h*.58),Vector2(w,area.end.y),Vector2(0,area.end.y)]),PackedColorArray([Color(tint,0),Color(tint,0),tint,tint]))
	for i in 12:
		var y0:=seal_h-1
		var x:=i*1.5
		var alpha:=.34*exp(-i*.24)
		draw_line(Vector2(x,y0),Vector2(x+1.,h),Color(1,1,1,alpha),1.6)
		draw_line(Vector2(w-x,y0),Vector2(w-x-1.,h),Color(.02,.04,.09,alpha*1.8),1.6)
	var band:=w*(lamp*1.5-.04)
	for i in 3:
		var x:=band+i*12.
		draw_polygon(PackedVector2Array([Vector2(x,seal_h),Vector2(x+22,seal_h),Vector2(x-w*.64,h),Vector2(x-w*.72,h)]),PackedColorArray([Color(gold,0),Color(1,1,1,.10/(i+1)),Color(gold,.08/(i+1)),Color(gold,0)]))
	draw_string(typeface,Vector2(19,h*.805),title,HORIZONTAL_ALIGNMENT_LEFT,-1,56,Color("#fff9ed"))
	draw_string(typeface,Vector2(22,h*.89),"强化包   /   5 张",HORIZONTAL_ALIGNMENT_LEFT,-1,18,gold.lightened(.32))
	draw_rect(Rect2(0,h*.939,w,h*.061),tint.darkened(.18))
	for x in range(1,int(w),5):
		draw_line(Vector2(x,h*.949),Vector2(x+2,h-2),Color(gold,.52),1.2)
	draw_line(Vector2(0,seal_h),Vector2(w,seal_h),Color(gold,.83),1.8)
	draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
	seal.position=pos
	seal.rotation=tilt
	seal.size=Vector2(w,seal_h)
	metal.set_shader_parameter("seal_ink",tint)
	metal.set_shader_parameter("seal_light",gold)
	metal.set_shader_parameter("lamp",1.-lamp if forward else lamp)
	metal.set_shader_parameter("flip_x",forward)
	metal.set_shader_parameter("progress",peel)

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		tracking=false
		charge=0.
		if not opened: tear=0.
