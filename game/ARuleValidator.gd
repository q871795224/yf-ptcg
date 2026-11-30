extends RuleValidator

func get_granted_attack_unusable_reason(state: GameState,side: int,slot: PokemonSlot,attack: Dictionary,processor: EffectProcessor=null) -> String:
	if basic_attack_blocked(state,side,slot,processor): return "对手的苦味花粉阻止基础宝可梦使用招式"
	if bool(attack.get("is_gx_attack",false)) and processor._get_bound_game_state_machine().gx_used[side]: return "本局已经使用过 GX 招式"
	var asleep:=slot!=null and bool(slot.status_conditions.get("asleep",false))
	var recipes: Array=processor._get_bound_game_state_machine().a_recipes.get(str(attack.get("original_effect_id","")),{}).get("attacks",[])
	var index:=int(attack.get("original_attack_index",-1))
	var allow_sleep: bool=index>=0 and index<recipes.size() and recipes[index].get("allow_sleep",false)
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
	var allow_sleep:=false
	if active!=null and processor!=null:
		var machine=processor._get_bound_game_state_machine()
		var recipes: Array=machine.a_recipes.get(active.get_card_data().effect_id,{}).get("attacks",[]) if machine!=null else []
		allow_sleep=index>=0 and index<recipes.size() and recipes[index].get("allow_sleep",false)
	var asleep:=active!=null and bool(active.status_conditions.get("asleep",false))
	if allow_sleep: active.status_conditions.asleep=false
	var reason:=super.get_attack_unusable_reason(state,side,index,processor)
	if allow_sleep: active.status_conditions.asleep=asleep
	return reason

## Match attached energy for a display row. Attack legality (turn, position, GX) stays separate.
func attack_energy_display(slot: PokemonSlot,attack: Dictionary,processor: EffectProcessor,state: GameState) -> Dictionary:
	var cost:=CardData.normalize_attack_cost(attack.get("cost",""))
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
