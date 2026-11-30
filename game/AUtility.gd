extends BaseEffect
var rule: String
var amount: int
func _init(kind: String,value:=0) -> void: rule=kind; amount=value

func build_ucis_attack_interaction_steps_spec_steps(_card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
	if rule!="optional_stadium" or state.stadium_card==null: return []
	return [{"id":"a_discard_stadium","title":"是否弃置竞技场？","items":[state.stadium_card],"min_select":0,"max_select":1,"force_confirm":true,"allow_cancel":true}]

func execute(card: CardInstance,_targets: Array,state: GameState) -> void:
	if rule=="devolve":
		var processor=state.shared_turn_flags.get("_draw_effect_processor")
		for target: PokemonSlot in state.players[1-card.owner_index].get_all_pokemon():
			if target.pokemon_stack.size()<=1: continue
			var removed: CardInstance=target.pokemon_stack.pop_back()
			state.players[1-card.owner_index].hand.append(removed)
			target.mark_top_card_changed()
			processor.clear_evolution_effects(target,state)
			if not processor.preserves_evolution_status(state): target.clear_all_status()

func execute_attack(attacker: PokemonSlot,defender: PokemonSlot,index: int,state: GameState) -> void:
	if not applies_to_attack_index(index): return
	var owner:=attacker.get_top_card().owner_index
	var processor=state.shared_turn_flags.get("_draw_effect_processor")
	match rule:
		"draw_opponent": _draw_cards_with_log(state,1-owner,amount,attacker.get_top_card(),"attack")
		"coin_draw":
			if processor.coin_flipper.flip(): _draw_cards_with_log(state,owner,amount,attacker.get_top_card(),"attack")
		"return_self_energy":
			state.players[owner].hand.append_array(attacker.attached_energy)
			attacker.attached_energy.clear()
		"mill_accelerate":
			var p:=state.players[owner]
			for n in mini(amount,p.deck.size()):
				var card: CardInstance=p.deck.pop_front()
				card.face_up=true
				if card.is_energy(): attacker.attached_energy.append(card)
				else: p.discard_pile.append(card)
		"optional_stadium":
			if state.stadium_card in get_attack_interaction_context().get("a_discard_stadium",[]):
				state.players[state.stadium_owner_index].discard_pile.append(state.stadium_card)
				state.stadium_card=null; state.stadium_owner_index=-1
		"discard_active_attachments":
			for target: PokemonSlot in [attacker,defender]:
				if target==defender and processor.is_attack_effect_prevented_by_defender_ability(attacker,target,state): continue
				var p:=state.players[target.get_top_card().owner_index]
				for energy: CardInstance in target.attached_energy.duplicate():
					target.attached_energy.erase(energy); p.discard_pile.append(energy)
					_record_attack_effect_discarded_attached_energy(target,energy,state)
				for tool: CardInstance in target.get_attached_tools().duplicate(): target.remove_attached_tool(tool); p.discard_pile.append(tool)
		"heal_fairy":
			for target: PokemonSlot in state.players[owner].get_all_pokemon():
				if target.get_energy_type()=="Y": target.heal(amount,state)
		"clear_defender_status":
			if not processor.is_attack_effect_prevented_by_defender_ability(attacker,defender,state): defender.clear_all_status()
		"transfer_self_counters":
			if processor.is_attack_effect_prevented_by_defender_ability(attacker,defender,state): return
			var counters:=attacker.damage_counters
			attacker.damage_counters=0
			_mark_attack_damage_counter_placement(defender,state)
			defender.damage_counters+=counters
		"shell": attacker.effects.append({"type":"reduce_damage_next_turn","amount":0,"a_shell":amount,"turn":state.turn_number,"source":attacker.get_top_card().instance_id})
