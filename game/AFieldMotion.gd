extends BaseEffect
var scope: String
var destination: String
var count: int
var optional: bool
var coin: bool
var heads:=true
func _init(target_scope: String,dest: String,maximum:=1,may_decline:=false,require_coin:=false) -> void:
	scope=target_scope; destination=dest; count=maximum; optional=may_decline; coin=require_coin

func candidates(card: CardInstance,state: GameState) -> Array:
	var own:=state.players[card.owner_index]
	var enemy:=state.players[1-card.owner_index]
	match scope:
		"self": return [own.active_pokemon] if own.active_pokemon!=null else []
		"opponent_active", "opponent_active_with_bench", "opponent_active_status":
			if scope=="opponent_active_with_bench" and enemy.bench.is_empty(): return []
			if scope=="opponent_active_status" and enemy.active_pokemon!=null and not enemy.active_pokemon.has_any_status(): return []
			return [enemy.active_pokemon] if enemy.active_pokemon!=null else []
		"opponent_basic":
			var result: Array=[]
			for target: PokemonSlot in enemy.get_all_pokemon():
				if target.get_card_data().is_basic_pokemon() and target.get_card_data().mechanic!="GX": result.append(target)
			return result
		"opponent_bench": return enemy.bench.duplicate()
		"own", "own_damaged", "own_all":
			var result: Array=[]
			for target: PokemonSlot in own.get_all_pokemon():
				if scope=="own_damaged" and target.damage_counters==0: continue
				if scope!="own_all" and target==own.active_pokemon and own.bench.is_empty(): continue
				result.append(target)
			return result
	return []

func can_execute(card: CardInstance,state: GameState) -> bool: return not candidates(card,state).is_empty()

func steps(card: CardInstance,state: GameState,is_trainer: bool) -> Array[Dictionary]:
	if coin and is_trainer:
		var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
		heads=processor.coin_flipper.flip()
		if not heads: return []
	if scope.begins_with("opponent_active"): return []
	var items:=candidates(card,state)
	if items.is_empty(): return []
	return [{"id":"a_motion_targets","title":"选择宝可梦","items":items,"min_select":0 if optional else mini(count,items.size()),"max_select":mini(count,items.size()),"allow_cancel":not coin,"force_confirm":optional}]

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]: return steps(card,state,true)
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]: return steps(card,state,false)

func followups(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	var own:=state.players[card.owner_index]
	if scope in ["own","own_damaged"] and own.active_pokemon in ctx.get("a_motion_targets",[]) and not own.bench.is_empty():
		return [{"id":"a_motion_replacement","title":"选择上场的备战宝可梦","items":own.bench.duplicate(),"min_select":1,"max_select":1,"allow_cancel":false}]
	return []

func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)
func build_ucis_followup_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)

func resolve(card: CardInstance,state: GameState,ctx: Dictionary,is_attack: bool) -> void:
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	if coin:
		if is_attack: heads=processor.coin_flipper.flip()
		if not heads: return
	var selected: Array=candidates(card,state) if scope.begins_with("opponent_active") else ctx.get("a_motion_targets",[])
	var moved:=0
	for target: PokemonSlot in selected:
		if target not in candidates(card,state) or moved>=count: continue
		var owner:=target.get_top_card().owner_index
		if is_attack and owner!=card.owner_index and processor.is_attack_effect_prevented_by_defender_ability(state.players[card.owner_index].active_pokemon,target,state): continue
		if destination=="knockout":
			if is_attack: _mark_attack_damage_counter_placement(target,state)
			target.damage_counters=processor.get_effective_max_hp(target,state)
			continue
		var p:=state.players[owner]
		if target==p.active_pokemon:
			if not ctx.get("a_motion_replacement",[]).is_empty(): _remove_active_and_promote(state,owner,target,ctx.a_motion_replacement[0],"a_field_motion")
			else: _remove_active(state,owner,target,"a_field_motion")
		else: p.bench.erase(target)
		var cards: Array[CardInstance]=target.pokemon_stack.duplicate()
		cards.append_array(target.attached_energy)
		cards.append_array(target.get_attached_tools())
		for moved_card: CardInstance in cards: moved_card.face_up=destination!="deck"
		match destination:
			"hand": p.hand.append_array(cards)
			"deck": p.deck.append_array(cards); p.shuffle_deck()
			"discard": p.discard_cards(cards)
		moved+=1

func execute(card: CardInstance,targets: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(targets),false)
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context(),true)
