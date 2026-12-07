extends RefCounted
## A mirrored 60-card practice deck. Every zone holds real engine instances.
var gsm := preload("res://ARules.gd").new()
var log_source: CardInstance
var last_damage := 0
var redraws := [0,0]

const Store=preload("res://LocalStore.gd")
const ZoneEffect=preload("res://AZoneEffect.gd")
const Effects=preload("res://AEffects.gd")
const Activated=preload("res://AAbility.gd")
const Interaction=preload("res://AInteraction.gd")
const BattleAiV2=preload("res://BattleAiV2.gd")
const NativeMatch=preload("res://NativeMatch.gd")
var battle_spec: Dictionary
var ai_versions: Array = [1, 1]
var interaction: Interaction
var pending_scene_choice: Dictionary={}
var scene_choice_serial:=0
var journal: Array=[]
var battle_seed: int
var chosen: Dictionary
var opponent_deck: Dictionary
var restored:=true
var persistent:=false
var coin_shown:=false
var save_ok:=true
var save_path:=Store.BATTLE
var native: NativeMatch
var native_error := ""

func _init(spec: Dictionary, staged:=false, counts: Dictionary={}, resume: Dictionary={}, search_probe:=false) -> void:
	battle_spec=spec
	gsm.action_logged.connect(record_action)
	gsm.player_choice_required.connect(record_choice)
	if search_probe:
		gsm.register_a_effects(spec)
		return
	if staged:
		setup_regression_fixture(spec)
		return
	chosen=resume.get("deck",counts).duplicate()
	battle_seed=int(resume.get("seed",randi()))
	gsm.random_event_port.configure_seed(battle_seed)
	var legacy: Dictionary = spec.legacy_deck
	# Older saves predate selectable opponents and always used the legacy practice deck.
	opponent_deck = resume.get("opponent", legacy if not resume.is_empty() or counts.is_empty() else spec.theme_deck).duplicate()
	var own_counts: Dictionary = legacy if chosen.is_empty() else chosen
	var known: Dictionary = {}
	for entry: Dictionary in spec.cards: known[entry.set_code + "_" + entry.card_index] = true
	for uid: String in own_counts:
		if not known.has(uid) or int(own_counts[uid]) <= 0:
			restored = false
			return
	var standard:=DeckData.new()
	var own:=DeckData.new()
	for entry: Dictionary in spec.cards:
		var uid: String=entry.set_code+"_"+entry.card_index
		add_entry(standard,entry,int(opponent_deck.get(uid,0)))
		add_entry(own,entry,int(own_counts.get(uid,0)))
	if own.total_cards!=60 or standard.total_cards!=60:
		restored=false
		return
	gsm.start_game(own,standard,-1,true)
	gsm.register_a_effects(spec)
	var removed_nest_choices := 0
	for saved_step: Array in resume.get("actions",[]):
		var step := saved_step.duplicate()
		if step.size()>=3 and step[0] in ["effect_choice", "cancel_effect"]:
			step[2] = int(step[2]) - removed_nest_choices
		# Older saves could record an option before opening the empty search view.
		if step.size()==5 and step[0]=="effect_choice" and interaction!=null and int(step[2])==interaction.token:
			var selection := interaction.current_step()
			if selection.get("id")=="basic_pokemon" and selection.get("readonly",false):
				if step[4]==[1]:
					removed_nest_choices+=1
					continue
				if step[4]==[0]: step.resize(4)
		if not apply(step):
			restored=false
			return
		ensure_pending_interaction()
		journal.append(step)
	coin_shown=resume.get("coin",false)

func add_entry(deck: DeckData, entry: Dictionary, count: int) -> void:
	if count<=0: return
	deck.cards.append({"set_code":entry.set_code,"card_index":entry.card_index,
		"name":entry.name,"card_type":entry.card_type,"count":count})
	deck.total_cards+=count

func checkpoint() -> void:
	if not persistent or not restored or not native_error.is_empty(): return
	var snapshot:={"seed":battle_seed,"deck":chosen,"opponent":opponent_deck,"actions":journal,"coin":coin_shown}
	if gsm.game_state.is_game_over():
		if save_path==Store.BATTLE:
			if FileAccess.file_exists(save_path): save_ok=DirAccess.remove_absolute(save_path)==OK
			return
		var summary := result(gsm.game_state)
		if native != null:
			summary.winner = winner()
			summary.prizes = [prizes_remaining(0), prizes_remaining(1)]
		snapshot.merge(summary)
	save_ok=Store.write(save_path,snapshot)

static func result(state: GameState) -> Dictionary:
	return {"winner":state.winner_index,"reason":state.win_reason,
		"prizes":[state.players[0].prizes.size(),state.players[1].prizes.size()]}

func winner() -> int:
	if native == null: return gsm.game_state.winner_index
	return int(native.position.phase.get("side", -1))

func prizes_remaining(side: int) -> int:
	if native == null: return gsm.game_state.players[side].prizes.size()
	return int(native.position.board[side].prizes_remaining)

func turn_number() -> int:
	return gsm.game_state.turn_number if native == null else int(native.position.turn)

func hand_count(side: int) -> int:
	return gsm.game_state.players[side].hand.size() if native == null else int(native.position.board[side].hand_count)

func deck_count(side: int) -> int:
	return gsm.game_state.players[side].deck.size() if native == null else int(native.position.board[side].deck_count)

func is_main_turn(side: int) -> bool:
	if native != null: return native.position.phase.kind == "main" and native.position.actor == side
	return gsm.game_state.phase==GameState.GamePhase.MAIN and gsm.game_state.current_player_index==side and gsm.get_pending_decision_snapshot().is_empty()

func field_health(side: int, slot: PokemonSlot) -> Vector2i:
	if native == null:
		return Vector2i(gsm.effect_processor.get_effective_remaining_hp(slot,gsm.game_state),
			gsm.effect_processor.get_effective_max_hp(slot,gsm.game_state))
	var address := slot_address(side,slot)
	var player: Dictionary = native.position.board[side]
	var pokemon: Dictionary = player.active if address.kind=="active" else player.bench[int(address.index)]
	var index := 0 if address.kind=="active" else int(address.index)+1
	var maximum := int(native.position.slot_max_hp[side][index])
	return Vector2i(maxi(0,maximum-int(pokemon.damage)),maximum)

func start_native() -> bool:
	native = NativeMatch.new()
	var own: Dictionary = battle_spec.legacy_deck if chosen.is_empty() else chosen
	if not native.start(battle_seed, [own, opponent_deck], journal):
		native_error = native.error
	elif not native.agrees_with(gsm.game_state, gsm.random_event_port.event_cursor()):
		native_error = "opening position differs"
	return native_error.is_empty()

# Store public commands by zone position. The engine seed reproduces both hidden decks.
func act(kind: String,side: int,value: Variant=0,target: PokemonSlot=null, choices: Array=[]) -> bool:
	if not native_error.is_empty(): return false
	var p:=gsm.game_state.players[side]
	var index:=int(value) if value is int or value is bool else p.hand.find(value)
	var slot: int=p.bench.find(target)+1 if target!=null and target!=p.active_pokemon else 0
	var step:=[kind,side,index,slot]
	if not choices.is_empty(): step.append(choices.duplicate())
	if native != null and not native.prepare(journal.size(), step):
		var reason := "Rust battle action %d (%s): %s" % [journal.size(), kind, native.error]
		if side==1: native_error = reason
		push_warning(reason)
		return false
	if not apply(step):
		if native != null and not native.resolve(false): native_error = native.error
		return false
	ensure_pending_interaction()
	if native != null:
		if not native.agrees_with(gsm.game_state, gsm.random_event_port.event_cursor(), true):
			native.resolve(false)
			native_error = "positions differ after %s on turn %s" % [kind, gsm.game_state.turn_number]
		elif not native.resolve(true):
			native_error = native.error
		if not native_error.is_empty():
			push_error("Rust battle action %d: %s" % [journal.size(), native_error])
			return false
	journal.append(step)
	checkpoint()
	return true

func apply(step: Array) -> bool:
	var previous: Dictionary={}
	var active_before: Array=[]
	for player: PlayerState in gsm.game_state.players: active_before.append(player.active_pokemon)
	var hands: Dictionary={}
	for player: PlayerState in gsm.game_state.players:
		for target: PokemonSlot in player.get_all_pokemon(): previous[target.get_top_card().instance_id]=true
		for card: CardInstance in player.hand: hands[card.instance_id]=true
	var accepted:=apply_command(step)
	log_source=null
	if not accepted: return false
	var state:=gsm.game_state
	for player: PlayerState in state.players:
		for target: PokemonSlot in player.get_all_pokemon():
			if gsm.effect_processor.prevents_special_status(target,state): target.clear_all_status()
	if state.phase==GameState.GamePhase.MAIN:
		for source: PokemonSlot in state.players[state.current_player_index].get_all_pokemon():
			var top:=source.get_top_card()
			if previous.has(top.instance_id) or not hands.has(top.instance_id): continue
			var effect:=gsm.effect_processor.get_ability_effect(source,0,state)
			if effect is Activated and effect.condition in ["bench","evolve"]:
				state.shared_turn_flags["a_trigger_source"]=top.instance_id
				if not gsm.effect_processor.can_use_ability(source,state,0): state.shared_turn_flags.erase("a_trigger_source")
		var active:=state.players[state.current_player_index].active_pokemon
		if active!=null and active!=active_before[state.current_player_index] and active.get_top_card().instance_id in previous:
			var effect:=gsm.effect_processor.get_ability_effect(active,0,state)
			if effect is Activated and effect.condition=="promote" and not gsm.effect_processor.is_ability_disabled(active,state): state.shared_turn_flags.a_trigger_source=active.get_top_card().instance_id
	return true

func apply_command(step: Array) -> bool:
	if step.size() not in [4,5] or int(step[1]) not in [0,1]: return false
	if step.size()==5 and not step[4] is Array: return false
	var side:=int(step[1])
	var p:=gsm.game_state.players[side]
	var index:=int(step[2])
	var spot:=int(step[3])
	if spot<0 or spot>p.bench.size(): return false
	var slot:=p.active_pokemon if spot==0 else p.bench[spot-1]
	var card: CardInstance=p.hand[index] if index>=0 and index<p.hand.size() else null
	if step[0] in ["lead","reserve","bench","evolve","attach","trainer","declare_trainer","declare_tool","declare_play_stadium"]:
		log_source=card
	if interaction!=null:
		log_source=interaction.card
		if step[0]=="cancel_effect":
			if index!=interaction.token or side!=interaction.chooser() or not interaction.can_cancel(): return false
			interaction=null
			return true
		if step[0]!="effect_choice" or index!=interaction.token: return false
		var serial_before:=scene_choice_serial
		if not interaction.choose(side,step[4] if step.size()==5 else []): return false
		if interaction.finished:
			if interaction.kind in ["bench_limit_cleanup","amulet_of_hope_knockout","b_jirachi_prize"] and serial_before==scene_choice_serial: pending_scene_choice.clear()
			interaction=null
		else: interaction.token=journal.size()+1
		return true
	if str(step[0]).begins_with("declare_"):
		if str(step[0])=="declare_discard_ability":
			card=p.discard_pile[index] if index>=0 and index<p.discard_pile.size() else null
		return declare(str(step[0]).trim_prefix("declare_"),side,card,slot,index)
	match step[0]:
		"first": return gsm.resolve_starting_player_choice(side,index!=0)
		"bonus": return gsm.resolve_mulligan_draw_count(side,index)
		"lead": return card!=null and gsm.setup_place_active_pokemon(side,card)
		"reserve": return card!=null and gsm.setup_place_bench_pokemon(side,card)
		"ready": return gsm.setup_complete(side)
		"bench": return card!=null and gsm.play_basic_to_bench(side,card)
		"attach": return card!=null and slot!=null and gsm.attach_energy(side,card,slot)
		"evolve": return card!=null and slot!=null and gsm.evolve_pokemon(side,card,slot)
		"trainer":
			if card==null or not can_train(side,card): return false
			var choices: Array = step[4] if step.size()==5 else []
			var context := trainer_context(side,card,slot,choices)
			return not context.has("invalid") and gsm.play_trainer(side,card,[context])
		"retreat":
			var selected: Array[CardInstance] = []
			for raw: Variant in (step[4] if step.size()==5 else []):
				if not raw is int or p.active_pokemon==null or raw<0 or raw>=p.active_pokemon.attached_energy.size(): return false
				var energy: CardInstance = p.active_pokemon.attached_energy[raw]
				if energy in selected: return false
				selected.append(energy)
			return gsm.retreat(side,selected,slot)
		"attack": return gsm.use_attack(side,index)
		"prize": return gsm.resolve_take_prize(side,index)
		"promote": return slot!=null and gsm.send_out_pokemon(side,slot)
		"end":
			if gsm.game_state.current_player_index!=side or gsm.game_state.phase!=GameState.GamePhase.MAIN: return false
			gsm.end_turn(side)
			return true
	return false

func setup_regression_fixture(spec: Dictionary) -> void:
	var basics: Array[CardData] = []
	var energy: CardData
	for entry: Dictionary in spec.cards:
		if not spec.legacy_deck.has(entry.set_code+"_"+entry.card_index): continue
		var card := CardData.from_dict(entry)
		if card.is_basic_pokemon():
			basics.append(card)
			gsm.effect_processor.register_pokemon_card(card)
		else:
			energy = card
	var state := gsm.game_state
	state.turn_number = 5
	state.current_player_index = 0
	state.first_player_index = 0
	state.phase = GameState.GamePhase.MAIN
	for side in 2:
		var p := PlayerState.new()
		p.player_index = side
		state.players.append(p)
		var lead := basics[side]
		var support := basics[1-side]
		p.active_pokemon = make_slot(lead,side)
		p.active_pokemon.attached_energy.append(CardInstance.create(energy,side))
		p.bench.append(make_slot(support,side))
		p.hand.append(CardInstance.create(lead,side))
		for i in 3: p.hand.append(CardInstance.create(energy,side))
		var prizes: Array[CardInstance] = []
		for cd: CardData in [energy,support,energy,energy]:
			prizes.append(CardInstance.create(cd,side))
		p.set_prizes(prizes)
		for i in 4: p.discard_card(CardInstance.create(energy,side))
		# Both decks use four copies per Pokémon name and unlimited basic energy.
		for cd: CardData in [support,lead,energy,lead,support]:
			p.deck.append(CardInstance.create(cd,side))
			p.deck.append(CardInstance.create(energy,side))
		while gsm.count_player_total_cards(side)<60:
			p.deck.append(CardInstance.create(energy,side))

func make_slot(cd: CardData, side: int) -> PokemonSlot:
	var slot := PokemonSlot.new()
	var card := CardInstance.create(cd,side)
	card.face_up = true
	slot.pokemon_stack.append(card)
	slot.turn_played = 2
	return slot

func record_action(action: GameAction) -> void:
	if action.action_type==GameAction.ActionType.POKEMON_CHECK:
		action.data.presentation_status=gsm.effect_processor.last_status_feedback.duplicate(true)
		action.data.presentation_coin_start=gsm.effect_processor.last_status_coin_start
	if action.action_type in [GameAction.ActionType.PLAY_TRAINER,GameAction.ActionType.PLAY_TOOL,GameAction.ActionType.PLAY_STADIUM] and not action.data.get("not_played",false) and log_source!=null:
		action.data.presentation_trainer=log_source.card_data.get_uid()
	if action.action_type==GameAction.ActionType.ATTACK:
		# Capture attack consequences before poison, burn and the next turn's checks.
		var counters: Dictionary={}
		for player: PlayerState in gsm.game_state.players:
			for slot: PokemonSlot in player.get_all_pokemon(): counters[slot.get_instance_id()]=slot.damage_counters
		action.data.presentation_counters=counters
		if "consumed" in gsm.coin_flipper: action.data.presentation_coin_end=gsm.coin_flipper.consumed.size()
	if action.action_type == GameAction.ActionType.MULLIGAN:
		redraws[action.player_index]+=1
	if action.action_type == GameAction.ActionType.DAMAGE_DEALT:
		last_damage = int(action.data.damage)
	# Keep the identity alongside visible narration. Replay rebuilds these links.
	var links: Dictionary={}
	var state:=gsm.game_state
	if state==null or state.players.size()<2: return
	for side in [action.player_index,1-action.player_index]:
		if side not in [0,1]: continue
		var p: PlayerState=state.players[side]
		var visible: Array=[]
		if state.stadium_card!=null: visible.append(state.stadium_card)
		for spot: PokemonSlot in p.get_all_pokemon():
			visible.append_array(spot.pokemon_stack)
			visible.append_array(spot.attached_energy)
			if spot.attached_tool: visible.append(spot.attached_tool)
		if not p.discard_pile.is_empty(): visible.append(p.discard_pile.back())
		for instance: CardInstance in visible:
			var title:=instance.get_name()
			if not links.has(title) and title in action.description: links[title]=instance.card_data.get_uid()
	if log_source!=null and log_source.get_name() in action.description:
		links[log_source.get_name()]=log_source.card_data.get_uid()
	if not links.is_empty(): action.data.card_links=links

func record_choice(kind: String,data: Dictionary) -> void:
	if kind not in ["bench_limit_cleanup","amulet_of_hope_knockout","b_jirachi_prize"]: return
	var steps: Array=data.get("steps",[])
	if steps.is_empty(): return
	var owner:=int(steps[0].get("chooser_player_index",data.get("player",0)))
	pending_scene_choice={"kind":kind,"steps":steps,"owner_player_index":owner,"effect_player_index":int(data.get("player",owner))}
	scene_choice_serial+=1

func dispose() -> void:
	interaction=null
	gsm.action_logged.disconnect(record_action)
	gsm.player_choice_required.disconnect(record_choice)
	gsm.prepare_for_disposal()

func can_bench(side: int,card: CardInstance) -> bool:
	if native != null: return native.allows(side,"bench",{"uid":card.card_data.get_uid()})
	return gsm.rule_validator.can_play_basic_to_bench(gsm.game_state,side,card,gsm.effect_processor)

func can_attach(side: int,card: CardInstance) -> bool:
	if native != null: return native.allows(side,"attach",{"uid":card.card_data.get_uid()})
	return gsm.rule_validator.can_attach_energy(gsm.game_state,side,card,gsm.effect_processor)

func can_attack(side: int, index: int) -> bool:
	if native != null: return native.allows(side,"attack",{"index":index})
	return gsm.can_use_attack(side,index)

func can_retreat(side: int) -> bool:
	if native != null: return native.allows(side,"retreat")
	return gsm.rule_validator.can_retreat(gsm.game_state,side,gsm.effect_processor)

func can_use_stadium(side: int) -> bool:
	if native != null: return native.allows(side,"use_stadium")
	return gsm.can_use_stadium_effect(side)

func slot_address(side: int, slot: PokemonSlot) -> Dictionary:
	var player := gsm.game_state.players[side]
	if slot == player.active_pokemon: return {"kind":"active"}
	return {"kind":"bench", "index":player.bench.find(slot)}

func empty_attack_reason(side: int,index: int) -> String:
	var state:=gsm.game_state
	var slot:=state.players[side].active_pokemon
	if slot==null or index<0 or index>=slot.get_card_data().attacks.size(): return ""
	var move: Dictionary=slot.get_card_data().attacks[index]
	if not str(move.get("damage","")).is_empty(): return ""
	var effects:=gsm.effect_processor.get_attack_effects_for_slot(slot,index)
	if effects.is_empty(): return ""
	var reason:=""
	for effect: BaseEffect in effects:
		if effect is ZoneEffect:
			# Deck contents are hidden. Only warn about public discard/field conditions.
			if (side==0 and effect.origin=="deck") or effect.can_execute(slot.get_top_card(),state): return ""
			reason="当前没有符合条件的回收或附着目标"
		elif effect is Effects.AttackHeal:
			var targets: Array=state.players[side].get_all_pokemon() if effect.scope=="all" else ([slot] if effect.scope=="self" else state.players[side].bench)
			for target: PokemonSlot in targets:
				if target.damage_counters>0: return ""
			reason="当前没有需要回复 HP 的目标"
		else: return ""
	return reason

# Each step is chosen anew from the current position; prizes are chosen face down.
func opponent_action(side:=1) -> Dictionary:
	if ai_versions[side]==2 and interaction!=null:
		var target_choice:=BattleAiV2.damage_target_action(interaction,side)
		if not target_choice.is_empty(): return target_choice
	if ai_versions[side]==2 and interaction==null and gsm.game_state.phase==GameState.GamePhase.MAIN \
			and gsm.game_state.current_player_index==side and gsm.get_pending_decision_snapshot().is_empty():
		var selected := BattleAiV2.new(self,side).choose()
		if not selected.is_empty(): return selected
	return opponent_action_v1(side)

func opponent_action_v1(side: int) -> Dictionary:
	var state := gsm.game_state
	var p := state.players[side]
	if interaction!=null:
		if interaction.chooser()!=side: return {}
		return {"kind":"effect_choice","token":interaction.token,"choices":ai_choices()}
	var pending := gsm.get_pending_decision_snapshot()
	if not pending.is_empty():
		if pending.owner_player_index != side: return {}
		if pending.kind == "take_prize":
			for i in p.get_prize_layout().size():
				if p.get_prize_at_slot(i): return {"kind":"prize","index":i}
		if pending.kind == "send_out":
			var best: PokemonSlot = pending.bench[0]
			for slot: PokemonSlot in pending.bench:
				if slot.attached_energy.size()>best.attached_energy.size(): best=slot
			return {"kind":"replace","slot":best}
		return {}
	if state.current_player_index != side or state.is_game_over(): return {}
	for i in p.discard_pile.size():
		if gsm.can_use_a_discard_ability(side,p.discard_pile[i]):
			return {"kind":"declare","action":"discard_ability","index":i}
	for card in p.hand:
		if gsm.can_use_hand_ability(side,card): return {"kind":"declare","action":"hand_ability","card":card}
		if card.is_basic_pokemon() and can_bench(side,card): return {"kind":"bench","card":card}
	for card: CardInstance in p.hand:
		for slot: PokemonSlot in field_targets(side, card):
			if card.card_data.stage in ["Stage 1", "Stage 2"]: return {"kind":"evolve", "card":card, "slot":slot}
	for source: PokemonSlot in p.get_all_pokemon():
		for i in source.get_card_data().abilities.size():
			if gsm.effect_processor.can_use_ability(source,state,i):
				var effect:=gsm.effect_processor.get_ability_effect(source,i,state)
				if effect is Activated and effect.delegate.has_method("ai_wants") and not effect.delegate.ai_wants(source.get_top_card(),state): continue
				return {"kind":"declare","action":"ability","slot":source,"index":i}
	for card: CardInstance in p.hand:
		if card.card_data.card_type=="Tool":
			var targets:=field_targets(side,card)
			if not targets.is_empty(): return {"kind":"declare","action":"tool","card":card}
		if card.card_data.card_type=="Stadium" and gsm.rule_validator.can_play_stadium(state,side,card,gsm.effect_processor):
			return {"kind":"declare","action":"play_stadium","card":card}
		if card.card_data.name in ["哈乌","莉莉艾","伤药","巢穴球","宝可梦交替"]: continue
		if can_train(side,card) and gsm.effect_processor.get_effect(card.card_data.effect_id).can_headless_execute(card,state):
			return {"kind":"declare","action":"trainer","card":card}
	if gsm.can_use_stadium_effect(side): return {"kind":"declare","action":"stadium"}
	for card: CardInstance in p.hand:
		if not can_train(side, card): continue
		match card.card_data.name:
			"哈乌", "莉莉艾":
				if p.deck.size() > 8: return {"kind":"trainer", "card":card}
			"伤药":
				var targets := field_targets(side, card)
				if not targets.is_empty(): return {"kind":"trainer", "card":card, "slot":targets[0]}
			"巢穴球":
				for candidate: CardInstance in p.deck:
					if candidate.is_basic_pokemon() and p.bench.size()<3:
						return {"kind":"trainer", "card":card, "choices":[p.deck.find(candidate)]}
			"宝可梦交替":
				if not slot_can_attack(p.active_pokemon) and not state.retreat_used_this_turn:
					for slot: PokemonSlot in p.bench:
						if slot_can_attack(slot): return {"kind":"trainer", "card":card, "slot":slot}
	var best_energy: Dictionary={}
	var priority := -1
	for target: PokemonSlot in p.get_all_pokemon():
		for card: CardInstance in p.hand:
			if not card.is_energy() or not can_attach(side,card): continue
			for move: Dictionary in target.get_card_data().attacks:
				if gsm.rule_validator.has_enough_energy(target,str(move.cost),gsm.effect_processor,state): continue
				target.attached_energy.append(card)
				var supplies:=gsm.effect_processor.get_energy_type(card,state)
				var ready:=gsm.rule_validator.has_enough_energy(target,str(move.cost),gsm.effect_processor,state)
				target.attached_energy.erase(card)
				var specific:=supplies=="ANY" or supplies in str(move.cost)
				if not specific and "C" not in str(move.cost): continue
				var score:=int(ready)*100+int(target==p.active_pokemon)*4+int(specific)*2
				if score>priority:
					priority=score
					best_energy={"kind":"energy","card":card,"slot":target}
	if not best_energy.is_empty(): return best_energy
	var best_attack := -1
	var best_damage := -1
	for i in p.active_pokemon.get_card_data().attacks.size():
		if gsm.can_use_attack(side,i) and empty_attack_reason(side,i).is_empty():
			var mill:=str(p.active_pokemon.get_card_data().attacks[i].get("name",""))=="愤怒驱逐GX"
			if mill and state.players[1-side].deck.size()>10: continue
			var damage := 100000 if mill else gsm.get_attack_preview_damage(side,i)-int(gsm.is_gx_attack(side,i))*20
			if damage>best_damage:
				best_attack=i
				best_damage=damage
	var granted:=gsm.effect_processor.get_granted_attacks(p.active_pokemon,state)
	var best_granted:=-1
	for i in granted.size():
		if not gsm.rule_validator.can_use_granted_attack(state,side,p.active_pokemon,granted[i],gsm.effect_processor): continue
		var score:=gsm.get_granted_preview_damage(side,granted[i])-int(granted[i].get("is_gx_attack",false))*20
		if score>best_damage: best_damage=score; best_granted=i
	if best_granted>=0: return {"kind":"granted_attack","index":best_granted}
	if best_attack>=0: return {"kind":"attack","index":best_attack}
	if gsm.rule_validator.can_retreat(state,side,gsm.effect_processor):
		var cost := gsm.effect_processor.get_effective_retreat_cost(p.active_pokemon,state)
		var choices: Array=[]
		var units:=0
		for i in p.active_pokemon.attached_energy.size():
			if units>=cost: break
			choices.append(i)
			units+=gsm.effect_processor.get_energy_colorless_count(p.active_pokemon.attached_energy[i],state)
		if units>=cost:
			for slot: PokemonSlot in p.bench:
				if slot_can_attack(slot): return {"kind":"retreat", "slot":slot, "choices":choices}
	return {"kind":"end"}

func apply_ai_action(side: int, action: Dictionary) -> bool:
	match str(action.get("kind","")):
		"declare":
			return act("declare_"+action.action,side,action.get("card",action.get("index",0)),action.get("slot"))
		"attack", "granted_attack":
			return act("declare_"+action.kind,side,action.index)
		"bench", "evolve":
			return act(action.kind,side,action.card,action.get("slot"))
		"trainer":
			return act("declare_trainer",side,action.card)
		"trainer_target":
			return act("trainer",side,action.card,action.slot)
		"energy":
			return act("attach",side,action.card,action.slot)
		"retreat":
			return act("retreat",side,0,action.slot,action.choices)
		"effect_choice":
			return act("effect_choice",side,action.token,null,action.choices)
		"prize":
			return act("prize",side,action.index)
		"replace":
			return act("promote",side,0,action.slot)
		"end":
			return act("end",side)
	return false

func field_targets(side: int, card: CardInstance) -> Array[PokemonSlot]:
	var result: Array[PokemonSlot] = []
	var p := gsm.game_state.players[side]
	if native != null:
		var kind := ""
		if card.is_energy(): kind="attach"
		elif card.card_data.stage in ["Stage 1", "Stage 2"]: kind="evolve"
		elif card.card_data.card_type=="Tool": kind="attach_tool"
		if not kind.is_empty():
			for slot: PokemonSlot in p.get_all_pokemon():
				if native.allows(side,kind,{"uid":card.card_data.get_uid(),"target":slot_address(side,slot)}):
					result.append(slot)
			return result
	var effect:=gsm.effect_processor.get_effect(card.card_data.effect_id)
	if effect is EffectEnergySwitch:
		if not can_train(side,card): return result
		for slot: PokemonSlot in p.get_all_pokemon():
			if slot.attached_energy.any(func(energy: CardInstance): return energy.card_data.card_type=="Basic Energy"):
				result.append(slot)
		return result
	if effect is EffectRareCandy:
		for step: Dictionary in effect.get_interaction_steps(card,gsm.game_state):
			for pair: Dictionary in step.get("items",[]):
				var target: PokemonSlot=pair.get("target_slot")
				if target!=null and target not in result: result.append(target)
		return result
	for slot: PokemonSlot in [p.active_pokemon] + p.bench:
		if slot == null: continue
		if card.card_data.stage in ["Stage 1", "Stage 2"]:
			if gsm.rule_validator.can_evolve(gsm.game_state,side,slot,card,gsm.effect_processor): result.append(slot)
		elif card.card_data.card_type=="Tool":
			if gsm.rule_validator.can_attach_tool(gsm.game_state,side,slot,gsm.effect_processor,card): result.append(slot)
		elif card.card_data.name == "伤药" and slot.damage_counters>0 and gsm.effect_processor.can_heal_pokemon(slot,gsm.game_state): result.append(slot)
		elif card.card_data.name == "宝可梦交替" and slot in p.bench: result.append(slot)
	return result

func can_train(side: int, card: CardInstance) -> bool:
	if card.card_data.card_type not in ["Item", "Supporter"]: return false
	var state := gsm.game_state
	if not gsm.get_pending_decision_snapshot().is_empty() or card not in state.players[side].hand: return false
	var allowed := gsm.rule_validator.can_play_item(state,side,card,gsm.effect_processor) if card.card_data.card_type=="Item" else gsm.rule_validator.can_play_supporter(state,side,card,gsm.effect_processor)
	var effect := gsm.effect_processor.get_effect(card.card_data.effect_id)
	return allowed and effect!=null and effect.can_execute(card,state)

func trainer_context(side: int, card: CardInstance, slot: PokemonSlot, choices: Array) -> Dictionary:
	match card.card_data.name:
		"伤药":
			return {"heal_target":[slot]} if slot in field_targets(side,card) else {"invalid":true}
		"宝可梦交替":
			return {"self_switch_target":[slot]} if slot in field_targets(side,card) else {"invalid":true}
		"巢穴球":
			var p := gsm.game_state.players[side]
			if choices.size()>1: return {"invalid":true}
			if choices.is_empty(): return {"basic_pokemon":[]}
			var index: Variant = choices[0]
			if not index is int or index<0 or index>=p.deck.size() or not p.deck[index].is_basic_pokemon(): return {"invalid":true}
			return {"basic_pokemon":[p.deck[index]]}
	return {}

func slot_can_attack(slot: PokemonSlot) -> bool:
	for move: Dictionary in slot.get_card_data().attacks:
		if str(move.damage).to_int()>0 and gsm.rule_validator.has_enough_energy(slot,str(move.cost),gsm.effect_processor,gsm.game_state): return true
	return false

func declare(kind: String,side: int,card: CardInstance,slot: PokemonSlot,index: int) -> bool:
	var state:=gsm.game_state
	if not gsm.get_pending_decision_snapshot().is_empty() or state.current_player_index!=side or state.phase!=GameState.GamePhase.MAIN: return false
	match kind:
		"hand_ability":
			if not gsm.can_use_hand_ability(side,card): return false
		"discard_ability":
			if card==null or card not in state.players[side].discard_pile: return false
		"trainer":
			if card==null or not can_train(side,card): return false
		"ability":
			if slot==null or not gsm.effect_processor.can_use_ability(slot,state,index): return false
			card=slot.get_top_card()
		"attack":
			slot=state.players[side].active_pokemon
			if slot==null or not gsm.can_use_attack(side,index): return false
			card=slot.get_top_card()
		"granted_attack":
			slot=state.players[side].active_pokemon
			if slot==null: return false
			card=slot.get_top_card()
		"play_stadium":
			if card==null or not gsm.rule_validator.can_play_stadium(state,side,card,gsm.effect_processor): return false
		"stadium":
			if not gsm.can_use_stadium_effect(side): return false
			card=state.stadium_card
		"tool":
			if card==null or card.card_data.card_type!="Tool" or card not in state.players[side].hand: return false
		_:
			return false
	log_source=card
	var session:=Interaction.new()
	if not session.begin(gsm,kind,side,card,slot,index): return false
	if not session.finished:
		interaction=session
		interaction.token=journal.size()+1
	return true

func automatic_energy_choice() -> Array:
	if interaction==null or interaction.chooser()!=0: return []
	var step:=interaction.current_step()
	if not step.get("remove_energy",false): return []
	var items: Array=step.get("items",[])
	if items.is_empty() or not items[0] is CardInstance: return []
	if not equivalent_basic_energy(items): return []
	var first: CardInstance=items[0]
	var source: PokemonSlot
	for p: PlayerState in gsm.game_state.players:
		for spot: PokemonSlot in p.get_all_pokemon():
			if first in spot.attached_energy: source=spot
	if source==null or not items.all(func(card: CardInstance): return card in source.attached_energy): return []
	var units:=gsm.effect_processor.get_energy_colorless_count(first,gsm.game_state)
	var minimum:=int(step.get("min_select",0))
	var maximum:=int(step.get("max_select",0))
	if step.has("energy_units_required") and units>0:
		var count:=mini(items.size(),ceili(float(step.energy_units_required)/units))
		if count>=minimum and count<=maximum: return range(count)
	if minimum==maximum and minimum>0 and minimum<=items.size(): return range(minimum)
	return []

func equivalent_basic_energy(items: Array) -> bool:
	if items.is_empty() or not items[0] is CardInstance: return false
	var first: CardInstance=items[0]
	var processor:=gsm.effect_processor
	var state:=gsm.game_state
	var types:=processor.get_energy_types(first,state)
	var units:=processor.get_energy_colorless_count(first,state)
	for card: Variant in items:
		if not card is CardInstance or card.card_data.card_type!="Basic Energy": return false
		if card.card_data.energy_provides!=first.card_data.energy_provides or processor.get_energy_types(card,state)!=types: return false
		if processor.get_energy_colorless_count(card,state)!=units: return false
	return true

func ai_choices() -> Array:
	var step:=interaction.current_step()
	if step.get("id")=="a_victory_choice":
		var heads:=0
		for value: bool in step.get("a_coin_results",[]):
			if value: heads+=1
		return [1 if heads*2<step.get("a_coin_results",[]).size() else 0]
	var mode: String=step.get("ui_mode","")
	if mode=="counter_distribution":
		var choices: Array=[]
		var remaining:=int(step.get("total_counters",step.get("max_select",1)))
		for i in step.get("target_items",[]).size():
			var amount:=mini(remaining,int(step.get("max_counters_by_target",{}).get(i,remaining)))
			if amount>0: choices.append([i,amount]); remaining-=amount
			if remaining<=0: break
		return choices
	if mode=="card_assignment":
		var pairs: Array=[]
		var counts: Dictionary={}
		var targets: Array=step.get("target_items",[])
		if targets.is_empty(): return pairs
		for i in mini(int(step.get("max_select",1)),step.get("source_items",[]).size()):
			var excluded: Array=step.get("exclude_target_indices_by_source",{}).get(i,[])
			for j in targets.size():
				if j not in excluded and (int(step.get("max_per_target",0))<=0 or int(counts.get(j,0))<int(step.max_per_target)):
					pairs.append([i,j])
					counts[j]=int(counts.get(j,0))+1
					break
		return pairs
	var items: Array=step.get("items",[])
	if str(step.get("visible_scope","")).ends_with("hidden"):
		return range(mini(maxi(0,int(step.get("max_select",1))),items.size()))
	if step.has("energy_units_required"):
		var result: Array=[]
		var units:=0
		for i in items.size():
			if units>=int(step.energy_units_required): break
			result.append(i)
			units+=gsm.effect_processor.get_energy_colorless_count(items[i],gsm.game_state)
		for i: int in result.duplicate():
			var value:=gsm.effect_processor.get_energy_colorless_count(items[i],gsm.game_state)
			if units-value>=int(step.energy_units_required): result.erase(i); units-=value
		return result
	if str(step.get("id",""))=="a_move_sources":
		var indices: Array=[]
		for i in items.size():
			for source: PokemonSlot in gsm.game_state.players[interaction.owner].bench:
				if items[i] in source.attached_energy: indices.append(i)
		for i in items.size():
			if i not in indices: indices.append(i)
		return indices.slice(0,mini(int(step.get("max_select",1)),indices.size()))
	var scored: Array=[]
	for i in items.size():
		var item: Variant=items[i]
		var score:=0
		var tie:=str(i)
		if item is CardInstance:
			score=20 if item.card_data.is_pokemon() else 10
			tie=item.card_data.get_uid()
			if "discard" in str(step.id): score=-score
		elif item is PokemonSlot:
			score=item.attached_energy.size()*10+item.get_remaining_hp()
			tie=item.get_pokemon_name()
		scored.append({"index":i,"score":score,"tie":tie})
	scored.sort_custom(func(a: Dictionary,b: Dictionary): return a.score>b.score if a.score!=b.score else a.tie<b.tie)
	var result: Array=[]
	var names: Dictionary={}
	for entry: Dictionary in scored:
		if result.size()>=maxi(0,int(step.get("max_select",1))): break
		var item: Variant=items[entry.index]
		if step.has("max_per_name") and item is CardInstance:
			var name: String=item.card_data.name
			if int(names.get(name,0))>=int(step.max_per_name): continue
			names[name]=int(names.get(name,0))+1
		if step.has("max_per_card_type") and item is CardInstance:
			var type_key: String="type:"+item.card_data.card_type
			if int(names.get(type_key,0))>=int(step.max_per_card_type): continue
			names[type_key]=int(names.get(type_key,0))+1
		result.append(entry.index)
	return result

func ensure_pending_interaction() -> void:
	if interaction!=null: return
	var state:=gsm.game_state
	if state.shared_turn_flags.has("a_end_turn_after_effect") and gsm.get_pending_decision_snapshot().is_empty():
		var ending: Dictionary=state.shared_turn_flags.a_end_turn_after_effect
		state.shared_turn_flags.erase("a_end_turn_after_effect")
		if ending.owner==state.current_player_index and ending.turn==state.turn_number:
			var extended:=false
			for source: PokemonSlot in state.players[state.current_player_index].get_all_pokemon():
				if gsm.effect_processor.is_ability_disabled(source,state): continue
				var effect:=gsm.effect_processor.get_effect(source.get_card_data().effect_id)
				if ending.get("name","")=="大吾的决断" and effect!=null and effect.has_method("preserves_steven_turn") and effect.preserves_steven_turn(source,state): extended=true
			if not extended: gsm.end_turn(int(ending.owner))
	if state.shared_turn_flags.has("a_trigger_source") and gsm.get_pending_decision_snapshot().is_empty():
		for source: PokemonSlot in state.players[state.current_player_index].get_all_pokemon():
			if source.get_top_card().instance_id==state.shared_turn_flags.a_trigger_source:
				declare("ability",state.current_player_index,source.get_top_card(),source,0)
				return
	var pending:=gsm.get_pending_decision_snapshot()
	if not pending_scene_choice.is_empty() and (pending.is_empty() or pending_scene_choice.kind=="b_jirachi_prize"): pending=pending_scene_choice
	if pending.is_empty() and state.shared_turn_flags.has("a_warp_energy"):
		pending={"kind":"warp_energy","owner_player_index":int(state.shared_turn_flags.a_warp_energy.owner)}
	if pending.is_empty() and state.shared_turn_flags.has("b_harmony"):
		pending={"kind":"b_harmony","owner_player_index":int(state.shared_turn_flags.b_harmony.owner)}
	if str(pending.get("kind","")) not in ["b_jirachi_prize","amulet_of_hope_knockout","b_harmony","exp_share_target","bench_limit_cleanup","tool_limit_cleanup","powerglass_end_turn","heavy_baton_target","warp_energy"]: return
	var session:=Interaction.new()
	if session.begin_pending(gsm,pending):
		interaction=session
		interaction.token=journal.size()+1
