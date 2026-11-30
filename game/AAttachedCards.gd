extends BaseEffect
var scope: String
var filter: String
var amount: int
var destination: String
func _init(target_scope: String,card_filter: String,count:=1,dest:="discard") -> void:
	scope=target_scope; filter=card_filter; amount=count; destination=dest

func candidates(card: CardInstance,state: GameState) -> Array:
	var result: Array=[]
	var sides: Array=[0,1] if scope=="both" else [card.owner_index if scope=="self" else 1-card.owner_index]
	for side: int in sides:
		for target: PokemonSlot in state.players[side].get_all_pokemon():
			if filter in ["Energy","Special Energy"]:
				for energy: CardInstance in target.attached_energy:
					if filter=="Energy" or energy.card_data.card_type==filter: result.append(energy)
			else: result.append_array(target.get_attached_tools())
	if filter=="ToolOrStadium" and state.stadium_card!=null: result.append(state.stadium_card)
	return result

func can_execute(card: CardInstance,state: GameState) -> bool: return not candidates(card,state).is_empty()

func steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	if amount<0: return []
	var items:=candidates(card,state)
	if items.is_empty(): return []
	return [{"id":"a_attached_cards","title":"选择场上的卡牌","items":items,"min_select":mini(amount,items.size()) if filter!="ToolOrStadium" else 0,"max_select":mini(amount,items.size()),"allow_cancel":true}]

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]: return steps(card,state)

func resolve(card: CardInstance,state: GameState,ctx: Dictionary,is_attack: bool) -> void:
	var legal:=candidates(card,state)
	var selected: Array=legal if amount<0 else ctx.get("a_attached_cards",[])
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	for chosen: CardInstance in selected:
		if chosen not in legal: continue
		if chosen==state.stadium_card:
			state.players[state.stadium_owner_index].discard_pile.append(chosen)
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
				if destination=="hand": player.hand.append(chosen)
				else: player.discard_pile.append(chosen)

func execute(card: CardInstance,targets: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(targets),false)
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context(),true)
