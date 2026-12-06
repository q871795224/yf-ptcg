extends CardData
## Loads records from the launch catalog.

static func from_record(record: Dictionary) -> CardData:
	var upstream:=CardData.from_dict(record)
	var result: CardData=load("res://ACardData.gd").new()
	for property: Dictionary in upstream.get_property_list():
		if int(property.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			result.set(str(property.name),upstream.get(str(property.name)))
	return result
