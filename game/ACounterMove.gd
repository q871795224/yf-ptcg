extends BaseEffect
var mode: String
func _init(operation:="magic") -> void: mode=operation

func sources(card: CardInstance,state: GameState) -> Array:
	var result: Array=[]
	var partial_sources: Array=[]
	var owner:=card.owner_index if mode=="trainer" else 1-card.owner_index
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	for target: PokemonSlot in state.players[owner].get_all_pokemon():
		if target.damage_counters<10: continue
		if mode!="trainer" and processor.is_attack_effect_prevented_by_defender_ability(state.players[card.owner_index].active_pokemon,target,state): continue
		if mode=="trainer" and target.damage_counters<30:
			partial_sources.append(target)
		else:
			result.append(target)
	# Preserve the indices used by saved Damage Mover choices.
	result.append_array(partial_sources)
	return result

func targets(card: CardInstance,state: GameState) -> Array:
	if mode=="trainer": return state.players[card.owner_index].get_all_pokemon()
	var result: Array=[]
	var processor=state.shared_turn_flags.get("_draw_effect_processor")
	for target: PokemonSlot in state.players[1-card.owner_index].get_all_pokemon():
		var attacker:=state.players[card.owner_index].active_pokemon
		if not processor.prevents_counter_placement(attacker,target,state) and not processor.is_attack_effect_prevented_by_defender_ability(attacker,target,state): result.append(target)
	return result

func can_execute(card: CardInstance,state: GameState) -> bool:
	return not sources(card,state).is_empty() and targets(card,state).size()>=2

func steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	var items:=sources(card,state)
	if items.is_empty() or targets(card,state).is_empty(): return []
	if mode=="trainer": return [{"id":"a_counter_source","title":"选择移走最多 3 个伤害指示物的宝可梦","items":items,"min_select":1,"max_select":1,"allow_cancel":true}]
	var total:=0
	var caps: Dictionary={}
	for i in items.size(): caps[i]=items[i].damage_counters/10; total+=int(caps[i])
	return [{"id":"a_counter_remove","title":"选择要转移的伤害指示物","ui_mode":"counter_distribution","items":[],"target_items":items,"total_counters":total,"min_select":0,"max_select":total,"max_counters_by_target":caps,"counter_verb":"取出","allow_cancel":true}]

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]: return steps(card,state)

func followups(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if mode=="trainer":
		if ctx.get("a_counter_source",[]).is_empty(): return []
		var items:=targets(card,state)
		var source: PokemonSlot=ctx.a_counter_source[0]
		items.erase(source)
		var count := mini(3,source.damage_counters/10)
		return [{"id":"a_counter_target","title":"选择接收 %d 个伤害指示物的宝可梦"%count,"items":items,"min_select":1,"max_select":1,"allow_cancel":false}]
	var total:=0
	for entry: Dictionary in ctx.get("a_counter_remove",[]): total+=int(entry.amount)/10
	if total==0: return []
	return [{"id":"a_counter_place","title":"分配转移的伤害指示物","ui_mode":"counter_distribution","items":[],"target_items":targets(card,state),"total_counters":total,"min_select":total,"max_select":total,"allow_cancel":false}]

func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)
func build_ucis_followup_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)

func resolve(card: CardInstance,state: GameState,ctx: Dictionary) -> void:
	if mode=="trainer":
		if ctx.get("a_counter_source",[]).is_empty() or ctx.get("a_counter_target",[]).is_empty(): return
		var source: PokemonSlot=ctx.a_counter_source[0]
		var target: PokemonSlot=ctx.a_counter_target[0]
		if source not in sources(card,state) or target==source or target not in targets(card,state): return
		var moved := mini(3,source.damage_counters/10)*10
		source.damage_counters-=moved; target.damage_counters+=moved
		return
	var removed: Array=ctx.get("a_counter_remove",[])
	var placed: Array=ctx.get("a_counter_place",[])
	var removals: Dictionary={}
	var total_remove:=0
	var total_place:=0
	for entry: Dictionary in removed:
		if entry.target not in sources(card,state): return
		removals[entry.target]=int(removals.get(entry.target,0))+int(entry.amount)
		total_remove+=int(entry.amount)
	for target: PokemonSlot in removals:
		if int(removals[target])>target.damage_counters: return
	for entry: Dictionary in placed:
		if entry.target not in targets(card,state): return
		total_place+=int(entry.amount)
	if total_remove!=total_place: return
	for target: PokemonSlot in removals: target.damage_counters-=int(removals[target])
	for entry: Dictionary in placed:
		_mark_attack_damage_counter_placement(entry.target,state)
		entry.target.damage_counters+=int(entry.amount)

func execute(card: CardInstance,contexts: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(contexts))
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context())
