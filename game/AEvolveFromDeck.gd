extends BaseEffect
var scope: String
var match_energy: bool
func _init(target_scope:="self",same_energy:=false) -> void: scope=target_scope; match_energy=same_energy

func candidates(card: CardInstance,state: GameState,evolution: CardInstance=null) -> Array:
	var result: Array=[]
	for target: PokemonSlot in state.players[card.owner_index].get_all_pokemon():
		if scope=="self" and target.get_top_card()!=card: continue
		if evolution!=null and not target.get_card_data().matches_rule_identity_name(evolution.card_data.evolves_from): continue
		result.append(target)
	return result

func legal_cards(card: CardInstance,state: GameState) -> Array:
	var result: Array=[]
	for evolution: CardInstance in state.players[card.owner_index].deck:
		if not evolution.card_data.is_evolution_pokemon() or candidates(card,state,evolution).is_empty(): continue
		if match_energy and evolution.card_data.energy_type!=str(state.shared_turn_flags.get("a_trigger_energy_type","")): continue
		result.append(evolution)
	return result

func can_execute(card: CardInstance,state: GameState) -> bool: return not state.players[card.owner_index].deck.is_empty()

func steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	return [build_full_library_search_step("a_deck_evolution","选择进化卡牌",state.players[card.owner_index].deck,legal_cards(card,state),VISIBLE_SCOPE_OWN_FULL_DECK,0,1,{"force_confirm":true,"allow_cancel":false})]
func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]: return steps(card,state)

func followups(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if scope=="self" or ctx.get("a_deck_evolution",[]).is_empty(): return []
	return [{"id":"a_deck_evolution_target","title":"选择进行进化的宝可梦","items":candidates(card,state,ctx.a_deck_evolution[0]),"min_select":1,"max_select":1,"allow_cancel":false}]
func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)
func build_ucis_followup_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)

func resolve(card: CardInstance,state: GameState,ctx: Dictionary) -> void:
	var selected: Array=ctx.get("a_deck_evolution",[])
	if not selected.is_empty() and selected[0] in legal_cards(card,state):
		var evolution: CardInstance=selected[0]
		var targets:=candidates(card,state,evolution)
		var target: PokemonSlot=targets[0] if scope=="self" and not targets.is_empty() else (ctx.a_deck_evolution_target[0] if not ctx.get("a_deck_evolution_target",[]).is_empty() else null)
		if target!=null and target in targets:
			state.players[card.owner_index].deck.erase(evolution)
			evolution.face_up=true
			target.pokemon_stack.append(evolution); target.turn_evolved=state.turn_number; target.mark_top_card_changed()
			var processor=state.shared_turn_flags.get("_draw_effect_processor")
			processor.clear_evolution_effects(target,state)
			if not processor.preserves_evolution_status(state): target.clear_all_status()
	state.players[card.owner_index].shuffle_deck()

func execute(card: CardInstance,contexts: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(contexts))
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context())
