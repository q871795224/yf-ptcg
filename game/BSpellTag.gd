extends BaseEffect
func build_ucis_knockout_interaction_steps_spec_steps(holder: PokemonSlot,state: GameState) -> Array[Dictionary]:
	if holder.get_energy_type()!="P": return []
	var items:=state.players[1-holder.get_top_card().owner_index].get_all_pokemon()
	if items.is_empty(): return []
	return [{"id":"b_spell_counters","title":"咒术之符 · 分配4个伤害指示物","ui_mode":"counter_distribution","items":[],"target_items":items,"total_counters":4,"min_select":4,"max_select":4,"allow_cancel":false}]
func resolve_attack_damage_knockout(holder: PokemonSlot,state: GameState,ctx: Dictionary={}) -> void:
	var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
	for entry: Dictionary in ctx.get("b_spell_counters",[]):
		var target: PokemonSlot=entry.get("target")
		if target==null or target not in state.players[1-holder.get_top_card().owner_index].get_all_pokemon(): continue
		if not processor.prevents_counter_placement(holder,target,state): target.damage_counters+=int(entry.amount)
