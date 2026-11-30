extends BaseEffect
var scope: String
var target_scope: String
var maximum: int
var energy_type: String
var optional: bool
var switch_source: bool
func _init(from_scope:="field",to_scope:="field",count:=1,type:="",may_decline:=false,switch_after:=false) -> void:
	scope=from_scope; target_scope=to_scope; maximum=count; energy_type=type; optional=may_decline; switch_source=switch_after

func source_slot(card: CardInstance,state: GameState) -> PokemonSlot:
	for target: PokemonSlot in state.players[card.owner_index].get_all_pokemon():
		if target.get_top_card()==card: return target
	return null

func targets(card: CardInstance,state: GameState) -> Array:
	var p:=state.players[card.owner_index]
	match target_scope:
		"source": return [source_slot(card,state)]
		"active": return [p.active_pokemon]
		"bench": return p.bench.duplicate()
	return p.get_all_pokemon()

func entries(card: CardInstance,state: GameState) -> Array:
	var result: Array=[]
	var p:=state.players[card.owner_index]
	var sources: Array=p.get_all_pokemon()
	if scope=="self": sources=[source_slot(card,state)]
	if scope=="bench": sources=p.bench.duplicate()
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	for source: PokemonSlot in sources:
		if source==null: continue
		var destination_exists:=false
		for target: PokemonSlot in targets(card,state):
			if target!=null and target!=source: destination_exists=true
		if not destination_exists: continue
		for energy: CardInstance in source.attached_energy:
			var types:=processor.get_energy_types(energy,state)
			if energy_type!="" and energy_type not in types and "ANY" not in types: continue
			result.append({"card":energy,"slot":source})
	return result

func can_execute(card: CardInstance,state: GameState) -> bool: return not entries(card,state).is_empty()

func steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	var items: Array=[]
	var labels: Array[String]=[]
	var preferred: Array=[]
	for entry: Dictionary in entries(card,state):
		if entry.slot!=state.players[card.owner_index].active_pokemon: preferred.append(items.size())
		items.append(entry.card)
		labels.append(entry.card.get_name()+" · "+entry.slot.get_pokemon_name())
	if items.is_empty(): return []
	var limit:=items.size() if maximum<0 else mini(maximum,items.size())
	return [{"id":"a_move_sources","title":"选择要转移的能量","items":items,"labels":labels,"min_select":0 if optional else limit,"max_select":limit,"force_confirm":true,"allow_cancel":true,"a_preferred_source_indices":preferred}]

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]: return steps(card,state)
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]: return steps(card,state)

func followups(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]:
	var selected: Array=ctx.get("a_move_sources",[])
	if selected.is_empty() or target_scope in ["active","source"]: return []
	var choices:=targets(card,state)
	var excluded: Dictionary={}
	var legal:=entries(card,state)
	for i in selected.size():
		for entry: Dictionary in legal:
			if entry.card==selected[i] and entry.slot in choices: excluded[i]=[choices.find(entry.slot)]
	return [{"id":"a_move_assign","title":"选择能量的目标宝可梦","ui_mode":"card_assignment","items":[],"source_items":selected,"target_items":choices,"exclude_target_indices_by_source":excluded,"min_select":selected.size(),"max_select":selected.size(),"allow_cancel":false}]

func build_ucis_followup_interaction_steps_spec_steps(card: CardInstance,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)
func build_ucis_followup_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState,ctx: Dictionary) -> Array[Dictionary]: return followups(card,state,ctx)

func resolve(card: CardInstance,state: GameState,ctx: Dictionary) -> void:
	var selected: Array=ctx.get("a_move_sources",[])
	var legal:=entries(card,state)
	var moved:=0
	for energy: CardInstance in selected:
		var source: PokemonSlot
		for entry: Dictionary in legal:
			if entry.card==energy: source=entry.slot
		if source==null: continue
		var target: PokemonSlot=state.players[card.owner_index].active_pokemon if target_scope=="active" else (source_slot(card,state) if target_scope=="source" else null)
		for assignment: Dictionary in ctx.get("a_move_assign",[]):
			if assignment.get("source")==energy: target=assignment.get("target")
		if target==null or target==source or target not in targets(card,state): continue
		source.attached_energy.erase(energy)
		target.attached_energy.append(energy)
		moved+=1
	if moved>0 and switch_source:
		var pokemon:=source_slot(card,state)
		if pokemon in state.players[card.owner_index].bench: _switch_active_with_bench(state,card.owner_index,pokemon,"a_energy_move")

func execute(card: CardInstance,contexts: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(contexts))
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context())

func ai_wants(card: CardInstance,state: GameState) -> bool:
	var active:=state.players[card.owner_index].active_pokemon
	var processor: EffectProcessor=state.shared_turn_flags.get("_draw_effect_processor")
	for entry: Dictionary in entries(card,state):
		if entry.slot==active: continue
		for move: Dictionary in active.get_card_data().attacks:
			if not RuleValidator.new().has_enough_energy(active,str(move.cost),processor,state): return true
	return false
