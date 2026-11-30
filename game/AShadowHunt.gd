extends BaseEffect

func get_granted_attacks_for_target(source: PokemonSlot,target: PokemonSlot,state: GameState) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	if source!=target: return result
	var seen: Dictionary={}
	for card: CardInstance in state.players[source.get_top_card().owner_index].discard_pile:
		if not card.is_basic_pokemon(): continue
		for i in card.card_data.attacks.size():
			var key:=card.card_data.effect_id+":"+str(i)
			if seen.has(key): continue
			seen[key]=true
			var attack: Dictionary=card.card_data.attacks[i].duplicate(true)
			attack.original_effect_id=card.card_data.effect_id
			attack.original_attack_index=i
			attack.original_card_instance_id=card.instance_id
			attack.source="field_ability"
			attack.display_label=card.get_name()+" · "+str(attack.name)
			result.append(attack)
	return result

func build_ucis_granted_attack_interaction_steps_spec_steps(pokemon: PokemonSlot,attack: Dictionary,state: GameState) -> Array[Dictionary]:
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	return processor.get_attack_interaction_steps_by_id(str(attack.original_effect_id),int(attack.original_attack_index),pokemon.get_top_card(),attack,state)

func build_ucis_followup_granted_attack_interaction_steps_spec_steps(pokemon: PokemonSlot,attack: Dictionary,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	return processor.get_attack_followup_interaction_steps_by_id(str(attack.original_effect_id),int(attack.original_attack_index),pokemon.get_top_card(),attack,state,ctx)

func execute_granted_attack(pokemon: PokemonSlot,attack: Dictionary,state: GameState,contexts: Array) -> void:
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	var defender:=state.players[1-pokemon.get_top_card().owner_index].active_pokemon
	processor.execute_attack_effect_by_id(str(attack.original_effect_id),int(attack.original_attack_index),pokemon,defender,state,contexts,null,{"mode":"granted","name":str(attack.name)})
