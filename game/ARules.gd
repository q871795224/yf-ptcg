extends GameStateMachine
## A-era additions alongside the upstream rules. Replays rebuild GX use by accepted commands.
const Activated = preload("res://AAbility.gd")
const Effects = preload("res://AEffects.gd")
var gx_used := [false, false]
var a_recipes: Dictionary = {}
const Damage = preload("res://ADamage.gd")

func _record_knockout_identity(player_index: int,source: PokemonSlot) -> void:
	super._record_knockout_identity(player_index,source)
	if source==null: return
	var key:="b_knockout_types:%d:%d" % [player_index,game_state.turn_number]
	var types: Array=game_state.shared_turn_flags.get(key,[])
	var type: String=effect_processor.get_a_pokemon_type(source,game_state)
	if type not in types: types.append(type)
	game_state.shared_turn_flags[key]=types

func can_reuse_gx(side: int,source: PokemonSlot=null) -> bool:
	var permit: Dictionary=game_state.shared_turn_flags.get("b_bonnie",{})
	var target:=source if source!=null else game_state.players[side].active_pokemon
	return target!=null and target.get_card_data().name=="基格尔德GX" and permit.get("owner")==side and permit.get("turn")==game_state.turn_number

func evolve_pokemon(side: int,card: CardInstance,target: PokemonSlot) -> bool:
	if not super.evolve_pokemon(side,card,target): return false
	_resolve_mid_turn_knockouts()
	return true

func can_use_a_discard_ability(side: int,card: CardInstance) -> bool:
	if card==null or card.owner_index!=side: return false
	var effect:=effect_processor.get_effect(card.card_data.effect_id)
	if effect==null or not effect.has_method("can_use_from_discard"): return false
	if effect_processor.is_card_ability_disabled(card,game_state): return false
	return effect.can_use_from_discard(card,game_state)

func use_a_discard_ability(side: int,card: CardInstance,targets: Array) -> bool:
	if not can_use_a_discard_ability(side,card): return false
	var effect:=effect_processor.get_effect(card.card_data.effect_id)
	effect.execute_from_discard(card,targets,game_state)
	_log_action(GameAction.ActionType.USE_ABILITY,side,{"pokemon_name":card.get_name(),"ability":"复原"},"达克莱伊GX 使用复原，放于备战区")
	_enforce_current_bench_limits("discard_ability",side)
	_resolve_mid_turn_knockouts()
	return true

func retreat(side: int,energies: Array[CardInstance],target: PokemonSlot) -> bool:
	var active:=game_state.players[side].active_pokemon
	var return_energy:=false
	if active!=null and not effect_processor.is_tool_effect_suppressed(active,game_state):
		for tool: CardInstance in active.get_attached_tools():
			var effect:=effect_processor.get_effect(tool.card_data.effect_id)
			if effect!=null and effect.has_method("returns_retreat_energy"): return_energy=true
	if not super.retreat(side,energies,target): return false
	if return_energy:
		for energy: CardInstance in energies:
			if energy in game_state.players[side].discard_pile:
				game_state.players[side].discard_pile.erase(energy)
				game_state.players[side].hand.append(energy)
		_log_action(GameAction.ActionType.RETREAT,side,{"energy_returned_to_hand":energies.size()},"冲刺腰包将撤退使用的能量放回手牌")
	return true

func _maybe_request_heavy_baton_choice(side: int,target: PokemonSlot,is_active: bool) -> bool:
	var tool:=_get_heavy_baton_effect(target)
	if tool==null or not tool.has_method("requires_explicit_energy_choice"): return super._maybe_request_heavy_baton_choice(side,target,is_active)
	if _get_heavy_baton_transferable_energy(target).is_empty() or _get_available_heavy_baton_targets(side,target).is_empty(): return false
	_pending_heavy_baton_player_index=side
	_pending_heavy_baton_slot=target
	_pending_heavy_baton_is_active=is_active
	return true

func resolve_a_baton_choice(side: int,target: PokemonSlot,energies: Array[CardInstance]) -> bool:
	if _pending_heavy_baton_player_index!=side or _pending_heavy_baton_slot==null: return false
	if not energies.is_empty(): return resolve_heavy_baton_choice_with_energy(side,target,energies)
	var pending:=_pending_heavy_baton_slot
	var was_active:=_pending_heavy_baton_is_active
	_pending_heavy_baton_player_index=-1
	_pending_heavy_baton_slot=null
	_pending_heavy_baton_is_active=false
	var completed:=_finalize_knockout(side,pending,was_active)
	if completed and game_state.phase==GameState.GamePhase.POKEMON_CHECK: _check_all_knockouts()
	return true

func resolve_a_warp_choice(side: int,target: PokemonSlot) -> bool:
	var pending: Dictionary=game_state.shared_turn_flags.get("a_warp_energy",{})
	var p:=game_state.players[side]
	if pending.get("owner")!=side or p.active_pokemon==null or pending.get("source")!=p.active_pokemon.get_top_card().instance_id or target not in p.bench: return false
	if not FieldTransition.switch_active_with_bench(game_state,side,target,"warp_energy"): return false
	game_state.shared_turn_flags.erase("a_warp_energy")
	return true

func register_a_effects(spec: Dictionary={}) -> void:
	if spec.has("a_effects"):
		rule_validator=preload("res://ARuleValidator.gd").new()
		coin_flipper=preload("res://APlannedCoins.gd").new(coin_flipper.random_event_port)
		effect_processor.prepare_for_disposal()
		effect_processor=preload("res://AEffectProcessor.gd").new(coin_flipper)
		effect_processor.bind_game_state_machine(self)
		game_state.shared_turn_flags["_draw_effect_processor"]=effect_processor
		a_recipes=preload("res://ARegistry.gd").register(self,spec)
		return
	effect_processor.register_effect("a:hau", EffectDrawCards.new(3))
	effect_processor.register_effect("a:lillie", Effects.Lillie.new())
	effect_processor.register_effect("a:potion", Effects.Potion.new())
	effect_processor.register_attack_effect("a:charizard-gx", Effects.CrimsonStorm.new())
	effect_processor.register_attack_effect("a:charizard-gx", AttackMillOpponentDeck.new(10, 2))

func is_gx_attack(side: int, index: int) -> bool:
	var active := game_state.players[side].active_pokemon
	return active != null and index >= 0 and index < active.get_card_data().attacks.size() and bool(active.get_card_data().attacks[index].get("is_gx_attack", false))

func can_use_attack(player_index: int, attack_index: int) -> bool:
	if player_index not in [0, 1]: return false
	if is_gx_attack(player_index, attack_index) and gx_used[player_index] and not can_reuse_gx(player_index): return false
	return super.can_use_attack(player_index, attack_index)

func get_attack_unusable_reason(player_index: int, attack_index: int) -> String:
	if is_gx_attack(player_index, attack_index) and gx_used[player_index] and not can_reuse_gx(player_index): return "本局已经使用过 GX 招式"
	return super.get_attack_unusable_reason(player_index, attack_index)

func use_attack(player_index: int, attack_index: int, targets: Array = []) -> bool:
	if not can_use_attack(player_index, attack_index): return false
	var gx := is_gx_attack(player_index, attack_index)
	var before:=action_log.size()
	var source:=game_state.players[player_index].active_pokemon
	var attack: Dictionary=source.get_card_data().attacks[attack_index].duplicate(true)
	var option:={"source_effect_id":source.get_card_data().effect_id,"attack_index":attack_index,"attack":attack}
	var turn:=game_state.turn_number
	var accepted := super.use_attack(player_index, attack_index, targets)
	if accepted and attack_completed(player_index,before): game_state.shared_turn_flags.b_last_attack={"side":player_index,"turn":turn,"attack":attack,"option":option}
	if accepted and gx and (attack_completed(player_index,before) or game_state.is_game_over()): gx_used[player_index] = true
	return accepted

func attack_completed(side: int,start: int) -> bool:
	for i in range(start,action_log.size()):
		if action_log[i].action_type==GameAction.ActionType.ATTACK and action_log[i].player_index==side: return true
	return false

func use_granted_attack(side: int,attacker: PokemonSlot,attack: Dictionary,targets: Array=[]) -> bool:
	if bool(attack.get("is_gx_attack",false)) and gx_used[side] and not can_reuse_gx(side,attacker): return false
	var before:=action_log.size()
	var turn:=game_state.turn_number
	var accepted:=super.use_granted_attack(side,attacker,attack,targets)
	if accepted and attack_completed(side,before): game_state.shared_turn_flags.b_last_attack={"side":side,"turn":turn,"attack":attack.duplicate(true),"option":{"source_effect_id":attack.original_effect_id,"attack_index":attack.original_attack_index,"attack":attack.duplicate(true)}}
	if accepted and bool(attack.get("is_gx_attack",false)) and (attack_completed(side,before) or game_state.is_game_over()): gx_used[side]=true
	return accepted

func get_granted_preview_damage(side: int,attack: Dictionary) -> int:
	effect_processor.a_preview=true
	var result:=_calculate_attack_damage(game_state.players[side].active_pokemon,game_state.players[1-side].active_pokemon,attack,-1)
	effect_processor.a_preview=false
	return result

func _calculate_attack_damage(attacker: PokemonSlot, defender: PokemonSlot, attack: Dictionary,
		attack_index: int=0, targets: Array=[]) -> int:
	var effect_id: String = attack.get("original_effect_id",attacker.get_card_data().effect_id)
	var index: int = attack_index if attack_index>=0 else int(attack.get("original_attack_index",-1))
	var recipes: Array = a_recipes.get(effect_id,{}).get("attacks",[])
	if index<0 or index>=recipes.size():
		return super._calculate_attack_damage(attacker,defender,attack,attack_index,targets)
	if str(attack.get("damage",""))=="" and recipes[index].damage.get("kind","fixed")=="fixed": return 0
	if recipes[index].damage.get("kind")=="copy" and not targets.is_empty() and targets[0] is Dictionary:
		var copied: Array=targets[0].get("copied_attack",[])
		if not copied.is_empty() and str(copied[0].attack.get("damage",""))=="":
			var source_recipes: Array=a_recipes.get(str(copied[0].source_effect_id),{}).get("attacks",[])
			var source_index:=int(copied[0].attack_index)
			if source_index>=0 and source_index<source_recipes.size() and source_recipes[source_index].damage.get("kind")=="fixed": return 0
	var evaluated:=attack.duplicate()
	evaluated.damage=str(Damage.evaluate(recipes[index].damage,attacker,defender,game_state,coin_flipper,effect_processor,effect_processor.a_preview))
	return super._calculate_attack_damage(attacker,defender,evaluated,attack_index,targets)

func get_attack_preview_damage(player_index: int, attack_index: int) -> int:
	if player_index not in [0,1]: return 0
	var attacker:=game_state.players[player_index].active_pokemon
	var defender:=game_state.players[1-player_index].active_pokemon
	if attacker==null or defender==null or attack_index<0 or attack_index>=attacker.get_card_data().attacks.size(): return 0
	var recipes: Array = a_recipes.get(attacker.get_card_data().effect_id,{}).get("attacks",[])
	if attack_index>=recipes.size(): return super.get_attack_preview_damage(player_index,attack_index)
	var evaluated:=attacker.get_card_data().attacks[attack_index].duplicate()
	if str(evaluated.get("damage",""))=="" and recipes[attack_index].damage.get("kind","fixed")=="fixed": return 0
	evaluated.damage=str(Damage.evaluate(recipes[attack_index].damage,attacker,defender,game_state,coin_flipper,effect_processor,true))
	effect_processor.a_preview=true
	var result:=super._calculate_attack_damage(attacker,defender,evaluated,attack_index)
	effect_processor.a_preview=false
	return result

func _get_knockout_prize_count(slot: PokemonSlot) -> int:
	for marker: Dictionary in slot.effects:
		if marker.get("type")=="b_no_prizes" and marker.get("turn")==game_state.turn_number-1 and marker.get("top_instance_id")==slot.get_top_card().instance_id: return 0
	var count:=super._get_knockout_prize_count(slot)
	if not effect_processor.is_tool_effect_suppressed(slot,game_state):
		for tool: CardInstance in slot.get_attached_tools():
			var effect:=effect_processor.get_effect(tool.card_data.effect_id)
			if effect is Activated and effect.delegate.has_method("is_life_vessel"): count-=1
	return maxi(0,count)

func can_use_hand_ability(side: int,card: CardInstance) -> bool:
	if card==null or card.owner_index!=side or effect_processor.is_card_ability_disabled(card,game_state): return false
	var effect:=effect_processor.get_effect(card.card_data.effect_id)
	return effect!=null and effect.has_method("can_use_from_hand") and effect.can_use_from_hand(card,game_state)

func use_b_hand_ability(side: int,card: CardInstance,targets: Array) -> bool:
	if not can_use_hand_ability(side,card): return false
	effect_processor.get_effect(card.card_data.effect_id).execute_from_hand(card,targets,game_state)
	_log_action(GameAction.ActionType.USE_ABILITY,side,{"pokemon_name":card.get_name()},"使用手牌特性："+card.get_name())
	_resolve_mid_turn_knockouts()
	return true

func attach_energy(side: int,energy: CardInstance,target: PokemonSlot) -> bool:
	var second:=bool(game_state.shared_turn_flags.get("_b_harmony_second",false))
	if not super.attach_energy(side,energy,target): return false
	if target not in game_state.players[side].get_all_pokemon(): return true
	if not second:
		for source: PokemonSlot in game_state.players[side].get_all_pokemon():
			if effect_processor.is_ability_disabled(source,game_state): continue
			var effect:=effect_processor.get_effect(source.get_card_data().effect_id)
			if effect!=null and effect.has_method("is_harmonics"):
				game_state.shared_turn_flags.b_harmony={"owner":side,"target":target}
				break
	return true

func resolve_b_harmony(side: int,selected: Array) -> bool:
	var pending: Dictionary=game_state.shared_turn_flags.get("b_harmony",{})
	if pending.get("owner")!=side: return false
	if selected.size()>1: return false
	if not selected.is_empty():
		if selected[0] not in game_state.players[side].hand: return false
		game_state.energy_attached_this_turn=false
		game_state.shared_turn_flags._b_harmony_second=true
		var accepted:=attach_energy(side,selected[0],pending.target)
		game_state.shared_turn_flags.erase("_b_harmony_second")
		game_state.energy_attached_this_turn=true
		if not accepted: return false
	game_state.shared_turn_flags.erase("b_harmony")
	return true

func attach_tool(side: int,tool: CardInstance,target: PokemonSlot) -> bool:
	if not super.attach_tool(side,tool,target): return false
	var effect:=effect_processor.get_ability_effect(target,0,game_state)
	if effect is Activated and effect.condition=="charm" and tool.get_name().contains("妖精坠饰") and not effect_processor.is_ability_disabled(target,game_state):
		game_state.shared_turn_flags.a_trigger_source=target.get_top_card().instance_id
	return true
