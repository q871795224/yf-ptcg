extends SceneTree

func _initialize() -> void: call_deferred("run")

func run() -> void:
	seed(9637)
	create_timer(300).timeout.connect(func(): push_error("LEGACY_BOARD_TIMEOUT"); quit(1))
	var board:=preload("res://Board.gd").new()
	board.testing=true
	root.add_child(board)
	board.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board.new_match(true)
	for frame in 12: await process_frame
	seed(9637)
	board.selfcheck(OS.get_cmdline_user_args()[0])
