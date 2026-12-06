extends Label

const FIXTURES := [
	"switch-and-gx-knockout",
	"bench-gx-knockout",
	"gx-knockout-and-promote",
	"deck-out",
]

func _ready() -> void:
	if not ClassDB.class_exists("PtcgReplayBridge"):
		finish(false, "Rust extension failed to load")
		return
	var bridge: Object = ClassDB.instantiate("PtcgReplayBridge")
	var output: Dictionary = {}
	for name in FIXTURES:
		var source := FileAccess.get_file_as_string("res://fixtures/" + name + ".json")
		var actual: String = bridge.call("replay_json", source)
		var expected := FileAccess.get_file_as_string("res://expected/" + name + ".json").strip_edges()
		if actual.is_empty() or actual != expected:
			finish(false, "Replay mismatch: " + name)
			return
		output[name] = JSON.parse_string(actual)
	var result := FileAccess.open("user://rust-probe-result.json", FileAccess.WRITE)
	if result != null:
		result.store_string(JSON.stringify(output) + "\n")
	finish(true, "Rust replay PASS · %d fixtures" % output.size())

func finish(ok: bool, message: String) -> void:
	text = message
	print("RUST_ANDROID_PROBE_%s %s" % ["PASS" if ok else "FAIL", message])
	if DisplayServer.get_name() == "headless":
		get_tree().quit(0 if ok else 1)
