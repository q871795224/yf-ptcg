extends Node2D
## One visual strike. The board chooses its location and damage from the resolved attack.
const Face=preload("res://LayeredFace.gd")
const Energy=preload("res://EnergyFace.gd")
const MOTIFS=preload("res://assets/energy-motifs.png")
var affinity: String
var progress:=0.
var tint: Color
var motif:=-1
var flame: Sprite2D

func play(code: String,sheet: Dictionary) -> Tween:
	affinity=code
	tint=Color(str(Face.TINT.get(code,"c9bfae"))).lightened(.18)
	motif=Energy.MOTIFS.find(code)
	if code=="R":
		flame=Sprite2D.new()
		flame.texture=preload("res://assets/effect.png")
		flame.hframes=sheet.cols
		flame.vframes=sheet.rows
		flame.scale=Vector2.ONE*190./(flame.texture.get_width()/float(sheet.cols))
		add_child(flame)
	var add:=CanvasItemMaterial.new()
	add.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
	material=add
	if flame: flame.material=add
	var tween:=create_tween()
	tween.tween_method(advance,0.,1.,float(sheet.cols*sheet.rows)/sheet.fps if flame else .47)
	return tween

func advance(t: float) -> void:
	progress=t
	if flame: flame.frame=mini(int(t*flame.hframes*flame.vframes),flame.hframes*flame.vframes-1)
	queue_redraw()

func _draw() -> void:
	if flame: return
	var t:=progress
	var ink:=Color(tint,sin(PI*t))
	var radius:=12.+62.*(1.-pow(1.-t,2.))
	if affinity in ["W","P","Y"]:
		draw_set_transform(Vector2.ZERO,t*.38,Vector2(1.,.63))
		for i in 2: draw_arc(Vector2.ZERO,radius*(1.-.24*i),0.,TAU,64,ink,3.-i,true)
	elif affinity in ["F","C","M","N"]:
		for i in 3:
			var centre:=Vector2((i-1)*20.,0.)
			var axis:=Vector2(.55,-.83) if affinity in ["M","N"] else Vector2.from_angle(i*TAU/3.+.2)
			draw_line(centre+axis*(radius-33.),centre+axis*radius,ink,5.*(1.-t)+1.,true)
	for i in 7:
		var axis:=Vector2.from_angle(TAU*i/7.+.15)
		var pos:=axis*radius*(.72+.21*(i%2))
		if affinity=="L":
			draw_polyline(PackedVector2Array([axis*11.,pos*.55+axis.orthogonal()*9.,pos*.63-axis.orthogonal()*4.,pos*1.25]),ink,3.,true)
		elif motif>=0:
			var tile:=Rect2((motif%4)*128,floori(motif/4.)*128,128,128)
			var extent:=Vector2.ONE*(21.+13.*sin(PI*t))
			draw_texture_rect_region(MOTIFS,Rect2(pos-extent*.5,extent),tile,ink)
		else:
			draw_line(pos*.6,pos,ink,2.,true)
