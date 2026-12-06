extends RefCounted

class DamageStatus extends BaseEffect:
	var status: String

	func _init(value: String) -> void:
		status=value

	func on_damaged_by_attack(defender: PokemonSlot,attacker: PokemonSlot,damage: int,state: GameState) -> void:
		var side:=defender.get_top_card().owner_index
		if damage>0 and attacker.get_top_card().owner_index!=side and state.players[side].active_pokemon==defender:
			_apply_special_status(attacker,status,state)

class FreeRetreatWithEnergy extends BaseEffect:
	var energy_type: String

	func _init(type: String="") -> void:
		energy_type=type

	func get_retreat_cost_modifier(slot: PokemonSlot,state: GameState) -> int:
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		for energy: CardInstance in slot.attached_energy:
			var types:=processor.get_energy_types(energy,state)
			if energy_type.is_empty() or energy_type in types or "ANY" in types:
				return -slot.get_card_data().retreat_cost
		return 0

class EscapeBoard extends EffectToolRetreatModifier:
	func allows_status_retreat() -> bool:
		return true

class OpponentAttackTax extends BaseEffect:
	func get_opponent_attack_colorless_cost_modifier(_source: PokemonSlot,_attacker: PokemonSlot,_attack: Dictionary,_state: GameState) -> int:
		return 1

class FirstTurnEvolution extends BaseEffect:
	func allows_early_evolution(_slot: PokemonSlot,side: int,state: GameState) -> bool:
		return side!=state.first_player_index and state.is_first_turn_for_player(side)

class ToolLimit extends BaseEffect:
	func get_tool_limit(_slot: PokemonSlot,_state: GameState) -> int:
		return 2

class ToolDiscardAttackCost extends BaseEffect:
	func get_attack_any_cost_modifier(slot: PokemonSlot,attack: Dictionary,state: GameState) -> int:
		var tools:=0
		for discarded: CardInstance in state.players[slot.get_top_card().owner_index].discard_pile:
			if discarded.card_data.card_type=="Tool": tools+=1
		if tools<9: return 0
		# Rotom Motor removes the full cost, including added Colorless requirements.
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		return -str(attack.get("cost","")).length()-maxi(0,processor.get_attack_colorless_cost_modifier(slot,attack,state))

class ActiveCounters extends BaseEffect:
	var count: int

	func _init(counters: int) -> void:
		count=counters

	func execute_attack(attacker: PokemonSlot,defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		if processor.is_attack_effect_prevented_by_defender_ability(attacker,defender,state): return
		if processor.prevents_counter_placement(attacker,defender,state): return
		_mark_attack_damage_counter_placement(defender,state)
		defender.damage_counters+=count*10

class CounterGain extends BaseEffect:
	func get_attack_colorless_cost_modifier(slot: PokemonSlot,_attack: Dictionary,state: GameState) -> int:
		var side:=slot.get_top_card().owner_index
		return -1 if state.players[side].prizes.size()>state.players[1-side].prizes.size() else 0

class ToolDefense extends BaseEffect:
	var rule: String

	func _init(kind: String) -> void:
		rule=kind

	func get_defense_modifier(defender: PokemonSlot,_state: GameState,attacker: PokemonSlot) -> int:
		if rule=="helmet":
			return -30 if attacker!=null and attacker.get_card_data().mechanic in ["GX","EX"] else 0
		return -30 if defender.get_energy_type()=="M" else 0

	func ignores_weakness_when_defending(slot: PokemonSlot,_state: GameState) -> bool:
		return rule=="pan" and slot.get_energy_type()=="M"

	func protects_from_counters(slot: PokemonSlot) -> bool:
		return rule=="goggles" and slot.get_energy_type()=="M"

class FairyCharm extends BaseEffect:
	var attack_type: String

	func _init(type: String) -> void:
		attack_type=type

	func prevents_tool_damage(attacker: PokemonSlot,defender: PokemonSlot,state: GameState) -> bool:
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		return attacker.get_card_data().mechanic in ["GX","EX"] and processor.get_a_pokemon_type(defender,state)=="Y" and processor.get_a_pokemon_type(attacker,state)==attack_type

class BurnRecoveryStadium extends BaseEffect:
	func prevents_burn_recovery() -> bool:
		return true

class SkyPillar extends BaseEffect:
	func prevents_attack_damage(attacker: PokemonSlot,defender: PokemonSlot,state: GameState) -> bool:
		var side:=defender.get_top_card().owner_index
		return attacker.get_top_card().owner_index!=side and defender in state.players[side].bench

	func prevents_attack_effects(attacker: PokemonSlot,defender: PokemonSlot,state: GameState) -> bool:
		return prevents_attack_damage(attacker,defender,state)

class TrainerImmunity extends BaseEffect:
	func prevents_opponent_hand_trainer_effect(_target: PokemonSlot,_trainer: CardInstance,_state: GameState) -> bool:
		return true

class ActiveStatus extends BaseEffect:
	var status: String
	var own_hand_size: int
	var own_prizes: int

	func _init(condition: String,hand_size: int=-1,prizes: int=-1) -> void:
		status=condition; own_hand_size=hand_size; own_prizes=prizes

	func execute(card: CardInstance,_targets: Array,state: GameState) -> void:
		var defender:=state.players[1-card.owner_index].active_pokemon
		if defender!=null: _apply_special_status(defender,status,state)

	func execute_attack(attacker: PokemonSlot,defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var card:=attacker.get_top_card()
		var player:=state.players[card.owner_index]
		if own_hand_size>=0 and player.hand.size()!=own_hand_size: return
		if own_prizes>=0 and player.prizes.size()!=own_prizes: return
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		if not processor.is_attack_effect_prevented_by_defender_ability(attacker,defender,state):
			execute(card,[],state)

class ActiveKnockout extends BaseEffect:
	var condition: String

	func _init(rule: String) -> void:
		condition=rule

	func execute_attack(attacker: PokemonSlot,defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		if processor.is_attack_effect_prevented_by_defender_ability(attacker,defender,state): return
		var data:=defender.get_card_data()
		if condition=="four_counters" and defender.damage_counters!=40: return
		if condition=="basic" and not data.is_basic_pokemon(): return
		if condition=="ultra_beast" and not data.is_ultra_beast(): return
		_mark_attack_damage_counter_placement(defender,state)
		defender.damage_counters=processor.get_effective_max_hp(defender,state)

class ActiveDevolve extends BaseEffect:
	func execute_attack(attacker: PokemonSlot,defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index) or defender.pokemon_stack.size()<2: return
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		if processor.is_attack_effect_prevented_by_defender_ability(attacker,defender,state): return
		var evolution: CardInstance=defender.pokemon_stack.pop_back()
		defender.mark_top_card_changed()
		defender.clear_all_status()
		processor.clear_evolution_effects(defender,state)
		evolution.face_up=true
		state.players[evolution.owner_index].hand.append(evolution)

class GXCountBonus extends BaseEffect:
	func get_attack_modifier_for_attacker(source: PokemonSlot,attacker: PokemonSlot,state: GameState,defender: PokemonSlot) -> int:
		if source!=attacker or defender==null: return 0
		var opponent:=state.players[1-source.get_top_card().owner_index]
		if defender!=opponent.active_pokemon: return 0
		var bonus:=0
		for target: PokemonSlot in opponent.get_all_pokemon():
			if target.get_card_data().mechanic in ["GX","EX"]: bonus+=30
		return bonus

class FreeRetreatAgainstGX extends BaseEffect:
	func get_retreat_cost_modifier_for_slot(source: PokemonSlot,target: PokemonSlot,state: GameState) -> int:
		if source!=target: return 0
		for rival: PokemonSlot in state.players[1-source.get_top_card().owner_index].get_all_pokemon():
			if rival.get_card_data().mechanic in ["GX","EX"]: return -1000
		return 0

class FreeRetreatNonGX extends BaseEffect:
	func get_retreat_cost_modifier_for_slot(source: PokemonSlot,target: PokemonSlot,_state: GameState) -> int:
		if target.get_top_card().owner_index!=source.get_top_card().owner_index: return 0
		return 0 if target.get_card_data().mechanic in ["GX","EX"] else -1000

class UltraBeastDefense extends BaseEffect:
	func get_team_defense_modifier(source: PokemonSlot,defender: PokemonSlot,attacker: PokemonSlot,_state: GameState) -> int:
		var owner:=source.get_top_card().owner_index
		if attacker==null or attacker.get_top_card().owner_index==owner: return 0
		return -10 if defender.get_top_card().owner_index==owner and defender.get_card_data().is_ultra_beast() else 0

class LowEnergyDamageShield extends BaseEffect:
	func prevents_damage_from(attacker: PokemonSlot,_defender: PokemonSlot,state: GameState) -> bool:
		if attacker.get_top_card().owner_index==_defender.get_top_card().owner_index: return false
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		var units:=0
		for energy: CardInstance in attacker.attached_energy:
			units+=processor.get_energy_colorless_count(energy,state)
		return units<=2

class DamageReduction extends BaseEffect:
	var reduction: int
	var requires_basic_energy: bool

	func _init(amount: int,requires_basic: bool=false) -> void:
		reduction=amount; requires_basic_energy=requires_basic

	func get_defense_modifier_for_defender(source: PokemonSlot,defender: PokemonSlot,_state: GameState) -> int:
		if source!=defender: return 0
		if requires_basic_energy:
			for energy: CardInstance in defender.attached_energy:
				if energy.card_data.card_type=="Basic Energy": return -reduction
			return 0
		return -reduction

class TypeDamageShield extends BaseEffect:
	var blocked_type: String

	func _init(type: String) -> void:
		blocked_type=type

	func prevents_damage_from(attacker: PokemonSlot,defender: PokemonSlot,state: GameState) -> bool:
		if attacker.get_top_card().owner_index==defender.get_top_card().owner_index: return false
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		return processor.get_a_pokemon_type(attacker,state)==blocked_type

class TeamCountDraw extends BaseEffect:
	var name_filter: String

	func _init(pokemon_name: String="") -> void:
		name_filter=pokemon_name

	func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var card:=attacker.get_top_card()
		var player:=state.players[card.owner_index]
		var count:=0
		if name_filter.is_empty():
			count=player.bench.size()+state.players[1-card.owner_index].bench.size()
			for held: CardInstance in player.hand:
				held.face_up=false
			player.deck.append_array(player.hand)
			player.hand.clear()
			player.shuffle_deck()
		else:
			for slot: PokemonSlot in player.get_all_pokemon():
				if slot.get_pokemon_name()==name_filter: count+=1
		_draw_cards_with_log(state,card.owner_index,count,card,"attack")

class ActiveTypeAttackBonus extends BaseEffect:
	var boosted_type: String
	var amount: int

	func _init(type: String,bonus: int) -> void:
		boosted_type=type; amount=bonus

	func get_attack_modifier_for_attacker(source: PokemonSlot,attacker: PokemonSlot,state: GameState,defender: PokemonSlot) -> int:
		if defender!=state.players[1-source.get_top_card().owner_index].active_pokemon: return 0
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		return amount if processor.get_a_pokemon_type(attacker,state)==boosted_type else 0

class DiscardHandDraw extends BaseEffect:
	var count: int

	func _init(amount: int) -> void:
		count=amount

	func can_execute(card: CardInstance,state: GameState) -> bool:
		var player:=state.players[card.owner_index]
		return not player.hand.is_empty() or not player.deck.is_empty()

	func execute(card: CardInstance,_targets: Array,state: GameState) -> void:
		var hand: Array[CardInstance]=state.players[card.owner_index].hand.duplicate()
		_discard_cards_from_hand_with_log(state,card.owner_index,hand,card,"ability")
		_draw_cards_with_log(state,card.owner_index,count,card,"ability")

class DiscardToDrawUp extends BaseEffect:
	var size: int

	func _init(hand_size: int) -> void:
		size=hand_size

	func can_execute(card: CardInstance,state: GameState) -> bool:
		var player:=state.players[card.owner_index]
		return not player.deck.is_empty() or player.hand.size()>int(card in player.hand)

	func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
		var hand:=state.players[card.owner_index].hand.duplicate()
		hand.erase(card)
		if hand.is_empty(): return []
		return [{"id":"b_draw_discard","title":"可选择任意数量手牌放于弃牌区","items":hand,"min_select":0,"max_select":hand.size(),"force_confirm":true,"allow_cancel":false}]

	func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
		return build_ucis_interaction_steps_spec_steps(card,state)

	func execute(card: CardInstance,targets: Array,state: GameState) -> void:
		resolve(card,get_interaction_context(targets),state,"trainer")

	func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if applies_to_attack_index(index): resolve(attacker.get_top_card(),get_attack_interaction_context(),state,"attack")

	func resolve(card: CardInstance,context: Dictionary,state: GameState,source: String) -> void:
		var discarded: Array[CardInstance]=[]
		discarded.assign(context.get("b_draw_discard",[]))
		_discard_cards_from_hand_with_log(state,card.owner_index,discarded,card,source)
		_draw_cards_with_log(state,card.owner_index,maxi(0,size-state.players[card.owner_index].hand.size()),card,source)

class WaterSwitch extends EffectSwitchCart:
	func can_execute(card: CardInstance,state: GameState) -> bool:
		var player:=state.players[card.owner_index]
		return player.active_pokemon!=null and not player.bench.is_empty() and player.active_pokemon.get_energy_type()=="W"

	func execute(card: CardInstance,targets: Array,state: GameState) -> void:
		if can_execute(card,state): super.execute(card,targets,state)

class ReactiveCounters extends BaseEffect:
	var count: int
	var required_type: String

	func _init(counters: int,element: String="") -> void:
		count=counters; required_type=element

	func on_damaged_by_attack(defender: PokemonSlot,attacker: PokemonSlot,damage: int,state: GameState) -> void:
		var owner:=defender.get_top_card().owner_index
		if damage<=0 or attacker.get_top_card().owner_index==owner or state.players[owner].active_pokemon!=defender: return
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		if required_type!="" and processor.get_a_pokemon_type(defender,state)!=required_type: return
		if not processor.prevents_counter_placement(defender,attacker,state): attacker.damage_counters+=count*10

class StadiumGXCheckup extends BaseEffect:
	func apply_stadium_checkup(state: GameState, damaged: Array[PokemonSlot]) -> void:
		for player: PlayerState in state.players:
			for target: PokemonSlot in player.get_all_pokemon():
				if target.get_card_data().mechanic not in ["GX","EX"]: continue
				target.damage_counters+=10
				if target not in damaged: damaged.append(target)

class StadiumActiveBonus extends BaseEffect:
	var types: Array
	var bonus: int

	func _init(source_types: Array, amount: int) -> void:
		types=source_types
		bonus=amount

	func get_stadium_active_bonus(source_type: String) -> int:
		return bonus if source_type in types else 0

class LowHPBonus extends BaseEffect:
	var amount: int
	var threshold: int
	var damage_required: bool

	func _init(bonus: int,max_remaining: int,needs_damage: bool=false) -> void:
		amount=bonus
		threshold=max_remaining
		damage_required=needs_damage

	func get_attack_modifier_for_attacker(source: PokemonSlot,attacker: PokemonSlot,state: GameState,defender: PokemonSlot=null) -> int:
		if source!=attacker or defender!=state.players[1-source.get_top_card().owner_index].active_pokemon: return 0
		return get_attack_modifier(attacker,state)

	func get_attack_modifier(attacker: PokemonSlot,state: GameState) -> int:
		if damage_required and attacker.damage_counters==0: return 0
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		return amount if processor.get_effective_remaining_hp(attacker,state)<=threshold else 0

class MemoryEnergy extends AbilityPreEvolutionAttacks:
	func get_earlier_attacks(pokemon: PokemonSlot,energy: CardInstance,state: GameState) -> Array[Dictionary]:
		var entries:=get_granted_attacks_for_target(pokemon,pokemon,state)
		for entry: Dictionary in entries:
			entry.source="energy"
			entry.source_effect_id=energy.card_data.effect_id
			entry.source_card_instance_id=energy.instance_id
			entry.source_pokemon_name=energy.get_name()
			entry.id="memory_energy:%d:%s" % [energy.instance_id,entry.id]
		return entries

class ConditionalDraw extends BaseEffect:
	var rule: String

	func _init(kind: String) -> void:
		rule=kind

	func can_execute(card: CardInstance,state: GameState) -> bool:
		var player:=state.players[card.owner_index]
		return not player.deck.is_empty() and (rule!="blaine" or player.hand.size()==int(card in player.hand))

	func execute(card: CardInstance,_targets: Array,state: GameState) -> void:
		var player:=state.players[card.owner_index]
		var count:=0
		match rule:
			"lookers_bottom":
				var start:=maxi(0,player.deck.size()-3)
				var selected:=player.deck.slice(start)
				selected.reverse()
				for chosen: CardInstance in selected:
					player.deck.erase(chosen)
					chosen.face_up=true
					player.hand.append(chosen)
				return
			"blaine":
				for slot: PokemonSlot in player.get_all_pokemon():
					if slot.get_energy_type()=="R": count+=2
			"whitney":
				count=1
				for discarded: CardInstance in player.discard_pile:
					if discarded!=card and discarded.get_name()==card.get_name(): count+=2
			"oak":
				count=2
				var opponent:=state.players[1-card.owner_index].active_pokemon
				if opponent!=null and player.active_pokemon!=null and player.active_pokemon.get_energy_type()==opponent.get_energy_type():
					count=4
			"copycat":
				count=state.players[1-card.owner_index].hand.size()
				for held: CardInstance in player.hand:
					held.face_up=false
				player.deck.append_array(player.hand)
				player.hand.clear()
				player.shuffle_deck()
		_draw_cards_with_log(state,card.owner_index,count,card,"trainer")
