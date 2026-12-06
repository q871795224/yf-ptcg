extends BaseEffect
var amount: int
var discard_energy: bool
var active_only: bool
var cure_count: int
var coin: bool
var restrictions: Dictionary
var heads:=true
func _init(heal: int,discard_all:=false,only_active:=false,statuses:=0,require_coin:=false,filters: Dictionary={}) -> void:
	amount=heal; discard_energy=discard_all; active_only=only_active; cure_count=statuses; coin=require_coin
	restrictions=filters

func can_heal_damage() -> bool: return amount!=0

func candidates(card: CardInstance,state: GameState) -> Array:
	var result: Array=[]
	var p:=state.players[card.owner_index]
	for target: PokemonSlot in ([p.active_pokemon] if active_only else p.get_all_pokemon()):
		if target==null or not matches_restrictions(target,state): continue
		if can_heal_damage() and target.damage_counters>0 and state.shared_turn_flags["_draw_effect_processor"].can_heal_pokemon(target,state) or cure_count!=0 and target.has_any_status(): result.append(target)
	return result

func matches_restrictions(target: PokemonSlot,state: GameState) -> bool:
	if restrictions.is_empty(): return true
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	if restrictions.has("max_remaining") and processor.get_effective_remaining_hp(target,state)>restrictions.max_remaining:
		return false
	if restrictions.get("any_energy",false) and target.attached_energy.is_empty(): return false
	if restrictions.has("energy"):
		for energy: CardInstance in target.attached_energy:
			var types:=processor.get_energy_types(energy,state)
			if restrictions.energy in types or "ANY" in types: return true
		return false
	return true

func can_execute(card: CardInstance,state: GameState) -> bool: return not candidates(card,state).is_empty()

func condition_step(target: PokemonSlot) -> Array[Dictionary]:
	if cure_count!=1 or target==null: return []
	var items: Array=[]
	var labels: Array[String]=[]
	var names:={"poisoned":"中毒","burned":"灼伤","asleep":"睡眠","paralyzed":"麻痹","confused":"混乱"}
	for status: String in target.status_conditions:
		if target.status_conditions[status]: items.append({"number":items.size(),"status":status}); labels.append(names[status])
	if items.size()<2: return []
	return [{"id":"a_heal_condition","title":"选择恢复的一个特殊状态","items":items,"labels":labels,"min_select":1,"max_select":1,"allow_cancel":false}]

func steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	if coin:
		var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
		heads=processor.coin_flipper.flip()
		if not heads: return []
	var items:=candidates(card,state)
	if items.is_empty(): return []
	if active_only: return condition_step(state.players[card.owner_index].active_pokemon)
	return [{"id":"a_heal_target","title":"选择回复 HP 的宝可梦","items":items,"min_select":1,"max_select":1,"allow_cancel":not coin}]

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_followup_interaction_steps_spec_steps(_card: CardInstance,_state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if ctx.get("a_heal_target",[]).is_empty(): return []
	return condition_step(ctx.a_heal_target[0])

func resolve(card: CardInstance,state: GameState,ctx: Dictionary,is_attack: bool) -> void:
	if coin and not heads: return
	var target: PokemonSlot=state.players[card.owner_index].active_pokemon if active_only else (ctx.a_heal_target[0] if not ctx.get("a_heal_target",[]).is_empty() else null)
	if target==null: return
	target.heal(target.damage_counters if amount<0 else amount,state)
	if cure_count==-1:
		target.clear_all_status()
	elif cure_count==1:
		var status: String=""
		if not ctx.get("a_heal_condition",[]).is_empty(): status=str(ctx.a_heal_condition[0].status)
		else:
			for key: String in target.status_conditions:
				if target.status_conditions[key]: status=key; break
		if status!="": target.set_status(status,false)
	if discard_energy:
		for energy: CardInstance in target.attached_energy.duplicate():
			target.attached_energy.erase(energy); state.players[energy.owner_index].discard_card(energy)
			if is_attack: _record_attack_effect_discarded_attached_energy(target,energy,state)

func execute(card: CardInstance,contexts: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(contexts),false)
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context(),true)
