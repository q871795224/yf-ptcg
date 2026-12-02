extends RefCounted
## Instantiate explicitly audited recipes using the upstream effect implementations.

static func create(recipe: Dictionary, gsm: GameStateMachine) -> BaseEffect:
	if recipe.has("discard_cost"):
		return preload("res://ADiscardCost.gd").new(create(recipe.effect,gsm),int(recipe.discard_cost),recipe.get("discard_filter",{}),recipe.get("cost_destination","discard"))
	if recipe.has("ability_effect"):
		return preload("res://AAbility.gd").new(create(recipe.ability_effect,gsm),recipe.get("once",true),recipe.get("trigger","normal"))
	var constructor: Variant = load(str(recipe.script))
	if recipe.has("class"):
		constructor = constructor.get(str(recipe["class"]))
	var arguments: Array = recipe.get("args", []).duplicate(true)
	for i in arguments.size():
		if arguments[i] is String and arguments[i] == "$coin":
			arguments[i] = gsm.coin_flipper
		elif arguments[i] is String and arguments[i]=="$processor": arguments[i]=gsm.effect_processor
	for method: Dictionary in constructor.get_script_method_list():
		if method.name != "_init": continue
		for i in mini(arguments.size(), method.args.size()):
			if int(method.args[i].type) == TYPE_PACKED_STRING_ARRAY:
				arguments[i] = PackedStringArray(arguments[i])
	var make: Callable = constructor.new
	return make.callv(arguments) as BaseEffect

static func register(gsm: GameStateMachine, spec: Dictionary) -> Dictionary:
	var registered: Dictionary = {}
	var recipes: Dictionary = spec.get("a_effects", {})
	# Mark the complete supported set before replacing the upstream text-based registrations.
	for value: Dictionary in spec.cards:
		if value.card_type == "Pokemon":
			gsm.effect_processor.register_pokemon_card(CardData.from_dict(value))
	for effect_id: String in recipes:
		var recipe: Dictionary = recipes[effect_id]
		var card_effect: Variant = recipe.get("ability") if recipe.get("ability") != null else recipe.get("card_effect")
		if card_effect is Dictionary:
			gsm.effect_processor.register_effect(effect_id, create(card_effect, gsm))
		var attack_effects: Array[BaseEffect] = []
		for i in recipe.get("attacks", []).size():
			for effect_recipe: Dictionary in recipe.attacks[i].get("effects", []):
				var instance := create(effect_recipe, gsm)
				EffectRegistry._bind_attack_index_if_supported(instance, i)
				attack_effects.append(instance)
		gsm.effect_processor.replace_attack_effects(effect_id, attack_effects)
		registered[effect_id] = recipe
	return registered
