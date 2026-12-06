extends BaseEffect
var discard_source: bool
var processor: EffectProcessor
func _init(engine: EffectProcessor=null,discard_first:=false) -> void: processor=engine; discard_source=discard_first
func choices(card: CardInstance,state: GameState) -> Array:
	return state.players[1-card.owner_index].hand.filter(func(other: CardInstance): return other.card_data.card_type=="Supporter")
func proxy(original: CardInstance,owner: int) -> CardInstance:
	var data: CardData=original.card_data.duplicate(true)
	data.card_type="Pokemon"
	var copied:=CardInstance.create(data,owner)
	copied.set_meta("b_supporter_copy_proxy",true)
	return copied
func selected_effect(card: CardInstance,state: GameState,ctx: Dictionary) -> BaseEffect:
	var selected: Array=ctx.get("b_copy_supporter",[])
	if selected.size()!=1 or selected[0] not in choices(card,state): return null
	return processor.get_effect(selected[0].card_data.effect_id)
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]:
	return [{"id":"b_copy_supporter","title":"查看对手手牌，可选择1张支援者复制其效果","items":choices(card,state),"card_items":state.players[1-card.owner_index].hand.duplicate(),"min_select":0,"max_select":mini(1,choices(card,state).size()),"force_confirm":true,"allow_cancel":true,"visible_scope":"opponent_hand_revealed"}]
func build_ucis_followup_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	var effect:=selected_effect(card,state,ctx)
	if effect==null: return []
	var copied:=proxy(ctx.b_copy_supporter[0],card.owner_index)
	if not effect.can_execute(copied,state): return []
	var result:=effect.get_interaction_steps(copied,state)
	result.append_array(effect.get_followup_interaction_steps(copied,state,ctx))
	return result
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if not applies_to_attack_index(index): return
	var card:=attacker.get_top_card()
	var ctx:=get_attack_interaction_context()
	var effect:=selected_effect(card,state,ctx)
	if effect==null: return
	var original: CardInstance=ctx.b_copy_supporter[0]
	var copied:=proxy(original,card.owner_index)
	if discard_source:
		state.players[original.owner_index].hand.erase(original)
		state.players[original.owner_index].discard_card(original)
	if not effect.can_execute(copied,state): return
	effect.execute(copied,[ctx],state)
	# A copied Supporter is an effect source, not a physical card (for example Kahili).
	for player: PlayerState in state.players:
		for zone: Array in [player.hand,player.deck,player.discard_pile,player.lost_zone]: zone.erase(copied)
