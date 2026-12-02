extends BaseEffect
func legal(card: CardInstance,state: GameState) -> Array:
	return state.players[1-card.owner_index].get_all_pokemon().filter(func(slot: PokemonSlot): return slot.get_card_data().mechanic in ["GX","EX"])
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
	var items:=legal(card,state)
	if items.is_empty(): return []
	return [{"id":"b_hoopa_hits","title":"向对手的GX或EX宝可梦分配6次30点伤害","ui_mode":"counter_distribution","items":[],"target_items":items,"total_counters":6,"min_select":6,"max_select":6,"allow_cancel":true}]
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if not applies_to_attack_index(index): return
	var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
	for entry: Dictionary in get_attack_interaction_context().get("b_hoopa_hits",[]):
		if entry.get("target") in legal(attacker.get_top_card(),state): processor.apply_target_damage(attacker,entry.target,int(entry.amount)*3,state,index)
