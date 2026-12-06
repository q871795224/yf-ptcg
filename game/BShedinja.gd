extends BaseEffect
func is_life_vessel() -> bool: return true
func source(card: CardInstance,state: GameState) -> PokemonSlot:
	for slot: PokemonSlot in state.players[card.owner_index].get_all_pokemon():
		if slot.get_top_card()==card: return slot
	return null
func legal(card: CardInstance,state: GameState) -> Array:
	var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
	var machine=processor._get_bound_game_state_machine()
	return state.players[card.owner_index].get_all_pokemon().filter(func(slot: PokemonSlot): return slot!=source(card,state) and machine.rule_validator.can_attach_tool(state,card.owner_index,slot,processor))
func can_execute(card: CardInstance,state: GameState) -> bool: return not legal(card,state).is_empty()
func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	return [{"id":"b_shedinja_target","title":"选择附着生命容器的宝可梦","items":legal(card,state),"min_select":1,"max_select":1,"allow_cancel":true}]
func execute(card: CardInstance,targets: Array,state: GameState) -> void:
	var chosen: Array=get_interaction_context(targets).get("b_shedinja_target",[])
	if chosen.size()!=1 or chosen[0] not in legal(card,state): return
	var slot:=source(card,state)
	if slot==null: return
	var player:=state.players[card.owner_index]
	player.discard_cards(slot.attached_energy)
	player.discard_cards(slot.get_attached_tools())
	for other: CardInstance in slot.pokemon_stack:
		if other!=card: player.discard_card(other)
	var was_active:=slot==player.active_pokemon
	if was_active: preload("res://scripts/engine/BattleFieldTransitionService.gd").remove_active(state,card.owner_index,slot,"shedinja_life_vessel")
	else: player.bench.erase(slot)
	slot.pokemon_stack.clear()
	slot.attached_energy.clear()
	slot.attached_tools.clear()
	chosen[0].attached_tools.append(card)
	if was_active:
		var machine: GameStateMachine=state.shared_turn_flags["_draw_effect_processor"]._get_bound_game_state_machine()
		machine._knockout_return_to_main=true
		machine._request_empty_active_replacement_if_needed()
