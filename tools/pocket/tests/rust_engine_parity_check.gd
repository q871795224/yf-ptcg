extends "res://tests/standard_a_theme_check.gd"

const Catalog = preload("res://LaunchCatalog.gd")

func run() -> void:
	spec = Catalog.battle_spec()
	check(ClassDB.class_exists("PtcgReplayBridge"), "load Rust bridge")
	var bridge: Object = ClassDB.instantiate("PtcgReplayBridge")
	for name: String in ["switch-and-gx-knockout", "bench-gx-knockout", "gx-knockout-and-promote", "deck-out"]:
		var input := FileAccess.get_file_as_string("res://fixtures/" + name + ".json")
		var fixture: Dictionary = JSON.parse_string(input)
		var native: Dictionary = JSON.parse_string(bridge.call("replay_json", input))
		check(native.get("status") == "ok", "Rust accepts " + name)
		# JSON parsed integers arrive as floats in Godot. Normalize both sides.
		var godot: Dictionary = JSON.parse_string(JSON.stringify(replay_reference(fixture)))
		if JSON.stringify(native) != JSON.stringify(godot):
			print("RUST_PARITY_NATIVE ", JSON.stringify(native))
			print("RUST_PARITY_GODOT ", JSON.stringify(godot))
		check(JSON.stringify(native) == JSON.stringify(godot), "step-by-step parity for " + name)
	check_native_energy()
	check(DamageCalculator.damage_bridge != null, "actual damage calculator selects Rust")
	if failed:
		quit(1)
		return
	print("RUST_ENGINE_PARITY_PASS checks=", checked)
	quit(0)

func check_native_energy() -> void:
	var bridge: RefCounted = RuleValidator.attack_energy_bridge
	check(bridge != null, "actual attack validator selects native energy")
	var mixed: Array[PackedStringArray] = [
		PackedStringArray(["W", "G"]), PackedStringArray(["ANY"]), PackedStringArray(["C"]),
	]
	var amounts := PackedInt64Array([1, 1, 2])
	check(bridge.call("can_pay", "WGCC", mixed, amounts), "flexible, rainbow and double Colorless can pay WGCC")
	check(not bridge.call("can_pay", "WGG", mixed, amounts), "native energy cannot spend flexible energy twice")

func replay_reference(fixture: Dictionary) -> Dictionary:
	var game := Match.new(spec, true)
	game.gsm.register_a_effects(spec)
	var state := game.gsm.game_state
	var side := int(fixture.initial.acting_side)
	state.current_player_index = side
	var records := {}
	for entry: Dictionary in spec.cards:
		records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for i in 2:
		var player := state.players[i]
		var description: Dictionary = fixture.initial.players[i]
		player.active_pokemon = make_slot(game, records, description.active, i)
		player.bench.clear()
		for member: Dictionary in description.bench:
			player.bench.append(make_slot(game, records, member, i))
		player.hand.clear()
		for uid: String in description.hand:
			player.hand.append(CardInstance.create(records[uid], i))
		player.deck.clear()
		for uid: String in description.deck:
			player.deck.append(CardInstance.create(records[uid], i))
		player.discard_pile.clear()
		var pool: Array[CardInstance] = []
		for uid: String in description.prizes:
			pool.append(CardInstance.create(records[uid], i))
		player.set_prizes(pool)

	var opening_actions := legal_view(game, fixture.rules, side)
	var steps: Array = []
	for index in fixture.actions.size():
		var action: Dictionary = fixture.actions[index]
		var events: Array[Dictionary] = []
		var start := game.gsm.action_log.size()
		var own := state.players[side]
		var enemy := state.players[1 - side]
		var damaged: PokemonSlot
		match action.kind:
			"switch":
				var target := own.bench[int(action.bench)]
				check(game.act("trainer", side, find_hand(own, action.item), target), "switch is legal")
				events.append({"kind": "switched", "side": side, "pokemon": own.active_pokemon.get_card_data().get_uid()})
			"attach":
				var target := select_slot(own, action.target)
				check(game.act("attach", side, find_hand(own, action.uid), target), "attach is legal")
				events.append({"kind": "attached", "side": side, "uid": action.uid, "pokemon": target.get_card_data().get_uid()})
			"attack":
				damaged = select_slot(enemy, action.target)
				check(game.act("declare_attack", side, int(action.index)), "attack is legal")
				if game.interaction != null:
					var target_index: int = game.interaction.current_step().items.find(damaged)
					check(target_index >= 0 and game.act("effect_choice", side, game.interaction.token, null, [target_index]),
						"chosen damage target is legal")
			"take_prize":
				check(game.act("prize", side, int(action.slot)), "prize choice is legal")
			"promote":
				check(game.act("promote", 1 - side, 0, enemy.bench[int(action.bench)]), "replacement is legal")
				events.append({"kind": "promoted", "side": 1 - side, "pokemon": enemy.active_pokemon.get_card_data().get_uid()})
		for event: GameAction in game.gsm.action_log.slice(start):
			match event.action_type:
				GameAction.ActionType.DAMAGE_DEALT:
					events.append({"kind": "damage", "side": event.player_index,
						"pokemon": damaged.get_card_data().get_uid(), "amount": int(event.data.damage)})
				GameAction.ActionType.KNOCKOUT:
					events.append({"kind": "knockout", "side": event.player_index,
						"pokemon": damaged.get_card_data().get_uid(), "prizes": int(event.data.prize_count)})
				GameAction.ActionType.TAKE_PRIZE:
					events.append({"kind": "prize", "side": event.player_index, "remaining": own.prizes.size()})
				GameAction.ActionType.DRAW_CARD:
					events.append({"kind": "draw", "side": event.player_index, "count": int(event.data.count)})
				GameAction.ActionType.GAME_END:
					events.append({"kind": "won", "side": state.winner_index, "reason": win_reason(state)})
		var phase := phase_view(game, side)
		steps.append({"events": events, "phase": phase, "board": state.players.map(player_view),
			"legal_actions": legal_view(game, fixture.rules, side)})
	game.dispose()
	return {"status": "ok", "initial_legal_actions": opening_actions, "steps": steps}

func make_slot(game: Match, records: Dictionary, description: Dictionary, side: int) -> PokemonSlot:
	var target := game.make_slot(records[description.uid], side)
	target.damage_counters = int(description.damage)
	for uid: String in description.energy:
		target.attached_energy.append(CardInstance.create(records[uid], side))
	return target

func select_slot(player: PlayerState, description: Dictionary) -> PokemonSlot:
	if description.kind == "active":
		return player.active_pokemon
	return player.bench[int(description.index)]

func pokemon_view(slot: PokemonSlot) -> Variant:
	if slot == null:
		return null
	return {
		"uid": slot.get_card_data().get_uid(), "damage": slot.damage_counters,
		"energy": slot.attached_energy.map(func(card: CardInstance): return card.card_data.get_uid()),
	}

func player_view(player: PlayerState) -> Dictionary:
	var result := {
		"active": pokemon_view(player.active_pokemon), "bench": player.bench.map(pokemon_view),
		"hand_count": player.hand.size(), "deck_count": player.deck.size(), "prizes_remaining": player.prizes.size(),
		"discard": player.discard_pile.map(func(card: CardInstance): return card.card_data.get_uid()),
	}
	if not player.lost_zone.is_empty():
		result["lost"] = player.lost_zone.map(func(card: CardInstance): return card.card_data.get_uid())
	return result

func find_hand(player: PlayerState, uid: String) -> CardInstance:
	for card in player.hand:
		if card.card_data.get_uid() == uid:
			return card
	return null

func legal_view(game: Match, rules: Dictionary, side: int) -> Array[Dictionary]:
	var state := game.gsm.game_state
	var own := state.players[side]
	var enemy := state.players[1 - side]
	var actions: Array[Dictionary] = []
	match phase_view(game, side).kind:
		"main":
			var seen := {}
			for card in own.hand:
				var uid := card.card_data.get_uid()
				if seen.has(uid):
					continue
				seen[uid] = true
				if rules.basic_energy.has(uid) and game.can_attach(side, card):
					actions.append({"kind": "attach", "uid": uid, "target": {"kind": "active"}})
					for index in own.bench.size():
						actions.append({"kind": "attach", "uid": uid, "target": {"kind": "bench", "index": index}})
				if uid in rules.switch_items and game.can_train(side, card):
					for index in own.bench.size():
						actions.append({"kind": "switch", "item": uid, "bench": index})
			var supported: Array = rules.pokemon[own.active_pokemon.get_card_data().get_uid()].attacks
			for index in supported.size():
				if not game.gsm.can_use_attack(side, index):
					continue
				if supported[index].target == "active":
					actions.append({"kind": "attack", "index": index, "target": {"kind": "active"}})
					continue
				var effects := game.gsm.effect_processor.get_attack_effects_for_slot(own.active_pokemon, index)
				for effect: BaseEffect in effects:
					var move: Dictionary = own.active_pokemon.get_card_data().attacks[index]
					for step: Dictionary in effect.get_attack_interaction_steps(own.active_pokemon.get_top_card(), move, state):
						if step.id != "a_damage_targets":
							continue
						for target: PokemonSlot in step.items:
							var slot := {"kind": "active"} if target == enemy.active_pokemon else {
								"kind": "bench", "index": enemy.bench.find(target)}
							actions.append({"kind": "attack", "index": index, "target": slot})
		"take_prize":
			for i in own.get_prize_layout().size():
				if own.get_prize_at_slot(i) != null:
					actions.append({"kind": "take_prize", "slot": i})
		"promote":
			for index in enemy.bench.size():
				var candidate: PokemonSlot = enemy.bench[index]
				if candidate != null and not game.gsm.effect_processor.is_effectively_knocked_out(candidate, state):
					actions.append({"kind": "promote", "bench": index})
	return actions

func phase_view(game: Match, side: int) -> Dictionary:
	var state := game.gsm.game_state
	if state.is_game_over():
		return {"kind": "won", "side": state.winner_index, "reason": win_reason(state)}
	var pending := game.gsm.get_pending_decision_snapshot()
	match pending.get("kind", ""):
		"take_prize": return {"kind": "take_prize", "remaining": int(pending.count)}
		"send_out": return {"kind": "promote"}
	return {"kind": "main" if state.current_player_index == side else "turn_complete"}

func win_reason(state: GameState) -> String:
	match state.win_reason:
		"未知图腾的特性": return "unown"
		"拿完奖赏卡": return "prizes"
		"对手无宝可梦": return "no_pokemon"
	return state.win_reason
