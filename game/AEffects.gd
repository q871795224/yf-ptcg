extends RefCounted

class VictoryStar extends BaseEffect:
	func allows_attack_reroll() -> bool: return true

class WarpEnergy extends BaseEffect:
	func execute(card: CardInstance,targets: Array,state: GameState) -> void:
		var p:=state.players[card.owner_index]
		if not targets.is_empty() and targets[0]==p.active_pokemon and not p.bench.is_empty():
			state.shared_turn_flags["a_warp_energy"]={"owner":card.owner_index,"source":p.active_pokemon.get_top_card().instance_id}

class DashPouch extends BaseEffect:
	func returns_retreat_energy() -> bool: return true

class WishfulBaton extends EffectToolHeavyBaton:
	func can_trigger(_target: PokemonSlot) -> bool: return true
	func requires_explicit_energy_choice() -> bool: return true

class Memory extends BaseEffect:
	var type: String
	func _init(pokemon_type: String) -> void: type=pokemon_type
	func memory_type() -> String: return type

class Roadblock extends BaseEffect:
	func bench_limit() -> int: return 4

class BasicAttackLock extends BaseEffect:
	func blocks_basic_attacks() -> bool: return true

class AbsoluteSleep extends BaseEffect:
	func on_energy_attached_from_hand(source: PokemonSlot,_side: int,target: PokemonSlot,state: GameState) -> void:
		if source==target and state.players[source.get_top_card().owner_index].active_pokemon==source: _apply_special_status(source,"asleep",state)

class FlowerVeil extends BaseEffect:
	func protects_status_target(target: PokemonSlot,state: GameState) -> bool:
		var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
		for energy: CardInstance in target.attached_energy:
			var types:=processor.get_energy_types(energy,state)
			if "Y" in types or "ANY" in types: return true
		return false

class ActiveStatuses extends BaseEffect:
	var both: bool
	var statuses: Array
	func _init(conditions: Array,all_active:=false) -> void: statuses=conditions; both=all_active
	func execute(card: CardInstance,_targets: Array,state: GameState) -> void:
		for side: int in ([0,1] if both else [1-card.owner_index]):
			var target:=state.players[side].active_pokemon
			if target==null: continue
			for status: String in statuses: _apply_special_status(target,status,state)

class SelfRecoilByCounters extends BaseEffect:
	func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,_state: GameState) -> void:
		if applies_to_attack_index(index): attacker.damage_counters*=2

class CoinOutcomes extends BaseEffect:
	var bonus: int
	var heads_status: String
	var tails_status: String
	var self_recoil: int
	var rolls: Dictionary={}
	func _init(extra:=0,heads:="",tails:="",recoil:=0) -> void:
		bonus=extra; heads_status=heads; tails_status=tails; self_recoil=recoil
	func key(attacker: PokemonSlot,state: GameState) -> String: return str(attacker.get_top_card().instance_id)+":"+str(state.turn_number)
	func before_attack_damage(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
		rolls[key(attacker,state)]=processor.coin_flipper.flip()
	func get_damage_bonus(attacker: PokemonSlot,state: GameState) -> int:
		return (bonus if bool(rolls[key(attacker,state)]) else 0) if rolls.has(key(attacker,state)) else int(bonus/2.0)
	func execute_attack(attacker: PokemonSlot,defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var heads:=bool(rolls.get(key(attacker,state),false))
		rolls.erase(key(attacker,state))
		var status:=heads_status if heads else tails_status
		var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
		if status!="" and not processor.is_attack_effect_prevented_by_defender_ability(attacker,defender,state): _apply_special_status(defender,status,state)
		if not heads and self_recoil>0: attacker.damage_counters+=self_recoil

class RetreatLockAura extends BaseEffect:
	func prevents_opponent_retreat(source: PokemonSlot,_side: int,state: GameState) -> bool:
		return state.players[source.get_top_card().owner_index].active_pokemon==source

class FirstTurnRetreat extends BaseEffect:
	func get_retreat_cost_modifier(_slot: PokemonSlot,state: GameState) -> int: return -1000 if state.turn_number<=2 else 0

class EnergyHeal extends BaseEffect:
	func on_energy_attached_from_hand(source: PokemonSlot,_side: int,target: PokemonSlot,state: GameState) -> void:
		if state.players[source.get_top_card().owner_index].active_pokemon==source: target.heal(90,state)

class StadiumPassive extends BaseEffect:
	var kind: String
	func _init(rule: String) -> void: kind=rule
	func preserves_evolution_status() -> bool: return kind=="sea"
	func evolution_counters() -> int: return 3 if kind=="po_town" else 0
	func get_defense_modifier(target: PokemonSlot,_state: GameState) -> int:
		return -30 if kind=="aether" and target.get_card_data().is_basic_pokemon() and target.get_energy_type() in ["G","L"] else 0
	func get_retreat_cost_modifier(target: PokemonSlot,state: GameState) -> int:
		if kind=="mountain": return 1 if target.get_card_data().is_basic_pokemon() else 0
		if kind=="moon":
			var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
			for energy: CardInstance in target.attached_energy:
				var types:=processor.get_energy_types(energy,state)
				if "P" in types or "D" in types or "ANY" in types: return -2
		return 0
	func removes_weakness(target: PokemonSlot) -> bool: return kind=="sun" and target.get_energy_type() in ["R","M"]

class Protection extends BaseEffect:
	var coin: bool
	var block_effects: bool
	var basic_only: bool
	var attacker_filter: String
	func _init(require_coin:=false,effects_too:=true,only_basic:=false,filter:="") -> void:
		coin=require_coin; block_effects=effects_too; basic_only=only_basic; attacker_filter=filter
	func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
		if coin and not processor.coin_flipper.flip(): return
		var marker:={"type":"reduce_damage_next_turn","amount":0,"a_protection":true,"source":attacker.get_top_card().instance_id,"turn":state.turn_number,"block_effects":block_effects,"basic_only":basic_only}
		if attacker_filter!="": marker.attacker_filter=attacker_filter
		attacker.effects.append(marker)

class ToxicPoison extends BaseEffect:
	var counters: int
	func _init(amount:=10) -> void: counters=amount
	func execute_attack(attacker: PokemonSlot,defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
		if processor.is_attack_effect_prevented_by_defender_ability(attacker,defender,state): return
		if _apply_special_status(defender,"poisoned",state): defender.effects.append({"type":"csv10c_poison_damage_bonus","amount":(counters-1)*10})

class OptionalSwitch extends BaseEffect:
	func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
		var items: Array=state.players[card.owner_index].bench.duplicate()
		if items.is_empty(): return []
		return [{"id":"optional_switch","title":"可以选择备战宝可梦互换","items":items,"min_select":0,"max_select":1,"allow_cancel":true}]
	func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var selected: Array=get_attack_interaction_context().get("optional_switch",[])
		if selected.is_empty(): return
		_switch_active_with_bench(state,attacker.get_top_card().owner_index,selected[0],"optional_attack_switch",true)

class ShuffleHand extends BaseEffect:
	var count: int
	var side: String
	func _init(amount: int,player_side:="self") -> void: count=amount; side=player_side
	func resolve(card: CardInstance,state: GameState) -> void:
		var owner:=card.owner_index if side=="self" else 1-card.owner_index
		var player:=state.players[owner]
		var size:=player.hand.size()
		player.deck.append_array(player.hand)
		player.hand.clear()
		player.shuffle_deck()
		_draw_cards_with_log(state,owner,size if count<0 else count,card,"effect")
	func execute(card: CardInstance,_targets: Array,state: GameState) -> void: resolve(card,state)
	func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if applies_to_attack_index(index): resolve(attacker.get_top_card(),state)

class AttackHeal extends BaseEffect:
	var scope: String
	var amount: int
	var before:=0
	var count: int
	func _init(target_scope: String,heal: int,targets:=1) -> void: scope=target_scope; amount=heal; count=targets
	func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
		if scope!="bench_select": return []
		var items: Array=state.players[card.owner_index].bench.duplicate()
		if items.is_empty(): return []
		return [{"id":"a_heal_bench","title":"选择回复 HP 的备战宝可梦","items":items,"min_select":mini(count,items.size()),"max_select":mini(count,items.size()),"allow_cancel":true}]
	func before_attack_damage(_attacker: PokemonSlot,defender: PokemonSlot,_index: int,_state: GameState) -> void: before=defender.damage_counters
	func execute_attack(attacker: PokemonSlot,defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var targets: Array=state.players[attacker.get_top_card().owner_index].get_all_pokemon() if scope=="all" else [attacker]
		if scope=="bench_select": targets=get_attack_interaction_context().get("a_heal_bench",[])
		for target: PokemonSlot in targets:
			var heal:=amount
			if amount<0: heal=target.damage_counters
			if scope=="drain": heal=maxi(0,defender.damage_counters-before)
			target.heal(heal,state)

class RainbowEnergy extends BaseEffect:
	func get_energy_type_for(energy: CardInstance,state: GameState) -> String:
		if state!=null:
			for target: PokemonSlot in state.players[energy.owner_index].get_all_pokemon():
				if energy in target.attached_energy: return "ANY"
		return "C"
	func execute(_card: CardInstance,targets: Array,_state: GameState) -> void:
		if not targets.is_empty() and targets[0] is PokemonSlot: targets[0].damage_counters+=10

class TypedEnergy extends BaseEffect:
	var types: PackedStringArray

	func _init(provided_types: PackedStringArray) -> void:
		types=provided_types

	func get_energy_types_for(energy: CardInstance,state: GameState) -> PackedStringArray:
		if state!=null:
			for player: PlayerState in state.players:
				for target: PokemonSlot in player.get_all_pokemon():
					if energy in target.attached_energy: return types
		return PackedStringArray(["C"])

	func get_energy_type_for(energy: CardInstance,state: GameState) -> String:
		return get_energy_types_for(energy,state)[0]

class CounterEnergy extends BaseEffect:
	func empowered(energy: CardInstance,state: GameState) -> bool:
		if state==null: return false
		var owner:=energy.owner_index
		if state.players[owner].prizes.size()<=state.players[1-owner].prizes.size(): return false
		for target: PokemonSlot in state.players[owner].get_all_pokemon():
			if energy in target.attached_energy and target.get_card_data().mechanic not in ["GX","EX"]: return true
		return false
	func get_energy_count_for(energy: CardInstance,state: GameState) -> int: return 2 if empowered(energy,state) else 1
	func get_energy_type_for(energy: CardInstance,state: GameState) -> String: return "ANY" if empowered(energy,state) else "C"

class ChoiceBand extends BaseEffect:
	func get_attack_modifier(attacker: PokemonSlot,state: GameState) -> int:
		var defender:=state.players[1-attacker.get_top_card().owner_index].active_pokemon
		return 30 if defender!=null and defender.get_card_data().mechanic in ["GX","EX"] else 0

class BodybuildingDumbbells extends BaseEffect:
	func get_hp_modifier(target: PokemonSlot,_state: GameState) -> int: return 40 if target.get_card_data().stage=="Stage 1" else 0

class PoisonBarb extends BaseEffect:
	func on_damaged_by_attack(defender: PokemonSlot,attacker: PokemonSlot,damage: int,state: GameState) -> void:
		if damage>0 and state.players[defender.get_top_card().owner_index].active_pokemon==defender:
			_apply_special_status(attacker,"poisoned",state)

class WeaknessPolicy extends BaseEffect:
	func ignores_weakness_when_defending(_target: PokemonSlot,_state: GameState) -> bool: return true

class IgnoreDefense extends BaseEffect:
	var weakness: bool
	var resistance: bool
	var effects: bool
	func _init(ignore_weakness: bool,ignore_resistance: bool,ignore_effects: bool) -> void:
		weakness=ignore_weakness; resistance=ignore_resistance; effects=ignore_effects
	func ignores_weakness(_attacker: PokemonSlot,_state: GameState,_index: int=-1) -> bool: return weakness
	func ignores_resistance(_attacker: PokemonSlot,_state: GameState,_index: int=-1) -> bool: return resistance
	func ignores_defender_effects(_attacker: PokemonSlot,_state: GameState,_index: int=-1) -> bool: return effects

class TargetDamage extends BaseEffect:
	const Damage = preload("res://ADamage.gd")
	var scope: String
	var amount: int
	var count: int
	var formula: Dictionary
	func _init(target_scope: String,damage: int,targets:=1,damage_formula: Dictionary={}) -> void:
		scope=target_scope; amount=damage; count=targets; formula=damage_formula
	func candidates(card: CardInstance,state: GameState) -> Array:
		var side:=card.owner_index if scope.begins_with("own") else 1-card.owner_index
		var result: Array=state.players[side].get_all_pokemon() if scope.ends_with("any") or scope=="opponent_field_all" else state.players[side].bench.duplicate()
		if scope=="both_field_all": result=state.players[0].get_all_pokemon()+state.players[1].get_all_pokemon()
		if formula.has("target_mechanics"):
			result=result.filter(func(target: PokemonSlot): return target.get_card_data().mechanic in formula.target_mechanics)
		if formula.get("target_with_energy",false):
			result=result.filter(func(target: PokemonSlot): return not target.attached_energy.is_empty())
		if formula.get("target_damaged",false):
			result=result.filter(func(target: PokemonSlot): return target.damage_counters>0)
		return result
	func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
		if scope.ends_with("all"): return []
		var items:=candidates(card,state)
		if items.is_empty(): return []
		return [{"id":"a_damage_targets","title":"选择造成伤害的宝可梦","items":items,"min_select":mini(count,items.size()),"max_select":mini(count,items.size()),"allow_cancel":true}]
	func raw_damage(attacker: PokemonSlot,target: PokemonSlot,state: GameState,preview:=false) -> int:
		if not formula.has("kind"): return amount
		var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
		return Damage.evaluate(formula,attacker,target,state,processor.coin_flipper,processor,preview)
	func preview_damage(attacker: PokemonSlot,target: PokemonSlot,state: GameState) -> int:
		var processor: Variant=state.shared_turn_flags["_draw_effect_processor"]
		return processor.calculate_target_damage(attacker,target,raw_damage(attacker,target,state,true),state,
			formula.get("ignore_weakness_resistance",false),formula.get("ignore_defender_effects",false),_default_attack_index_to_match)
	func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var legal:=candidates(attacker.get_top_card(),state)
		var targets: Array=legal if scope.ends_with("all") else get_attack_interaction_context().get("a_damage_targets",[])
		var processor=state.shared_turn_flags.get("_draw_effect_processor")
		for target: PokemonSlot in targets:
			if target not in legal: continue
			processor.apply_target_damage(attacker,target,raw_damage(attacker,target,state),state,index,
				formula.get("ignore_weakness_resistance",false),formula.get("ignore_defender_effects",false))

class DiscardEnergy extends BaseEffect:
	var count: int
	var type: String
	var opponent: bool
	var basic_only: bool
	func _init(amount:=1,energy_type:="",from_opponent:=false,basic:=false) -> void:
		count=amount; type=energy_type; opponent=from_opponent; basic_only=basic
	func source(card: CardInstance,state: GameState) -> PokemonSlot:
		return state.players[1-card.owner_index if opponent else card.owner_index].active_pokemon
	func legal_energy(target: PokemonSlot,state: GameState) -> Array:
		var result: Array=[]
		var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
		for energy: CardInstance in target.attached_energy:
			if basic_only and energy.card_data.card_type!="Basic Energy": continue
			var types:=processor.get_energy_types(energy,state)
			if type=="SPECIAL":
				if energy.card_data.card_type=="Special Energy": result.append(energy)
			elif type=="" or type in types or "ANY" in types: result.append(energy)
		return result
	func step_id() -> String: return "a_discard_opponent_energy" if opponent else "a_discard_own_energy"
	func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
		if count<0: return []
		var items:=legal_energy(source(card,state),state)
		if items.is_empty(): return []
		return [{"id":step_id(),"title":"选择弃置的能量（需要 %d 个能量）" % count,"items":items,"energy_units_required":count,"remove_energy":true,"min_select":1,"max_select":mini(count,items.size()),"allow_cancel":true}]
	func selected_energy(attacker: PokemonSlot,state: GameState,ctx: Dictionary) -> Array:
		var legal:=legal_energy(source(attacker.get_top_card(),state),state)
		if count<0: return legal
		if not ctx.has(step_id()) and not ctx.has(INTERACTION_SOURCE_KEY):
			var fallback: Array=[]
			var units:=0
			var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
			for energy: CardInstance in legal:
				if units>=count: break
				fallback.append(energy)
				units+=processor.get_energy_colorless_count(energy,state)
			return fallback
		return ctx.get(step_id(),[])
	func valid_selection(attacker: PokemonSlot,state: GameState,ctx: Dictionary) -> bool:
		if count<0: return true
		var legal:=legal_energy(source(attacker.get_top_card(),state),state)
		var selected:=selected_energy(attacker,state,ctx)
		var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
		var available:=0
		for energy: CardInstance in legal: available+=processor.get_energy_colorless_count(energy,state)
		var provided:=0
		for energy: CardInstance in selected:
			if energy not in legal: return false
			provided+=processor.get_energy_colorless_count(energy,state)
		if provided<mini(count,available): return false
		for energy: CardInstance in selected:
			if provided-processor.get_energy_colorless_count(energy,state)>=count: return false
		return true
	func validate_attack_interaction(attacker: PokemonSlot,_index: int,targets: Array,state: GameState) -> Dictionary:
		return {"valid":valid_selection(attacker,state,get_interaction_context(targets))}
	func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
		if not applies_to_attack_index(index) or not valid_selection(attacker,state,get_attack_interaction_context()): return
		var target:=source(attacker.get_top_card(),state)
		var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
		if opponent and processor.is_attack_effect_prevented_by_defender_ability(attacker,target,state): return
		for energy: CardInstance in selected_energy(attacker,state,get_attack_interaction_context()):
			target.attached_energy.erase(energy)
			state.players[energy.owner_index].discard_card(energy)
			_record_attack_effect_discarded_attached_energy(target,energy,state)

class AttackCondition extends BaseEffect:
	var condition: String
	func _init(kind: String) -> void: condition=kind
	func cancels_attack_damage(attacker: PokemonSlot,defender: PokemonSlot,_index: int,state: GameState) -> bool:
		match condition:
			"defender_damaged": return defender.damage_counters==0
			"stadium": return state.stadium_card==null
			"asleep": return not attacker.status_conditions.get("asleep",false)
			"not_evolved_this_turn": return attacker.turn_evolved==state.turn_number
			"five_grass_bench":
				var count:=0
				for target: PokemonSlot in state.players[attacker.get_top_card().owner_index].bench:
					if target.get_energy_type()=="G": count+=1
				return count<5
		return false

class DenseJungle extends BaseEffect:
	func doubles_basic_grass() -> bool: return true

class BenchShield extends BaseEffect:
	func protects_bench_damage() -> bool: return true
	func protects_bench_counters() -> bool: return true

class IntimidatingPattern extends BaseEffect:
	func get_opponent_attack_modifier(source: PokemonSlot,attacker: PokemonSlot,state: GameState,_defender: PokemonSlot) -> int:
		var owner:=source.get_top_card().owner_index
		return -30 if state.players[owner].active_pokemon==source and state.players[1-owner].active_pokemon==attacker else 0

class Fluffy extends BaseEffect:
	func get_team_defense_modifier(source: PokemonSlot,defender: PokemonSlot,attacker: PokemonSlot,_state: GameState) -> int:
		return -30 if source==defender and attacker!=null and attacker.get_energy_type()!="R" else 0

class DamageShield extends BaseEffect:
	var kind: String
	func _init(condition: String) -> void: kind=condition
	func prevents_damage_from(attacker: PokemonSlot,defender: PokemonSlot,state: GameState) -> bool:
		match kind:
			"colorless": return attacker.get_energy_type()=="C"
			"gx": return attacker.get_card_data().mechanic in ["GX","EX"]
			"bench": return defender in state.players[defender.get_top_card().owner_index].bench
			"special_energy":
				for energy: CardInstance in attacker.attached_energy:
					if energy.card_data.card_type=="Special Energy": return true
		return false
	func prevents_effects_from(attacker: PokemonSlot,_defender: PokemonSlot,_state: GameState) -> bool:
		return kind=="gx" and attacker.get_card_data().mechanic in ["GX","EX"]

class PoisonBonus extends BaseEffect:
	func get_poison_damage_bonus_for_target(source: PokemonSlot,target: PokemonSlot,state: GameState) -> int:
		return 10 if state.players[1-source.get_top_card().owner_index].active_pokemon==target else 0

class RetreatAura extends BaseEffect:
	var kind: String
	func _init(condition: String) -> void: kind=condition
	func get_retreat_cost_modifier_for_slot(source: PokemonSlot,target: PokemonSlot,_state: GameState) -> int:
		var same:=source.get_top_card().owner_index==target.get_top_card().owner_index
		if kind=="basic_free" and same and target.get_card_data().is_basic_pokemon(): return -1000
		if kind=="opponent_plus" and not same: return 1
		return 0

class Lillie extends BaseEffect:
	const NORMAL_HAND_LIMIT := 6

	func hand_limit(state: GameState) -> int:
		return 8 if state.turn_number <= 2 else NORMAL_HAND_LIMIT

	func bonus_draws(card: CardInstance,state: GameState) -> bool:
		var player:=state.players[card.owner_index]
		var hand_after_play:=player.hand.size()-1
		var normal_draws:=maxi(0,NORMAL_HAND_LIMIT-hand_after_play)
		return hand_limit(state)>NORMAL_HAND_LIMIT and player.deck.size()>normal_draws

	func can_execute(card: CardInstance, state: GameState) -> bool:
		return state.players[card.owner_index].hand.size() - 1 < hand_limit(state)

	func execute(card: CardInstance, _targets: Array, state: GameState) -> void:
		var count := maxi(0, hand_limit(state) - state.players[card.owner_index].hand.size())
		_draw_cards_with_log(state, card.owner_index, count, card, "trainer")

class Potion extends BaseEffect:
	func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
		var items: Array=[]
		for target: PokemonSlot in state.players[card.owner_index].get_all_pokemon():
			if target.damage_counters>0 and state.shared_turn_flags["_draw_effect_processor"].can_heal_pokemon(target,state): items.append(target)
		return [{"id":"heal_target","title":"选择要回复 30 HP 的宝可梦","items":items,"min_select":1,"max_select":1,"allow_cancel":true}]

	func can_execute(card: CardInstance, state: GameState) -> bool:
		var p := state.players[card.owner_index]
		for slot: PokemonSlot in [p.active_pokemon] + p.bench:
			if slot != null and slot.damage_counters > 0 and state.shared_turn_flags["_draw_effect_processor"].can_heal_pokemon(slot,state): return true
		return false

	func validate_card_interaction(card: CardInstance, targets: Array, state: GameState) -> Dictionary:
		var p := state.players[card.owner_index]
		var legal: Array = []
		for slot: PokemonSlot in [p.active_pokemon] + p.bench:
			if slot != null and slot.damage_counters > 0 and state.shared_turn_flags["_draw_effect_processor"].can_heal_pokemon(slot,state): legal.append(slot)
		return validate_context_selection(get_interaction_context(targets), "heal_target", legal, 1, 1)

	func execute(card: CardInstance, targets: Array, state: GameState) -> void:
		if not validate_card_interaction(card, targets, state).get("valid", false): return
		var target: PokemonSlot = get_interaction_context(targets).heal_target[0]
		target.heal(30, state)

class CrimsonStorm extends BaseEffect:
	func applies_to_attack_index(index: int) -> bool:
		return index == 1

	func execute_attack(attacker: PokemonSlot, _defender: PokemonSlot, index: int, state: GameState) -> void:
		if not applies_to_attack_index(index): return
		var owner := attacker.get_top_card().owner_index
		var remaining := 3
		# This card pool supports basic Fire and Grass only. All attached Fire cards are equivalent.
		for energy: CardInstance in attacker.attached_energy.duplicate():
			if remaining == 0: break
			if energy.card_data.energy_provides != "R": continue
			attacker.attached_energy.erase(energy)
			state.players[owner].discard_card(energy)
			_record_attack_effect_discarded_attached_energy(attacker, energy, state)
			remaining -= 1

class CoinSearch extends EffectSearchDeck:
	var flipper: CoinFlipper
	var heads:=false

	func _init(coin: CoinFlipper) -> void:
		super(1,0,"Pokemon")
		flipper=coin

	func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
		heads=flipper.flip()
		if not heads: return []
		var steps:=super.build_ucis_interaction_steps_spec_steps(card,state)
		for step: Dictionary in steps: step.allow_cancel=false
		return steps

	func execute(card: CardInstance,targets: Array,state: GameState) -> void:
		if heads: super.execute(card,targets,state)

class DrawCards extends BaseEffect:
	var count:=1
	func _init(amount:=1) -> void: count=amount

	func can_use_ability(pokemon: PokemonSlot,state: GameState) -> bool:
		var owner:=pokemon.get_top_card().owner_index
		if state.current_player_index!=owner or state.players[owner].deck.is_empty(): return false
		for flag: Dictionary in pokemon.effects:
			if flag.get("type")=="a_draw_used" and flag.get("turn")==state.turn_number and flag.get("source")==pokemon.get_top_card().instance_id: return false
		return true

	func execute_ability(pokemon: PokemonSlot,_index: int,_targets: Array,state: GameState) -> void:
		if not can_use_ability(pokemon,state): return
		var top:=pokemon.get_top_card()
		_draw_cards_with_log(state,top.owner_index,count,top,"ability")
		pokemon.effects.append({"type":"a_draw_used","turn":state.turn_number,"source":top.instance_id})
