extends BaseEffect
func can_use_from_discard(card: CardInstance,state: GameState) -> bool:
	return state.phase==GameState.GamePhase.MAIN and state.current_player_index==card.owner_index and card in state.players[card.owner_index].discard_pile and not preload("res://scripts/engine/BenchLimitHelper.gd").is_bench_full(state,state.players[card.owner_index])
func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	var items: Array=[]
	for energy: CardInstance in state.players[card.owner_index].discard_pile:
		if energy.card_data.card_type=="Basic Energy" and energy.card_data.energy_provides=="D": items.append(energy)
	if items.is_empty(): return []
	return [{"id":"a_revival_energy","title":"复原 · 选择附着的恶能量","items":items,"min_select":1,"max_select":1,"allow_cancel":true}]
func execute_from_discard(card: CardInstance,contexts: Array,state: GameState) -> void:
	if not can_use_from_discard(card,state): return
	var p:=state.players[card.owner_index]
	p.discard_pile.erase(card)
	card.face_up=true
	var slot:=PokemonSlot.new()
	slot.pokemon_stack.append(card); slot.turn_played=state.turn_number
	p.bench.append(slot)
	for energy: CardInstance in get_interaction_context(contexts).get("a_revival_energy",[]):
		if energy in p.discard_pile and energy.card_data.card_type=="Basic Energy" and energy.card_data.energy_provides=="D": p.discard_pile.erase(energy); energy.face_up=true; slot.attached_energy.append(energy); break
