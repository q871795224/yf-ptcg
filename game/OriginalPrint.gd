extends RefCounted

const Art=preload("res://CardArt.gd")

static func has_reference(card: Dictionary) -> bool:
	var path:=reference_path(card)
	return not path.is_empty() and FileAccess.file_exists(path)

static func reference_path(card: Dictionary) -> String:
	return str(card.get("reference",card.get("cn_original","")))

static func switch_label(alternate: bool,card: Dictionary) -> String:
	if card.has("reference"): return "中文卡面" if alternate else "英文参考"
	return "渲染卡面" if alternate else "原卡参考"

static func reference_texture(card: Dictionary) -> Texture2D:
	return Art.read(reference_path(card)) if has_reference(card) else null
