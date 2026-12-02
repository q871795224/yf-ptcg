extends BaseEffect
var count: int
var mode: String

func _init(amount: int,kind: String) -> void: count=amount; mode=kind

func can_execute(card: CardInstance,state: GameState) -> bool: return not state.players[card.owner_index].deck.is_empty()

func source_slot(card: CardInstance,state: GameState) -> PokemonSlot:
	for target: PokemonSlot in state.players[card.owner_index].get_all_pokemon():
		if target.get_top_card()==card: return target
	return null

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	var items: Array=state.players[card.owner_index].deck.slice(0,count)
	return [{"id":"b_mill_view","title":"查看即将弃置的牌库上方卡牌","items":items,"min_select":0,"max_select":0,"force_confirm":true,"allow_cancel":false,"visible_scope":"own_deck_top"}]

func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if not ctx.has("b_mill_view"): return []
	var player:=state.players[card.owner_index]
	var top:=player.deck.slice(0,count)
	if mode=="top_basic" and not top.is_empty() and top[0].card_data.card_type=="Basic Energy":
		return [{"id":"b_mill_target","title":"选择接收基本能量的宝可梦","items":player.get_all_pokemon(),"min_select":1,"max_select":1,"allow_cancel":false}]
	if mode=="discard_basic":
		var energy: Array=[]
		for item: CardInstance in player.discard_pile+top:
			if item.card_data.card_type=="Basic Energy": energy.append(item)
		if not energy.is_empty(): return [{"id":"b_mill_energy","title":"选择弃牌区的基本能量","items":energy,"min_select":1,"max_select":1,"allow_cancel":false}]
	return []

func execute(card: CardInstance,contexts: Array,state: GameState) -> void:
	var player:=state.players[card.owner_index]
	var source:=source_slot(card,state)
	var ctx:=get_interaction_context(contexts)
	var top:=player.deck.slice(0,count)
	for item: CardInstance in top:
		player.deck.erase(item)
		player.discard_card(item)
	if mode=="fire_self":
		for item: CardInstance in top:
			if item not in player.discard_pile or not item.is_energy() or item.card_data.energy_type!="R": continue
			player.discard_pile.erase(item)
			source.attached_energy.append(item)
	elif mode=="top_basic" and not ctx.get("b_mill_target",[]).is_empty():
		var item: CardInstance=top[0]
		var target: PokemonSlot=ctx.b_mill_target[0]
		if item in player.discard_pile and item.card_data.card_type=="Basic Energy" and target in player.get_all_pokemon():
			player.discard_pile.erase(item)
			target.attached_energy.append(item)
	elif mode=="discard_basic" and not ctx.get("b_mill_energy",[]).is_empty():
		var item: CardInstance=ctx.b_mill_energy[0]
		if item in player.discard_pile and item.card_data.card_type=="Basic Energy":
			player.discard_pile.erase(item)
			source.attached_energy.append(item)
