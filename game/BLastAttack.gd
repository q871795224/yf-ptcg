extends "ACopyAttack.gd"
func last_option(card: CardInstance,state: GameState) -> Dictionary:
	var record: Dictionary=state.shared_turn_flags.get("b_last_attack",{})
	if record.get("side")==1-card.owner_index and record.get("turn")==state.turn_number-1 and not bool(record.get("attack",{}).get("is_gx_attack",false)): return record.get("option",{})
	return {}
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
	var option:=last_option(card,state)
	if option.is_empty(): return []
	return [{"id":STEP_ID,"title":"仿效上个对手回合最后使用的招式","items":[option],"labels":[str(option.attack.name)],"min_select":1,"max_select":1,"allow_cancel":true,"ucis_context_name":"ATTACK","ucis_option_type_name":"ATTACK"}]
func _is_legal_selected_option(option: Dictionary,attacker: PokemonSlot,state: GameState) -> bool:
	return not option.is_empty() and option==last_option(attacker.get_top_card(),state)
