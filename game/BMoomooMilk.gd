extends "res://AHeal.gd"

func _init() -> void: super(0)

func can_heal_damage() -> bool: return true

func resolve(card: CardInstance,state: GameState,ctx: Dictionary,is_attack: bool) -> void:
	var processor: EffectProcessor=state.shared_turn_flags["_draw_effect_processor"]
	amount=0
	for n in 2:
		if processor.coin_flipper.flip(): amount+=30
	super.resolve(card,state,ctx,is_attack)
