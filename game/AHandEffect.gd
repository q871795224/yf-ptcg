extends BaseEffect
var action: String
var hidden: bool
var count: int
var filter: String
func _init(operation:="reveal",face_down:=false,maximum:=0,card_filter:="") -> void:
	action=operation; hidden=face_down; count=maximum; filter=card_filter

func can_execute(card: CardInstance,state: GameState) -> bool: return not state.players[1-card.owner_index].hand.is_empty()

func legal(card: CardInstance,state: GameState) -> Array:
	var result: Array=[]
	for other: CardInstance in state.players[1-card.owner_index].hand:
		if hidden or action=="discard_all" or filter=="" or other.card_data.card_type==filter or filter=="Energy" and other.is_energy(): result.append(other)
	return result

func steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	var items:=legal(card,state)
	if items.is_empty() and state.players[1-card.owner_index].hand.is_empty(): return []
	var labels: Array[String]=[]
	for i in items.size(): labels.append("对手手牌 %d" % (i+1) if hidden else items[i].get_name())
	var step: Dictionary={"id":"a_hand_cards","title":"选择对手手牌" if count>0 else "查看对手的手牌","items":items,"labels":labels,"min_select":mini(count,items.size()),"max_select":mini(count,items.size()),"force_confirm":true,"allow_cancel":false,"visible_scope":"opponent_hand_hidden" if hidden else "opponent_hand_revealed"}
	if not hidden:
		step.card_items=state.players[1-card.owner_index].hand.duplicate()
		step.card_indices=[]
		step.choice_labels=[]
		for candidate: CardInstance in step.card_items:
			step.card_indices.append(items.find(candidate))
			step.choice_labels.append(candidate.get_name())
	return [step]

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]: return steps(card,state)

func followups(ctx: Dictionary) -> Array[Dictionary]:
	if not ctx.has("a_hand_cards"): return []
	if hidden and action!="discard":
		return [{"id":"a_hand_reveal","title":"选中的手牌","items":ctx.a_hand_cards,"min_select":0,"max_select":0,"force_confirm":true,"allow_cancel":false}]
	if action=="shuffle_option": return [{"id":"a_hand_shuffle","title":"让对手重洗并抽取相同数量手牌？","items":[true,false],"labels":["重洗手牌","保留手牌"],"min_select":1,"max_select":1,"allow_cancel":false}]
	return []

func build_ucis_followup_interaction_steps_spec_steps(_card: CardInstance,_state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(ctx)
func build_ucis_followup_attack_interaction_steps_spec_steps(_card: CardInstance,_attack: Dictionary,_state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(ctx)

func resolve(card: CardInstance,state: GameState,ctx: Dictionary) -> void:
	var opponent:=state.players[1-card.owner_index]
	if action=="shuffle_option" and ctx.get("a_hand_shuffle",[])==[true]:
		var size:=opponent.hand.size()
		opponent.deck.append_array(opponent.hand); opponent.hand.clear(); opponent.shuffle_deck()
		_draw_cards_with_log(state,1-card.owner_index,size,card,"effect")
		return
	if action in ["reveal","shuffle_option"]: return
	if action=="discard_all":
		var discarded: Array[CardInstance]=[]
		for chosen: CardInstance in opponent.hand:
			if chosen.card_data.card_type==filter: discarded.append(chosen)
		_discard_cards_from_hand_with_log(state,1-card.owner_index,discarded,card,"effect")
		return
	var moved:=0
	for chosen: CardInstance in ctx.get("a_hand_cards",[]):
		if chosen not in opponent.hand or moved>=count: continue
		if filter!="" and chosen.card_data.card_type!=filter and not (filter=="Energy" and chosen.is_energy()): continue
		if action=="discard":
			_discard_cards_from_hand_with_log(state,1-card.owner_index,[chosen],card,"effect")
			moved+=1
			continue
		opponent.hand.erase(chosen)
		match action:
			"deck": opponent.deck.append(chosen)
			"lost": opponent.lost_zone.append(chosen)
			"prize":
				var layout:=opponent.get_prize_layout()
				chosen.face_up=bool(state.shared_turn_flags.get("a_public_prizes_"+str(1-card.owner_index),false))
				opponent.prizes.append(chosen)
				layout.append(chosen)
		moved+=1
	if action=="deck": opponent.shuffle_deck()

func execute(card: CardInstance,targets: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(targets))
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context())
