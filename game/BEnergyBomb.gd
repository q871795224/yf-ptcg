extends "AZoneEffect.gd"
func _init() -> void: super("discard","attach",5,{"card_type":["Basic Energy","Special Energy"],"target_non_gx":true,"up_to":true})
func source_slot(card: CardInstance,state: GameState) -> PokemonSlot:
	for slot: PokemonSlot in state.players[card.owner_index].get_all_pokemon():
		if slot.get_top_card()==card: return slot
	return null
func cards(card: CardInstance,state: GameState) -> Array:
	var result: Array=state.players[card.owner_index].discard_pile.duplicate()
	var source:=source_slot(card,state)
	if source==null or source.attached_energy.is_empty(): return state.players[card.owner_index].discard_pile
	result.append_array(source.attached_energy)
	return result
func can_execute(_card: CardInstance,_state: GameState) -> bool: return true
func execute(card: CardInstance,targets: Array,state: GameState) -> void:
	var source:=source_slot(card,state)
	if source==null: return
	var player:=state.players[card.owner_index]
	for energy: CardInstance in source.attached_energy: player.discard_card(energy)
	source.attached_energy.clear()
	# The Pokémon is doomed before acceleration; the engine resolves the resulting KO and prizes.
	source.damage_counters=source.get_max_hp()+10000
	resolve(card,state,get_interaction_context(targets))

func knocks_out_self() -> bool: return true
