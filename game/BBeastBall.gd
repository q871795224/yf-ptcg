extends BaseEffect
func legal(card: CardInstance,state: GameState) -> Array:
	return state.players[card.owner_index].prizes.filter(func(prize: CardInstance): return not prize.face_up and prize.card_data.is_ultra_beast())
func can_execute(card: CardInstance,state: GameState) -> bool:
	return state.players[card.owner_index].prizes.any(func(prize: CardInstance): return not prize.face_up)
func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	var hidden:=state.players[card.owner_index].prizes.filter(func(prize: CardInstance): return not prize.face_up)
	return [{"id":"b_beast_prize","title":"查看反面奖赏卡，可选择1张究极异兽与究极球互换","items":legal(card,state),"card_items":hidden,"min_select":0,"max_select":mini(1,legal(card,state).size()),"force_confirm":true,"allow_cancel":false,"visible_scope":"own_prizes"}]
func execute(card: CardInstance,targets: Array,state: GameState) -> void:
	var player:=state.players[card.owner_index]
	var selected: Array=get_interaction_context(targets).get("b_beast_prize",[])
	if selected.size()==1 and selected[0] in legal(card,state):
		var chosen: CardInstance=selected[0]
		var index:=player.get_prize_layout().find(chosen)
		player.prizes[player.prizes.find(chosen)]=card
		player.prize_layout[index]=card
		card.face_up=false
		chosen.face_up=true
		player.hand.append(chosen)
	var hidden: Array=[]
	var positions: Array=[]
	for i in player.get_prize_layout().size():
		var prize: CardInstance=player.get_prize_at_slot(i)
		if prize!=null and not prize.face_up: positions.append(i); hidden.append(prize)
	player.shuffle_cards(hidden,"beast_ball_prizes")
	for i in positions.size(): player.prize_layout[positions[i]]=hidden[i]
