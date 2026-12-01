extends EffectProcessor
var a_preview:=false
var last_status_feedback: Array[Dictionary]=[]
var last_status_coin_start:=0
const Activated=preload("res://AAbility.gd")

func process_pokemon_check(state: GameState) -> Array[PokemonSlot]:
	last_status_coin_start=coin_flipper.consumed.size() if "consumed" in coin_flipper else 0
	var before: Array[Dictionary]=[]
	for side in 2:
		var slot:=state.players[side].active_pokemon
		if slot!=null:
			before.append({"slot":slot,"side":side,"counters":slot.damage_counters,"hp":get_effective_remaining_hp(slot,state),"states":slot.status_conditions.duplicate()})
	var result:=super.process_pokemon_check(state)
	last_status_feedback.clear()
	for saved: Dictionary in before:
		var slot: PokemonSlot=saved.slot
		var damage:=maxi(0,slot.damage_counters-int(saved.counters))
		if damage==0 and saved.states==slot.status_conditions: continue
		last_status_feedback.append({"slot_id":slot.get_instance_id(),"side":saved.side,"damage":damage,"before_hp":saved.hp,"before":saved.states,"after":slot.status_conditions.duplicate()})
	return result

func can_use_victory_star(side: int,state: GameState) -> bool:
	if state.shared_turn_flags.get("a_victory_star_used_"+str(side),-1)==state.turn_number: return false
	for source: PokemonSlot in state.players[side].get_all_pokemon():
		if is_ability_disabled(source,state): continue
		var effect:=get_effect(source.get_card_data().effect_id)
		if effect!=null and effect.has_method("allows_attack_reroll"): return true
	return false

func preserves_evolution_status(state: GameState) -> bool:
	if state.stadium_card==null: return false
	var effect:=get_effect(state.stadium_card.card_data.effect_id)
	return effect!=null and effect.has_method("preserves_evolution_status") and effect.preserves_evolution_status()

func clear_evolution_effects(target: PokemonSlot,_state: GameState) -> void:
	var kept: Array[Dictionary]=[]
	for marker: Dictionary in target.effects:
		if marker.get("type","") not in PokemonSlot._BENCH_CLEAR_EFFECT_TYPES: kept.append(marker)
	target.effects=kept

func process_after_energy_attached_from_hand(side: int,target: PokemonSlot,state: GameState) -> void:
	super.process_after_energy_attached_from_hand(side,target,state)
	if target.attached_energy.is_empty(): return
	var energy: CardInstance=target.attached_energy.back()
	var effect:=get_ability_effect(target,0,state)
	if effect is Activated and effect.condition=="energy" and energy.card_data.card_type=="Basic Energy" and not is_ability_disabled(target,state):
		state.shared_turn_flags.a_trigger_source=target.get_top_card().instance_id
		state.shared_turn_flags.a_trigger_energy_type=energy.card_data.energy_provides

func process_after_evolution_from_hand(side: int,target: PokemonSlot,state: GameState) -> void:
	super.process_after_evolution_from_hand(side,target,state)
	if state.stadium_card==null: return
	var effect:=get_effect(state.stadium_card.card_data.effect_id)
	if effect!=null and effect.has_method("evolution_counters"): target.damage_counters+=int(effect.evolution_counters())*10

func get_a_pokemon_type(target: PokemonSlot,state: GameState) -> String:
	var data:=target.get_card_data()
	if data.name=="银伴战兽GX" and not is_tool_effect_suppressed(target,state):
		for tool: CardInstance in target.get_attached_tools():
			var effect:=get_effect(tool.card_data.effect_id)
			if effect!=null and effect.has_method("memory_type"): return str(effect.memory_type())
	return data.energy_type

func get_a_bench_limit(player: PlayerState,state: GameState) -> int:
	for source: PokemonSlot in state.players[1-player.player_index].get_all_pokemon():
		if is_ability_disabled(source,state): continue
		var effect:=get_effect(source.get_card_data().effect_id)
		if effect!=null and effect.has_method("bench_limit"): return int(effect.bench_limit())
	return 5
## A-era field rules use the same energy accounting for costs, formulas and retreat.

func get_energy_colorless_count(energy: CardInstance,state: GameState=null) -> int:
	if state!=null and energy!=null and energy.card_data.card_type=="Basic Energy" and energy.card_data.energy_provides=="G":
		var owner:=energy.owner_index
		var attached:=false
		for target: PokemonSlot in state.players[owner].get_all_pokemon():
			if energy in target.attached_energy: attached=true; break
		if attached:
			for source: PokemonSlot in state.players[owner].get_all_pokemon():
				if is_ability_disabled(source,state): continue
				var ability:=get_effect(source.get_card_data().effect_id)
				if ability!=null and ability.has_method("doubles_basic_grass"): return 2
	return super.get_energy_colorless_count(energy,state)

func get_attacker_modifier(attacker: PokemonSlot,state: GameState,defender: PokemonSlot=null) -> int:
	var result:=super.get_attacker_modifier(attacker,state,defender)
	var bonus: Dictionary=state.shared_turn_flags.get("a_kukui",{})
	var owner:=attacker.get_top_card().owner_index
	if bonus.get("turn")==state.turn_number and bonus.get("owner")==owner and defender==state.players[1-owner].active_pokemon: result+=20
	for marker: Dictionary in attacker.effects:
		if marker.get("a_turn_rule")=="outgoing_reduction" and marker.get("source")==attacker.get_top_card().instance_id and marker.get("active_turn")==state.turn_number: result-=int(marker.value)
	return result

func get_attack_damage_modifier(attacker: PokemonSlot,defender: PokemonSlot,attack: Dictionary,state: GameState,targets: Array=[],index: int=-999999) -> int:
	var result:=super.get_attack_damage_modifier(attacker,defender,attack,state,targets,index)
	for marker: Dictionary in attacker.effects:
		if marker.has("a_boost") and marker.get("source")==attacker.get_top_card().instance_id and marker.get("active_turn")==state.turn_number and marker.get("attack_name")==attack.get("name"): result+=int(marker.a_boost)
	return result

func can_heal_pokemon(target: PokemonSlot,state: GameState) -> bool:
	for marker: Dictionary in target.effects:
		if marker.get("a_turn_rule")=="heal_lock" and marker.get("source")==target.get_top_card().instance_id and marker.get("active_turn")==state.turn_number: return false
	return super.can_heal_pokemon(target,state)

func prevents_card_from_hand(side: int,card: CardInstance,state: GameState) -> bool:
	var lock: Dictionary=state.shared_turn_flags.get("a_special_energy_lock",{})
	if lock.get("owner")==side and lock.get("turn")==state.turn_number and card.card_data.card_type=="Special Energy": return true
	return super.prevents_card_from_hand(side,card,state)

func process_after_attack_damage(defender: PokemonSlot,attacker: PokemonSlot,damage: int,state: GameState,targets: Array=[]) -> void:
	super.process_after_attack_damage(defender,attacker,damage,state,targets)
	if damage<=0 or attacker==null or attacker.get_top_card().owner_index==defender.get_top_card().owner_index: return
	for marker: Dictionary in defender.effects:
		if marker.has("a_shell") and marker.get("source")==defender.get_top_card().instance_id and marker.get("turn")==state.turn_number-1:
			if not is_attack_effect_prevented_by_defender_ability(defender,attacker,state) and not prevents_counter_placement(defender,attacker,state): attacker.damage_counters+=int(marker.a_shell)

func prevents_special_status(target: PokemonSlot,state: GameState,status: String="") -> bool:
	if super.prevents_special_status(target,state,status): return true
	for source: PokemonSlot in state.players[target.get_top_card().owner_index].get_all_pokemon():
		if is_ability_disabled(source,state): continue
		var effect:=get_effect(source.get_card_data().effect_id)
		if effect!=null and effect.has_method("protects_status_target") and effect.protects_status_target(target,state): return true
	return false

func is_damage_prevented_by_defender_ability(attacker: PokemonSlot,defender: PokemonSlot,state: GameState) -> bool:
	if has_a_protection(defender,state,false,attacker): return true
	if super.is_damage_prevented_by_defender_ability(attacker,defender,state): return true
	if attacker==null or defender==null: return false
	var owner:=defender.get_top_card().owner_index
	for source: PokemonSlot in state.players[owner].get_all_pokemon():
		if is_ability_disabled(source,state): continue
		var ability:=get_effect(source.get_card_data().effect_id)
		if ability!=null and ability.has_method("protects_bench_damage") and defender in state.players[owner].bench and attacker.get_top_card().owner_index!=owner: return true
	return false

func has_a_protection(target: PokemonSlot,state: GameState,effects_too:=false,attacker: PokemonSlot=null) -> bool:
	if target==null: return false
	for marker: Dictionary in target.effects:
		if marker.get("basic_only",false) and (attacker==null or not attacker.get_card_data().is_basic_pokemon()): continue
		if marker.get("a_protection",false) and marker.get("source")==target.get_top_card().instance_id and marker.get("turn")==state.turn_number-1 and (not effects_too or marker.get("block_effects",false)): return true
	return false

func is_attack_effect_prevented_by_defender_ability(attacker: PokemonSlot,defender: PokemonSlot,state: GameState) -> bool:
	return has_a_protection(defender,state,true) or super.is_attack_effect_prevented_by_defender_ability(attacker,defender,state)

func prevents_counter_placement(attacker: PokemonSlot,target: PokemonSlot,state: GameState) -> bool:
	var owner:=target.get_top_card().owner_index
	if attacker.get_top_card().owner_index==owner: return false
	for source: PokemonSlot in state.players[owner].get_all_pokemon():
		if is_ability_disabled(source,state): continue
		var ability:=get_effect(source.get_card_data().effect_id)
		if ability!=null and ability.has_method("protects_bench_counters") and target in state.players[owner].bench: return true
	return false

func apply_target_damage(attacker: PokemonSlot,target: PokemonSlot,raw: int,state: GameState,index: int,ignore_wr:=false,ignore_effects:=false) -> void:
	var owner:=target.get_top_card().owner_index
	var active:=state.players[owner].active_pokemon==target
	if not ignore_effects and is_damage_prevented_by_defender_ability(attacker,target,state): return
	var opposing:=owner!=attacker.get_top_card().owner_index
	var outgoing:=get_attacker_modifier(attacker,state,target) if active and opposing else 0
	var incoming:=0 if ignore_effects else get_defender_modifier(target,state,attacker)
	var damage:=DamageCalculator.new().calculate_damage(attacker,target,{"damage":str(raw)},state,0,outgoing,incoming,not active or ignore_wr,not active or ignore_wr,get_weakness_value_override(attacker,target,state),get_weakness_energy_override(attacker,target,state))
	var previous:=target.damage_counters
	target.damage_counters+=damage
	finish_attack_text_damage(attacker,target,damage,previous,state)

func get_weakness_value_override(attacker: PokemonSlot,defender: PokemonSlot,state: GameState) -> String:
	if state.stadium_card!=null:
		var stadium:=get_effect(state.stadium_card.card_data.effect_id)
		if stadium!=null and stadium.has_method("removes_weakness") and stadium.removes_weakness(defender): return "x1"
	if not is_tool_effect_suppressed(defender,state):
		for tool: CardInstance in defender.get_attached_tools():
			var effect:=get_effect(tool.card_data.effect_id)
			if effect!=null and effect.has_method("ignores_weakness_when_defending") and effect.ignores_weakness_when_defending(defender,state): return "x1"
	return super.get_weakness_value_override(attacker,defender,state)
