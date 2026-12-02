extends BaseEffect
var rule: String
func _init(kind: String) -> void: rule=kind

func can_use_as_stadium_action(_card: CardInstance,_state: GameState) -> bool: return rule in ["factory","forest"]

func legal(state: GameState) -> Array:
	var player:=state.players[state.current_player_index]
	var items: Array=[]
	if rule=="factory":
		for held: CardInstance in player.hand:
			if held.is_energy() and "R" in [held.card_data.energy_provides,held.card_data.energy_type]: items.append(held)
	elif rule=="forest":
		for slot: PokemonSlot in player.get_all_pokemon():
			if slot.get_energy_type()=="G" and (slot.damage_counters>0 or slot.has_any_status()): items.append(slot)
	return items

func can_execute(_card: CardInstance,state: GameState) -> bool: return not legal(state).is_empty()
func build_ucis_interaction_steps_spec_steps(_card: CardInstance,state: GameState) -> Array[Dictionary]:
	return [{"id":"b_stadium_target","title":"选择弃置的火能量" if rule=="factory" else "选择回复HP和特殊状态的草宝可梦","items":legal(state),"min_select":1,"max_select":1,"allow_cancel":true}]
func execute(card: CardInstance,targets: Array,state: GameState) -> void:
	var selected: Array=get_interaction_context(targets).get("b_stadium_target",[])
	if selected.size()!=1 or selected[0] not in legal(state): return
	var player:=state.players[state.current_player_index]
	if rule=="factory":
		player.hand.erase(selected[0])
		player.discard_card(selected[0])
		_draw_cards_with_log(state,state.current_player_index,3,card,"stadium")
	elif rule=="forest":
		selected[0].heal(60,state)
		selected[0].clear_all_status()

func get_knockout_prize_modifier(slot: PokemonSlot,state: GameState) -> int:
	if rule!="market" or slot.get_energy_type()!="D": return 0
	var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
	for energy: CardInstance in slot.attached_energy:
		var types:=processor.get_energy_types(energy,state)
		if "D" in types or "ANY" in types: return -1
	return 0
