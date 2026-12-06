extends RefCounted
## Fixed-budget Alpha-Beta over rule-engine positions visible to the acting seat.

const Effects = preload("res://AEffects.gd")
const MAX_NODES_PER_ACTION := 8
const MAX_PLIES := 4
const ROOT_WIDTH := 8
const WIDTH := 4
const WIN_VALUE := 100000.0
const WEIGHTS := {
	"prize": 115.0,
	"damage": 0.24,
	"ready": 13.0,
	"energy": 9.0,
	"field": 5.0,
	"bench_last": 24.0,
	"hand": 4.0,
	"deck": 0.35,
	"gx": 13.0,
}

var live: RefCounted
var root_side: int
var nodes := 0
var hidden := CardData.new()
var search_spec: Dictionary
var unseen_own_cards: Array[CardData] = []
var native_state_copy: RefCounted

func _init(match_game: RefCounted, side: int) -> void:
	live = match_game
	root_side = side
	hidden.name = "?"
	hidden.card_type = "Unknown"
	var state: GameState = live.gsm.game_state
	var visible: Dictionary = {}
	for player in state.players:
		for slot in player.get_all_pokemon():
			for card in slot.pokemon_stack + slot.attached_energy + slot.attached_tools:
				visible[card.card_data.get_uid()] = card.card_data.effect_id
		for card in player.discard_pile + player.lost_zone:
			visible[card.card_data.get_uid()] = card.card_data.effect_id
	for card in state.players[side].hand:
		visible[card.card_data.get_uid()] = card.card_data.effect_id
	if state.stadium_card != null:
		visible[state.stadium_card.card_data.get_uid()] = state.stadium_card.card_data.effect_id
	var deck: Dictionary = live.opponent_deck if side == 1 else live.chosen
	if deck.is_empty():
		deck = live.battle_spec.legacy_deck
	var remaining: Dictionary = deck.duplicate()
	for player in state.players:
		for slot in player.get_all_pokemon():
			for card in slot.pokemon_stack + slot.attached_energy + slot.attached_tools:
				subtract_seen(remaining, card)
		for card in player.discard_pile + player.lost_zone:
			subtract_seen(remaining, card)
	for card in state.players[side].hand:
		subtract_seen(remaining, card)
	subtract_seen(remaining, state.stadium_card)
	var catalog: Dictionary = {}
	for entry: Dictionary in live.battle_spec.cards:
		var uid: String = entry.set_code + "_" + entry.card_index
		if remaining.get(uid, 0) > 0:
			catalog[uid] = CardData.from_dict(entry)
			visible[uid] = entry.effect_id
	var unseen := state.players[side].deck.size() + state.players[side].prizes.size()
	if remaining.values().all(func(count: int) -> bool: return count >= 0):
		for uid in catalog:
			for _index in int(remaining[uid]):
				unseen_own_cards.append(catalog[uid])
	if unseen_own_cards.size() != unseen:
		unseen_own_cards.clear()
	else:
		var rng := RandomNumberGenerator.new()
		rng.seed = state.turn_number * 2 + side
		for index in range(unseen_own_cards.size() - 1, 0, -1):
			var swap := rng.randi_range(0, index)
			var card := unseen_own_cards[index]
			unseen_own_cards[index] = unseen_own_cards[swap]
			unseen_own_cards[swap] = card
	var recipes: Dictionary = {}
	for effect_id in visible.values():
		if live.battle_spec.a_effects.has(effect_id):
			recipes[effect_id] = live.battle_spec.a_effects[effect_id]
	var search_cards: Array[Dictionary] = []
	var search_pokemon: Array[CardData] = []
	for entry: Dictionary in live.battle_spec.cards:
		var uid: String = entry.set_code + "_" + entry.card_index
		if not visible.has(uid):
			continue
		search_cards.append(entry)
		if entry.card_type == "Pokemon":
			search_pokemon.append(catalog[uid] if catalog.has(uid) else CardData.from_dict(entry))
	search_spec = {"cards": search_cards, "prepared_pokemon": search_pokemon, "a_effects": recipes}

func subtract_seen(remaining: Dictionary, card: CardInstance) -> void:
	if card != null and card.owner_index == root_side:
		var uid := card.card_data.get_uid()
		remaining[uid] = int(remaining.get(uid, 0)) - 1

func choose(use_rust := true) -> Dictionary:
	var order_stamp := PokemonSlot._next_order_stamp
	var card_stamp := CardInstance._next_id
	if use_rust:
		prepare_native_state_copy()
	else:
		native_state_copy = null
	var root := fork(live)
	var actions := candidates(root, root_side).slice(0, ROOT_WIDTH)
	var best: Dictionary = {}
	if use_rust and ClassDB.class_exists("PtcgV21Planner"):
		var bridge: RefCounted = ClassDB.instantiate("PtcgV21Planner")
		var legal: Array = []
		var actuals: Array[Dictionary] = []
		for action in actions:
			var actual := rebind(root, live, root_side, action)
			if actual.get("action") == "trainer" and not live.can_train(root_side, actual.card):
				continue
			legal.append(action)
			actuals.append(actual)
		var selected: int = bridge.call("choose", self, root, legal)
		if selected >= 0:
			best = actuals[selected]
	else:
		best = choose_godot(root, actions)
	root.dispose()
	PokemonSlot._next_order_stamp = order_stamp
	CardInstance._next_id = card_stamp
	return best

func choose_godot(root: RefCounted, actions: Array[Dictionary]) -> Dictionary:
	var best: Dictionary = {}
	var best_value := -INF
	for action: Dictionary in actions:
		var actual := rebind(root, live, root_side, action)
		if actual.get("action") == "trainer" and not live.can_train(root_side, actual.card):
			continue
		nodes = 0
		var child := successor(root, root_side, action)
		if child == null:
			continue
		var value := search(child, MAX_PLIES - 1, best_value, INF)
		child.dispose()
		if value > best_value:
			best_value = value
			best = actual
	return best

func search_turn(position: RefCounted) -> int:
	var state: GameState = position.gsm.game_state
	if state.is_game_over():
		return 0
	if state.phase != GameState.GamePhase.MAIN or position.interaction != null \
			or not position.gsm.get_pending_decision_snapshot().is_empty():
		return 1
	return 2

func search_maximizing(position: RefCounted) -> bool:
	return position.gsm.game_state.current_player_index == root_side

func search_actions(position: RefCounted) -> Array:
	var actions: Array = []
	actions.assign(candidates(position, position.gsm.game_state.current_player_index))
	return actions

func search_successor(position: RefCounted, action: Dictionary) -> RefCounted:
	return successor(position, position.gsm.game_state.current_player_index, action)

func search(position: RefCounted, depth: int, alpha: float, beta: float) -> float:
	var state: GameState = position.gsm.game_state
	if state.is_game_over():
		return evaluate(position) * (1.0 + 0.001 * depth)
	if depth == 0 or nodes >= MAX_NODES_PER_ACTION or state.phase != GameState.GamePhase.MAIN \
			or position.interaction != null or not position.gsm.get_pending_decision_snapshot().is_empty():
		return evaluate(position)
	var side := state.current_player_index
	var maximizing := side == root_side
	var best := -INF if maximizing else INF
	for action: Dictionary in candidates(position, side).slice(0, WIDTH):
		if nodes >= MAX_NODES_PER_ACTION:
			break
		var child := successor(position, side, action)
		if child == null:
			continue
		var value := search(child, depth - 1, alpha, beta)
		child.dispose()
		if maximizing:
			best = maxf(best, value)
			alpha = maxf(alpha, best)
		else:
			best = minf(best, value)
			beta = minf(beta, best)
		if alpha >= beta:
			break
	return evaluate(position) if is_inf(best) else best

func successor(position: RefCounted, side: int, action: Dictionary) -> RefCounted:
	nodes += 1
	var child := fork(position)
	if not child.apply_ai_action(side, rebind(position, child, side, action)):
		child.dispose()
		return null
	# Resolve mandatory choices before searching either player's next free action.
	for _step in 12:
		var owner := -1
		if child.interaction != null:
			owner = child.interaction.chooser()
		else:
			var pending: Dictionary = child.gsm.get_pending_decision_snapshot()
			if pending.is_empty():
				break
			owner = int(pending.get("owner_player_index", -1))
		if owner not in [0, 1]:
			break
		var forced := damage_target_action(child.interaction, owner) if owner == root_side else {}
		if forced.is_empty():
			forced = child.opponent_action_v1(owner)
		if forced.is_empty() or not child.apply_ai_action(owner, forced):
			break
	return child

static func damage_target_action(interaction: RefCounted, side: int) -> Dictionary:
	if interaction == null or interaction.chooser() != side:
		return {}
	var step: Dictionary = interaction.current_step()
	if step.get("id") != "a_damage_targets":
		return {}
	var gsm: GameStateMachine = interaction.gsm
	var state := gsm.game_state
	var processor := gsm.effect_processor
	var attacker: PokemonSlot = interaction.slot
	var count := int(step.min_select)
	var ranked: Array[Dictionary] = []
	for effect: BaseEffect in interaction.effects:
		if not effect is Effects.TargetDamage or not effect.applies_to_attack_index(interaction.action_index):
			continue
		if effect.scope.ends_with("all"):
			continue
		for index in step.items.size():
			var target: PokemonSlot = step.items[index]
			var damage: int = effect.preview_damage(attacker, target, state)
			var hp := processor.get_effective_remaining_hp(target, state)
			var score := WEIGHTS.damage * mini(damage, hp)
			if hp > 0 and damage >= hp and not processor.has_attack_damage_survival_hook(target, state):
				score += WEIGHTS.prize * gsm._get_knockout_prize_count(target)
			if target.get_top_card().owner_index == side:
				score = -score
			ranked.append({"index": index, "score": score})
		break
	if ranked.size() < count or count <= 0:
		return {}
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a.score > b.score if a.score != b.score else a.index < b.index)
	var choices: Array = ranked.slice(0, count).map(func(entry: Dictionary) -> int: return entry.index)
	return {"kind": "effect_choice", "token": interaction.token, "choices": choices}

func candidates(position: RefCounted, side: int) -> Array[Dictionary]:
	var gsm: GameStateMachine = position.gsm
	var state := gsm.game_state
	var player := state.players[side]
	var actions: Array[Dictionary] = []
	if player.active_pokemon == null:
		return actions
	for index in player.active_pokemon.get_card_data().attacks.size():
		if gsm.can_use_attack(side, index) and position.empty_attack_reason(side, index).is_empty():
			actions.append({"kind": "attack", "index": index})
	var granted := gsm.effect_processor.get_granted_attacks(player.active_pokemon, state)
	for index in granted.size():
		if gsm.rule_validator.can_use_granted_attack(state, side, player.active_pokemon, granted[index], gsm.effect_processor):
			actions.append({"kind": "granted_attack", "index": index})

	# End is always searchable. Interleave action kinds so a hand with many
	# equivalent targets does not crowd out switching or direct attacks.
	var setup: Array[Dictionary] = []
	var energy: Array[Dictionary] = []
	var trainers: Array[Dictionary] = []
	var seen: Dictionary = {}
	for card in player.hand:
		var uid := card.card_data.get_uid()
		if seen.has(uid):
			continue
		seen[uid] = true
		if card.is_energy() and position.can_attach(side, card):
			for slot in player.get_all_pokemon():
				energy.append({"kind": "energy", "card": card, "slot": slot})
		elif card.is_basic_pokemon() and position.can_bench(side, card):
			setup.append({"kind": "bench", "card": card})
		elif card.card_data.stage in ["Stage 1", "Stage 2"]:
			for slot: PokemonSlot in position.field_targets(side, card):
				setup.append({"kind": "evolve", "card": card, "slot": slot})
		elif position.can_train(side, card):
			var effect := gsm.effect_processor.get_effect(card.card_data.effect_id)
			if effect.can_headless_execute(card, state):
				trainers.append({"kind": "declare", "action": "trainer", "card": card})
		elif card.card_data.card_type == "Tool" and not position.field_targets(side, card).is_empty():
			trainers.append({"kind": "declare", "action": "tool", "card": card})
		elif card.card_data.card_type == "Stadium" and gsm.rule_validator.can_play_stadium(state, side, card, gsm.effect_processor):
			trainers.append({"kind": "declare", "action": "play_stadium", "card": card})
		if gsm.can_use_hand_ability(side, card):
			setup.append({"kind": "declare", "action": "hand_ability", "card": card})
	for slot in player.get_all_pokemon():
		for index in slot.get_card_data().abilities.size():
			if gsm.effect_processor.can_use_ability(slot, state, index):
				setup.append({"kind": "declare", "action": "ability", "slot": slot, "index": index})
	for index in player.discard_pile.size():
		if gsm.can_use_a_discard_ability(side, player.discard_pile[index]):
			setup.append({"kind": "declare", "action": "discard_ability", "index": index})
	if gsm.can_use_stadium_effect(side):
		setup.append({"kind": "declare", "action": "stadium"})
	var switches: Array[Dictionary] = []
	if gsm.rule_validator.can_retreat(state, side, gsm.effect_processor):
		var active := player.active_pokemon
		var cost := gsm.effect_processor.get_effective_retreat_cost(active, state)
		var choices: Array = []
		var units := 0
		for index in active.attached_energy.size():
			if units >= cost:
				break
			choices.append(index)
			units += gsm.effect_processor.get_energy_colorless_count(active.attached_energy[index], state)
		if units >= cost:
			for slot in player.bench:
				switches.append({"kind": "retreat", "slot": slot, "choices": choices})
	# Use the same interaction service as the board for trainer choices. Expand
	# visible switch targets explicitly so each target competes with attacking.
	for trainer in trainers.duplicate():
		var effect := gsm.effect_processor.get_effect(trainer.card.card_data.effect_id)
		if effect is EffectSwitchPokemon and effect.target_player == "self":
			trainers.erase(trainer)
			for slot in player.bench:
				switches.append({"kind": "trainer_target", "card": trainer.card, "slot": slot})
	var legacy: Dictionary = position.opponent_action_v1(side)
	if legacy.get("kind") == "trainer":
		legacy = {"kind": "declare", "action": "trainer", "card": legacy.card}
	var groups := [actions, switches, energy, trainers, setup, [{"kind":"end"}]]
	var ordered: Array[Dictionary] = []
	if not legacy.is_empty():
		ordered.append(legacy)
	for index in 5:
		for group: Array in groups:
			if index < group.size() and group[index] not in ordered:
				ordered.append(group[index])
	return ordered

func evaluate(position: RefCounted) -> float:
	var state: GameState = position.gsm.game_state
	if state.is_game_over():
		if state.winner_index < 0:
			return 0.0
		return WIN_VALUE if state.winner_index == root_side else -WIN_VALUE
	return player_value(position, root_side) - player_value(position, 1 - root_side)

func player_value(position: RefCounted, side: int) -> float:
	var gsm: GameStateMachine = position.gsm
	var state := gsm.game_state
	var player := state.players[side]
	var value := -WEIGHTS.prize * player.prizes.size() + WEIGHTS.hand * player.hand.size()
	value += WEIGHTS.deck * min(12, player.deck.size())
	value -= WEIGHTS.gx * int(position.gsm.gx_used[side])
	# Leaving one opening lets later attackers and on-play abilities enter.
	if not player.bench.is_empty() and BenchLimitHelper.is_bench_full(state, player, gsm.effect_processor):
		value -= WEIGHTS.bench_last
	var usable := 0.0
	for slot in player.get_all_pokemon():
		var hp := gsm.effect_processor.get_effective_max_hp(slot, state)
		value += WEIGHTS.field + WEIGHTS.damage * max(0, hp - slot.damage_counters)
		value += WEIGHTS.energy * slot.attached_energy.size()
		var weight := 1.0 if slot == player.active_pokemon else 0.45
		for attack: Dictionary in slot.get_card_data().attacks:
			if attack.get("is_gx_attack", false) and position.gsm.gx_used[side]:
				continue
			if not gsm.rule_validator.has_enough_energy(slot, str(attack.cost), gsm.effect_processor, state):
				continue
			if slot.status_conditions.get("paralyzed", false) or slot.status_conditions.get("asleep", false):
				continue
			usable = maxf(usable, weight * WEIGHTS.ready * (1.0 + minf(160, str(attack.damage).to_float()) / 160.0))
	return value + usable

func rebind(source: RefCounted, target: RefCounted, side: int, action: Dictionary) -> Dictionary:
	var result := action.duplicate()
	var before: PlayerState = source.gsm.game_state.players[side]
	var after: PlayerState = target.gsm.game_state.players[side]
	if action.has("card"):
		result.card = after.hand[before.hand.find(action.card)]
	if action.has("slot"):
		result.slot = after.get_all_pokemon()[before.get_all_pokemon().find(action.slot)]
	return result

func prepare_native_state_copy() -> void:
	if native_state_copy != null or not ClassDB.class_exists("PtcgSearchState"):
		return
	var fields: Array[StringName] = []
	for property: Dictionary in live.gsm.game_state.get_property_list():
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.name not in ["players", "stadium_card", "shared_turn_flags"]:
			fields.append(property.name)
	native_state_copy = ClassDB.instantiate("PtcgSearchState")
	native_state_copy.call("configure", preload("res://scripts/data/CardInstance.gd"),
		preload("res://scripts/data/PokemonSlot.gd"), preload("res://scripts/data/PlayerState.gd"), fields, hidden, root_side)

func fork(source: RefCounted) -> RefCounted:
	var copy: RefCounted = source.get_script().new(search_spec, false, {}, {}, true)
	var old: GameState = source.gsm.game_state
	var state := GameState.new()
	var random_port: RefCounted = copy.gsm.random_event_port
	if native_state_copy == null:
		copy_state_godot(old, state, random_port, source == live)
	else:
		native_state_copy.call("copy_state", old, state, random_port, source == live, unseen_own_cards)
	state.shared_turn_flags["_draw_effect_processor"] = copy.gsm.effect_processor
	copy.gsm.game_state = state
	copy.gsm.gx_used = source.gsm.gx_used.duplicate()
	# Probe randomness uses its own seed derived from the public turn counter.
	copy.gsm.random_event_port.configure_seed(state.turn_number)
	return copy

func copy_state_godot(old: GameState, state: GameState, random_port: RefCounted, is_live: bool) -> void:
	var seen: Dictionary = {}
	var sample_own := is_live and not unseen_own_cards.is_empty()
	for side in 2:
		var original := old.players[side]
		var player := PlayerState.new()
		state.players.append(player)
		player.player_index = side
		player.random_event_port = random_port
		player.shuffle_count = original.shuffle_count
		player.active_pokemon = clone_slot(original.active_pokemon, seen)
		for slot in original.bench:
			player.bench.append(clone_slot(slot, seen))
		for card in original.hand:
			player.hand.append(clone_card(card, seen, side != root_side))
		var own_sample_index := 0
		for card in original.deck:
			var copy_card := clone_card(card, seen, is_live)
			if sample_own and side == root_side:
				copy_card.card_data = unseen_own_cards[own_sample_index]
				own_sample_index += 1
			player.deck.append(copy_card)
		for card: CardInstance in original.prize_layout:
			var copy_card := clone_card(card, seen, is_live)
			if sample_own and side == root_side and copy_card != null:
				copy_card.card_data = unseen_own_cards[own_sample_index]
				own_sample_index += 1
			player.prize_layout.append(copy_card)
		for card in original.prizes:
			player.prizes.append(clone_card(card, seen, is_live))
		for card in original.discard_pile:
			player.discard_pile.append(clone_card(card, seen))
		for card in original.lost_zone:
			player.lost_zone.append(clone_card(card, seen))
	state.stadium_card = clone_card(old.stadium_card, seen)
	for player in old.players:
		for slot in player.get_all_pokemon():
			seen[slot].effects = copy_value(slot.effects, seen)
	for property: Dictionary in old.get_property_list():
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.name not in ["players", "stadium_card", "shared_turn_flags"]:
			state.set(property.name, copy_value(old.get(property.name), seen))
	state.shared_turn_flags = copy_value(old.shared_turn_flags, seen)

func clone_card(card: CardInstance, seen: Dictionary, concealed := false) -> CardInstance:
	if card == null:
		return null
	if seen.has(card):
		return seen[card]
	var copy := CardInstance.new()
	copy.card_data = hidden if concealed else card.card_data
	copy.instance_id = card.instance_id
	copy.owner_index = card.owner_index
	copy.face_up = card.face_up and not concealed
	seen[card] = copy
	return copy

func clone_slot(slot: PokemonSlot, seen: Dictionary) -> PokemonSlot:
	if slot == null:
		return null
	var copy := PokemonSlot.new()
	seen[slot] = copy
	for card in slot.pokemon_stack:
		copy.pokemon_stack.append(clone_card(card, seen))
	for card in slot.attached_energy:
		copy.attached_energy.append(clone_card(card, seen))
	for card in slot.attached_tools:
		copy.attached_tools.append(clone_card(card, seen))
	copy.damage_counters = slot.damage_counters
	copy.status_conditions = slot.status_conditions.duplicate()
	copy.turn_played = slot.turn_played
	copy.turn_evolved = slot.turn_evolved
	copy.top_card_order = slot.top_card_order
	copy.active_order = slot.active_order
	return copy

func copy_value(value: Variant, seen: Dictionary) -> Variant:
	if value is Dictionary:
		var result := {}
		for key: Variant in value:
			if (key is String or key is StringName) and key == "_draw_effect_processor":
				continue
			result[copy_value(key, seen)] = copy_value(value[key], seen)
		return result
	if value is Array:
		var result: Array = value.duplicate()
		for index in result.size():
			result[index] = copy_value(result[index], seen)
		return result
	if value is CardInstance or value is PokemonSlot:
		return seen.get(value)
	return value
