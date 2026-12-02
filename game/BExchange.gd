extends BaseEffect
var rule: String
func _init(kind: String) -> void: rule=kind

func replacements(card: CardInstance,state: GameState) -> Array:
	var result: Array=[]
	for other: CardInstance in (state.players[card.owner_index].discard_pile if rule=="nanu" else state.players[card.owner_index].deck):
		if rule=="nanu" and other.card_data.is_basic_pokemon() and other.card_data.energy_type=="D": result.append(other)
		if rule=="brush" and other.card_data.card_type=="Basic Energy": result.append(other)
	return result

func can_execute(card: CardInstance,state: GameState) -> bool:
	return not replacements(card,state).is_empty() and not steps(card,state).is_empty()

func steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	var items: Array=[]
	for slot: PokemonSlot in state.players[card.owner_index].get_all_pokemon():
		if rule=="nanu": items.append(slot)
		else: items.append_array(slot.attached_energy)
	if items.is_empty(): return []
	return [{"id":"b_exchange_old","title":"选择被替换的宝可梦" if rule=="nanu" else "选择被替换的能量","items":items,"min_select":1,"max_select":1,"allow_cancel":true}]

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if not ctx.has("b_exchange_old"): return []
	var items:=replacements(card,state)
	if rule=="brush": return [build_full_library_search_step("b_exchange_new","选择替换的基本能量",state.players[card.owner_index].deck,items,VISIBLE_SCOPE_OWN_FULL_DECK,0,1,{"force_confirm":true,"allow_cancel":false})]
	return [{"id":"b_exchange_new","title":"选择弃牌区的恶属性基础宝可梦","items":items,"min_select":1,"max_select":1,"allow_cancel":false}]

func execute(card: CardInstance,targets: Array,state: GameState) -> void:
	var ctx:=get_interaction_context(targets)
	if ctx.get("b_exchange_old",[]).is_empty() or ctx.get("b_exchange_new",[]).is_empty():
		if rule=="brush": state.players[card.owner_index].shuffle_deck()
		return
	var replacement: CardInstance=ctx.b_exchange_new[0]
	if replacement not in replacements(card,state): return
	var player:=state.players[card.owner_index]
	if rule=="nanu":
		var slot: PokemonSlot=ctx.b_exchange_old[0]
		if slot not in player.get_all_pokemon(): return
		var old_id:=slot.get_top_card().instance_id
		for marker: Dictionary in slot.effects:
			for key: String in ["source","top_instance_id","target_card_instance_id"]:
				if marker.get(key)==old_id: marker[key]=replacement.instance_id
		player.discard_pile.erase(replacement)
		player.discard_cards(slot.pokemon_stack)
		slot.pokemon_stack.clear()
		slot.pokemon_stack.append(replacement)
		replacement.face_up=true
		# Nanu preserves counters, special conditions, attached cards and effects.
		slot.mark_top_card_changed()
	else:
		var old: CardInstance=ctx.b_exchange_old[0]
		for slot: PokemonSlot in player.get_all_pokemon():
			var index:=slot.attached_energy.find(old)
			if index<0: continue
			player.deck.erase(replacement)
			slot.attached_energy[index]=replacement
			replacement.face_up=true
			old.face_up=false
			player.deck.append(old)
			break
		player.shuffle_deck()
