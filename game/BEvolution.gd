extends BaseEffect
var rule: String
func _init(kind: String) -> void: rule=kind

func source_slot(card: CardInstance,state: GameState) -> PokemonSlot:
	for slot: PokemonSlot in state.players[card.owner_index].get_all_pokemon():
		if slot.get_top_card()==card: return slot
	return null

func targets(card: CardInstance,state: GameState,evolution: CardInstance) -> Array:
	var result: Array=[]
	for slot: PokemonSlot in state.players[card.owner_index].get_all_pokemon():
		if rule=="skiploom":
			if slot.get_top_card()==card and evolution.get_name()=="毽子棉": result.append(slot)
		elif rule=="meganium":
			if not slot.get_card_data().is_basic_pokemon() or evolution.card_data.stage!="Stage 2": continue
			# Use the complete local catalog, not the player's hidden deck, as the evolution reference.
			for record: Dictionary in preload("res://LaunchCatalog.gd").battle_spec().cards:
				if record.stage=="Stage 1" and CardData.from_dict(record).matches_rule_identity_name(evolution.card_data.evolves_from) and CardData.from_dict(record).evolves_from_matches(slot.get_card_data()):
					result.append(slot)
					break
		elif slot in state.players[card.owner_index].bench and slot.get_card_data().is_basic_pokemon() and evolution.card_data.evolves_from_matches(slot.get_card_data()): result.append(slot)
	return result

func pool(card: CardInstance,state: GameState) -> Array:
	return state.players[card.owner_index].hand if rule=="meganium" else state.players[card.owner_index].deck
func legal(card: CardInstance,state: GameState) -> Array:
	return pool(card,state).filter(func(evolution: CardInstance): return evolution.card_data.is_evolution_pokemon() and not targets(card,state,evolution).is_empty())
func can_execute(card: CardInstance,state: GameState) -> bool:
	return not legal(card,state).is_empty() if rule=="meganium" else not pool(card,state).is_empty()
func steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	var count:=state.players[card.owner_index].bench.size() if rule=="leafeon" else 1
	count=mini(count,legal(card,state).size())
	if rule=="meganium": return [{"id":"b_evolutions","title":"选择手牌中的2阶进化宝可梦","items":legal(card,state),"min_select":count,"max_select":count,"allow_cancel":true}]
	return [build_full_library_search_step("b_evolutions","选择进化宝可梦",pool(card,state),legal(card,state),VISIBLE_SCOPE_OWN_FULL_DECK,0,count,{"force_confirm":true,"allow_cancel":false})]
func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]: return steps(card,state)
func followups(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if rule=="skiploom" or ctx.get("b_evolutions",[]).is_empty(): return []
	var slots:=state.players[card.owner_index].get_all_pokemon()
	var excluded: Dictionary={}
	for i in ctx.b_evolutions.size():
		excluded[i]=[]
		for j in slots.size():
			if slots[j] not in targets(card,state,ctx.b_evolutions[i]): excluded[i].append(j)
	return [{"id":"b_evolve_assign","title":"为各只基础宝可梦选择进化","ui_mode":"card_assignment","items":[],"source_items":ctx.b_evolutions,"target_items":slots,"exclude_target_indices_by_source":excluded,"max_per_target":1,"min_select":ctx.b_evolutions.size(),"max_select":ctx.b_evolutions.size(),"allow_cancel":false}]
func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)
func build_ucis_followup_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)
func resolve(card: CardInstance,state: GameState,ctx: Dictionary) -> void:
	var assignments: Array=ctx.get("b_evolve_assign",[])
	if rule=="skiploom" and not ctx.get("b_evolutions",[]).is_empty(): assignments=[{"source":ctx.b_evolutions[0],"target":source_slot(card,state)}]
	var used: Array=[]
	for entry: Dictionary in assignments:
		var evolution: CardInstance=entry.source
		var target: PokemonSlot=entry.target
		if evolution not in legal(card,state) or target not in targets(card,state,evolution) or target in used: continue
		used.append(target)
		pool(card,state).erase(evolution)
		if rule=="skiploom":
			var player:=state.players[card.owner_index]
			player.lost_zone.append_array(target.pokemon_stack)
			player.lost_zone.append_array(target.attached_energy)
			player.lost_zone.append_array(target.get_attached_tools())
			var fresh:=PokemonSlot.new()
			fresh.pokemon_stack.append(evolution)
			fresh.turn_played=state.turn_number
			if target==player.active_pokemon: player.active_pokemon=fresh
			else: player.bench[player.bench.find(target)]=fresh
		else:
			target.pokemon_stack.append(evolution)
			target.mark_top_card_changed()
			target.turn_evolved=state.turn_number
			var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
			processor.clear_evolution_effects(target,state)
			if not processor.preserves_evolution_status(state): target.clear_all_status()
		evolution.face_up=true
	if rule!="meganium": state.players[card.owner_index].shuffle_deck()
func execute(card: CardInstance,contexts: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(contexts))
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context())
