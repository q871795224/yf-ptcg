extends BaseEffect
var rule: String
var opposing_stage: String
func _init(kind: String,required_opposing_stage: String="") -> void:
	rule=kind
	opposing_stage=required_opposing_stage

func can_execute(card: CardInstance,state: GameState) -> bool:
	var p:=state.players[card.owner_index]
	if opposing_stage!="":
		var target:=state.players[1-card.owner_index].active_pokemon
		if target==null or target.get_card_data().stage!=opposing_stage: return false
	if rule=="draw_four": return not p.deck.is_empty()
	if rule=="sophocles": return p.hand.size()-int(card in p.hand)>=2
	if rule=="lana":
		for target: PokemonSlot in p.get_all_pokemon():
			if target.damage_counters>0 and has_water(target,state) and state.shared_turn_flags["_draw_effect_processor"].can_heal_pokemon(target,state): return true
		return false
	return true

func has_water(target: PokemonSlot,state: GameState) -> bool:
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	for energy: CardInstance in target.attached_energy:
		var types:=processor.get_energy_types(energy,state)
		if "W" in types or "ANY" in types: return true
	return false

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	if rule!="sophocles": return []
	var items: Array=[]
	for candidate: CardInstance in state.players[card.owner_index].hand:
		if candidate!=card: items.append(candidate)
	return [{"id":"a_trainer_discard","title":"选择弃置的 2 张手牌","items":items,"min_select":2,"max_select":2,"allow_cancel":true}]

func execute(card: CardInstance,targets: Array,state: GameState) -> void:
	var owner:=card.owner_index
	var p:=state.players[owner]
	match rule:
		"draw_four":
			_draw_cards_with_log(state,owner,4,card,"trainer")
		"kukui":
			_draw_cards_with_log(state,owner,2,card,"trainer")
			state.shared_turn_flags["a_kukui"]={"turn":state.turn_number,"owner":owner}
		"breeder":
			_draw_cards_with_log(state,owner,2,card,"trainer")
			if p.active_pokemon!=null: p.active_pokemon.heal(20,state)
		"sophocles":
			for chosen: CardInstance in get_interaction_context(targets).get("a_trainer_discard",[]):
				if chosen in p.hand: p.hand.erase(chosen); p.discard_card(chosen)
			_draw_cards_with_log(state,owner,4,card,"trainer")
		"hala", "ilima", "let_loose":
			var sides: Array=[owner] if rule=="hala" else [owner,1-owner]
			for side: int in sides:
				var player:=state.players[side]
				player.deck.append_array(player.hand)
				player.hand.clear()
				player.shuffle_deck()
				var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
				var count:=7 if rule=="hala" and processor._get_bound_game_state_machine().gx_used[owner] else 4
				if rule=="ilima": count=6 if processor.coin_flipper.flip() else 3
				_draw_cards_with_log(state,side,count,card,"trainer")
		"lana":
			for target: PokemonSlot in p.get_all_pokemon():
				if has_water(target,state): target.heal(50,state)
