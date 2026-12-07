extends RefCounted

const ULTRA_BEAST_NAMES := [
	"虚吾伊德", "爆肌蚊", "费洛美螂", "电束木", "铁火辉夜", "纸御剑", "恶食大王",
	"毒贝比", "四颚针龙", "垒磊石", "砰头小丑", "究极奈克洛兹玛",
]

static var b_launch: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://launch-b.json"))
static var a_launch: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data.json"))
static var generated_art: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://generated-art.json"))

static func battle_spec() -> Dictionary:
	var spec:=a_launch.duplicate(true)
	for record: Dictionary in b_launch.cards:
		if record.playable: spec.cards.append(record.duplicate())
	for record: Dictionary in spec.cards:
		if record.card_type=="Pokemon" and str(record.name).trim_suffix("GX") in ULTRA_BEAST_NAMES:
			var tags: Array=record.get("is_tags",[]).duplicate()
			if CardData.ULTRA_BEAST_TAG not in tags: tags.append(CardData.ULTRA_BEAST_TAG)
			record.is_tags=tags
	var illustrations: Dictionary={}
	for card: Dictionary in gallery():
		if card.has("generated_illustration"): illustrations[card.uid]=card.generated_illustration
	for record: Dictionary in spec.cards:
		var uid: String=record.set_code+"_"+record.card_index
		if illustrations.has(uid):
			record.illustration=illustrations[uid]
			record.full_art=true
			record.erase("full_print")
	spec.a_effects.merge(b_launch.effects)
	return spec

static func gallery() -> Array:
	var cards: Array=JSON.parse_string(FileAccess.get_file_as_string("res://gallery.json"))
	var records: Dictionary={}
	for record: Dictionary in a_launch.get("full_catalog",a_launch.cards):
		records[record.set_code+"_"+record.card_index]=record
	for record: Dictionary in b_launch.cards:
		records[record.set_code+"_"+record.card_index]=record
	for card: Dictionary in b_launch.gallery:
		var entry:=card.duplicate(true)
		if entry.sub!="基本能量" and not entry.has("artwork") and not entry.has("full_print"):
			var key:="b-collection-"+str(entry.id)
			if FileAccess.file_exists("res://print_art/"+key+".bin"):
				entry.collection_print=key
		cards.append(entry)
	for card: Dictionary in cards:
		var record: Dictionary=records[card.uid]
		card.rule_identity=record.rule_identity
		card.collection_parent=record.get("evolves_from",card.rules.get("parent",""))
		var art: Dictionary=generated_art.artworks.get(str(card.get("artwork","")),{})
		if not art.is_empty():
			card.artwork=art.asset_key
			card.full_art=true
			card.generated_illustration=art.resource
			card.erase("full_print")
	return cards
