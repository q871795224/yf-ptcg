extends BaseEffect
var scope: String
var filter: String
var amount: int
var destination: String
var stage: String
var second_player_first_turn_only: bool
func _init(target_scope: String,card_filter: String,count:=1,dest:="discard",target_stage: String="",opening_only:=false) -> void:
	scope=target_scope; filter=card_filter; amount=count; destination=dest
	stage=target_stage
	second_player_first_turn_only=opening_only

func candidates(card: CardInstance,state: GameState) -> Array:
	var result: Array=[]
	var sides: Array=[0,1] if scope in ["both","both_active"] else [card.owner_index if scope=="self" else 1-card.owner_index]
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	for side: int in sides:
		var player:=state.players[side]
		var field: Array=[player.active_pokemon] if scope in ["opponent_active","both_active"] else player.get_all_pokemon()
		for target: PokemonSlot in field:
			if target==null or stage!="" and target.get_card_data().stage!=stage: continue
			if processor!=null and processor.is_protected_from_opponent_hand_trainer_effect(target,card,state): continue
			if filter in ["Energy","Special Energy"]:
				for energy: CardInstance in target.attached_energy:
					if filter=="Energy" or energy.card_data.card_type==filter: result.append(energy)
			else:
				result.append_array(target.get_attached_tools())
				if filter=="ToolSpecialEnergyOrStadium":
					for energy: CardInstance in target.attached_energy:
						if energy.card_data.card_type=="Special Energy": result.append(energy)
	if filter in ["ToolOrStadium","ToolSpecialEnergyOrStadium"] and state.stadium_card!=null:
		if not (state.stadium_card.card_data.prism_star and card.card_data.card_type in ["Item","Supporter"]): result.append(state.stadium_card)
	return result

func can_execute(card: CardInstance,state: GameState) -> bool:
	if second_player_first_turn_only and (card.owner_index==state.first_player_index or not state.is_first_turn_for_player(card.owner_index)): return false
	return not candidates(card,state).is_empty()

func steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	if amount<0: return []
	var items:=candidates(card,state)
	if items.is_empty(): return []
	return [{"id":"a_attached_cards","remove_energy":filter in ["Energy","Special Energy"],"title":"选择场上的卡牌","items":items,"min_select":mini(amount,items.size()) if filter!="ToolOrStadium" else 0,"max_select":mini(amount,items.size()),"allow_cancel":true}]

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]: return steps(card,state)

func resolve(card: CardInstance,state: GameState,ctx: Dictionary,is_attack: bool) -> void:
	var legal:=candidates(card,state)
	var selected: Array=legal if amount<0 else ctx.get("a_attached_cards",[])
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	var shuffle_sides: Array[int]=[]
	for chosen: CardInstance in selected:
		if chosen not in legal: continue
		if chosen==state.stadium_card:
			var stadium_owner:=state.players[state.stadium_owner_index]
			if destination=="lost": stadium_owner.lost_zone.append(chosen)
			else: stadium_owner.discard_card(chosen)
			state.stadium_card=null
			state.stadium_owner_index=-1
			continue
		for player: PlayerState in state.players:
			for target: PokemonSlot in player.get_all_pokemon():
				if chosen not in target.attached_energy and chosen not in target.get_attached_tools(): continue
				if is_attack and player.player_index!=card.owner_index and processor.is_attack_effect_prevented_by_defender_ability(state.players[card.owner_index].active_pokemon,target,state): continue
				if chosen in target.attached_energy:
					target.attached_energy.erase(chosen)
					if is_attack: _record_attack_effect_discarded_attached_energy(target,chosen,state)
				else: target.remove_attached_tool(chosen)
				match destination:
					"hand": player.hand.append(chosen)
					"lost":
						chosen.face_up=true
						player.lost_zone.append(chosen)
					"deck_top":
						chosen.face_up=false
						player.deck.push_front(chosen)
					"deck":
						chosen.face_up=false
						player.deck.append(chosen)
						if player.player_index not in shuffle_sides: shuffle_sides.append(player.player_index)
					_: player.discard_card(chosen)
	for side: int in shuffle_sides:
		state.players[side].shuffle_deck()

func execute(card: CardInstance,targets: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(targets),false)
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context(),true)
