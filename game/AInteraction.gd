extends RefCounted
## One current selection window for upstream trainer, attack, ability and stadium interactions.
var gsm: GameStateMachine
var kind: String
var owner: int
var card: CardInstance
var slot: PokemonSlot
var action_index: int
var effects: Array[BaseEffect] = []
var steps: Array[Dictionary] = []
var position := 0
var context: Dictionary = {}
var finished := false
var error := ""
var token:=0
var granted: Dictionary={}
var attack_steps_ready:=false
var victory_offered:=false
var victory_applied:=false
var victory_groups: Array=[]
var victory_results: Array=[]

func begin(machine: GameStateMachine, action: String, side: int, source: CardInstance,
		source_slot: PokemonSlot=null, index:=0) -> bool:
	gsm=machine
	kind=action
	owner=side
	card=source
	slot=source_slot
	action_index=index
	context={BaseEffect.INTERACTION_SOURCE_KEY:BaseEffect.INTERACTION_SOURCE_BATTLE_UI,
		BaseEffect.INTERACTION_INTENTS_KEY:{}}
	var processor:=gsm.effect_processor
	var state:=gsm.game_state
	if kind=="granted_attack":
		var available:=processor.get_granted_attacks(slot,state)
		if index<0 or index>=available.size(): return false
		granted=available[index]
		if not gsm.rule_validator.can_use_granted_attack(state,owner,slot,granted,processor): return false
	elif kind=="attack":
		if not gsm.can_use_attack(owner,index): return false
		effects=processor.get_attack_effects_for_slot(slot,index)
	elif kind=="tool":
		var targets: Array=[]
		for target: PokemonSlot in state.players[owner].get_all_pokemon():
			if gsm.rule_validator.can_attach_tool(state,owner,target,processor,card): targets.append(target)
		if targets.is_empty(): return false
		steps.append({"id":"attach_tool_target","title":"选择宝可梦附着道具","items":targets,
			"min_select":1,"max_select":1,"allow_cancel":true})
	else:
		var effect: BaseEffect
		if kind=="ability":
			if not processor.can_use_ability(slot,state,index): return false
			effect=processor.get_ability_effect(slot,index,state)
		elif kind=="hand_ability":
			if not gsm.can_use_hand_ability(owner,card): return false
			effect=processor.get_effect(card.card_data.effect_id)
		elif kind=="discard_ability":
			if processor.is_card_ability_disabled(card,state): return false
			effect=processor.get_effect(card.card_data.effect_id)
			if effect==null or not effect.has_method("can_use_from_discard") or not effect.can_use_from_discard(card,state): return false
		else:
			effect=processor.get_effect(card.card_data.effect_id)
		if effect==null: return false
		effects.append(effect)
		if kind!="play_stadium": steps.append_array(effect.get_interaction_steps(card,state))
	if kind in ["attack","granted_attack"]:
		if not gsm.prepare_attack_interaction(owner,slot,index,granted):
			finished=true
			return true
		var reroll:=victory_step()
		if not reroll.is_empty(): steps.append(reroll)
		else: steps.append_array(build_attack_steps())
	for effect: BaseEffect in effects:
		if not effect.get_ucis_last_error().is_empty():
			error=effect.get_ucis_last_error()
			return false
	if steps.is_empty(): return commit()
	return true

func build_attack_steps() -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	if kind=="granted_attack": result.append_array(gsm.effect_processor.get_granted_attack_interaction_steps(slot,granted,gsm.game_state))
	else:
		for effect: BaseEffect in effects: result.append_array(effect.get_attack_interaction_steps(card,card.card_data.attacks[action_index],gsm.game_state))
	attack_steps_ready=true
	gsm.protect_committed_attack_steps(slot,result)
	return result

func current_attack_recipe() -> Dictionary:
	var id:=card.card_data.effect_id
	var index:=action_index
	if kind=="granted_attack": id=str(granted.original_effect_id); index=int(granted.original_attack_index)
	var copied: Array=context.get("copied_attack",[])
	if not copied.is_empty(): id=str(copied[0].source_effect_id); index=int(copied[0].attack_index)
	var recipes: Array=gsm.get("a_recipes").get(id,{}).get("attacks",[])
	return recipes[index] if index>=0 and index<recipes.size() else {}

func victory_step() -> Dictionary:
	if victory_offered or not gsm.effect_processor.has_method("can_use_victory_star") or not gsm.effect_processor.can_use_victory_star(owner,gsm.game_state): return {}
	victory_groups=current_attack_recipe().get("coin_plan",[])
	if victory_groups.is_empty(): return {}
	victory_results=gsm.coin_flipper.sample(victory_groups,slot,gsm.game_state,gsm.effect_processor)
	if victory_results.is_empty(): return {}
	victory_offered=true
	return {"id":"a_victory_choice","title":coin_summary()+" · 使用胜利之星？","items":[false,true],"labels":["保留结果","使用胜利之星重抛"],"min_select":1,"max_select":1,"allow_cancel":false,"a_coin_results":victory_results}

func coin_summary() -> String:
	var heads:=0
	for value: bool in victory_results:
		if value: heads+=1
	return "投币 %d 次：正面 %d、反面 %d" % [victory_results.size(),heads,victory_results.size()-heads]

func current_step() -> Dictionary:
	if finished or position>=steps.size(): return {}
	var step:=steps[position].duplicate()
	var excluded: Array=[]
	for id: String in step.get("exclude_selected_from_step_ids",[]):
		excluded.append_array(context.get(id,[]))
	if not excluded.is_empty():
		var items: Array=[]
		var labels: Array=[]
		var originals: Array=step.get("items",[])
		for i in originals.size():
			if originals[i] in excluded: continue
			items.append(originals[i])
			labels.append(step.get("labels",[])[i] if i<step.get("labels",[]).size() else str(originals[i]))
		step.items=items
		step.labels=labels
	return step

func chooser() -> int:
	var step:=current_step()
	return int(step.get("chooser_player_index",1-owner if step.get("opponent_chooses",false) else owner))

func choose(side: int, indices: Array) -> bool:
	if finished or side!=chooser(): return false
	var step:=current_step()
	var selected: Array=[]
	var mode: String=step.get("ui_mode","")
	var amount:=0
	var seen: Dictionary={}
	if mode in ["card_assignment","counter_distribution"]:
		var targets: Array=step.get("target_items",[])
		var sources: Array=step.get("source_items",[])
		var per_target: Dictionary={}
		for pair: Variant in indices:
			if not pair is Array or pair.size()!=2 or not pair[0] is int or not pair[1] is int: return false
			if mode=="counter_distribution":
				if pair[0]<0 or pair[0]>=targets.size() or pair[1]<=0: return false
				per_target[pair[0]]=int(per_target.get(pair[0],0))+pair[1]
				if step.has("max_counters_by_target") and per_target[pair[0]]>int(step.max_counters_by_target.get(pair[0],0)): return false
				selected.append({"target":targets[pair[0]],"amount":pair[1]*10,"target_index":pair[0]})
				amount+=pair[1]
			else:
				if pair[0]<0 or pair[0]>=sources.size() or pair[1]<0 or pair[1]>=targets.size() or seen.has(pair[0]): return false
				if pair[1] in step.get("exclude_target_indices_by_source",{}).get(pair[0],[]): return false
				seen[pair[0]]=true
				per_target[pair[1]]=int(per_target.get(pair[1],0))+1
				if step.get("max_per_target",0)>0 and per_target[pair[1]]>step.max_per_target: return false
				selected.append({"source":sources[pair[0]],"target":targets[pair[1]],"source_index":pair[0],"target_index":pair[1]})
				amount+=1
	else:
		var items: Array=step.get("items",[])
		var names: Dictionary={}
		for index: Variant in indices:
			if not index is int or index<0 or index>=items.size() or seen.has(index): return false
			seen[index]=true
			if step.has("max_per_name") and items[index] is CardInstance:
				var name: String=items[index].card_data.name
				names[name]=int(names.get(name,0))+1
				if names[name]>int(step.max_per_name): return false
			if step.has("max_per_card_type") and items[index] is CardInstance:
				var type_key: String="type:"+items[index].card_data.card_type
				names[type_key]=int(names.get(type_key,0))+1
				if names[type_key]>int(step.max_per_card_type): return false
			selected.append(items[index])
		amount=selected.size()
	var minimum:=int(step.get("min_select",step.get("total_counters",1)))
	var maximum:=int(step.get("max_select",step.get("total_counters",1)))
	if amount<minimum or (maximum>=0 and amount>maximum): return false
	var previous:=context.duplicate(true)
	context[str(step.id)]=selected
	context[BaseEffect.INTERACTION_INTENTS_KEY][str(step.id)]=BaseEffect.INTERACTION_INTENT_DECLINE if selected.is_empty() else BaseEffect.INTERACTION_INTENT_SELECT
	position+=1
	inject_followups()
	if position<steps.size(): return true
	if commit(): return true
	position-=1
	context=previous
	return false

func inject_followups() -> void:
	var extra: Array[Dictionary]=[]
	if kind in ["attack","granted_attack"]:
		if context.has("a_victory_choice") and not victory_applied:
			if context.a_victory_choice==[true]:
				gsm.game_state.shared_turn_flags["a_victory_star_used_"+str(owner)]=gsm.game_state.turn_number
				victory_results=gsm.coin_flipper.sample(victory_groups,slot,gsm.game_state,gsm.effect_processor)
				extra.append({"id":"a_victory_result","title":"重抛结果 · "+coin_summary(),"items":[],"min_select":0,"max_select":0,"allow_cancel":false,"readonly":true})
			gsm.coin_flipper.install(victory_results)
			victory_applied=true
		if not attack_steps_ready: extra.append_array(build_attack_steps())
		var reroll:=victory_step()
		if not reroll.is_empty():
			extra.append(reroll)
			insert_extra(extra)
			return
	if kind=="granted_attack": extra.append_array(gsm.effect_processor.get_granted_attack_followup_interaction_steps(slot,granted,gsm.game_state,context))
	if kind=="heavy_baton_target" and not context.get("a_baton_energy",[]).is_empty():
		extra.append({"id":"a_baton_target","title":"祈愿接力棒 · 选择接收能量的备战宝可梦","items":context.a_baton_candidates,"min_select":1,"max_select":1,"allow_cancel":false})
	for effect: BaseEffect in effects:
		if kind=="attack":
			extra.append_array(effect.get_followup_attack_interaction_steps(card,card.card_data.attacks[action_index],gsm.game_state,context))
		else:
			extra.append_array(effect.get_followup_interaction_steps(card,gsm.game_state,context))
	insert_extra(extra)

func insert_extra(extra: Array[Dictionary]) -> void:
	var existing: Dictionary={}
	for step: Dictionary in steps: existing[str(step.id)]=true
	var insert:=position
	for step: Dictionary in extra:
		if existing.has(str(step.id)) or context.has(str(step.id)): continue
		existing[str(step.id)]=true
		steps.insert(insert,step)
		insert+=1

func commit() -> bool:
	var accepted:=false
	match kind:
		"trainer": accepted=gsm.play_trainer(owner,card,[context])
		"ability": accepted=gsm.use_ability(owner,slot,action_index,[context])
		"hand_ability": accepted=gsm.use_b_hand_ability(owner,card,[context])
		"discard_ability": accepted=gsm.call("use_a_discard_ability",owner,card,[context])
		"attack": accepted=gsm.use_attack(owner,action_index,[context])
		"granted_attack": accepted=gsm.use_granted_attack(owner,slot,granted,[context])
		"play_stadium": accepted=gsm.play_stadium(owner,card,[context])
		"stadium": accepted=gsm.use_stadium_effect(owner,[context])
		"tool": accepted=gsm.attach_tool(owner,card,context.attach_tool_target[0])
		"exp_share_target":
			var energy: Array=context.get("exp_share_energy",[])
			accepted=gsm.resolve_exp_share_choice(owner,null if energy.is_empty() else context.exp_share_target[0],null if energy.is_empty() else energy[0])
		"amulet_of_hope_knockout": accepted=gsm.resolve_amulet_of_hope_choice(owner,[context])
		"bench_limit_cleanup": accepted=gsm.enforce_current_bench_limits("bench_limit_cleanup",owner,"",-1,[context])
		"tool_limit_cleanup": accepted=gsm.resolve_tool_limit_cleanup(owner,[context])
		"powerglass_end_turn": accepted=gsm.resolve_powerglass_end_turn_choice(owner,[context])
		"b_jirachi_prize": accepted=gsm.resolve_b_jirachi_prize(owner,context)
		"b_harmony": accepted=gsm.resolve_b_harmony(owner,context.get("b_harmony_energy",[]))
		"warp_energy": accepted=gsm.call("resolve_a_warp_choice",owner,context.a_warp_target[0])
		"heavy_baton_target":
			var energies: Array[CardInstance]=[]
			energies.assign(context.get("a_baton_energy",[]))
			accepted=gsm.call("resolve_a_baton_choice",owner,null if context.get("a_baton_target",[]).is_empty() else context.a_baton_target[0],energies)
	finished=accepted
	return accepted

func can_cancel() -> bool:
	var step:=current_step()
	return not finished and position==0 and str(step.get("visible_scope","")).is_empty() and bool(step.get("allow_cancel",true))

func begin_pending(machine: GameStateMachine,pending: Dictionary) -> bool:
	gsm=machine
	kind=str(pending.kind)
	owner=int(pending.get("effect_player_index",pending.owner_player_index))
	context={BaseEffect.INTERACTION_SOURCE_KEY:BaseEffect.INTERACTION_SOURCE_BATTLE_UI,
		BaseEffect.INTERACTION_INTENTS_KEY:{}}
	if kind=="b_harmony":
		var legal: Array=[]
		var state:=gsm.game_state
		state.energy_attached_this_turn=false
		for energy: CardInstance in state.players[owner].hand:
			if energy.is_energy() and gsm.rule_validator.can_attach_energy(state,owner,energy,gsm.effect_processor): legal.append(energy)
		state.energy_attached_this_turn=true
		steps.append({"id":"b_harmony_energy","title":"和声 · 可再为同一只宝可梦附着1张能量","items":legal,"min_select":0,"max_select":mini(1,legal.size()),"force_confirm":true,"allow_cancel":false})
	elif kind=="warp_energy":
		steps.append({"id":"a_warp_target","title":"瞬移能量 · 选择换上战斗场的宝可梦","items":gsm.game_state.players[owner].bench.duplicate(),"min_select":1,"max_select":1,"allow_cancel":false})
	elif kind=="heavy_baton_target":
		slot=pending.source_slot
		context.a_baton_candidates=pending.bench
		steps.append({"id":"a_baton_energy","title":"祈愿接力棒 · 选择最多 3 张基本能量","items":pending.source_energy,"min_select":0,"max_select":mini(3,pending.source_energy.size()),"force_confirm":true,"allow_cancel":false})
	elif kind=="exp_share_target":
		card=pending.tool
		slot=pending.source_slot
		steps.append({"id":"exp_share_energy","title":"学习装置 · 选择转移的基本能量","items":pending.source_energy,
			"min_select":0,"max_select":1,"allow_cancel":false})
		context["exp_share_target"]=pending.bench
	else:
		steps.assign(pending.get("steps",[]))
	if steps.is_empty(): return false
	return true
