extends RefCounted

const Art=preload("res://CardArt.gd")

static func has_reference(card: Dictionary) -> bool:
	var path:=str(card.get("reference",""))
	return not path.is_empty() and FileAccess.file_exists(path)

static func switch_label(alternate: bool) -> String:
	return "中文卡面" if alternate else "英文参考"

static func reference_texture(card: Dictionary) -> Texture2D:
	return Art.read(card.reference) if has_reference(card) else null
