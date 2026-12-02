extends ColorRect
## A 1.2-second public-card reveal, after the engine accepts the play.
const Floating=preload("res://FloatingCard.gd")

func play(record: Dictionary,font: Font,front: Texture2D) -> Tween:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	color=Color(.04,.09,.16,0.)
	mouse_filter=MOUSE_FILTER_STOP
	var card:=Floating.new()
	card.layer=preload("res://LayeredFace.gd").new() if record.has("full_print") or record.get("full_art",false) else preload("res://PlainCardFace.gd").new()
	add_child(card)
	card.position=Vector2(60,235)
	card.size=Vector2(420,590)
	card.present(front,false)
	card.use_layered(record,font)
	if card.pose_tween: card.pose_tween.kill()
	card.pivot.rotation=Vector3(-.035,-.24,-.025)
	card.modulate.a=0.
	var title:=Label.new()
	title.name="TrainerName"
	title.text=record.name
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.position=Vector2(24,817)
	title.size=Vector2(492,65)
	title.add_theme_font_size_override("font_size",32)
	title.add_theme_color_override("font_outline_color",Color("#173447"))
	title.add_theme_constant_override("outline_size",6)
	add_child(title)
	title.modulate.a=0.
	var tween:=create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(self,"color:a",.43,.18)
	tween.parallel().tween_property(card,"modulate:a",1.,.18)
	tween.parallel().tween_property(title,"modulate:a",1.,.18)
	tween.tween_property(card.pivot,"rotation:y",.19,.53)
	tween.parallel().tween_property(card,"position:y",227.,.53)
	tween.tween_property(card.pivot,"rotation:y",.03,.27)
	tween.tween_property(self,"modulate:a",0.,.22)
	return tween
