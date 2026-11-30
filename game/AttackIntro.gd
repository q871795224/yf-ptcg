extends ColorRect

func play(front: Texture2D, origin: Rect2, _side: int, move: String, caster: String, tint: Color) -> Tween:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	color=Color(.11,.14,.18,0)
	mouse_filter=MOUSE_FILTER_STOP
	var card:=TextureRect.new()
	card.texture=front
	card.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	card.mouse_filter=MOUSE_FILTER_IGNORE
	add_child(card)
	card.position=origin.position
	card.size=origin.size
	var extent:=Vector2(224,313)
	var lifted:=Vector2(270,650)-extent*.5
	var stripe:=Control.new()
	add_child(stripe)
	stripe.rotation=-.17
	var top:=Polygon2D.new()
	top.polygon=PackedVector2Array([Vector2(-30,0),Vector2(595,0),Vector2(595,70),Vector2(-30,70)])
	tint=Color.from_hsv(tint.h,minf(1.,tint.s+.29),minf(1.,tint.v+.07))
	top.vertex_colors=PackedColorArray([tint.darkened(.43),tint,tint.lightened(.24),tint.darkened(.27)])
	stripe.add_child(top)
	var accent:=Line2D.new()
	accent.points=PackedVector2Array([Vector2(-10,98),Vector2(279,99),Vector2(555,106)])
	accent.width=2.3
	accent.default_color=Color("#eaf4ffc4")
	accent.antialiased=true
	stripe.add_child(accent)
	var strip:=ColorRect.new()
	strip.color=Color("#1b2435f3")
	strip.position=Vector2(-30,70)
	strip.size=Vector2(625,24)
	stripe.add_child(strip)
	for i in 2:
		var line:=Label.new()
		line.text=caster if i==1 else move
		line.position=Vector2(18,67 if i==1 else -3)
		line.size=Vector2(490,29 if i==1 else 72)
		line.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		line.add_theme_font_size_override("font_size",18 if i==1 else 51)
		var font:=FontVariation.new()
		font.base_font=get_theme_default_font()
		font.variation_embolden=.85 if i==1 else 1.55
		line.add_theme_font_override("font",font)
		line.add_theme_constant_override("shadow_offset_y",3)
		line.add_theme_color_override("font_shadow_color",Color("#24302d80"))
		line.add_theme_color_override("font_outline_color",tint.darkened(.6))
		stripe.add_child(line)
	var banner_at:=Vector2(0,817)
	stripe.position=banner_at-Vector2(580,0)
	var t:=create_tween()
	t.set_trans(Tween.TRANS_SINE)
	t.tween_property(self,"color:a",.49,.24)
	t.parallel().tween_property(card,"position",lifted,.26)
	t.parallel().tween_property(card,"size",extent,.26)
	t.parallel().tween_property(card,"rotation",-.038,.26)
	t.tween_property(stripe,"position",banner_at,.18).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(card,"position:y",lifted.y-7,.30)
	t.tween_property(card,"position:y",lifted.y,.23)
	t.tween_interval(.85)
	t.tween_property(stripe,"position:x",590.,.2)
	t.parallel().tween_property(card,"position",origin.position,.23)
	t.parallel().tween_property(card,"size",origin.size,.23)
	t.parallel().tween_property(card,"rotation",0.,.23)
	t.parallel().tween_property(self,"color:a",0.,.23)
	return t
