extends BaseEffect
var source_scope: String
var target_scope: String
var energy_type: String
var maximum: int
var opponent: bool
var switch_source: bool

func _init(source:="bench",target:="self",type:="",count:=60,from_opponent:=false,switch_first:=false) -> void:
	source_scope=source; target_scope=target; energy_type=type; maximum=count; opponent=from_opponent; switch_source=switch_first

func owner(card: CardInstance) -> int: return 1-card.owner_index if opponent else card.owner_index

func source_slot(card: CardInstance,state: GameState) -> PokemonSlot:
	for target: PokemonSlot in state.players[owner(card)].get_all_pokemon():
		if target.get_top_card()==card: return target
	return null

func sources(card: CardInstance,state: GameState) -> Array:
	var player:=state.players[owner(card)]
	var result: Array=[]
	var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
	for source: PokemonSlot in (player.bench if source_scope=="bench" else player.get_all_pokemon()):
		if target_scope=="self" and source==source_slot(card,state): continue
		if processor.is_protected_from_opponent_hand_trainer_effect(source,card,state): continue
		for energy: CardInstance in source.attached_energy:
			if energy_type=="special" and energy.card_data.card_type!="Special Energy": continue
			var types:=processor.get_energy_types(energy,state)
			if energy_type not in ["","special"] and energy_type not in types and "ANY" not in types: continue
			result.append(energy)
	return result

func targets(card: CardInstance,state: GameState,selected: Array) -> Array:
	var player:=state.players[owner(card)]
	if target_scope=="self": return [source_slot(card,state)]
	if target_scope=="active": return [player.active_pokemon] if player.active_pokemon!=null else []
	var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
	var result: Array=[]
	for target: PokemonSlot in player.get_all_pokemon():
		if processor.is_protected_from_opponent_hand_trainer_effect(target,card,state): continue
		if target_scope=="other" and selected.any(func(value: Variant): return value in target.attached_energy): continue
		result.append(target)
	return result

func can_execute(card: CardInstance,state: GameState) -> bool:
	if switch_source: return source_slot(card,state) in state.players[owner(card)].bench
	return not sources(card,state).is_empty() and state.players[owner(card)].get_all_pokemon().size()>1

func steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	var items:=sources(card,state)
	if items.is_empty(): return []
	return [{"id":"b_move_energy","title":"选择转附的能量","items":items,"min_select":mini(1,items.size()) if maximum==1 else 0,"max_select":mini(maximum,items.size()),"force_confirm":true,"allow_cancel":false}]

func followups(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if target_scope in ["self","active"] or ctx.get("b_move_energy",[]).is_empty(): return []
	return [{"id":"b_move_target","title":"选择接收能量的其他宝可梦","items":targets(card,state,ctx.b_move_energy),"min_select":1,"max_select":1,"allow_cancel":false}]

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)
func build_ucis_followup_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)

func resolve(card: CardInstance,state: GameState,ctx: Dictionary) -> void:
	var selected: Array=ctx.get("b_move_energy",[])
	var legal:=sources(card,state)
	var player:=state.players[owner(card)]
	var target: PokemonSlot=source_slot(card,state) if target_scope=="self" else (player.active_pokemon if target_scope=="active" else null)
	if switch_source and not _switch_active_with_bench(state,owner(card),target,"articuno_entry"): return
	if target_scope not in ["self","active"]:
		if ctx.get("b_move_target",[]).is_empty(): return
		target=ctx.b_move_target[0]
	if target==null or target not in targets(card,state,selected): return
	var moved:=0
	for energy: CardInstance in selected:
		if energy not in legal or moved>=maximum: continue
		for source: PokemonSlot in player.get_all_pokemon():
			if energy not in source.attached_energy or source==target: continue
			source.attached_energy.erase(energy)
			target.attached_energy.append(energy)
			moved+=1
			break

func execute(card: CardInstance,contexts: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(contexts))
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context())
