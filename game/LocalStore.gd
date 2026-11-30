extends RefCounted

const BATTLE:="user://a-battle-v1.save"
const DECKS:="user://a-decks-v1.save"

static func read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var file:=FileAccess.open(path,FileAccess.READ)
	if file==null: return {}
	var value: Variant=file.get_var(false)
	return value if value is Dictionary else {}

static func write(path: String,data: Dictionary) -> bool:
	var file:=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not file: return false
	file.store_var(data)
	file.flush()
	var ok:=file.get_error()==OK
	file.close()
	return ok and DirAccess.rename_absolute(path+".tmp",path)==OK
