extends RefCounted

class TransferFieldCounters extends BaseEffect:
	var maximum: int
	func _init(per_pokemon:=-1) -> void: maximum=per_pokemon
	func execute_attack(attacker: PokemonSlot,defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		if processor.is_attack_effect_prevented_by_defender_ability(attacker,defender,state) or processor.prevents_counter_placement(attacker,defender,state): return
		var total:=0
		for source: PokemonSlot in state.players[attacker.get_top_card().owner_index].get_all_pokemon():
			var moved:=source.damage_counters if maximum<0 else mini(source.damage_counters,maximum)
			source.damage_counters-=moved
			total+=moved
		if total>0: _mark_attack_damage_counter_placement(defender,state)
		defender.damage_counters+=total

class SwapCounters extends BaseEffect:
	func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
		var items:=state.players[card.owner_index].active_pokemon.attached_energy.duplicate()
		if items.is_empty(): return []
		return [{"id":"b_swap_cost","remove_energy":true,"title":"选择弃置的能量","items":items,"min_select":1,"max_select":1,"allow_cancel":false}]
	func execute_attack(attacker: PokemonSlot,defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var selected: Array=get_attack_interaction_context().get("b_swap_cost",[])
		if selected.size()!=1 or selected[0] not in attacker.attached_energy: return
		var energy: CardInstance=selected[0]
		attacker.attached_energy.erase(energy)
		state.players[energy.owner_index].discard_card(energy)
		_record_attack_effect_discarded_attached_energy(attacker,energy,state)
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		if processor.is_attack_effect_prevented_by_defender_ability(attacker,defender,state): return
		var own:=attacker.damage_counters
		attacker.damage_counters=defender.damage_counters
		defender.damage_counters=own
		_mark_attack_damage_counter_placement(defender,state)

class ExtraTurn extends BaseEffect:
	func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		state.shared_turn_flags.pending_extra_turn_player_index=attacker.get_top_card().owner_index
		state.shared_turn_flags.pending_extra_turn_turn_number=state.turn_number

class ResetPrizes extends BaseEffect:
	func execute_attack(_attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		for player: PlayerState in state.players:
			for card: CardInstance in player.prizes: card.face_up=false
			player.deck.append_array(player.prizes)
			player.set_prizes([])
			player.shuffle_deck()
			var prizes: Array[CardInstance]=[]
			for n in mini(3,player.deck.size()): prizes.append(player.deck.pop_front())
			player.set_prizes(prizes)

class Endure extends BaseEffect:
	func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		if processor.coin_flipper.flip(): attacker.effects.append({"type":"b_endure","turn":state.turn_number,"source":attacker.get_top_card().instance_id})

class TrainerLock extends BaseEffect:
	func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if applies_to_attack_index(index): state.shared_turn_flags.b_trainer_lock={"owner":1-attacker.get_top_card().owner_index,"turn":state.turn_number+1}

class TeamHeal extends BaseEffect:
	var energy_type: String
	func _init(type:="") -> void: energy_type=type
	func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		for target: PokemonSlot in state.players[attacker.get_top_card().owner_index].get_all_pokemon():
			var valid:=energy_type==""
			for energy: CardInstance in target.attached_energy:
				var types:=processor.get_energy_types(energy,state)
				if energy_type in types or "ANY" in types: valid=true
			if valid: target.heal(target.damage_counters,state)

class SleepEnergyShuffle extends BaseEffect:
	func execute_attack(attacker: PokemonSlot,defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index) or not defender.status_conditions.asleep: return
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		if processor.is_attack_effect_prevented_by_defender_ability(attacker,defender,state): return
		var player:=state.players[defender.get_top_card().owner_index]
		for energy: CardInstance in defender.attached_energy.duplicate():
			defender.attached_energy.erase(energy)
			energy.face_up=false
			player.deck.append(energy)
		player.shuffle_deck()

class ConditionalMill extends BaseEffect:
	func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var player:=state.players[attacker.get_top_card().owner_index]
		if player.prizes.size() not in [2,4,6]: return
		for n in mini(10,player.deck.size()): player.discard_card(player.deck.pop_front())

class IronRule extends BaseEffect:
	func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if applies_to_attack_index(index): state.shared_turn_flags.b_iron_rule={"owner":1-attacker.get_top_card().owner_index,"turn":state.turn_number+1}

class Eruption extends BaseEffect:
	var bonuses: Dictionary={}
	func before_attack_damage(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var bonus:=0
		for player: PlayerState in state.players:
			if player.deck.is_empty(): continue
			var card: CardInstance=player.deck.pop_front()
			if card.is_energy(): bonus+=60
			player.discard_card(card)
		bonuses[attacker.get_top_card().instance_id]=bonus
	func get_damage_bonus(attacker: PokemonSlot,_state: GameState) -> int: return int(bonuses.get(attacker.get_top_card().instance_id,0))
	func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,_state: GameState) -> void:
		if applies_to_attack_index(index): bonuses.erase(attacker.get_top_card().instance_id)
