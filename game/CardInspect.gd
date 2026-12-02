extends ColorRect
## Shared card inspection: the scene stays visible; no separate information panel.
signal dismissed
const Floating=preload("res://FloatingCard.gd")
const Face=preload("res://LayeredFace.gd")
var floating:=Floating.new()
var original:=Button.new()
var record: Dictionary
var font: Font
var dragging:=false
var moved:=false
var down_at:=Vector2.ZERO

func setup(value: Dictionary,face: Face,typeface: Font) -> void:
	name="CardInspect"
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	color=Color(.03,.08,.13,.12)
	record=value
	font=typeface
	floating.layer=face
	add_child(floating)
	floating.position=Vector2(14,157)
	floating.fit_inspector(Vector2(512,727))
	floating.present(preload("res://assets/back.jpg"),false)
	floating.use_layered(record,font)
	add_child(original)
	original.position=Vector2(20,86)
	original.size=Vector2(158,48)
	style_button(original)
	original.toggle_mode=true
	original.text=preload("res://OriginalPrint.gd").switch_label(record,false)
	original.set_meta("uid",str(record.get("uid",str(record.get("set_code",""))+"_"+str(record.get("card_index","")))))
	original.visible=record.has("reference") or record.has("cn_url")
	original.toggled.connect(switch_face)
	var close:=Button.new()
	add_child(close)
	close.text="×"
	close.add_theme_font_size_override("font_size",30)
	close.position=Vector2(476,32)
	close.size=Vector2(48,48)
	style_button(close)
	close.pressed.connect(dismiss)

func style_button(item: Button) -> void:
	item.focus_mode=Control.FOCUS_NONE
	for state_name in ["normal","hover","pressed"]:
		var skin:=StyleBoxFlat.new()
		skin.bg_color=Color("#f7fcff") if state_name=="normal" else Color("#d9edf1")
		skin.set_corner_radius_all(17)
		item.add_theme_stylebox_override(state_name,skin)
		item.add_theme_color_override("font_color" if state_name=="normal" else "font_"+state_name+"_color",Color("#284650"))

func over_card(at: Vector2) -> bool:
	var extent:=Vector2(floating.front.texture.get_size())*.5*floating.front.pixel_size
	var polygon:=PackedVector2Array()
	for corner: Vector2 in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
		var point:=floating.front.to_global(Vector3(corner.x*extent.x,corner.y*extent.y,0))
		polygon.append(floating.position+floating.camera.unproject_position(point)/Vector2(floating.view.size)*floating.inspection_area)
	return Geometry2D.is_point_in_polygon(at,polygon)

func switch_face(alternate: bool) -> void:
	original.text=preload("res://OriginalPrint.gd").switch_label(record,alternate)
	if alternate: preload("res://CardFocus.gd").present_alternate(self,record,original,floating.set_front)
	else: floating.use_layered(record,font)

func notes(text: String) -> void:
	floating.position=Vector2(66,139)
	floating.inspection_area=Vector2(408,575)
	floating.update_inspector_resolution()
	var label:=RichTextLabel.new()
	add_child(label)
	label.mouse_filter=MOUSE_FILTER_STOP
	label.scroll_active=true
	label.add_theme_font_size_override("normal_font_size",21)
	label.add_theme_color_override("default_color",Color("#19364b"))
	label.position=Vector2(28,746)
	label.size=Vector2(484,243)
	label.text=text

func dismiss() -> void:
	dismissed.emit()
	queue_free()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			down_at=event.position
			dragging=over_card(event.position)
			moved=false
		else:
			if not dragging and not moved and down_at.distance_to(event.position)<12: dismiss()
			dragging=false
	elif event is InputEventMouseMotion and dragging and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		moved=moved or down_at.distance_to(event.position)>8
		floating.turn(event.relative)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		dismiss()
