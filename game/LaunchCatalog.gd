extends RefCounted

const ULTRA_BEAST_NAMES := [
	"虚吾伊德", "爆肌蚊", "费洛美螂", "电束木", "铁火辉夜", "纸御剑", "恶食大王",
	"毒贝比", "四颚针龙", "垒磊石", "砰头小丑", "究极奈克洛兹玛",
]

static var b_launch: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://launch-b.json"))
static var a_launch: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data.json"))
static var generated_art: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://generated-art.json"))
static var b_rendered_prints: Dictionary=JSON.parse_string(
	FileAccess.get_file_as_string("res://asset-provenance.json")
).card_images.get("b_rendered_prints",{})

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
		if card.has("generated_illustration") or card.has("collection_illustration"):
			illustrations[card.uid]=card
	for record: Dictionary in spec.cards:
		var uid: String=record.set_code+"_"+record.card_index
		if illustrations.has(uid):
			var card: Dictionary=illustrations[uid]
			if card.has("generated_illustration"):
				record.illustration=card.generated_illustration
				record.full_art=true
				record.erase("full_print")
			else:
				record.illustration=card.collection_illustration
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
			var rendered: Dictionary=b_rendered_prints.get(entry.uid,{})
			var key:=str(rendered.get("asset",""))
			var illustration:="res://print_art/"+key+"-art.bin"
			if not key.is_empty() and FileAccess.file_exists(illustration):
				entry.artwork=key
				entry.reference=key
				entry.collection_illustration=illustration
			else:
				var original:="b-collection-"+str(entry.id)
				if FileAccess.file_exists("res://print_art/"+original+".bin"):
					entry.collection_print=original
		cards.append(entry)
	for card: Dictionary in cards:
		var record: Dictionary=records[card.uid]
		card.rule_identity=record.rule_identity
		card.collection_parent=record.get("evolves_from",card.rules.get("parent",""))
		var art: Dictionary=generated_art.artworks.get(str(card.get("artwork","")),{})
		if art.is_empty():
			var b_art: Dictionary=generated_art.artworks.get("b-full-"+str(card.uid),{})
			if card.id in b_art.get("printing_ids",[]):
				art=b_art
				card.cn_original="res://print_art/b-collection-"+str(card.id)+".bin"
				card.erase("collection_print")
		if not art.is_empty():
			card.artwork=art.asset_key
			card.full_art=true
			card.generated_illustration=art.resource
			card.erase("full_print")
	return cards
