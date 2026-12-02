extends ColorRect
## A card collection above the table. Inspection keeps the current choice and scroll position.
var board: Control
var grid:=GridContainer.new()
var scroll:=preload("res://CollectionScroll.gd").new()
var preview:=Control.new()

func setup(owner_board: Control,title: String,compact:=false) -> void:
	board=owner_board
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color=Color("#102c425f")
	var panel:=Panel.new()
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel",board.box(Color("#edf4f6"),24))
	add_child(panel)
	panel.position=Vector2(12,349 if compact else 174)
	panel.size=Vector2(516,435 if compact else 967)
	var heading: Label=board.caption(self,title,Rect2(32,362 if compact else 188,476,66 if compact else 76),24,true)
	heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	add_child(scroll)
	scroll.position=Vector2(29,436 if compact else 280)
	scroll.size=Vector2(482,258 if compact else 705)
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

func inspect(cd: CardData,action:=Callable()) -> void:
	board.clear(preview)
	move_child(preview,-1)
	board.preview_card(preview,cd,action)
