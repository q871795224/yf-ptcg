extends Node
## Offline CardDatabase interface for the approved cards embedded in this demo.
var cards := {}

func _ready() -> void:
	var spec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data.json"))
	for record: Dictionary in spec.get("full_catalog",spec.cards):
		var card := preload("res://ACardData.gd").from_record(record)
		cards[card.get_uid()] = card

func get_card(set_code: String,card_index: String) -> CardData:
	return cards.get(set_code+"_"+card_index)

func get_effect_alias(_effect_id: String) -> String:
	return ""

func get_effect_alias_source_card(_effect_id: String) -> CardData:
	return null

func get_all_cards() -> Array[CardData]:
	var result: Array[CardData] = []
	for card: CardData in cards.values(): result.append(card)
	return result
