extends BaseEffect
## Per-card activation limits around shared selection/effect implementations.
var delegate: BaseEffect
var once: bool
var condition: String

func _init(effect: BaseEffect=null,once_per_turn:=true,trigger:="normal") -> void:
	delegate=effect; once=once_per_turn; condition=trigger

func requires_trigger() -> bool:
	return condition not in ["normal","active"]

func can_use_ability(pokemon: PokemonSlot,state: GameState) -> bool:
	var card:=pokemon.get_top_card()
	if card==null or state.current_player_index!=card.owner_index: return false
	if condition in ["active","promote"] and state.players[card.owner_index].active_pokemon!=pokemon: return false
	if requires_trigger() and state.shared_turn_flags.get("a_trigger_source",-1)!=card.instance_id: return false
	if condition=="bench" and not pokemon.entered_bench_from_hand_this_turn(state.turn_number): return false
	if condition=="evolve" and pokemon.turn_evolved!=state.turn_number: return false
	for marker: Dictionary in pokemon.effects:
		if marker.get("type")=="a_ability_used" and marker.get("source")==card.instance_id and marker.get("turn")==state.turn_number and once: return false
	return delegate!=null and delegate.can_execute(card,state)

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	if requires_trigger():
		return [{"id":"a_trigger_use","title":"是否使用 "+card.get_name()+" 的特性？","items":[true,false],"labels":["使用特性","不使用"],"min_select":1,"max_select":1,"allow_cancel":false}]
	return delegate.get_interaction_steps(card,state)

func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	if requires_trigger():
		if ctx.get("a_trigger_use",[])!=[true]: return []
		var steps:=delegate.get_interaction_steps(card,state)
		steps.append_array(delegate.get_followup_interaction_steps(card,state,ctx))
		return steps
	return delegate.get_followup_interaction_steps(card,state,ctx)

func execute_ability(pokemon: PokemonSlot,_index: int,targets: Array,state: GameState) -> void:
	if not can_use_ability(pokemon,state): return
	var card:=pokemon.get_top_card()
	if not requires_trigger() or get_interaction_context(targets).get("a_trigger_use",[])==[true]: delegate.execute(card,targets,state)
	if requires_trigger():
		state.shared_turn_flags.erase("a_trigger_source")
		state.shared_turn_flags.erase("a_trigger_energy_type")
	pokemon.effects.append({"type":"a_ability_used","source":card.instance_id,"turn":state.turn_number})

func knocks_out_self() -> bool:
	return delegate!=null and delegate.has_method("knocks_out_self") and delegate.knocks_out_self()
