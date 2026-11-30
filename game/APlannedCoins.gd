extends CoinFlipper
## Roll an attack's coin group once, then let its existing effects consume those results.
var consumed: Array[bool]=[]
var planned: Array[bool]=[]
func _init(port: RefCounted=null) -> void: super(port)
func flip() -> bool:
	var result:=bool(planned.pop_front()) if not planned.is_empty() else super.flip()
	consumed.append(result)
	return result
func install(results: Array) -> void: planned.assign(results)
func sample(groups: Array,attacker: PokemonSlot,state: GameState,processor: EffectProcessor) -> Array:
	var results: Array=[]
	for group: Dictionary in groups:
		var count:=int(group.get("count",0))
		if group.kind=="energy":
			for energy: CardInstance in attacker.attached_energy:
				var types:=processor.get_energy_types(energy,state)
				if str(group.type) in types or "ANY" in types: count+=processor.get_energy_colorless_count(energy,state)
		if group.kind=="until_tails":
			while true:
				var result:=super.flip_with_metadata({"source_identity":"victory_star_attack_coins","acting_seat":attacker.get_top_card().owner_index})
				results.append(result)
				if not result: break
		else:
			for n in count: results.append(super.flip_with_metadata({"source_identity":"victory_star_attack_coins","acting_seat":attacker.get_top_card().owner_index}))
	return results
