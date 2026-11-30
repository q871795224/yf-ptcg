extends Button
signal inspect
signal choose
var hold:=Timer.new()
var suppressed:=false

func _ready() -> void:
	add_child(hold)
	hold.one_shot=true
	hold.wait_time=.42
	button_down.connect(func(): suppressed=false; hold.start())
	button_up.connect(hold.stop)
	hold.timeout.connect(func(): suppressed=true; inspect.emit())
	pressed.connect(func(): if not suppressed: choose.emit())

func _notification(what: int) -> void:
	if what==NOTIFICATION_SCROLL_BEGIN and is_instance_valid(hold):
		hold.stop()
		suppressed=true
