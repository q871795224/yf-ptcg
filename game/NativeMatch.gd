extends RefCounted

const RULES_PATH := "res://native-battle-rules.json"

var session: RefCounted
var position: Dictionary
var staged_position: Dictionary
var error := ""
var legal_by_kind: Dictionary

func start(seed_value: int, decks: Array[Dictionary], journal: Array) -> bool:
	if not ClassDB.class_exists("PtcgBattle") or not FileAccess.file_exists(RULES_PATH):
		error = "Rust battle resources are missing"
		return false
	session = ClassDB.instantiate("PtcgBattle")
	var rules := FileAccess.get_file_as_string(RULES_PATH)
	var save := {"seed": seed_value, "deck": decks[0], "opponent": decks[1], "actions": journal}
	return request('{"kind":"restore_legacy","rules":%s,"save":%s}' % [rules, JSON.stringify(wire_integers(save))])

func advance(ordinal: int, step: Array) -> bool:
	return request(JSON.stringify({"kind": "act_legacy", "ordinal": ordinal, "step": wire_integers(step)}))

func prepare(ordinal: int, step: Array) -> bool:
	return request(JSON.stringify({"kind": "stage_legacy", "ordinal": ordinal, "step": wire_integers(step)}), true)

func resolve(accepted: bool) -> bool:
	var resolved := exchange(JSON.stringify({"kind": "resolve_legacy", "commit": accepted}), "resolved")
	if not resolved.is_empty() and accepted: install(staged_position)
	staged_position = {}
	return not resolved.is_empty()

# Godot decodes JSON deck quantities as floats. The Rust protocol uses integers.
func wire_integers(value: Variant) -> Variant:
	if value is float and value == floor(value):
		return int(value)
	if value is Array:
		return value.map(wire_integers)
	if value is Dictionary:
		var result := {}
		for key: Variant in value:
			result[key] = wire_integers(value[key])
		return result
	return value

func request(command: String, stage := false) -> bool:
	var reply := exchange(command, "ok")
	if reply.is_empty(): return false
	if stage: staged_position = reply.position
	else: install(reply.position)
	return true

func exchange(command: String, status: String) -> Dictionary:
	var reply: Variant = JSON.parse_string(session.call("command", command))
	if reply is not Dictionary or reply.get("status") != status:
		error = str(reply.get("message", "invalid Rust battle response")) if reply is Dictionary else "invalid Rust battle response"
		return {}
	error = ""
	return reply

func install(next: Dictionary) -> void:
	position = next
	legal_by_kind.clear()
	for action: Dictionary in position.legal_actions:
		if not legal_by_kind.has(action.kind): legal_by_kind[action.kind] = []
		legal_by_kind[action.kind].append(wire_integers(action))

func allows(side: int, kind: String, fields: Dictionary = {}) -> bool:
	if position.get("actor") != side: return false
	for action: Dictionary in legal_by_kind.get(kind, []):
		var matches := true
		for key: String in fields:
			if not action.has(key) or action[key] != fields[key]:
				matches = false
				break
		if matches: return true
	return false

func agrees_with(state: GameState, random_cursor: int, staged := false) -> bool:
	var current := staged_position if staged else position
	if int(current.turn) != state.turn_number or int(current.random_events) != random_cursor:
		return false
	var native_won: bool = current.phase.kind == "won"
	if native_won != state.is_game_over() or (native_won and int(current.phase.side) != state.winner_index):
		return false
	for side in 2:
		var player := state.players[side]
		var view: Dictionary = current.board[side]
		if int(view.hand_count) != player.hand.size() or int(view.deck_count) != player.deck.size() or int(view.prizes_remaining) != player.prizes.size():
			return false
		if view.discard != player.discard_pile.map(card_uid) or view.get("lost", []) != player.lost_zone.map(card_uid):
			return false
		if not slot_matches(view.active, player.active_pokemon) or view.bench.size() != player.bench.size():
			return false
		for index in player.bench.size():
			if not slot_matches(view.bench[index], player.bench[index]):
				return false
	return true

func slot_matches(view: Variant, slot: PokemonSlot) -> bool:
	if view == null or slot == null:
		return view == null and slot == null
	if view.uid != slot.get_card_data().get_uid() or int(view.damage) != slot.damage_counters:
		return false
	if view.energy != slot.attached_energy.map(card_uid) or view.get("underneath", []) != slot.pokemon_stack.slice(0, -1).map(card_uid):
		return false
	var tools: Array = slot.attached_tools.map(card_uid)
	if view.get("tool") != (null if tools.is_empty() else tools[0]) or view.get("extra_tools", []) != tools.slice(1):
		return false
	var conditions: Dictionary = view.get("conditions", {})
	for status in ["poisoned", "burned"]:
		if conditions.get(status, false) != slot.status_conditions.get(status, false):
			return false
	for status in ["asleep", "paralyzed", "confused"]:
		if (conditions.get("movement") == status) != slot.status_conditions.get(status, false):
			return false
	return true

func card_uid(card: CardInstance) -> String:
	return card.card_data.get_uid()
