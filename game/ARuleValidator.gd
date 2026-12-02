extends RuleValidator

func get_retreat_unusable_reason(state: GameState,side: int,processor: EffectProcessor=null) -> String:
	if state!=null and side in [0,1] and state.players[side].active_pokemon!=null and state.players[side].active_pokemon.get_card_data().field_pokemon_hp>0: return "谜之化石无法撤退"
	if state==null or side<0 or side>=state.players.size() or processor==null:
		return super.get_retreat_unusable_reason(state,side,processor)
	var slot:=state.players[side].active_pokemon
	if slot==null or processor.is_tool_effect_suppressed(slot,state):
		return super.get_retreat_unusable_reason(state,side,processor)
	for tool: CardInstance in slot.get_attached_tools():
		var effect:=processor.get_effect(tool.card_data.effect_id)
		if effect==null or not effect.has_method("allows_status_retreat"): continue
		var asleep: bool=slot.status_conditions.asleep
		var paralyzed: bool=slot.status_conditions.paralyzed
		slot.status_conditions.asleep=false
		slot.status_conditions.paralyzed=false
		var reason:=super.get_retreat_unusable_reason(state,side,processor)
		slot.status_conditions.asleep=asleep
		slot.status_conditions.paralyzed=paralyzed
		return reason
	return super.get_retreat_unusable_reason(state,side,processor)

func get_granted_attack_unusable_reason(state: GameState,side: int,slot: PokemonSlot,attack: Dictionary,processor: EffectProcessor=null) -> String:
	if basic_attack_blocked(state,side,slot,processor): return "对手的苦味花粉阻止基础宝可梦使用招式"
	if bool(attack.get("is_gx_attack",false)) and processor._get_bound_game_state_machine().gx_used[side] and not processor._get_bound_game_state_machine().can_reuse_gx(side,slot): return "本局已经使用过 GX 招式"
	var asleep:=slot!=null and bool(slot.status_conditions.get("asleep",false))
	var recipes: Array=processor._get_bound_game_state_machine().a_recipes.get(str(attack.get("original_effect_id","")),{}).get("attacks",[])
	var index:=int(attack.get("original_attack_index",-1))
	var recipe: Dictionary=recipes[index] if index>=0 and index<recipes.size() else {}
	var restriction:=attack_restriction(state,side,recipe)
	if not restriction.is_empty(): return restriction
	var allow_sleep: bool=recipe.get("allow_sleep",false)
	if allow_sleep and slot!=null: slot.status_conditions.asleep=false
	var reason:=super.get_granted_attack_unusable_reason(state,side,slot,attack,processor)
	if allow_sleep and slot!=null: slot.status_conditions.asleep=asleep
	return reason

func get_attach_energy_unusable_reason(state: GameState,side: int,card: CardInstance=null,processor: EffectProcessor=null) -> String:
	var permission: Dictionary=state.shared_turn_flags.get("a_unlimited_attach",{})
	var original:=state.energy_attached_this_turn
	if permission.get("owner")==side and permission.get("turn")==state.turn_number: state.energy_attached_this_turn=false
	var reason:=super.get_attach_energy_unusable_reason(state,side,card,processor)
	state.energy_attached_this_turn=original
	return reason

func get_attack_unusable_reason(state: GameState,side: int,index: int,processor: EffectProcessor=null) -> String:
	if side not in [0,1]: return "玩家无效"
	var active:=state.players[side].active_pokemon
	if basic_attack_blocked(state,side,active,processor): return "对手的苦味花粉阻止基础宝可梦使用招式"
	var recipe: Dictionary={}
	if active!=null and processor!=null:
		var machine=processor._get_bound_game_state_machine()
		var recipes: Array=machine.a_recipes.get(active.get_card_data().effect_id,{}).get("attacks",[]) if machine!=null else []
		if index>=0 and index<recipes.size(): recipe=recipes[index]
	var restriction:=attack_restriction(state,side,recipe)
	if not restriction.is_empty(): return restriction
	var allow_sleep: bool=recipe.get("allow_sleep",false)
	var asleep:=active!=null and bool(active.status_conditions.get("asleep",false))
	if allow_sleep: active.status_conditions.asleep=false
	var reason:=super.get_attack_unusable_reason(state,side,index,processor)
	if allow_sleep: active.status_conditions.asleep=asleep
	return reason

func attack_restriction(state: GameState,side: int,recipe: Dictionary) -> String:
	if recipe.has("requires_bench_types"):
		var types: Array=[]
		for target: PokemonSlot in state.players[side].bench: types.append(target.get_energy_type())
		for type: String in recipe.requires_bench_types:
			if type not in types: return "备战区须同时有草、水和雷宝可梦"
	var iron: Dictionary=state.shared_turn_flags.get("b_iron_rule",{})
	if iron.get("owner")==side and iron.get("turn")==state.turn_number: return "铁律 GX 阻止本回合使用招式"
	if recipe.get("only_second_player_first_turn",false) and (side==state.first_player_index or not state.is_first_turn_for_player(side)):
		return "只能在后攻玩家的第一个回合使用"
	if recipe.get("requires_more_prizes",false) and state.players[side].prizes.size()<=state.players[1-side].prizes.size():
		return "自己的剩余奖赏卡须比对手多"
	if recipe.has("combined_prize_limit"):
		var limit:=int(recipe.combined_prize_limit)
		if state.players[0].prizes.size()+state.players[1].prizes.size()>limit:
			return "双方合计剩余奖赏卡须不超过 %d 张"%limit
	return ""

## Match attached energy for a display row. Attack legality (turn, position, GX) stays separate.
func attack_energy_display(slot: PokemonSlot,attack: Dictionary,processor: EffectProcessor,state: GameState) -> Dictionary:
	var cost:=str(processor.b_attack_cost(slot,attack,state)) if processor.has_method("b_attack_cost") else CardData.normalize_attack_cost(attack.get("cost",""))
	var colorless:=processor.get_attack_colorless_cost_modifier(slot,attack,state)
	cost=_remove_cost_symbols(cost,"C",-colorless) if colorless<0 else cost+"C".repeat(colorless)
	var reduction:=maxi(0,-processor.get_attack_any_cost_modifier(slot,attack,state))
	var best: Dictionary={}
	var most:=-1
	for candidate: String in _get_all_any_cost_removals(cost,reduction):
		var paid:=PackedByteArray()
		paid.resize(candidate.length())
		var reserved:=""
		# Reserve specific requirements before spending surplus energy on colorless symbols.
		for colorless_pass: bool in [false,true]:
			for i in candidate.length():
				var symbol:=candidate.substr(i,1)
				if (symbol=="C")!=colorless_pass: continue
				if has_enough_energy(slot,reserved+symbol,processor,state):
					paid[i]=1
					reserved+=symbol
		if reserved.length()>most:
			best={"cost":candidate,"energy_paid":paid}
			most=reserved.length()
		if most==candidate.length(): break
	return best

func basic_attack_blocked(state: GameState,side: int,slot: PokemonSlot,processor: EffectProcessor) -> bool:
	if slot==null or processor==null or side not in [0,1] or not slot.get_card_data().is_basic_pokemon(): return false
	var opposing:=state.players[1-side].active_pokemon
	if opposing==null or processor.is_ability_disabled(opposing,state): return false
	var effect:=processor.get_effect(opposing.get_card_data().effect_id)
	return effect!=null and effect.has_method("blocks_basic_attacks")

func _get_attack_energy_unusable_reason(state: GameState,active: PokemonSlot,attack: Dictionary,processor: EffectProcessor) -> String:
	var adjusted:=attack.duplicate(true)
	if processor!=null and processor.has_method("b_attack_cost"): adjusted.cost=processor.b_attack_cost(active,attack,state)
	return super._get_attack_energy_unusable_reason(state,active,adjusted,processor)
