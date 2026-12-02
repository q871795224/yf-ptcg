extends BaseEffect
## Damage-counter placement shares field selection while retaining its own protections.
var count: int
var distributed: bool
var full_field: bool
func _init(counters:=2,distribute:=false,all_opponents:=false) -> void:
	count=counters; distributed=distribute; full_field=all_opponents

func total(card: CardInstance,state: GameState) -> int:
	if count>=0: return count
	if count==-2: return state.players[1-card.owner_index].get_all_pokemon().size()
	var amount:=0
	for other: CardInstance in state.players[1-card.owner_index].discard_pile:
		if other.card_data.is_pokemon(): amount+=1
	return amount

func can_execute(card: CardInstance,state: GameState) -> bool:
	return not state.players[1-card.owner_index].get_all_pokemon().is_empty()

func build_steps(card: CardInstance,state: GameState) -> Array[Dictionary]:
	if full_field: return []
	var items: Array=state.players[1-card.owner_index].get_all_pokemon()
	if items.is_empty() or total(card,state)==0: return []
	if distributed:
		return [{"id":"a_counters","title":"分配伤害指示物","ui_mode":"counter_distribution","items":[],"target_items":items,"total_counters":total(card,state),"min_select":total(card,state),"max_select":total(card,state),"allow_cancel":true}]
	return [{"id":"a_counter_target","title":"选择放置伤害指示物的宝可梦","items":items,"min_select":1,"max_select":1,"allow_cancel":true}]

func build_ucis_interaction_steps_spec_steps(card: CardInstance,state: GameState) -> Array[Dictionary]: return build_steps(card,state)
func build_ucis_attack_interaction_steps_spec_steps(card: CardInstance,_attack: Dictionary,state: GameState) -> Array[Dictionary]: return build_steps(card,state)

func resolve(card: CardInstance,state: GameState,ctx: Dictionary,is_attack: bool) -> void:
	var source: PokemonSlot
	for own: PokemonSlot in state.players[card.owner_index].get_all_pokemon():
		if own.get_top_card()==card: source=own; break
	if source==null: return
	var processor=state.shared_turn_flags.get("_draw_effect_processor")
	var entries: Array=ctx.get("a_counters",[])
	if not distributed:
		entries=[]
		var targets: Array=state.players[1-card.owner_index].get_all_pokemon() if full_field else ctx.get("a_counter_target",[])
		for target: PokemonSlot in targets: entries.append({"target":target,"amount":count*10})
	for entry: Dictionary in entries:
		var target: PokemonSlot=entry.get("target")
		if target==null or target not in state.players[1-card.owner_index].get_all_pokemon(): continue
		if processor.prevents_counter_placement(source,target,state): continue
		if is_attack and processor.is_attack_effect_prevented_by_defender_ability(source,target,state): continue
		if is_attack: _mark_attack_damage_counter_placement(target,state)
		target.damage_counters+=int(entry.amount)

func execute(card: CardInstance,targets: Array,state: GameState) -> void: resolve(card,state,get_interaction_context(targets),false)
func execute_attack(attacker: PokemonSlot,_defender: PokemonSlot,index: int,state: GameState) -> void:
	if applies_to_attack_index(index): resolve(attacker.get_top_card(),state,get_attack_interaction_context(),true)
