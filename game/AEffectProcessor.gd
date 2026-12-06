extends EffectProcessor
var a_preview:=false
var last_status_feedback: Array[Dictionary]=[]
var last_status_coin_start:=0
const Activated=preload("res://AAbility.gd")

func is_card_ability_disabled(card: CardInstance,state: GameState) -> bool:
	var source:=PokemonSlot.new()
	source.pokemon_stack.append(card)
	return is_ability_disabled(source,state)

func is_ability_disabled(source: PokemonSlot,state: GameState=null) -> bool:
	if super.is_ability_disabled(source,state): return true
	if state==null or source==null or source.get_card_data().mechanic not in ["GX","EX"]: return false
	var effect:=get_effect(source.get_card_data().effect_id)
	if effect!=null and effect.has_method("is_freezing_gaze"): return false
	var active:=state.players[1-source.get_top_card().owner_index].active_pokemon
	if active==null: return false
	var aura:=get_effect(active.get_card_data().effect_id)
	return aura!=null and aura.has_method("is_freezing_gaze") and not super.is_ability_disabled(active,state)

func burning_energy(energy: CardInstance,state: GameState) -> bool:
	if state==null or energy==null: return false
	var rule: Dictionary=state.shared_turn_flags.get("b_burning_energy",{})
	if rule.get("owner")!=energy.owner_index or rule.get("turn")!=state.turn_number: return false
	for target: PokemonSlot in state.players[energy.owner_index].get_all_pokemon():
		if energy in target.attached_energy: return true
	return false

func get_energy_types(energy: CardInstance,state: GameState=null) -> PackedStringArray:
	return PackedStringArray(["R"]) if burning_energy(energy,state) else super.get_energy_types(energy,state)

func get_energy_type(energy: CardInstance,state: GameState=null) -> String:
	return "R" if burning_energy(energy,state) else super.get_energy_type(energy,state)

func earth_aura(attacker: PokemonSlot,state: GameState) -> bool:
	if attacker==null: return false
	var effect:=get_effect(attacker.get_card_data().effect_id)
	return effect!=null and effect.has_method("ignores_attack_weakness_resistance") and not is_ability_disabled(attacker,state)

func attack_ignores_weakness(attacker: PokemonSlot,index: int,state: GameState,targets: Array=[]) -> bool:
	return earth_aura(attacker,state) or super.attack_ignores_weakness(attacker,index,state,targets)

func attack_ignores_resistance(attacker: PokemonSlot,index: int,state: GameState,targets: Array=[]) -> bool:
	return earth_aura(attacker,state) or super.attack_ignores_resistance(attacker,index,state,targets)

func apply_attack_damage_survival_tool(defender: PokemonSlot,attacker: PokemonSlot,state: GameState,previous_damage: int) -> bool:
	for marker: Dictionary in defender.effects:
		if marker.get("type")=="b_endure" and marker.get("source")==defender.get_top_card().instance_id and marker.get("turn")==state.turn_number-1 and is_effectively_knocked_out(defender,state):
			defender.damage_counters=get_effective_max_hp(defender,state)-10
			return true
	return super.apply_attack_damage_survival_tool(defender,attacker,state,previous_damage)

func has_attack_damage_survival_hook(defender: PokemonSlot,state: GameState) -> bool:
	if defender!=null:
		for marker: Dictionary in defender.effects:
			if marker.get("type")=="b_endure" and marker.get("source")==defender.get_top_card().instance_id and marker.get("turn")==state.turn_number-1: return true
	return super.has_attack_damage_survival_hook(defender,state)

func get_burn_damage_bonus(target: PokemonSlot,state: GameState) -> int:
	var bonus:=super.get_burn_damage_bonus(target,state)
	for source: PokemonSlot in state.players[1-target.get_top_card().owner_index].get_all_pokemon():
		var effect:=get_effect(source.get_card_data().effect_id)
		if effect!=null and effect.has_method("burn_damage_total_for") and not is_ability_disabled(source,state):
			bonus=maxi(bonus,int(effect.burn_damage_total_for(source,target,state))-20)
	return bonus

func get_hp_modifier(target: PokemonSlot,state: GameState=null) -> int:
	var result:=super.get_hp_modifier(target,state)
	if state==null: return result
	for source: PokemonSlot in state.players[target.get_top_card().owner_index].get_all_pokemon():
		var effect:=get_effect(source.get_card_data().effect_id)
		if effect!=null and effect.has_method("get_team_hp_modifier") and not is_ability_disabled(source,state):
			result+=int(effect.get_team_hp_modifier(source,target,state))
	return result

func get_granted_attacks(pokemon: PokemonSlot,state: GameState) -> Array[Dictionary]:
	var entries:=super.get_granted_attacks(pokemon,state)
	if pokemon==null: return entries
	for energy: CardInstance in pokemon.attached_energy:
		var effect:=get_effect(energy.card_data.effect_id)
		if effect!=null and effect.has_method("get_earlier_attacks") and not is_special_energy_suppressed(energy,state):
			entries.append_array(effect.get_earlier_attacks(pokemon,energy,state))
	return entries

func process_pokemon_check(state: GameState) -> Array[PokemonSlot]:
	last_status_coin_start=coin_flipper.consumed.size() if "consumed" in coin_flipper else 0
	var before: Array[Dictionary]=[]
	for side in 2:
		var slot:=state.players[side].active_pokemon
		if slot!=null:
			before.append({"slot":slot,"side":side,"counters":slot.damage_counters,"hp":get_effective_remaining_hp(slot,state),"states":slot.status_conditions.duplicate()})
	var result:=super.process_pokemon_check(state)
	for player: PlayerState in state.players:
		for target: PokemonSlot in player.get_all_pokemon():
			for marker: Dictionary in target.effects:
				if marker.get("type")=="b_doom_dream" and marker.get("turn")==state.turn_number and marker.get("top_instance_id")==target.get_top_card().instance_id:
					target.damage_counters=get_effective_max_hp(target,state)
					if target not in result: result.append(target)
	if state.stadium_card!=null:
		var stadium:=get_effect(state.stadium_card.card_data.effect_id)
		if stadium!=null and stadium.has_method("apply_stadium_checkup"):
			stadium.apply_stadium_checkup(state,result)
	last_status_feedback.clear()
	for saved: Dictionary in before:
		var slot: PokemonSlot=saved.slot
		var damage:=maxi(0,slot.damage_counters-int(saved.counters))
		if damage==0 and saved.states==slot.status_conditions: continue
		last_status_feedback.append({"slot_id":slot.get_instance_id(),"side":saved.side,"damage":damage,"before_hp":saved.hp,"before":saved.states,"after":slot.status_conditions.duplicate()})
	return result

func can_recover_burn_during_check(state: GameState) -> bool:
	if state.stadium_card==null: return true
	var stadium:=get_effect(state.stadium_card.card_data.effect_id)
	return stadium==null or not stadium.has_method("prevents_burn_recovery") or not stadium.prevents_burn_recovery()

func can_use_victory_star(side: int,state: GameState) -> bool:
	if state.shared_turn_flags.get("a_victory_star_used_"+str(side),-1)==state.turn_number: return false
	for source: PokemonSlot in state.players[side].get_all_pokemon():
		var effect:=get_effect(source.get_card_data().effect_id)
		if effect!=null and effect.has_method("allows_attack_reroll") and not is_ability_disabled(source,state):
			return true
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
		var effect:=get_effect(source.get_card_data().effect_id)
		if effect!=null and effect.has_method("bench_limit") and not is_ability_disabled(source,state):
			return int(effect.bench_limit())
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
				var ability:=get_effect(source.get_card_data().effect_id)
				if ability!=null and ability.has_method("doubles_basic_grass") and not is_ability_disabled(source,state):
					return 2
	return super.get_energy_colorless_count(energy,state)

func get_attacker_modifier(attacker: PokemonSlot,state: GameState,defender: PokemonSlot=null) -> int:
	var result:=super.get_attacker_modifier(attacker,state,defender)
	var bonus: Dictionary=state.shared_turn_flags.get("a_kukui",{})
	if defender==state.players[1-attacker.get_top_card().owner_index].active_pokemon and attacker.get_card_data().is_ultra_beast():
		for energy: CardInstance in attacker.attached_energy:
			var effect:=get_effect(energy.card_data.effect_id)
			if effect!=null and "rule" in effect and effect.rule=="beast_energy" and not is_special_energy_suppressed(energy,state): result+=30
	var owner:=attacker.get_top_card().owner_index
	if bonus.get("turn")==state.turn_number and bonus.get("owner")==owner and defender==state.players[1-owner].active_pokemon: result+=20
	if state.stadium_card!=null and defender!=null and defender==state.players[1-owner].active_pokemon:
		var stadium:=get_effect(state.stadium_card.card_data.effect_id)
		if stadium!=null and stadium.has_method("get_stadium_active_bonus"):
			result+=stadium.get_stadium_active_bonus(get_a_pokemon_type(attacker,state))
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
	var trainers: Dictionary=state.shared_turn_flags.get("b_trainer_lock",{})
	if trainers.get("owner")==side and trainers.get("turn")==state.turn_number and card.card_data.card_type in ["Item","Tool","Supporter","Stadium"]: return true
	var lock: Dictionary=state.shared_turn_flags.get("a_special_energy_lock",{})
	if lock.get("owner")==side and lock.get("turn")==state.turn_number and card.card_data.card_type=="Special Energy": return true
	return super.prevents_card_from_hand(side,card,state)

func get_card_from_hand_block_reason(side: int,card: CardInstance,state: GameState) -> String:
	var trainers: Dictionary=state.shared_turn_flags.get("b_trainer_lock",{})
	if trainers.get("owner")==side and trainers.get("turn")==state.turn_number and card.card_data.card_type in ["Item","Tool","Supporter","Stadium"]:
		return "受到对手招式效果影响，本回合不能从手牌使用训练家卡。"
	var lock: Dictionary=state.shared_turn_flags.get("a_special_energy_lock",{})
	if lock.get("owner")==side and lock.get("turn")==state.turn_number and card.card_data.card_type=="Special Energy":
		return "受到对手招式效果影响，本回合不能从手牌附着特殊能量。"
	return super.get_card_from_hand_block_reason(side,card,state)

func process_after_attack_damage(defender: PokemonSlot,attacker: PokemonSlot,damage: int,state: GameState,targets: Array=[]) -> void:
	super.process_after_attack_damage(defender,attacker,damage,state,targets)
	if damage<=0 or attacker==null or attacker.get_top_card().owner_index==defender.get_top_card().owner_index: return
	for marker: Dictionary in defender.effects:
		if marker.has("a_shell") and marker.get("source")==defender.get_top_card().instance_id and marker.get("turn")==state.turn_number-1:
			if not is_attack_effect_prevented_by_defender_ability(defender,attacker,state) and not prevents_counter_placement(defender,attacker,state): attacker.damage_counters+=int(marker.a_shell)

func prevents_special_status(target: PokemonSlot,state: GameState,status: String="") -> bool:
	if super.prevents_special_status(target,state,status): return true
	for source: PokemonSlot in state.players[target.get_top_card().owner_index].get_all_pokemon():
		var effect:=get_effect(source.get_card_data().effect_id)
		if effect!=null and effect.has_method("protects_status_target") and not is_ability_disabled(source,state):
			if effect.protects_status_target(target,state): return true
	return false

func is_damage_prevented_by_defender_ability(attacker: PokemonSlot,defender: PokemonSlot,state: GameState) -> bool:
	var guard: Dictionary=state.shared_turn_flags.get("b_lusamine",{})
	if defender!=null and attacker!=null and guard.get("turn")==state.turn_number and guard.get("owner")==defender.get_top_card().owner_index and attacker.get_top_card().owner_index!=defender.get_top_card().owner_index and defender.get_card_data().is_ultra_beast(): return true
	if has_a_protection(defender,state,false,attacker): return true
	if super.is_damage_prevented_by_defender_ability(attacker,defender,state): return true
	if attacker==null or defender==null: return false
	var owner:=defender.get_top_card().owner_index
	if attacker.get_top_card().owner_index!=owner and not is_tool_effect_suppressed(defender,state):
		state.shared_turn_flags["_draw_effect_processor"]=self
		for tool: CardInstance in defender.get_attached_tools():
			var effect:=get_effect(tool.card_data.effect_id)
			if effect!=null and effect.has_method("prevents_tool_damage") and effect.prevents_tool_damage(attacker,defender,state): return true
	for source: PokemonSlot in state.players[owner].get_all_pokemon():
		var ability:=get_effect(source.get_card_data().effect_id)
		if ability==null: continue
		var protects_team:=ability.has_method("prevents_team_damage")
		var protects_bench:=ability.has_method("protects_bench_damage")
		if not (protects_team or protects_bench) or is_ability_disabled(source,state): continue
		if protects_team and ability.prevents_team_damage(source,attacker,defender,state): return true
		if protects_bench and defender in state.players[owner].bench and attacker.get_top_card().owner_index!=owner: return true
	return false

func has_a_protection(target: PokemonSlot,state: GameState,effects_too:=false,attacker: PokemonSlot=null) -> bool:
	if target==null: return false
	for marker: Dictionary in target.effects:
		if marker.get("basic_only",false) and (attacker==null or not attacker.get_card_data().is_basic_pokemon()): continue
		match str(marker.get("attacker_filter","")):
			"gx":
				if attacker==null or attacker.get_card_data().mechanic not in ["GX","EX"]: continue
			"dragon":
				if attacker==null or get_a_pokemon_type(attacker,state)!="N": continue
			"ability":
				if attacker==null or attacker.get_card_data().abilities.is_empty(): continue
		if marker.get("a_protection",false) and marker.get("source")==target.get_top_card().instance_id and marker.get("turn")==state.turn_number-1 and (not effects_too or marker.get("block_effects",false)): return true
	return false

func is_attack_effect_prevented_by_defender_ability(attacker: PokemonSlot,defender: PokemonSlot,state: GameState) -> bool:
	return has_a_protection(defender,state,true,attacker) or super.is_attack_effect_prevented_by_defender_ability(attacker,defender,state)

func prevents_counter_placement(attacker: PokemonSlot,target: PokemonSlot,state: GameState) -> bool:
	var owner:=target.get_top_card().owner_index
	if attacker.get_top_card().owner_index==owner: return false
	if not is_tool_effect_suppressed(target,state):
		for tool: CardInstance in target.get_attached_tools():
			var effect:=get_effect(tool.card_data.effect_id)
			if effect!=null and effect.has_method("protects_from_counters") and effect.protects_from_counters(target): return true
	for source: PokemonSlot in state.players[owner].get_all_pokemon():
		var ability:=get_effect(source.get_card_data().effect_id)
		if ability!=null and ability.has_method("protects_bench_counters") and not is_ability_disabled(source,state):
			if target in state.players[owner].bench: return true
	return false

func calculate_target_damage(attacker: PokemonSlot,target: PokemonSlot,raw: int,state: GameState,ignore_wr:=false,ignore_effects:=false,attack_index: int=-1) -> int:
	var owner:=target.get_top_card().owner_index
	var active:=state.players[owner].active_pokemon==target
	ignore_effects=ignore_effects or attack_index>=0 and attack_ignores_defender_effects(attacker,attack_index,state)
	if not ignore_effects and is_damage_prevented_by_defender_ability(attacker,target,state): return 0
	var ignore_weakness:=not active or ignore_wr or attack_index>=0 and attack_ignores_weakness(attacker,attack_index,state)
	var ignore_resistance:=not active or ignore_wr or attack_index>=0 and attack_ignores_resistance(attacker,attack_index,state)
	var opposing:=owner!=attacker.get_top_card().owner_index
	var outgoing:=get_attacker_modifier(attacker,state,target) if active and opposing else 0
	var incoming:=0 if ignore_effects else get_defender_modifier(target,state,attacker)
	return DamageCalculator.new().calculate_damage(attacker,target,{"damage":str(raw)},state,0,outgoing,incoming,ignore_weakness,ignore_resistance,get_weakness_value_override(attacker,target,state),get_weakness_energy_override(attacker,target,state))

func apply_target_damage(attacker: PokemonSlot,target: PokemonSlot,raw: int,state: GameState,index: int,ignore_wr:=false,ignore_effects:=false) -> void:
	var damage:=calculate_target_damage(attacker,target,raw,state,ignore_wr,ignore_effects,index)
	if damage<=0: return
	var previous:=target.damage_counters
	target.damage_counters+=damage
	finish_attack_text_damage(attacker,target,damage,previous,state)

func get_weakness_value_override(attacker: PokemonSlot,defender: PokemonSlot,state: GameState) -> String:
	for source: PokemonSlot in state.players[defender.get_top_card().owner_index].get_all_pokemon():
		var effect:=get_effect(source.get_card_data().effect_id)
		if effect!=null and effect.has_method("removes_team_weakness") and not is_ability_disabled(source,state):
			if effect.removes_team_weakness(defender): return "x1"
	if state.stadium_card!=null:
		var stadium:=get_effect(state.stadium_card.card_data.effect_id)
		if stadium!=null and stadium.has_method("removes_weakness") and stadium.removes_weakness(defender): return "x1"
	if not is_tool_effect_suppressed(defender,state):
		for tool: CardInstance in defender.get_attached_tools():
			var effect:=get_effect(tool.card_data.effect_id)
			if effect!=null and effect.has_method("ignores_weakness_when_defending") and effect.ignores_weakness_when_defending(defender,state): return "x1"
	return super.get_weakness_value_override(attacker,defender,state)

func b_attack_cost(slot: PokemonSlot,attack: Dictionary,state: GameState) -> String:
	var cost:=CardData.normalize_attack_cost(attack.get("cost",""))
	if slot.get_card_data().effect_id=="" or state==null: return cost
	if slot.get_card_data().name=="铁火辉夜" and attack.get("name")=="月帆" and state.players[0].prizes.size()+state.players[1].prizes.size()==6: cost="M"
	if state.stadium_card!=null and get_a_pokemon_type(slot,state)=="L":
		var stadium:=get_effect(state.stadium_card.card_data.effect_id)
		if stadium!=null and "rule" in stadium and stadium.rule=="mountain":
			var index:=cost.find("L")
			if index>=0: cost=cost.substr(0,index)+cost.substr(index+1)
	return cost

func is_protected_from_opponent_hand_trainer_effect(target: PokemonSlot,trainer: CardInstance,state: GameState) -> bool:
	if super.is_protected_from_opponent_hand_trainer_effect(target,trainer,state): return true
	if target==null or trainer==null or trainer.card_data.card_type!="Supporter" or target.get_top_card().owner_index==trainer.owner_index or get_a_pokemon_type(target,state)!="Y": return false
	for source: PokemonSlot in state.players[target.get_top_card().owner_index].bench:
		var effect:=get_effect(source.get_card_data().effect_id)
		if effect!=null and effect.has_method("is_mysterious_buzz") and not is_ability_disabled(source,state):
			return true
	return false

func can_use_ability(pokemon: PokemonSlot,state: GameState,index: int=0) -> bool:
	if pokemon!=null and index==0 and pokemon.get_card_data().field_pokemon_hp>0:
		return get_effect(pokemon.get_card_data().effect_id).can_use_ability(pokemon,state)
	return super.can_use_ability(pokemon,state,index)

func get_ability_unusable_reason(pokemon: PokemonSlot,state: GameState,index: int=0) -> String:
	if pokemon!=null and index==0 and pokemon.get_card_data().field_pokemon_hp>0:
		return "" if can_use_ability(pokemon,state,index) else "只能在自己的主要阶段弃置化石"
	return super.get_ability_unusable_reason(pokemon,state,index)
