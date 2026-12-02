extends BaseEffect
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
	var items: Array=state.players[card.owner_index].active_pokemon.attached_energy.duplicate()
	if items.is_empty(): return []
	return [{"id":"a_sacrifice_own","title":"可弃置 1 张自身能量，再弃置对手 1 张能量","items":items,"min_select":0,"max_select":1,"force_confirm":true,"allow_cancel":true}]
func build_ucis_followup_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if ctx.get("a_sacrifice_own",[]).is_empty(): return []
	var items: Array=state.players[1-card.owner_index].active_pokemon.attached_energy.duplicate()
	if items.is_empty(): return []
	return [{"id":"a_sacrifice_opponent","remove_energy":true,"title":"选择弃置的对手能量","items":items,"min_select":1,"max_select":1,"allow_cancel":false}]
func execute_attack(attacker: PokemonSlot,defender: PokemonSlot,index: int,state: GameState) -> void:
	if not applies_to_attack_index(index): return
	var ctx:=get_attack_interaction_context()
	if ctx.get("a_sacrifice_own",[]).is_empty(): return
	var own: CardInstance=ctx.a_sacrifice_own[0]
	if own not in attacker.attached_energy: return
	attacker.attached_energy.erase(own); state.players[own.owner_index].discard_card(own)
	_record_attack_effect_discarded_attached_energy(attacker,own,state)
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	if processor.is_attack_effect_prevented_by_defender_ability(attacker,defender,state): return
	for energy: CardInstance in ctx.get("a_sacrifice_opponent",[]):
		if energy in defender.attached_energy:
			defender.attached_energy.erase(energy); state.players[energy.owner_index].discard_card(energy)
			_record_attack_effect_discarded_attached_energy(defender,energy,state)
