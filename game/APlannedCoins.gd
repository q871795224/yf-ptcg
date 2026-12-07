extends CoinFlipper
## Roll an attack's coin group once, then let its existing effects consume those results.
var consumed: Array[bool]=[]
var planned: Array[bool]=[]
var details: Array[Dictionary]=[]
var victory_star_plan := false
func _init(port: RefCounted=null) -> void: super(port)
func flip() -> bool:
	return flip_with_metadata({})
func flip_with_metadata(metadata: Dictionary) -> bool:
	var prepared:=not planned.is_empty()
	var result:=bool(planned.pop_front()) if prepared else super.flip_with_metadata(metadata)
	if prepared: coin_flipped.emit(result)
	consumed.append(result)
	var detail := metadata.duplicate(true)
	if prepared and victory_star_plan: detail["victory_star"] = true
	details.append(detail)
	return result
func install(results: Array, from_victory_star := false) -> void:
	planned.assign(results)
	victory_star_plan = from_victory_star
func sample(groups: Array,attacker: PokemonSlot,state: GameState,processor: EffectProcessor) -> Array:
	var results: Array=[]
	for group: Dictionary in groups:
		var count:=int(group.get("count",0))
		if group.kind=="energy":
			for energy: CardInstance in attacker.attached_energy:
				var types:=processor.get_energy_types(energy,state)
				if str(group.type)=="ANY" or str(group.type) in types or "ANY" in types: count+=processor.get_energy_colorless_count(energy,state)
		if group.kind=="until_tails":
			while true:
				var result:=super.flip_with_metadata({"source_identity":"victory_star_attack_coins","acting_seat":attacker.get_top_card().owner_index})
				results.append(result)
				if not result: break
		else:
			for n in count: results.append(super.flip_with_metadata({"source_identity":"victory_star_attack_coins","acting_seat":attacker.get_top_card().owner_index}))
	return results
