extends CardData
## The upstream card representation plus the A-era GX rule box.

static func from_record(record: Dictionary) -> CardData:
	var upstream:=CardData.from_dict(record)
	var result: CardData=load("res://ACardData.gd").new()
	for property: Dictionary in upstream.get_property_list():
		if int(property.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			result.set(str(property.name),upstream.get(str(property.name)))
	return result

func is_rule_box_pokemon() -> bool:
	return mechanic=="GX" or super.is_rule_box_pokemon()

func get_prize_count() -> int:
	return 2 if mechanic=="GX" else super.get_prize_count()
