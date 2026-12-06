extends BaseEffect
func can_execute(card: CardInstance,state: GameState) -> bool:
	return not preload("res://scripts/engine/BenchLimitHelper.gd").is_bench_full(state,state.players[card.owner_index])
func execute(card: CardInstance,_targets: Array,state: GameState) -> void:
	var slot:=PokemonSlot.new()
	slot.pokemon_stack.append(card)
	slot.turn_played=state.turn_number
	state.players[card.owner_index].bench.append(slot)
func can_use_ability(slot: PokemonSlot,state: GameState) -> bool:
	return state.phase==GameState.GamePhase.MAIN and state.current_player_index==slot.get_top_card().owner_index
func execute_ability(slot: PokemonSlot,_index: int,_targets: Array,state: GameState) -> void:
	var player:=state.players[slot.get_top_card().owner_index]
	player.discard_cards(slot.pokemon_stack)
	player.discard_cards(slot.attached_energy)
	player.discard_cards(slot.get_attached_tools())
	if player.active_pokemon==slot:
		preload("res://scripts/engine/BattleFieldTransitionService.gd").remove_active(state,player.player_index,slot,"fossil_discard")
		var machine: GameStateMachine=state.shared_turn_flags["_draw_effect_processor"]._get_bound_game_state_machine()
		machine._knockout_return_to_main=true
	else: player.bench.erase(slot)
	var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
	processor._get_bound_game_state_machine()._request_empty_active_replacement_if_needed()
