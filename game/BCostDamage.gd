extends BaseEffect
## Variable costs are chosen first, then paid once before attack damage.
var kind: String
var bonus: int
var maximum: int
var filter: String
var targeted_damage: int
var paid: Dictionary={}

func _init(operation: String,per_card: int,limit:=60,criteria:="",target_damage:=0) -> void:
	kind=operation; bonus=per_card; maximum=limit; filter=criteria; targeted_damage=target_damage

func candidates(card: CardInstance,state: GameState) -> Array:
	var player:=state.players[card.owner_index]
	var items: Array=[]
	if kind in ["hand","reveal"]:
		for held: CardInstance in player.hand:
			if held==card: continue
			if filter=="Trainer" and held.card_data.card_type not in ["Item","Tool","Supporter","Stadium"]: continue
			if filter=="Item" and held.card_data.card_type!="Item": continue
			if kind=="reveal" and held.get_name()!=filter: continue
			items.append(held)
	elif kind=="bench": items.assign(player.bench)
	else:
		for source: PokemonSlot in player.get_all_pokemon():
			if kind=="self_energy" and source.get_top_card()!=card: continue
			for energy: CardInstance in source.attached_energy:
				if filter=="basic" and energy.card_data.card_type!="Basic Energy": continue
				items.append(energy)
	return items

func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
	var items:=candidates(card,state)
	if items.is_empty(): return []
	var steps: Array[Dictionary]=[{"id":"b_damage_cost","title":"选择给对手看的手牌" if kind=="reveal" else "选择为招式弃置的卡牌","items":items,"min_select":1 if targeted_damage>0 else 0,"max_select":mini(maximum,items.size()),"force_confirm":true,"allow_cancel":false}]
	if targeted_damage>0: steps.append({"id":"b_damage_target","title":"选择招式伤害的目标","items":state.players[1-card.owner_index].get_all_pokemon(),"min_select":1,"max_select":1,"allow_cancel":false})
	return steps

func before_attack_damage(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if not applies_to_attack_index(index): return
	var ctx:=get_attack_interaction_context()
	var legal:=candidates(attacker.get_top_card(),state)
	var player:=state.players[attacker.get_top_card().owner_index]
	var count:=0
	for selected: Variant in ctx.get("b_damage_cost",[]):
		if selected not in legal or count>=maximum: continue
		legal.erase(selected)
		if kind=="bench":
			player.bench.erase(selected)
			for card: CardInstance in selected.pokemon_stack+selected.attached_energy+selected.get_attached_tools(): player.discard_card(card)
		elif kind=="hand": _discard_cards_from_hand_with_log(state,player.player_index,[selected],attacker.get_top_card(),"attack")
		elif kind!="reveal":
			for source: PokemonSlot in player.get_all_pokemon():
				if selected in source.attached_energy:
					source.attached_energy.erase(selected)
					player.discard_card(selected)
					_record_attack_effect_discarded_attached_energy(source,selected,state)
		count+=1
	paid[attacker.get_top_card().instance_id]=count

func get_damage_bonus(attacker: PokemonSlot,_state: GameState) -> int:
	return int(paid.get(attacker.get_top_card().instance_id,0))*bonus

func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if not applies_to_attack_index(index): return
	var count:=int(paid.get(attacker.get_top_card().instance_id,0))
	if targeted_damage>0 and count>0:
		var targets: Array=get_attack_interaction_context().get("b_damage_target",[])
		if targets.size()==1:
			var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
			processor.apply_target_damage(attacker,targets[0],targeted_damage,state,index,true)
	paid.erase(attacker.get_top_card().instance_id)
