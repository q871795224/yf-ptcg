extends BaseEffect
var rule: String
var delegates: Array[BaseEffect]=[]

func _init(kind: String) -> void:
	rule=kind
	match rule:
		"energy_recycle": delegates=[preload("res://AZoneEffect.gd").new("discard","hand",1,{"card_type":["Basic Energy"]}),preload("res://AZoneEffect.gd").new("discard","deck",3,{"card_type":["Basic Energy"]})]
		"tate_liza": delegates=[EffectShuffleDrawCards.new(5),preload("res://AGust.gd").new("self")]
		"diantha": delegates=[preload("res://AZoneEffect.gd").new("discard","hand",2)]
		"morty": delegates=[preload("res://AHandEffect.gd").new("deck",false,2)]
		"zinnia": delegates=[preload("res://AZoneEffect.gd").new("hand","attach",2,{"card_type":["Basic Energy"],"target_type":"N","up_to":true},"one_field")]
		"mars": delegates=[preload("res://AHandEffect.gd").new("discard",true,1)]

func gate(card: CardInstance,state: GameState) -> bool:
	if rule in ["diantha","morty","zinnia"]:
		if not state.was_knocked_out_during_opponents_previous_turn(card.owner_index): return false
		if rule!="zinnia":
			var types: Array=state.shared_turn_flags.get("b_knockout_types:%d:%d" % [card.owner_index,state.turn_number-1],[])
			if ("Y" if rule=="diantha" else "P") not in types: return false
	return true

func can_execute(card: CardInstance,state: GameState) -> bool:
	if not gate(card,state): return false
	var player:=state.players[card.owner_index]
	if rule=="bonnie": return state.stadium_card!=null and not (state.stadium_card.card_data.prism_star and card.card_data.card_type=="Supporter")
	if rule=="tv": return not player.deck.is_empty() or player.hand.size()>int(card in player.hand)
	if rule in ["kahili","mars","ingo_emmet"]: return not player.deck.is_empty() or rule=="mars" and not state.players[1-card.owner_index].hand.is_empty()
	for effect: BaseEffect in delegates:
		if effect.can_execute(card,state): return true
	return false

func branch(card: CardInstance,state: GameState,ctx: Dictionary) -> BaseEffect:
	if delegates.size()==1: return delegates[0]
	if ctx.get("b_trainer_mode",[]).is_empty(): return null
	var index:=int(ctx.b_trainer_mode[0].number)
	return delegates[index] if index>=0 and index<delegates.size() else null

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	var player:=state.players[card.owner_index]
	if rule=="ingo_emmet":
		return [{"id":"b_trainer_peek","title":"查看牌库上方的卡牌","items":player.deck.slice(0,1),"min_select":0,"max_select":0,"force_confirm":true,"allow_cancel":false,"visible_scope":"own_deck_top"}]
	if delegates.size()>1:
		var items: Array=[]
		var labels: Array=[]
		var names: Array=["回收1张基本能量到手牌","将3张基本能量洗回牌库"] if rule=="energy_recycle" else ["洗回手牌并抽5张","与备战宝可梦互换"]
		for i in delegates.size():
			if delegates[i].can_execute(card,state): items.append({"number":i}); labels.append(names[i])
		return [{"id":"b_trainer_mode","title":"选择一个效果","items":items,"labels":labels,"min_select":1,"max_select":1,"allow_cancel":false}]
	if rule=="tv":
		var items: Array=player.hand.duplicate()
		items.erase(card)
		items.append_array(player.deck.slice(0,3))
		return [{"id":"b_tv_discard","title":"抽3张牌后，选择弃置的1张手牌","items":items,"min_select":mini(1,items.size()),"max_select":mini(1,items.size()),"allow_cancel":false,"visible_scope":"own_hand_and_deck_top"}]
	var steps: Array[Dictionary]=[]
	if delegates.size()==1: steps.assign(delegates[0].get_interaction_steps(card,state))
	return steps

func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if rule=="ingo_emmet" and ctx.has("b_trainer_peek"):
		return [{"id":"b_trainer_mode","title":"弃掉手牌后，从哪里抽5张？","items":[{"number":0},{"number":1}],"labels":["牌库上方","牌库下方"],"min_select":1,"max_select":1,"allow_cancel":false}]
	var effect:=branch(card,state,ctx)
	if effect==null: return []
	var steps: Array[Dictionary]=[]
	if delegates.size()>1: steps.assign(effect.get_interaction_steps(card,state))
	steps.append_array(effect.get_followup_interaction_steps(card,state,ctx))
	return steps

func execute(card: CardInstance,targets: Array,state: GameState) -> void:
	var player:=state.players[card.owner_index]
	var ctx:=get_interaction_context(targets)
	match rule:
		"kahili":
			_draw_cards_with_log(state,card.owner_index,2,card,"trainer")
			var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
			if processor.coin_flipper.flip(): player.hand.append(card)
		"mars":
			_draw_cards_with_log(state,card.owner_index,2,card,"trainer")
			delegates[0].execute(card,targets,state)
		"tv":
			_draw_cards_with_log(state,card.owner_index,3,card,"trainer")
			var selected: Array[CardInstance]=[]
			selected.assign(ctx.get("b_tv_discard",[]))
			_discard_cards_from_hand_with_log(state,card.owner_index,selected,card,"trainer")
		"ingo_emmet":
			_discard_cards_from_hand_with_log(state,card.owner_index,player.hand.duplicate(),card,"trainer")
			if not ctx.get("b_trainer_mode",[]).is_empty() and int(ctx.b_trainer_mode[0].number)==1:
				for n in mini(5,player.deck.size()):
					var drawn: CardInstance=player.deck.pop_back()
					drawn.face_up=true
					player.hand.append(drawn)
			else: _draw_cards_with_log(state,card.owner_index,5,card,"trainer")
		"bonnie":
			if state.stadium_card==null or state.stadium_card.card_data.prism_star and card.card_data.card_type=="Supporter": return
			state.players[state.stadium_owner_index].discard_card(state.stadium_card)
			state.stadium_card=null
			state.stadium_owner_index=-1
			state.shared_turn_flags.b_bonnie={"owner":card.owner_index,"turn":state.turn_number}
		_:
			var effect:=branch(card,state,ctx)
			if effect!=null: effect.execute(card,targets,state)
