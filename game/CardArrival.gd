extends Control

signal landed
var touched_down := false
var start_rect: Rect2
var finish_rect: Rect2
var face: Texture2D
var energy: bool
var sprite: TextureRect
var emblem: Texture2D
var fire_burst: Sprite2D
var fire_fps := 30.
var progress := 0.
var point := Vector2.ZERO

func play(source: Rect2, target: Rect2, front: Texture2D, is_energy: bool, symbol: Texture2D, fire: bool, sheet: Dictionary) -> Tween:
	mouse_filter=MOUSE_FILTER_IGNORE
	start_rect=source
	finish_rect=target
	face=front
	energy=is_energy
	emblem=symbol
	sprite=TextureRect.new()
	sprite.texture=face
	sprite.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	sprite.mouse_filter=MOUSE_FILTER_IGNORE
	add_child(sprite)
	if is_energy and fire:
		fire_burst=Sprite2D.new()
		fire_burst.texture=preload("res://assets/effect.png")
		fire_burst.hframes=sheet.cols
		fire_burst.vframes=sheet.rows
		fire_fps=float(sheet.fps)*.6
		var additive:=CanvasItemMaterial.new()
		additive.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
		fire_burst.material=additive
		fire_burst.modulate=Color("ff9f42")
		add_child(fire_burst)
	update_frame(0.)
	var tween:=create_tween()
	tween.tween_method(update_frame,0.,1.,1.04 if energy else .9)
	return tween

func update_frame(t: float) -> void:
	progress=t
	var travel:=smoothstep(.16,.72,t)
	var dest:=finish_rect.get_center()
	if energy: dest=Vector2(finish_rect.position.x+13,finish_rect.end.y-10)
	point=start_rect.get_center().lerp(dest,travel)
	point.y-=24.*sin(PI*minf(t/.72,1.))+65.*sin(PI*travel)
	var target_size:=Vector2(45,45) if energy else finish_rect.size
	sprite.size=start_rect.size.lerp(target_size,travel)*(1.+.15*sin(PI*minf(t/.32,1.)))
	sprite.pivot_offset=sprite.size*.5
	sprite.position=point-sprite.pivot_offset
	sprite.rotation=-.14*sin(PI*minf(t/.72,1.))
	sprite.modulate.a=1.-smoothstep(.16,.48,t) if energy else 1.-smoothstep(.72,.83,t)
	if fire_burst:
		fire_burst.visible=t>.26
		fire_burst.position=point
		fire_burst.rotation=lerp_angle(-.7,-PI*.45,travel)
		fire_burst.scale=Vector2(.38,.48)*(.7+.4*travel)
		fire_burst.frame=int(maxf(0.,t-.26)*1.04*fire_fps)%(fire_burst.hframes*fire_burst.vframes)
		fire_burst.modulate.a=smoothstep(.26,.44,t)*(1.-smoothstep(.77,1.,t))
	if t>=.72 and not touched_down:
		touched_down=true
		landed.emit()
	queue_redraw()

func _draw() -> void:
	if progress<=0.: return
	var warm:=Color("#4ac5ff")
	if energy: warm=Color("#ff8b35") if fire_burst else Color("#80c967")
	if energy:
		var opacity:=smoothstep(.15,.45,progress)*(1.-smoothstep(.72,.94,progress))
		for i in 7:
			var tail:=point.lerp(start_rect.get_center(),i*.024)
			draw_circle(tail,24.-i*2.,Color(warm,.10*opacity),true,-1,true)
		draw_texture_rect(emblem,Rect2(point-Vector2(22,22),Vector2(44,44)),false,Color(1,1,1,opacity))
	if progress<.66: return
	var p:=smoothstep(.66,1.,progress)
	var radius:=lerpf(8.,65. if energy else finish_rect.size.x*.74,p)
	draw_set_transform(point,0.,Vector2(1.,.72))
	draw_arc(Vector2.ZERO,radius,0,TAU,64,Color(warm,1.-p),4.,true)
	draw_arc(Vector2.ZERO,radius*.82,0,TAU,64,Color(1,.96,.78,1.-p),2.,true)
	for i in 12:
		var dir:=Vector2.from_angle(TAU*i/12.+.24)
		draw_line(dir*(radius+2.),dir*(radius+12.-p*8.),Color(warm,1.-p),3.,true)
