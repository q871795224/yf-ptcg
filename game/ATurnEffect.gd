extends BaseEffect
var rule: String
var amount: int
func _init(kind: String,value:=0) -> void: rule=kind; amount=value

func execute_attack(attacker: PokemonSlot,defender: PokemonSlot,index: int,state: GameState) -> void:
	if not applies_to_attack_index(index): return
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	var owner:=attacker.get_top_card().owner_index
	match rule:
		"unlimited_attach": state.shared_turn_flags["a_unlimited_attach"]={"turn":state.turn_number+2,"owner":owner}
		"special_energy_lock": state.shared_turn_flags["a_special_energy_lock"]={"turn":state.turn_number+1,"owner":1-owner}
		"boost":
			attacker.effects.append({"type":"reduce_damage_next_turn","amount":0,"a_boost":amount,"active_turn":state.turn_number+2,"attack_name":get_attack_interaction_context().get(DELEGATED_ATTACK_CONTEXT_KEY,{}).get("name",attacker.get_card_data().attacks[index].name if index<attacker.get_card_data().attacks.size() else ""),"source":attacker.get_top_card().instance_id})
		"heal_lock", "outgoing_reduction":
			if processor.is_attack_effect_prevented_by_defender_ability(attacker,defender,state): return
			defender.effects.append({"type":"reduce_damage_next_turn","amount":0,"a_turn_rule":rule,"value":amount,"active_turn":state.turn_number+1,"source":defender.get_top_card().instance_id})
