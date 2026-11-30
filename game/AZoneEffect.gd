extends BaseEffect
## Search/recovery/acceleration share legal-card filtering and explicit field assignments.
var origin: String
var destination: String
var maximum: int
var filters: Dictionary
var target_scope: String

func _init(source_zone: String,destination_zone: String,count: int,card_filter: Dictionary={},targets:="field") -> void:
	origin=source_zone; destination=destination_zone; maximum=count; filters=card_filter; target_scope=targets

func acting_side(card: CardInstance,state: GameState) -> int:
	return state.current_player_index if card.card_data.card_type=="Stadium" else card.owner_index

func can_use_as_stadium_action(card: CardInstance,_state: GameState) -> bool: return card.card_data.card_type=="Stadium"

func cards(card: CardInstance,state: GameState) -> Array:
	var player:=state.players[acting_side(card,state)]
	return player.deck if origin=="deck" else (player.hand if origin=="hand" else player.discard_pile)

func legal_cards(card: CardInstance,state: GameState) -> Array:
	var result: Array=[]
	for candidate: CardInstance in cards(card,state):
		var data:=candidate.card_data
		if filters.has("card_type") and data.card_type not in filters.card_type: continue
		if filters.get("basic",false) and not data.is_basic_pokemon(): continue
		if filters.get("evolved",false) and not data.is_evolution_pokemon(): continue
		if filters.has("types") and data.energy_type not in filters.types and data.energy_provides not in filters.types: continue
		if filters.has("type") and data.energy_type!=str(filters.type) and data.energy_provides!=str(filters.type): continue
		if filters.has("name") and data.name!=str(filters.name): continue
		if filters.has("names") and data.name not in filters.names: continue
		if filters.has("mechanic") and data.mechanic not in filters.mechanic: continue
		result.append(candidate)
	return result

func field_targets(card: CardInstance,state: GameState) -> Array:
	var p:=state.players[acting_side(card,state)]
	var targets: Array=[p.active_pokemon] if target_scope in ["self","active"] else (p.bench.duplicate() if target_scope in ["bench","one_bench"] else p.get_all_pokemon())
	var result: Array=[]
	for target: PokemonSlot in targets:
		if target!=null and (not filters.has("target_type") or target.get_energy_type()==str(filters.target_type)): result.append(target)
	return result

func can_execute(card: CardInstance,state: GameState) -> bool:
	if destination=="attach" and field_targets(card,state).is_empty(): return false
	if destination=="bench" and preload("res://scripts/engine/BenchLimitHelper.gd").is_bench_full(state,state.players[acting_side(card,state)]): return false
	return not legal_cards(card,state).is_empty() if origin!="deck" else not cards(card,state).is_empty()

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	return build_steps(card,state)

func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
	return build_steps(card,state)

func build_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	if destination=="attach" and field_targets(card,state).is_empty(): return []
	var limit:=maximum
	if destination=="bench":
		limit=mini(limit,preload("res://scripts/engine/BenchLimitHelper.gd").get_available_bench_space(state,state.players[acting_side(card,state)]))
	if limit<=0: return []
	var legal:=legal_cards(card,state)
	if origin=="deck":
		var step:=build_full_library_search_step("a_zone_cards","选择卡牌",cards(card,state),legal,VISIBLE_SCOPE_OWN_FULL_DECK,0,mini(limit,legal.size()),{"force_confirm":true,"allow_cancel":false})
		if filters.get("one_each",false): step.max_per_name=1
		return [step]
	if legal.is_empty(): return []
	return [{"id":"a_zone_cards","title":"选择弃牌区的卡牌","items":legal,"min_select":0 if filters.get("up_to",false) else mini(limit,legal.size()),"max_select":mini(limit,legal.size()),"force_confirm":true,"allow_cancel":true}]

func followups(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if destination!="attach" or target_scope in ["self","active"] or ctx.get("a_zone_cards",[]).is_empty(): return []
	if target_scope in ["one_bench","one_field"]:
		return [{"id":"a_zone_target","title":"选择附着全部能量的备战宝可梦","items":field_targets(card,state),"min_select":1,"max_select":1,"allow_cancel":false}]
	return [{"id":"a_zone_assign","title":"将能量分配给宝可梦","ui_mode":"card_assignment","items":[],"source_items":ctx.a_zone_cards,"target_items":field_targets(card,state),"min_select":ctx.a_zone_cards.size(),"max_select":ctx.a_zone_cards.size(),"allow_cancel":false}]

func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)
func build_ucis_followup_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)

func resolve(card: CardInstance,state: GameState,ctx: Dictionary) -> void:
	var legal:=legal_cards(card,state)
	var selected: Array[CardInstance]=[]
	for chosen: Variant in ctx.get("a_zone_cards",[]):
		if chosen is CardInstance and chosen in legal and chosen not in selected and selected.size()<maximum: selected.append(chosen)
	var player:=state.players[acting_side(card,state)]
	if destination=="hand":
		if origin=="deck": _move_public_cards_to_hand_with_log(state,acting_side(card,state),selected,card,"effect")
		else: _move_discard_cards_to_hand_with_log(state,acting_side(card,state),selected,card,"effect")
	else:
		var source_cards:=cards(card,state)
		for chosen: CardInstance in selected:
			if destination=="bench":
				if preload("res://scripts/engine/BenchLimitHelper.gd").is_bench_full(state,player): break
				source_cards.erase(chosen)
				chosen.face_up=true
				var target:=PokemonSlot.new()
				target.pokemon_stack.append(chosen)
				target.turn_played=state.turn_number
				player.bench.append(target)
			elif destination=="deck":
				source_cards.erase(chosen)
				chosen.face_up=false
				player.deck.append(chosen)
			elif destination=="attach":
				var target: PokemonSlot=player.active_pokemon if target_scope in ["self","active"] else null
				if target_scope in ["one_bench","one_field"] and not ctx.get("a_zone_target",[]).is_empty(): target=ctx.a_zone_target[0]
				for assignment: Dictionary in ctx.get("a_zone_assign",[]):
					if assignment.get("source")==chosen and assignment.get("target") in field_targets(card,state): target=assignment.target
				if target==null: continue
				source_cards.erase(chosen)
				chosen.face_up=true
				target.attached_energy.append(chosen)
				if origin=="hand":
					var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
					processor.execute_card_effect(chosen,[target],state)
					processor.process_after_energy_attached_from_hand(acting_side(card,state),target,state)
	if origin=="deck" or destination=="deck": player.shuffle_deck()
	if filters.get("end_turn",false): state.shared_turn_flags["a_end_turn_after_effect"]={"owner":acting_side(card,state),"turn":state.turn_number}

func execute(card: CardInstance,targets: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(targets))
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context())
