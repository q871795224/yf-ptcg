extends BaseEffect
var hand_effect=preload("res://AZoneEffect.gd").new("discard","hand",1,{"card_type":["Pokemon"]})
var deck_effect=preload("res://AZoneEffect.gd").new("discard","deck",3,{"card_type":["Pokemon"]})
func can_execute(card: CardInstance,state: GameState) -> bool: return hand_effect.can_execute(card,state)
func build_ucis_interaction_steps_spec_steps(_card: CardInstance,_state: GameState) -> Array[Dictionary]:
	return [{"id":"a_stretcher_mode","title":"选择救援担架的效果","items":[true,false],"labels":["1 张宝可梦加入手牌","3 张宝可梦放回牌库"],"min_select":1,"max_select":1,"allow_cancel":true}]
func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if not ctx.has("a_stretcher_mode"): return []
	return (hand_effect if ctx.a_stretcher_mode==[true] else deck_effect).get_interaction_steps(card,state)
func execute(card: CardInstance,targets: Array,state: GameState) -> void:
	var ctx:=get_interaction_context(targets)
	(hand_effect if ctx.get("a_stretcher_mode",[])==[true] else deck_effect).execute(card,targets,state)
