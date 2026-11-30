extends "res://AZoneEffect.gd"

func _init() -> void: super("deck","hand",0,{"card_type":["Pokemon"],"evolved":true})
func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	maximum=0
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	for n in 2:
		if processor.coin_flipper.flip(): maximum+=1
	return build_steps(card,state)
func execute(card: CardInstance,targets: Array,state: GameState) -> void:
	if maximum>0: super.execute(card,targets,state)
