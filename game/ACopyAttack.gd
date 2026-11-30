extends AttackCopyAttack
## Reuse upstream delegation, including secondary choices, with A raw damage formulas.

func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
	var items: Array=[]
	var labels: Array[String]=[]
	for source: PokemonSlot in state.players[1-card.owner_index].get_all_pokemon():
		for i in source.get_card_data().attacks.size():
			var attack: Dictionary=source.get_card_data().attacks[i]
			items.append({"source_effect_id":source.get_card_data().effect_id,"attack_index":i,"attack":attack})
			labels.append(source.get_pokemon_name()+" · "+str(attack.name))
	if items.is_empty(): return []
	return [{"id":STEP_ID,"title":"选择对手场上的一个招式","items":items,"labels":labels,"min_select":1,"max_select":1,"allow_cancel":true,"ucis_context_name":"ATTACK","ucis_option_type_name":"ATTACK"}]

func _is_legal_selected_option(option: Dictionary,attacker: PokemonSlot,state: GameState) -> bool:
	for source: PokemonSlot in state.players[1-attacker.get_top_card().owner_index].get_all_pokemon():
		var index:=int(option.get("attack_index",-1))
		if source.get_card_data().effect_id==str(option.get("source_effect_id","")) and index>=0 and index<source.get_card_data().attacks.size() and source.get_card_data().attacks[index]==option.get("attack",{}): return true
	return false

func get_damage_bonus(attacker: PokemonSlot,state: GameState) -> int:
	var option:=_get_selected_option()
	if option.is_empty(): return 0
	var id:=str(option.source_effect_id)
	var index:=int(option.attack_index)
	var machine=_processor._get_bound_game_state_machine()
	var recipes: Array=machine.a_recipes.get(id,{}).get("attacks",[])
	if index<0 or index>=recipes.size(): return 0
	var defender:=state.players[1-attacker.get_top_card().owner_index].active_pokemon
	var raw:=preload("res://ADamage.gd").evaluate(recipes[index].damage,attacker,defender,state,_processor.coin_flipper,_processor,_processor.a_preview)
	return raw+_processor.get_attack_damage_bonus_by_id(id,index,attacker,state,[get_attack_interaction_context()],AttackCopyAttack)
