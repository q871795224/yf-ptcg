extends "res://AZoneEffect.gd"

var coin_count: int

func _init(source: String="deck",flips: int=2,criteria: Dictionary={"card_type":["Pokemon"],"evolved":true},target_zone:="hand") -> void:
	super(source,target_zone,0,criteria)
	coin_count=flips

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	maximum=0
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	for n in coin_count:
		if processor.coin_flipper.flip(): maximum+=1
	var steps:=build_steps(card,state)
	for step: Dictionary in steps: step.allow_cancel=false
	return steps
func execute(card: CardInstance,targets: Array,state: GameState) -> void:
	if maximum>0: super.execute(card,targets,state)
