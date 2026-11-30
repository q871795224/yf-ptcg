extends BaseEffect
func can_execute(card: CardInstance,state: GameState) -> bool: return state.players[card.owner_index].bench.size()>3
func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	return [{"id":"a_culling_keep","title":"选择保留的 3 只备战宝可梦","items":state.players[card.owner_index].bench.duplicate(),"min_select":3,"max_select":3,"allow_cancel":true}]
func execute(card: CardInstance,contexts: Array,state: GameState) -> void:
	var kept: Array=get_interaction_context(contexts).get("a_culling_keep",[])
	if kept.size()!=3: return
	var p:=state.players[card.owner_index]
	for target: PokemonSlot in p.bench.duplicate():
		if target in kept: continue
		p.bench.erase(target)
		p.discard_pile.append_array(target.pokemon_stack)
		p.discard_pile.append_array(target.attached_energy)
		p.discard_pile.append_array(target.get_attached_tools())
