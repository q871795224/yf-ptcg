extends BaseEffect
var kind: String
var bonus: int
var energy_type: String
var paid: Dictionary={}
func _init(cost: String,extra: int,type:="") -> void: kind=cost; bonus=extra; energy_type=type

func legal_tools(card: CardInstance,state: GameState) -> Array:
	var items: Array=[]
	for target: PokemonSlot in state.players[card.owner_index].get_all_pokemon(): items.append_array(target.get_attached_tools())
	return items

func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
	if kind=="typed_energy": return []
	if kind=="tools":
		var items:=legal_tools(card,state)
		if items.is_empty(): return []
		return [{"id":"a_power_cost","title":"选择弃置的宝可梦道具","items":items,"min_select":0,"max_select":items.size(),"force_confirm":true,"allow_cancel":true}]
	return [{"id":"a_power_cost","title":"弃置全部能量，追加 %d 点伤害？" % bonus,"items":[true,false],"labels":["弃置能量并追加伤害","保留能量"],"min_select":1,"max_select":1,"allow_cancel":true}]

func energy_cards(attacker: PokemonSlot,state: GameState) -> Array:
	var result: Array=[]
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	for energy: CardInstance in attacker.attached_energy:
		var types:=processor.get_energy_types(energy,state)
		if kind=="all_energy" or energy_type in types or "ANY" in types: result.append(energy)
	return result

func before_attack_damage(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if not applies_to_attack_index(index): return
	var context:=get_attack_interaction_context()
	var units:=0
	if kind=="tools":
		var legal:=legal_tools(attacker.get_top_card(),state)
		for tool: CardInstance in context.get("a_power_cost",[]):
			if tool not in legal: continue
			for target: PokemonSlot in state.players[attacker.get_top_card().owner_index].get_all_pokemon():
				if tool in target.get_attached_tools(): target.remove_attached_tool(tool); state.players[tool.owner_index].discard_pile.append(tool); units+=1
	elif kind=="typed_energy" or context.get("a_power_cost",[])==[true]:
		var cards:=energy_cards(attacker,state)
		units=cards.size() if kind=="typed_energy" else 1
		for energy: CardInstance in cards:
			attacker.attached_energy.erase(energy)
			state.players[energy.owner_index].discard_pile.append(energy)
			_record_attack_effect_discarded_attached_energy(attacker,energy,state)
	paid[attacker.get_top_card().instance_id]=units

func get_damage_bonus(attacker: PokemonSlot,state: GameState) -> int:
	if paid.has(attacker.get_top_card().instance_id): return int(paid[attacker.get_top_card().instance_id])*bonus
	return energy_cards(attacker,state).size()*bonus if kind=="typed_energy" else 0

func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,_state: GameState) -> void:
	if applies_to_attack_index(index): paid.erase(attacker.get_top_card().instance_id)
