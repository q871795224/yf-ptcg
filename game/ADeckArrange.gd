extends BaseEffect
var count: int
var mode: String
func _init(top_count: int,operation:="order") -> void: count=top_count; mode=operation

func can_execute(card: CardInstance,state: GameState) -> bool:
	return not state.players[card.owner_index].deck.is_empty() or mode=="hiker" and not state.players[1-card.owner_index].deck.is_empty()

func steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	if mode=="hiker":
		var items: Array=[]
		var labels: Array[String]=[]
		for side: int in [card.owner_index,1-card.owner_index]:
			if not state.players[side].deck.is_empty(): items.append(side==card.owner_index); labels.append("自己的牌库" if side==card.owner_index else "对手的牌库")
		return [{"id":"a_arrange_side","title":"选择查看的牌库","items":items,"labels":labels,"min_select":1,"max_select":1,"allow_cancel":true}]
	var top: Array=state.players[card.owner_index].deck.slice(0,count)
	if top.is_empty(): return []
	if mode=="keep_then_discard":
		return [{"id":"a_arrange_keep","title":"选择加入手牌的卡牌","items":top,"min_select":1,"max_select":1,"force_confirm":true,"allow_cancel":false,"visible_scope":"own_deck_top"}]
	if mode=="order_or_shuffle": return [{"id":"a_arrange_peek","title":"查看牌库上方的卡牌","items":top,"min_select":0,"max_select":0,"force_confirm":true,"allow_cancel":false,"visible_scope":"own_deck_top"}]
	return [order_step(top)]

func order_step(items: Array) -> Dictionary:
	return {"id":"a_arrange_order","title":"依次选择卡牌，第一张放在牌库最上方","items":items,"min_select":items.size(),"max_select":items.size(),"force_confirm":true,"allow_cancel":false,"visible_scope":"deck_top"}

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]: return steps(card,state)

func followups(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if mode=="hiker" and not ctx.get("a_arrange_side",[]).is_empty():
		var side:=card.owner_index if ctx.a_arrange_side[0] else 1-card.owner_index
		var top: Array=state.players[side].deck.slice(0,count)
		return [{"id":"a_arrange_top","title":"选择一张放回牌库最上方","items":top,"min_select":mini(1,top.size()),"max_select":mini(1,top.size()),"force_confirm":true,"allow_cancel":false,"visible_scope":"deck_top"}]
	if mode=="order_or_shuffle":
		if ctx.has("a_arrange_mode"):
			if ctx.a_arrange_mode==[true]: return [order_step(state.players[card.owner_index].deck.slice(0,count))]
		elif ctx.has("a_arrange_peek"):
			return [{"id":"a_arrange_mode","title":"重新排列，还是重洗牌库？","items":[true,false],"labels":["重新排列上方卡牌","重洗整个牌库"],"min_select":1,"max_select":1,"allow_cancel":false}]
	return []

func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)
func build_ucis_followup_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)

func resolve(card: CardInstance,state: GameState,ctx: Dictionary) -> void:
	var player:=state.players[card.owner_index]
	if mode=="keep_then_discard":
		var selected: Array=ctx.get("a_arrange_keep",[])
		var top: Array=player.deck.slice(0,count)
		if selected.size()!=1 or selected[0] not in top: return
		for taken: CardInstance in top:
			player.deck.erase(taken)
			taken.face_up=true
			if taken==selected[0]: player.hand.append(taken)
			else: player.discard_card(taken)
		return
	if mode=="hiker":
		if ctx.get("a_arrange_side",[]).is_empty() or ctx.get("a_arrange_top",[]).is_empty(): return
		player=state.players[card.owner_index if ctx.a_arrange_side[0] else 1-card.owner_index]
		var chosen: CardInstance=ctx.a_arrange_top[0]
		if chosen not in player.deck.slice(0,count): return
		player.deck.erase(chosen); player.shuffle_deck(); player.deck.push_front(chosen)
	elif mode=="order_or_shuffle" and ctx.get("a_arrange_mode",[])==[false]: player.shuffle_deck()
	else:
		var ordered: Array=ctx.get("a_arrange_order",[])
		var top: Array=player.deck.slice(0,count)
		if ordered.size()!=top.size(): return
		for chosen: CardInstance in ordered:
			if chosen not in top: return
		for chosen: CardInstance in ordered: player.deck.erase(chosen)
		for i in range(ordered.size()-1,-1,-1): player.deck.push_front(ordered[i])

func execute(card: CardInstance,contexts: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(contexts))
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context())
