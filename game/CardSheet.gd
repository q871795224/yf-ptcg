extends ColorRect
## A card collection above the table. Inspection keeps the current choice and scroll position.
var board: Control
var grid:=GridContainer.new()
var scroll:=preload("res://CollectionScroll.gd").new()
var preview:=Control.new()

func setup(owner_board: Control,title: String) -> void:
	board=owner_board
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color=Color("#102c425f")
	var panel:=Panel.new()
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel",board.box(Color("#edf4f6"),24))
	add_child(panel)
	panel.position=Vector2(12,174)
	panel.size=Vector2(516,967)
	var heading: Label=board.caption(self,title,Rect2(32,188,476,76),24,true)
	heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	add_child(scroll)
	scroll.position=Vector2(29,280)
	scroll.size=Vector2(482,705)
	scroll.add_child(grid)
	grid.columns=3
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",12)
	preview.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(preview)
	preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.blocked_by_overlay=preview

func add_card(cd: CardData,label: String,ordinal: int,legal: bool,action: Callable) -> void:
	var tile:=preload("res://PickerTile.gd").new()
	grid.add_child(tile)
	tile.custom_minimum_size=Vector2(153,226)
	tile.text=("%d · " % ordinal if ordinal>0 else "")+label
	tile.tooltip_text=""
	tile.clip_text=true
	tile.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	tile.add_theme_font_size_override("font_size",15)
	tile.add_theme_color_override("font_color",Color.TRANSPARENT)
	tile.add_theme_color_override("font_hover_color",Color.TRANSPARENT)
	tile.add_theme_color_override("font_pressed_color",Color.TRANSPARENT)
	tile.focus_mode=Control.FOCUS_NONE
	var style: StyleBoxFlat=board.box(Color("#d0ebf3") if ordinal>0 else Color("#fbfdff"),12)
	style.border_color=Color("#348eb6") if ordinal>0 else Color("#c5d7df")
	style.set_border_width_all(3 if ordinal>0 else 1)
	for state in ["normal","hover","pressed","focus"]: tile.add_theme_stylebox_override(state,style)
	var image: TextureRect=board.art(tile,board.thumbnail(cd),Rect2(9,7,135,185))
	var name_label: Label=board.caption(tile,label.get_slice(" - ",0),Rect2(5,194,143,27),15,true)
	name_label.clip_text=true
	name_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	if not legal: image.modulate=Color(.83,.86,.88,.62)
	if ordinal>0:
		var mark: Label=board.caption(tile,str(ordinal),Rect2(118,8,28,28),17)
		mark.add_theme_stylebox_override("normal",board.box(Color("#185d86"),14))
	tile.inspect.connect(inspect.bind(cd))
	if legal: tile.choose.connect(action)

func inspect(cd: CardData) -> void:
	board.clear(preview)
	move_child(preview,-1)
	var shade:=ColorRect.new()
	preview.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color=Color("#112533f4")
	board.art(shade,board.texture(cd),Rect2(60,95,420,586))
	board.caption(shade,cd.name,Rect2(24,705,492,52),27)
	var details:=ScrollContainer.new()
	shade.add_child(details)
	details.position=Vector2(42,773)
	details.size=Vector2(456,250)
	details.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	var label:=Label.new()
	details.add_child(label)
	label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",19)
	var lines:=PackedStringArray()
	var record: Dictionary=preload("res://LayeredFace.gd").display_record(board.records[cd.get_uid()])
	for entry: Dictionary in record.get("abilities",[])+record.get("attacks",[]):
		lines.append((str(entry.get("name",""))+"  "+str(entry.get("damage",""))+"  "+str(entry.get("text",""))).strip_edges())
	label.text="\n\n".join(lines)
	board.button(shade,"收起详情",Rect2(173,1052,194,58),func(): board.clear.call_deferred(preview))
