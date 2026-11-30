extends BaseEffect
var delegate: BaseEffect
var cost: int
func _init(effect: BaseEffect,count:=2) -> void: delegate=effect; cost=count
func can_execute(card: CardInstance,state: GameState) -> bool:
	return state.players[card.owner_index].hand.size()-int(card in state.players[card.owner_index].hand)>=cost and delegate.can_execute(card,state)
func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	var items: Array=state.players[card.owner_index].hand.duplicate()
	items.erase(card)
	return [{"id":"a_discard_cost","title":"选择弃置的 %d 张手牌" % cost,"items":items,"min_select":cost,"max_select":cost,"allow_cancel":true}]
func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if not ctx.has("a_discard_cost"): return []
	var result:=delegate.get_interaction_steps(card,state)
	result.append_array(delegate.get_followup_interaction_steps(card,state,ctx))
	return result
func execute(card: CardInstance,targets: Array,state: GameState) -> void:
	var selected: Array[CardInstance]=[]
	selected.assign(get_interaction_context(targets).get("a_discard_cost",[]))
	_discard_cards_from_hand_with_log(state,card.owner_index,selected,card,"trainer")
	delegate.execute(card,targets,state)
