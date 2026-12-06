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
	return 1-card.owner_index if filters.get("opponent_side",false) else (state.current_player_index if card.card_data.card_type=="Stadium" else card.owner_index)

func can_use_as_stadium_action(card: CardInstance,_state: GameState) -> bool: return card.card_data.card_type=="Stadium"

func cards(card: CardInstance,state: GameState) -> Array:
	var player:=state.players[acting_side(card,state)]
	return player.deck if origin=="deck" else (player.hand if origin=="hand" else player.discard_pile)

func legal_cards(card: CardInstance,state: GameState) -> Array:
	var result: Array=[]
	var enemy_types: Dictionary={}
	if filters.get("opponent_field_type",false):
		for target: PokemonSlot in state.players[1-card.owner_index].get_all_pokemon():
			enemy_types[target.get_energy_type()]=true
	for candidate: CardInstance in cards(card,state):
		var data:=candidate.card_data
		if filters.has("card_type") and data.card_type not in filters.card_type: continue
		if filters.get("basic",false) and not data.is_basic_pokemon(): continue
		if filters.get("basic_if_pokemon",false) and data.card_type=="Pokemon" and not data.is_basic_pokemon(): continue
		if filters.get("evolved",false) and not data.is_evolution_pokemon(): continue
		if filters.has("types") and data.energy_type not in filters.types and data.energy_provides not in filters.types: continue
		if filters.has("type") and data.energy_type!=str(filters.type) and data.energy_provides!=str(filters.type): continue
		if filters.has("name") and data.name!=str(filters.name): continue
		if filters.has("names") and data.name not in filters.names: continue
		if filters.has("mechanic") and data.mechanic not in filters.mechanic: continue
		if filters.get("ultra_beast",false) and not data.is_ultra_beast(): continue
		if filters.has("max_hp") and data.hp>int(filters.max_hp): continue
		if filters.has("name_contains") and not data.name.contains(str(filters.name_contains)): continue
		if filters.get("opponent_field_type",false) and not enemy_types.has(data.energy_type): continue
		if filters.has("attack_name") and not data.attacks.any(func(attack: Dictionary): return attack.name==filters.attack_name): continue
		result.append(candidate)
	return result

func field_targets(card: CardInstance,state: GameState) -> Array:
	var p:=state.players[acting_side(card,state)]
	var targets: Array=[p.active_pokemon] if target_scope=="active" else (p.bench.duplicate() if target_scope in ["bench","one_bench"] else p.get_all_pokemon())
	var result: Array=[]
	for target: PokemonSlot in targets:
		if target==null: continue
		if target_scope=="self" and target.get_top_card()!=card: continue
		if filters.has("target_attack") and not target.get_card_data().attacks.any(func(attack: Dictionary): return attack.name==filters.target_attack): continue
		if filters.get("target_non_gx",false) and target.get_card_data().mechanic in ["GX","EX"]: continue
		if filters.has("target_type") and target.get_energy_type()!=str(filters.target_type): continue
		if filters.get("target_ultra_beast",false) and not target.get_card_data().is_ultra_beast(): continue
		result.append(target)
	return result

func can_execute(card: CardInstance,state: GameState) -> bool:
	if filters.has("opponent_prizes") and not filters.opponent_prizes.any(
		func(count: Variant) -> bool: return int(count)==state.players[1-card.owner_index].prizes.size()): return false
	if filters.has("own_field_name") and not state.players[card.owner_index].get_all_pokemon().any(
		func(slot: PokemonSlot) -> bool: return slot.get_card_data().name==filters.own_field_name): return false
	if filters.has("opponent_active_stage"):
		var target:=state.players[1-card.owner_index].active_pokemon
		if target==null or target.get_card_data().stage!=filters.opponent_active_stage: return false
	if destination=="attach" and field_targets(card,state).is_empty(): return false
	if destination=="bench" and preload("res://scripts/engine/BenchLimitHelper.gd").is_bench_full(state,state.players[acting_side(card,state)]): return false
	return not legal_cards(card,state).is_empty() if origin!="deck" else not cards(card,state).is_empty()

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	return build_steps(card,state)

func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
	return build_steps(card,state)

func selection_limit(card: CardInstance,state: GameState) -> int:
	if filters.get("one_per_target",false): return mini(maximum,field_targets(card,state).size())
	if filters.has("second_player_first_turn_max") and card.owner_index!=state.first_player_index and state.is_first_turn_for_player(card.owner_index):
		return int(filters.second_player_first_turn_max)
	if filters.get("limit_to_opponent_bench",false):
		return mini(maximum,state.players[1-card.owner_index].bench.size())
	return maximum

func build_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	if destination=="attach" and field_targets(card,state).is_empty(): return []
	var limit:=selection_limit(card,state)
	if destination=="bench":
		limit=mini(limit,preload("res://scripts/engine/BenchLimitHelper.gd").get_available_bench_space(state,state.players[acting_side(card,state)]))
	if limit<=0: return []
	var legal:=legal_cards(card,state)
	if origin=="deck":
		if cards(card,state).is_empty(): return []
		var required: bool=filters.get("required",false)
		var count:=mini(limit,legal.size())
		var step:=build_full_library_search_step("a_zone_cards","选择卡牌",cards(card,state),legal,VISIBLE_SCOPE_OWN_FULL_DECK,count if required else 0,count,{"force_confirm":true,"allow_cancel":false,"allow_hidden_search_whiff":not required})
		if filters.get("one_each",false): step.max_per_name=1
		if filters.get("one_each_type",false): step.max_per_card_type=1
		return [step]
	if legal.is_empty(): return []
	return [{"id":"a_zone_cards","title":"选择手牌" if origin=="hand" else "选择弃牌区的卡牌","items":legal,"min_select":0 if filters.get("up_to",false) else mini(limit,legal.size()),"max_select":mini(limit,legal.size()),"force_confirm":true,"allow_cancel":true,"ordered_selection":destination=="deck_bottom"}]

func followups(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if destination!="attach" or target_scope in ["self","active"] or ctx.get("a_zone_cards",[]).is_empty(): return []
	if target_scope in ["one_bench","one_field"]:
		return [{"id":"a_zone_target","title":"选择附着全部能量的宝可梦","items":field_targets(card,state),"min_select":1,"max_select":1,"allow_cancel":false}]
	return [{"id":"a_zone_assign","title":"将能量分配给宝可梦","ui_mode":"card_assignment","items":[],"source_items":ctx.a_zone_cards,"target_items":field_targets(card,state),"min_select":ctx.a_zone_cards.size(),"max_select":ctx.a_zone_cards.size(),"allow_cancel":false,"max_per_target":1 if filters.get("one_per_target",false) else 0}]

func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)
func build_ucis_followup_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)

func resolve(card: CardInstance,state: GameState,ctx: Dictionary) -> void:
	var legal:=legal_cards(card,state)
	var selected: Array[CardInstance]=[]
	var limit:=selection_limit(card,state)
	var types: Dictionary={}
	for chosen: Variant in ctx.get("a_zone_cards",[]):
		if chosen is CardInstance and chosen in legal and chosen not in selected and selected.size()<limit:
			if filters.get("one_each_type",false) and types.has(chosen.card_data.card_type): continue
			types[chosen.card_data.card_type]=true
			selected.append(chosen)
	var player:=state.players[acting_side(card,state)]
	if destination=="hand":
		if origin=="deck" and filters.get("private",false):
			for chosen: CardInstance in selected:
				player.deck.erase(chosen)
				chosen.face_up=true
				player.hand.append(chosen)
		elif origin=="deck": _move_public_cards_to_hand_with_log(state,acting_side(card,state),selected,card,"effect")
		else: _move_discard_cards_to_hand_with_log(state,acting_side(card,state),selected,card,"effect")
	else:
		var assigned_targets: Array=[]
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
			elif destination in ["deck","deck_bottom"]:
				source_cards.erase(chosen)
				chosen.face_up=false
				player.deck.append(chosen)
			elif destination=="discard":
				source_cards.erase(chosen)
				player.discard_card(chosen)
			elif destination=="deck_top":
				source_cards.erase(chosen)
				chosen.face_up=false
				if origin!="deck": player.deck.push_front(chosen)
			elif destination=="attach":
				var fixed_targets:=field_targets(card,state) if target_scope in ["self","active"] else []
				var target: PokemonSlot=fixed_targets[0] if not fixed_targets.is_empty() else null
				if target_scope in ["one_bench","one_field"] and not ctx.get("a_zone_target",[]).is_empty(): target=ctx.a_zone_target[0]
				for assignment: Dictionary in ctx.get("a_zone_assign",[]):
					if assignment.get("source")==chosen and assignment.get("target") in field_targets(card,state): target=assignment.target
				if target==null or filters.get("one_per_target",false) and target in assigned_targets: continue
				assigned_targets.append(target)
				source_cards.erase(chosen)
				chosen.face_up=true
				target.attached_energy.append(chosen)
				if origin=="hand":
					var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
					processor.execute_card_effect(chosen,[target],state)
					processor.process_after_energy_attached_from_hand(acting_side(card,state),target,state)
	if origin=="deck" or destination=="deck": player.shuffle_deck()
	if origin=="deck" and destination=="deck_top":
		for index in range(selected.size()-1,-1,-1): player.deck.push_front(selected[index])
	if filters.get("end_turn",false): state.shared_turn_flags["a_end_turn_after_effect"]={"owner":acting_side(card,state),"turn":state.turn_number,"name":card.get_name()}

func execute(card: CardInstance,targets: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(targets))
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context())
