extends BaseEffect
var delegate: BaseEffect
var cost: int
var filters: Dictionary
var destination: String

func _init(effect: BaseEffect,count:=2,card_filter: Dictionary={},cost_destination:="discard") -> void:
	delegate=effect; cost=count; filters=card_filter; destination=cost_destination

func candidates(card: CardInstance,state: GameState) -> Array[CardInstance]:
	var result: Array[CardInstance]=[]
	for held: CardInstance in state.players[card.owner_index].hand:
		if held==card: continue
		if filters.has("card_type") and held.card_data.card_type not in filters.card_type: continue
		if filters.has("type") and filters.type not in [held.card_data.energy_type,held.card_data.energy_provides]: continue
		result.append(held)
	return result

func can_execute(card: CardInstance,state: GameState) -> bool:
	return candidates(card,state).size()>=cost and delegate.can_execute(card,state)
func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	var items:=candidates(card,state)
	var title:="选择放入放逐区的 %d 张手牌" if destination=="lost" else "选择弃置的 %d 张手牌"
	if destination=="deck": title="选择洗回牌库的 %d 张手牌"
	return [{"id":"a_discard_cost","title":title % cost,"items":items,"min_select":cost,"max_select":cost,"allow_cancel":true}]
func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if not ctx.has("a_discard_cost"): return []
	var result:=delegate.get_interaction_steps(card,state)
	result.append_array(delegate.get_followup_interaction_steps(card,state,ctx))
	return result
func execute(card: CardInstance,targets: Array,state: GameState) -> void:
	var selected: Array[CardInstance]=[]
	selected.assign(get_interaction_context(targets).get("a_discard_cost",[]))
	var legal:=candidates(card,state)
	if selected.size()!=cost or selected.any(func(held: CardInstance): return held not in legal): return
	if destination in ["lost","deck"]:
		var player:=state.players[card.owner_index]
		for held: CardInstance in selected:
			player.remove_from_hand(held)
			held.face_up=destination=="lost"
			if destination=="lost": player.lost_zone.append(held)
			else: player.deck.append(held)
		if destination=="deck": player.shuffle_deck()
	else:
		_discard_cards_from_hand_with_log(state,card.owner_index,selected,card,"trainer")
	delegate.execute(card,targets,state)
