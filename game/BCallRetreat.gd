extends "AZoneEffect.gd"
func _init() -> void: super("deck","bench",3,{"card_type":["Pokemon"],"basic":true})
func build_ucis_followup_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if ctx.get("a_zone_cards",[]).is_empty(): return []
	var items: Array=[]
	items.append_array(state.players[card.owner_index].bench)
	items.append_array(ctx.a_zone_cards)
	return [{"id":"b_call_switch","title":"可选择换上战斗场的宝可梦","items":items,"min_select":0,"max_select":1,"force_confirm":true,"allow_cancel":false}]
func execute_attack(attacker: PokemonSlot,defender: PokemonSlot,index: int,state: GameState) -> void:
	if not applies_to_attack_index(index): return
	var ctx:=get_attack_interaction_context()
	resolve(attacker.get_top_card(),state,ctx)
	if ctx.get("b_call_switch",[]).is_empty(): return
	var chosen: Variant=ctx.b_call_switch[0]
	for slot: PokemonSlot in state.players[attacker.get_top_card().owner_index].bench:
		if chosen==slot or chosen==slot.get_top_card():
			_switch_active_with_bench(state,attacker.get_top_card().owner_index,slot,"b_call_retreat")
			break
