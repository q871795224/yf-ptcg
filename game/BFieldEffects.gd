extends BaseEffect
var rule: String
func _init(kind: String) -> void: rule=kind

func preserves_opponent_trainer_choices() -> bool: return rule=="cyrus"

func candidates(card: CardInstance,state: GameState) -> Array:
	var all: Array=[]
	for player: PlayerState in state.players: all.append_array(player.get_all_pokemon())
	if rule=="shady": return all.filter(func(slot: PokemonSlot): return slot.damage_counters>0)
	return all

func can_execute(card: CardInstance,state: GameState) -> bool:
	if rule=="shady": return not candidates(card,state).is_empty()
	if rule=="cyrus":
		var active:=state.players[card.owner_index].active_pokemon
		return active!=null and active.get_energy_type() in ["W","M"] and state.players[1-card.owner_index].bench.size()>2
	if rule=="lusamine": return state.players[1-card.owner_index].prizes.size()==3
	return true

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	if rule=="shady": return [{"id":"b_counter_source","title":"选择移出1个伤害指示物的宝可梦","items":candidates(card,state),"min_select":1,"max_select":1,"allow_cancel":true}]
	if rule=="cyrus":
		var side:=1-card.owner_index
		return [{"id":"b_cyrus_keep","title":"选择留在备战区的2只宝可梦","items":state.players[side].bench.duplicate(),"min_select":mini(2,state.players[side].bench.size()),"max_select":mini(2,state.players[side].bench.size()),"chooser_player_index":side,"allow_cancel":false}]
	return []

func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if rule!="shady" or ctx.get("b_counter_source",[]).is_empty(): return []
	var items: Array=[]
	for player: PlayerState in state.players: items.append_array(player.get_all_pokemon())
	items.erase(ctx.b_counter_source[0])
	return [{"id":"b_counter_dest","title":"选择接收1个伤害指示物的其他宝可梦","items":items,"min_select":1,"max_select":1,"allow_cancel":false}]

func execute(card: CardInstance,targets: Array,state: GameState) -> void:
	var ctx:=get_interaction_context(targets)
	if rule=="lusamine":
		state.shared_turn_flags.b_lusamine={"owner":card.owner_index,"turn":state.turn_number+1}
	elif rule=="shady":
		if ctx.get("b_counter_source",[]).is_empty() or ctx.get("b_counter_dest",[]).is_empty(): return
		var source: PokemonSlot=ctx.b_counter_source[0]
		var dest: PokemonSlot=ctx.b_counter_dest[0]
		if source not in candidates(card,state) or source==dest: return
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		var actor: PokemonSlot
		for slot: PokemonSlot in state.players[card.owner_index].get_all_pokemon():
			if slot.get_top_card()==card: actor=slot
		if actor==null or processor.prevents_counter_placement(actor,dest,state): return
		source.damage_counters-=10
		dest.damage_counters+=10
	elif rule=="cyrus":
		var opponent:=state.players[1-card.owner_index]
		var kept: Array=ctx.get("b_cyrus_keep",[])
		if kept.size()!=mini(2,opponent.bench.size()): return
		for slot: PokemonSlot in opponent.bench.duplicate():
			if slot in kept: continue
			var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
			if processor.is_protected_from_opponent_hand_trainer_effect(slot,card,state): continue
			var cards: Array=slot.pokemon_stack.duplicate()
			cards.append_array(slot.attached_energy)
			cards.append_array(slot.get_attached_tools())
			for moved: CardInstance in cards:
				moved.face_up=false
				opponent.deck.append(moved)
			opponent.bench.erase(slot)
		opponent.shuffle_deck()
