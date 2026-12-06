extends BaseEffect
var herb: bool
var heal=preload("res://AHeal.gd")
var gust=preload("res://AGust.gd").new("opponent")

func _init(mixed_herb:=false) -> void: herb=mixed_herb

func partners(card: CardInstance,state: GameState) -> Array:
	var result: Array=[]
	for held: CardInstance in state.players[card.owner_index].hand:
		if held!=card and held.get_name()==card.get_name(): result.append(held)
	return result

func single_effect() -> BaseEffect: return heal.new(0,false,true,1)
func paired_effect() -> BaseEffect: return heal.new(90,false,true,-1) if herb else gust
func preserves_opponent_trainer_choices() -> bool: return not herb

func allowed(card: CardInstance,state: GameState,count: int) -> bool:
	if count==2: return not partners(card,state).is_empty() and paired_effect().can_execute(card,state)
	if herb: return single_effect().can_execute(card,state)
	var player:=state.players[card.owner_index]
	return player.hand.size()-int(card in player.hand)<3 and not player.deck.is_empty()

func can_execute(card: CardInstance,state: GameState) -> bool: return allowed(card,state,1) or allowed(card,state,2)

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	var items: Array=[]
	var labels: Array=[]
	for count in [1,2]:
		if allowed(card,state,count): items.append({"number":count}); labels.append("使用1张" if count==1 else "同时使用2张")
	return [{"id":"b_pair_mode","title":"选择使用张数","items":items,"labels":labels,"min_select":1,"max_select":1,"allow_cancel":false}]

func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if ctx.get("b_pair_mode",[]).is_empty(): return []
	var pair: bool=int(ctx.b_pair_mode[0].number)==2
	if pair and not ctx.has("b_pair_card"):
		return [{"id":"b_pair_card","title":"选择同时使用的另一张卡牌","items":partners(card,state),"min_select":1,"max_select":1,"allow_cancel":false}]
	if not pair and not herb: return []
	var effect:=paired_effect() if pair else single_effect()
	var steps:=effect.get_interaction_steps(card,state)
	steps.append_array(effect.get_followup_interaction_steps(card,state,ctx))
	return steps

func execute(card: CardInstance,contexts: Array,state: GameState) -> void:
	var ctx:=get_interaction_context(contexts)
	var pair: bool=not ctx.get("b_pair_mode",[]).is_empty() and int(ctx.b_pair_mode[0].number)==2
	if pair:
		var selected: Array[CardInstance]=[]
		selected.assign(ctx.get("b_pair_card",[]))
		if selected.size()!=1 or selected[0] not in partners(card,state): return
		_discard_cards_from_hand_with_log(state,card.owner_index,selected,card,"trainer")
	if pair or herb:
		var effect:=paired_effect() if pair else single_effect()
		effect.execute(card,contexts,state)
	else:
		_draw_cards_with_log(state,card.owner_index,maxi(0,3-state.players[card.owner_index].hand.size()),card,"trainer")
