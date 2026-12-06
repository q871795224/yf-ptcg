extends BaseEffect
func prize_steps(card: CardInstance,state: GameState,facedown: bool) -> Array[Dictionary]:
	# This optional Ability triggers in the Prize zone, before the card enters the hand.
	if card.owner_index!=state.current_player_index or not facedown or preload("res://scripts/engine/BenchLimitHelper.gd").is_bench_full(state,state.players[card.owner_index]): return []
	return [{"id":"b_jirachi_use","title":"对星许愿 · 将基拉祈放于备战区并额外拿1张奖赏？","items":[true,false],"labels":["使用特性","不使用"],"min_select":1,"max_select":1,"allow_cancel":false}]
func execute_attack(attacker: PokemonSlot,defender: PokemonSlot,index: int,state: GameState) -> void:
	if not applies_to_attack_index(index): return
	_apply_special_status(attacker,"asleep",state)
	var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
	if processor.is_attack_effect_prevented_by_defender_ability(attacker,defender,state): return
	defender.effects.append({"type":"b_doom_dream","turn":state.turn_number+1,"top_instance_id":defender.get_top_card().instance_id})
