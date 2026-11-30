extends ScrollContainer
## Drag anywhere in a collection, including over a card. A drag cancels the tap.
var origin := Vector2.ZERO
var previous := Vector2.ZERO
var tracking := false
var dragging := false
var finger := -1
var velocity := 0.0
var blocked_by_overlay: Control

func _ready() -> void:
	horizontal_scroll_mode = SCROLL_MODE_DISABLED
	vertical_scroll_mode = SCROLL_MODE_SHOW_NEVER

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or (is_instance_valid(blocked_by_overlay) and blocked_by_overlay.get_child_count()>0):
		tracking = false
		velocity = 0
		return
	var down := false
	var up := false
	var move := false
	var at := Vector2.ZERO
	if event is InputEventScreenTouch:
		at = event.position
		down = event.pressed and finger == -1
		up = not event.pressed and event.index == finger
		if down: finger = event.index
	elif event is InputEventScreenDrag and event.index == finger:
		at = event.position
		move = true
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and finger == -1:
		at = event.position
		down = event.pressed
		up = not event.pressed
	elif event is InputEventMouseMotion and finger == -1:
		at = event.position
		move = tracking and bool(event.button_mask & MOUSE_BUTTON_MASK_LEFT)
	else: return
	if down:
		tracking = get_global_rect().has_point(at)
		dragging = false
		origin = at
		previous = at
		velocity = 0
	elif move and tracking:
		if not dragging and absf(at.y-origin.y) > 10:
			dragging = true
			propagate_notification(Control.NOTIFICATION_SCROLL_BEGIN)
		if dragging:
			var delta := previous.y-at.y
			scroll_vertical += roundi(delta)
			velocity = delta * 45
			get_viewport().set_input_as_handled()
		previous = at
	elif up:
		if tracking and dragging:
			get_viewport().set_input_as_handled()
			propagate_notification(Control.NOTIFICATION_SCROLL_END)
		tracking = false
		dragging = false
		finger = -1

func _process(delta: float) -> void:
	if not tracking and absf(velocity) > 15 and is_visible_in_tree():
		var before := scroll_vertical
		scroll_vertical += roundi(velocity * delta)
		velocity *= exp(-7.5 * delta)
		if scroll_vertical == before: velocity = 0
