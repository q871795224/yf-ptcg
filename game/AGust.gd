extends BaseEffect
var scope: String
var opponent_chooses: bool
var after_damage: int
var after_statuses: Array
func _init(target_scope:="opponent",choose_by_opponent:=false,damage:=0,statuses: Array=[]) -> void:
	scope=target_scope; opponent_chooses=choose_by_opponent; after_damage=damage; after_statuses=statuses

func preserves_opponent_trainer_choices() -> bool: return true

func can_execute(card: CardInstance,state: GameState) -> bool:
	if scope=="source": return source_on_bench(card,state)!=null and state.players[card.owner_index].active_pokemon!=null
	return not state.players[card.owner_index if scope=="self" else 1-card.owner_index].bench.is_empty() or scope=="both" and not state.players[card.owner_index].bench.is_empty()

func source_on_bench(card: CardInstance,state: GameState) -> PokemonSlot:
	for target: PokemonSlot in state.players[card.owner_index].bench:
		if target.get_top_card()==card: return target
	return null

func steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	if scope=="source": return result
	for side: int in ([1-card.owner_index,card.owner_index] if scope=="both" else [card.owner_index if scope=="self" else 1-card.owner_index]):
		if state.players[side].bench.is_empty(): continue
		result.append({"id":"a_switch_"+str(side),"title":"选择换上战斗场的宝可梦","items":state.players[side].bench.duplicate(),"min_select":1,"max_select":1,"chooser_player_index":side if opponent_chooses else card.owner_index,"allow_cancel":true})
	return result

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]: return steps(card,state)

func resolve(card: CardInstance,state: GameState,ctx: Dictionary,is_attack: bool) -> void:
	if scope=="source":
		var source:=source_on_bench(card,state)
		if source!=null: _switch_active_with_bench(state,card.owner_index,source,"a_switch")
		return
	for side: int in ([1-card.owner_index,card.owner_index] if scope=="both" else [card.owner_index if scope=="self" else 1-card.owner_index]):
		var selected: Array=ctx.get("a_switch_"+str(side),[])
		if selected.is_empty() or selected[0] not in state.players[side].bench: continue
		if not is_attack and side!=card.owner_index:
			var trainer_processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
			if trainer_processor.is_protected_from_opponent_hand_trainer_effect(state.players[side].active_pokemon,card,state) or trainer_processor.is_protected_from_opponent_hand_trainer_effect(selected[0],card,state): continue
		if is_attack and side!=card.owner_index:
			var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
			if processor.is_attack_effect_prevented_by_defender_ability(state.players[card.owner_index].active_pokemon,state.players[side].active_pokemon,state): continue
		if not _switch_active_with_bench(state,side,selected[0],"a_switch"): continue
		if is_attack and side!=card.owner_index:
			var processor=state.shared_turn_flags.get("_draw_effect_processor")
			var source:=state.players[card.owner_index].active_pokemon
			var target:=state.players[side].active_pokemon
			if after_damage>0: processor.apply_target_damage(source,target,after_damage,state,-1)
			if not processor.is_attack_effect_prevented_by_defender_ability(source,target,state):
				for status: String in after_statuses: _apply_special_status(target,status,state)

func execute(card: CardInstance,targets: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(targets),false)
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context(),true)
