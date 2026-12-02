extends BaseEffect
## Individual Prism Star effects; zone replacement lives in PlayerState.
var rule: String

func _init(kind: String) -> void:
	rule=kind

func holder(energy: CardInstance,state: GameState) -> PokemonSlot:
	if state==null: return null
	for slot: PokemonSlot in state.players[energy.owner_index].get_all_pokemon():
		if energy in slot.attached_energy: return slot
	return null

func get_energy_type_for(energy: CardInstance,state: GameState) -> String:
	var slot:=holder(energy,state)
	if slot==null: return "C"
	if rule=="beast_energy" and slot.get_card_data().is_ultra_beast(): return "ANY"
	if rule=="super_boost" and slot.get_card_data().stage=="Stage 2": return "ANY"
	return "C"

func get_energy_count_for(energy: CardInstance,state: GameState) -> int:
	var slot:=holder(energy,state)
	if rule!="super_boost" or slot==null or slot.get_card_data().stage!="Stage 2": return 1
	var count:=0
	for own: PokemonSlot in state.players[energy.owner_index].get_all_pokemon():
		if own.get_card_data().stage=="Stage 2": count+=1
	return 4 if count>=3 else 1

func get_attack_modifier_for_attacker(source: PokemonSlot,attacker: PokemonSlot,state: GameState,defender: PokemonSlot) -> int:
	var side:=source.get_top_card().owner_index
	if rule=="princess" and source in state.players[side].bench and attacker.get_energy_type()=="F" and defender==state.players[1-side].active_pokemon: return 20
	return 0

func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if not applies_to_attack_index(index): return
	var player:=state.players[attacker.get_top_card().owner_index]
	if rule=="smokescreen":
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		if not processor.is_attack_effect_prevented_by_defender_ability(attacker,_defender,state): _defender.effects.append({"type":"b_smokescreen","turn":state.turn_number,"top_instance_id":_defender.get_top_card().instance_id})
	elif rule=="no_prizes":
		attacker.effects.append({"type":"b_no_prizes","turn":state.turn_number,"top_instance_id":attacker.get_top_card().instance_id})
	elif rule=="dark_sleep":
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		if not processor.is_attack_effect_prevented_by_defender_ability(attacker,_defender,state):
			_apply_special_status(_defender,"asleep",state)
			if _defender.status_conditions.asleep: _defender.effects.append({"type":"b_double_sleep","top_instance_id":_defender.get_top_card().instance_id})
	elif rule=="infinity":
		for energy: CardInstance in player.discard_pile.duplicate():
			if energy.card_data.card_type!="Basic Energy": continue
			player.discard_pile.erase(energy)
			energy.face_up=false
			player.deck.append(energy)
		player.shuffle_deck()
	elif rule=="diamond_rain":
		for own: PokemonSlot in player.bench: own.heal(30,state)

func prevents_effects_from(attacker: PokemonSlot,defender: PokemonSlot,_state: GameState) -> bool:
	return rule=="origin" and attacker.get_top_card().owner_index!=defender.get_top_card().owner_index
