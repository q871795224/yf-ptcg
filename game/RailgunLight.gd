extends Node2D
## Screen-space light anchored to the projected attacker and target.

const HIT_TIME := .625
const DURATION := 1.5
const BLUE := Color("#3989e9")
const GOLD := Color("#ef9f28")
var origin: Vector2
var target: Vector2
var tuning: Dictionary
var clock := 0.

func begin(from: Vector2,to: Vector2,profile: Dictionary) -> void:
	origin=from
	target=to
	tuning=profile
	queue_redraw()

func advance(seconds: float) -> void:
	clock=seconds
	queue_redraw()

func _draw() -> void:
	var axis:=target-origin
	if axis.length_squared()<1. or tuning.is_empty(): return
	var side:=axis.normalized().orthogonal()
	if clock<HIT_TIME:
		draw_charge(axis,side)
	else:
		draw_shot(axis,side,clock-HIT_TIME)

func draw_charge(axis: Vector2,side: Vector2) -> void:
	var charge:=smoothstep(0.,HIT_TIME,clock)
	var radius:=lerpf(23.,8.,charge)
	for i in 2:
		var start:=clock*8. + float(i)*PI
		var arc_end:=start+1.52
		draw_arc(origin,radius,start,arc_end,24,Color(BLUE,.25+charge*.67),2.2,true)
		draw_arc(origin,radius-2.,start+.25,arc_end-.12,20,Color("#dbf6ff",charge*.93),1.2,true)
		var spark:=origin+Vector2.from_angle(arc_end)*radius
		draw_circle(spark,1.3+charge,Color("#a1eaff",charge),true,-1.,true)
	var coil:=origin+axis.normalized()*3.
	draw_circle(coil,3.+charge*8.,Color(BLUE,charge*.16),true,-1.,true)
	draw_circle(coil,1.+charge*3.,Color("#f4ffff",charge),true,-1.,true)
	if charge>.6: draw_line(origin+side,origin+axis*.24,Color(BLUE,(charge-.6)*.65),1.,true)

func draw_shot(axis: Vector2,side: Vector2,elapsed: float) -> void:
	var intensity:=1.-smoothstep(.18,.62,elapsed)
	if intensity>.01:
		var power:=intensity*(.86+.14*cos(elapsed*22.))
		var tip:=origin+axis*clampf(.9+elapsed*9.,.9,1.)
		var core:=float(tuning.core)*power
		draw_line(origin,tip,Color(GOLD,power*float(tuning.glow)*.24),core*4.4,true)
		draw_line(origin,tip,Color(GOLD,power*float(tuning.glow)),core*2.4,true)
		draw_line(origin,tip,Color("#f7bf52",power),core*1.35,true)
		draw_line(origin,tip,Color("#fff9df",power),core,true)
		for branch in [-1.,1.]:
			var points:=PackedVector2Array()
			for segment in 11:
				var u:=float(segment)/10.
				var offset: float=sin(u*PI)*branch*(7.+7.*sin(u*39.-elapsed*35.+branch))
				points.append(origin+(tip-origin)*u+side*offset*power)
			draw_polyline(points,Color(BLUE,power*.85),2.3,true)
			draw_polyline(points,Color("#d1f6ff",power*.75),1.,true)

	var ring:=clampf(elapsed/.48,0.,1.)
	var ring_alpha:=(1.-ring)*.67
	if ring_alpha>.01:
		var radius:=lerpf(7.,float(tuning.ring_radius),1.-pow(1.-ring,2.))
		draw_arc(target,radius,-.12,TAU-.12,48,Color(GOLD,ring_alpha),1.8,true)
		draw_arc(target,radius*.74,clock*4.,clock*4.+2.75,24,Color(BLUE,ring_alpha),1.2,true)
	var flash:=1.-smoothstep(0.,.13,elapsed)
	if flash>.01:
		draw_circle(target,8.+6.*flash,Color(GOLD,.28*flash),true,-1.,true)
		draw_circle(target,3.+4.*flash,Color("#fff8e6",flash*.9),true,-1.,true)
	for index in 8:
		var ray:=Vector2.from_angle(float(index)*TAU/8.+.2)
		var drift:=elapsed*(31.+float(index%3)*10.)
		var alpha:=1.-smoothstep(.10,.72,elapsed)
		draw_line(target+ray*(8.+drift),target+ray*(8.+drift+8.*alpha),Color(GOLD,alpha*.7),1.3,true)
