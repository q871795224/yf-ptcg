extends "res://tests/rust_engine_parity_check.gd"

func run() -> void:
	spec = Catalog.battle_spec()
	var fixture: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/ordered-match.json"))
	check_ordered_match(fixture, true)
	check_seeded_openings(fixture)
	check_voltage_start(fixture.rules)
	check_legacy_hand_positions(fixture.rules)
	check_nest_ball_without_targets(fixture.rules)
	check_legacy_energy_switch_targets(fixture.rules)
	check_committed_attack_choices(fixture.rules)
	check_catalog_effects(fixture.rules)
	check_status_knockout(fixture.rules)
	check_discard_recovery(fixture.rules)
	check_zone_trainers(fixture.rules)
	check_ultra_ball(fixture.rules)
	check_fire_crystal(fixture.rules)
	check_look_top_items(fixture.rules)
	check_acro_bike(fixture.rules)
	check_pokenav(fixture.rules)
	check_coin_search_items(fixture.rules)
	check_dynamic_supporters(fixture.rules)
	check_energy_recycler(fixture.rules)
	check_rescue_stretcher(fixture.rules)
	check_tate_liza(fixture.rules)
	check_discard_draw_supporters(fixture.rules)
	check_tv_reporter(fixture.rules)
	check_mars(fixture.rules)
	check_switch_trainers(fixture.rules)
	check_water_switch(fixture.rules)
	check_energy_switch(fixture.rules)
	check_multi_switch(fixture.rules)
	check_rainbow_brush(fixture.rules)
	check_bewear_gx(fixture.rules)
	check_spell_tag(fixture.rules)
	check_remove_attachments(fixture.rules)
	check_counter_catcher(fixture.rules)
	check_coin_target_trainers(fixture.rules)
	check_custom_catcher(fixture.rules)
	check_healing_rules(fixture.rules)
	check_lana(fixture.rules)
	check_kahili(fixture.rules)
	check_zinnia(fixture.rules)
	check_beast_ring(fixture.rules)
	check_beast_ball(fixture.rules)
	check_rotom_dex(fixture.rules)
	check_duplicate_prize_order(fixture.rules)
	check_rare_candy(fixture.rules)
	check_zone_attacks(fixture.rules)
	check_basic_bench_search_attacks(fixture.rules)
	check_energy_zone_attacks(fixture.rules)
	check_cheek_energy_attack(fixture.rules)
	check_lucario_deck_rules(fixture.rules)
	check_formula_metrics(fixture.rules)
	check_equipment_and_damage(fixture.rules)
	check_extra_equipment(fixture.rules)
	check_memory(fixture.rules)
	check_raikou_gx(fixture.rules)
	check_stellar_wish(fixture.rules)
	check_energy_evolution(fixture.rules)
	check_energy_heal(fixture.rules)
	check_harmonics(fixture.rules)
	check_energy_bomb(fixture.rules)
	check_ingo_emmet(fixture.rules)
	check_call_retreat(fixture.rules)
	check_tapu_lele(fixture.rules)
	check_zone_abilities(fixture.rules)
	check_opponent_discard_bench_ability(fixture.rules)
	check_skiploom_replacement(fixture.rules)
	check_early_and_field_evolution(fixture.rules)
	check_mill_abilities(fixture.rules)
	check_zygarde_rules(fixture.rules)
	check_shared_passives(fixture.rules)
	check_low_hp_bonus_regression(fixture.rules)
	check_attack_switches(fixture.rules)
	check_counter_rules(fixture.rules)
	check_magic_counter_transfer(fixture.rules)
	check_hydreigon(fixture.rules)
	check_trainer_immunity(fixture.rules)
	check_victory_star(fixture.rules)
	check_legacy_victory_star(fixture.rules)
	check_jirachi_off_turn(fixture.rules)
	check_jirachi_prize_and_dream(fixture.rules)
	check_double_tools(fixture.rules)
	check_double_tool_cleanup(fixture.rules)
	check_double_tool_removal(fixture.rules)
	check_shedinja_active_promotion(fixture.rules)
	check_shedinja_life_vessel(fixture.rules)
	check_granted_attacks(fixture.rules)
	check_copied_attacks(fixture.rules)
	check_copied_supporters(fixture.rules)
	check_copied_supporter_effects(fixture.rules)
	check_legacy_copied_supporters(fixture.rules)
	check_legacy_delegated_attacks(fixture.rules)
	check_nested_copied_supporters(fixture.rules)
	check_copied_gladion(fixture.rules)
	check_copied_supporter_branches(fixture.rules)
	check_copied_supporter_boundaries(fixture.rules)
	check_copied_supporter_opponent_choice(fixture.rules)
	check_attack_costs(fixture.rules)
	check_attack_hands(fixture.rules)
	check_hand_trainers_and_abilities(fixture.rules)
	check_draw_abilities(fixture.rules)
	check_simple_attack_rules(fixture.rules)
	check_additional_attack_conditions(fixture.rules)
	check_switch_abilities(fixture.rules)
	check_paid_energy_abilities(fixture.rules)
	check_attack_gusts(fixture.rules)
	check_energy_transfers(fixture.rules)
	check_promote_energy_ability(fixture.rules)
	check_deck_arrangements(fixture.rules)
	check_passive_stadiums(fixture.rules)
	check_stadium_searches(fixture.rules)
	check_jamming_tower(fixture.rules)
	check_status_extensions(fixture.rules)
	check_immediate_attack_extensions(fixture.rules)
	check_deck_top_searches(fixture.rules)
	check_declaration_and_prize_rules(fixture.rules)
	check_knockout_energy_tools(fixture.rules)
	check_limited_deck_windows(fixture.rules)
	check_variable_target_damage(fixture.rules)
	check_additional_random_damage(fixture.rules)
	check_shared_healing(fixture.rules)
	check_freezing_gaze(fixture.rules)
	check_smoke_committed_choices(fixture.rules)
	check_peeking_red_card(fixture.rules)
	check_fossil_rules(fixture.rules)
	check_move_items(fixture.rules)
	check_zone_extensions(fixture.rules)
	check_two_sided_attack_switch(fixture.rules)
	check_attack_extensions_seven(fixture.rules)
	check_filtered_zone_cost(fixture.rules)
	check_froakie_retreat_regression(fixture.rules)
	check_multiple_damage_targets(fixture.rules)
	check_hoopa_distributed_damage(fixture.rules)
	check_spread_energy_payment(fixture.rules)
	check_target_damage_affinity(fixture.rules)
	check_opponent_retreat_aura(fixture.rules)
	check_energy_and_supporter_passives(fixture.rules)
	check_prism_star_zones(fixture.rules)
	check_prism_star_effects(fixture.rules)
	check_thunder_mountain(fixture.rules)
	check_heat_factory(fixture.rules)
	check_legacy_heat_factory(fixture.rules)
	check_black_market(fixture.rules)
	check_life_forest(fixture.rules)
	check_bonnie(fixture.rules)
	check_nanu(fixture.rules)
	check_legacy_nanu(fixture.rules)
	check_lusamine(fixture.rules)
	check_field_evolution_attack(fixture.rules)
	check_guzzlord_gx(fixture.rules)
	check_suicune_shuffle(fixture.rules)
	check_oricorio_energy_discard(fixture.rules)
	check_legacy_oricorio(fixture.rules)
	check_charm_ability(fixture.rules)
	check_optional_stadium_attack(fixture.rules)
	check_celesteela_prizes(fixture.rules)
	check_porygon_prize_peek(fixture.rules)
	check_legacy_porygon_peek(fixture.rules)
	check_kartana_prize(fixture.rules)
	check_gladion(fixture.rules)
	check_nihilego_prizes(fixture.rules)
	check_legacy_prize_effects(fixture.rules)
	check_cyrus(fixture.rules)
	check_legacy_cyrus(fixture.rules)
	check_chosen_defender_attack_lock(fixture.rules)
	check_delayed_extra_prizes(fixture.rules)
	check_extra_turn_attack(fixture.rules)
	check_roadblock(fixture.rules)
	check_targeted_item_cost(fixture.rules)
	check_swap_active_counters(fixture.rules)
	check_devolution(fixture.rules)
	check_gust_followup(fixture.rules)
	check_schooling(fixture.rules)
	check_attack_draw_to_hand(fixture.rules)
	check_attack_discard_draw(fixture.rules)
	check_sceptile_rainbow_reference(fixture.rules)
	check_sceptile_gx(fixture.rules)
	check_shady(fixture.rules)
	check_revival(fixture.rules)
	check_legacy_revival(fixture.rules)
	check_hand_abilities(fixture.rules)
	check_legacy_sceptile_transfer(fixture.rules)
	check_knockout_history(fixture.rules)
	check_field_motion(fixture.rules)
	check_plumeria_costs(fixture.rules)
	check_b_energy_transfers(fixture.rules)
	check_shared_attachment_effects(fixture.rules)
	check_coin_energy_discard(fixture.rules)
	check_defensive_and_checkup_passives(fixture.rules)
	check_additional_formula_conditions(fixture.rules)
	check_turn_rules(fixture.rules)
	check_additional_passives(fixture.rules)
	check_rotom_attack_cost(fixture.rules)
	check_special_energy_accounting(fixture.rules)
	check_rainbow_attachment_knockout(fixture.rules)
	check_warp_energy(fixture.rules)
	check_mixed_herbs_and_ilima(fixture.rules)
	check_moomoo_milk(fixture.rules)
	check_lost_and_unown(fixture.rules)
	check_sample_deck_games(fixture.rules)
	check_legacy_ai_games(fixture.rules)
	check_attack_effects(fixture.rules)
	check_attack_restrictions(fixture.rules)
	if not failed:
		print("RUST_BATTLE_LIFECYCLE_PASS actions=", fixture.actions.size(), " checks=", checked)
	quit(1 if failed else 0)

func check_ordered_match(fixture: Dictionary, terminal: bool) -> void:
	var config := fixture.duplicate()
	config.erase("actions")
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	check(native != null, "native battle class is available")
	var game := reference_opening(fixture.initial)
	var view := command(native, {"kind": "start", "config": config})
	var setup_side := 0
	compare_position(game, fixture.rules, view, setup_side)
	for action: Dictionary in fixture.actions:
		var side := int(view.actor)
		var state := game.gsm.game_state
		var player := state.players[side]
		var card := find_hand(player, action.get("uid", ""))
		var setup := state.turn_number == 0
		var ok := false
		match action.kind:
			"lead": ok = game.act("lead", side, card)
			"bench": ok = game.act("reserve" if setup else "bench", side, card)
			"ready":
				if setup_side == 0:
					setup_side = 1
					ok = true
				else:
					ok = game.act("ready", side)
			"attach": ok = game.act("attach", side, card, select_slot(player, action.target))
			"evolve": ok = game.act("evolve", side, card, select_slot(player, action.target))
			"draw_supporter": ok = game.act("trainer", side, card)
			"switch": ok = game.act("trainer", side, find_hand(player, action.item), player.bench[int(action.bench)])
			"rare_candy":
				ok = game.act("declare_trainer", side, find_hand(player, action.item))
				if ok and game.interaction != null:
					var choices: Array = game.interaction.current_step().items
					var evolution := find_hand(player, action.evolution)
					var target := select_slot(player, action.target)
					var index := choices.find_custom(func(pair: Dictionary) -> bool: return pair.card == evolution and pair.target_slot == target)
					ok = index >= 0 and game.act("effect_choice", side, game.interaction.token, null, [index])
			"play_trainer":
				if fixture.rules.trainers[action.uid].kind in ["search_basic_to_bench", "recover_discard"]:
					ok = game.act("declare_trainer", side, card)
				else:
					ok = game.act("trainer", side, card, select_slot(player, action.target) if action.target != null else null)
			"search_basic":
				var items: Array = game.interaction.current_step().items
				var selected := [] if action.index == null else [items.find(player.deck[int(action.index)])]
				ok = game.act("effect_choice", side, game.interaction.token, null, selected)
			"select_discard":
				var items: Array = game.interaction.current_step().items
				var selected: Array = action.indices.map(func(index: Variant) -> int: return items.find(player.discard_pile[int(index)]))
				ok = game.act("effect_choice", side, game.interaction.token, null, selected)
			"attach_tool":
				ok = game.act("declare_tool", side, card)
				if ok and game.interaction != null:
					var items: Array = game.interaction.current_step().items
					ok = game.act("effect_choice", side, game.interaction.token, null,
						[items.find(select_slot(player, action.target))])
			"play_stadium": ok = game.act("declare_play_stadium", side, card)
			"retreat":
				ok = game.act("retreat", side, 0, player.bench[int(action.bench)], wire_integers(action.energy))
			"attack":
				ok = game.act("declare_attack", side, int(action.index))
				if ok and game.interaction != null and game.interaction.current_step().id == "a_damage_targets":
					var choices: Array = game.interaction.current_step().items
					var target := select_slot(state.players[1 - side], action.target)
					ok = game.act("effect_choice", side, game.interaction.token, null, [choices.find(target)])
			"take_prize": ok = game.act("prize", side, int(action.slot))
			"promote": ok = game.act("promote", side, 0, player.bench[int(action.bench)])
			"end": ok = game.act("end", side)
		check(ok, "Godot accepts " + str(action))
		view = command(native, {"kind": "act", "side": side, "action": action})
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(),
			"random events after %s, Rust %s, Godot %s" % [action, view.random_events, game.gsm.random_event_port.event_cursor()])
		compare_position(game, fixture.rules, view, setup_side)
	if terminal:
		check(game.gsm.game_state.is_game_over(), "both engines reach a winner")
	game.dispose()

func check_catalog_effects(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var double := "CSM1DC_324"
	var decks := [
		["CSM1DC_028", "CSM1DC_001", "CSM1DC_237", "CSM1DC_285", double, "CSM1DC_247", fire],
		["CSM1DC_117", "CSM1DC_028", "CSM1DC_PSY", double, fire, fire, fire],
	]
	for deck: Array in decks:
		while deck.size() < 60:
			deck.append(fire)
	decks[0][14] = "CSM1DC_028"
	var active := {"kind": "active"}
	check_ordered_match({"schema": 2, "rules": rules, "initial": {"first_side": 0, "ordered_decks": decks}, "actions": [
		{"kind": "lead", "uid": "CSM1DC_028"},
		{"kind": "bench", "uid": "CSM1DC_001"},
		{"kind": "ready"},
		{"kind": "lead", "uid": "CSM1DC_117"},
		{"kind": "bench", "uid": "CSM1DC_028"},
		{"kind": "ready"},
		{"kind": "play_trainer", "uid": "CSM1DC_247", "target": null},
		{"kind": "search_basic", "index": 0},
		{"kind": "attach", "uid": double, "target": active},
		{"kind": "end"},
		{"kind": "attach", "uid": "CSM1DC_PSY", "target": active},
		{"kind": "attack", "index": 0, "target": active},
		{"kind": "play_trainer", "uid": "CSM1DC_237", "target": active},
		{"kind": "play_trainer", "uid": "CSM1DC_285", "target": null},
		{"kind": "attack", "index": 0, "target": active},
		{"kind": "attach", "uid": double, "target": active},
		{"kind": "attack", "index": 1, "target": active},
		{"kind": "retreat", "bench": 0, "energy": [0]},
	]}, false)
	print("RUST_CARD_EFFECTS_PASS")

func check_discard_recovery(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var decks := [["CSM1DC_028", "CSM1DC_001", "CSM1DC_230"], ["CSM1DC_004", "CSM1DC_313"]]
	for deck: Array in decks:
		while deck.size() < 60:
			deck.append(fire)
	check_ordered_match({"schema": 2, "rules": rules, "initial": {"first_side": 0, "ordered_decks": decks}, "actions": [
		{"kind": "lead", "uid": "CSM1DC_028"}, {"kind": "bench", "uid": "CSM1DC_001"}, {"kind": "ready"},
		{"kind": "lead", "uid": "CSM1DC_004"}, {"kind": "ready"},
		{"kind": "attach", "uid": fire, "target": {"kind": "active"}},
		{"kind": "retreat", "bench": 0, "energy": [0]},
		{"kind": "play_trainer", "uid": "CSM1DC_230", "target": null},
		{"kind": "select_discard", "indices": [0]},
		{"kind": "end"}, {"kind": "play_trainer", "uid": "CSM1DC_313", "target": null},
	]}, false)
	print("RUST_DISCARD_RECOVERY_PASS")

func check_status_knockout(rules: Dictionary) -> void:
	var grass := "CSM1DC_GRA"
	var decks := [["CSM1bC_015"], ["CSM1DC_004", "CSM1DC_028"]]
	for deck: Array in decks:
		while deck.size() < 60:
			deck.append(grass)
	var active := {"kind": "active"}
	var actions: Array[Dictionary] = [
		{"kind": "lead", "uid": "CSM1bC_015"}, {"kind": "ready"},
		{"kind": "lead", "uid": "CSM1DC_004"}, {"kind": "bench", "uid": "CSM1DC_028"}, {"kind": "ready"},
		{"kind": "attach", "uid": grass, "target": active}, {"kind": "end"}, {"kind": "end"},
		{"kind": "attack", "index": 0, "target": active},
	]
	for _turn in 5:
		actions.append({"kind": "end"})
	actions.append({"kind": "take_prize", "slot": 0})
	actions.append({"kind": "promote", "bench": 0})
	check_ordered_match({"schema": 2, "rules": rules, "initial": {"first_side": 0, "ordered_decks": decks},
		"actions": actions}, false)
	print("RUST_STATUS_KNOCKOUT_PASS")

func check_equipment_and_damage(rules: Dictionary) -> void:
	var double := "CSM1DC_324"
	var psychic := "CSM1DC_PSY"
	var band := "CSM1DC_269"
	var mountain := "CSM1DC_323"
	var sea := "CSM1DC_316"
	var decks := [["CSM1DC_100", band, mountain, psychic], ["CSM1cC_100", sea, double]]
	for deck: Array in decks:
		while deck.size() < 60:
			deck.append(psychic)
	var active := {"kind": "active"}
	check_ordered_match({"schema": 2, "rules": rules, "initial": {"first_side": 0, "ordered_decks": decks}, "actions": [
		{"kind": "lead", "uid": "CSM1DC_100"}, {"kind": "ready"},
		{"kind": "lead", "uid": "CSM1cC_100"}, {"kind": "ready"},
		{"kind": "play_stadium", "uid": mountain},
		{"kind": "attach_tool", "uid": band, "target": active},
		{"kind": "attach", "uid": psychic, "target": active},
		{"kind": "end"},
		{"kind": "play_stadium", "uid": sea},
		{"kind": "attach", "uid": double, "target": active},
		{"kind": "attack", "index": 0, "target": active},
		{"kind": "attack", "index": 0, "target": active},
	]}, false)
	print("RUST_EQUIPMENT_AND_DAMAGE_PASS")

func check_extra_equipment(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var psychic := "CSM1DC_PSY"
	var double := "CSM1DC_324"
	var gain := "CSM1DC_267"
	var pouch := "CSM1DC_271"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[2, 1, false, true], [1, 1, false, false], [1, 2, false, false], [2, 1, true, false]]:
		var players := [
			{"active": {"uid": "CSM1DC_001", "damage": 0, "energy": [grass]}, "bench": [],
				"hand": [gain], "deck": [fire, fire], "prizes": [fire, fire].slice(0, test[0]), "discard": []},
			{"active": {"uid": "CSM1aC_100" if test[2] else "CSM1DC_028", "damage": 0, "energy": []},
				"bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire].slice(0, test[1]), "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		check(game.act("declare_tool", 0, find_hand(own, gain)), "Godot declares Counter Gain")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot attaches Counter Gain")
		view = native_act(native, 0, {"kind": "attach_tool", "uid": gain, "target": {"kind": "active"}})
		check(game.gsm.can_use_attack(0, 0) == test[3], "Counter Gain only reduces Colorless cost while behind")
		compare_position(game, rules, view, 0)
		game.dispose()

	for use_pouch: bool in [false, true]:
		var players := [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": [double]},
				"bench": [{"uid": "CSM1DC_001", "damage": 0, "energy": []}],
				"hand": [pouch] if use_pouch else [], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		if use_pouch:
			check(game.act("declare_tool", 0, find_hand(own, pouch)), "Godot declares Dash Pouch")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot attaches Dash Pouch")
			view = native_act(native, 0, {"kind": "attach_tool", "uid": pouch, "target": {"kind": "active"}})
		check(game.act("retreat", 0, 0, own.bench[0], [0]), "Godot retreats with special Energy")
		view = native_act(native, 0, {"kind": "retreat", "bench": 0, "energy": [0]})
		check((find_hand(own, double) != null) == use_pouch, "Dash Pouch returns the paid Energy to hand")
		var attach := {"kind": "attach", "uid": double, "target": {"kind": "active"}}
		check(view.legal_actions.has(attach) == use_pouch, "returned Energy is available for attachment")
		compare_position(game, rules, view, 0)
		game.dispose()

	var charm_tests := [
		["CSM1bC_043", [grass], "CSM1DC_194", "CSM1cC_133", 0],
		["CSM1bC_043", [grass], "CSM1DC_028", "CSM1cC_133", 30],
		["CSM1DC_001", [grass, fire], "CSM1DC_194", "CSM1cC_133", 30],
		["CSM1aC_031", [psychic], "CSM1DC_194", "CSM1cC_133", 30],
		["CSM1aC_031", [psychic], "CSM1DC_194", "CSM1cC_134", 0],
		["CSM1cC_099", [fire], "CSM1DC_194", "CSM1cC_135", 40],
	]
	for test: Array in charm_tests:
		var players := [
			{"active": {"uid": test[0], "damage": 0, "energy": test[1]}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": test[2], "damage": 0, "energy": []}, "bench": [],
				"hand": [test[3]], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 1, "first_side": 0, "turn": 4, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var defender := game.gsm.game_state.players[1]
		check(game.act("declare_tool", 1, find_hand(defender, test[3])), "Godot declares Fairy Charm")
		check(game.act("effect_choice", 1, game.interaction.token, null, [0]), "Godot attaches Fairy Charm")
		view = native_act(native, 1, {"kind": "attach_tool", "uid": test[3], "target": {"kind": "active"}})
		check(game.act("end", 1), "defender ends before the Fairy Charm attack")
		view = native_act(native, 1, {"kind": "end"})
		check(game.act("declare_attack", 0, 0), "Godot attacks the Fairy Charm")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(defender.active_pokemon.damage_counters == test[4], "Fairy Charm matches Pokémon type, GX and effect bypass")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_EXTRA_EQUIPMENT_PASS")

func check_attack_effects(rules: Dictionary) -> void:
	var double := "CSM1DC_324"
	var fighting := "CSM1DC_FIG"
	var fire := "CSM1DC_FIR"
	var latios := "CSM1DC_105"
	var active := {"kind": "active"}
	var decks := [[latios, double], ["CSM1DC_028", "CSM1DC_001"]]
	for deck: Array in decks:
		while deck.size() < 60:
			deck.append(fire)
	check_ordered_match({"schema": 2, "rules": rules, "initial": {"first_side": 0, "ordered_decks": decks}, "actions": [
		{"kind": "lead", "uid": latios}, {"kind": "ready"},
		{"kind": "lead", "uid": "CSM1DC_028"}, {"kind": "bench", "uid": "CSM1DC_001"}, {"kind": "ready"},
		{"kind": "attach", "uid": double, "target": active},
		{"kind": "end"}, {"kind": "end"},
		{"kind": "attack", "index": 0, "target": {"kind": "bench", "index": 0}},
	]}, false)
	decks = [["CSM1DC_137", fighting], ["CSM1DC_028", fire]]
	for deck: Array in decks:
		while deck.size() < 60:
			deck.append(fire)
	check_ordered_match({"schema": 2, "rules": rules, "initial": {"first_side": 0, "ordered_decks": decks}, "actions": [
		{"kind": "lead", "uid": "CSM1DC_137"}, {"kind": "ready"},
		{"kind": "lead", "uid": "CSM1DC_028"}, {"kind": "ready"},
		{"kind": "attach", "uid": fighting, "target": active}, {"kind": "end"},
		{"kind": "attach", "uid": fire, "target": active}, {"kind": "end"},
		{"kind": "attack", "index": 0, "target": active},
		{"kind": "attack", "index": 0, "target": active},
		{"kind": "end"},
	]}, false)
	print("RUST_ATTACK_EFFECTS_PASS")

func native_act(native: RefCounted, side: int, action: Dictionary) -> Dictionary:
	return command(native, {"kind": "act", "side": side, "action": action})

func check_ultra_ball(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var ball := "CSM1DC_249"
	var lead := "CSM1DC_028"
	var decks := [[lead, ball, ball, fire], ["CSM1DC_001"]]
	for deck: Array in decks:
		while deck.size() < 60:
			deck.append(fire)
	decks[0][20] = "CSM1DC_004"
	var initial := {"first_side": 0, "ordered_decks": decks}
	var game := reference_opening(initial)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
	var own := game.gsm.game_state.players[0]
	var enemy := game.gsm.game_state.players[1]
	check(game.act("lead", 0, find_hand(own, lead)), "Godot places Ultra Ball's lead")
	view = native_act(native, 0, {"kind": "lead", "uid": lead})
	view = native_act(native, 0, {"kind": "ready"})
	check(game.act("lead", 1, find_hand(enemy, "CSM1DC_001")), "Godot places Ultra Ball's opponent")
	view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_001"})
	check(game.act("ready", 1), "Godot starts Ultra Ball's fixture")
	view = native_act(native, 1, {"kind": "ready"})
	var source := find_hand(own, ball)
	for attempt in 2:
		check(game.act("declare_trainer", 0, source), "Godot declares Ultra Ball")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": ball, "target": null})
		var step: Dictionary = game.interaction.current_step()
		var items: Array = step.items
		var eligible: Array = items.map(func(card: CardInstance) -> int: return own.hand.find(card))
		check(step.id == "discard_cards" and normalized(view.zone.eligible) == normalized(eligible),
			"Ultra Ball excludes its own card but may discard another copy")
		if attempt == 0:
			check(game.act("cancel_effect", 0, game.interaction.token), "Godot can cancel before choosing the cost")
			view = native_act(native, 0, {"kind": "cancel_zone"})
			compare_position(game, rules, view, 0)
			continue
		check(game.act("effect_choice", 0, game.interaction.token, null, [0, 1]), "Godot chooses the discard cost")
		view = native_act(native, 0, {"kind": "select_zone", "index": eligible[0]})
		view = native_act(native, 0, {"kind": "select_zone", "index": eligible[1]})
		view = native_act(native, 0, {"kind": "confirm_zone"})
		step = game.interaction.current_step()
		items = step.items
		eligible = items.map(func(card: CardInstance) -> int: return own.deck.find(card))
		check(step.id == "search_pokemon" and normalized(view.zone.eligible) == normalized(eligible),
			"Ultra Ball finds the same Pokémon in the deck")
		check(not game.interaction.can_cancel() and not {"kind": "cancel_zone"} in view.legal_actions,
			"neither engine cancels after the private deck is revealed")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects a Pokémon")
		view = native_act(native, 0, {"kind": "select_zone", "index": eligible[0]})
		view = native_act(native, 0, {"kind": "confirm_zone"})
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Ultra Ball shuffles once")
	game.dispose()
	print("RUST_ULTRA_BALL_PASS")

func check_dynamic_supporters(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var active := {"kind": "active"}
	for supporter: String in ["CSM1DC_296", "CSM1DC_311", "CSM1DC_280"]:
		var decks := [["CSM1DC_028", supporter, fire], ["CSM1DC_028", "CSM1DC_001"]]
		for deck: Array in decks:
			while deck.size() < 60:
				deck.append(fire)
		var actions: Array[Dictionary] = [
			{"kind": "lead", "uid": "CSM1DC_028"}, {"kind": "ready"},
			{"kind": "lead", "uid": "CSM1DC_028"}, {"kind": "bench", "uid": "CSM1DC_001"}, {"kind": "ready"},
			{"kind": "attach", "uid": fire, "target": active},
			{"kind": "end"}, {"kind": "end"},
			{"kind": "play_trainer", "uid": supporter, "target": null},
		]
		if supporter == "CSM1DC_280":
			actions.append({"kind": "attack", "index": 0, "target": active})
			actions.append({"kind": "end"})
			actions.append({"kind": "attack", "index": 0, "target": active})
		check_ordered_match({"schema": 2, "rules": rules,
			"initial": {"first_side": 0, "ordered_decks": decks}, "actions": actions}, false)
	print("RUST_DYNAMIC_SUPPORTERS_PASS")

func check_look_top_items(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var item := "CSM1DC_228"
	for hit in [true, false]:
		var own_deck := ["CSM1DC_028", item]
		while own_deck.size() < 60: own_deck.append(fire)
		var non_energy := ["CSM1DC_001", "CSM1DC_004", "CSM1DC_043", "CSM1DC_001", "CSM1DC_004", "CSM1DC_043", "CSM1DC_001"]
		for index in non_energy.size(): own_deck[14 + index] = non_energy[index]
		if hit: own_deck[17] = fire
		var enemy_deck := ["CSM1DC_028"]
		while enemy_deck.size() < 60: enemy_deck.append(fire)
		var initial := {"first_side": 0, "ordered_decks": [own_deck, enemy_deck]}
		var game := reference_opening(initial)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var state := game.gsm.game_state
		var own := state.players[0]
		var enemy := state.players[1]
		check(game.act("lead", 0, find_hand(own, "CSM1DC_028")), "Godot places the lookup Pokémon")
		view = native_act(native, 0, {"kind": "lead", "uid": "CSM1DC_028"})
		view = native_act(native, 0, {"kind": "ready"})
		check(game.act("lead", 1, find_hand(enemy, "CSM1DC_028")), "Godot places the lookup opponent")
		view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_028"})
		check(game.act("ready", 1), "Godot starts the lookup fixture")
		view = native_act(native, 1, {"kind": "ready"})
		check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot declares Energy movement")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": item, "target": null})
		var step: Dictionary = game.interaction.current_step()
		var items: Array = step.items
		var eligible: Array = items.map(func(card: CardInstance) -> int: return own.deck.find(card))
		var visible: Array = step.card_items.map(func(card: CardInstance) -> String: return card.card_data.get_uid())
		check(step.id == "look_top_cards" and normalized(view.zone.cards) == normalized(visible)
			and normalized(view.zone.eligible) == normalized(eligible), "both expose and filter only the top seven cards")
		check(int(view.zone.min) == (1 if hit else 0), "a matching Energy must be chosen")
		if hit:
			view = native_act(native, 0, {"kind": "select_zone", "index": eligible[0]})
		check(game.act("effect_choice", 0, game.interaction.token, null, [0] if hit else []), "Godot resolves the lookup")
		view = native_act(native, 0, {"kind": "confirm_zone"})
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "lookup shuffles the remaining deck")
		game.dispose()
	print("RUST_LOOK_TOP_ITEMS_PASS")

func check_acro_bike(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var grass := "CSM1DC_GRA"
	var item := "CSM1DC_242"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[[fire, water, grass], 0], [[fire, water, grass], 1], [[fire], 0], [[], -1]]:
		var players := [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [],
				"hand": [item], "deck": test[0], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_001", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		check(game.can_train(0, find_hand(own, item)) == (test[1] >= 0), "Acro Bike requires at least one deck card")
		compare_position(game, rules, view, 0)
		if test[1] >= 0:
			check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot declares Acro Bike")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": item, "target": null})
			var step: Dictionary = game.interaction.current_step()
			var top: Array = step.items.map(func(card: CardInstance) -> String: return card.card_data.get_uid())
			check(step.id == "a_arrange_keep" and normalized(view.zone.cards) == normalized(top)
				and int(view.zone.min) == 1 and int(view.zone.max) == 1, "both reveal only the top two cards and require one")
			var selected: int = test[1]
			view = native_act(native, 0, {"kind": "select_zone", "index": selected})
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var restored: RefCounted = ClassDB.instantiate("PtcgBattle")
			var restored_view := command(restored, {"kind": "restore", "checkpoint": saved.checkpoint})
			check(normalized(restored_view) == normalized(view), "Acro Bike selection survives checkpoint restore")
			check(game.act("effect_choice", 0, game.interaction.token, null, [selected]), "Godot keeps the chosen card")
			view = native_act(native, 0, {"kind": "confirm_zone"})
			restored_view = native_act(restored, 0, {"kind": "confirm_zone"})
			check(normalized(restored_view) == normalized(view), "restored Acro Bike resolves identically")
			check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Acro Bike does not shuffle")
			compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ACRO_BIKE_PASS")

func check_fire_crystal(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var item := "CSM1DC_251"
	var decks := [["CSM1DC_028", item, fire, water], ["CSM1DC_001"]]
	for deck: Array in decks:
		while deck.size() < 60: deck.append(water)
	decks[0][20] = fire
	decks[0][21] = fire
	var initial := {"first_side": 0, "ordered_decks": decks}
	var game := reference_opening(initial)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
	var state := game.gsm.game_state
	var own := state.players[0]
	var enemy := state.players[1]
	check(game.act("lead", 0, find_hand(own, "CSM1DC_028")), "Godot places Fire Crystal's lead")
	view = native_act(native, 0, {"kind": "lead", "uid": "CSM1DC_028"})
	view = native_act(native, 0, {"kind": "ready"})
	check(game.act("lead", 1, find_hand(enemy, "CSM1DC_001")), "Godot places the opponent")
	view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_001"})
	check(game.act("ready", 1), "Godot starts Fire Crystal's fixture")
	view = native_act(native, 1, {"kind": "ready"})
	check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot declares Fire Crystal")
	view = native_act(native, 0, {"kind": "play_trainer", "uid": item, "target": null})
	var step: Dictionary = game.interaction.current_step()
	var cards: Array = step.items
	var eligible: Array = cards.map(func(card: CardInstance) -> int: return own.hand.find(card))
	check(step.id == "a_discard_cost" and normalized(view.zone.eligible) == normalized(eligible), "both offer the same discard cost")
	check(game.act("effect_choice", 0, game.interaction.token, null, [0, 1]), "Godot chooses Fire Crystal's cost")
	view = native_act(native, 0, {"kind": "select_zone", "index": eligible[0]})
	view = native_act(native, 0, {"kind": "select_zone", "index": eligible[1]})
	view = native_act(native, 0, {"kind": "confirm_zone"})
	step = game.interaction.current_step()
	cards = step.items
	eligible = cards.map(func(card: CardInstance) -> int: return own.deck.find(card))
	check(step.id == "a_zone_cards" and normalized(view.zone.eligible) == normalized(eligible), "both search only Fire Energy")
	check(game.act("effect_choice", 0, game.interaction.token, null, [0, 1]), "Godot selects two Fire Energy")
	view = native_act(native, 0, {"kind": "select_zone", "index": eligible[0]})
	view = native_act(native, 0, {"kind": "select_zone", "index": eligible[1]})
	view = native_act(native, 0, {"kind": "confirm_zone"})
	compare_position(game, rules, view, 0)
	check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Fire Crystal shuffles once")
	game.dispose()
	print("RUST_FIRE_CRYSTAL_PASS")

func check_coin_search_items(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var succeeded := 0
	var failed_flips := 0
	for sample: Array in [["CSM1DC_235", "CSM1DC_237"], ["CSM1DC_243", "CSM1DC_029"], ["CSM1DC_261", "CSM1DC_029"]]:
		for seed_value in [0, 1, 2, 3]:
			var item: String = sample[0]
			var decks := [["CSM1DC_028", item], ["CSM1DC_001"]]
			for deck: Array in decks:
				while deck.size() < 60: deck.append(fire)
			decks[0][20] = sample[1]
			var initial := {"first_side": 0, "ordered_decks": decks, "seed": seed_value}
			var game := reference_opening(initial)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
			var state := game.gsm.game_state
			var own := state.players[0]
			var enemy := state.players[1]
			check(game.act("lead", 0, find_hand(own, "CSM1DC_028")), "Godot places the coin-search Pokémon")
			view = native_act(native, 0, {"kind": "lead", "uid": "CSM1DC_028"})
			view = native_act(native, 0, {"kind": "ready"})
			check(game.act("lead", 1, find_hand(enemy, "CSM1DC_001")), "Godot places the opponent")
			view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_001"})
			check(game.act("ready", 1), "Godot starts coin-search fixture")
			view = native_act(native, 1, {"kind": "ready"})
			check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot flips for the item")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": item, "target": null})
			check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "coin-search flips agree")
			if game.interaction == null:
				failed_flips += 1
				check(view.phase.kind == "main", "failed flips consume the item without searching")
			else:
				succeeded += 1
				var step: Dictionary = game.interaction.current_step()
				var items: Array = step.items
				var eligible: Array = items.map(func(card: CardInstance) -> int: return own.deck.find(card))
				check(normalized(view.zone.eligible) == normalized(eligible), "coin-search filters the same cards")
				check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects a searched card")
				view = native_act(native, 0, {"kind": "select_zone", "index": eligible[0]})
				view = native_act(native, 0, {"kind": "confirm_zone"})
			compare_position(game, rules, view, 0)
			check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "coin-search shuffle agrees")
			game.dispose()
	check(succeeded > 0 and failed_flips > 0, "coin-search exercises both heads and tails")
	print("RUST_COIN_SEARCH_ITEMS_PASS")

func check_pokenav(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var navigator := "CSM1DC_256"
	var decks := [["CSM1DC_028", navigator, navigator], ["CSM1DC_001"]]
	for deck: Array in decks:
		while deck.size() < 60: deck.append(fire)
	decks[0][14] = "CSM1DC_GRA"
	decks[0][15] = "CSM1DC_324"
	decks[0][16] = "CSM1DC_237"
	var initial := {"first_side": 0, "ordered_decks": decks}
	var game := reference_opening(initial)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
	var state := game.gsm.game_state
	var own := state.players[0]
	var enemy := state.players[1]
	check(game.act("lead", 0, find_hand(own, "CSM1DC_028")), "Godot places PokéNav's Pokémon")
	view = native_act(native, 0, {"kind": "lead", "uid": "CSM1DC_028"})
	view = native_act(native, 0, {"kind": "ready"})
	check(game.act("lead", 1, find_hand(enemy, "CSM1DC_001")), "Godot places PokéNav's opponent")
	view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_001"})
	check(game.act("ready", 1), "Godot starts PokéNav's fixture")
	view = native_act(native, 1, {"kind": "ready"})
	check(game.act("declare_trainer", 0, find_hand(own, navigator)), "Godot declares PokéNav")
	view = native_act(native, 0, {"kind": "play_trainer", "uid": navigator, "target": null})
	var step: Dictionary = game.interaction.current_step()
	var items: Array = step.items
	var eligible: Array = items.map(func(card: CardInstance) -> int: return own.deck.find(card))
	check(normalized(view.zone.eligible) == normalized(eligible) and view.zone.cards.size() == 3,
		"both inspect the same top cards and filter Pokémon and Energy")
	check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects an Energy")
	view = native_act(native, 0, {"kind": "select_zone", "index": eligible[0]})
	view = native_act(native, 0, {"kind": "confirm_zone"})
	step = game.interaction.current_step()
	check(step.id == "b_look_rest" and view.phase.kind == "zone_order", "both request the remaining card order")
	check(game.act("effect_choice", 0, game.interaction.token, null, [1, 0]), "Godot reverses the remaining cards")
	view = native_act(native, 0, {"kind": "select_zone", "index": 2})
	view = native_act(native, 0, {"kind": "select_zone", "index": 1})
	view = native_act(native, 0, {"kind": "confirm_zone"})
	compare_position(game, rules, view, 0)
	check(game.act("declare_trainer", 0, find_hand(own, navigator)), "Godot reopens the deck top")
	view = native_act(native, 0, {"kind": "play_trainer", "uid": navigator, "target": null})
	var visible: Array = game.interaction.current_step().card_items.map(func(card: CardInstance) -> String: return card.card_data.get_uid())
	check(normalized(view.zone.cards) == normalized(visible)
		and normalized(visible) == normalized(["CSM1DC_237", "CSM1DC_324", fire]), "both preserve the selected top-deck order")
	game.dispose()
	print("RUST_POKENAV_PASS")

func check_tapu_lele(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var tapu := "CSM1DC_121"
	var supporter := "CSM1DC_295"
	for test: Array in [[false, false], [true, true], [true, false]]:
		var use_ability: bool = test[0]
		var select: bool = test[1]
		var decks := [["CSM1DC_028", tapu], ["CSM1DC_001"]]
		for deck: Array in decks:
			while deck.size() < 60: deck.append(fire)
		if select: decks[0][16] = supporter
		var initial := {"first_side": 0, "ordered_decks": decks}
		var game := reference_opening(initial)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		var enemy := game.gsm.game_state.players[1]
		check(game.act("lead", 0, find_hand(own, "CSM1DC_028")), "Godot places the opening Pokémon")
		view = native_act(native, 0, {"kind": "lead", "uid": "CSM1DC_028"})
		view = native_act(native, 0, {"kind": "ready"})
		check(game.act("lead", 1, find_hand(enemy, "CSM1DC_001")) and game.act("ready", 1), "Godot begins the game")
		view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_001"})
		view = native_act(native, 1, {"kind": "ready"})
		check(game.act("bench", 0, find_hand(own, tapu)), "Godot benches Tapu Lele GX")
		view = native_act(native, 0, {"kind": "bench", "uid": tapu})
		check(game.interaction != null and game.interaction.current_step().id == "a_trigger_use" and view.phase.kind == "bench_ability_choice",
			"both offer Wonder Tag when Tapu Lele enters from hand")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0 if use_ability else 1]), "Godot chooses whether to use Wonder Tag")
		view = native_act(native, 0, {"kind": "choose_bench_ability", "use_ability": use_ability})
		if use_ability:
			var step: Dictionary = game.interaction.current_step()
			var cards: Array = step.items
			var indices := cards.map(func(card: CardInstance) -> int: return own.deck.find(card))
			check(normalized(view.zone.eligible) == normalized(indices), "Wonder Tag finds the same Supporters")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0] if select else []), "Godot confirms the Supporter search")
			if select: view = native_act(native, 0, {"kind": "select_zone", "index": indices[0]})
			view = native_act(native, 0, {"kind": "confirm_zone"})
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Wonder Tag shuffles identically")
		game.dispose()

	var double := "CSM1DC_324"
	check_formula_case(rules, {"uid": tapu, "damage": 0, "energy": [double]}, [], [], [],
		{"uid": "CSM1DC_028", "damage": 0, "energy": [fire]}, [], 0, 60, "")
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for bench_count: int in [0, 1, 3]:
		var bench := [
			{"uid": "CSM1DC_028", "damage": 40, "energy": []},
			{"uid": "CSM1DC_001", "damage": 50, "energy": []},
			{"uid": "CSM1DC_029", "damage": 80, "energy": []},
		].slice(0, bench_count)
		var players := [
			{"active": {"uid": tapu, "damage": 0, "energy": ["CSM1DC_PSY"]}, "bench": bench,
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_001", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := Match.new(spec, true)
		game.gsm.register_a_effects(spec)
		game.gsm.random_event_port.configure_seed(0)
		var state := game.gsm.game_state
		state.turn_number = 5
		state.current_player_index = 0
		state.first_player_index = 0
		state.phase = GameState.GamePhase.MAIN
		for side in 2:
			var player := state.players[side]
			var source: Dictionary = players[side]
			player.random_event_port = game.gsm.random_event_port
			player.active_pokemon = make_slot(game, records, source.active, side)
			player.bench.clear()
			for member: Dictionary in source.bench: player.bench.append(make_slot(game, records, member, side))
			player.hand.clear()
			player.deck.clear()
			player.discard_pile.clear()
			for uid: String in source.deck: player.deck.append(CardInstance.create(records[uid], side))
			var prizes: Array[CardInstance] = []
			for uid: String in source.prizes: prizes.append(CardInstance.create(records[uid], side))
			player.set_prizes(prizes)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		check(game.act("declare_attack", 0, 1), "Godot declares Tapu Cure GX")
		view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		if bench_count > 0:
			var step: Dictionary = game.interaction.current_step()
			var selected := [0] if bench_count == 1 else [0, 2]
			check(step.id == "a_heal_bench" and int(step.min_select) == mini(2, bench_count) and view.phase.kind == "attack_heal_bench",
				"both choose the same number of bench Pokémon")
			check(game.act("effect_choice", 0, game.interaction.token, null, selected), "Godot heals the selected bench")
			view = native_act(native, 0, {"kind": "heal_attack_bench", "indices": selected})
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_TAPU_LELE_PASS")

func check_call_retreat(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var caller := "CSM1DC_207"
	for chosen_bench: int in [-2, -1, 0, 1, 2]:
		var decks := [[caller, "CSM1DC_001", fire], ["CSM1DC_028"]]
		for deck: Array in decks:
			while deck.size() < 60: deck.append(fire)
		decks[0][15] = "CSM1DC_004"
		decks[0][16] = "CSM1DC_219"
		var initial := {"first_side": 0, "ordered_decks": decks}
		var game := reference_opening(initial)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		var enemy := game.gsm.game_state.players[1]
		for entry: Array in [["lead", caller], ["reserve", "CSM1DC_001"]]:
			check(game.act(entry[0], 0, find_hand(own, entry[1])), "Godot places Call for Family Pokémon")
			view = native_act(native, 0, {"kind": "lead" if entry[0] == "lead" else "bench", "uid": entry[1]})
		view = native_act(native, 0, {"kind": "ready"})
		check(game.act("lead", 1, find_hand(enemy, "CSM1DC_028")) and game.act("ready", 1), "Godot starts Call for Family game")
		view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_028"})
		view = native_act(native, 1, {"kind": "ready"})
		check(game.act("attach", 0, find_hand(own, fire), own.active_pokemon), "Godot attaches Energy")
		view = native_act(native, 0, {"kind": "attach", "uid": fire, "target": {"kind": "active"}})
		for side in 2:
			check(game.act("end", side), "Godot advances to the attack turn")
			view = native_act(native, side, {"kind": "end"})
		check(game.act("declare_attack", 0, 0), "Godot declares Call for Family")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		var step: Dictionary = game.interaction.current_step()
		var cards: Array = step.items
		var indices := cards.map(func(card: CardInstance) -> int: return own.deck.find(card))
		check(normalized(view.zone.eligible) == normalized(indices), "both find the same Basic Pokémon")
		var selected := [] if chosen_bench == -2 else [0, 1]
		check(game.act("effect_choice", 0, game.interaction.token, null, selected), "Godot selects searched Pokémon")
		for index: int in selected: view = native_act(native, 0, {"kind": "select_zone", "index": indices[index]})
		view = native_act(native, 0, {"kind": "confirm_zone"})
		if not selected.is_empty():
			step = game.interaction.current_step()
			check(step.id == "b_call_switch" and step.items.size() == 3 and view.phase.kind == "zone_switch", "both offer existing and new bench Pokémon")
			check(game.act("effect_choice", 0, game.interaction.token, null, [] if chosen_bench == -1 else [chosen_bench]), "Godot chooses whether to switch")
			view = native_act(native, 0, {"kind": "choose_zone_switch", "bench": null if chosen_bench == -1 else chosen_bench})
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Call for Family shuffles identically")
		game.dispose()
	print("RUST_CALL_RETREAT_PASS")

func check_ingo_emmet(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var supporter := "CSM1DC_294"
	var records := {}
	for entry: Dictionary in spec.cards:
		records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[0, 6], [1, 6], [0, 2], [1, 2], [0, 0]]:
		var mode: int = test[0]
		var deck_size: int = test[1]
		var full_deck := [fire, "CSM1DC_GRA", "CSM1DC_WAT", "CSM1DC_PSY", "CSM1DC_LIG", "CSM1DC_DAR"]
		var players := [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [],
				"hand": [supporter, fire], "deck": full_deck.slice(0, deck_size), "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_001", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := Match.new(spec, true)
		game.gsm.register_a_effects(spec)
		game.gsm.random_event_port.configure_seed(0)
		var state := game.gsm.game_state
		state.turn_number = 5
		state.current_player_index = 0
		state.first_player_index = 0
		state.phase = GameState.GamePhase.MAIN
		for side in 2:
			var player := state.players[side]
			var source: Dictionary = players[side]
			player.random_event_port = game.gsm.random_event_port
			player.active_pokemon = make_slot(game, records, source.active, side)
			player.bench.clear()
			player.hand.clear()
			player.deck.clear()
			player.discard_pile.clear()
			for uid: String in source.hand: player.hand.append(CardInstance.create(records[uid], side))
			for uid: String in source.deck: player.deck.append(CardInstance.create(records[uid], side))
			var prizes: Array[CardInstance] = []
			for uid: String in source.prizes: prizes.append(CardInstance.create(records[uid], side))
			player.set_prizes(prizes)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := state.players[0]
		var play := {"kind": "play_trainer", "uid": supporter, "target": null}
		check(game.can_train(0, find_hand(own, supporter)) == (deck_size > 0)
			and (action_keys([play])[0] in action_keys(view.legal_actions)) == (deck_size > 0),
			"Ingo & Emmet requires a nonempty deck")
		if deck_size > 0:
			check(game.act("declare_trainer", 0, find_hand(own, supporter)), "Godot declares Ingo & Emmet")
			view = native_act(native, 0, play)
			check(game.interaction.current_step().id == "b_trainer_peek" and view.peek_top == own.deck[0].card_data.get_uid(),
				"both expose the same top card before choosing")
			check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot confirms the peek")
			view = native_act(native, 0, {"kind": "confirm_trainer_peek"})
			check(game.interaction.current_step().id == "b_trainer_mode" and view.phase.kind == "trainer_mode", "both offer draw direction")
			check(game.act("effect_choice", 0, game.interaction.token, null, [mode]), "Godot selects the draw direction")
			view = native_act(native, 0, {"kind": "choose_trainer_mode", "mode": mode})
			compare_position(game, rules, view, 0)
			var godot_hand := own.hand.map(func(card: CardInstance) -> String: return card.card_data.get_uid())
			var rust_hand := []
			for action: Dictionary in view.legal_actions:
				if action.kind == "attach" and action.target.kind == "active": rust_hand.append(action.uid)
			check(normalized(godot_hand) == normalized(rust_hand), "both draw the same cards from the chosen end")
		game.dispose()
	print("RUST_INGO_EMMET_PASS")

func check_energy_heal(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var double := "CSM1DC_324"
	var miltank := "CSM1DC_209"
	var records := {}
	for entry: Dictionary in spec.cards:
		records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[miltank, "CSM1DC_201", 100, double, 10],
			["CSM1DC_028", miltank, 90, double, 90], [miltank, "CSM1cC_101", 50, fire, 0]]:
		var active_uid: String = test[0]
		var bench_uid: String = test[1]
		var initial_damage: int = test[2]
		var energy: String = test[3]
		var expected: int = test[4]
		var players := [
			{"active": {"uid": active_uid, "damage": 0, "energy": []},
				"bench": [{"uid": bench_uid, "damage": initial_damage, "energy": []}],
				"hand": [energy], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := Match.new(spec, true)
		game.gsm.register_a_effects(spec)
		game.gsm.random_event_port.configure_seed(0)
		var state := game.gsm.game_state
		state.turn_number = 5
		state.current_player_index = 0
		state.first_player_index = 0
		state.phase = GameState.GamePhase.MAIN
		for side in 2:
			var player := state.players[side]
			var source: Dictionary = players[side]
			player.random_event_port = game.gsm.random_event_port
			player.active_pokemon = make_slot(game, records, source.active, side)
			player.bench.clear()
			for member: Dictionary in source.bench: player.bench.append(make_slot(game, records, member, side))
			player.hand.clear()
			player.deck.clear()
			player.discard_pile.clear()
			for uid: String in source.hand: player.hand.append(CardInstance.create(records[uid], side))
			for uid: String in source.deck: player.deck.append(CardInstance.create(records[uid], side))
			var prizes: Array[CardInstance] = []
			for uid: String in source.prizes: prizes.append(CardInstance.create(records[uid], side))
			player.set_prizes(prizes)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := state.players[0]
		check(game.act("attach", 0, find_hand(own, energy), own.bench[0]), "Godot attaches Energy to the bench")
		view = native_act(native, 0, {"kind": "attach", "uid": energy, "target": {"kind": "bench", "index": 0}})
		check(own.bench[0].damage_counters == expected and int(view.board[0].bench[0].damage) == expected,
			"Miltank heals only while active, including special Energy")
		if bench_uid == "CSM1cC_101":
			check(game.interaction != null and game.interaction.current_step().id == "a_trigger_use" and view.phase.kind == "energy_evolution_choice",
				"Miltank heals before Eevee's Energy Evolution choice")
			check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot declines Energy Evolution")
			view = native_act(native, 0, {"kind": "choose_energy_evolution", "use_ability": false})
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ENERGY_HEAL_PASS")

func check_legacy_ai_games(rules: Dictionary) -> void:
	var decks := ["zekrom", "lucario-gx", "dual-c-09"]
	var samples: Array[Dictionary] = []
	for name: String in decks:
		samples.append(JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/" + name + "-deck.json")))
	samples.append({"CSM1DC_100": 4, "CSM1aC_133": 4, "CSM1DC_PSY": 52})
	samples.append({"CSM1DC_028": 4, "CSM1DC_FIR": 56})
	samples.append(JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/zygarde-deck.json")))
	samples.append({"CSM1DC_022": 4, "CSM1DC_023": 4, "CSM1DC_025": 4, "CSM1DC_GRA": 48})
	for name: String in ["tapu-lele-gx", "necrozma-gx", "raichu"]:
		samples.append(JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/" + name + "-deck.json")))
	samples.append({"CSM1bC_070": 4, "CSM1DC_209": 4, "CSM1DC_LIG": 52})
	samples.append({"CSM1DC_026": 4, "CSM1DC_028": 4, "CSM1aC_151": 4, "CSM1bC_150": 4, "CSM1DC_GRA": 44})
	samples.append(JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/dual-r-09-deck.json")))
	samples.append({"CSM1cC_016": 3, "CSM1cC_029": 3, "CSM1cC_017": 4, "CSM1cC_018": 3,
		"CSM1DC_209": 3, "CSM1aC_151": 4, "CSM1DC_324": 4, "CSM1DC_WAT": 23, "CSM1DC_319": 1,
		"CSM1DC_295": 4, "CSM1DC_257": 4, "CSM1aC_139": 2, "CSM1aC_143": 2})
	for name: String in ["drampa", "snorlax", "bewear-gx", "rayquaza-gx", "pheromosa", "shuckle", "dual-n-06", "dual-d-02", "dual-w-02", "alolan-exeggutor-gx", "tapu-bulu"]:
		samples.append(JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/" + name + "-deck.json")))
	samples.append({"CSM1bC_108": 4, "CSM1cC_026": 4, "CSM1DC_116": 2, "CSM1DC_028": 4,
		"CSM1DC_244": 4, "CSM1DC_229": 4, "CSM1DC_248": 4, "CSM1DC_324": 4,
		"CSM1DC_WAT": 22, "CSM1DC_295": 4, "CSM1DC_257": 4})
	samples.append({"CSM1DC_131": 4, "CSM1cC_125": 4, "CSM1cC_042": 4, "CSM1cC_043": 4,
		"CSM1cC_051": 2, "CSM1cC_052": 2, "CSM1DC_253": 4, "CSM1DC_244": 2, "CSM1DC_229": 2,
		"CSM1DC_295": 4, "CSM1DC_257": 4, "CSM1DC_324": 4, "CSM1DC_FIG": 20})
	for name: String in ["bewear", "decidueye", "silvally", "dragonite-gx", "xerneas-gx", "dual-p-01", "dual-c-06"]:
		samples.append(JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/" + name + "-deck.json")))
	samples.append({"CSM1DC_062": 4, "CSM1cC_036": 4, "CSM1DC_061": 4, "CSM1DC_WAT": 24,
		"CSM1DC_324": 4, "CSM1DC_295": 4, "CSM1DC_257": 4, "CSM1DC_249": 4, "CSM1DC_244": 4, "CSM1DC_248": 4})
	samples.append({"CSM1DC_095": 4, "CSM1DC_096": 4, "CSM1DC_127": 4, "CSM1aC_066": 4, "CSM1aC_065": 4,
		"CSM1DC_LIG": 10, "CSM1DC_FIG": 4, "CSM1DC_324": 4, "CSM1DC_295": 4, "CSM1DC_257": 4,
		"CSM1DC_249": 4, "CSM1DC_247": 4, "CSM1DC_244": 4, "CSM1DC_240": 2})
	samples.append(JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/shenzhen-3-deck.json")))
	for name: String in ["shenzhen-1", "lurantis", "dual-d-01", "dual-n-02", "shanghai-7-2", "dual-r-03", "ho-oh", "magcargo", "tapu-fini", "dual-w-04", "gx-csm1ac_058", "scizor", "sceptile", "lapras-gx", "tapu-koko", "gx-csm1bc_086", "gx-csm1ac_041", "gx-csm1dc_143", "glaceon-gx", "wishiwashi", "yveltal", "gx-csm1cc_076", "leafeon", "dual-f-07", "electrode", "dual-y-09"]:
		samples.append(JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/" + name + "-deck.json")))
	for name: String in ["incineroar", "blaziken", "salazzle", "gx-csm1ac_081", "dual-c-02", "gx-csm1ac_076", "gx-csm1ac_086", "gx-csm1ac_093"]:
		samples.append(JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/" + name + "-deck.json")))
	samples.append({"CSM1DC_078": 4, "CSM1aC_022": 4, "CSM1DC_LIG": 52})
	samples.append({"CSM1bC_019": 4, "CSM1bC_073": 4, "CSM1DC_028": 4, "CSM1DC_FIR": 48})
	samples.append({"CSM1DC_208": 4, "CSM1DC_295": 4, "CSM1DC_FIR": 52})
	samples.append({"CSM1cC_065": 4, "CSM1DC_087": 4, "CSM1DC_304": 4, "CSM1DC_FIG": 48})
	samples.append({"CSM1cC_092": 4, "CSM1DC_295": 4, "CSM1DC_FAI": 52})
	samples.append({"CSM1bC_108": 4, "CSM1cC_082": 4, "CSM1cC_151": 4, "CSM1DC_FAI": 48})
	samples.append({"CSM1DC_157": 4, "CSM1DC_158": 4, "CSM1DC_DAR": 52})
	var special_played := {}
	var phases := {}
	var checkpointed := {}
	var commands := 0
	var rules_json := JSON.stringify(wire_integers(rules))
	var games := [[0, 1, 3], [1, 0, 3], [0, 1, 21], [1, 0, 21],
		[0, 2, 3], [2, 0, 3], [0, 2, 21], [2, 0, 21], [3, 4, 2], [4, 3, 2],
		[0, 5, 3], [5, 0, 3], [0, 5, 21], [5, 0, 21],
		[6, 4, 3], [4, 6, 3], [6, 4, 21], [4, 6, 21],
		[7, 0, 3], [0, 7, 3], [7, 0, 21], [0, 7, 21],
		[8, 0, 3], [0, 8, 3], [8, 0, 21], [0, 8, 21],
		[9, 0, 3], [0, 9, 3], [9, 0, 21], [0, 9, 21],
		[10, 4, 3], [4, 10, 3], [10, 4, 21], [4, 10, 21],
		[11, 4, 3], [4, 11, 3], [11, 4, 21], [4, 11, 21],
		[12, 0, 3], [0, 12, 3], [12, 0, 21], [0, 12, 21],
		[13, 0, 3], [0, 13, 3], [13, 0, 21], [0, 13, 21],
		[14, 0, 3], [0, 14, 3], [14, 0, 21], [0, 14, 21],
		[15, 0, 3], [0, 15, 3], [15, 0, 21], [0, 15, 21],
		[16, 0, 3], [0, 16, 3], [16, 0, 21], [0, 16, 21],
		[17, 0, 3], [0, 17, 3], [17, 0, 21], [0, 17, 21],
		[18, 0, 3], [0, 18, 3], [18, 0, 21], [0, 18, 21],
		[19, 0, 3], [0, 19, 3], [19, 0, 21], [0, 19, 21],
		[20, 0, 3], [0, 20, 3], [20, 0, 21], [0, 20, 21],
		[21, 0, 3], [0, 21, 3], [21, 0, 21], [0, 21, 21],
		[22, 0, 3], [0, 22, 3], [22, 0, 21], [0, 22, 21],
		[23, 0, 3], [0, 23, 3], [23, 0, 21], [0, 23, 21],
		[24, 0, 3], [0, 24, 3], [24, 0, 21], [0, 24, 21],
		[25, 0, 3], [0, 25, 3], [25, 0, 21], [0, 25, 21],
		[26, 0, 3], [0, 26, 3], [26, 0, 21], [0, 26, 21]]
	for index in range(27, samples.size()):
		for seed_value in [3, 21]: games.append_array([[index, 0, seed_value], [0, index, seed_value]])
	for test: Array in games:
		var own_counts: Dictionary = samples[test[0]]
		var enemy_counts: Dictionary = samples[test[1]]
		var game := Match.new(spec, false, own_counts,
			{"deck": own_counts, "opponent": enemy_counts, "seed": test[2], "actions": []})
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var opening := JSON.stringify(wire_integers({"seed": test[2], "deck": own_counts, "opponent": enemy_counts, "actions": []}))
		var request := '{"kind":"restore_legacy","rules":%s,"save":%s}' % [rules_json, opening]
		var opened: Dictionary = JSON.parse_string(native.call("command", request))
		if opened.status != "ok":
			check(false, "Godot V1 opening restores; decks/seed=" + str(test) + ": " + str(opened))
			game.dispose()
			return
		var moves := 0
		while not game.gsm.game_state.is_game_over() and moves < 600:
			var state := game.gsm.game_state
			var pending := game.gsm.get_pending_decision_snapshot()
			var actor: int = int(pending.get("owner_player_index", state.current_player_index))
			if game.interaction != null: actor = game.interaction.chooser()
			var ok := false
			if pending.get("kind") == "choose_starting_player": ok = game.act("first", actor, true)
			elif pending.get("kind") == "mulligan_extra_draw": ok = game.act("bonus", actor, 0)
			elif state.turn_number == 0:
				var chosen := false
				for side in 2:
					if state.players[side].active_pokemon == null:
						for card: CardInstance in state.players[side].hand:
							if card.is_basic_pokemon():
								ok = game.act("lead", side, card); chosen = true; break
						if chosen: break
				if not chosen: ok = game.act("ready", 1)
			else:
				if game.interaction != null: phases[game.interaction.current_step().id] = true
				var action := game.opponent_action_v1(actor)
				ok = game.apply_ai_action(actor, action)
			if not ok:
				check(false, "legacy AI fixture accepts the next action; pending=" + str(pending))
				game.dispose()
				return
			moves += 1
			commands += 1
			request = JSON.stringify({"kind": "act_legacy", "ordinal": moves - 1, "step": wire_integers(game.journal.back())})
			var result: Dictionary = JSON.parse_string(native.call("command", request))
			if result.status != "ok":
				check(false, "Rust accepts the live Godot V1 action; decks/seed=" + str(test) + ": " + str(result) + " journal=" + JSON.stringify(game.journal))
				game.dispose()
				return
			for player: PlayerState in state.players:
				for pokemon: PokemonSlot in player.get_all_pokemon():
					for attached: CardInstance in pokemon.attached_energy:
						var uid := attached.card_data.get_uid()
						if rules.special_energy.has(uid): special_played[uid] = true
			var view: Dictionary = result.position
			if game.interaction != null and not checkpointed.has(game.interaction.current_step().id):
				checkpointed[game.interaction.current_step().id] = true
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				var restored := command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})
				check(normalized(restored) == normalized(view), "an imported pending interaction survives a native checkpoint")
			check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "legacy AI replay keeps the exact random cursor")
			check(view.gx_used == game.gsm.gx_used, "legacy AI replay keeps GX use")
			var board: Array = state.players.map(player_view)
			for side in 2:
				var player := state.players[side]
				if player.active_pokemon != null: add_evolution_stack(board[side].active, player.active_pokemon)
				for index in player.bench.size(): add_evolution_stack(board[side].bench[index], player.bench[index])
			if normalized(view.board) != normalized(board):
				var diagnostic := {"test": test, "save": {"seed": test[2], "deck": own_counts, "opponent": enemy_counts, "actions": game.journal}, "native": view, "expected_board": board}
				var output := FileAccess.open("res://fixtures/legacy-failure.json", FileAccess.WRITE)
				output.store_string(JSON.stringify(diagnostic))
			check(normalized(view.board) == normalized(board), "legacy AI replay restores every public zone; decks/seed=" + str(test))
			if state.turn_number > 0 and game.interaction == null: compare_position(game, rules, view, 0)
			if failed:
				game.dispose()
				return
		check(game.gsm.game_state.is_game_over(), "legacy AI game reaches a winner")
		game.dispose()
	check(special_played.has("CSM1aC_151") and special_played.has("CSM1bC_150"), "legacy AI games exercise both Rainbow and Counter Energy in play")
	check(phases.has("a_counter_target"), "legacy AI games exercise counter ability target selection")
	check(phases.has("b_spell_counters"), "legacy AI games exercise Spell Tag's nested counter assignments")
	print("RUST_LEGACY_AI_GAMES_PASS games=", games.size(), " commands=", commands, " interactions=", phases.keys())

func check_committed_attack_choices(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var lightning := "CSM1DC_LIG"
	var psychic := "CSM1DC_PSY"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for heal: bool in [false, true]:
		for confused: bool in [false, true]:
			var active := {"uid": "CSM1DC_121" if heal else "CSM1bC_065", "damage": 0, "energy": [psychic] if heal else [lightning, double, double]}
			if confused: active["conditions"] = {"movement": "confused"}
			var players := [
				{"active": active, "bench": [{"uid": "CSM1DC_028", "damage": 30, "energy": []}, {"uid": "CSM1DC_001", "damage": 40, "energy": []}],
					"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
				{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": [], "hand": [],
					"deck": [fire, fire], "prizes": [fire], "discard": []},
			]
			var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
			var game := reference_dealt(initial, records)
			if confused: game.gsm.game_state.players[0].active_pokemon.set_status("confused", true)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			var index := 1 if heal else 0
			var attack := {"kind": "attack", "index": index, "target": {"kind": "active"}}
			check(game.act("declare_attack", 0, index), "Godot declares an attack with healing or Energy payment choices")
			view = native_act(native, 0, attack)
			check(game.interaction.can_cancel() == not confused and view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "cancel_attack") == not confused,
				"a successful confusion check prevents cancellation of every attack choice")
			if confused:
				var rejected: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "act", "side": 0, "action": {"kind": "cancel_attack"}})))
				check(rejected.status == "error" and normalized(command(native, {"kind": "position"})) == normalized(view), "a direct cancellation command cannot undo a committed attack")
			else:
				check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels the uncommitted attack choice")
				view = native_act(native, 0, {"kind": "cancel_attack"})
				check(not view.gx_used[0], "cancelling before resolution preserves the GX attack")
				compare_position(game, rules, view, 0)
				check(game.act("declare_attack", 0, index), "Godot declares the unspent attack again")
				view = native_act(native, 0, attack)
			check(game.act("effect_choice", 0, game.interaction.token, null, [0, 1] if heal else [1, 0]), "Godot chooses both bench heal targets or an ordered three-unit payment")
			view = native_act(native, 0, {"kind": "heal_attack_bench", "indices": [0, 1]} if heal else {"kind": "pay_attack_energy", "indices": [1, 0]})
			if heal: check(view.board[0].bench[0].damage == 0 and view.board[0].bench[1].damage == 0 and view.gx_used[0], "GX healing resolves on every selected benched Pokémon")
			else: check(view.board[0].discard == [double, lightning] and view.board[0].active.energy == [double] and view.board[1].active.damage == 150, "attack payment removes selected physical cards in choice order")
			compare_position(game, rules, view, 0)
			game.dispose()
	print("RUST_COMMITTED_ATTACK_CHOICES_PASS cases=4")

func check_legacy_hand_positions(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var own_deck_base := {"CSM1DC_028": 4, fire: 52}
	var opponent_deck := {"CSM1DC_028": 4, fire: 56}
	for uid: String in ["CSM1DC_295", "CSM1DC_242", "CSM1DC_249"]:
		var own_counts := own_deck_base.duplicate(); own_counts[uid] = 4
		var found := false
		for seed_value in 128:
			var game := Match.new(spec, false, own_counts, {"deck": own_counts, "opponent": opponent_deck, "seed": seed_value, "actions": []})
			var state := game.gsm.game_state
			var pending := game.gsm.get_pending_decision_snapshot()
			var chooser: int = pending.owner_player_index
			check(game.act("first", chooser, chooser == 0), "Godot chooses the first player for duplicate-card save regression")
			pending = game.gsm.get_pending_decision_snapshot()
			if pending.get("kind") == "mulligan_extra_draw": check(game.act("bonus", int(pending.owner_player_index), 0), "Godot declines the duplicate-card fixture bonus")
			for side in 2:
				var basic: CardInstance
				for card: CardInstance in state.players[side].hand:
					if card.is_basic_pokemon(): basic = card; break
				check(game.act("lead", side, basic), "Godot places the duplicate-card fixture's starter")
			check(game.act("ready", 1) and game.act("end", 0) and game.act("end", 1), "Godot reaches a turn where Supporters are available")
			var own := state.players[0]
			var source := -1
			for index in range(1, own.hand.size()):
				if own.hand[index].card_data.get_uid() == uid and own.hand[index - 1].card_data.get_uid() == fire:
					for earlier in index:
						if own.hand[earlier].card_data.get_uid() == uid: source = index; break
				if source >= 0: break
			if source < 0: game.dispose(); continue
			var cost_cards: Array[CardInstance] = []
			var cost_before_source := 0
			if uid == "CSM1DC_249":
				for index in own.hand.size():
					if index != source - 1 and own.hand[index].card_data.get_uid() == fire:
						cost_cards.append(own.hand[index]); cost_before_source += int(index < source)
						if cost_cards.size() == 2: break
				if cost_cards.size() < 2: game.dispose(); continue
			found = true
			check(game.act("declare_trainer", 0, own.hand[source]), "Godot deliberately plays the later of two identical cards")
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			if game.interaction != null:
				var imported := command(native, {"kind": "restore_legacy", "rules": rules, "save": {"seed": seed_value, "deck": own_counts, "opponent": opponent_deck, "actions": game.journal}})
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(imported), "the later physical trainer choice survives a pending checkpoint")
			if uid == "CSM1DC_242":
				check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot keeps the first inspected Bike card")
			elif uid == "CSM1DC_249":
				var items: Array = game.interaction.current_step().items
				var choices: Array = cost_cards.map(func(card: CardInstance) -> int: return items.find(card))
				check(game.act("effect_choice", 0, game.interaction.token, null, choices), "Godot pays discard costs before the selected physical Ultra Ball")
				check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot completes the Ultra Ball search without a selection")
			var attach_index := source - cost_before_source - 1
			check(own.hand[attach_index].card_data.get_uid() == fire, "the preceding physical hand card remains the same Energy")
			check(game.act("attach", 0, own.hand[attach_index], own.active_pokemon), "Godot records the following Energy attachment by its actual hand position")
			var result: Dictionary = JSON.parse_string(native.call("command", JSON.stringify(wire_integers({"kind": "restore_legacy", "rules": rules,
				"save": {"seed": seed_value, "deck": own_counts, "opponent": opponent_deck, "actions": game.journal}}))))
			check(result.status == "ok", "a save preserves the later identical trainer and all following hand indices: " + str(result.get("message", "")))
			if result.status == "ok": compare_position(game, rules, result.position, 0)
			game.dispose()
			break
		check(found, "a deterministic seed exercises the duplicate trainer hand-order regression")
	print("RUST_LEGACY_HAND_POSITIONS_PASS cases=3")

func check_mixed_herbs_and_ilima(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var herb := "CSM1DC_259"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"damage": 50, "conditions": {}, "count": 1, "allowed": false},
		{"damage": 0, "conditions": {"poisoned": true}, "count": 1, "expected_damage": 0},
		{"damage": 100, "conditions": {"poisoned": true, "burned": true, "movement": "confused"}, "count": 1, "status": "poisoned", "choice": 0, "expected_damage": 100},
		{"damage": 100, "conditions": {"poisoned": true, "burned": true, "movement": "confused"}, "count": 1, "status": "burned", "choice": 1, "expected_damage": 100},
		{"damage": 100, "conditions": {"poisoned": true, "burned": true, "movement": "confused"}, "count": 1, "status": "confused", "choice": 2, "expected_damage": 100},
		{"damage": 100, "conditions": {"poisoned": true, "burned": true, "movement": "confused"}, "count": 2, "expected_damage": 10},
		{"damage": 80, "conditions": {}, "count": 2, "expected_damage": 0},
		{"damage": 0, "conditions": {"movement": "asleep"}, "count": 2, "expected_damage": 0},
	]
	for test: Dictionary in cases:
		var hand := [herb, fire]
		if test.count == 2: hand.append(herb)
		var players := [
			{"active": {"uid": "CSM1aC_031", "damage": test.damage, "energy": [], "conditions": test.conditions}, "bench": [],
				"hand": hand, "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_077", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		var own := state.players[0]
		for status: String in ["poisoned", "burned"]:
			if test.conditions.get(status, false): own.active_pokemon.set_status(status, true)
		if test.conditions.has("movement"): own.active_pokemon.set_status(test.conditions.movement, true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if not test.get("allowed", true):
			check(not game.can_train(0, find_hand(own, herb)), "one Mixed Herb cannot be played solely on damage when no special condition can be cured")
			compare_position(game, rules, view, 0)
			game.dispose()
			continue
		check(game.act("declare_trainer", 0, find_hand(own, herb)), "Godot declares Mixed Herbs")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": herb, "target": null})
		var modes: Array = game.interaction.current_step().items
		var choice := modes.find_custom(func(value: Dictionary) -> bool: return value.number == test.count)
		check(game.act("effect_choice", 0, game.interaction.token, null, [choice]), "Godot chooses one or two Mixed Herbs")
		view = native_act(native, 0, {"kind": "choose_pair_count", "count": test.count})
		if test.count == 2:
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the second Herb")
			view = native_act(native, 0, {"kind": "choose_pair_partner", "index": 2})
		elif test.has("status"):
			check(view.phase.kind == "pair_condition" and game.interaction.current_step().id == "a_heal_condition", "one Herb chooses exactly one existing condition")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "a pending condition cure survives replay")
			native = resumed
			check(game.act("effect_choice", 0, game.interaction.token, null, [test.choice]), "Godot chooses the condition to cure")
			view = native_act(native, 0, {"kind": "choose_pair_condition", "status": test.status})
		check(view.board[0].active.damage == test.expected_damage and view.board[0].discard.size() == test.count, "one Herb cures one status and two Herbs heal ninety plus all statuses")
		compare_position(game, rules, view, 0)
		game.dispose()
	var heads := 0
	var tails := 0
	for size: int in [0, 2, 8]:
		var ilima := "CSM1DC_274"
		var deck := []; deck.resize(size); deck.fill(fire)
		var opponent_deck := []; opponent_deck.resize(size + 1); opponent_deck.fill("CSM1DC_GRA")
		var players := [
			{"active": {"uid": "CSM1aC_031", "damage": 0, "energy": []}, "bench": [], "hand": [ilima, fire, "CSM1DC_WAT"],
				"deck": deck, "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_077", "damage": 0, "energy": []}, "bench": [], "hand": [fire, "CSM1DC_PSY"],
				"deck": opponent_deck, "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], ilima)), "Godot plays Ilima")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": ilima, "target": null})
		var flips: Array = game.gsm.coin_flipper.consumed
		check(flips.size() == 2, "each Ilima recipient flips exactly once")
		for side in 2:
			var flip: bool = flips[side]
			if flip: heads += 1
			else: tails += 1
			check(view.board[side].hand_count == mini(6 if flip else 3, size + 2 + side), "Ilima draws six on heads and three on tails, stopping at the deck size")
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Ilima shuffles then flips for the acting player before the opponent")
		game.dispose()
	check(heads > 0 and tails > 0, "Ilima exercises both coin outcomes")
	print("RUST_MIXED_HERBS_AND_ILIMA_PASS")

func check_warp_energy(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var warp := "CSM1bC_151"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Dictionary in [{"bench": true, "target_bench": false}, {"bench": true, "target_bench": true}, {"bench": false, "target_bench": false}]:
		var players := [
			{"active": {"uid": "CSM1DC_028", "damage": 10, "energy": [], "conditions": {"poisoned": true, "movement": "asleep"}},
				"bench": [{"uid": "CSM1DC_001", "damage": 0, "energy": [grass, fire]}] if test.bench else [],
				"hand": [warp], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_077", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		state.players[0].active_pokemon.set_status("poisoned", true)
		state.players[0].active_pokemon.set_status("asleep", true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var target := {"kind": "bench", "index": 0} if test.target_bench else {"kind": "active"}
		check(game.act("attach", 0, find_hand(state.players[0], warp), select_slot(state.players[0], target)), "Godot attaches Warp Energy from hand")
		view = native_act(native, 0, {"kind": "attach", "uid": warp, "target": target})
		if test.bench and not test.target_bench:
			check(view.phase.kind == "warp_energy_choice" and game.interaction.current_step().id == "a_warp_target" and not game.interaction.can_cancel(), "Warp Energy requires a replacement after attaching to the active Pokémon")
			compare_position(game, rules, view, 0)
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Warp Energy's pending switch survives replay")
			native = resumed
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the Warp Energy replacement")
			view = native_act(native, 0, {"kind": "choose_warp_bench", "bench": 0})
			check(view.board[0].active.uid == "CSM1DC_001" and view.board[0].bench[0].energy == [warp] and not view.board[0].bench[0].has("conditions"), "Warp Energy stays on the outgoing Pokémon and switching clears its conditions")
		else: check(game.interaction == null and view.phase.kind == "main", "a benched recipient or empty bench causes no Warp Energy choice")
		check(view.turn == 5 and view.actor == 0 and view.random_events == 0, "Warp Energy neither ends the turn nor flips checkup coins")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_WARP_ENERGY_PASS cases=3")

func check_passive_stadiums(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var psychic := "CSM1DC_PSY"
	var fairy := "CSM1DC_FAI"
	var sky := "CSM1DC_320"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["burn", "burn_control", "spread", "spread_control", "ability", "counters", "attachments", "motion"]:
		var stadium := "CSM1DC_315" if mode == "burn" else "CSM1DC_323" if mode.ends_with("control") else sky
		var own := {"active": {"uid": "CSM1aC_090" if mode.begins_with("burn") else "CSM1aC_114", "damage": 0, "energy": [fire, fire, fire]},
			"bench": [{"uid": "CSM1DC_025", "damage": 0, "energy": []}], "hand": [stadium], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []}
		if mode == "counters": own.active = {"uid": "CSM1DC_102", "damage": 0, "energy": [psychic]}
		if mode == "attachments": own.active = {"uid": "CSM1bC_083", "damage": 0, "energy": ["CSM1DC_DAR", fire]}
		if mode == "motion": own.active = {"uid": "CSM1cC_083", "damage": 0, "energy": [fairy, fire, fire]}
		var enemy := {"active": {"uid": "CSM1aC_090", "damage": 0, "energy": [fire]},
			"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": [water]}, {"uid": "CSM1aC_055", "damage": 0, "energy": [psychic]}],
			"hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []}
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [own, enemy]}
		var game := reference_dealt(initial, records)
		if mode.begins_with("burn"):
			own.active["conditions"] = {"burned": true}; game.gsm.game_state.players[0].active_pokemon.set_status("burned", true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_play_stadium", 0, find_hand(game.gsm.game_state.players[0], stadium)), "Godot plays the passive stadium")
		view = native_act(native, 0, {"kind": "play_stadium", "uid": stadium})
		if mode.begins_with("burn"):
			check(game.act("end", 0), "Godot performs a burned Pokémon check")
			view = native_act(native, 0, {"kind": "end"})
			check(view.board[0].active.damage == 20 and view.board[0].active.get("conditions", {}).get("burned", false) == (mode == "burn") and view.random_events == 1, "Volcano Park prevents burn recovery while preserving the mandatory coin flip")
		elif mode == "ability":
			check(game.act("declare_ability", 0, 0, game.gsm.game_state.players[0].bench[0]), "Godot uses Feather Arrow under Sky Pillar")
			view = native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "bench", "index": 0}, "index": 0})
			check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot targets the first benched Pokémon with the ability")
			view = native_act(native, 0, {"kind": "place_counter", "target": {"kind": "bench", "index": 0}})
			check(view.board[1].bench[0].damage == 20, "Sky Pillar protects against attacks while Feather Arrow still places counters")
		else:
			var index := 1 if mode == "counters" else 2 if mode in ["attachments", "motion"] else 0
			check(game.act("declare_attack", 0, index), "Godot attacks under the stadium " + mode)
			view = native_act(native, 0, {"kind": "attack", "index": index, "target": {"kind": "active"}})
			if mode == "counters":
				check(game.act("effect_choice", 0, game.interaction.token, null, [[1, 3]]), "Godot allocates three attack counters to the bench")
				for _counter in 3: view = native_act(native, 0, {"kind": "place_counter", "target": {"kind": "bench", "index": 0}})
			elif mode == "attachments":
				check(game.act("effect_choice", 0, game.interaction.token, null, [1, 0]), "Godot selects a protected benched Energy and an unprotected active Energy")
				view = native_act(native, 0, {"kind": "select_attachment", "index": 1}); view = native_act(native, 0, {"kind": "select_attachment", "index": 0}); view = native_act(native, 0, {"kind": "confirm_attachments"})
				check(view.board[1].discard == [fire] and view.board[1].bench[0].energy == [water], "Sky Pillar blocks the attack's benched attachment removal")
			elif mode == "motion":
				check(game.act("effect_choice", 0, game.interaction.token, null, [0, 1]), "Godot selects both protected benched Pokémon")
				view = native_act(native, 0, {"kind": "select_motion", "target": {"kind": "bench", "index": 0}}); view = native_act(native, 0, {"kind": "select_motion", "target": {"kind": "bench", "index": 1}}); view = native_act(native, 0, {"kind": "confirm_motion"})
				check(view.board[1].bench.size() == 2 and view.board[1].hand_count == 1, "Sky Pillar prevents the whole-Pokémon return effect")
			check(view.board[1].bench[0].damage == (20 if mode == "spread_control" else 0), "Sky Pillar blocks attack damage and damage-counter effects on the bench")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_PASSIVE_STADIUMS_PASS cases=8")

func check_prism_star_zones(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var basic := "CSM1DC_028"
	var sophocles := "CSM1DC_304"
	var acerola := "CSM1cC_137"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for uid: String in ["CSM1aC_043", "CSM1bC_027", "CSM1cC_097"]:
		for mode: String in ["knockout", "cost", "mill", "return", "discard"]:
			var on_field := mode in ["knockout", "return", "discard"]
			var initial := {"acting_side": 1 if mode == "knockout" else 0, "first_side": 0, "turn": 5, "players": [
				{"active": {"uid": uid if on_field and mode != "discard" else "CSM1aC_004" if mode == "mill" else "CSM1cC_115" if mode == "discard" else basic, "damage": int(rules.pokemon[uid].hp) - 10 if mode == "knockout" else 10 if mode == "return" else 0, "energy": [fire, fire, fire, fire] if mode in ["mill", "discard"] else [fire]}, "bench": [{"uid": basic, "damage": 0, "energy": []}], "hand": [sophocles, uid, fire] if mode == "cost" else [acerola] if mode == "return" else [], "deck": [fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
				{"active": {"uid": uid if mode == "discard" else basic, "damage": 0, "energy": [fire]}, "bench": [{"uid": basic, "damage": 0, "energy": []}], "hand": [], "deck": [uid, fire, fire, fire, fire, fire, fire, fire, fire, fire, fire, fire, fire] if mode == "mill" else [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			var state := game.gsm.game_state
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			if mode == "knockout":
				check(game.act("declare_attack", 1, 0), "Godot knocks out the Prism Star Pokémon")
				view = native_act(native, 1, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
				check(view.phase.kind == "take_prize" and view.phase.remaining == 1 and view.board[0].lost == [uid] and view.board[0].discard == [fire], "a Prism Star knockout awards one prize, loses the Pokémon and discards ordinary attachments")
			elif mode == "cost":
				check(game.act("declare_trainer", 0, find_hand(state.players[0], sophocles)), "Godot chooses a Prism Star as a discard cost")
				view = native_act(native, 0, {"kind": "play_trainer", "uid": sophocles, "target": null})
				check(game.act("effect_choice", 0, game.interaction.token, null, [0, 1]), "Godot pays the two-card hand cost")
				view = native_act(native, 0, {"kind": "select_zone", "index": 1}); view = native_act(native, 0, {"kind": "select_zone", "index": 2}); view = native_act(native, 0, {"kind": "confirm_zone"})
				check(view.board[0].lost == [uid] and view.board[0].discard == [fire, sophocles] and view.board[0].hand_count == 4, "paying a discard cost loses Prism Star without changing the ordinary discard order or draw")
			elif mode == "mill":
				check(game.act("declare_attack", 0, 2), "Godot mills the opposing deck containing a Prism Star")
				view = native_act(native, 0, {"kind": "attack", "index": 2, "target": {"kind": "active"}})
				check(view.board[1].lost == [uid] and view.board[1].discard.size() == 9 and view.board[1].deck_count == 2, "deck milling redirects only the Prism Star and preserves the remaining deck order")
			elif mode == "return":
				check(game.act("declare_trainer", 0, find_hand(state.players[0], acerola)), "Godot returns a damaged Prism Star with Acerola")
				view = native_act(native, 0, {"kind": "play_trainer", "uid": acerola, "target": null})
				check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the damaged active Prism Star")
				view = native_act(native, 0, {"kind": "select_motion", "target": {"kind": "active"}}); view = native_act(native, 0, {"kind": "confirm_motion"})
				check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses a replacement before returning the Prism Star")
				view = native_act(native, 0, {"kind": "choose_motion_replacement", "bench": 0})
				check(not view.board[0].has("lost") and view.board[0].hand_count == 2 and view.board[0].discard == [acerola], "returning a Prism Star to the hand does not send it to the Lost Zone")
			else:
				check(game.act("declare_attack", 0, 2), "Godot directly discards the opposing Prism Star")
				view = native_act(native, 0, {"kind": "attack", "index": 2, "target": {"kind": "active"}})
				check(view.board[1].lost == [uid] and view.board[1].discard == [fire] and view.board[0].prizes_remaining == 2, "directly discarding a Prism Star loses its physical Pokémon card without awarding knockout prizes")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Prism Star's discard destination and pending knockout choices survive checkpoint replay")
			compare_position(game, rules, view, 0); game.dispose()
		var decks := [[uid, uid, basic], [basic]]
		for deck: Array in decks:
			while deck.size() < 60: deck.append(fire)
		var invalid: RefCounted = ClassDB.instantiate("PtcgBattle")
		var rejected: Dictionary = JSON.parse_string(invalid.call("command", JSON.stringify(wire_integers({"kind": "start", "config": {"schema": 2, "rules": rules, "initial": {"ordered_decks": decks, "first_side": 0}}}))))
		check(rejected.status == "error", "opening deck validation permits at most one Prism Star with the same name")
	print("RUST_PRISM_STAR_ZONES_PASS cases=18")

func check_prism_star_effects(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var fighting := "CSM1DC_FIG"
	var dark := "CSM1DC_DAR"
	var basic := "CSM1DC_028"
	var princess := "CSM1cC_055"
	var defender := "CSM1aC_090"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"name": "two heads", "uid": "CSM1bC_087", "energy": [dark, dark, dark, dark], "seed": 0, "damage": 120, "flips": 2},
		{"name": "heads then tails", "uid": "CSM1bC_087", "energy": [dark, dark, dark, dark], "seed": 1, "damage": 120, "flips": 2, "asleep": true},
		{"name": "tails then heads", "uid": "CSM1bC_087", "energy": [dark, dark, dark, dark], "seed": 2, "damage": 120, "flips": 2, "asleep": true},
		{"name": "First Law", "uid": "CSM1bC_087", "energy": [dark, dark, dark, dark], "defender": "CSM1bC_113", "damage": 120, "flips": 0},
		{"name": "Princess's Cheers", "uid": "CSM1DC_142", "energy": [fire], "bench": [princess], "damage": 30},
		{"name": "non-Fighting attacker", "uid": basic, "energy": [fire], "bench": [princess], "damage": 20},
		{"name": "Diamond Rain", "uid": princess, "energy": [fighting, fighting, fighting], "bench": [basic, basic], "damage": 90, "heal": true},
		{"name": "Infinity", "uid": "CSM1aC_023", "energy": [fire, fire], "discard": [fire, basic, "CSM1DC_324", dark], "damage": 80, "recycle": true},
		{"name": "Infinity with no Basic Energy", "uid": "CSM1aC_023", "energy": [fire, fire], "discard": [basic, "CSM1DC_324"], "damage": 0, "recycle": true},
	]
	for test: Dictionary in cases:
		var own_bench: Array = []
		for uid: String in test.get("bench", []):
			own_bench.append({"uid": uid, "damage": 40 if own_bench.is_empty() else 10, "energy": []})
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "seed": test.get("seed", 0), "players": [
			{"active": {"uid": test.uid, "damage": 40 if test.get("heal", false) else 0, "energy": test.energy},
				"bench": own_bench, "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": test.get("discard", [])},
			{"active": {"uid": test.get("defender", defender), "damage": 0, "energy": []},
				"bench": [], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot uses the Prism Star effect: " + test.name)
		var view := native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(view.board[1].active.damage == test.damage, test.name + " deals the printed damage with weakness and modifiers")
		if test.has("flips"):
			check(view.random_events == test.flips, test.name + " consumes the expected number of sleep checks")
			check(view.board[1].active.get("conditions", {}).get("movement") == ("asleep" if test.get("asleep", false) else null), test.name + " leaves the expected sleep state")
		if test.get("heal", false):
			check(view.board[0].active.damage == 40 and view.board[0].bench[0].damage == 10 and view.board[0].bench[1].damage == 0, "Diamond Rain heals up to 30 from each Benched Pokémon")
		if test.get("recycle", false):
			check(view.board[0].discard == [basic, "CSM1DC_324"] and view.board[0].deck_count == (5 if test.damage > 0 else 3), "Infinity recycles only Basic Energy")
			check(view.random_events == 1, "Infinity shuffles once, including with no Basic Energy to return")
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), test.name + " agrees on the random stream")
		compare_position(game, rules, view, 0)
		if test.get("asleep", false):
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Dark Slumber survives checkpoint replay")
			check(game.act("end", 1), "Godot checks Dark Slumber again")
			view = native_act(resumed, 1, {"kind": "end"})
			check(view.random_events == 4, "Dark Slumber still requires two flips after restoring")
			compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_PRISM_STAR_EFFECTS_PASS cases=", cases.size())

func check_black_market(rules: Dictionary) -> void:
	var market := "CSM1bC_148"
	var fire := "CSM1DC_FIR"
	var dark := "CSM1DC_DAR"
	var rainbow := "CSM1aC_151"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"target": "CSM1DC_148", "energy": dark, "damage": 0, "prizes": 0},
		{"target": "CSM1DC_162", "energy": dark, "damage": 110, "prizes": 1},
		{"target": "CSM1DC_162", "energy": fire, "damage": 110, "prizes": 2},
		{"target": "CSM1DC_148", "energy": rainbow, "damage": 0, "prizes": 0},
		{"target": "CSM1DC_028", "energy": dark, "damage": 0, "prizes": 1},
	]
	for test: Dictionary in cases:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1cC_115", "damage": 0, "energy": [double, double]}, "bench": [],
				"hand": [market], "deck": [fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
			{"active": {"uid": test.target, "damage": test.damage, "energy": [test.energy]},
				"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}],
				"hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_play_stadium", 0, find_hand(game.gsm.game_state.players[0], market)), "Godot plays Black Market")
		native_act(native, 0, {"kind": "play_stadium", "uid": market})
		check(game.act("declare_attack", 0, 0), "Godot knocks out the Black Market target")
		var view := native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		var godot_phase := phase_view(game, 0)
		check((godot_phase.kind == "promote" if test.prizes == 0 else godot_phase.kind == "take_prize" and godot_phase.remaining == test.prizes),
			"Black Market applies the printed prize reduction in Godot: " + str(test))
		check((view.phase.kind == "promote" if test.prizes == 0 else view.phase.kind == "take_prize" and view.phase.remaining == test.prizes),
			"Black Market applies the printed prize reduction in Rust: " + str(test))
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_BLACK_MARKET_PASS cases=", cases.size())

func check_life_forest(rules: Dictionary) -> void:
	var forest := "CSM1bC_149"
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
		{"active": {"uid": "CSM1DC_003", "damage": 80, "energy": [], "conditions": {"poisoned": true}},
			"bench": [{"uid": "CSM1DC_001", "damage": 20, "energy": []}, {"uid": "CSM1DC_028", "damage": 20, "energy": []}],
			"hand": [forest], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		{"active": {"uid": "CSM1DC_001", "damage": 20, "energy": [], "conditions": {"burned": true}}, "bench": [],
			"hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
	]}
	var game := reference_dealt(initial, records)
	var state := game.gsm.game_state
	state.players[0].active_pokemon.set_status("poisoned", true)
	state.players[1].active_pokemon.set_status("burned", true)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	check(game.act("declare_play_stadium", 0, find_hand(state.players[0], forest)), "Godot plays Life Forest")
	var view := native_act(native, 0, {"kind": "play_stadium", "uid": forest})
	check(game.act("declare_stadium", 0), "Godot opens Life Forest")
	view = native_act(native, 0, {"kind": "use_stadium"})
	check(view.phase.kind == "healing_target" and view.healing.targets.size() == 2 and game.interaction.current_step().items.size() == 2,
		"Life Forest offers only damaged or affected Grass Pokémon")
	check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels Life Forest")
	view = native_act(native, 0, {"kind": "cancel_healing"})
	check(view.legal_actions.has({"kind": "use_stadium"}), "canceling does not spend the Stadium action")
	check(game.act("declare_stadium", 0), "Godot reopens Life Forest")
	view = native_act(native, 0, {"kind": "use_stadium"})
	var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
	var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
	check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Life Forest restores its target selection")
	check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects a Grass Pokémon")
	view = native_act(resumed, 0, {"kind": "choose_healing_target", "target": {"kind": "active"}})
	check(view.board[0].active.damage == 20 and not state.players[0].active_pokemon.has_any_status(), "Life Forest heals 60 and clears all conditions")
	check(not view.legal_actions.has({"kind": "use_stadium"}), "Life Forest is spent for the current turn")
	compare_position(game, rules, view, 0)
	check(game.act("end", 0), "Godot passes the turn")
	view = native_act(resumed, 0, {"kind": "end"})
	check(game.act("declare_stadium", 1), "the opponent may use Life Forest on their turn")
	view = native_act(resumed, 1, {"kind": "use_stadium"})
	check(game.act("effect_choice", 1, game.interaction.token, null, [0]), "the opponent chooses their Grass Pokémon")
	view = native_act(resumed, 1, {"kind": "choose_healing_target", "target": {"kind": "active"}})
	check(view.board[1].active.damage == 0 and not state.players[1].active_pokemon.has_any_status(), "the opponent receives the same healing and condition cure")
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_LIFE_FOREST_PASS")

func check_bonnie(rules: Dictionary) -> void:
	var bonnie := "CSM1cC_145"
	var normal_stadium := "CSM1aC_149"
	var prism_stadium := "CSM1aC_148"
	var fire := "CSM1DC_FIR"
	var fighting := "CSM1DC_FIG"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [["", "CSM1cC_054"], [prism_stadium, "CSM1cC_054"], [normal_stadium, "CSM1cC_115"], [normal_stadium, "CSM1cC_054"]]:
		var stadium: String = test[0]
		var pokemon: String = test[1]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "gx_used": [true, false], "players": [
			{"active": {"uid": pokemon, "damage": 0, "energy": [fighting, fighting, double]}, "bench": [],
				"hand": [bonnie] + ([stadium] if stadium != "" else []), "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1cC_035", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		game.gsm.gx_used = [true, false]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if stadium != "":
			check(game.act("declare_play_stadium", 0, find_hand(game.gsm.game_state.players[0], stadium)), "Godot plays Bonnie's Stadium")
			view = native_act(native, 0, {"kind": "play_stadium", "uid": stadium})
		var legal := stadium == normal_stadium
		check(game.can_train(0, find_hand(game.gsm.game_state.players[0], bonnie)) == legal, "Bonnie requires a Stadium that Supporters can affect")
		check(view.legal_actions.has({"kind": "play_trainer", "uid": bonnie, "target": null}) == legal, "Rust applies Bonnie's Stadium restriction")
		if legal:
			check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], bonnie)), "Godot plays Bonnie")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": bonnie, "target": null})
			check(view.get("stadium") == null and view.board[0].discard == [normal_stadium, bonnie], "Bonnie discards both cards in order")
			var gx_allowed: bool = pokemon == "CSM1cC_054"
			check(game.gsm.can_use_attack(0, 2) == gx_allowed, "Bonnie only lets Zygarde GX use another GX attack")
			check(view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "attack" and action.index == 2) == gx_allowed,
				"Rust limits Bonnie's GX permission to Zygarde GX")
			if gx_allowed:
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Bonnie's permission survives checkpoint replay")
				check(game.act("declare_attack", 0, 2), "Godot allows the repeated GX attack")
				view = native_act(resumed, 0, {"kind": "attack", "index": 2, "target": {"kind": "active"}})
				check(view.board[1].active.damage == 150 and view.gx_used[0], "the repeated GX attack resolves and retains GX usage")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_BONNIE_PASS cases=4")

func check_nanu(rules: Dictionary) -> void:
	var nanu := "CSM1DC_282"
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var houndour := "CSM1DC_148"
	var darkrai := "CSM1DC_154"
	var tool := "CSM1DC_271"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for knockout: bool in [false, true]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_073", "damage": 80 if knockout else 20, "energy": [water],
				"underneath": ["CSM1DC_071", "CSM1DC_072"], "tool": tool, "conditions": {"poisoned": true}},
				"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": [nanu],
				"deck": [fire, fire, fire], "prizes": [fire, fire], "discard": [fire, houndour, "CSM1DC_072", darkrai]},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		for index in initial.players[0].active.underneath.size():
			own.active_pokemon.pokemon_stack.insert(index, CardInstance.create(records[initial.players[0].active.underneath[index]], 0))
		own.active_pokemon.attached_tool = CardInstance.create(records[tool], 0)
		own.active_pokemon.set_status("poisoned", true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_trainer", 0, find_hand(own, nanu)), "Godot opens Nanu's field choice")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": nanu, "target": null})
		check(view.phase.kind == "nanu_target" and view.nanu.targets.size() == 2, "Nanu offers both field Pokémon")
		check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels Nanu before choosing")
		view = native_act(native, 0, {"kind": "cancel_trainer"})
		check(view.legal_actions.has({"kind": "play_trainer", "uid": nanu, "target": null}), "canceling Nanu preserves the Supporter opportunity")
		check(game.act("declare_trainer", 0, find_hand(own, nanu)), "Godot reopens Nanu")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": nanu, "target": null})
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the evolved active Pokémon")
		view = native_act(native, 0, {"kind": "choose_nanu_target", "target": {"kind": "active"}})
		check(normalized(view.nanu.eligible) == normalized([1, 3]) and not game.interaction.can_cancel(), "Nanu offers only Dark Basic cards and commits after the target choice: %s, cancel=%s" % [view.nanu.eligible, game.interaction.can_cancel()])
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Nanu restores the selected field Pokémon")
		var chosen := 0 if knockout else 1
		check(game.act("effect_choice", 0, game.interaction.token, null, [chosen]), "Godot selects the physical replacement from discard")
		view = native_act(resumed, 0, {"kind": "choose_nanu_replacement", "index": 1 if knockout else 3})
		if knockout:
			check(view.phase.kind == "take_prize" and view.actor == 1, "a replacement whose HP is exhausted is knocked out immediately")
		else:
			check(view.board[0].active.uid == darkrai and view.board[0].active.damage == 20 and view.board[0].active.energy == [water]
				and own.active_pokemon.has_any_status() and not view.board[0].active.has("underneath"), "Nanu preserves damage, Energy and status while discarding the old stack")
			check(view.board[0].discard == [fire, houndour, "CSM1DC_072", "CSM1DC_071", "CSM1DC_072", "CSM1DC_073", nanu], "Nanu discards the complete old stack in order")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_NANU_PASS cases=2")

func check_legacy_nanu(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var nanu := "CSM1DC_282"
	var ball := "CSM1DC_249"
	var dark := "CSM1DC_148"
	var own_deck := {"CSM1DC_028": 4, dark: 4, nanu: 4, ball: 4, fire: 44}
	var enemy_deck := {"CSM1DC_028": 4, fire: 56}
	var found := false
	for seed_value in 256:
		var game := Match.new(spec, false, own_deck, {"deck": own_deck, "opponent": enemy_deck, "seed": seed_value, "actions": []})
		var state := game.gsm.game_state
		var chooser: int = game.gsm.get_pending_decision_snapshot().owner_player_index
		check(game.act("first", chooser, chooser == 0), "Godot chooses the Nanu fixture's first player")
		var pending := game.gsm.get_pending_decision_snapshot()
		if pending.get("kind") == "mulligan_extra_draw": check(game.act("bonus", int(pending.owner_player_index), 0), "Godot declines the Nanu fixture bonus")
		var own := state.players[0]
		if find_hand(own, "CSM1DC_028") == null or find_hand(own, dark) == null or find_hand(own, nanu) == null or find_hand(own, ball) == null or find_hand(own, fire) == null:
			game.dispose(); continue
		check(game.act("lead", 0, find_hand(own, "CSM1DC_028")), "Godot places the Nanu fixture starter")
		var enemy_basic: CardInstance
		for card: CardInstance in state.players[1].hand:
			if card.is_basic_pokemon(): enemy_basic = card; break
		check(game.act("lead", 1, enemy_basic) and game.act("ready", 1), "Godot starts the Nanu fixture")
		check(game.act("declare_trainer", 0, find_hand(own, ball)), "Godot opens Ultra Ball")
		var items: Array = game.interaction.current_step().items
		var payment := [items.find(find_hand(own, dark)), items.find(find_hand(own, fire))]
		check(game.act("effect_choice", 0, game.interaction.token, null, payment), "Godot discards a Dark Basic as the Ultra Ball cost")
		check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot completes Ultra Ball's search")
		check(game.act("end", 0) and game.act("end", 1), "Godot reaches the next turn")
		check(game.act("declare_trainer", 0, find_hand(own, nanu)), "Godot logs Nanu's declaration")
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var import_log := func() -> Dictionary:
			return command(native, {"kind": "restore_legacy", "rules": rules,
				"save": {"seed": seed_value, "deck": own_deck, "opponent": enemy_deck, "actions": game.journal}})
		var view: Dictionary = import_log.call()
		check(view.phase.kind == "nanu_target", "the legacy log restores Nanu's field choice")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot logs Nanu's chosen field Pokémon")
		view = import_log.call()
		check(view.phase.kind == "nanu_replacement", "the legacy log restores Nanu's discard choice")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot logs Nanu's replacement")
		view = import_log.call()
		check(view.board[0].active.uid == dark, "the legacy log restores the Dark Basic replacement")
		compare_position(game, rules, view, 0)
		found = true
		game.dispose()
		break
	check(found, "a deterministic seed exercises Nanu's legacy interaction")
	print("RUST_LEGACY_NANU_PASS")

func check_lusamine(rules: Dictionary) -> void:
	var lusamine := "CSM1aC_145"
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[2, "CSM1bC_042"], [4, "CSM1bC_042"], [3, "CSM1DC_154"], [3, "CSM1bC_042"]]:
		var prizes: Array = []; prizes.resize(test[0]); prizes.fill(fire)
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": test[1], "damage": 0, "energy": []}, "bench": [], "hand": [lusamine],
				"deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": [fire]}, "bench": [], "hand": [],
				"deck": [fire, fire, fire], "prizes": prizes, "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var legal: bool = test[0] == 3
		check(game.can_train(0, find_hand(game.gsm.game_state.players[0], lusamine)) == legal, "Lusamine requires exactly three opponent prizes")
		check(view.legal_actions.has({"kind": "play_trainer", "uid": lusamine, "target": null}) == legal, "Rust applies Lusamine's prize restriction")
		if legal:
			check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], lusamine)), "Godot plays Lusamine")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": lusamine, "target": null})
			check(view.board[0].lost == [lusamine], "the Prism Star Supporter enters the Lost Zone")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Lusamine's delayed protection survives a checkpoint")
			check(game.act("end", 0), "Godot passes to the opponent")
			view = native_act(resumed, 0, {"kind": "end"})
			check(game.act("declare_attack", 1, 0), "Godot attacks into Lusamine")
			view = native_act(resumed, 1, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			check(view.board[0].active.damage == (0 if test[1] == "CSM1bC_042" else 10), "Lusamine protects Ultra Beasts and leaves other Pokémon exposed")
			compare_position(game, rules, view, 0)
			if test[1] == "CSM1bC_042":
				check(game.act("end", 0), "Godot passes after the protected turn")
				view = native_act(resumed, 0, {"kind": "end"})
				check(game.act("declare_attack", 1, 0), "Godot attacks after the protection expires")
				view = native_act(resumed, 1, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
				check(view.board[0].active.damage == 20, "the protection expires after one opposing turn")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_LUSAMINE_PASS cases=4")

func check_field_evolution_attack(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var fairy := "CSM1DC_FAI"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["choose", "decline", "no_match"]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1cC_086", "damage": 0, "energy": [fairy]},
				"bench": [{"uid": "CSM1DC_028", "damage": 20, "energy": [fire]}, {"uid": "CSM1DC_028", "damage": 10, "energy": []}],
				"hand": [], "deck": [fire, "CSM1DC_002", "CSM1DC_029" if mode != "no_match" else fire, fire],
				"prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot declares Diancie's field evolution search")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		var expected := [2] if mode != "no_match" else []
		check(normalized(view.zone.eligible) == normalized(expected) and game.interaction.current_step().items.size() == expected.size(),
			"the search offers only cards that evolve a Pokémon on the field")
		if mode == "choose": view = native_act(native, 0, {"kind": "select_zone", "index": 2})
		check(game.act("effect_choice", 0, game.interaction.token, null, [0] if mode == "choose" else []), "Godot confirms the evolution search")
		view = native_act(native, 0, {"kind": "confirm_zone"})
		if mode == "choose":
			check(view.phase.kind == "zone_target" and view.legal_actions.size() == 2 and game.interaction.current_step().items.size() == 2,
				"both matching field Pokémon can evolve")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the pending evolution target survives a checkpoint")
			check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot evolves the second Charmander")
			view = native_act(resumed, 0, {"kind": "assign_zone", "target": {"kind": "bench", "index": 1}})
			check(view.board[0].bench[1].uid == "CSM1DC_029" and view.board[0].bench[1].damage == 10
				and view.board[0].bench[1].underneath == ["CSM1DC_028"], "the chosen Pokémon evolves and retains its damage and stack")
		else:
			check(view.board[0].bench[0].uid == "CSM1DC_028", "an empty search leaves the field unchanged")
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "the field evolution search shuffles identically")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_FIELD_EVOLUTION_ATTACK_PASS cases=3")

func check_guzzlord_gx(rules: Dictionary) -> void:
	var guzzlord := "CSM1bC_100"
	var dark := "CSM1DC_DAR"
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var double := "CSM1DC_324"
	var market := "CSM1bC_148"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
		{"active": {"uid": guzzlord, "damage": 0, "energy": [dark]}, "bench": [], "hand": [],
			"deck": [fire, "CSM1DC_148", double, market, water, fire], "prizes": [fire, fire], "discard": []},
		{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
			"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
	]}
	var game := reference_dealt(initial, records)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	check(game.act("declare_attack", 0, 0), "Godot uses Guzzlord's energy acceleration")
	var view := native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
	check(normalized(view.board[0].active.energy) == normalized([dark, fire, double, water])
		and view.board[0].discard == ["CSM1DC_148"] and view.board[0].lost == [market],
		"Guzzlord attaches all revealed Energy and discards the remaining cards, respecting Prism Star")
	compare_position(game, rules, view, 0)
	game.dispose()
	for test: Array in [["CSM1DC_148", 0, false, false, 3], ["CSM1DC_162", 80, false, false, 4],
		["CSM1DC_162", 80, true, false, 3], ["CSM1DC_162", 70, false, true, 2]]:
		initial = {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": guzzlord, "damage": 0, "energy": [dark, dark, dark, dark, dark]}, "bench": [],
				"hand": [market] if test[2] else [], "deck": [fire, fire, fire], "prizes": [fire, fire, fire, fire], "discard": []},
			{"active": {"uid": test[0], "damage": test[1], "energy": [dark], "conditions": {"poisoned": true} if test[3] else {}},
				"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": [],
				"deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		game = reference_dealt(initial, records)
		if test[3]: game.gsm.game_state.players[1].active_pokemon.set_status("poisoned", true)
		native = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if test[2]:
			check(game.act("declare_play_stadium", 0, find_hand(game.gsm.game_state.players[0], market)), "Godot plays Black Market")
			native_act(native, 0, {"kind": "play_stadium", "uid": market})
		check(game.act("declare_attack", 0, 2), "Godot uses Guzzlord GX")
		view = native_act(native, 0, {"kind": "attack", "index": 2, "target": {"kind": "active"}})
		check(phase_view(game, 0).get("remaining") == test[4], "Godot awards the correct prizes for GX damage and checkup: %s actual=%s" % [test, phase_view(game, 0)])
		check(view.phase.kind == "take_prize" and view.phase.remaining == test[4], "Rust awards the correct prizes for GX damage and checkup")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_GUZZLORD_GX_PASS cases=5")

func check_suicune_shuffle(rules: Dictionary) -> void:
	var suicune := "CSM1cC_021"
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var tool := "CSM1DC_271"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["active", "bench", "suppressed"]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": suicune if mode == "active" else "CSM1DC_028", "damage": 0, "energy": []},
				"bench": [{"uid": suicune, "damage": 40, "energy": [water], "tool": tool}] if mode != "active" else [],
				"hand": [], "deck": [fire, water, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1cC_026" if mode == "suppressed" else "CSM1DC_028", "damage": 0, "energy": []},
				"bench": [], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		if mode != "active": own.bench[0].attached_tool = CardInstance.create(records[tool], 0)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var source := {"kind": "active"} if mode == "active" else {"kind": "bench", "index": 0}
		var slot := select_slot(own, source)
		check(game.gsm.effect_processor.can_use_ability(slot, game.gsm.game_state, 0) == (mode == "bench"), "Suicune's ability requires the bench and remains subject to suppression")
		if mode == "bench":
			check(game.act("declare_ability", 0, 0, slot), "Godot uses Suicune's Phantom Winds")
			view = native_act(native, 0, {"kind": "activate_ability", "source": source, "index": 0})
			check(view.board[0].bench.is_empty() and view.board[0].deck_count == 6 and view.random_events == 1,
				"Suicune and its Energy and Tool return to the deck, then shuffle once")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Suicune's shuffle survives checkpoint replay")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_SUICUNE_SHUFFLE_PASS cases=3")

func check_oricorio_energy_discard(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var dark := "CSM1DC_DAR"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["both", "none", "shield"]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_047", "damage": 0, "energy": [fire, fire, double]}, "bench": [],
				"hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1bC_113" if mode == "shield" else "CSM1DC_028", "damage": 0, "energy": [] if mode == "none" else [dark, double]},
				"bench": [], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 1), "Godot opens Oricorio's first Energy choice")
		view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		check(game.interaction.current_step().id == "a_discard_own_energy" and view.phase.kind == "dual_energy_own", "Oricorio chooses its own Energy first")
		check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels before choosing Energy")
		view = native_act(native, 0, {"kind": "cancel_attack"})
		check(game.act("declare_attack", 0, 1), "Godot reopens the Energy choices")
		view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		check(game.act("effect_choice", 0, game.interaction.token, null, [2]), "Godot chooses its physical Double Colorless Energy")
		view = native_act(native, 0, {"kind": "choose_dual_energy", "index": 2})
		if mode != "none":
			check(view.phase.kind == "dual_energy_opponent" and game.interaction.current_step().id == "a_discard_opponent_energy", "Oricorio then chooses an opposing Energy")
			check(not game.interaction.can_cancel() and not view.legal_actions.has({"kind": "cancel_attack"}), "the second Energy choice cannot undo the first choice")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "both-stage Energy choices survive a checkpoint")
			check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot chooses the opponent's Double Colorless Energy")
			view = native_act(resumed, 0, {"kind": "choose_dual_energy", "index": 1})
		check(view.board[0].active.energy == [fire, fire] and view.board[0].discard == [double], "Oricorio discards the selected Energy from itself")
		check(normalized(view.board[1].active.energy) == normalized([] if mode == "none" else [dark, double] if mode == "shield" else [dark]),
			"the opponent's selected Energy is discarded unless attack effects are prevented")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ORICORIO_ENERGY_DISCARD_PASS cases=3")

func check_legacy_oricorio(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var bird := "CSM1DC_047"
	var own_deck := {bird: 4, fire: 56}
	var enemy_deck := {"CSM1DC_028": 4, fire: 56}
	var seed_value := 18
	var game := Match.new(spec, false, own_deck, {"deck": own_deck, "opponent": enemy_deck, "seed": seed_value, "actions": []})
	var state := game.gsm.game_state
	var chooser: int = game.gsm.get_pending_decision_snapshot().owner_player_index
	check(game.act("first", chooser, chooser == 0), "Godot chooses the Oricorio fixture's first player")
	var pending := game.gsm.get_pending_decision_snapshot()
	if pending.get("kind") == "mulligan_extra_draw": check(game.act("bonus", int(pending.owner_player_index), 0), "Godot declines the Oricorio fixture bonus")
	for side in 2:
		var basic: CardInstance
		for card: CardInstance in state.players[side].hand:
			if card.is_basic_pokemon(): basic = card; break
		check(game.act("lead", side, basic), "Godot places the Oricorio fixture's starter")
	check(game.act("ready", 1), "Godot starts the Oricorio fixture")
	check(game.act("attach", 0, find_hand(state.players[0], fire), state.players[0].active_pokemon), "Godot attaches Oricorio's first Energy")
	check(game.act("end", 0), "Godot passes to the opponent")
	check(game.act("attach", 1, find_hand(state.players[1], fire), state.players[1].active_pokemon), "Godot attaches the opposing Energy")
	check(game.act("end", 1), "Godot passes back to Oricorio")
	check(game.act("attach", 0, find_hand(state.players[0], fire), state.players[0].active_pokemon), "Godot attaches Oricorio's second Energy")
	check(game.act("declare_attack", 0, 1), "Godot logs Oricorio's attack")
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var import_log := func() -> Dictionary:
		return command(native, {"kind": "restore_legacy", "rules": rules,
			"save": {"seed": seed_value, "deck": own_deck, "opponent": enemy_deck, "actions": game.journal}})
	var view: Dictionary = import_log.call()
	check(view.phase.kind == "dual_energy_own", "the legacy log restores Oricorio's first Energy choice")
	check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot logs its chosen Energy")
	view = import_log.call()
	check(view.phase.kind == "dual_energy_opponent", "the legacy log restores the opposing Energy choice")
	check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot logs the opposing Energy choice")
	view = import_log.call()
	check(view.board[0].active.energy == [fire] and view.board[1].active.energy.is_empty(), "the legacy log restores both Energy discards")
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_LEGACY_ORICORIO_PASS")

func check_charm_ability(rules: Dictionary) -> void:
	var lele := "CSM1cC_094"
	var charm := "CSM1cC_133"
	var band := "CSM1DC_269"
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[charm, false, false], [charm, true, false], [charm, true, true], [band, false, false]]:
		var in_bench: bool = test[1]
		var use: bool = test[2]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_028" if in_bench else lele, "damage": 0, "energy": []},
				"bench": [{"uid": lele, "damage": 0, "energy": []}] if in_bench else [],
				"hand": [test[0]], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var own := game.gsm.game_state.players[0]
		check(game.act("declare_tool", 0, find_hand(own, test[0])), "Godot opens the Tool target choice")
		check(game.act("effect_choice", 0, game.interaction.token, null, [1 if in_bench else 0]), "Godot attaches the Tool to Tapu Lele")
		var source := {"kind": "bench", "index": 0} if in_bench else {"kind": "active"}
		view = native_act(native, 0, {"kind": "attach_tool", "uid": test[0], "target": source})
		if test[0] == charm:
			check(view.phase.kind == "bench_ability_choice" and game.interaction.current_step().id == "a_trigger_use", "Fairy Charm offers the optional ability")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the Charm trigger survives a checkpoint")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0 if use else 1]), "Godot chooses whether to confuse the opponent")
			view = native_act(resumed, 0, {"kind": "choose_bench_ability", "use_ability": use})
			check((view.board[1].active.get("conditions", {}).get("movement") == "confused") == use, "the Charm ability confuses only when accepted")
		else:
			check(view.phase.kind == "main" and game.interaction == null, "an unrelated Tool does not trigger the ability")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_CHARM_ABILITY_PASS cases=4")

func check_optional_stadium_attack(rules: Dictionary) -> void:
	var durant := "CSM1aC_084"
	var fire := "CSM1DC_FIR"
	var tower := "CSM1aC_149"
	var prism := "CSM1bC_149"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [["", false], [tower, false], [tower, true], [prism, true]]:
		var stadium: String = test[0]
		var discard: bool = test[1]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": durant, "damage": 0, "energy": [fire]}, "bench": [],
				"hand": [stadium] if stadium != "" else [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if stadium != "":
			check(game.act("declare_play_stadium", 0, find_hand(game.gsm.game_state.players[0], stadium)), "Godot plays the Stadium for Durant")
			view = native_act(native, 0, {"kind": "play_stadium", "uid": stadium})
		check(game.act("declare_attack", 0, 0), "Godot declares Durant's optional Stadium attack")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		if stadium != "":
			check(game.interaction.current_step().id == "a_discard_stadium" and view.phase.kind == "optional_stadium", "both engines offer the Stadium choice")
			check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels before committing the Stadium choice")
			view = native_act(native, 0, {"kind": "cancel_attack"})
			check(game.act("declare_attack", 0, 0), "Godot declares Durant's attack again")
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the optional Stadium choice survives a checkpoint")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0] if discard else []), "Godot resolves the Stadium choice")
			view = native_act(resumed, 0, {"kind": "choose_optional_stadium", "discard": discard})
		check(view.board[1].active.damage == 20, "Durant deals its printed damage")
		check((view.get("stadium") == null) == (stadium == "" or discard), "only the chosen Stadium is discarded")
		if discard: check((view.board[0].lost == [prism] if stadium == prism else view.board[0].discard == [tower]), "a removed Prism Star Stadium goes to the Lost Zone")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_OPTIONAL_STADIUM_ATTACK_PASS cases=4")

func check_celesteela_prizes(rules: Dictionary) -> void:
	var celesteela := "CSM1DC_179"
	var fire := "CSM1DC_FIR"
	var metal := "CSM1DC_MET"
	var double := "CSM1DC_324"
	var ball := "CSM1aC_119"
	var rotom := "CSM1DC_265"
	var gladion := "CSM1DC_283"
	var beast := "CSM1bC_042"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
		{"active": {"uid": celesteela, "damage": 0, "energy": [metal, double, fire]}, "bench": [],
			"hand": [ball, rotom, gladion], "deck": [fire, beast, metal, fire], "prizes": [fire, beast, metal], "discard": []},
		{"active": {"uid": "CSM1cC_035", "damage": 0, "energy": []}, "bench": [], "hand": [],
			"deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
	]}
	var game := reference_dealt(initial, records)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	check(not view.has("public_prizes"), "hidden prizes remain private before Celesteela's attack")
	check(game.act("declare_attack", 0, 2), "Godot uses Celesteela's GX attack")
	view = native_act(native, 0, {"kind": "attack", "index": 2, "target": {"kind": "active"}})
	check(normalized(view.public_prizes[0]) == normalized([fire, beast, metal]) and view.public_prizes[1] == null,
		"Celesteela reveals all of its owner's prize identities to both players")
	check(game.gsm.game_state.players[0].prizes.all(func(card: CardInstance) -> bool: return card.face_up), "Godot reveals the same prize cards")
	var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
	var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
	check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "revealed prizes survive a checkpoint")
	compare_position(game, rules, view, 0)
	check(game.act("end", 1), "Godot passes back to Celesteela's owner")
	view = native_act(resumed, 1, {"kind": "end"})
	check(not game.can_train(0, find_hand(game.gsm.game_state.players[0], ball))
		and not view.legal_actions.has({"kind": "play_trainer", "uid": ball, "target": null}), "Beast Ball cannot inspect already revealed prizes")
	check(not game.can_train(0, find_hand(game.gsm.game_state.players[0], gladion))
		and not view.legal_actions.has({"kind": "play_trainer", "uid": gladion, "target": null}), "Gladion also requires a facedown prize")
	check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], rotom)), "Godot resets the revealed prize cards with Rotom Dex")
	view = native_act(resumed, 0, {"kind": "play_trainer", "uid": rotom, "target": null})
	var public_cards: Array = game.gsm.game_state.players[0].prizes.map(func(card: CardInstance) -> String: return card.card_data.get_uid())
	check(game.gsm.game_state.players[0].prizes.all(func(card: CardInstance) -> bool: return card.face_up)
		and normalized(view.public_prizes[0]) == normalized(public_cards), "new Rotom Dex prizes stay face up")
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_CELESTEELA_PRIZES_PASS")

func check_porygon_prize_peek(rules: Dictionary) -> void:
	var porygon := "CSM1aC_110"
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var ball := "CSM1aC_119"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
		{"active": {"uid": porygon, "damage": 0, "energy": [fire]}, "bench": [], "hand": [],
			"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
			"deck": [fire, fire], "prizes": [fire, ball, water], "discard": []},
	]}
	var game := reference_dealt(initial, records)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	check(game.act("declare_attack", 0, 0), "Godot opens Porygon's prize selection")
	view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
	check(view.phase.kind == "prize_peek_choice" and not view.prize_peek.has("card")
		and normalized(view.prize_peek.eligible) == normalized([0, 1, 2]), "hidden prize identities are private before the choice")
	check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot chooses the opponent's second prize")
	view = native_act(native, 0, {"kind": "choose_peek_prize", "slot": 1})
	check(view.phase.kind == "prize_peek_confirm" and view.prize_peek.card == ball
		and game.interaction.current_step().id == "a_prize_reveal", "only the chosen prize is privately revealed")
	var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
	var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
	check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the private inspection survives a checkpoint")
	check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot acknowledges the inspected prize")
	view = native_act(resumed, 0, {"kind": "confirm_peek_prize"})
	check(not view.has("prize_peek") and not view.has("public_prizes") and view.board[1].prizes_remaining == 3,
		"Porygon returns the prize face down without moving it")
	compare_position(game, rules, view, 0)
	game.dispose()
	var switch_item := "CSM1DC_257"
	initial = {"acting_side": 1, "first_side": 1, "turn": 5, "players": [
		{"active": {"uid": "CSM1cC_035", "damage": 0, "energy": []},
			"bench": [{"uid": porygon, "damage": 0, "energy": [fire]}], "hand": [switch_item],
			"deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		{"active": {"uid": "CSM1DC_179", "damage": 0, "energy": ["CSM1DC_MET", "CSM1DC_324", fire]},
			"bench": [], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, ball, water], "discard": []},
	]}
	game = reference_dealt(initial, records)
	native = ClassDB.instantiate("PtcgBattle")
	command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	check(game.act("declare_attack", 1, 2), "Godot reveals Celesteela's prizes before Porygon's turn")
	view = native_act(native, 1, {"kind": "attack", "index": 2, "target": {"kind": "active"}})
	check(game.act("trainer", 0, find_hand(game.gsm.game_state.players[0], switch_item), game.gsm.game_state.players[0].bench[0]), "Godot switches Porygon into the active slot")
	view = native_act(native, 0, {"kind": "switch", "item": switch_item, "bench": 0})
	check(game.act("declare_attack", 0, 0), "Godot uses Porygon's attack when all opposing prizes are face up")
	view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
	check(game.interaction == null and view.phase.kind == "main" and view.actor == 1,
		"Porygon skips inspection when there are no facedown prizes")
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_PORYGON_PRIZE_PEEK_PASS")

func check_legacy_porygon_peek(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var bird := "CSM1aC_110"
	var own_deck := {bird: 4, fire: 56}
	var enemy_deck := {"CSM1DC_028": 4, fire: 56}
	var seed_value := 18
	var game := Match.new(spec, false, own_deck, {"deck": own_deck, "opponent": enemy_deck, "seed": seed_value, "actions": []})
	var state := game.gsm.game_state
	var chooser: int = game.gsm.get_pending_decision_snapshot().owner_player_index
	check(game.act("first", chooser, chooser == 0), "Godot chooses the Porygon fixture's first player")
	var pending := game.gsm.get_pending_decision_snapshot()
	if pending.get("kind") == "mulligan_extra_draw": check(game.act("bonus", int(pending.owner_player_index), 0), "Godot declines the Porygon fixture bonus")
	for side in 2:
		var basic: CardInstance
		for card: CardInstance in state.players[side].hand:
			if card.is_basic_pokemon(): basic = card; break
		check(game.act("lead", side, basic), "Godot places the Porygon fixture's starter")
	check(game.act("ready", 1), "Godot starts the Porygon fixture")
	check(game.act("attach", 0, find_hand(state.players[0], fire), state.players[0].active_pokemon), "Godot attaches Energy to Porygon")
	check(game.act("end", 0) and game.act("end", 1), "Godot reaches Porygon's attack turn")
	check(game.act("declare_attack", 0, 0), "Godot logs Porygon's prize inspection")
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var import_log := func() -> Dictionary:
		return command(native, {"kind": "restore_legacy", "rules": rules,
			"save": {"seed": seed_value, "deck": own_deck, "opponent": enemy_deck, "actions": game.journal}})
	var view: Dictionary = import_log.call()
	check(view.phase.kind == "prize_peek_choice", "the legacy log restores the prize choice")
	check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot logs the chosen prize")
	view = import_log.call()
	check(view.phase.kind == "prize_peek_confirm" and view.prize_peek.card != null, "the legacy log restores the privately inspected card")
	check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot logs acknowledgement of the inspected card")
	view = import_log.call()
	check(view.phase.kind == "main" and view.actor == 1, "the legacy log completes the inspection and ends the turn")
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_LEGACY_PORYGON_PEEK_PASS")

func check_kartana_prize(rules: Dictionary) -> void:
	var kartana := "CSM1aC_093"
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var metal := "CSM1DC_MET"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for last: bool in [false, true]:
		var prizes := [water] if last else [fire, water, metal]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": kartana, "damage": 0, "energy": [metal]}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": prizes, "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 1), "Godot opens Kartana's prize choice")
		view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		check(view.phase.kind == "attack_prize" and game.interaction.current_step().id == "a_prize_card"
			and view.legal_actions.size() == prizes.size(), "Kartana offers exactly the remaining physical prize slots")
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Kartana's prize choice survives checkpoint replay")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0 if last else 1]), "Godot takes the selected prize")
		view = native_act(resumed, 0, {"kind": "choose_attack_prize", "slot": 0 if last else 1})
		check(view.board[0].hand_count == 1 and view.board[0].prizes_remaining == (0 if last else 2) and view.gx_used[0], "Kartana takes the chosen card and consumes its GX attack")
		check((view.phase.kind == "won") == last, "taking the final prize wins the game")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_KARTANA_PRIZE_PASS cases=2")

func check_gladion(rules: Dictionary) -> void:
	var gladion := "CSM1DC_283"
	var ball := "CSM1aC_119"
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var initial := {"seed": 21, "acting_side": 0, "first_side": 0, "turn": 5, "players": [
		{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [],
			"hand": [gladion, ball, ball, ball], "deck": [fire, fire], "prizes": [fire, water, fire], "discard": []},
		{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
			"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
	]}
	var game := reference_dealt(initial, records)
	var own := game.gsm.game_state.players[0]
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	for _attempt in 2:
		check(game.act("declare_trainer", 0, find_hand(own, ball)), "Godot inspects prizes with Beast Ball")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": ball, "target": null})
		check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot shuffles prizes without exchanging")
		view = native_act(native, 0, {"kind": "choose_beast_prize", "slot": null})
	check(game.act("declare_trainer", 0, find_hand(own, gladion)), "Godot opens Gladion's private prize view")
	view = native_act(native, 0, {"kind": "play_trainer", "uid": gladion, "target": null})
	var layout: Array = own.get_prize_layout().map(func(card: CardInstance) -> String: return card.card_data.get_uid())
	check(view.phase.kind == "gladion_prize" and normalized(view.gladion.slots) == normalized(layout)
		and not game.interaction.can_cancel(), "Gladion reveals the same physical prize layout and commits the choice")
	var selected_slot: int = layout.find(water)
	var ui_items: Array = game.interaction.current_step().items
	var ui_index: int = ui_items.find(own.get_prize_at_slot(selected_slot))
	var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
	var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
	check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Gladion's private choice survives a checkpoint")
	check(game.act("effect_choice", 0, game.interaction.token, null, [ui_index]), "Godot exchanges the selected Water Energy")
	view = native_act(resumed, 0, {"kind": "choose_gladion_prize", "slot": selected_slot})
	check(find_hand(own, water) != null and view.board[0].hand_count == 2 and view.board[0].prizes_remaining == 3,
		"Gladion takes the selected card while replacing it in the prize area")
	check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Gladion shuffles the hidden prizes with the same random stream")
	compare_position(game, rules, view, 0)
	check(game.act("declare_trainer", 0, find_hand(own, ball)), "Godot inspects the shuffled prizes again")
	view = native_act(resumed, 0, {"kind": "play_trainer", "uid": ball, "target": null})
	layout = own.get_prize_layout().map(func(card: CardInstance) -> String: return card.card_data.get_uid())
	check(normalized(view.beast_ball.slots) == normalized(layout) and layout.has(gladion), "the shuffled physical prize layout contains Gladion")
	game.dispose()
	print("RUST_GLADION_PASS")

func check_nihilego_prizes(rules: Dictionary) -> void:
	var nihilego := "CSM1aC_058"
	var fire := "CSM1DC_FIR"
	var psychic := "CSM1DC_PSY"
	var water := "CSM1DC_WAT"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for deck_size: int in [1, 4]:
		var deck := [water, psychic, fire, fire].slice(0, deck_size)
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": nihilego, "damage": 0, "energy": [psychic, psychic, psychic]}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": deck, "prizes": [fire, fire, fire, fire, fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 1), "Godot uses Nihilego's GX attack")
		view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		check(view.board[1].prizes_remaining == 6 + mini(2, deck_size) and view.gx_used[0], "Nihilego adds up to two cards to the opponent's prizes")
		check((view.phase.kind == "won") == (deck_size == 1), "the opponent loses on their next draw if the deck was exhausted")
		compare_position(game, rules, view, 0)
		game.dispose()
	var public_initial := {"acting_side": 1, "first_side": 1, "turn": 5, "players": [
		{"active": {"uid": "CSM1cC_035", "damage": 0, "energy": []},
			"bench": [{"uid": nihilego, "damage": 0, "energy": [psychic, psychic, psychic]}], "hand": ["CSM1DC_257"],
			"deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		{"active": {"uid": "CSM1DC_179", "damage": 0, "energy": ["CSM1DC_MET", "CSM1DC_324", fire]},
			"bench": [], "hand": [], "deck": [water, psychic, fire, fire], "prizes": [fire, water, psychic], "discard": []},
	]}
	var public_game := reference_dealt(public_initial, records)
	var public_native: RefCounted = ClassDB.instantiate("PtcgBattle")
	command(public_native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": public_initial}})
	check(public_game.act("declare_attack", 1, 2), "Godot reveals Celesteela's prizes")
	var public_view := native_act(public_native, 1, {"kind": "attack", "index": 2, "target": {"kind": "active"}})
	check(public_game.act("trainer", 0, find_hand(public_game.gsm.game_state.players[0], "CSM1DC_257"), public_game.gsm.game_state.players[0].bench[0]), "Godot switches Nihilego into the active slot")
	public_view = native_act(public_native, 0, {"kind": "switch", "item": "CSM1DC_257", "bench": 0})
	check(public_game.act("declare_attack", 0, 1), "Godot adds prizes after Celesteela's reveal")
	public_view = native_act(public_native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
	check(normalized(public_view.public_prizes[1]) == normalized([fire, water, psychic, water, psychic]), "new prizes stay face up after Celesteela's reveal")
	check(public_game.gsm.game_state.players[1].prizes.all(func(card: CardInstance) -> bool: return card.face_up), "Godot also reveals the newly added prizes")
	compare_position(public_game, rules, public_view, 0)
	public_game.dispose()
	for use: bool in [false, true]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [nihilego],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("bench", 0, find_hand(game.gsm.game_state.players[0], nihilego)), "Godot benches Nihilego")
		var view := native_act(native, 0, {"kind": "bench", "uid": nihilego})
		check(view.phase.kind == "bench_ability_choice" and game.interaction.current_step().id == "a_trigger_use", "Nihilego offers its entry ability")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0 if use else 1]), "Godot chooses whether to use the entry ability")
		view = native_act(native, 0, {"kind": "choose_bench_ability", "use_ability": use})
		for side in 2:
			check(view.board[side].active.get("conditions", {}).get("poisoned", false) == use
				and (view.board[side].active.get("conditions", {}).get("movement") == "confused") == use,
				"Nihilego applies Poison and Confusion to both active Pokémon when accepted")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_NIHILEGO_PRIZES_PASS cases=5")

func check_legacy_prize_effects(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var metal := "CSM1DC_MET"
	var gladion := "CSM1DC_283"
	var kartana := "CSM1aC_093"
	var enemy_deck := {"CSM1DC_028": 4, fire: 56}
	for mode: String in ["gladion", "kartana"]:
		var own_deck := {"CSM1DC_028": 4, gladion: 4, fire: 52} if mode == "gladion" else {kartana: 4, metal: 56}
		var found := false
		for seed_value in 128:
			var game := Match.new(spec, false, own_deck, {"deck": own_deck, "opponent": enemy_deck, "seed": seed_value, "actions": []})
			var state := game.gsm.game_state
			var chooser: int = game.gsm.get_pending_decision_snapshot().owner_player_index
			check(game.act("first", chooser, chooser == 0), "Godot chooses the prize-effect fixture's first player")
			var pending := game.gsm.get_pending_decision_snapshot()
			if pending.get("kind") == "mulligan_extra_draw": check(game.act("bonus", int(pending.owner_player_index), 0), "Godot declines the prize-effect fixture bonus")
			for side in 2:
				var basic: CardInstance
				for card: CardInstance in state.players[side].hand:
					if card.is_basic_pokemon(): basic = card; break
				check(game.act("lead", side, basic), "Godot places the prize-effect fixture starter")
			check(game.act("ready", 1), "Godot starts the prize-effect fixture")
			if mode == "kartana": check(game.act("attach", 0, find_hand(state.players[0], metal), state.players[0].active_pokemon), "Godot attaches Kartana's Energy")
			check(game.act("end", 0) and game.act("end", 1), "Godot reaches the prize-effect turn")
			if mode == "gladion" and find_hand(state.players[0], gladion) == null: game.dispose(); continue
			if mode == "gladion": check(game.act("declare_trainer", 0, find_hand(state.players[0], gladion)), "Godot logs Gladion's choice")
			else: check(game.act("declare_attack", 0, 1), "Godot logs Kartana's GX attack")
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var import_log := func() -> Dictionary:
				return command(native, {"kind": "restore_legacy", "rules": rules,
					"save": {"seed": seed_value, "deck": own_deck, "opponent": enemy_deck, "actions": game.journal}})
			var view: Dictionary = import_log.call()
			check(view.phase.kind == ("gladion_prize" if mode == "gladion" else "attack_prize"), "the legacy log restores the pending prize interaction")
			check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot logs the selected physical prize")
			view = import_log.call()
			compare_position(game, rules, view, 0)
			found = true
			game.dispose()
			break
		check(found, "a deterministic seed exercises the " + mode + " legacy prize interaction")
	print("RUST_LEGACY_PRIZE_EFFECTS_PASS cases=2")

func check_legacy_sceptile_transfer(rules: Dictionary) -> void:
	var save: Dictionary = wire_integers(JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/sceptile-transfer-journal.json")))
	var game := Match.new(spec, false, save.deck, save)
	check(game.restored, "Godot restores the original Sceptile transfer journal")
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "restore_legacy", "rules": rules, "save": save})
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_LEGACY_SCEPTILE_TRANSFER_PASS")

func check_hand_abilities(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var minior := "CSM1cC_062"
	var trumbeak := "CSM1cC_110"
	var supporter := "CSM1DC_295"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["minior", "full", "banish", "decline", "ordinary", "empty"]:
		var is_minior: bool = mode in ["minior", "full"]
		var bench := [{"uid": "CSM1DC_001", "damage": 0, "energy": []}]
		if mode == "full":
			for index in 4: bench.append({"uid": "CSM1DC_001", "damage": 0, "energy": []})
		var enemy_deck := [] if mode == "empty" else [supporter if mode in ["banish", "decline"] else fire, fire]
		var own_active := {"uid": "CSM1DC_028", "damage": 20, "energy": [fire]}
		if mode == "minior": own_active["conditions"] = {"movement": "asleep"}
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": own_active, "bench": bench, "hand": [fire, minior if is_minior else trumbeak], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": enemy_deck, "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		if mode == "minior": game.gsm.game_state.players[0].active_pokemon.set_status("asleep", true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var action := {"kind": "use_hand_ability", "index": 1}
		if mode == "full":
			check(not view.legal_actions.has(action) and not game.gsm.can_use_hand_ability(0, game.gsm.game_state.players[0].hand[1]), "Minior needs space on the Bench")
			compare_position(game, rules, view, 0)
			game.dispose()
			continue
		check(game.act("declare_hand_ability", 0, game.gsm.game_state.players[0].hand[1]), "Godot activates the hand ability")
		view = native_act(native, 0, action)
		if is_minior:
			check(view.board[0].active.uid == minior and view.board[0].bench[1].uid == "CSM1DC_028"
				and not view.board[0].bench[1].has("conditions"), "Minior switches in and clears the previous active's condition")
		else:
			check(view.phase.kind == "trumbeak_top" and game.interaction.current_step().id == "b_trumbeak_top", "Trumbeak exposes the opponent's top card before the choice")
			check(view.trumbeak.get("top") == (null if mode == "empty" else enemy_deck[0]), "the revealed top card matches")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the revealed top card survives checkpoint replay")
			var banish: bool = mode == "banish"
			check(game.act("effect_choice", 0, game.interaction.token, null, [0] if banish else []), "Godot confirms the top-card choice")
			view = native_act(resumed, 0, {"kind": "choose_trumbeak_top", "banish": banish})
			check(view.board[0].lost == [trumbeak] and view.board[1].get("lost", []) == ([supporter] if banish else []), "Trumbeak enters the Lost Zone and removes only an accepted Supporter")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_HAND_ABILITIES_PASS cases=6")

func check_legacy_revival(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var dark := "CSM1DC_DAR"
	var darkrai := "CSM1bC_086"
	var ball := "CSM1DC_249"
	var own_deck := {"CSM1DC_028": 4, darkrai: 4, dark: 8, ball: 4, fire: 40}
	var enemy_deck := {"CSM1DC_001": 4, fire: 56}
	var found := false
	for seed_value in 512:
		var game := Match.new(spec, false, own_deck, {"deck": own_deck, "opponent": enemy_deck, "seed": seed_value, "actions": []})
		var state := game.gsm.game_state
		var chooser: int = game.gsm.get_pending_decision_snapshot().owner_player_index
		check(game.act("first", chooser, chooser == 0), "Godot chooses the Revival fixture's first player")
		var pending := game.gsm.get_pending_decision_snapshot()
		if pending.get("kind") == "mulligan_extra_draw": check(game.act("bonus", int(pending.owner_player_index), 0), "Godot declines the Revival fixture bonus")
		var own := state.players[0]
		var enemy := state.players[1]
		if find_hand(own, "CSM1DC_028") == null or find_hand(own, darkrai) == null or find_hand(own, dark) == null or find_hand(own, ball) == null:
			game.dispose(); continue
		check(game.act("lead", 0, find_hand(own, "CSM1DC_028")) and game.act("lead", 1, find_hand(enemy, "CSM1DC_001")) and game.act("ready", 1), "Godot starts the Revival fixture")
		check(game.act("declare_trainer", 0, find_hand(own, ball)), "Godot declares Ultra Ball")
		var items: Array = game.interaction.current_step().items
		var chosen := [items.find(find_hand(own, darkrai)), items.find(find_hand(own, dark))]
		check(chosen.all(func(index: int) -> bool: return index >= 0), "Ultra Ball can discard Darkrai and Darkness Energy")
		check(game.act("effect_choice", 0, game.interaction.token, null, chosen), "Godot discards Darkrai and Energy")
		check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot declines the deck search")
		var discard_index := -1
		for index in own.discard_pile.size():
			if own.discard_pile[index].card_data.get_uid() == darkrai: discard_index = index; break
		check(discard_index >= 0 and game.act("declare_discard_ability", 0, discard_index), "Godot opens Revival from the discard pile")
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var import_log := func() -> Dictionary:
			return command(native, {"kind": "restore_legacy", "rules": rules,
				"save": {"seed": seed_value, "deck": own_deck, "opponent": enemy_deck, "actions": game.journal}})
		var view: Dictionary = import_log.call()
		check(view.phase.kind == "revival_energy", "the legacy log restores the pending Revival choice")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot records the selected Darkness Energy")
		view = import_log.call()
		check(view.board[0].bench.back().uid == darkrai and view.board[0].bench.back().energy == [dark], "the legacy log restores Darkrai and its Energy")
		compare_position(game, rules, view, 0)
		found = true
		game.dispose()
		break
	check(found, "a deterministic seed exercises Revival's legacy interaction")
	print("RUST_LEGACY_REVIVAL_PASS")

func check_revival(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var dark := "CSM1DC_DAR"
	var item := "CSM1DC_247"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Dictionary in [
		{"uid": "CSM1bC_086", "mode": "energy"}, {"uid": "CSM1bC_169", "mode": "no_energy"},
		{"uid": "CSM1bC_189", "mode": "cancel"}, {"uid": "CSM1bC_086", "mode": "full"},
		{"uid": "CSM1bC_086", "mode": "suppressed"},
	]:
		var mode: String = test.mode
		var discard: Array = [fire, test.uid, dark, item, dark] if mode != "no_energy" else [fire, test.uid, item]
		var bench := []
		if mode == "full":
			for index in 5: bench.append({"uid": "CSM1DC_001", "damage": 0, "energy": []})
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": bench, "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": discard},
			{"active": {"uid": "CSM1cC_026" if mode == "suppressed" else "CSM1DC_028", "damage": 0, "energy": []},
				"bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var action := {"kind": "use_discard_ability", "index": 1}
		if mode in ["full", "suppressed"]:
			check(not view.legal_actions.has(action) and not game.gsm.can_use_a_discard_ability(0, game.gsm.game_state.players[0].discard_pile[1]), "Revival requires Bench space and an enabled ability")
			compare_position(game, rules, view, 0)
			game.dispose()
			continue
		check(game.act("declare_discard_ability", 0, 1), "Godot activates Darkrai GX from the discard pile")
		view = native_act(native, 0, action)
		if mode != "no_energy":
			check(view.phase.kind == "revival_energy" and normalized(view.revival.eligible) == normalized([2, 4]) and game.interaction.current_step().id == "a_revival_energy", "both engines select one physical Basic Darkness Energy: %s %s" % [view, game.interaction.current_step().id])
			if mode == "cancel":
				check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels Revival before choosing Energy")
				view = native_act(native, 0, {"kind": "cancel_revival"})
				compare_position(game, rules, view, 0)
				check(game.act("declare_discard_ability", 0, 1), "Godot retries Revival")
				view = native_act(native, 0, action)
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the discarded-card choice survives a checkpoint")
			check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot selects the second Darkness Energy")
			view = native_act(resumed, 0, {"kind": "choose_revival_energy", "index": 4})
		check(view.board[0].bench[0].uid == test.uid and view.board[0].bench[0].energy == ([] if mode == "no_energy" else [dark]), "Revival benches the selected Darkrai and attaches one available Energy")
		check(view.board[0].discard == ([fire, item] if mode == "no_energy" else [fire, dark, item]), "Revival removes the chosen physical cards only")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_REVIVAL_PASS cases=5")

func check_shady(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var goggles := "CSM1aC_135"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Dictionary in [
		{"uid": "CSM1aC_041", "mode": "move_from_enemy"}, {"uid": "CSM1aC_173", "mode": "knockout"},
		{"uid": "CSM1aC_196", "mode": "blocked"}, {"uid": "CSM1aC_041", "mode": "cancel"},
		{"uid": "CSM1aC_041", "mode": "empty"}, {"uid": "CSM1aC_041", "mode": "suppressed"},
	]:
		var mode: String = test.mode
		var enemy_uid := "CSM1DC_028" if mode == "knockout" else ("CSM1cC_026" if mode == "suppressed" else "CSM1aC_012")
		var own_damage := 0 if mode in ["move_from_enemy", "empty", "suppressed"] else 20
		var enemy_damage := 30 if mode in ["move_from_enemy", "suppressed"] else (60 if mode == "knockout" else 0)
		var enemy_bench := {"uid": "CSM1DC_169" if mode == "blocked" else "CSM1DC_001", "damage": 0, "energy": []}
		if mode == "blocked": enemy_bench["tool"] = goggles
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": test.uid, "damage": own_damage, "energy": []}, "bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}],
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire, fire], "discard": []},
			{"active": {"uid": enemy_uid, "damage": enemy_damage, "energy": []}, "bench": [enemy_bench], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		if mode == "blocked": game.gsm.game_state.players[1].bench[0].attached_tool = CardInstance.create(records[goggles], 1)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var action := {"kind": "activate_ability", "source": {"kind": "active"}, "index": 0}
		if mode in ["empty", "suppressed"]:
			check(not view.legal_actions.has(action) and not game.gsm.effect_processor.can_use_ability(game.gsm.game_state.players[0].active_pokemon, game.gsm.game_state, 0), "Shady needs damage and an enabled ability")
			compare_position(game, rules, view, 0)
			game.dispose()
			continue
		check(game.act("declare_ability", 0, 0, game.gsm.game_state.players[0].active_pokemon), "Godot activates Banette GX's Shady ability")
		view = native_act(native, 0, action)
		check(view.phase.kind == "shady_source" and game.interaction.current_step().id == "b_counter_source", "both engines choose a damaged source")
		if mode == "cancel":
			check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels before choosing a source")
			view = native_act(native, 0, {"kind": "cancel_shady"})
			compare_position(game, rules, view, 0)
			check(game.act("declare_ability", 0, 0, game.gsm.game_state.players[0].active_pokemon), "Godot reopens the unused ability")
			view = native_act(native, 0, action)
		var source_side := 1 if mode == "move_from_enemy" else 0
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the source Pokémon")
		view = native_act(native, 0, {"kind": "choose_shady_source", "side": source_side, "target": {"kind": "active"}})
		check(view.phase.kind == "shady_target" and not game.interaction.can_cancel(), "the recipient must differ from the source")
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Shady's source survives checkpoint replay")
		var destination_side := 0 if mode == "move_from_enemy" else 1
		var destination := {"kind": "bench", "index": 0} if mode in ["move_from_enemy", "blocked"] else {"kind": "active"}
		var index := 1 if mode != "blocked" else 2
		check(game.act("effect_choice", 0, game.interaction.token, null, [index]), "Godot chooses the recipient")
		view = native_act(resumed, 0, {"kind": "choose_shady_target", "side": destination_side, "target": destination})
		if mode == "move_from_enemy": check(view.board[1].active.damage == 20 and view.board[0].bench[0].damage == 10, "one counter moves between opposing sides")
		if mode == "blocked": check(view.board[0].active.damage == 20 and view.board[1].bench[0].damage == 0, "Metal Goggles prevent opposing counter placement")
		if mode == "knockout": check(view.phase.kind == "take_prize" and view.phase.remaining == 1, "a counter can cause an immediate knockout")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_SHADY_PASS cases=6")

func check_sceptile_gx(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var rainbow := "CSM1aC_151"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["transfer", "no_bench", "heal"]:
		var bench := [] if mode == "no_bench" else [
			{"uid": "CSM1DC_028", "damage": 40, "energy": [grass]},
			{"uid": "CSM1DC_001", "damage": 20, "energy": []},
			{"uid": "CSM1DC_053", "damage": 30, "energy": [rainbow]},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1bC_018", "damage": 90, "energy": [grass, rainbow]}, "bench": bench, "hand": [],
				"deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_012", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var index := 2 if mode == "heal" else 1
		check(game.act("declare_attack", 0, index), "Godot declares Sceptile GX's attack")
		var view := native_act(native, 0, {"kind": "attack", "index": index, "target": {"kind": "active"}})
		if mode == "transfer":
			check(view.phase.kind == "transfer_select" and view.transfer.entries.size() == 2 and not game.interaction.can_cancel(), "both Grass and Rainbow Energy are valid mandatory transfer choices")
			view = native_act(native, 0, {"kind": "select_transfer_energy", "index": 1})
			check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot selects Rainbow Energy")
			view = native_act(native, 0, {"kind": "confirm_transfer_energy"})
			check(view.phase.kind == "transfer_target" and game.interaction.current_step().id == "move_energy_target", "the selected Energy needs a Benched recipient")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the transfer target survives checkpoint replay")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the recipient")
			view = native_act(resumed, 0, {"kind": "assign_transfer_energy", "target": {"kind": "bench", "index": 0}})
			check(view.board[0].active.energy == [grass] and view.board[0].bench[0].energy == [grass, rainbow], "Rainbow Energy moves without another attachment penalty")
		if mode == "no_bench": check(view.board[0].active.energy == [grass, rainbow] and view.board[1].active.damage == 130, "no Bench skips the transfer but keeps attack damage")
		if mode == "heal":
			check(view.board[0].active.damage == 0 and view.board[0].bench[0].damage == 0 and view.board[0].bench[1].damage == 20 and view.board[0].bench[2].damage == 0,
				"the GX attack heals every Pokémon with Grass-providing Energy, including Rainbow Energy")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_SCEPTILE_GX_PASS cases=3")

func check_sceptile_rainbow_reference(_rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var rainbow := "CSM1aC_151"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
		{"active": {"uid": "CSM1bC_018", "damage": 0, "energy": [grass, rainbow]}, "bench": [{"uid": "CSM1DC_001", "damage": 0, "energy": []}],
			"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		{"active": {"uid": "CSM1aC_012", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
	]}
	var game := reference_dealt(initial, records)
	check(game.act("declare_attack", 0, 1), "Godot declares Sceptile GX's Energy transfer")
	check(game.interaction.current_step().items.size() == 2, "Rainbow Energy attached to Sceptile supplies Grass and can be moved")
	game.dispose()

func check_attack_discard_draw(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var item := "CSM1DC_247"
	var prism := "CSM1cC_136"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Dictionary in [
		{"hand": [], "deck": 6, "selected": [], "expected": 5},
		{"hand": [fire, item, water], "deck": 6, "selected": [2, 0], "expected": 5},
		{"hand": [fire, fire, fire, fire, fire, fire], "deck": 3, "selected": [], "expected": 6},
		{"hand": [fire], "deck": 0, "selected": [0], "expected": 0},
		{"hand": [prism, item], "deck": 2, "selected": [0], "expected": 3},
	]:
		var deck := []; deck.resize(test.deck); deck.fill(fire)
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_087", "damage": 0, "energy": [fire]}, "bench": [], "hand": test.hand, "deck": deck, "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_012", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot declares Minun's discard-and-draw attack")
		var view := native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		if not test.hand.is_empty():
			check(view.phase.kind == "zone_select" and game.interaction.current_step().id == "b_draw_discard"
				and not game.interaction.can_cancel() and not view.legal_actions.has({"kind": "cancel_zone"}), "discard is optional but the attack cannot be cancelled")
			for index: int in test.selected: view = native_act(native, 0, {"kind": "select_zone", "index": index})
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "partial discard choices survive a checkpoint")
			check(game.act("effect_choice", 0, game.interaction.token, null, test.selected), "Godot selects the cards to discard")
			view = native_act(resumed, 0, {"kind": "confirm_zone"})
		check(view.board[0].hand_count == test.expected, "Minun draws to five without exceeding the available deck")
		if test.hand == [fire, item, water]: check(view.board[0].discard == [water, fire], "selected cards are discarded in selection order")
		if test.hand == [prism, item]: check(view.board[0].lost == [prism], "discarded Prism Star goes to the Lost Zone")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ATTACK_DISCARD_DRAW_PASS cases=5")

func check_attack_draw_to_hand(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Dictionary in [
		{"hand": 2, "deck": 5, "draw": true, "expected": 5},
		{"hand": 2, "deck": 5, "draw": false, "expected": 2},
		{"hand": 2, "deck": 1, "draw": true, "expected": 3},
		{"hand": 2, "deck": 0, "expected": 2},
		{"hand": 5, "deck": 3, "expected": 5},
		{"hand": 1, "deck": 5, "draw": true, "expected": 5, "cancel": true},
	]:
		var hand := []; hand.resize(test.hand); hand.fill(fire)
		var deck := []; deck.resize(test.deck); deck.fill(fire)
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_216", "damage": 0, "energy": [fire]}, "bench": [], "hand": hand, "deck": deck, "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_012", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var action := {"kind": "attack", "index": 0, "target": {"kind": "active"}}
		check(game.act("declare_attack", 0, 0), "Godot declares the optional draw attack")
		var view := native_act(native, 0, action)
		if test.has("draw"):
			check(view.phase.kind == "attack_draw_to_hand" and game.interaction.current_step().id == "draw_to_hand_size_choice", "the optional draw choice precedes attack damage")
			if test.get("cancel", false):
				check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels the draw attack")
				view = native_act(native, 0, {"kind": "cancel_attack"})
				compare_position(game, rules, view, 0)
				check(game.act("declare_attack", 0, 0), "Godot declares the draw attack again")
				view = native_act(native, 0, action)
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the draw choice survives a checkpoint")
			check(game.act("effect_choice", 0, game.interaction.token, null, [1 if test.draw else 0]), "Godot chooses whether to draw")
			view = native_act(resumed, 0, {"kind": "choose_attack_draw", "draw": test.draw})
		check(view.board[0].hand_count == test.expected and view.board[1].active.damage == 20, "the draw stops at five cards or an empty deck without changing attack damage")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ATTACK_DRAW_TO_HAND_PASS cases=6")

func check_schooling(rules: Dictionary) -> void:
	var fish := "CSM1cC_034"
	var gx := "CSM1cC_035"
	var water := "CSM1DC_WAT"
	var fire := "CSM1DC_FIR"
	var cyrus := "CSM1cC_136"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for count in 4:
		var bench := []
		for index in count: bench.append({"uid": fish, "damage": 0, "energy": []})
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": gx, "damage": 0, "energy": [water]}, "bench": bench, "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_012", "damage": 0, "energy": []}, "bench": [{"uid": fish, "damage": 0, "energy": []}],
				"hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.gsm.effect_processor.get_effective_max_hp(game.gsm.game_state.players[0].active_pokemon, game.gsm.game_state) == 210 + 20 * count, "each friendly Schooling raises Wishiwashi GX HP")
		check(game.act("declare_attack", 0, 0), "Godot uses Wishiwashi GX's Water Gun")
		var view := native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(view.board[1].active.damage == (20 + 20 * count) * 2, "only friendly Schooling adds damage before Water weakness")
		compare_position(game, rules, view, 0)
		game.dispose()
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
		{"active": {"uid": gx, "damage": 0, "energy": []}, "bench": [], "hand": [cyrus], "deck": [fire, fire, fire], "prizes": [fire, fire, fire, fire], "discard": []},
		{"active": {"uid": gx, "damage": 220, "energy": []},
			"bench": [{"uid": fish, "damage": 0, "energy": []}, {"uid": "CSM1DC_028", "damage": 0, "energy": []}, {"uid": "CSM1DC_001", "damage": 0, "energy": []}],
			"hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
	]}
	var game := reference_dealt(initial, records)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], cyrus)), "Godot declares Cyrus against the Schooling bench")
	var view := native_act(native, 0, {"kind": "play_trainer", "uid": cyrus, "target": null})
	check(game.act("effect_choice", 1, game.interaction.token, null, [1, 2]), "the opponent keeps the two other Benched Pokémon")
	view = native_act(native, 1, {"kind": "keep_cyrus_bench", "indices": [1, 2]})
	check(view.phase.kind == "take_prize" and view.phase.remaining == 2 and view.board[1].active == null, "losing the HP bonus immediately knocks out Wishiwashi GX")
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_SCHOOLING_PASS cases=5")

func check_gust_followup(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["damage", "damage_blocked", "statuses", "status_blocked", "no_bench"]:
		var damage_attack: bool = mode.begins_with("damage") or mode == "no_bench"
		var old_shield := mode == "damage_blocked"
		var new_shield := mode == "status_blocked"
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_012" if damage_attack else "CSM1bC_081", "damage": 0, "energy": [grass, double] if damage_attack else []},
				"bench": [], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1bC_113" if old_shield else "CSM1aC_012", "damage": 0, "energy": []},
				"bench": [] if mode == "no_bench" else [{"uid": "CSM1bC_113" if new_shield else "CSM1cC_054", "damage": 0, "energy": []}],
				"hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var index := 1 if damage_attack else 2
		check(game.act("declare_attack", 0, index), "Godot declares the gust with a follow-up")
		view = native_act(native, 0, {"kind": "attack", "index": index, "target": {"kind": "active"}})
		if mode != "no_bench":
			check(view.phase.kind == "trainer_field_switch" and game.interaction.current_step().id == "a_switch_1", "the attacker chooses the opponent's replacement")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the gust choice survives checkpoint replay")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses the replacement")
			view = native_act(resumed, 0, {"kind": "choose_switch_bench", "bench": 0})
		if mode == "damage": check(view.board[1].active.uid == "CSM1cC_054" and view.board[1].active.damage == 80, "the replacement takes 40 damage and Grass weakness doubles it")
		if mode == "damage_blocked": check(view.board[1].active.uid == "CSM1bC_113" and view.board[1].bench[0].damage == 0, "the original defender's protection prevents the switch")
		if mode == "statuses":
			check(view.board[1].active.damage == 30 and view.board[1].active.conditions.poisoned
				and view.board[1].active.conditions.movement == "paralyzed", "the replacement receives all conditions before the between-turn check")
		if mode == "status_blocked": check(not view.board[1].active.has("conditions") and view.board[1].active.damage == 0, "the replacement's protection prevents the conditions")
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "follow-up status checkup uses the same coin stream")
		game.dispose()
	print("RUST_GUST_FOLLOWUP_PASS cases=5")

func check_devolution(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var metal := "CSM1DC_MET"
	var double := "CSM1DC_324"
	var z := "CSM1aC_112"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["attack", "attack_basic", "attack_knockout", "ability", "decline", "ability_knockout", "preserve_status"]:
		var attacking := mode.begins_with("attack")
		var basic := mode == "attack_basic"
		var damage := 50 if mode == "attack_knockout" else (120 if mode == "ability_knockout" else 0)
		var active := {"uid": "CSM1aC_012" if basic else "CSM1DC_003", "damage": damage, "energy": [fire], "conditions": {"poisoned": true}}
		if not basic: active["underneath"] = ["CSM1DC_001", "CSM1DC_002"]
		var bench := {"uid": "CSM1DC_002", "damage": 20, "energy": [], "underneath": ["CSM1DC_001"]}
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_174" if attacking else "CSM1DC_028", "damage": 0, "energy": [metal, double] if attacking else []},
				"bench": [] if attacking else [{"uid": "CSM1aC_111", "damage": 0, "energy": []}], "hand": [] if attacking else ([z, "CSM1DC_316"] if mode == "preserve_status" else [z]),
				"deck": [fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
			{"active": active, "bench": [bench], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var opponent := game.gsm.game_state.players[1]
		opponent.active_pokemon.set_status("poisoned", true)
		if not basic:
			for index in 2: opponent.active_pokemon.pokemon_stack.insert(index, CardInstance.create(records[active.underneath[index]], 1))
		opponent.bench[0].pokemon_stack.insert(0, CardInstance.create(records["CSM1DC_001"], 1))
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if mode == "preserve_status":
			check(game.act("declare_play_stadium", 0, find_hand(game.gsm.game_state.players[0], "CSM1DC_316")), "Godot plays Sea of Nothingness")
			native_act(native, 0, {"kind": "play_stadium", "uid": "CSM1DC_316"})
		var view: Dictionary
		if attacking:
			check(game.act("declare_attack", 0, 0), "Godot uses Dialga's devolution attack")
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		else:
			var source := {"kind": "bench", "index": 0}
			check(game.act("evolve", 0, find_hand(game.gsm.game_state.players[0], z), game.gsm.game_state.players[0].bench[0]), "Godot evolves Porygon-Z")
			view = native_act(native, 0, {"kind": "evolve", "uid": z, "target": source})
			check(view.phase.kind == "bench_ability_choice" and game.interaction.current_step().id == "a_trigger_use", "evolution offers the optional devolution ability")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the optional evolution trigger survives a checkpoint")
			var use: bool = mode != "decline"
			check(game.act("effect_choice", 0, game.interaction.token, null, [0 if use else 1]), "Godot accepts or declines the devolution ability")
			view = native_act(resumed, 0, {"kind": "choose_bench_ability", "use_ability": use})
		if mode in ["attack_knockout", "ability_knockout"]:
			check(view.phase.kind == "take_prize" and view.phase.remaining == 1, "lower HP after devolution causes immediate knockout")
		else:
			var expected_active := "CSM1aC_012" if basic else ("CSM1DC_003" if mode == "decline" else "CSM1DC_002")
			check(view.board[1].active.uid == expected_active and view.board[1].active.energy == [fire], "devolution retains Energy and returns the top card")
			if not attacking and mode != "decline": check(view.board[1].bench[0].uid == "CSM1DC_001" and view.board[1].hand_count == 2, "the evolution ability affects all opposing evolved Pokémon")
			if mode == "preserve_status": check(view.board[1].active.get("conditions", {}).get("poisoned", false), "Sea of Nothingness preserves conditions when an ability devolves a Pokémon")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_DEVOLUTION_PASS cases=7")

func check_swap_active_counters(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var psychic := "CSM1DC_PSY"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["swap", "shield", "opponent_knockout", "own_knockout"]:
		var own_damage := 110 if mode == "opponent_knockout" else 30
		var enemy_damage := 130 if mode == "own_knockout" else 20
		var enemy_uid := "CSM1bC_113" if mode == "shield" else ("CSM1DC_028" if mode == "opponent_knockout" else "CSM1aC_057")
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_109", "damage": own_damage, "energy": [psychic, double]},
				"bench": [{"uid": "CSM1DC_001", "damage": 0, "energy": []}], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": enemy_uid, "damage": enemy_damage, "energy": []},
				"bench": [{"uid": "CSM1DC_001", "damage": 0, "energy": []}], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot declares Cresselia's counter swap")
		var view := native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(view.phase.kind == "attack_payment" and game.interaction.current_step().id == "b_swap_cost" and not game.interaction.can_cancel(), "exactly one attached Energy card is required")
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the Energy choice survives a checkpoint")
		check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot discards Double Colorless Energy")
		view = native_act(resumed, 0, {"kind": "pay_attack_energy", "indices": [1]})
		check(view.board[0].discard.has(double), "one physical Energy card is discarded")
		if mode in ["swap", "shield"]:
			check(view.board[0].active.damage == (own_damage if mode == "shield" else enemy_damage)
				and view.board[1].active.damage == (enemy_damage if mode == "shield" else own_damage), "the counters swap unless the defender prevents the effect")
		else:
			check(view.phase.kind == "take_prize" and view.phase.remaining == 1 and view.actor == (0 if mode == "opponent_knockout" else 1), "counter swaps settle knockouts and prizes for either side")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_SWAP_ACTIVE_COUNTERS_PASS cases=4")

func check_targeted_item_cost(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var dark := "CSM1DC_DAR"
	var item := "CSM1DC_247"
	var tool := "CSM1DC_269"
	var pillar := "CSM1DC_320"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Dictionary in [
		{"uid": "CSM1DC_160", "mode": "active"}, {"uid": "CSM1bC_093", "mode": "bench"},
		{"uid": "CSM1DC_160", "mode": "empty"}, {"uid": "CSM1bC_093", "mode": "protected"},
	]:
		var mode: String = test.mode
		var own_hand := [fire, tool] if mode == "empty" else [fire, item, tool]
		if mode == "protected": own_hand.append(pillar)
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": test.uid, "damage": 0, "energy": [dark]}, "bench": [], "hand": own_hand,
				"deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_057", "damage": 0, "energy": []},
				"bench": [{"uid": "CSM1aC_057", "damage": 0, "energy": []}], "hand": [],
				"deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if mode == "protected":
			check(game.act("declare_play_stadium", 0, find_hand(game.gsm.game_state.players[0], pillar)), "Godot plays Sky Pillar")
			native_act(native, 0, {"kind": "play_stadium", "uid": pillar})
		check(game.act("declare_attack", 0, 0), "Godot declares the Item-cost attack")
		var view := native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		if mode != "empty":
			check(view.phase.kind == "attack_cost" and view.attack_cost.candidates.size() == 1 and not game.interaction.can_cancel(), "only an Item can pay the mandatory cost")
			check(not view.legal_actions.has({"kind": "confirm_attack_cost"}), "the payment cannot be empty when an Item is available")
			view = native_act(native, 0, {"kind": "select_attack_cost", "index": 0})
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses the Item")
			view = native_act(native, 0, {"kind": "confirm_attack_cost"})
			check(view.phase.kind == "attack_cost_target" and view.board[0].discard.is_empty()
				and game.interaction.current_step().id == "b_damage_target", "the Item stays in hand until the mandatory target is selected")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the target choice survives checkpoint replay")
			var bench: bool = mode in ["bench", "protected"]
			check(game.act("effect_choice", 0, game.interaction.token, null, [1 if bench else 0]), "Godot selects the damage target")
			view = native_act(resumed, 0, {"kind": "choose_cost_damage_target", "target": {"kind": "bench", "index": 0} if bench else {"kind": "active"}})
			check(view.board[0].discard == [item], "the Item is discarded exactly once")
		check(view.board[1].active.damage == (60 if mode == "active" else 0), "active damage ignores the target's Dark weakness")
		check(view.board[1].bench[0].damage == (60 if mode == "bench" else 0), "bench damage respects Sky Pillar and a missing Item fails")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_TARGETED_ITEM_COST_PASS cases=4")

func check_delayed_extra_prizes(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var fairy := "CSM1DC_FAI"
	var switch := "CSM1DC_257"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["attack", "expired", "switch", "checkup_own", "checkup_opponent", "shield"]:
		var shield := mode == "shield"
		var poisoned := mode.begins_with("checkup")
		var initial_damage := 130 if shield else (180 if mode == "checkup_opponent" else 170)
		var enemy := {"uid": "CSM1bC_113" if shield else "CSM1cC_054", "damage": initial_damage, "energy": []}
		if poisoned: enemy["conditions"] = {"poisoned": true}
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1cC_078", "damage": 0, "energy": [fairy]}, "bench": [], "hand": [],
				"deck": [fire, fire, fire, fire, fire, fire, fire], "prizes": [fire, fire, fire, fire, fire], "discard": []},
			{"active": enemy, "bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": [switch, switch] if mode == "switch" else [],
				"deck": [fire, fire, fire, fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		if poisoned: game.gsm.game_state.players[1].active_pokemon.set_status("poisoned", true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot marks the defending Pokémon for delayed prizes")
		var view := native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "delayed prizes survive checkpoint replay")
		native = resumed
		if mode == "switch":
			var opponent := game.gsm.game_state.players[1]
			for unused in 2:
				check(game.act("trainer", 1, find_hand(opponent, switch), opponent.bench[0]), "Godot switches the marked Pokémon away and back")
				view = native_act(native, 1, {"kind": "switch", "item": switch, "bench": 0})
		check(game.act("end", 1), "the opponent ends their turn")
		view = native_act(native, 1, {"kind": "end"})
		if mode == "expired":
			check(game.act("end", 0) and game.act("end", 1), "the marked Pokémon survives the next own turn")
			view = native_act(native, 0, {"kind": "end"})
			view = native_act(native, 1, {"kind": "end"})
		if mode != "checkup_opponent":
			if mode == "checkup_own":
				check(game.act("end", 0), "the marked Pokémon is knocked out during the owner's checkup")
				view = native_act(native, 0, {"kind": "end"})
			else:
				check(game.act("declare_attack", 0, 1), "Godot knocks out the marked Pokémon")
				view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		var expected := 4 if mode in ["attack", "checkup_own"] else (1 if shield else 2)
		check(view.phase.kind == "take_prize" and view.phase.remaining == expected and phase_view(game, 0).get("remaining") == expected,
			"delayed prizes respect timing, switching, effect protection and knockout cause: " + mode)
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_DELAYED_EXTRA_PRIZES_PASS cases=6")

func check_chosen_defender_attack_lock(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var fighting := "CSM1DC_FIG"
	var dark := "CSM1DC_DAR"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Dictionary in [
		{"uid": "CSM1bC_089", "energy": [dark], "chosen": 0},
		{"uid": "CSM1DC_104", "energy": [fire], "chosen": 1},
		{"uid": "CSM1bC_084", "energy": [fire], "chosen": 2},
		{"uid": "CSM1bC_089", "energy": [dark], "chosen": 0, "shield": true},
	]:
		var shield: bool = test.get("shield", false)
		var bench := []
		if shield:
			for uid: String in ["CSM1DC_001", "CSM1DC_053", "CSM1DC_078"]:
				bench.append({"uid": uid, "damage": 0, "energy": []})
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": test.uid, "damage": 0, "energy": test.energy}, "bench": [], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1bC_113" if shield else "CSM1cC_054", "damage": 0, "energy": [fighting, fighting, double]},
				"bench": bench, "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot declares the attack-name lock")
		var view := native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(view.phase.kind == "defender_attack_lock" and game.interaction.current_step().id == "defender_attack_name_lock" and not game.interaction.can_cancel(), "both engines require an attack choice before applying damage")
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the pending attack choice survives a checkpoint")
		check(game.act("effect_choice", 0, game.interaction.token, null, [test.chosen]), "Godot chooses the defender's attack")
		view = native_act(resumed, 0, {"kind": "choose_defender_attack_lock", "index": test.chosen})
		check(view.turn == 6 and view.actor == 1, "the attack ends the turn after applying damage")
		var chosen_offered: bool = view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "attack" and action.index == test.chosen)
		check(chosen_offered == shield, "the chosen attack is locked unless the defender prevents attack effects")
		if not shield:
			var other: int = (int(test.chosen) + 1) % 3
			check(view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "attack" and action.index == other), "other attacks remain available")
		compare_position(game, rules, view, 0)
		check(game.act("end", 1) and game.act("end", 0), "both players advance beyond the lock's duration")
		view = native_act(resumed, 1, {"kind": "end"})
		view = native_act(resumed, 0, {"kind": "end"})
		check(view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "attack" and action.index == test.chosen), "the chosen attack is available again after the next turn")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_CHOSEN_ATTACK_LOCK_PASS cases=4")

func check_cyrus(rules: Dictionary) -> void:
	var cyrus := "CSM1cC_136"
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var tool := "CSM1DC_271"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [["CSM1DC_028", 3, false], ["CSM1cC_035", 2, false], ["CSM1cC_035", 5, true], ["CSM1DC_169", 3, true]]:
		var members := []
		for index in test[1]:
			members.append({"uid": "CSM1DC_073" if index == 1 else "CSM1DC_028", "damage": 20 if index == 1 else 0,
				"energy": [water] if index == 1 else [], "underneath": ["CSM1DC_071", "CSM1DC_072"] if index == 1 else [],
				"tool": tool if index == 1 else null})
		var initial := {"seed": 3, "acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": test[0], "damage": 0, "energy": []}, "bench": [], "hand": [cyrus],
				"deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": members, "hand": [],
				"deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var enemy := game.gsm.game_state.players[1]
		for index in 2: enemy.bench[1].pokemon_stack.insert(index, CardInstance.create(records[members[1].underneath[index]], 1))
		enemy.bench[1].attached_tool = CardInstance.create(records[tool], 1)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var legal: bool = test[2]
		check(game.can_train(0, find_hand(game.gsm.game_state.players[0], cyrus)) == legal
			and view.legal_actions.has({"kind": "play_trainer", "uid": cyrus, "target": null}) == legal,
			"Cyrus requires a Water or Metal active and at least three opposing Bench Pokémon")
		if legal:
			check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], cyrus)), "Godot opens Cyrus's opponent-owned choice")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": cyrus, "target": null})
			check(view.phase.kind == "cyrus_bench" and view.actor == 1 and game.interaction.chooser() == 1 and not game.interaction.can_cancel(),
				"the opponent chooses exactly two Pokémon to retain")
			var bad: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "act", "side": 1, "action": {"kind": "keep_cyrus_bench", "indices": [0, 0]}})))
			check(bad.status == "error" and normalized(command(native, {"kind": "position"})) == normalized(view), "duplicate choices do not alter the pending battle")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the opponent's Cyrus choice survives a checkpoint")
			check(game.act("effect_choice", 1, game.interaction.token, null, [test[1] - 1, 0]), "the opponent chooses the first and last Benched Pokémon")
			view = native_act(resumed, 1, {"kind": "keep_cyrus_bench", "indices": [test[1] - 1, 0]})
			check(view.board[1].bench.size() == 2 and view.board[1].deck_count == 3 + test[1] - 2 + 4
				and view.board[0].lost == [cyrus], "Cyrus shuffles removed evolution stacks, Energy and Tool once and enters the Lost Zone")
			check(view.random_events == game.gsm.random_event_port.event_cursor(), "Cyrus consumes the same shuffle event")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_CYRUS_PASS cases=4")

func check_legacy_cyrus(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var cyrus := "CSM1cC_136"
	var own_deck := {"CSM1cC_035": 4, cyrus: 1, fire: 55}
	var enemy_deck := {"CSM1DC_028": 4, "CSM1DC_001": 4, "CSM1DC_100": 4, "CSM1DC_095": 4, fire: 44}
	var found := false
	for seed_value in 512:
		var game := Match.new(spec, false, own_deck, {"deck": own_deck, "opponent": enemy_deck, "seed": seed_value, "actions": []})
		var state := game.gsm.game_state
		var chooser: int = game.gsm.get_pending_decision_snapshot().owner_player_index
		check(game.act("first", chooser, chooser == 0), "Godot chooses the Cyrus fixture's first player")
		var pending := game.gsm.get_pending_decision_snapshot()
		if pending.get("kind") == "mulligan_extra_draw": check(game.act("bonus", int(pending.owner_player_index), 0), "Godot declines the Cyrus fixture bonus")
		var basics: Array[CardInstance] = []
		for card: CardInstance in state.players[1].hand:
			if card.is_basic_pokemon(): basics.append(card)
		if basics.size() < 4 or find_hand(state.players[0], cyrus) == null: game.dispose(); continue
		check(game.act("lead", 0, find_hand(state.players[0], "CSM1cC_035")), "Godot places the Water starter")
		check(game.act("lead", 1, basics[0]), "Godot places the opposing starter")
		for index in range(1, 4): check(game.act("reserve", 1, basics[index]), "Godot places an opposing Benched Pokémon")
		check(game.act("ready", 1) and game.act("end", 0) and game.act("end", 1), "Godot reaches the Supporter turn")
		check(game.act("declare_trainer", 0, find_hand(state.players[0], cyrus)), "Godot logs Cyrus's opponent choice")
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var import_log := func() -> Dictionary:
			return command(native, {"kind": "restore_legacy", "rules": rules,
				"save": {"seed": seed_value, "deck": own_deck, "opponent": enemy_deck, "actions": game.journal}})
		var view: Dictionary = import_log.call()
		check(view.phase.kind == "cyrus_bench" and view.actor == 1, "the legacy log restores the opponent's Cyrus choice")
		check(game.act("effect_choice", 1, game.interaction.token, null, [2, 0]), "Godot logs the opponent's two retained Pokémon")
		view = import_log.call()
		check(view.board[1].bench.size() == 2 and view.board[0].lost == [cyrus], "the legacy log restores the shuffle and Prism Star zone")
		compare_position(game, rules, view, 0)
		found = true
		game.dispose()
		break
	check(found, "a deterministic seed exercises Cyrus's legacy choice")
	print("RUST_LEGACY_CYRUS_PASS")

func check_thunder_mountain(rules: Dictionary) -> void:
	var mountain := "CSM1bC_147"
	var tower := "CSM1aC_149"
	var blower := "CSM1DC_252"
	var fire := "CSM1DC_FIR"
	var lightning := "CSM1DC_LIG"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for with_tool: bool in [false, true]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_095", "damage": 0, "energy": [], "tool": "CSM1DC_269" if with_tool else null},
				"bench": [], "hand": [mountain, blower], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_095", "damage": 0, "energy": []}, "bench": [],
				"hand": [tower], "deck": [lightning, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var enemy := game.gsm.game_state.players[1]
		if with_tool: own.active_pokemon.attached_tool = CardInstance.create(records["CSM1DC_269"], 0)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var can_attack := func(position: Dictionary) -> bool:
			return position.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "attack" and action.index == 0)
		check(not can_attack.call(view), "Thunder Shock costs one Lightning before the Stadium appears")
		check(game.act("declare_play_stadium", 0, find_hand(own, mountain)), "Godot plays Thunder Mountain")
		view = native_act(native, 0, {"kind": "play_stadium", "uid": mountain})
		check(can_attack.call(view), "Thunder Mountain removes one Lightning requirement")
		check(game.can_train(0, find_hand(own, blower)) == with_tool, "Field Blower cannot target Thunder Mountain")
		compare_position(game, rules, view, 0)
		if with_tool:
			check(game.act("declare_trainer", 0, find_hand(own, blower)), "Godot opens Field Blower's target selection")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": blower, "target": null})
			check(game.interaction.current_step().items.size() == 1 and view.attachments.candidates.size() == 1,
				"Field Blower still offers the Tool while Thunder Mountain is protected")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot discards the Tool")
			view = native_act(native, 0, {"kind": "select_attachment", "index": 0})
			view = native_act(native, 0, {"kind": "confirm_attachments"})
			check(view.stadium.uid == mountain and view.board[0].discard == ["CSM1DC_269", blower], "Field Blower leaves the Stadium in place")
		check(game.act("end", 0), "Godot passes the turn with Thunder Mountain in play")
		view = native_act(native, 0, {"kind": "end"})
		check(can_attack.call(view), "the opponent also receives the discount")
		check(game.act("declare_play_stadium", 1, find_hand(enemy, tower)), "Godot replaces the Stadium")
		view = native_act(native, 1, {"kind": "play_stadium", "uid": tower})
		check(not can_attack.call(view) and view.board[0].lost == [mountain], "replacing Thunder Mountain removes the discount and sends it to the owner's Lost Zone")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_THUNDER_MOUNTAIN_PASS cases=2")

func check_heat_factory(rules: Dictionary) -> void:
	var factory := "CSM1aC_148"
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var rainbow := "CSM1aC_151"
	var charmander := "CSM1DC_028"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for eligible: bool in [false, true]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": charmander, "damage": 0, "energy": []}, "bench": [],
				"hand": [factory, water, charmander, rainbow] + ([fire, fire] if eligible else []),
				"deck": [water, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": charmander, "damage": 0, "energy": []}, "bench": [],
				"hand": [fire, fire], "deck": [fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_play_stadium", 0, find_hand(own, factory)), "Godot plays Heat Factory")
		var view := native_act(native, 0, {"kind": "play_stadium", "uid": factory})
		compare_position(game, rules, view, 0)
		check(view.legal_actions.has({"kind": "use_stadium"}) == eligible, "Heat Factory requires a Fire Energy card in hand")
		if not eligible:
			game.dispose()
			continue
		check(game.act("declare_stadium", 0), "Godot opens Heat Factory's cost selection")
		view = native_act(native, 0, {"kind": "use_stadium"})
		check(normalized(view.zone.eligible) == normalized([3, 4]) and view.zone.min == 1 and view.zone.max == 1, "the Stadium only offers Fire Energy and requires exactly one card")
		check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels the Stadium before paying")
		view = native_act(native, 0, {"kind": "cancel_zone"})
		check(view.board[0].hand_count == 5 and view.legal_actions.has({"kind": "use_stadium"}), "canceling keeps the hand and Stadium action available")
		check(game.act("declare_stadium", 0), "Godot reopens Heat Factory")
		view = native_act(native, 0, {"kind": "use_stadium"})
		view = native_act(native, 0, {"kind": "select_zone", "index": 4})
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the chosen physical Energy survives a checkpoint")
		check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot discards the second Fire Energy to use Heat Factory")
		view = native_act(resumed, 0, {"kind": "confirm_zone"})
		check(view.board[0].discard == [fire] and view.board[0].hand_count == 6 and view.board[0].deck_count == 0, "Heat Factory draws up to three cards and uses the available two")
		check(not view.legal_actions.has({"kind": "use_stadium"}), "Heat Factory is spent for the acting player")
		compare_position(game, rules, view, 0)
		check(game.act("end", 0), "Godot passes Heat Factory to the opponent")
		view = native_act(resumed, 0, {"kind": "end"})
		check(game.act("declare_stadium", 1), "Godot lets the other player use Heat Factory")
		view = native_act(resumed, 1, {"kind": "use_stadium"})
		check(game.act("effect_choice", 1, game.interaction.token, null, [0]), "Godot pays the opponent's Fire Energy")
		view = native_act(resumed, 1, {"kind": "select_zone", "index": 0})
		view = native_act(resumed, 1, {"kind": "confirm_zone"})
		check(view.board[1].discard == [fire] and view.board[1].hand_count == 5 and view.board[1].deck_count == 0, "the opponent can draw three cards on their own turn")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_HEAT_FACTORY_PASS cases=2")

func check_legacy_heat_factory(rules: Dictionary) -> void:
	var factory := "CSM1aC_148"
	var fire := "CSM1DC_FIR"
	var basic := "CSM1DC_028"
	var deck := {basic: 4, fire: 55, factory: 1}
	var opponent := {basic: 4, fire: 56}
	var seed_value := 18
	var game := Match.new(spec, false, deck, {"deck": deck, "opponent": opponent, "seed": seed_value, "actions": []})
	var pending := game.gsm.get_pending_decision_snapshot()
	var chooser: int = pending.owner_player_index
	check(game.act("first", chooser, chooser == 0), "Godot lets the Stadium owner take the first turn")
	pending = game.gsm.get_pending_decision_snapshot()
	if pending.get("kind") == "mulligan_extra_draw":
		check(game.act("bonus", pending.owner_player_index, 0), "Godot declines the mulligan bonus")
	for side in 2:
		check(game.act("lead", side, find_hand(game.gsm.game_state.players[side], basic)), "Godot places the opening Pokémon")
	check(game.act("ready", 1), "Godot starts the legacy fixture")
	var own := game.gsm.game_state.players[0]
	check(game.act("declare_play_stadium", 0, find_hand(own, factory)), "Godot plays the Stadium from the opening hand")
	check(game.act("declare_stadium", 0), "Godot logs the first Stadium activation")
	check(game.act("cancel_effect", 0, game.interaction.token), "Godot logs the canceled cost")
	check(game.act("declare_stadium", 0), "Godot logs the second Stadium activation")
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var import_log := func() -> Dictionary:
		return command(native, {"kind": "restore_legacy", "rules": rules,
			"save": {"seed": seed_value, "deck": deck, "opponent": opponent, "actions": game.journal}})
	var view: Dictionary = import_log.call()
	check(view.phase.kind == "zone_select" and view.zone.min == 1, "the legacy save restores the unpaid Stadium cost")
	check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot logs the second eligible Fire Energy")
	view = import_log.call()
	check(view.board[0].discard == [fire] and view.board[0].hand_count == 8, "the legacy save restores the discard and three draws")
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_LEGACY_HEAT_FACTORY_PASS")

func check_energy_and_supporter_passives(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var grass := "CSM1DC_GRA"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["normal", "dense", "water", "new_attach"]:
		var dense := mode == "dense"
		var uid := "CSM1aC_009" if dense else "CSM1cC_036" if mode == "water" else "CSM1aC_004"
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": uid, "damage": 0, "energy": [grass, grass] if dense else [water, water, water] if mode == "water" else [water, water, double] if mode == "new_attach" else [water, water, water, double]}, "bench": [{"uid": "CSM1DC_003" if dense else "CSM1aC_009", "damage": 0, "energy": []}], "hand": [water], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var source := {"kind": "active"} if dense else {"kind": "bench", "index": 0}
		var index := 0 if dense else 1
		check(game.gsm.can_use_attack(0, index) == (mode == "water"), "the active attacker initially uses its attached Energy's own types")
		check(game.act("declare_ability", 0, 0, select_slot(game.gsm.game_state.players[0], source)), "Godot activates Typhlosion's Burning Energy")
		view = native_act(native, 0, {"kind": "activate_ability", "source": source, "index": 0})
		if mode == "new_attach":
			check(game.act("attach", 0, find_hand(game.gsm.game_state.players[0], water), game.gsm.game_state.players[0].active_pokemon), "Godot attaches another Energy after Burning Energy")
			view = native_act(native, 0, {"kind": "attach", "uid": water, "target": {"kind": "active"}})
		var can_attack: bool = mode != "water"
		check(game.gsm.can_use_attack(0, index) == can_attack and view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "attack" and action.index == index) == can_attack, "Burning Energy changes all current and later field Energy to Fire while retaining Double Colorless and Dense Jungle supply counts")
		check(not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability"), "each Typhlosion activates its ability once per turn")
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the current-turn Energy conversion survives replay")
		native = resumed
		check(game.act("end", 0) and game.act("end", 1), "Godot expires the Energy conversion on the next turn")
		view = native_act(native, 0, {"kind": "end"}); view = native_act(native, 1, {"kind": "end"})
		check(game.gsm.can_use_attack(0, index) == (mode == "water"), "the temporary Fire types expire and underlying physical Energy is retained")
		compare_position(game, rules, view, 0); game.dispose()
	for uid: String in ["CSM1DC_288", "CSM1aC_140", "CSM1aC_185"]:
		for active_source in [false, true]:
			var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
				{"active": {"uid": "CSM1aC_075" if active_source else "CSM1DC_028", "damage": 0, "energy": []}, "bench": [] if active_source else [{"uid": "CSM1aC_075", "damage": 0, "energy": []}], "hand": [uid], "deck": [fire, water, grass, fire], "prizes": [fire, fire], "discard": []},
				{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], uid)), "Godot declares Steven's Resolve")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": uid, "target": null})
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects a card for Steven's Resolve")
			view = native_act(native, 0, {"kind": "select_zone", "index": 0}); view = native_act(native, 0, {"kind": "confirm_zone"})
			check(view.actor == (0 if active_source else 1) and view.turn == (5 if active_source else 6), "Metagross's active-only Extend keeps Steven's Resolve from ending the turn")
			compare_position(game, rules, view, 0); game.dispose()
	print("RUST_ENERGY_AND_SUPPORTER_PASSIVES_PASS cases=10")

func check_opponent_retreat_aura(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var basic := "CSM1DC_028"
	var aura := "CSM1aC_066"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["active", "bench", "two", "own", "none"]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": basic, "damage": 0, "energy": [fire]}, "bench": [{"uid": aura if mode == "own" else basic, "damage": 0, "energy": []}], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": aura if mode in ["active", "two"] else basic, "damage": 0, "energy": []}, "bench": [{"uid": aura, "damage": 0, "energy": []}] if mode in ["bench", "two"] else [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var expected := 3 if mode == "two" else 2 if mode in ["active", "bench"] else 1
		check(game.gsm.effect_processor.get_effective_retreat_cost(game.gsm.game_state.players[0].active_pokemon, game.gsm.game_state) == expected, "Alolan Dugtrio's retreat increase reads opposing active and benched sources and stacks each copy")
		check(view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "retreat") == (expected == 1), "one Energy can retreat only when there is no opposing Tangling Hair source")
		compare_position(game, rules, view, 0); game.dispose()
	print("RUST_OPPONENT_RETREAT_AURA_PASS cases=5")

func check_target_damage_affinity(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["weakness", "resistance", "bench"]:
		var defender := "CSM1bC_063" if mode == "resistance" else "CSM1DC_195"
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1aC_066", "damage": 0, "energy": [fire, fire, fire]}, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": defender, "damage": 0, "energy": []}, "bench": [{"uid": defender, "damage": 0, "energy": []}], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot declares Alolan Dugtrio's targeted attack")
		check(game.act("effect_choice", 0, game.interaction.token, null, [1 if mode == "bench" else 0]), "Godot chooses its recipient")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "bench", "index": 0} if mode == "bench" else {"kind": "active"}})
		var recipient: Dictionary = view.board[1].bench[0] if mode == "bench" else view.board[1].active
		check(recipient.damage == 50, "Alolan Dugtrio's secondary damage ignores both Weakness and Resistance on the chosen recipient")
		compare_position(game, rules, view, 0); game.dispose()
	print("RUST_TARGET_DAMAGE_AFFINITY_PASS cases=3")

func check_spread_energy_payment(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var lightning := "CSM1DC_LIG"
	var rainbow := "CSM1aC_151"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := []
	for uid: String in ["CSM1cC_036", "CSM1cC_173", "CSM1cC_203"]:
		for mode: String in ["active", "bench", "shield"]: cases.append({"uid": uid, "mode": mode})
	for mode: String in ["active", "bench"]: cases.append({"uid": "CSM1DC_090", "mode": mode})
	for test: Dictionary in cases:
		var fini: bool = test.uid != "CSM1DC_090"
		var energy: Array = [water, rainbow, water] if fini else [lightning, rainbow, lightning]
		var target := {"kind": "bench", "index": 0} if test.mode == "bench" else {"kind": "active"}
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": test.uid, "damage": 0, "energy": energy}, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1bC_014" if test.mode == "shield" else "CSM1aC_090", "damage": 0, "energy": []}, "bench": [{"uid": "CSM1aC_090", "damage": 0, "energy": []}], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 1 if fini else 0), "Godot declares the attack with an Energy discard before targeting")
		view = native_act(native, 0, {"kind": "attack", "index": 1 if fini else 0, "target": {"kind": "active"}})
		if fini:
			check(view.phase.kind == "attack_payment" and game.interaction.current_step().id == "a_discard_own_energy", "Tapu Fini chooses Energy payment before choosing its damage recipient")
			check(game.act("effect_choice", 0, game.interaction.token, null, [1, 0]), "Godot selects Rainbow and basic Water Energy as the two Water units")
			view = native_act(native, 0, {"kind": "pay_attack_energy", "indices": [1, 0]})
		check(view.phase.kind == "damage_targets" and game.interaction.current_step().id == "a_damage_targets", "both engines next offer the field damage recipients")
		if fini: check(not game.interaction.can_cancel() and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "cancel_attack"), "choosing the Energy payment commits the later target selection")
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the payment and pending target survive checkpoint replay")
		native = resumed
		check(game.act("effect_choice", 0, game.interaction.token, null, [1 if test.mode == "bench" else 0]), "Godot confirms the recipient of the paid attack")
		view = native_act(native, 0, {"kind": "select_damage_target", "target": target})
		view = native_act(native, 0, {"kind": "confirm_damage_targets"})
		check(view.board[0].active.energy == ([water] if fini else []) and view.board[0].discard == ([rainbow, water] if fini else energy), "the Energy discard occurs exactly once and retains physical selection order")
		var recipient: Dictionary = view.board[1].bench[0] if test.mode == "bench" else view.board[1].active
		check(recipient.damage == (0 if test.mode == "shield" else 120 if fini else 150), "target damage evaluates low-Energy protection after paying the attack's discard")
		compare_position(game, rules, view, 0); game.dispose()
	print("RUST_SPREAD_ENERGY_PAYMENT_PASS cases=11")

func check_multiple_damage_targets(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for uid: String in ["CSM1DC_096", "CSM1DC_127", "CSM1DC_060", "CSM1DC_062"]:
		for mode: String in ["normal", "scarce", "cancel"]:
			var own_target := uid == "CSM1DC_096"
			var index := 1 if uid in ["CSM1DC_096", "CSM1DC_060"] else 0
			var target_scope: String = rules.pokemon[uid].attacks[index].spread.scope
			var own_bench: Array = [] if mode == "scarce" else [{"uid": "CSM1aC_090", "damage": 0, "energy": []}, {"uid": "CSM1aC_090", "damage": 0, "energy": []}]
			var enemy_bench: Array = [] if mode == "scarce" else [{"uid": "CSM1aC_090", "damage": 0, "energy": []}, {"uid": "CSM1aC_090", "damage": 0, "energy": []}]
			var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
				{"active": {"uid": uid, "damage": 0, "energy": ["CSM1DC_WAT", "CSM1DC_WAT", "CSM1DC_WAT", "CSM1DC_LIG", "CSM1DC_LIG", "CSM1DC_FIG", "CSM1DC_MET"]}, "bench": own_bench, "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
				{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": enemy_bench, "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			check(game.act("declare_attack", 0, index), "Godot declares an attack with chosen damage recipients")
			view = native_act(native, 0, {"kind": "attack", "index": index, "target": {"kind": "active"}})
			if mode != "scarce" or target_scope == "opponent_any":
				check(game.interaction.current_step().id == "a_damage_targets" and view.phase.kind == "damage_targets", "both engines request distinct damage recipients")
				if mode == "cancel":
					check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels a pending damage selection")
					view = native_act(native, 0, {"kind": "cancel_attack"})
				else:
					var choices: Array = [0] if own_target or mode == "scarce" else [1, 0]
					var targets: Array = []
					for chosen: int in choices:
						var target := {"kind": "active"} if target_scope == "opponent_any" and chosen == 0 else {"kind": "bench", "index": chosen - 1 if target_scope == "opponent_any" else chosen}
						targets.append(target)
						view = native_act(native, 0, {"kind": "select_damage_target", "target": target})
					check(not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "select_damage_target"), "the printed number of recipients prevents duplicate or excess targeting")
					var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
					var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
					check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "multiple recipients retain selection order through a pending checkpoint")
					native = resumed
					check(game.act("effect_choice", 0, game.interaction.token, null, choices), "Godot confirms the same damage recipients")
					view = native_act(native, 0, {"kind": "confirm_damage_targets"})
			if mode != "cancel":
				var main := 120 if own_target else 40 if uid == "CSM1DC_060" else 30 if uid == "CSM1DC_062" else 0
				check(view.board[1].active.damage == main, "selected damage preserves the attack's separate main damage")
				if mode == "normal":
					var expected := 30 if own_target or uid == "CSM1DC_062" else 40 if uid == "CSM1DC_060" else 10
					check(view.board[0 if own_target else 1].bench[0].damage == expected, "the first chosen Bench target takes exactly the printed damage")
					if uid in ["CSM1DC_127", "CSM1DC_060"]: check(view.board[1].bench[1].damage == expected, "the second distinct Bench target is damaged independently")
			if mode == "scarce" and target_scope != "opponent_any": check(game.interaction == null and view.actor == 1, "an empty eligible Bench skips selection while the attack still finishes")
			compare_position(game, rules, view, 0); game.dispose()
	print("RUST_MULTIPLE_DAMAGE_TARGETS_PASS cases=12")

func check_froakie_retreat_regression(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var rainbow := "CSM1aC_151"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["water", "rainbow", "fire", "double", "empty", "bench_water", "bench_rainbow", "suppressed"]:
		var bench_source := mode.begins_with("bench")
		var energy: Array = [] if mode in ["empty", "bench_water", "bench_rainbow"] else [water] if mode in ["water", "suppressed"] else [rainbow] if mode == "rainbow" else [double] if mode == "double" else [fire]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_028" if bench_source else "CSM1DC_071", "damage": 0, "energy": [fire] if bench_source else energy}, "bench": [{"uid": "CSM1DC_071" if bench_source else "CSM1DC_028", "damage": 0, "energy": [rainbow] if mode == "bench_rainbow" else [water] if bench_source else []}], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		# Ability suppression for GX Pokémon does not suppress this regular Froakie.
		if mode == "suppressed": initial.players[1].active.uid = "CSM1cC_026"
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var free: bool = mode in ["water", "rainbow", "suppressed"]
		var expected := 0 if free else 1
		check(game.gsm.effect_processor.get_effective_retreat_cost(game.gsm.game_state.players[0].active_pokemon, game.gsm.game_state) == expected, "Froakie's Water Energy ability uses the damage engine's retreat hook, counts attached Rainbow, and applies only to itself")
		check(view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "retreat" and action.energy.is_empty()) == free, "native free retreat agrees with the printed attached Water requirement")
		compare_position(game, rules, view, 0); game.dispose()
	print("RUST_FROAKIE_RETREAT_REGRESSION_PASS cases=8")

func check_legacy_energy_switch_targets(rules: Dictionary) -> void:
	var water := "CSM1DC_WAT"
	var item := "CSM1DC_232"
	var counts := {"CSM1DC_028": 4, "CSM1DC_001": 4, "CSM1DC_232": 4, "CSM1DC_WAT": 48}
	var cases := 0
	for seed_value in 40:
		var game := Match.new(spec, false, counts, {"deck": counts, "opponent": counts, "seed": seed_value, "actions": []})
		var state := game.gsm.game_state
		var pending := game.gsm.get_pending_decision_snapshot()
		if pending.get("kind") == "choose_starting_player": check(game.act("first", int(pending.owner_player_index), true), "Godot chooses the first player for the legacy Energy Switch fixture")
		while game.gsm.get_pending_decision_snapshot().get("kind") == "mulligan_extra_draw":
			check(game.act("bonus", int(game.gsm.get_pending_decision_snapshot().owner_player_index), 0), "Godot declines mulligan bonuses")
		for side in 2:
			for card: CardInstance in state.players[side].hand.duplicate():
				if card.is_basic_pokemon():
					check(game.act("lead" if state.players[side].active_pokemon == null else "reserve", side, card), "Godot places the legacy Energy Switch field")
		check(game.act("ready", 1), "Godot starts the legacy Energy Switch turn")
		var side: int = state.current_player_index
		var own := state.players[side]
		if own.bench.is_empty() or find_hand(own, item) == null or find_hand(own, water) == null:
			game.dispose(); continue
		check(game.act("attach", side, find_hand(own, water), own.active_pokemon), "Godot attaches the only field Energy to the active source")
		check(game.act("declare_trainer", side, find_hand(own, item)), "Godot opens the compact Energy Switch assignment")
		check(not game.act("effect_choice", side, game.interaction.token, null, [[0, 0]]), "Energy Switch rejects moving an Energy onto the same source Pokémon")
		if game.interaction == null: game.dispose(); cases += 1; continue
		var choices := game.ai_choices()
		check(normalized(choices) == normalized([[0, 1]]), "V1 AI chooses the first other field Pokémon using the shared exclusion map")
		check(game.act("effect_choice", side, game.interaction.token, null, choices), "Godot moves the active Energy to the first eligible Bench target")
		check(own.active_pokemon.attached_energy.is_empty() and own.bench[0].attached_energy.size() == 1, "Energy Switch transfers the selected physical card to a different Pokémon")
		var save := {"seed": seed_value, "deck": counts, "opponent": counts, "actions": game.journal}
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var restored: Dictionary = JSON.parse_string(native.call("command", JSON.stringify(wire_integers({"kind": "restore_legacy", "rules": rules, "save": save}))))
		check(restored.status == "ok", "legacy Energy Switch restores the shared physical field indices: " + str(restored.get("message", "")))
		if restored.status == "ok": compare_position(game, rules, restored.position, 0)
		game.dispose(); cases += 1
		if cases == 3: break
	check(cases == 3, "legacy Energy Switch covers three independent seeded openings")
	print("RUST_LEGACY_ENERGY_SWITCH_TARGETS_PASS cases=", cases)

func check_filtered_zone_cost(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var rainbow := "CSM1aC_151"
	var double := "CSM1DC_324"
	var uid := "CSM1DC_306"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["water", "rainbow", "one", "double", "empty", "cancel"]:
		var energy: Array = [water, rainbow] if mode == "rainbow" else [water, double] if mode == "double" else [water] if mode == "one" else [water, water]
		var hand: Array = [uid, fire, double]; hand.append_array(energy)
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": hand, "deck": [] if mode == "empty" else [fire, "CSM1DC_237", water], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if mode in ["one", "double", "empty", "rainbow"]:
			check(not game.can_train(0, find_hand(state.players[0], uid)) and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "play_trainer" and action.uid == uid), "Crasher Wake needs two Water Energy cards and a nonempty deck; unattached Rainbow and Double Colorless cannot pay")
		else:
			check(game.act("declare_trainer", 0, find_hand(state.players[0], uid)), "Godot declares the filtered discard-cost Supporter")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": uid, "target": null})
			check(normalized(view.zone.eligible) == normalized([3, 4]) and game.interaction.current_step().items.size() == 2, "the cost offers physical Basic Water cards while excluding unrelated Energy")
			if mode == "cancel":
				check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels before paying the filtered cost")
				view = native_act(native, 0, {"kind": "cancel_zone"})
			else:
				check(game.act("effect_choice", 0, game.interaction.token, null, [1, 0]), "Godot chooses the two Water Energy in order")
				view = native_act(native, 0, {"kind": "select_zone", "index": 4})
				view = native_act(native, 0, {"kind": "select_zone", "index": 3})
				view = native_act(native, 0, {"kind": "confirm_zone"})
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the filtered cost and its physical selection order survive pending-search checkpoint replay")
				native = resumed
				check(game.act("effect_choice", 0, game.interaction.token, null, [1, 0]), "Godot searches for any two cards")
				view = native_act(native, 0, {"kind": "select_zone", "index": 1})
				view = native_act(native, 0, {"kind": "select_zone", "index": 0})
				view = native_act(native, 0, {"kind": "confirm_zone"})
				check(view.board[0].discard == [energy[1], energy[0], uid] and view.board[0].hand_count == 4 and view.random_events == game.gsm.random_event_port.event_cursor(), "the Supporter pays only the selected Water Energy and resolves the two-card search and shuffle once")
		compare_position(game, rules, view, 0); game.dispose()
	print("RUST_FILTERED_ZONE_COST_PASS cases=6")

func check_attack_extensions_seven(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var fairy := "CSM1DC_FAI"
	var basic := "CSM1DC_028"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := []
	for uid: String in ["CSM1DC_108", "CSM1DC_195", "CSM1cC_084"]:
		for mode: String in ["counters", "goggles"]: cases.append({"uid": uid, "mode": mode})
	for uid: String in ["CSM1aC_063", "CSM1aC_176", "CSM1aC_197"]:
		for mode: String in ["prizes", "short"]: cases.append({"uid": uid, "mode": mode})
	for mode: String in ["asleep", "awake", "sleep_empty"]: cases.append({"uid": "CSM1DC_197", "mode": mode})
	for test: Dictionary in cases:
		var counters: bool = test.mode in ["counters", "goggles"]
		var reset: bool = test.mode in ["prizes", "short"]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": test.uid, "damage": 60 if counters else 0, "energy": [fairy, fairy, fire]}, "bench": [{"uid": basic, "damage": 40 if counters else 0, "energy": []}], "hand": [], "deck": [] if test.mode == "short" else [basic, fairy, fire], "prizes": [fire] if test.mode == "short" else [fire, fairy], "discard": []},
			{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": [] if test.mode == "sleep_empty" else ["CSM1DC_324", fire]}, "bench": [{"uid": basic, "damage": 0, "energy": []}], "hand": [], "deck": [fairy] if test.mode == "short" else [basic, fairy, fire], "prizes": [fire] if test.mode == "short" else [fire, fairy], "discard": []},
		]}
		if test.mode == "goggles": initial.players[1].active["tool"] = "CSM1aC_135"
		if test.mode in ["asleep", "sleep_empty"]: initial.players[1].active["conditions"] = {"movement": "asleep"}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		if test.mode == "goggles": state.players[1].active_pokemon.attached_tool = CardInstance.create(records["CSM1aC_135"], 1)
		if test.mode in ["asleep", "sleep_empty"]: state.players[1].active_pokemon.set_status("asleep", true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var index := 2 if reset or test.uid in ["CSM1DC_195", "CSM1cC_084"] else 0
		check(game.act("declare_attack", 0, index), "Godot declares the counter, prize-reset or sleeping Energy attack")
		view = native_act(native, 0, {"kind": "attack", "index": index, "target": {"kind": "active"}})
		if counters:
			var expected := 0 if test.mode == "goggles" else 80 if test.uid == "CSM1DC_108" else 100
			check(view.board[1].active.damage == expected and view.board[0].active.damage == (60 if test.mode == "goggles" else 20 if test.uid == "CSM1DC_108" else 0) and view.board[0].bench[0].damage == (40 if test.mode == "goggles" else 0), "field counter transfer obeys each source's cap and does not remove counters when Goggles protects the recipient")
		elif reset:
			check(view.board[0].prizes_remaining == (1 if test.mode == "short" else 3) and view.board[1].prizes_remaining == (2 if test.mode == "short" else 3), "Stinger GX shuffles each side's current prizes back in physical order and deals up to three fresh prizes")
			check(view.gx_used[0] and view.random_events == game.gsm.random_event_port.event_cursor(), "resetting both prize layouts consumes exactly the reference shuffle stream")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "replacement prize identities and the GX flag survive checkpoint replay")
		else:
			check(view.board[1].active.energy == (["CSM1DC_324", fire] if test.mode == "awake" else []), "sleeping Energy removal uses the pre-checkup sleep condition and preserves awake attachments")
		compare_position(game, rules, view, 0); game.dispose()
	print("RUST_ATTACK_EXTENSIONS_SEVEN_PASS cases=15")

func check_two_sided_attack_switch(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var basic := "CSM1DC_028"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for own_bench in [false, true]:
		for enemy_bench in [false, true]:
			var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
				{"active": {"uid": "CSM1cC_080", "damage": 0, "energy": ["CSM1DC_FAI"]}, "bench": [{"uid": basic, "damage": 0, "energy": []}, {"uid": "CSM1DC_131", "damage": 0, "energy": []}] if own_bench else [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
				{"active": {"uid": basic, "damage": 0, "energy": []}, "bench": [{"uid": "CSM1DC_131", "damage": 0, "energy": []}] if enemy_bench else [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			check(game.act("declare_attack", 0, 0), "Godot declares Floette's two-sided switch")
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			if enemy_bench:
				check(game.interaction.current_step().id == "a_switch_1", "Floette chooses the opponent's replacement first")
				check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses the opposing replacement")
				view = native_act(native, 0, {"kind": "choose_switch_bench", "bench": 0})
			if own_bench:
				check(game.interaction.current_step().id == "switch_target", "Floette then chooses its own replacement")
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the two-step attack preserves its opposing choice through checkpoint replay")
				native = resumed
				check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot switches Floette out")
				view = native_act(native, 0, {"kind": "choose_switch_bench", "bench": 0})
				check(view.board[0].bench[0].uid == "CSM1cC_080" and view.board[0].bench[1].uid == "CSM1DC_131", "the outgoing attacker occupies the incoming Pokémon's original Bench position")
			check(view.actor == 1 and view.turn == 6, "the two-sided switch completes the attack even when either Bench is empty")
			compare_position(game, rules, view, 0); game.dispose()
	print("RUST_TWO_SIDED_ATTACK_SWITCH_PASS cases=4")

func check_zone_extensions(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var basic := "CSM1DC_028"
	var potion := "CSM1DC_237"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := []
	for uid: String in ["CSM1aC_014", "CSM1aC_169", "CSM1aC_191"]:
		for mode: String in ["revive", "full", "empty"]: cases.append({"uid": uid, "mode": mode})
	for count in [0, 1, 3]: cases.append({"uid": "CSM1DC_061", "mode": "bench_limit", "count": count})
	for seed_value in 4: cases.append({"uid": "CSM1cC_081", "mode": "coin", "seed": seed_value})
	var outcomes := {}
	for test: Dictionary in cases:
		var bench := []
		if test.mode == "full":
			for _i in 5: bench.append({"uid": basic, "damage": 0, "energy": []})
		var enemy_bench := []
		for _i in int(test.get("count", 1)): enemy_bench.append({"uid": basic, "damage": 0, "energy": []})
		var initial := {"seed": test.get("seed", 0), "acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": test.uid, "damage": 0, "energy": [fire, fire, fire]}, "bench": bench, "hand": [], "deck": [basic, fire, basic, basic, fire], "prizes": [fire, fire], "discard": [potion] if test.mode == "coin" else [fire] if test.mode == "empty" else [fire, "CSM1aC_004", basic, "CSM1aC_014"]},
			{"active": {"uid": basic, "damage": 0, "energy": []}, "bench": enemy_bench, "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if test.mode == "coin":
			check(game.act("declare_ability", 0, 0, state.players[0].active_pokemon), "Godot flips for Florges's Wondrous Gift")
			view = native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "active"}, "index": 0})
			var heads: bool = game.gsm.coin_flipper.consumed[0]
			outcomes[heads] = true
			if heads:
				check(game.interaction != null and not game.interaction.can_cancel() and normalized(view.zone.eligible) == normalized([0]), "a successful coin offers an Item from the discard pile without allowing cancellation")
				check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot puts the selected discarded Item on top of the deck")
				view = native_act(native, 0, {"kind": "select_zone", "index": 0})
				view = native_act(native, 0, {"kind": "confirm_zone"})
			check(view.random_events == 1 and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability"), "either coin result consumes exactly one flip and the once-per-turn ability")
			check(game.act("end", 0) and game.act("end", 1), "Godot draws the next own-turn card")
			view = native_act(native, 0, {"kind": "end"}); view = native_act(native, 1, {"kind": "end"})
			check(game.gsm.game_state.players[0].hand[0].card_data.get_uid() == (potion if heads else basic), "Wondrous Gift puts the recovered Item exactly on top, without shuffling")
		else:
			var index := 0 if test.mode == "bench_limit" else 2
			check(game.act("declare_attack", 0, index), "Godot declares a bounded Bench placement attack")
			view = native_act(native, 0, {"kind": "attack", "index": index, "target": {"kind": "active"}})
			var count := int(test.get("count", 2)) if test.mode not in ["full", "empty"] else 0
			if count > 0:
				check(game.interaction.current_step().items.size() == (2 if test.mode == "revive" else 3) and view.zone.max == count, "the placement cap combines card filters, printed limit and opponent Bench count")
				var selected: Array = [1, 3] if test.mode == "revive" else [0, 2, 3].slice(0, count)
				var godot_selected: Array = [0, 1] if test.mode == "revive" else [0, 1, 2].slice(0, count)
				for chosen: int in selected: view = native_act(native, 0, {"kind": "select_zone", "index": chosen})
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "discard revival and bounded searches retain selected physical cards through checkpoint replay")
				native = resumed
				check(game.act("effect_choice", 0, game.interaction.token, null, godot_selected), "Godot confirms the chosen Pokémon placement")
				view = native_act(native, 0, {"kind": "confirm_zone"})
			check(view.board[0].bench.size() == (5 if test.mode == "full" else count), "Bench capacity and opponent counts are applied before placement")
			if test.mode == "revive": check(view.board[0].bench[0].uid == "CSM1aC_004" and not view.board[0].bench[0].has("underneath"), "Ho-Oh revives a Stage 2 GX directly without an evolution stack")
		compare_position(game, rules, view, 0); game.dispose()
	check(outcomes.size() == 2, "Florges recovery covers both coin outcomes")
	print("RUST_ZONE_EXTENSIONS_PASS cases=16")

func check_nest_ball_without_targets(rules: Dictionary) -> void:
	var uid := "CSM1DC_247"
	var basic := "CSM1DC_028"
	var deck := ["CSM1DC_FIR", "CSM1DC_WAT", "CSM1DC_029"]
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
		{"active": {"uid": basic, "damage": 0, "energy": []}, "bench": [],
			"hand": [uid], "deck": deck, "prizes": ["CSM1DC_FIR"], "discard": []},
		{"active": {"uid": basic, "damage": 0, "energy": []}, "bench": [],
			"hand": [], "deck": deck, "prizes": ["CSM1DC_FIR"], "discard": []},
	]}
	var game := reference_dealt(initial, records)
	game.native = preload("res://NativeMatch.gd").new()
	game.native.session = ClassDB.instantiate("PtcgBattle")
	game.native.install(command(game.native.session, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}}))
	var owner := game.gsm.game_state.players[0]
	var item := owner.hand[0]
	check(game.act("declare_trainer", 0, item), "Nest Ball starts a search even when there are no Basic Pokémon")
	var step := game.interaction.current_step()
	var visible_deck: Array = step.card_items.map(func(card: CardInstance) -> String: return card.card_data.get_uid())
	check(visible_deck == deck and step.items.is_empty() and step.readonly, "Nest Ball immediately opens the full deck with no selectable cards")
	var token := game.interaction.token
	check(not game.act("effect_choice", 0, token, null, [0]), "Nest Ball rejects picking an ineligible card")
	check(game.act("effect_choice", 0, token), "both engines accept a zero-card confirmation")
	check(game.interaction == null and item in owner.discard_pile and owner.bench.is_empty() and owner.deck.size() == deck.size()
		and owner.shuffle_count == 1, "Nest Ball consumes the Item, shuffles once, and returns to the board")
	game.dispose()

func check_move_items(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var double := "CSM1DC_324"
	var rainbow := "CSM1aC_151"
	var basic := "CSM1DC_028"
	var active := {"kind": "active"}
	var bench := {"kind": "bench", "index": 0}
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["counter", "cancel", "counter_ko", "counter_one", "counter_low", "counter_zero", "counter_alone", "counter_saved_order", "energy", "energy_bench", "energy_basic", "energy_alone"]:
		var counter := mode.begins_with("counter") or mode == "cancel"
		var uid := "CSM1DC_244" if counter else "CSM1DC_229"
		var active_damage := int({"counter_zero": 0, "counter_one": 10, "counter_low": 20, "counter_saved_order": 20}.get(mode, 40))
		var bench_damage := 40 if mode in ["counter_ko", "counter_saved_order"] else 0
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": basic, "damage": active_damage, "energy": []}, "bench": [] if mode == "counter_alone" else [{"uid": basic, "damage": bench_damage, "energy": []}], "hand": [uid], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": basic, "damage": 0, "energy": [fire] if mode == "energy_basic" else [fire, double]}, "bench": [] if mode == "energy_alone" else [{"uid": basic, "damage": 0, "energy": [fire] if mode == "energy_basic" else [rainbow]}], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if mode in ["counter_zero", "counter_alone", "energy_basic", "energy_alone"]:
			check(not game.can_train(0, find_hand(state.players[0], uid)) and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "play_trainer" and action.uid == uid), "movement Items require a valid physical source and a different destination")
		else:
			check(game.act("declare_trainer", 0, find_hand(state.players[0], uid)), "Godot declares the movement Item")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": uid, "target": null})
			if counter:
				check(view.phase.kind == "counter_move_source" and game.interaction.current_step().id == "a_counter_source", "Damage Mover opens the source choice")
				if mode == "cancel":
					check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels before choosing the damaged source")
					view = native_act(native, 0, {"kind": "cancel_counter_move"})
				else:
					var from_bench := mode == "counter_saved_order"
					if from_bench:
						check(normalized(view.counter_move.sources) == normalized([bench, active]), "Rust keeps earlier Damage Mover source indices")
						check(game.interaction.current_step().items == [state.players[0].bench[0], state.players[0].active_pokemon], "Godot keeps earlier Damage Mover source indices")
					check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses a damaged Pokémon")
					view = native_act(native, 0, {"kind": "choose_counter_source", "source": bench if from_bench else active})
					check(not game.interaction.can_cancel() and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "cancel_counter_move"), "choosing the counter source commits the Item")
					var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
					var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
					check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "counter movement retains its selected source through a checkpoint")
					native = resumed
					check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot moves the counters onto the other Pokémon")
					view = native_act(native, 0, {"kind": "choose_counter_target", "target": active if from_bench else bench})
					var expected_move := int({"counter_one": 10, "counter_low": 20}.get(mode, 30))
					check(view.board[0].active.damage == (active_damage + expected_move if from_bench else active_damage - expected_move)
						and view.board[0].discard.has(uid), "Damage Mover transfers the available counters up to three and consumes the Item")
					if mode != "counter_ko":
						check(view.board[0].bench[0].damage == (bench_damage - expected_move if from_bench else bench_damage + expected_move), "the other Pokémon receives exactly the counters removed")
					if mode == "counter_ko":
						check(view.phase.kind == "take_prize" and view.actor == 1 and view.board[0].bench.is_empty(), "moved counters can immediately knock out their recipient")
						check(game.act("prize", 1, 0), "Godot takes the counter-movement knockout prize")
						view = native_act(native, 1, {"kind": "take_prize", "slot": 0})
						check(view.actor == 0 and view.turn == 5, "the Item resumes its original turn after knockout prizes")
			else:
				check(game.interaction.current_step().id == "b_move_energy" and view.transfer.entries.size() == 2 and not game.interaction.can_cancel(), "Energy movement lists only the opponent's physical Special Energy and cannot be cancelled")
				var index := 1 if mode == "energy_bench" else 0
				check(game.act("effect_choice", 0, game.interaction.token, null, [index]), "Godot selects one opposing Special Energy")
				view = native_act(native, 0, {"kind": "select_transfer_energy", "index": index})
				view = native_act(native, 0, {"kind": "confirm_transfer_energy"})
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the opponent Energy's physical source survives a checkpoint")
				native = resumed
				check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses the opponent's other Pokémon")
				view = native_act(native, 0, {"kind": "assign_transfer_energy", "target": active if mode == "energy_bench" else bench})
				check(view.board[1].active.energy == ([fire, double, rainbow] if mode == "energy_bench" else [fire]) and view.board[1].bench[0].energy == ([] if mode == "energy_bench" else [rainbow, double]), "moving Special Energy preserves the target's attachment order without reattaching from hand")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_MOVE_ITEMS_PASS cases=12")

func check_fossil_rules(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var fossil := "CSM1cC_125"
	var basic := "CSM1DC_028"
	var active := {"kind": "active"}
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["play", "full", "discard_bench", "discard_active", "last", "evolve_skull", "evolve_tyrunt", "candy", "knockout", "basic_ko", "search", "recover"]:
		var field_fossil := mode not in ["play", "full", "search", "recover"]
		var own_active := fossil if mode in ["discard_active", "last"] else basic
		var bench: Array = [{"uid": fossil if field_fossil else basic, "damage": 20 if field_fossil else 0, "energy": []}]
		if mode in ["last", "search", "recover"]: bench = []
		if mode == "full":
			while bench.size() < 5: bench.append({"uid": basic, "damage": 0, "energy": []})
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": own_active, "damage": 0, "energy": []}, "bench": bench, "hand": [fossil, "CSM1cC_042", "CSM1cC_051", "CSM1cC_043", "CSM1DC_253", "CSM1DC_247", "CSM1DC_264"], "deck": [fossil, fire, basic, fire], "prizes": [fire, fire], "discard": [fossil]},
			{"active": {"uid": "CSM1cC_043" if mode == "basic_ko" else basic, "damage": 0, "energy": ["CSM1DC_FIG", "CSM1DC_FIG", "CSM1DC_FIG"]}, "bench": [{"uid": basic, "damage": 0, "energy": []}], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		if mode in ["knockout", "basic_ko"]:
			initial.acting_side = 1
			initial.players[0].active.uid = fossil
			initial.players[0].active.damage = 50
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if mode in ["play", "full"]:
			var card := find_hand(state.players[0], fossil)
			check(not game.gsm.can_setup_card(0, card) and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "bench" and action.uid == fossil), "a Fossil cannot be placed directly as a physical Basic")
			if mode == "play":
				check(game.act("declare_trainer", 0, card), "Godot plays Fossil as an Item into an empty Bench space")
				view = native_act(native, 0, {"kind": "play_trainer", "uid": fossil, "target": null})
				check(view.board[0].bench.back().uid == fossil and view.board[0].discard == [fossil], "the played Fossil remains on the field rather than being discarded as a resolved Item")
				check(not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "evolve" and action.target.get("index", -1) == 1), "Fossil cannot evolve on the turn it was played")
			else: check(not game.can_train(0, card) and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "play_trainer" and action.uid == fossil), "a full Bench prevents playing Fossil")
		elif mode in ["discard_bench", "discard_active", "last"]:
			var source := active if mode != "discard_bench" else {"kind": "bench", "index": 0}
			check(game.act("declare_ability", 0, 0, select_slot(state.players[0], source)), "Godot voluntarily discards the field Fossil")
			view = native_act(native, 0, {"kind": "activate_ability", "source": source, "index": 0})
			check(view.board[1].prizes_remaining == 2, "voluntary Fossil discard awards no prizes")
			if mode == "discard_active":
				check(view.phase.kind == "promote" and view.actor == 0, "discarding the Active Fossil requests its owner's replacement")
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the Fossil replacement survives checkpoint replay")
				native = resumed
				check(game.act("promote", 0, 0, state.players[0].bench[0]), "Godot replaces the discarded Fossil")
				view = native_act(native, 0, {"kind": "promote", "bench": 0})
				check(view.turn == 5 and view.phase.kind == "main" and view.actor == 0, "Fossil replacement resumes the original turn")
			if mode == "last": check(view.phase.kind == "won", "discarding the last Pokémon ends the game")
		elif mode.begins_with("evolve") or mode == "candy":
			var target := {"kind": "bench", "index": 0}
			var uid := "CSM1cC_043" if mode == "candy" else ("CSM1cC_042" if mode == "evolve_skull" else "CSM1cC_051")
			if mode == "candy":
				var item := "CSM1DC_253"
				check(game.act("declare_trainer", 0, find_hand(state.players[0], item)), "Godot allows Rare Candy on the field Basic Fossil")
				var items: Array = game.interaction.current_step().items
				var choice := items.find_custom(func(pair: Dictionary) -> bool: return pair.card.card_data.get_uid() == uid and pair.target_slot == state.players[0].bench[0])
				check(game.act("effect_choice", 0, game.interaction.token, null, [choice]), "Godot selects the Stage 2 Fossil evolution")
				view = native_act(native, 0, {"kind": "rare_candy", "item": item, "evolution": uid, "target": target})
			else:
				check(game.act("evolve", 0, find_hand(state.players[0], uid), state.players[0].bench[0]), "Godot evolves Fossil using its field identity")
				view = native_act(native, 0, {"kind": "evolve", "uid": uid, "target": target})
			check(view.board[0].bench[0].underneath == [fossil] and view.board[0].bench[0].damage == 20, "evolution retains the physical Item underneath and existing damage")
		elif mode in ["knockout", "basic_ko"]:
			var index := 1 if mode == "basic_ko" else 0
			check(game.act("declare_attack", 1, index), "Godot attacks the field Fossil")
			view = native_act(native, 1, {"kind": "attack", "index": index, "target": active})
			check(view.phase.kind == "take_prize" and view.phase.remaining == 1 and view.board[0].active == null, "a field Fossil is a Basic Pokémon worth one prize when knocked out")
		elif mode == "search":
			check(game.act("declare_trainer", 0, find_hand(state.players[0], "CSM1DC_247")), "Godot searches for a Basic Pokémon")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": "CSM1DC_247", "target": null})
			check(not view.search_choices.any(func(choice: Dictionary) -> bool: return choice.index == 0) and game.interaction.current_step().items.all(func(card: CardInstance) -> bool: return card.card_data.get_uid() != fossil), "Fossil is excluded from physical Basic Pokémon search")
			check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot declines Basic search")
			view = native_act(native, 0, {"kind": "search_basic", "index": null})
		else:
			check(not game.can_train(0, find_hand(state.players[0], "CSM1DC_264")) and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "play_trainer" and action.uid == "CSM1DC_264"), "a discarded Fossil does not qualify for Pokémon recovery")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_FOSSIL_RULES_PASS cases=12")

func check_peeking_red_card(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var potion := "CSM1DC_237"
	var double := "CSM1DC_324"
	var uid := "CSM1DC_248"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["shuffle", "keep", "empty_deck", "empty_hand"]:
		var should_shuffle := mode in ["shuffle", "empty_deck"]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [uid, uid], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [] if mode == "empty_hand" else [fire, potion, double], "deck": [] if mode == "empty_deck" else [grass, grass, grass, grass], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if mode == "empty_hand":
			check(not game.can_train(0, find_hand(state.players[0], uid)) and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "play_trainer" and action.uid == uid), "Peeking Red Card requires an opposing hand to inspect")
		else:
			check(game.act("declare_trainer", 0, find_hand(state.players[0], uid)), "Godot inspects the opposing hand before deciding to shuffle it")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": uid, "target": null})
			check(view.attack_hand.cards == [fire, potion, double] and not game.interaction.can_cancel(), "the revealed hand is visible before the irreversible decision")
			check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot acknowledges the revealed opposing hand")
			view = native_act(native, 0, {"kind": "confirm_attack_hand"})
			check(view.phase.kind == "attack_hand_shuffle" and game.interaction.current_step().id == "a_hand_shuffle", "both engines ask whether to shuffle after inspection")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "a pending shuffle decision survives checkpoint replay")
			native = resumed
			check(game.act("effect_choice", 0, game.interaction.token, null, [0 if should_shuffle else 1]), "Godot chooses whether to replace the inspected hand")
			view = native_act(native, 0, {"kind": "choose_hand_shuffle", "shuffle": should_shuffle})
			check(view.board[1].hand_count == 3 and view.board[1].deck_count == (0 if mode == "empty_deck" else 4) and view.board[0].discard == [uid] and (view.random_events > 0) == should_shuffle, "shuffling redraws the original hand size and declining consumes no randomness")
			check(game.act("declare_trainer", 0, find_hand(state.players[0], uid)), "Godot opens the second Peeking Red Card to inspect the resulting hand")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": uid, "target": null})
			var expected: Array = state.players[1].hand.map(func(card: CardInstance) -> String: return card.card_data.get_uid())
			check(view.attack_hand.cards == expected, "the replacement hand matches the exact deterministic shuffle and draw order")
			check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot finishes inspecting the replacement hand")
			view = native_act(native, 0, {"kind": "confirm_attack_hand"})
			check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot keeps the replacement hand")
			view = native_act(native, 0, {"kind": "choose_hand_shuffle", "shuffle": false})
		compare_position(game, rules, view, 0); game.dispose()
	print("RUST_PEEKING_RED_CARD_PASS cases=4")

func check_smoke_committed_choices(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var outcomes := {}
	for uid: String in ["CSM1aC_065", "CSM1DC_204", "CSM1DC_181"]:
		for seed_value in 4:
			var initial := {"seed": seed_value, "acting_side": 0, "first_side": 0, "turn": 5, "players": [
				{"active": {"uid": "CSM1aC_007", "damage": 0, "energy": [fire]}, "bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": [], "deck": [fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
				{"active": {"uid": uid, "damage": 0, "energy": [fire, fire, fire]}, "bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": [], "deck": [fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			check(game.act("declare_attack", 0, 0), "Godot applies Smokescreen before an interactive attack")
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			var index := 0 if uid == "CSM1aC_065" else 1
			check(game.act("declare_attack", 1, index), "Godot resolves the imposed attack check before building effect choices")
			view = native_act(native, 1, {"kind": "attack", "index": index, "target": {"kind": "active"}})
			var heads: bool = game.gsm.coin_flipper.consumed[0]
			outcomes[heads] = true
			if heads:
				check(game.interaction != null and not game.interaction.can_cancel() and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind in ["cancel_attack", "cancel_transfer", "cancel_arrange", "cancel_trainer"]), "a successful Smokescreen check commits deck ordering, Energy transfer and gust choices")
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the imposed check's commitment survives a pending-choice checkpoint")
			else: check(game.interaction == null and view.phase.kind == "main" and view.actor == 0, "a failed Smokescreen check ends the turn without opening an effect choice")
			check(view.random_events == 1 and game.gsm.coin_flipper.consumed.size() == 1, "pending effect choices do not repeat the imposed attack coin")
			game.dispose()
	check(outcomes.size() == 2, "committed Smokescreen choices cover heads and tails")
	print("RUST_SMOKE_COMMITTED_CHOICES_PASS cases=12")

func check_freezing_gaze(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var metal := "CSM1DC_MET"
	var policy := "CSM1bC_129"
	var band := "CSM1DC_269"
	var switch_item := "CSM1DC_257"
	var lele := "CSM1DC_121"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for uid: String in ["CSM1cC_026", "CSM1cC_171", "CSM1cC_193"]:
		for mode: String in ["active", "bench", "ability", "trigger", "switch_out"]:
			var ability := mode == "ability"
			var trigger := mode == "trigger"
			var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
				{"active": {"uid": "CSM1aC_090" if ability else "CSM1DC_028" if trigger else "CSM1aC_070", "damage": 0 if ability or trigger else 110, "energy": [metal, fire], "tool": null if ability or trigger else band},
					"bench": [{"uid": "CSM1aC_027", "damage": 0, "energy": []}] if ability else [], "hand": [lele] if trigger else [], "deck": ["CSM1DC_280", fire, fire, fire], "prizes": [fire, fire], "discard": []},
				{"active": {"uid": "CSM1aC_090" if mode == "bench" else uid, "damage": 0, "energy": [], "tool": policy},
					"bench": [{"uid": uid if mode == "bench" else "CSM1aC_090", "damage": 0, "energy": []}], "hand": [switch_item], "deck": [fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			var state := game.gsm.game_state
			if not ability and not trigger: state.players[0].active_pokemon.attached_tool = CardInstance.create(records[band], 0)
			state.players[1].active_pokemon.attached_tool = CardInstance.create(records[policy], 1)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			if ability:
				check(not game.gsm.effect_processor.can_use_ability(state.players[0].active_pokemon, state, 0) and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability" and action.source.kind == "active"), "an opposing active Glaceon disables the GX's activated ability")
				check(game.act("declare_ability", 0, 0, state.players[0].bench[0]), "Godot uses a regular Pokémon's ability under Freezing Gaze")
				view = native_act(native, 0, {"kind": "activate_ability", "index": 0, "source": {"kind": "bench", "index": 0}})
				check(view.board[1].active.conditions.burned, "Freezing Gaze leaves regular Pokémon abilities enabled")
			elif trigger:
				check(game.act("bench", 0, find_hand(state.players[0], lele)), "Godot benches Tapu Lele GX under Freezing Gaze")
				view = native_act(native, 0, {"kind": "bench", "uid": lele})
				check(view.phase.kind == "main" and game.interaction == null, "the opposing aura prevents a newly benched GX from offering its entry trigger")
			else:
				check(game.act("declare_attack", 0, 0), "Godot tests the suppressed GX damage ability")
				view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
				check(view.board[1].active.damage == (190 if mode == "bench" else 110), "Freezing Gaze disables Scizor's ability bonus from the active position while Choice Band keeps working")
				if mode == "switch_out":
					check(game.act("trainer", 1, find_hand(state.players[1], switch_item), state.players[1].bench[0]), "Godot switches Glaceon out of the active position")
					view = native_act(native, 1, {"kind": "switch", "item": switch_item, "bench": 0})
					check(game.act("end", 1), "Godot reaches the restored GX ability turn")
					view = native_act(native, 1, {"kind": "end"})
					var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
					var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
					check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "switching off the aura and restoring abilities survive checkpoint replay")
					native = resumed
					check(game.act("declare_attack", 0, 0), "Godot uses Scizor's restored ability")
					view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
					check(view.board[1].active.damage == 190, "a benched Glaceon immediately stops suppressing GX abilities")
			compare_position(game, rules, view, 0); game.dispose()
	print("RUST_FREEZING_GAZE_PASS cases=15")

func check_shared_healing(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var fairy := "CSM1DC_FAI"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["malasada", "damage_only", "blissey", "blissey_no_status"]:
		var ability := mode.begins_with("blissey")
		var has_status := mode in ["malasada", "blissey"]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1aC_090", "damage": 50, "energy": [], "conditions": {"poisoned": true, "burned": true, "movement": "confused"} if has_status else {}},
				"bench": [{"uid": "CSM1aC_108", "damage": 0, "energy": []}], "hand": ["CSM1DC_234"] if not ability else [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		if has_status:
			for status: String in ["poisoned", "burned", "confused"]: state.players[0].active_pokemon.set_status(status, true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if mode == "blissey_no_status":
			check(not game.gsm.effect_processor.can_use_ability(state.players[0].bench[0], state, 0) and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability" and action.source.kind == "bench"), "Blissey cannot cure damage without an existing special condition")
		else:
			if ability:
				check(game.act("declare_ability", 0, 0, state.players[0].bench[0]), "Godot uses Blissey's status cure from the bench")
				view = native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "bench", "index": 0}, "index": 0})
			else:
				check(game.act("declare_trainer", 0, find_hand(state.players[0], "CSM1DC_234")), "Godot plays Big Malasada")
				view = native_act(native, 0, {"kind": "play_trainer", "uid": "CSM1DC_234", "target": null})
			if has_status:
				check(view.phase.kind == "healing_condition" and game.interaction.current_step().id == "a_heal_condition" and not game.interaction.can_cancel(), "a one-condition cure offers the existing statuses without allowing cancellation")
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "a pending healing condition choice survives replay")
				native = resumed
				check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot cures only the burn")
				view = native_act(native, 0, {"kind": "choose_healing_condition", "status": "burned"})
				check(view.board[0].active.conditions == {"poisoned": true, "movement": "confused"}, "one-condition healing preserves the other existing conditions")
			check(view.board[0].active.damage == (50 if ability else 30), "Blissey cures without healing damage; Big Malasada heals twenty")
		compare_position(game, rules, view, 0); game.dispose()
	var coins := {}
	for trainer: bool in [false, true]:
		for seed_value in 4:
			var uid := "CSM1DC_254" if trainer else "CSM1aC_107"
			var initial := {"seed": seed_value, "acting_side": 0, "first_side": 0, "turn": 5, "players": [
				{"active": {"uid": "CSM1aC_090" if trainer else uid, "damage": 90 if trainer else 0, "energy": [fire, fire, fairy], "conditions": {"poisoned": true, "movement": "confused"} if trainer else {}},
					"bench": [{"uid": "CSM1aC_090", "damage": 40, "energy": []}], "hand": [uid] if trainer else [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
				{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			var state := game.gsm.game_state
			if trainer:
				state.players[0].active_pokemon.set_status("poisoned", true); state.players[0].active_pokemon.set_status("confused", true)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			check(game.act("declare_trainer" if trainer else "declare_attack", 0, find_hand(state.players[0], uid) if trainer else 0), "Godot flips the healing coin before offering a target")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": uid, "target": null} if trainer else {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			var heads: bool = game.gsm.coin_flipper.consumed[0]
			coins[heads] = true
			if heads:
				check(view.phase.kind == "healing_target" and not game.interaction.can_cancel(), "a revealed healing coin cannot be cancelled or rerolled")
				var target := {"kind": "active"} if trainer else {"kind": "bench", "index": 0}
				check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses the first eligible healing target")
				view = native_act(native, 0, {"kind": "choose_healing_target", "target": target})
			if trainer: check(view.board[0].active.damage == (30 if heads else 90) and view.board[0].active.has("conditions") != heads and view.board[0].discard == [uid], "Revival Herb heals sixty and clears all conditions only on heads while consuming either outcome")
			else: check(view.board[0].bench[0].damage == (10 if heads else 40) and view.actor == 1, "Chansey heals thirty on heads and ends the attack on either outcome")
			compare_position(game, rules, view, 0); game.dispose()
	check(coins.size() == 2, "coin healing covers heads and tails")
	for uid: String in ["CSM1bC_035", "CSM1bC_036", "CSM1cC_087"]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": uid, "damage": 0, "energy": [fire, grass, fairy]}, "bench": [{"uid": "CSM1aC_090", "damage": 40, "energy": []}], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot declares the shared thirty-point healing attack")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels a healing attack before choosing a target")
		view = native_act(native, 0, {"kind": "cancel_healing"})
		check(game.act("declare_attack", 0, 0), "Godot redeclares the healing attack")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot heals the damaged ally")
		view = native_act(native, 0, {"kind": "choose_healing_target", "target": {"kind": "bench", "index": 0}})
		check(view.board[0].bench[0].damage == 10 and view.actor == 1, "the shared attack heals one ally by thirty before ending the turn")
		compare_position(game, rules, view, 0); game.dispose()
	print("RUST_SHARED_HEALING_PASS cases=15")

func check_additional_random_damage(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var metal := "CSM1DC_MET"
	var lightning := "CSM1DC_LIG"
	var rainbow := "CSM1aC_151"
	var double := "CSM1DC_324"
	var potion := "CSM1DC_237"
	var policy := "CSM1bC_129"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var outcomes := {}
	for uid: String in ["CSM1DC_055", "CSM1bC_048"]:
		for seed_value in 4:
			var golem := uid == "CSM1bC_048"
			var initial := {"seed": seed_value, "acting_side": 0, "first_side": 0, "turn": 5, "players": [
				{"active": {"uid": uid, "damage": 0, "energy": [lightning, lightning, rainbow, double, fire] if golem else [water, water, fire]}, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
				{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			check(game.act("declare_attack", 0, 0 if golem else 1), "Godot declares the additional random damage attack")
			view = native_act(native, 0, {"kind": "attack", "index": 0 if golem else 1, "target": {"kind": "active"}})
			var flips: Array = game.gsm.coin_flipper.consumed
			check(flips.size() == (3 if golem else 1), "energy-count coins include supplied Lightning and Rainbow while excluding Double Colorless")
			var heads := flips.count(true)
			outcomes[flips[0]] = true
			check(view.board[1].active.damage == (heads * 80 if golem else 80 if flips[0] else 40), "coin branches apply the printed bonus from the same flip used by their status effect")
			if not golem: check(view.board[1].active.get("conditions", {}).get("movement", "") == ("" if flips[0] else "paralyzed"), "Tentacruel paralyzes only on the damage coin's tails outcome")
			compare_position(game, rules, view, 0); game.dispose()
	check(outcomes.size() == 2, "additional random damage covers heads and tails")
	for top: Array in [[fire, double], [potion, fire], [fire, potion], [potion, potion], [null, null]]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_035", "damage": 0, "energy": [fire, fire, fire]}, "bench": [], "hand": [], "deck": [] if top[0] == null else [top[0], fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": [], "tool": policy}, "bench": [], "hand": [], "deck": [] if top[1] == null else [top[1], fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		game.gsm.game_state.players[1].active_pokemon.attached_tool = CardInstance.create(records[policy], 1)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 1), "Godot uses Eruption against both top cards")
		view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		var count := int(top[0] == fire) + int(top[1] in [fire, double])
		check(view.board[1].active.damage == 80 + 60 * count and view.board[0].discard == ([] if top[0] == null else [top[0]]) and view.board[1].discard == ([] if top[1] == null else [top[1]]), "Eruption discards each available top card before damage and counts both basic and special Energy")
		compare_position(game, rules, view, 0); game.dispose()
	for mode: String in ["none", "one", "two", "expired"]:
		var victim := "CSM1bC_043" if mode == "two" else "CSM1DC_028"
		var initial := {"acting_side": 1, "first_side": 0, "turn": 4, "players": [
			{"active": {"uid": "CSM1DC_124" if mode == "none" else victim, "damage": 0, "energy": ["CSM1DC_FIG", "CSM1DC_FIG", fire, fire]},
				"bench": [] if mode == "none" else [{"uid": "CSM1DC_124", "damage": 0, "energy": ["CSM1DC_FIG", "CSM1DC_FIG", fire, fire]}], "hand": [], "deck": [fire, fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": [metal, metal, fire]}, "bench": [], "hand": [], "deck": [fire, fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("end" if mode == "none" else "declare_attack", 1, 0), "Godot establishes the previous opponent turn's prize history")
		view = native_act(native, 1, {"kind": "end"} if mode == "none" else {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		while view.phase.kind in ["take_prize", "promote"]:
			var actor: int = view.actor
			if view.phase.kind == "take_prize":
				var slot: int = view.legal_actions[0].slot
				check(game.act("prize", actor, slot), "Godot takes each previous-turn prize")
				view = native_act(native, actor, {"kind": "take_prize", "slot": slot})
			else:
				check(game.act("promote", actor, 0, game.gsm.game_state.players[actor].bench[0]), "Godot promotes Machamp")
				view = native_act(native, actor, {"kind": "promote", "bench": 0})
		if mode == "expired":
			check(game.act("end", 0) and game.act("end", 1), "Godot expires the old prize count")
			view = native_act(native, 0, {"kind": "end"}); view = native_act(native, 1, {"kind": "end"})
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the previous turn's physical prize count survives checkpoint replay")
		native = resumed
		check(game.act("declare_attack", 0, 0), "Godot uses Retaliation for the prior prize count")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(view.board[1].active.damage == (180 if mode == "two" else 100 if mode == "one" else 20), "Machamp adds eighty per prize taken during only the immediately previous opposing turn")
		compare_position(game, rules, view, 0); game.dispose()
	print("RUST_ADDITIONAL_RANDOM_DAMAGE_PASS cases=17")

func check_variable_target_damage(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var metal := "CSM1DC_MET"
	var grass := "CSM1DC_GRA"
	var double := "CSM1DC_324"
	var rainbow := "CSM1aC_151"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := []
	for uid: String in ["CSM1DC_200", "CSM1aC_102", "CSM1cC_019"]:
		for bench_target: bool in [false, true]: cases.append({"uid": uid, "bench": bench_target})
	for capped: bool in [false, true]: cases.append({"uid": "CSM1aC_083", "cap": capped})
	for sky: bool in [false, true]:
		cases.append({"uid": "CSM1bC_067", "gx": true, "sky": sky})
		cases.append({"uid": "CSM1cC_105", "damaged": true, "sky": sky})
	for test: Dictionary in cases:
		var is_gx: bool = test.get("gx", false)
		var is_damaged: bool = test.get("damaged", false)
		var ferrothorn: bool = test.has("cap")
		var energy := [grass, water, metal, double, rainbow]
		if ferrothorn: energy = [metal, metal, metal, metal, metal, metal] if test.cap else [metal, fire, double]
		if is_gx: energy = ["CSM1DC_LIG"]
		var own_bench := [{"uid": "CSM1aC_070", "damage": 0, "energy": []}, {"uid": "CSM1DC_028", "damage": 0, "energy": []}]
		var enemy_bench := [{"uid": "CSM1aC_090", "damage": 10 if is_damaged else 0, "energy": []}, {"uid": "CSM1aC_090", "damage": 0, "energy": []}, {"uid": "CSM1DC_028", "damage": 0, "energy": []}]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": test.uid, "damage": 0, "energy": energy}, "bench": own_bench, "hand": ["CSM1DC_320"] if test.get("sky", false) else [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": enemy_bench, "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if test.get("sky", false):
			check(game.act("declare_play_stadium", 0, 0), "Godot protects the bench from variable spread damage")
			view = native_act(native, 0, {"kind": "play_stadium", "uid": "CSM1DC_320"})
		var index := 1 if ferrothorn else 0
		check(game.act("declare_attack", 0, index), "Godot declares the filtered or variable target attack")
		var target := {"kind": "bench", "index": 0} if ferrothorn or test.get("bench", false) else {"kind": "active"}
		view = native_act(native, 0, {"kind": "attack", "index": index, "target": target})
		if game.interaction != null:
			check(game.interaction.current_step().id == "a_damage_targets", "a variable target attack asks for the printed target")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0 if ferrothorn or not test.get("bench", false) else 1]), "Godot selects the same active or benched damage recipient")
		if is_gx:
			check(view.board[0].active.damage == 0 and view.board[0].bench[0].damage == 30 and view.board[0].bench[1].damage == 0 and view.board[1].active.damage == 30 and view.board[1].bench[0].damage == (0 if test.sky else 30) and view.board[1].bench[2].damage == 0, "Oricorio damages GX Pokémon on both fields while respecting opposing Sky Pillar protection")
		elif is_damaged:
			check(view.board[1].active.damage == 80 and view.board[1].bench[0].damage == (10 if test.sky else 40) and view.board[1].bench[1].damage == 0, "Exploud damages only opposing benched Pokémon already carrying damage counters")
		elif ferrothorn:
			check(view.board[1].active.damage == 80 and view.board[1].bench[0].damage == (100 if test.cap else 20), "Ferrothorn counts only supplied Metal Energy and caps benched damage at one hundred")
		else:
			var amount := 40 if test.uid == "CSM1cC_019" else 120
			check(view.board[1].bench[0].damage == (amount if test.bench else 0) and view.board[1].active.damage == (0 if test.bench else amount), "variable targeting counts supplied Energy units including Double Colorless and Rainbow Energy")
		compare_position(game, rules, view, 0); game.dispose()
	print("RUST_VARIABLE_TARGET_DAMAGE_PASS cases=12")

func check_limited_deck_windows(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var metal := "CSM1DC_MET"
	var potion := "CSM1DC_237"
	var switch_item := "CSM1DC_240"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var modes := ["heatran", "heatran_whiff", "marill", "zangoose", "zangoose_whiff", "bottom", "bottom_reprint", "bottom_short", "muk", "muk_whiff"]
	for mode: String in modes:
		var is_bottom := mode.begins_with("bottom")
		var is_muk := mode.begins_with("muk")
		var uid := "CSM1DC_175" if mode.begins_with("heatran") else "CSM1DC_185" if mode == "marill" else "CSM1DC_212" if mode.begins_with("zangoose") else "CSM1bC_080" if is_muk else "CSM1DC_328" if mode == "bottom_reprint" else "CSM1DC_289"
		var deck := [metal, fire, metal, potion, water, double, fire, fire, potion]
		if mode == "marill": deck = [fire, double, water, potion, "CSM1DC_028", "CSM1DC_269", potion, "CSM1DC_001", fire]
		if mode.begins_with("zangoose"): deck = ["CSM1DC_028", fire, "CSM1DC_001", "CSM1DC_269", "CSM1DC_028", water, potion]
		if is_bottom: deck = [fire, water] if mode == "bottom_short" else [fire, water, metal, potion, double, "CSM1DC_028"]
		var enemy_deck := [fire, potion, "CSM1DC_269", water, switch_item, fire, potion]
		var parent: String = rules.pokemon[uid].evolves_from[0] if is_muk else "CSM1DC_028"
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1aC_090" if is_bottom or is_muk else uid, "damage": 0, "energy": [fire, water, metal, "CSM1DC_FAI"]},
				"bench": [{"uid": parent, "damage": 0, "energy": []}, {"uid": "CSM1aC_011", "damage": 0, "energy": []}],
				"hand": [uid] if is_bottom or is_muk else [], "deck": deck, "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": enemy_deck, "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if is_bottom:
			check(game.act("declare_trainer", 0, find_hand(state.players[0], uid)), "Godot inspects the bottom four cards")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": uid, "target": null})
		elif is_muk:
			check(game.act("evolve", 0, find_hand(state.players[0], uid), state.players[0].bench[0]), "Godot evolves Alolan Muk")
			view = native_act(native, 0, {"kind": "evolve", "uid": uid, "target": {"kind": "bench", "index": 0}})
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot accepts the opposing top-deck inspection")
			view = native_act(native, 0, {"kind": "choose_bench_ability", "use_ability": true})
		else:
			check(game.act("declare_attack", 0, 0), "Godot uses the limited deck-window attack " + mode)
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		var expected_window: Array = enemy_deck.slice(0, 6) if is_muk else deck.slice(maxi(0, deck.size() - 4)) if is_bottom else deck.slice(0, 8 if mode == "marill" else 6 if mode.begins_with("zangoose") else 4)
		check(view.zone.cards == expected_window, "only the inspected top or bottom window is exposed")
		var selected := [] if mode.ends_with("whiff") else [1, 4] if is_muk else [1] if mode == "bottom_short" else [3, 0] if is_bottom else [0, 1, 2] if mode == "marill" else [0, 2]
		var godot_selected := [] if selected.is_empty() else [0, 1] if is_muk or mode.begins_with("zangoose") or mode.begins_with("heatran") else selected
		check(game.act("effect_choice", 0, game.interaction.token, null, godot_selected), "Godot selects eligible cards within the inspected window")
		for index: int in selected: view = native_act(native, 0, {"kind": "select_zone", "index": index})
		view = native_act(native, 0, {"kind": "confirm_zone"})
		if is_bottom:
			var remaining := []
			for index in expected_window.size():
				if index not in selected: remaining.push_front(index)
			check(game.act("effect_choice", 0, game.interaction.token, null, [0] if mode == "bottom_short" else [1, 0]), "Godot orders unselected cards back onto the bottom")
			for index: int in remaining: view = native_act(native, 0, {"kind": "select_zone", "index": index})
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "bottom-window ordering survives checkpoint replay")
			native = resumed; view = native_act(native, 0, {"kind": "confirm_zone"})
			check(game.act("declare_ability", 0, 0, state.players[0].bench[1]), "Godot inspects the remaining deck after the bottom search")
			view = native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "bench", "index": 1}, "index": 0})
			var expected: Array = deck.slice(0, maxi(0, deck.size() - 4))
			for index: int in remaining: expected.append(expected_window[index])
			check(view.zone.cards == expected, "uninspected cards stay in place and the requested order is appended at the bottom")
			check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot finishes the inspection with no selected card")
			view = native_act(native, 0, {"kind": "confirm_zone"})
		elif mode == "heatran":
			check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot attaches both Metal Energy to one benched target")
			view = native_act(native, 0, {"kind": "assign_zone", "target": {"kind": "bench", "index": 0}})
			check(view.board[0].bench[0].energy == [metal, metal], "Steelworks attaches only Metal Energy from the top four")
		elif mode == "marill":
			check(game.act("effect_choice", 0, game.interaction.token, null, [[0, 1], [1, 0], [2, 1]]), "Godot distributes the revealed Energy including Double Colorless")
			for target: Dictionary in [{"kind": "bench", "index": 0}, {"kind": "active"}, {"kind": "bench", "index": 0}]: view = native_act(native, 0, {"kind": "assign_zone", "target": target})
			check(view.board[0].bench[0].energy == [fire, water] and view.board[0].active.energy == [fire, water, metal, "CSM1DC_FAI", double], "physical Energy assignments are applied once without manual-attachment effects")
		elif mode.begins_with("zangoose"):
			check(view.board[0].hand_count == selected.size() and view.board[0].deck_count == 1 and view.board[0].discard.size() == 6 - selected.size(), "Team Play discards every unchosen top-six card in original deck order")
		elif is_muk:
			check(view.board[0].discard.is_empty() and view.board[1].discard == ([] if selected.is_empty() else [potion, switch_item]) and view.board[1].deck_count == 7 - selected.size(), "Chemical Breath discards Items from the opponent's top six and leaves Tools untouched")
		compare_position(game, rules, view, 0); game.dispose()
	print("RUST_LIMITED_DECK_WINDOWS_PASS cases=10")

func check_knockout_energy_tools(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var psychic := "CSM1DC_PSY"
	var water := "CSM1DC_WAT"
	var grass := "CSM1DC_GRA"
	var double := "CSM1DC_324"
	var baton := "CSM1DC_273"
	var exp_share := "CSM1DC_268"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var modes := ["baton", "baton_decline", "baton_reprint", "baton_fullart", "share", "share_decline", "share_reprint", "combined", "poison", "effect", "suppressed", "special_only"]
	for mode: String in modes:
		var is_baton := mode.begins_with("baton") or mode == "combined"
		var chosen_baton := "CSM1bC_131" if mode == "baton_reprint" else "CSM1bC_202" if mode == "baton_fullart" else baton
		var chosen_share := "CSM1aC_130" if mode == "share_reprint" else exp_share
		var energy := [double] if mode == "special_only" else [fire, double, psychic, grass, water]
		var enemy_bench := [{"uid": "CSM1DC_001", "damage": 0, "energy": [], "tool": chosen_share if not is_baton or mode == "combined" else null},
			{"uid": "CSM1DC_028", "damage": 0, "energy": [], "tool": chosen_share if mode.begins_with("share") else null}]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_102" if mode == "effect" else "CSM1DC_028", "damage": 0, "energy": [fire, fire, psychic]},
				"bench": [], "hand": ["CSM1aC_149"], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 60 if mode == "poison" else 50, "energy": energy, "tool": chosen_baton if is_baton else null, "conditions": {"poisoned": true} if mode == "poison" else {}},
				"bench": enemy_bench, "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		if is_baton: state.players[1].active_pokemon.attached_tool = CardInstance.create(records[chosen_baton], 1)
		for index in 2:
			if enemy_bench[index].tool != null: state.players[1].bench[index].attached_tool = CardInstance.create(records[chosen_share], 1)
		if mode == "poison": state.players[1].active_pokemon.set_status("poisoned", true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if mode == "suppressed":
			check(game.act("declare_play_stadium", 0, 0), "Godot suppresses knockout Energy Tools")
			view = native_act(native, 0, {"kind": "play_stadium", "uid": "CSM1aC_149"})
		if mode == "poison":
			check(game.act("end", 0), "Godot reaches a poison knockout with Exp Share in play")
			view = native_act(native, 0, {"kind": "end"})
		else:
			check(game.act("declare_attack", 0, 1), "Godot causes the Energy Tool knockout " + mode)
			view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
			if mode == "effect":
				check(game.act("effect_choice", 0, game.interaction.token, null, [[0, 3]]), "Godot knocks out the holder with direct counters")
				for _counter in 3: view = native_act(native, 0, {"kind": "place_counter", "target": {"kind": "active"}})
		if mode in ["poison", "effect", "suppressed", "special_only"]:
			check(view.phase.kind == "take_prize" and game.interaction == null, "knockout Energy Tools require attack damage, basic Energy and unsuppressed Tools")
		else:
			check(view.phase.kind == "knockout_energy" and view.actor == 1 and view.knockout_energy.energy.size() == 4 and not game.interaction.can_cancel(), "the knocked-out player's mandatory decision precedes prizes and excludes Special Energy")
			if is_baton:
				var indices := [] if mode == "baton_decline" else [4, 0, 2]
				check(game.act("effect_choice", 1, game.interaction.token, null, [] if indices.is_empty() else [3, 0, 1]), "Godot chooses up to three basic Energy for Wishful Baton")
				for index: int in indices: view = native_act(native, 1, {"kind": "select_knockout_energy", "index": index})
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "partially selected Baton Energy preserve physical positions and order across replay")
				native = resumed; view = native_act(native, 1, {"kind": "confirm_knockout_energy"})
				if not indices.is_empty():
					check(game.act("effect_choice", 1, game.interaction.token, null, [1]), "Godot chooses the second benched Baton recipient")
					view = native_act(native, 1, {"kind": "choose_knockout_energy_target", "bench": 1})
					check(view.board[1].bench[1].energy == [water, fire, psychic], "Baton appends Energy in selection order while keeping unselected attachments on the knockout source")
			var share_number := 0
			while view.phase.kind == "knockout_energy":
				var decline := mode == "share_decline" or share_number == 1
				var physical := 1 if mode == "combined" else 2
				check(game.act("effect_choice", 1, game.interaction.token, null, [] if decline else [0 if mode == "combined" else 1]), "Godot accepts or declines each Exp Share independently")
				view = native_act(native, 1, {"kind": "choose_knockout_energy", "index": null if decline else physical})
				share_number += 1
			check(view.phase.kind == "take_prize" and view.actor == 0, "all knockout transfers finish before awarding prizes")
			if mode == "combined": check(view.board[1].bench[0].energy == [grass] and view.board[1].bench[1].energy == [water, fire, psychic], "Exp Share may transfer the remaining basic Energy after Wishful Baton")
			if mode.begins_with("share"): check(view.board[1].bench[0].energy == ([] if mode == "share_decline" else [psychic]) and view.board[1].bench[1].energy.is_empty(), "each Exp Share offers one physical basic Energy and supports declining")
		compare_position(game, rules, view, 0); game.dispose()
	print("RUST_KNOCKOUT_ENERGY_TOOLS_PASS cases=12")

func check_declaration_and_prize_rules(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var psychic := "CSM1DC_PSY"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var smoke_results := {}
	for confused: bool in [false, true]:
		for seed_value in 4:
			var initial := {"seed": seed_value, "acting_side": 0, "first_side": 0, "turn": 5, "players": [
				{"active": {"uid": "CSM1aC_007", "damage": 0, "energy": [fire]}, "bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
				{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": [fire, fire], "conditions": {"movement": "confused"} if confused else {}}, "bench": [], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			if confused: game.gsm.game_state.players[1].active_pokemon.set_status("confused", true)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			check(game.act("declare_attack", 0, 0), "Godot applies Smokescreen")
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the imposed attack check survives checkpoint replay")
			native = resumed
			check(game.act("declare_attack", 1, 1), "Godot declares an attack under Smokescreen")
			view = native_act(native, 1, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
			var flips: Array = game.gsm.coin_flipper.consumed
			smoke_results[flips[0]] = true
			check(flips.size() == (2 if confused and flips[0] else 1), "Smokescreen is checked before confusion, and tails skips the confusion flip")
			check(view.board[0].active.damage == (20 if flips[0] and (not confused or flips[1]) else 0) and view.board[1].active.damage == (40 if confused and flips[0] and not flips[1] else 10), "failed imposed checks cause no attack damage or confusion recoil")
			compare_position(game, rules, view, 0); game.dispose()
	check(smoke_results.size() == 2, "Smokescreen covers heads and tails")
	for mode: String in ["damage", "effect", "expired"]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1aC_061", "damage": rules.pokemon["CSM1aC_061"].hp - 20, "energy": [psychic, fire]},
				"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": [], "deck": [fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_102" if mode == "effect" else "CSM1DC_028", "damage": 0, "energy": [psychic, fire, fire]}, "bench": [], "hand": [], "deck": [fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 1), "Godot uses New Life")
		view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		if mode == "expired":
			check(game.act("end", 1) and game.act("end", 0), "Godot advances beyond New Life's duration")
			view = native_act(native, 1, {"kind": "end"}); view = native_act(native, 0, {"kind": "end"})
		check(game.act("declare_attack", 1, 1), "Godot knocks out the New Life source")
		view = native_act(native, 1, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		if mode == "effect":
			check(game.act("effect_choice", 1, game.interaction.token, null, [[0, 3]]), "Godot places three direct attack counters")
			for _counter in 3: view = native_act(native, 1, {"kind": "place_counter", "target": {"kind": "active"}})
		check(view.phase.kind == ("take_prize" if mode == "expired" else "promote") and view.actor == (1 if mode == "expired" else 0) and view.board[1].prizes_remaining == 2, "New Life prevents prizes for any knockout on the next opposing turn, then expires")
		compare_position(game, rules, view, 0); game.dispose()
	for empty: bool in [false, true]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [{"uid": "CSM1aC_062", "damage": 10, "energy": []}], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": ["CSM1DC_324"] if empty else ["CSM1DC_324", fire, psychic]},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var source := {"kind": "bench", "index": 0}
		if empty: check(not game.gsm.effect_processor.can_use_ability(game.gsm.game_state.players[0].bench[0], game.gsm.game_state, 0) and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability"), "Charging Up requires a basic Energy in discard")
		else:
			check(game.act("declare_ability", 0, 0, game.gsm.game_state.players[0].bench[0]), "Godot activates a benched Charging Up")
			view = native_act(native, 0, {"kind": "activate_ability", "source": source, "index": 0})
			check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot selects Psychic basic Energy")
			view = native_act(native, 0, {"kind": "select_zone", "index": 2}); view = native_act(native, 0, {"kind": "confirm_zone"})
			check(view.board[0].bench[0].energy == [psychic] and view.board[0].active.energy.is_empty(), "self attachment goes to the ability source on the bench")
		compare_position(game, rules, view, 0); game.dispose()
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
		{"active": {"uid": "CSM1bC_102", "damage": 0, "energy": [fire]}, "bench": [], "hand": [fire, fire, psychic], "deck": [fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
		{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
	]}
	var game := reference_dealt(initial, records)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	check(game.act("declare_attack", 0, 0), "Godot uses Dragon's Wish")
	view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
	check(game.act("end", 1), "Godot reaches the permitted attachment turn")
	view = native_act(native, 1, {"kind": "end"})
	for energy: String in [fire, fire, psychic]:
		check(game.act("attach", 0, find_hand(game.gsm.game_state.players[0], energy), game.gsm.game_state.players[0].active_pokemon), "Godot attaches another Energy under Dragon's Wish")
		view = native_act(native, 0, {"kind": "attach", "uid": energy, "target": {"kind": "active"}})
	check(view.board[0].active.energy == [fire, fire, fire, psychic], "Dragon's Wish allows multiple manual attachments on the next own turn")
	compare_position(game, rules, view, 0); game.dispose()
	print("RUST_DECLARATION_AND_PRIZE_RULES_PASS cases=14")

func check_deck_top_searches(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var grass := "CSM1DC_GRA"
	var magcargo := "CSM1aC_011"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["mallow", "mallow_reprint", "mallow_fullart", "short", "magcargo", "whiff", "lucario", "lucario_missing"]:
		var is_mallow := mode.begins_with("mallow") or mode == "short"
		var is_lucario := mode.begins_with("lucario")
		var uid := "CSM1bC_138" if mode == "mallow_reprint" else "CSM1bC_178" if mode == "mallow_fullart" else "CSM1DC_305" if is_mallow else "CSM1cC_049" if is_lucario else magcargo
		var deck := [water] if mode == "short" else [fire, water, grass, fire, grass]
		var source := {"kind": "bench", "index": 0}
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []},
				"bench": [{"uid": magcargo if is_mallow else uid, "damage": 0, "energy": []}, {"uid": "CSM1cC_047" if mode == "lucario" else magcargo, "damage": 0, "energy": []}],
				"hand": [uid] if is_mallow else [], "deck": deck, "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if mode == "lucario_missing":
			check(not game.gsm.effect_processor.can_use_ability(state.players[0].bench[0], state, 0) and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability" and action.source == source), "Aura Guidance requires an allied Garchomp")
			compare_position(game, rules, view, 0); game.dispose(); continue
		if is_mallow:
			check(game.act("declare_trainer", 0, find_hand(state.players[0], uid)), "Godot declares Mallow's ordered search")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": uid, "target": null})
			check(not game.interaction.can_cancel() and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "cancel_zone"), "revealing the deck commits Mallow before selection")
		else:
			check(game.act("declare_ability", 0, 0, state.players[0].bench[0]), "Godot activates the private deck search")
			view = native_act(native, 0, {"kind": "activate_ability", "source": source, "index": 0})
		var selected := [0] if mode == "short" else [2, 1] if is_mallow else [] if mode == "whiff" else [2]
		check(view.zone.min == (selected.size() if is_mallow else 0) and view.zone.max == (mini(2, deck.size()) if is_mallow else 1), "Mallow requires two cards in order; private abilities allow a failed search")
		check(game.act("effect_choice", 0, game.interaction.token, null, selected), "Godot selects the ordered deck cards")
		for index: int in selected: view = native_act(native, 0, {"kind": "select_zone", "index": index})
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "selected top-deck cards preserve order across checkpoint replay")
		native = resumed; view = native_act(native, 0, {"kind": "confirm_zone"})
		compare_position(game, rules, view, 0)
		if not is_lucario and mode != "whiff":
			var expected: Array = selected.map(func(index: int) -> String: return deck[index])
			check(state.players[0].deck.slice(0, expected.size()).map(func(card: CardInstance) -> String: return card.card_data.get_uid()) == expected, "the first selected card is the next card drawn after shuffling the remainder")
			var inspector := 0 if is_mallow else 1
			check(game.act("declare_ability", 0, 0, state.players[0].bench[inspector]), "Godot opens another Magcargo search to inspect the resulting order")
			view = native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "bench", "index": inspector}, "index": 0})
			check(view.zone.cards.slice(0, expected.size()) == expected, "native top-deck order matches the independently selected sequence")
			check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot misses the inspection search")
			view = native_act(native, 0, {"kind": "confirm_zone"})
			compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_DECK_TOP_SEARCHES_PASS cases=8")

func check_immediate_attack_extensions(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var metal := "CSM1DC_MET"
	var fairy := "CSM1DC_FAI"
	var dark := "CSM1DC_DAR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"mode": "four", "uid": "CSM1DC_162", "index": 2, "damage": 40, "ko": true},
		{"mode": "three", "uid": "CSM1DC_162", "index": 2, "damage": 30, "ko": false},
		{"mode": "five", "uid": "CSM1DC_162", "index": 2, "damage": 50, "ko": false},
		{"mode": "shield", "uid": "CSM1DC_162", "index": 2, "damage": 40, "enemy": "CSM1cC_004", "ko": false},
		{"mode": "ultra", "uid": "CSM1DC_183", "index": 1, "enemy": "CSM1bC_043", "ko": true},
		{"mode": "ordinary", "uid": "CSM1cC_068", "index": 1, "ko": false},
		{"mode": "machamp", "uid": "CSM1DC_125", "index": 1, "stadium": true, "hit": 130},
		{"mode": "groudon", "uid": "CSM1DC_135", "index": 0, "stadium": true, "hit": 100},
		{"mode": "groudon_empty", "uid": "CSM1DC_135", "index": 0, "hit": 50},
		{"mode": "palossand", "uid": "CSM1DC_120", "index": 1, "hit": 80, "attachments": true},
		{"mode": "talonflame", "uid": "CSM1aC_117", "index": 1, "hit": 90},
		{"mode": "counters", "uid": "CSM1cC_005", "index": 2, "self_damage": 80, "hit": 80},
		{"mode": "counters_blocked", "uid": "CSM1cC_005", "index": 2, "self_damage": 80, "enemy": "CSM1cC_004", "hit": 0},
		{"mode": "peck", "uid": "CSM1cC_109", "index": 0, "enemy": "CSM1cC_050", "damage": 200, "tool": "CSM1bC_132", "ko": true},
		{"mode": "iron", "uid": "CSM1aC_085", "index": 1, "hit": 0},
	]
	for test: Dictionary in cases:
		var own_energy := [fire, fire, metal, fairy, dark, "CSM1DC_FIG", "CSM1DC_FIG", "CSM1DC_FIG"]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": test.uid, "damage": test.get("self_damage", 0), "energy": own_energy, "tool": "CSM1DC_269" if test.get("attachments", false) else null},
				"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": ["CSM1DC_323"] if test.get("stadium", false) else [],
				"deck": [fire, fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
			{"active": {"uid": test.get("enemy", "CSM1aC_090"), "damage": test.get("damage", 0), "energy": [fire, "CSM1DC_324"] if test.get("attachments", false) else [],
				"tool": test.get("tool", "CSM1aC_135" if test.get("attachments", false) else null)},
				"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": [],
				"deck": [fire, fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		if test.get("attachments", false): state.players[0].active_pokemon.attached_tool = CardInstance.create(records["CSM1DC_269"], 0)
		if initial.players[1].active.tool != null: state.players[1].active_pokemon.attached_tool = CardInstance.create(records[initial.players[1].active.tool], 1)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if test.get("stadium", false):
			check(game.act("declare_play_stadium", 0, 0), "Godot plays a stadium before discarding it by attack")
			view = native_act(native, 0, {"kind": "play_stadium", "uid": "CSM1DC_323"})
		check(game.act("declare_attack", 0, test.index), "Godot uses the immediate attack effect " + test.mode)
		view = native_act(native, 0, {"kind": "attack", "index": test.index, "target": {"kind": "active"}})
		if test.has("ko"):
			check((view.phase.kind == "take_prize") == test.ko and (view.board[1].active == null) == test.ko, "direct knockout conditions and pre-damage Tool removal use the printed boundaries")
		elif test.has("hit"): check(view.board[1].active.damage == test.hit, "immediate attack damage matches the independent expected value " + test.mode)
		if test.get("stadium", false): check(view.get("stadium") == null and view.board[0].discard == ["CSM1DC_323"], "stadium damage is calculated before discarding the Stadium to its owner")
		if test.get("attachments", false): check(view.board[0].active.energy.is_empty() and view.board[1].active.energy.is_empty() and not view.board[0].active.has("tool") and not view.board[1].active.has("tool") and view.board[1].discard == [fire, "CSM1DC_324", "CSM1aC_135"], "Sandstorm discards both active Pokémon's physical attachments after damage")
		if test.mode == "talonflame": check(view.board[0].active.energy.is_empty() and view.board[0].hand_count == own_energy.size(), "Cyclone Ring returns every physical Energy to hand")
		if test.mode.begins_with("counters"): check(view.board[0].active.damage == (80 if test.mode == "counters_blocked" else 0), "transferring counters clears the source only when the opposing attack effect is allowed")
		if test.mode == "iron":
			check(not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "attack"), "Iron Rule blocks all opposing attacks")
			check(game.act("end", 1) and game.act("end", 0), "Godot passes beyond Iron Rule's restricted turn")
			view = native_act(native, 1, {"kind": "end"}); view = native_act(native, 0, {"kind": "end"})
		compare_position(game, rules, view, 0)
		game.dispose()
	for uid: String in ["CSM1DC_052", "CSM1aC_030", "CSM1aC_193"]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": uid, "damage": 0, "energy": [fire, fire]}, "bench": [], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_070", "damage": 0, "energy": [metal, fire]}, "bench": [], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot sets the retaliating shell")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the shell counterattack survives checkpoint replay")
		native = resumed
		check(game.act("declare_attack", 1, 0), "Godot attacks into the shell")
		view = native_act(native, 1, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(view.board[1].active.damage == (90 if uid == "CSM1DC_052" else 120), "the next opposing attack triggers six or eight counters after the original weakness-adjusted damage")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_IMMEDIATE_ATTACK_EXTENSIONS_PASS cases=18")

func check_status_extensions(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var fairy := "CSM1DC_FAI"
	var psychic := "CSM1DC_PSY"
	var lightning := "CSM1DC_LIG"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"mode": "burn", "uid": "CSM1aC_027", "status": "burned", "ability": true},
		{"mode": "burn_immune", "uid": "CSM1aC_027", "status": "burned", "ability": true, "immune": true},
		{"mode": "sleep", "uid": "CSM1bC_052", "status": "asleep", "ability": true, "active": true},
		{"mode": "sleep_bench", "uid": "CSM1bC_052", "status": "asleep", "ability": true, "allowed": false},
		{"mode": "evolve_accept", "uid": "CSM1bC_045", "status": "paralyzed", "evolve": true},
		{"mode": "evolve_decline", "uid": "CSM1bC_045", "status": "paralyzed", "evolve": true, "allowed": false},
		{"mode": "toxic10", "uid": "CSM1DC_118", "index": 1, "poison": 100},
		{"mode": "toxic3", "uid": "CSM1bC_014", "index": 0, "poison": 30},
		{"mode": "toxic_immune", "uid": "CSM1bC_014", "index": 0, "poison": 0, "immune": true},
		{"mode": "seven", "uid": "CSM1DC_139", "index": 0, "hand": 7, "status": "paralyzed"},
		{"mode": "six", "uid": "CSM1DC_139", "index": 0, "hand": 6, "status": "paralyzed", "allowed": false},
		{"mode": "three_prizes", "uid": "CSM1bC_071", "index": 1, "prizes": 3, "status": "paralyzed"},
		{"mode": "four_prizes", "uid": "CSM1bC_157", "index": 1, "prizes": 4, "status": "paralyzed", "allowed": false},
	]
	for test: Dictionary in cases:
		var ability: bool = test.get("ability", false)
		var evolve: bool = test.get("evolve", false)
		var source_active: bool = test.get("active", false)
		var immune: bool = test.get("immune", false)
		var hand := []; hand.resize(test.get("hand", 0)); hand.fill(fire)
		var prizes := []; prizes.resize(test.get("prizes", 3)); prizes.fill(fire)
		if evolve: hand.append(test.uid)
		var parent: String = rules.pokemon[test.uid].evolves_from[0] if evolve else test.uid
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": test.uid if source_active or not (ability or evolve) else "CSM1aC_090", "damage": 0, "energy": [psychic, psychic, psychic, lightning, lightning, "CSM1DC_FIG", fire]},
				"bench": [{"uid": "CSM1DC_028" if source_active else parent, "damage": 0, "energy": []}],
				"hand": hand, "deck": [fire, fire, fire, fire], "prizes": prizes, "discard": []},
			{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": [fairy] if immune else [fire]},
				"bench": [{"uid": "CSM1cC_091", "damage": 0, "energy": []}], "hand": [],
				"deck": [fire, fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var source := {"kind": "active"} if source_active else {"kind": "bench", "index": 0}
		if evolve:
			check(game.act("evolve", 0, find_hand(state.players[0], test.uid), state.players[0].bench[0]), "Godot evolves into the paralysis trigger")
			view = native_act(native, 0, {"kind": "evolve", "uid": test.uid, "target": source})
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "an evolution status trigger survives replay")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0 if test.get("allowed", true) else 1]), "Godot accepts or declines the status trigger")
			view = native_act(native, 0, {"kind": "choose_bench_ability", "use_ability": test.get("allowed", true)})
		elif ability:
			if not test.get("allowed", true):
				check(not game.gsm.effect_processor.can_use_ability(select_slot(state.players[0], source), state, 0) and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability" and normalized(action.source) == normalized(source)), "Mareep requires the active position")
			else:
				check(game.act("declare_ability", 0, 0, select_slot(state.players[0], source)), "Godot activates the status ability " + test.mode)
				view = native_act(native, 0, {"kind": "activate_ability", "index": 0, "source": source})
				check(not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability" and normalized(action.source) == normalized(source)), "the status ability is used once per turn even if the target is protected")
		else:
			check(game.act("declare_attack", 0, test.index), "Godot uses the status attack " + test.mode)
			view = native_act(native, 0, {"kind": "attack", "index": test.index, "target": {"kind": "active"}})
		if test.has("status"):
			var applied: bool = test.get("allowed", true) and not immune
			var conditions: Dictionary = view.board[1].active.get("conditions", {})
			var expected: Variant = true if test.status == "burned" else test.status
			check(conditions.get(test.status if test.status == "burned" else "movement", false) == expected if applied else conditions.is_empty(), "the printed condition and Fairy Energy immunity determine status application")
		if test.has("poison"):
			check(view.board[1].active.damage == test.poison, "Toxic Poison places the printed number of counters at checkup")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Toxic Poison's increased counter amount survives checkpoint replay")
			native = resumed
			check(game.act("end", 1), "Godot reaches a second poison check")
			view = native_act(native, 1, {"kind": "end"})
			check(view.board[1].active.damage == 2 * test.poison, "the same poison amount persists across turns")
		compare_position(game, rules, view, 0)
		game.dispose()
	for mode: String in ["dragon", "other", "goggles", "suppressed"]:
		var uid := "CSM1DC_168" if mode == "goggles" else "CSM1DC_028"
		var energy := ["CSM1DC_MET"] if mode == "goggles" else [fire, fire]
		var tool := "CSM1aC_135" if mode == "goggles" else ""
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": uid, "damage": 0, "energy": energy, "tool": tool if tool != "" else null}, "bench": [],
				"hand": ["CSM1aC_149"], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_090" if mode == "other" else "CSM1bC_104", "damage": 0, "energy": [], "tool": "CSM1bC_133"},
				"bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		if tool != "": game.gsm.game_state.players[0].active_pokemon.attached_tool = CardInstance.create(records[tool], 0)
		game.gsm.game_state.players[1].active_pokemon.attached_tool = CardInstance.create(records["CSM1bC_133"], 1)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if mode == "suppressed":
			check(game.act("declare_play_stadium", 0, 0), "Godot suppresses Dragon Talon")
			view = native_act(native, 0, {"kind": "play_stadium", "uid": "CSM1aC_149"})
		check(game.act("declare_attack", 0, 0 if mode == "goggles" else 1), "Godot attacks the Talon holder")
		view = native_act(native, 0, {"kind": "attack", "index": 0 if mode == "goggles" else 1, "target": {"kind": "active"}})
		check(view.board[0].active.damage == (30 if mode == "dragon" else 0), "Dragon Talon requires Dragon typing, reacts to attack damage, and respects counter protection and Tool suppression")
		compare_position(game, rules, view, 0)
		game.dispose()
	for shield: String in ["CSM1cC_091", "CSM1aC_085"]:
		for matching: bool in [false, true]:
			var required := fairy if shield == "CSM1cC_091" else "CSM1DC_MET"
			var energy := required if matching else fire
			var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
				{"active": {"uid": "CSM1DC_028", "damage": 10, "energy": [], "conditions": {"poisoned": true, "burned": true, "movement": "confused"}},
					"bench": [{"uid": shield, "damage": 0, "energy": []}], "hand": [energy], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
				{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			for status: String in ["poisoned", "burned", "confused"]: game.gsm.game_state.players[0].active_pokemon.set_status(status, true)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			check(game.act("attach", 0, find_hand(game.gsm.game_state.players[0], energy), game.gsm.game_state.players[0].active_pokemon), "Godot attaches Energy enabling the team's status immunity")
			view = native_act(native, 0, {"kind": "attach", "uid": energy, "target": {"kind": "active"}})
			check(view.board[0].active.has("conditions") != matching and view.board[0].active.damage == 10, "matching Fairy or Metal Energy immediately removes every existing special condition without healing damage")
			compare_position(game, rules, view, 0); game.dispose()
	print("RUST_STATUS_EXTENSIONS_PASS cases=21")

func check_jamming_tower(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var tower := "CSM1aC_149"
	var mountain := "CSM1DC_323"
	var band := "CSM1DC_269"
	var policy := "CSM1bC_129"
	var blower := "CSM1DC_252"
	var dumbbells := "CSM1bC_132"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["control", "suppressed", "attach", "replace", "remove", "knockout"]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": [fire, fire], "tool": null if mode == "attach" else band},
				"bench": [{"uid": "CSM1cC_050", "damage": 220, "energy": [], "tool": dumbbells}] if mode == "knockout" else [],
				"hand": [tower, mountain, blower, band], "deck": [fire, fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": [], "tool": policy}, "bench": [], "hand": [],
				"deck": [fire, fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		if mode != "attach": state.players[0].active_pokemon.attached_tool = CardInstance.create(records[band], 0)
		state.players[1].active_pokemon.attached_tool = CardInstance.create(records[policy], 1)
		if mode == "knockout": state.players[0].bench[0].attached_tool = CardInstance.create(records[dumbbells], 0)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var stadium := mountain if mode == "control" else tower
		check(game.act("declare_play_stadium", 0, find_hand(state.players[0], stadium)), "Godot plays the Tool stadium " + mode)
		view = native_act(native, 0, {"kind": "play_stadium", "uid": stadium})
		if mode == "knockout":
			check(view.phase.kind == "take_prize" and view.actor == 1 and view.phase.remaining == 2 and view.board[0].bench.is_empty(), "suppressing Dumbbells immediately knocks out the damaged Stage 1 GX")
			for slot in 2:
				check(game.act("prize", 1, slot), "Godot takes a GX prize after Tool suppression")
				view = native_act(native, 1, {"kind": "take_prize", "slot": slot})
			check(view.phase.kind == "main" and view.turn == 5 and view.actor == 0, "stadium knockouts return to the current turn after both prizes")
		else:
			if mode == "attach":
				check(game.act("declare_tool", 0, find_hand(state.players[0], band)), "Godot attaches a Tool under Jamming Tower")
				check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses the active Tool recipient")
				view = native_act(native, 0, {"kind": "attach_tool", "uid": band, "target": {"kind": "active"}})
			if mode == "replace":
				for side in 2:
					check(game.act("end", side), "Godot passes while Tools remain suppressed")
					view = native_act(native, side, {"kind": "end"})
				check(game.act("declare_play_stadium", 0, find_hand(state.players[0], mountain)), "Godot replaces Jamming Tower")
				view = native_act(native, 0, {"kind": "play_stadium", "uid": mountain})
			if mode == "remove":
				check(game.act("declare_trainer", 0, find_hand(state.players[0], blower)), "Godot blows away Jamming Tower")
				view = native_act(native, 0, {"kind": "play_trainer", "uid": blower, "target": null})
				check(game.act("effect_choice", 0, game.interaction.token, null, [2]), "Godot selects only the stadium")
				view = native_act(native, 0, {"kind": "select_attachment", "index": 2}); view = native_act(native, 0, {"kind": "confirm_attachments"})
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Tool suppression and restoration survive checkpoint replay")
			native = resumed
			check(game.act("declare_attack", 0, 1), "Godot attacks after the Tool stadium change")
			view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
			check(view.board[1].active.damage == (40 if mode in ["suppressed", "attach"] else 50) and view.board[0].active.tool == band and view.board[1].active.tool == policy, "Jamming Tower suppresses both Choice Band and Weakness Policy while retaining physical Tools")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_JAMMING_TOWER_PASS cases=6")

func check_stadium_searches(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for uid: String in ["CSM1DC_319", "CSM1cC_146", "CSM1cC_211", "CSM1bC_145"]:
		var ultra := uid == "CSM1bC_145"
		var chosen := "CSM1bC_043" if ultra else "CSM1cC_017"
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [uid],
				"deck": [fire, chosen, fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, chosen, fire, fire], "prizes": [fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_play_stadium", 0, find_hand(game.gsm.game_state.players[0], uid)), "Godot plays the reusable search stadium")
		view = native_act(native, 0, {"kind": "play_stadium", "uid": uid})
		compare_position(game, rules, view, 0)
		check(game.act("declare_stadium", 0), "Godot activates the stadium search")
		view = native_act(native, 0, {"kind": "use_stadium"})
		check(view.zone.eligible == [1.0] and not game.interaction.can_cancel(), "stadium search uses the printed filter and commits after revealing the deck")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot searches the second physical deck card")
		view = native_act(native, 0, {"kind": "select_zone", "index": 1}); view = native_act(native, 0, {"kind": "confirm_zone"})
		check((view.board[0].hand_count == 1 if ultra else view.board[0].bench[0].uid == chosen) and not game.gsm.can_use_stadium_effect(0) and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "use_stadium"), "stadium searches place the card correctly and consume one use this turn")
		check(game.act("end", 0), "Godot passes the search stadium to the opponent")
		view = native_act(native, 0, {"kind": "end"})
		check(game.gsm.can_use_stadium_effect(1) and view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "use_stadium"), "the opponent may use the shared stadium independently of its owner")
		check(game.act("declare_stadium", 1), "Godot activates the opponent's stadium search")
		view = native_act(native, 1, {"kind": "use_stadium"})
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "a search by the non-owner survives checkpoint restoration")
		check(game.act("effect_choice", 1, game.interaction.token, null, []), "Godot intentionally misses the opponent's private search")
		view = native_act(native, 1, {"kind": "confirm_zone"})
		check(view.stadium.owner == 0 and not game.gsm.can_use_stadium_effect(1), "a missed search still spends the use and preserves stadium ownership")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_STADIUM_SEARCHES_PASS cases=4")

func check_knockout_history(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var psychic := "CSM1DC_PSY"
	var morty := "CSM1DC_308"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["damage", "wrong_type", "effect", "checkup", "expired", "fairy", "fairy_reprint"]:
		var poison := mode == "checkup"
		var effect := mode == "effect"
		var fairy_knockout := mode.begins_with("fairy")
		var diantha := "CSM1DC_327" if mode == "fairy_reprint" else "CSM1DC_278"
		var initial := {"acting_side": 1, "first_side": 0, "turn": 4, "players": [
			{"active": {"uid": "CSM1DC_181" if fairy_knockout else "CSM1DC_028" if mode == "wrong_type" else "CSM1aC_055", "damage": 50 if poison else 0, "energy": [fire]},
				"bench": [{"uid": "CSM1DC_016", "damage": 0, "energy": [grass, fire]}], "hand": [morty, diantha],
				"deck": [fire, fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_057" if effect else "CSM1DC_201", "damage": 0, "energy": [psychic, psychic, psychic] if effect else ["CSM1DC_LIG", fire, fire]},
				"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": [fire, "CSM1DC_WAT", "CSM1aC_151"],
				"deck": [fire, fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		if poison:
			initial.players[0].active["conditions"] = {"poisoned": true}
			game.gsm.game_state.players[0].active_pokemon.set_status("poisoned", true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if poison:
			check(game.act("end", 1), "Godot reaches a between-turn poison knockout")
			view = native_act(native, 1, {"kind": "end"})
		else:
			check(game.act("declare_attack", 1, 1 if effect else 0), "Godot causes the historical knockout " + mode)
			view = native_act(native, 1, {"kind": "attack", "index": 1 if effect else 0, "target": {"kind": "active"}})
			if effect:
				check(game.act("effect_choice", 1, game.interaction.token, null, [0]), "Godot selects the active Basic Pokémon for an effect knockout")
				view = native_act(native, 1, {"kind": "select_motion", "target": {"kind": "active"}}); view = native_act(native, 1, {"kind": "confirm_motion"})
		while view.phase.kind in ["take_prize", "promote"]:
			var actor: int = view.actor
			if view.phase.kind == "take_prize":
				var slot: int = view.legal_actions[0].slot
				check(game.act("prize", actor, slot), "Godot resolves the historical knockout prize")
				view = native_act(native, actor, {"kind": "take_prize", "slot": slot})
			else:
				check(game.act("promote", actor, 0, game.gsm.game_state.players[actor].bench[0]), "Godot promotes Shaymin after the knockout")
				view = native_act(native, actor, {"kind": "promote", "bench": 0})
		if mode == "expired":
			check(game.act("end", 0) and game.act("end", 1), "Godot advances beyond the immediately previous opponent turn")
			view = native_act(native, 0, {"kind": "end"}); view = native_act(native, 1, {"kind": "end"})
		var allowed := mode in ["damage", "effect"]
		check(game.can_train(0, find_hand(game.gsm.game_state.players[0], morty)) == allowed and view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "play_trainer" and action.uid == morty) == allowed, "Morty requires a Psychic knockout during the immediately previous opponent turn, excluding checkup")
		check(game.can_train(0, find_hand(game.gsm.game_state.players[0], diantha)) == fairy_knockout and view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "play_trainer" and action.uid == diantha) == fairy_knockout, "Diantha requires a Fairy knockout during the previous opponent turn")
		if fairy_knockout:
			check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], diantha)), "Godot plays Diantha after a Fairy knockout")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": diantha, "target": null})
			check(game.act("effect_choice", 0, game.interaction.token, null, [1, 0]), "Godot retrieves the discarded Energy then Clefairy")
			view = native_act(native, 0, {"kind": "select_zone", "index": 1}); view = native_act(native, 0, {"kind": "select_zone", "index": 0}); view = native_act(native, 0, {"kind": "confirm_zone"})
			check(view.board[0].discard == [diantha], "Diantha recovers both discarded cards before discarding the Supporter")
		if allowed:
			check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], morty)), "Godot plays Morty after a qualifying Psychic knockout")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": morty, "target": null})
			check(game.act("effect_choice", 0, game.interaction.token, null, [2, 0]), "Godot returns two visible opponent hand cards in selection order")
			view = native_act(native, 0, {"kind": "select_attack_hand", "index": 2}); view = native_act(native, 0, {"kind": "select_attack_hand", "index": 0}); view = native_act(native, 0, {"kind": "confirm_attack_hand"})
			check(view.board[1].hand_count == 2, "Morty returns exactly two cards then shuffles")
		check(game.act("declare_attack", 0, 1), "Godot tests Revenge damage against the same knockout history")
		view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		check(view.board[1].active.damage == (120 if mode in ["damage", "wrong_type", "fairy", "fairy_reprint"] else 30), "Revenge requires attack damage; Psychic type and direct knockout effects do not change that requirement")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_KNOCKOUT_HISTORY_PASS cases=7")

func check_field_motion(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var psychic := "CSM1DC_PSY"
	var fairy := "CSM1DC_FAI"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := []
	for mode: String in ["greninja_take", "greninja_decline", "virizion", "sylveon", "lunala", "acerola", "acerola_undamaged", "acerola_emptybench"]: cases.append([mode, 0])
	for mode: String in ["fini", "pinsir", "scoop"]:
		for seed_value in 4: cases.append([mode, seed_value])
	var coin_results := {}
	for test: Array in cases:
		var mode: String = test[0]
		var source_uid := "CSM1cC_137" if mode.begins_with("acerola") else "CSM1DC_241" if mode == "scoop" else ""
		var own := {"active": {"uid": "CSM1DC_028", "damage": 20, "energy": [fire]},
			"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": [water]}, {"uid": "CSM1DC_001", "damage": 0, "energy": [fire]}, {"uid": "CSM1bC_116", "damage": 0, "energy": [fairy]}],
			"hand": [source_uid] if source_uid != "" else [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []}
		var enemy := {"active": {"uid": "CSM1aC_090", "damage": 0, "energy": [fire]},
			"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": [water]}, {"uid": "CSM1DC_001", "damage": 0, "energy": [fire]}, {"uid": "CSM1cC_101", "damage": 0, "energy": ["CSM1aC_151"]}],
			"hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []}
		if mode.begins_with("greninja"):
			own.active = {"uid": "CSM1DC_073", "damage": 20, "energy": [water, fire, fire], "underneath": ["CSM1DC_071", "CSM1DC_072"], "tool": "CSM1DC_271"}
		elif mode == "virizion": own.active = {"uid": "CSM1DC_017", "damage": 0, "energy": [fire]}
		elif mode == "sylveon": own.active = {"uid": "CSM1cC_083", "damage": 0, "energy": [fairy, fire, fire]}
		elif mode == "lunala":
			own.active = {"uid": "CSM1aC_057", "damage": 0, "energy": [psychic, psychic, psychic]}
			enemy.bench[1] = {"uid": "CSM1aC_055", "damage": 0, "energy": [], "tool": "CSM1aC_133"}; enemy.bench[2].uid = "CSM1DC_121"
		elif mode == "fini": own.active = {"uid": "CSM1DC_199", "damage": 0, "energy": [fairy, fire]}
		elif mode == "pinsir": own.active = {"uid": "CSM1bC_006", "damage": 0, "energy": ["CSM1DC_GRA", fire]}
		if mode.begins_with("acerola"): own.active["tool"] = "CSM1DC_271"
		if mode == "acerola_undamaged": own.active.damage = 0
		if mode == "acerola_emptybench": own.bench = []
		var initial := {"seed": test[1], "acting_side": 0, "first_side": 0, "turn": 5, "players": [own, enemy]}
		var game := reference_dealt(initial, records)
		if own.active.has("tool"): game.gsm.game_state.players[0].active_pokemon.attached_tool = CardInstance.create(records[own.active.tool], 0)
		if mode.begins_with("greninja"):
			for index in own.active.underneath.size(): game.gsm.game_state.players[0].active_pokemon.pokemon_stack.insert(index, CardInstance.create(records[own.active.underneath[index]], 0))
		if mode == "lunala": game.gsm.game_state.players[1].bench[1].attached_tool = CardInstance.create(records["CSM1aC_133"], 1)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if mode in ["acerola_undamaged", "acerola_emptybench"]:
			check(not game.can_train(0, find_hand(game.gsm.game_state.players[0], source_uid)) and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "play_trainer" and action.uid == source_uid), "Acerola requires a damaged target and cannot remove the player's only Pokémon")
			game.dispose(); continue
		if source_uid != "":
			check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], source_uid)), "Godot declares the whole-Pokémon return trainer")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": source_uid, "target": null})
		else:
			var index := 2 if mode in ["virizion", "sylveon"] else 1 if mode == "lunala" else 0
			check(game.act("declare_attack", 0, index), "Godot declares field motion " + mode)
			view = native_act(native, 0, {"kind": "attack", "index": index, "target": {"kind": "active"}})
		if mode == "fini": coin_results[view.phase.kind == "promote"] = true
		if view.phase.kind == "motion_targets":
			check(game.interaction.current_step().id == "a_motion_targets" and game.interaction.current_step().items.size() == view.motion.targets.size(), "both engines expose the same field-motion candidates")
			var ui_indices := [1] if mode == "scoop" or mode == "lunala" else [1, 0] if mode == "virizion" else [2, 0] if mode == "sylveon" else [] if mode == "greninja_decline" else [0]
			var targets: Array = view.motion.targets.duplicate()
			for index: int in ui_indices: view = native_act(native, 0, {"kind": "select_motion", "target": targets[index]})
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "whole-Pokémon choices survive checkpoint restoration")
			check(game.act("effect_choice", 0, game.interaction.token, null, ui_indices), "Godot confirms whole stacks in selection order")
			view = native_act(native, 0, {"kind": "confirm_motion"})
		if view.phase.kind == "motion_replacement":
			check(game.interaction.current_step().id == "a_motion_replacement", "returning the Active Pokémon offers a replacement before the trainer resolves")
			check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot chooses the second benched replacement")
			view = native_act(native, 0, {"kind": "choose_motion_replacement", "bench": 1})
		if mode == "lunala": check(game.interaction == null and game.gsm.get_pending_decision_snapshot().get("kind") == "take_prize", "an effect knockout offers prizes directly and does not trigger Spell Tag")
		while view.phase.kind in ["take_prize", "promote"]:
			var actor: int = view.actor
			if view.phase.kind == "take_prize":
				var slot: int = view.legal_actions[0].slot
				check(game.act("prize", actor, slot), "Godot takes the prize for an effect knockout")
				view = native_act(native, actor, {"kind": "take_prize", "slot": slot})
			else:
				check(game.act("promote", actor, 0, game.gsm.game_state.players[actor].bench[0]), "Godot fills the empty Active Spot after movement")
				view = native_act(native, actor, {"kind": "promote", "bench": 0})
		if mode == "greninja_take": check(view.board[0].deck_count == 10 and view.board[0].discard.is_empty() and view.board[1].active.damage == 110, "Greninja deals damage then shuffles its evolution stack, Energy and Tool back without awarding prizes")
		if mode == "greninja_decline": check(view.board[0].active.uid == "CSM1DC_073" and view.board[0].deck_count == 3 and view.board[1].active.damage == 110, "declining the optional return preserves Greninja after damage")
		if mode == "virizion": check(view.board[0].hand_count == 4 and view.board[0].active.uid == "CSM1DC_001" and view.gx_used[0], "Virizion returns any selected stacks and uses its GX attack")
		if mode == "sylveon": check(view.board[1].hand_count == 5 and view.board[1].bench.size() == 1 and view.board[1].discard.is_empty(), "Sylveon returns the selected benched stacks in order without taking prizes")
		if mode == "lunala": check(view.board[0].prizes_remaining == 1 and view.board[1].discard == ["CSM1aC_055", "CSM1aC_133"] and view.phase.kind == "main", "Lunala's GX effect awards one prize without triggering the damage-only Spell Tag")
		if mode == "acerola": check(view.board[0].hand_count == 3 and view.board[0].active.uid == "CSM1DC_001" and view.turn == 5 and view.actor == 0, "Acerola returns the full damaged stack and resumes the same turn with the chosen replacement")
		compare_position(game, rules, view, 0)
		game.dispose()
	check(coin_results.size() == 2, "field movement covers both coin outcomes")
	print("RUST_FIELD_MOTION_PASS cases=20")

func check_plumeria_costs(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var rainbow := "CSM1aC_151"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for uid: String in ["CSM1aC_143", "CSM1aC_188"]:
		for enough: bool in [false, true]:
			var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
				{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [uid, fire, water, uid] if enough else [uid, fire],
					"deck": [fire, fire], "prizes": [fire], "discard": []},
				{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": [fire, rainbow]}, "bench": [], "hand": [],
					"deck": [fire, fire], "prizes": [fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			check(game.can_train(0, find_hand(game.gsm.game_state.players[0], uid)) == enough and view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "play_trainer" and action.uid == uid) == enough, "Plumeria requires two other hand cards and an opposing Energy")
			if enough:
				check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], uid)), "Godot declares Plumeria")
				view = native_act(native, 0, {"kind": "play_trainer", "uid": uid, "target": null})
				check(normalized(view.attachments.cost.eligible) == normalized([1, 2, 3]) and view.attachments.cost.required == 2, "the physical source is excluded while the second copy may pay the cost")
				check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels before paying the cost")
				view = native_act(native, 0, {"kind": "cancel_trainer"})
				check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], uid)), "Godot reopens the unspent Supporter")
				view = native_act(native, 0, {"kind": "play_trainer", "uid": uid, "target": null})
				check(game.act("effect_choice", 0, game.interaction.token, null, [2, 1]), "Godot chooses the other Plumeria followed by Water Energy")
				view = native_act(native, 0, {"kind": "select_trainer_cost", "index": 3}); view = native_act(native, 0, {"kind": "select_trainer_cost", "index": 2})
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "a two-card physical cost survives checkpoint restoration")
				view = native_act(native, 0, {"kind": "confirm_trainer_cost"})
				check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot chooses Rainbow Energy on the opposing Active Pokémon")
				view = native_act(native, 0, {"kind": "select_attachment", "index": 1}); view = native_act(native, 0, {"kind": "confirm_attachments"})
				check(view.board[0].discard == [uid, water, uid] and view.board[0].hand_count == 1 and view.board[1].discard == [rainbow], "cost and trainer cards discard in declared order while the remaining hand position is preserved")
			compare_position(game, rules, view, 0)
			game.dispose()
	print("RUST_PLUMERIA_COSTS_PASS cases=4")

func check_b_energy_transfers(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var rainbow := "CSM1aC_151"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["quagsire", "articuno", "articuno_empty", "articuno_no_energy", "articuno_decline", "palkia", "palkia_gx", "articuno_gx"]:
		var entry := mode.begins_with("articuno") and mode != "articuno_gx"
		var own := {"active": {"uid": "CSM1DC_209", "damage": 40, "energy": [] if mode == "articuno_no_energy" else [water]},
			"bench": [], "hand": ["CSM1cC_016"] if entry else [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []}
		if mode == "quagsire":
			own.bench = [{"uid": "CSM1cC_018", "damage": 0, "energy": [water]}, {"uid": "CSM1DC_028", "damage": 0, "energy": [water, rainbow]}]
		elif not entry:
			own.active = {"uid": "CSM1cC_016" if mode == "articuno_gx" else "CSM1cC_029", "damage": 0, "energy": [water, water, water, double] if mode == "palkia_gx" else [water]}
			own.bench = [{"uid": "CSM1DC_028", "damage": 0, "energy": [water, rainbow]}]
		var enemy := {"active": {"uid": "CSM1aC_090", "damage": 0, "energy": [water, double]}, "bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": [rainbow]}],
			"hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []}
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [own, enemy]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if entry:
			check(game.act("bench", 0, find_hand(game.gsm.game_state.players[0], "CSM1cC_016")), "Godot benches Articuno GX")
			view = native_act(native, 0, {"kind": "bench", "uid": "CSM1cC_016"})
			check(game.interaction.current_step().id == "a_trigger_use" and view.phase.kind == "bench_ability_choice", "Articuno offers its entry ability even without transferable Water Energy")
			check(game.act("effect_choice", 0, game.interaction.token, null, [1 if mode == "articuno_decline" else 0]), "Godot accepts or declines Articuno's entry ability")
			view = native_act(native, 0, {"kind": "choose_bench_ability", "use_ability": mode != "articuno_decline"})
		elif mode == "quagsire":
			check(game.act("declare_ability", 0, 0, game.gsm.game_state.players[0].bench[0]), "Godot uses Wash Out")
			view = native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "bench", "index": 0}, "index": 0})
		else:
			var index := 2 if mode == "palkia_gx" else 1 if mode == "articuno_gx" else 0
			check(game.act("declare_attack", 0, index), "Godot uses the Energy transfer or removal attack")
			view = native_act(native, 0, {"kind": "attack", "index": index, "target": {"kind": "active"}})
		if mode in ["quagsire", "articuno", "articuno_empty", "palkia"]:
			var selected := [2] if mode == "quagsire" else [1, 0] if mode == "palkia" else [] if mode == "articuno_empty" else [0]
			check(game.interaction.current_step().id == "b_move_energy" and not game.interaction.can_cancel(), "B-era Energy transfer choices are committed after the optional declaration")
			check(not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "cancel_transfer"), "native transfer cannot undo the committed declaration")
			for index: int in selected: view = native_act(native, 0, {"kind": "select_transfer_energy", "index": index})
			check(game.act("effect_choice", 0, game.interaction.token, null, selected), "Godot chooses physical Water Energy transfers")
			view = native_act(native, 0, {"kind": "confirm_transfer_energy"})
		if mode == "quagsire":
			check(view.board[0].active.damage == 40 and view.board[0].active.energy == [water, rainbow], "moving Rainbow Energy from the bench neither places a counter nor triggers Miltank healing")
			check(view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability"), "Wash Out can move another Energy in the same turn")
		if entry:
			check(view.board[0].active.uid == ("CSM1DC_209" if mode == "articuno_decline" else "CSM1cC_016"), "Articuno moves to the Active Spot after acceptance, including an empty transfer")
			if mode != "articuno_decline": check(view.board[0].bench[0].damage == 40, "Articuno's transfer does not heal the former Active Pokémon")
		if mode == "palkia": check(view.board[0].active.energy == [water, rainbow, water], "Palkia receives the selected Energy cards in selection order")
		if mode == "palkia_gx": check(view.board[1].active.energy.is_empty() and view.board[1].bench[0].energy.is_empty() and view.board[1].active.damage == 150, "Palkia GX deals damage before returning all opposing field Energy to the deck and shuffling")
		if mode == "articuno_gx": check(view.board[0].active.energy.is_empty() and view.board[1].active.energy.is_empty() and view.board[0].bench[0].energy == [water, rainbow] and view.board[1].bench[0].energy == [rainbow], "Articuno GX discards both Active Pokémon's Energy while preserving benched attachments")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_B_ENERGY_TRANSFERS_PASS cases=8")

func check_shared_attachment_effects(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var dark := "CSM1DC_DAR"
	var rainbow := "CSM1aC_151"
	var double := "CSM1DC_324"
	var counter := "CSM1bC_150"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"uid": "CSM1aC_071", "mode": "all", "index": 0, "energy": [double, rainbow]},
		{"uid": "CSM1bC_083", "mode": "attack", "index": 2, "energy": [dark, double]},
		{"uid": "CSM1aC_017", "mode": "attack", "index": 2, "energy": [fire]},
		{"uid": "CSM1aC_094", "mode": "ability"},
		{"uid": "CSM1aC_139", "mode": "trainer"},
		{"uid": "CSM1aC_122", "mode": "hammer"},
		{"uid": "CSM1DC_224", "mode": "opening", "turn": 2, "first": 1},
		{"uid": "CSM1DC_224", "mode": "unavailable", "turn": 3, "first": 0},
	]
	for test: Dictionary in cases:
		var attacking: bool = test.mode in ["all", "attack"]
		var ability: bool = test.mode == "ability"
		var own := {"active": {"uid": test.uid if attacking or ability else "CSM1DC_028", "damage": 0, "energy": test.get("energy", [])},
			"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": [counter]}],
			"hand": [] if attacking or ability else [test.uid, "CSM1DC_295"], "deck": [fire, fire], "prizes": [fire, fire], "discard": []}
		var enemy := {"active": {"uid": "CSM1aC_090", "damage": 0, "energy": [fire, double, rainbow]},
			"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": [counter]}], "hand": [],
			"deck": [fire, fire], "prizes": [fire, fire], "discard": []}
		var initial := {"acting_side": 0, "first_side": test.get("first", 0), "turn": test.get("turn", 5), "players": [own, enemy]}
		var game := reference_dealt(initial, records)
		if ability:
			own.active["tool"] = "CSM1DC_269"; own.bench[0]["tool"] = "CSM1DC_271"
			game.gsm.game_state.players[0].active_pokemon.attached_tool = CardInstance.create(records["CSM1DC_269"], 0)
			game.gsm.game_state.players[0].bench[0].attached_tool = CardInstance.create(records["CSM1DC_271"], 0)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if test.mode == "unavailable":
			check(not game.can_train(0, find_hand(game.gsm.game_state.players[0], test.uid)) and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "play_trainer" and action.uid == test.uid), "Wait-and-See Hammer is limited to the second player's first turn")
			game.dispose(); continue
		if attacking:
			check(game.act("declare_attack", 0, test.index), "Godot declares the attachment-removing attack")
			view = native_act(native, 0, {"kind": "attack", "index": test.index, "target": {"kind": "active"}})
		elif ability:
			check(game.act("declare_ability", 0, 0, game.gsm.game_state.players[0].active_pokemon), "Godot uses Gear Restore")
			view = native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "active"}, "index": 0})
		else:
			check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], test.uid)), "Godot declares the attachment trainer")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": test.uid, "target": null})
		if test.mode == "all":
			check(view.board[0].active.energy.is_empty() and view.board[0].bench[0].energy.is_empty() and view.board[1].active.energy == [fire] and view.board[1].bench[0].energy.is_empty(), "Skarmory removes every Special Energy from both fields, including its own attack cost")
		else:
			var selected := [1, 0] if attacking else [1] if ability or test.mode in ["trainer", "hammer"] else [2]
			if ability:
				check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels Tool retrieval before spending the ability")
				view = native_act(native, 0, {"kind": "cancel_trainer"})
				check(game.act("declare_ability", 0, 0, game.gsm.game_state.players[0].active_pokemon), "Godot reopens the unused ability")
				view = native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "active"}, "index": 0})
			check(game.interaction.current_step().items.size() == view.attachments.candidates.size(), "both engines offer the same physical field attachments")
			for index: int in selected: view = native_act(native, 0, {"kind": "select_attachment", "index": index})
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "field attachment choices preserve order and origin through a checkpoint")
			check(game.act("effect_choice", 0, game.interaction.token, null, selected), "Godot confirms physical attachments in selection order")
			view = native_act(native, 0, {"kind": "confirm_attachments"})
			if attacking: check(view.board[1].discard == [double, fire] and view.board[1].active.energy == [rainbow], "discarding two physical Energy cards preserves the chosen order")
			if ability: check(game.gsm.game_state.players[0].hand[-1].card_data.get_uid() == "CSM1DC_271" and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability"), "Gear Restore returns the selected Tool and spends its once-per-turn use")
			if test.mode == "hammer": check(view.board[1].discard == [rainbow], "Enhanced Hammer recognizes Rainbow Energy as a Special Energy card")
			if test.mode == "trainer": check(view.board[1].lost == [rainbow] and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "draw_supporter"), "Faba sends the selected Special Energy to the Lost Zone and spends the Supporter")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_SHARED_ATTACHMENT_EFFECTS_PASS cases=8")

func check_coin_energy_discard(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var metal := "CSM1DC_MET"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var heads := 0
	var tails := 0
	for seed_value in range(4):
		for empty: bool in [false, true]:
			var initial := {"seed": seed_value, "acting_side": 0, "first_side": 0, "turn": 5, "players": [
				{"active": {"uid": "CSM1aC_087", "damage": 0, "energy": [metal]}, "bench": [], "hand": [],
					"deck": [fire, fire], "prizes": [fire], "discard": []},
				{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": [] if empty else [fire, double]}, "bench": [], "hand": [],
					"deck": [fire, fire], "prizes": [fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			check(game.act("declare_attack", 0, 0), "Godot flips for the opponent Energy discard")
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			if view.phase.kind == "attack_payment":
				heads += 1
				check(game.interaction != null and game.interaction.current_step().id == "discard_opponent_active_energy" and not game.interaction.can_cancel(), "the heads choice selects exactly one physical Energy card and cannot be cancelled")
				check(not action_keys(view.legal_actions).has(normalized({"kind": "cancel_attack"})), "a revealed coin commits the native attack")
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the coin and Energy choice survive a checkpoint without rerolling")
				check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot discards Double Colorless Energy as one physical card")
				view = native_act(native, 0, {"kind": "pay_attack_energy", "indices": [1]})
				check(view.board[1].active.energy == [fire] and view.board[1].discard == [double], "the selected Energy moves to the opponent's discard")
			else:
				if not empty: tails += 1
				check(view.board[1].discard.is_empty(), "tails and empty attachments leave the field unchanged")
			compare_position(game, rules, view, 0)
			game.dispose()
	check(heads > 0 and tails > 0, "the deterministic seeds cover both coin outcomes")
	print("RUST_COIN_ENERGY_DISCARD_PASS cases=8")

func check_defensive_and_checkup_passives(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var lightning := "CSM1DC_LIG"
	var grass := "CSM1DC_GRA"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var arbok := {"uid": "CSM1DC_099", "damage": 0, "energy": []}
	check_formula_case(rules, {"uid": "CSM1DC_036", "damage": 0, "energy": [fire, fire]}, [], [], [], arbok, [], 0, 0, "")
	check_formula_case(rules, {"uid": "CSM1DC_201", "damage": 0, "energy": [lightning, fire, fire]}, [], [], [], arbok, [], 0, 40, "")
	check_formula_case(rules, {"uid": "CSM1DC_201", "damage": 0, "energy": [lightning, fire, fire]}, [], [], [], {"uid": "CSM1aC_090", "damage": 0, "energy": []}, [arbok], 0, 70, "")
	for test: Dictionary in [
		{"mode": "burn", "enemy_ability": true, "expected": 60},
		{"mode": "burn", "enemy_ability": false, "expected": 20},
		{"mode": "sleep", "bench_target": false},
		{"mode": "sleep", "bench_target": true},
		{"mode": "sturdy", "damage": 0},
		{"mode": "sturdy", "damage": 10},
		{"mode": "endure"},
		{"mode": "shield", "energy": [grass], "expected": 0},
		{"mode": "shield", "energy": ["CSM1aC_151"], "expected": 0},
		{"mode": "shield", "energy": [fire], "expected": 30},
	]:
		var own := {"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": [],
			"hand": [fire], "deck": [fire, fire, fire, fire], "prizes": [fire, fire], "discard": []}
		var enemy := {"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": [],
			"hand": [], "deck": [fire, fire, fire, fire], "prizes": [fire, fire], "discard": []}
		if test.mode == "burn":
			( enemy if test.enemy_ability else own ).bench = [{"uid": "CSM1aC_020", "damage": 0, "energy": []}, {"uid": "CSM1aC_020", "damage": 0, "energy": []}]
		elif test.mode == "sleep":
			if test.bench_target: own.bench = [{"uid": "CSM1bC_116", "damage": 0, "energy": []}]
			else: own.active.uid = "CSM1bC_116"
		elif test.mode == "sturdy":
			own.active = {"uid": "CSM1bC_040", "damage": 0, "energy": [grass, fire, fire]}
			enemy.active = {"uid": "CSM1cC_039", "damage": test.damage, "energy": []}
			enemy.bench = [{"uid": "CSM1DC_028", "damage": 0, "energy": []}]
		elif test.mode == "endure":
			own.active = {"uid": "CSM1cC_038", "damage": 10, "energy": ["CSM1DC_FIG"]}
			enemy.active = {"uid": "CSM1bC_040", "damage": 0, "energy": [grass, fire, fire]}
		else:
			own.active = {"uid": "CSM1bC_043", "damage": 0, "energy": [grass]}
			enemy.active.energy = test.energy
			enemy.bench = [{"uid": "CSM1bC_017", "damage": 0, "energy": []}]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [own, enemy]}
		var game := reference_dealt(initial, records)
		if test.mode == "burn": game.gsm.game_state.players[0].active_pokemon.set_status("burned", true); own.active["conditions"] = {"burned": true}
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if test.mode == "burn":
			check(game.act("end", 0), "Godot settles burn with an opposing or friendly Burning Spirit")
			view = native_act(native, 0, {"kind": "end"})
			check(view.board[0].active.damage == test.expected, "Burning Spirit sets opposing burn damage to 60 without stacking")
		elif test.mode == "sleep":
			var target := {"kind": "bench", "index": 0} if test.bench_target else {"kind": "active"}
			check(game.act("attach", 0, find_hand(game.gsm.game_state.players[0], fire), select_slot(game.gsm.game_state.players[0], target)), "Godot attaches Energy to Komala")
			view = native_act(native, 0, {"kind": "attach", "uid": fire, "target": target})
			check((view.board[0].bench[0] if test.bench_target else view.board[0].active).get("conditions", {}).get("movement", "") == ("" if test.bench_target else "asleep"), "Absolute Sleep triggers only for the Active Pokémon's hand attachment")
		else:
			var index := 1 if test.mode in ["sturdy", "endure"] else 0
			check(game.act("declare_attack", 0, index), "Godot uses the attack for " + test.mode)
			view = native_act(native, 0, {"kind": "attack", "index": index, "target": {"kind": "active"}})
			if test.mode == "sturdy": check(view.board[1].active.damage == 120 if test.damage == 0 else view.board[1].active == null, "Sturdy survives at ten HP only when initially undamaged")
			if test.mode == "endure":
				check(game.act("declare_attack", 1, 1), "Godot attacks the Pokémon protected by Endure")
				view = native_act(native, 1, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
				check(view.board[0].active.damage == 60, "Endure preserves ten HP even from a damaged starting position")
			if test.mode == "shield": check(view.board[1].active.damage == test.expected, "Nature Power requires a Grass Energy supply and blocks Ultra Beast attack damage")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_DEFENSIVE_AND_CHECKUP_PASSIVES_PASS cases=13")

func check_additional_formula_conditions(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var lightning := "CSM1DC_LIG"
	var fairy := "CSM1DC_FAI"
	var fighting := "CSM1DC_FIG"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cynthia := ""
	var charm := ""
	for uid: String in rules.card_names:
		if rules.card_names[uid] == "竹兰": cynthia = uid
		if rules.tools.has(uid) and rules.tools[uid].kind == "fairy_charm": charm = uid
	check(cynthia != "" and charm != "", "formula regressions use actual Cynthia and Fairy Charm cards")
	var cases := []
	for uid: String in ["CSM1bC_040", "CSM1bC_163", "CSM1bC_185", "CSM1bC_051"]:
		for switched: bool in [false, true]: cases.append({"uid": uid, "energy": [lightning] if uid == "CSM1bC_051" else [grass], "switched": switched, "damage": (80 if switched else 10) if uid == "CSM1bC_051" else (120 if switched else 30)})
	for lost: Array in [[], [fire], ["CSM1aC_151"], [lightning]]:
		cases.append({"uid": "CSM1bC_056", "energy": [lightning, fire], "lost": lost, "damage": 120 if lost == [lightning] else 30})
	for supporter: String in ["", "CSM1DC_295", cynthia]:
		cases.append({"uid": "CSM1cC_047", "index": 1, "energy": [fighting, fire, fire], "supporter": supporter, "damage": 200 if supporter == cynthia else 100})
	for tool: String in ["", charm]:
		cases.append({"uid": "CSM1cC_070", "index": 1, "energy": [fairy, fire, fire], "tool": tool, "damage": 140 if tool == charm else 70})
	for test: Dictionary in cases:
		var attacker := {"uid": test.uid, "damage": 0, "energy": test.energy}
		if test.get("tool", "") != "": attacker["tool"] = test.tool
		var switched: bool = test.get("switched", false)
		var players := [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []} if switched else attacker,
				"bench": [attacker] if switched else [], "hand": ["CSM1DC_257"] + ([test.supporter] if test.get("supporter", "") != "" else []),
				"deck": [fire, fire, fire, fire, fire, fire, fire, fire], "prizes": [fire, fire], "discard": [], "lost": test.get("lost", [])},
			{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		if test.get("tool", "") != "": game.gsm.game_state.players[0].active_pokemon.attached_tool = CardInstance.create(records[test.tool], 0)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if switched:
			check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], "CSM1DC_257")), "Godot declares Switch for entered-active damage")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot moves the attacker from the bench")
			view = native_act(native, 0, {"kind": "switch", "item": "CSM1DC_257", "bench": 0})
		if test.get("supporter", "") != "":
			check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], test.supporter)), "Godot plays the named or unrelated Supporter")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": test.supporter, "target": null} if test.supporter == cynthia else {"kind": "draw_supporter", "uid": test.supporter})
		var index: int = test.get("index", 0)
		check(game.act("declare_attack", 0, index), "Godot uses the conditional damage attack " + test.uid)
		view = native_act(native, 0, {"kind": "attack", "index": index, "target": {"kind": "active"}})
		check(view.board[1].active.damage == test.damage, "conditional damage %s: expected %s, actual %s" % [test, test.damage, view.board[1].active.damage])
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ADDITIONAL_FORMULA_CONDITIONS_PASS cases=17")

func check_turn_rules(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"uid": "CSM1DC_036", "energy": [fire, fire], "mode": "boost"},
		{"uid": "CSM1DC_036", "energy": [fire, fire], "mode": "boost_switch"},
		{"uid": "CSM1aC_115", "energy": [fire], "mode": "outgoing"},
		{"uid": "CSM1DC_054", "energy": [fire], "mode": "heal"},
		{"uid": "CSM1DC_089", "energy": [fire], "mode": "item"},
		{"uid": "CSM1bC_105", "energy": ["CSM1DC_DAR", fire], "mode": "item"},
		{"uid": "CSM1bC_105", "energy": ["CSM1DC_DAR", "CSM1DC_PSY", fire], "index": 1, "mode": "energy"},
		{"uid": "CSM1cC_103", "energy": [fire], "mode": "trainers", "turn": 2},
	]
	for test: Dictionary in cases:
		var players := [
			{"active": {"uid": test.uid, "damage": 0, "energy": test.energy}, "bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}],
				"hand": ["CSM1DC_257", "CSM1DC_257"], "deck": [fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_036" if test.mode == "outgoing" else "CSM1DC_077", "damage": 40, "energy": [fire, fire]},
				"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}],
				"hand": ["CSM1DC_237", "CSM1DC_269", "CSM1DC_295", "CSM1aC_151", fire],
				"deck": [fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]
		if test.mode == "heal":
			players[1].active.energy.append("CSM1DC_WAT"); players[1].hand.append("CSM1DC_286")
		var initial := {"acting_side": 0, "first_side": 1, "turn": test.get("turn", 5), "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var index: int = test.get("index", 0)
		check(game.act("declare_attack", 0, index), "Godot uses a turn effect attack " + test.mode)
		view = native_act(native, 0, {"kind": "attack", "index": index, "target": {"kind": "active"}})
		if test.mode == "heal": check(not game.can_train(1, find_hand(game.gsm.game_state.players[1], "CSM1DC_286")), "Lana needs at least one damaged Water-Energy target that can actually heal")
		compare_position(game, rules, view, 0)
		if test.mode.begins_with("boost"):
			check(game.act("end", 1), "Godot advances to the boosted attack turn")
			view = native_act(native, 1, {"kind": "end"})
			if test.mode == "boost_switch":
				for _step in 2:
					check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], "CSM1DC_257")), "Godot declares Switch to clear the attack boost")
					check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot switches away and back")
					view = native_act(native, 0, {"kind": "switch", "item": "CSM1DC_257", "bench": 0})
			check(game.act("declare_attack", 0, 0), "Godot repeats the boost attack")
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			check(view.board[1].active.damage == (100 if test.mode == "boost_switch" else 150), "the same attack gets its next-turn bonus until it leaves the Active Spot")
		elif test.mode == "outgoing":
			check(game.act("declare_attack", 1, 0), "Godot attacks with an outgoing damage reduction")
			view = native_act(native, 1, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			check(view.board[0].active.damage == 10, "outgoing reduction subtracts from printed damage before weakness")
		else:
			var blocked := {"kind": "play_trainer", "uid": "CSM1DC_237", "target": {"kind": "active"}}
			if test.mode == "energy": blocked = {"kind": "attach", "uid": "CSM1aC_151", "target": {"kind": "active"}}
			check(not action_keys(view.legal_actions).has(normalized(blocked)), "turn restrictions remove the prohibited card action")
			var rejected: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "act", "side": 1, "action": blocked})))
			check(rejected.status == "error", "direct native commands cannot bypass the temporary restriction")
			check(game.act("end", 1) and game.act("end", 0), "Godot advances beyond the restricted turn")
			view = native_act(native, 1, {"kind": "end"}); view = native_act(native, 0, {"kind": "end"})
			check(action_keys(view.legal_actions).has(normalized(blocked)), "the card action returns after the restricted turn")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_TURN_RULES_PASS cases=8")

func check_additional_passives(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var sunshine := {"uid": "CSM1bC_033", "damage": 0, "energy": []}
	var defender := {"uid": "CSM1aC_090", "damage": 0, "energy": []}
	check_formula_case(rules, {"uid": "CSM1DC_028", "damage": 0, "energy": [fire]}, [sunshine], [], [], defender, [], 0, 60, "")
	check_formula_case(rules, {"uid": "CSM1DC_028", "damage": 0, "energy": [fire]}, [sunshine, sunshine], [], [], defender, [], 0, 100, "")
	check_formula_case(rules, {"uid": "CSM1bC_033", "damage": 0, "energy": [grass, grass, fire]}, [], [], [], defender, [], 0, 100, "")
	check_formula_case(rules, {"uid": "CSM1DC_121", "damage": 0, "energy": [fire, fire]}, [sunshine], [], [], defender, [], 0, 40, "")
	var armored := {"uid": "CSM1bC_039", "damage": 0, "energy": []}
	check_formula_case(rules, {"uid": "CSM1DC_028", "damage": 0, "energy": [fire]}, [], [], [], armored, [], 0, 0, "")
	check_formula_case(rules, {"uid": "CSM1DC_028", "damage": 0, "energy": [fire]}, [sunshine], [], [], armored, [], 0, 30, "")
	check_formula_case(rules, {"uid": "CSM1DC_201", "damage": 0, "energy": ["CSM1DC_LIG", fire, fire]}, [], [], [], armored, [], 0, 70, "")
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Dictionary in [
		{"uid": "CSM1DC_011", "damage": 10},
		{"uid": "CSM1cC_098", "damage": 30},
		{"uid": "CSM1DC_028", "bench_uid": "CSM1cC_098", "damage": 0},
	]:
		var players := [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": [fire]}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": test.uid, "damage": 0, "energy": []},
				"bench": [{"uid": test.get("bench_uid", "CSM1DC_028"), "damage": 0, "energy": []}], "hand": [],
				"deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot attacks into a damage reaction ability")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(view.board[0].active.damage == test.damage, "Poison Point applies poison before checkup; Rough Skin places three counters only from the Active Spot")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ADDITIONAL_PASSIVES_PASS cases=10")

func check_rotom_attack_cost(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var tool := "CSM1DC_269"
	var tax := ""
	var records := {}
	for entry: Dictionary in spec.cards:
		var uid: String = entry.set_code + "_" + entry.card_index
		records[uid] = CardData.from_dict(entry)
	for uid: String in rules.pokemon:
		if rules.pokemon[uid].get("passive") != null and rules.pokemon[uid].passive.kind == "opponent_attack_tax": tax = uid
	check(tax != "", "the attack tax regression uses a catalog Pokémon")
	var cases := []
	for uid: String in ["CSM1aC_021", "CSM1aC_042", "CSM1aC_114", "CSM1bC_026", "CSM1bC_060", "CSM1cC_027", "CSM1cC_028"]:
		cases.append({"uid": uid, "count": 8, "allowed": false})
		cases.append({"uid": uid, "count": 9, "allowed": true})
	cases.append({"uid": "CSM1aC_021", "count": 9, "tax": true, "allowed": true})
	cases.append({"uid": "CSM1aC_021", "count": 9, "opponent_discard": true, "allowed": false})
	cases.append({"uid": "CSM1aC_021", "count": 9, "discard_uid": "CSM1DC_295", "allowed": false})
	cases.append({"uid": "CSM1DC_028", "count": 9, "allowed": false})
	for test: Dictionary in cases:
		var discard := []; discard.resize(test.count); discard.fill(test.get("discard_uid", tool))
		var players := [
			{"active": {"uid": test.uid, "damage": 0, "energy": []}, "bench": [{"uid": "CSM1aC_021", "damage": 0, "energy": []}],
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": [] if test.get("opponent_discard", false) else discard},
			{"active": {"uid": tax if test.get("tax", false) else "CSM1aC_090", "damage": 0, "energy": []},
				"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": discard if test.get("opponent_discard", false) else []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "attack") == test.allowed, "Rotom requires nine Tools in its own discard and removes the complete attack cost")
		check(game.gsm.can_use_attack(0, 0) == test.allowed, "Godot Rotom removes every Energy requirement, including additional costs")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ROTOM_ATTACK_COST_PASS cases=18")

func check_special_energy_accounting(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var psychic := "CSM1DC_PSY"
	var double := "CSM1DC_324"
	var counter := "CSM1bC_150"
	var rainbow := "CSM1aC_151"
	var beast := "CSM1aC_150"
	var boost := "CSM1cC_150"
	var metal := "CSM1DC_MET"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"uid": "CSM1DC_026", "energy": [counter], "own_prizes": 3, "allowed": true, "retreat": false, "damage": 30},
		{"uid": "CSM1DC_026", "energy": [counter], "own_prizes": 2, "allowed": false, "retreat": false},
		{"uid": "CSM1DC_026", "energy": [counter], "own_prizes": 1, "allowed": false, "retreat": false},
		{"uid": "CSM1DC_026", "energy": [counter, fire], "own_prizes": 3, "allowed": true, "retreat": true, "damage": 30},
		{"uid": "CSM1DC_026", "energy": [counter, fire], "own_prizes": 2, "allowed": false, "retreat": false},
		{"uid": "CSM1cC_050", "energy": [counter], "own_prizes": 3, "allowed": false, "retreat": false},
		{"uid": "CSM1cC_050", "energy": [rainbow], "own_prizes": 3, "allowed": true, "retreat": false, "damage": 30},
		{"uid": "CSM1DC_026", "index": 1, "energy": [grass, grass], "own_prizes": 2, "allowed": true, "retreat": true, "dense": true, "damage": 130},
		{"uid": "CSM1DC_026", "index": 1, "energy": [grass, grass], "own_prizes": 2, "allowed": false, "retreat": false},
		{"uid": "CSM1cC_064", "energy": [beast], "own_prizes": 2, "allowed": true, "retreat": false, "damage": 60},
		{"uid": "CSM1DC_028", "index": 1, "energy": [beast, double], "own_prizes": 2, "allowed": false, "retreat": true},
		{"uid": "CSM1DC_028", "energy": [beast], "own_prizes": 2, "allowed": true, "retreat": true, "damage": 20},
		{"uid": "CSM1cC_064", "energy": [boost], "own_prizes": 2, "allowed": false, "retreat": false, "stage_twos": ["CSM1DC_003", "CSM1aC_090", "CSM1aC_004"]},
		{"uid": "CSM1aC_090", "energy": [boost], "own_prizes": 2, "allowed": false, "retreat": false, "stage_twos": ["CSM1DC_003"]},
		{"uid": "CSM1aC_090", "energy": [boost, metal, fire], "own_prizes": 2, "allowed": true, "retreat": true, "stage_twos": ["CSM1DC_003"], "damage": 230, "lost": [boost]},
		{"uid": "CSM1aC_090", "energy": [boost], "own_prizes": 2, "allowed": true, "retreat": true, "stage_twos": ["CSM1DC_003", "CSM1aC_004"], "damage": 230, "lost": [boost]},
		{"uid": "CSM1DC_003", "energy": [boost], "own_prizes": 2, "allowed": true, "retreat": true, "stage_twos": ["CSM1aC_090", "CSM1aC_004"], "damage": 90},
	]
	for test: Dictionary in cases:
		var prizes := []; prizes.resize(test.own_prizes); prizes.fill(fire)
		var bench := [{"uid": "CSM1DC_028", "damage": 0, "energy": []}]
		if test.get("dense", false): bench.append({"uid": "CSM1DC_003", "damage": 0, "energy": []})
		for uid: String in test.get("stage_twos", []): bench.append({"uid": uid, "damage": 0, "energy": []})
		var players := [
			{"active": {"uid": test.uid, "damage": 0, "energy": test.energy}, "bench": bench,
				"hand": [], "deck": [fire, fire], "prizes": prizes, "discard": []},
			{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var index: int = test.get("index", 0)
		check(view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "attack" and action.index == index) == test.allowed, "special Energy and Dense Jungle pay the correct typed attack cost")
		check(view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "retreat") == test.retreat, "retreat uses the same contextual Energy units")
		compare_position(game, rules, view, 0)
		if test.allowed:
			check(game.act("declare_attack", 0, index), "Godot attacks with a contextual Energy supply")
			view = native_act(native, 0, {"kind": "attack", "index": index, "target": {"kind": "active"}})
			check(view.board[1].active.damage == test.damage, "contextual Energy applies the printed attack and damage modifiers")
			if test.has("lost"):
				check(view.board[0].lost == test.lost, "discarding attached Prism Star Energy sends it to the Lost Zone")
			compare_position(game, rules, view, 0)
		game.dispose()
	var defender := {"uid": "CSM1DC_201", "damage": 0, "energy": [counter]}
	var lele := {"uid": "CSM1DC_121", "damage": 0, "energy": [counter, double]}
	check_formula_case(rules, lele, [], [], [], defender, [], 0, 100, "", "", [1, 3])
	check_formula_case(rules, lele, [], [], [], defender, [], 0, 80, "", "", [3, 1])
	var venusaur := {"uid": "CSM1DC_003", "damage": 0, "energy": []}
	lele.energy = [grass, double]; defender.energy = [grass]
	check_formula_case(rules, lele, [venusaur], [], [], defender, [], 0, 100, "")
	lele.energy = [rainbow, double]
	check_formula_case(rules, lele, [venusaur], [], [], defender, [], 0, 80, "")
	var necrozma := {"uid": "CSM1aC_059", "damage": 0, "energy": [rainbow, psychic, double]}
	check_formula_case(rules, necrozma, [], [], [], {"uid": "CSM1DC_077", "damage": 0, "energy": []}, [], 0, 130, "")
	for energy: String in [rainbow, "CSM1aC_211"]:
		for heal: bool in [false, true]:
			var players := [
				{"active": {"uid": "CSM1DC_209" if heal else "CSM1DC_028", "damage": 0, "energy": []},
					"bench": [{"uid": "CSM1DC_028", "damage": 50, "energy": []}] if heal else [], "hand": [energy],
					"deck": [fire, fire], "prizes": [fire], "discard": []},
				{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": [], "hand": [],
					"deck": [fire, fire], "prizes": [fire], "discard": []},
			]
			var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
			var game := reference_dealt(initial, records)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			var target := {"kind": "bench", "index": 0} if heal else {"kind": "active"}
			check(game.act("attach", 0, find_hand(game.gsm.game_state.players[0], energy), select_slot(game.gsm.game_state.players[0], target)), "Godot attaches Rainbow Energy from hand")
			view = native_act(native, 0, {"kind": "attach", "uid": energy, "target": target})
			check((view.board[0].bench[0].damage if heal else view.board[0].active.damage) == (0 if heal else 10), "Rainbow Energy places one counter before Miltank's attachment healing")
			compare_position(game, rules, view, 0)
			game.dispose()
	print("RUST_SPECIAL_ENERGY_ACCOUNTING_PASS")

func check_rainbow_attachment_knockout(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var rainbow := "CSM1aC_151"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var players := [
		{"active": {"uid": "CSM1DC_028", "damage": 60, "energy": []}, "bench": [{"uid": "CSM1DC_001", "damage": 0, "energy": []}],
			"hand": [rainbow], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": [], "hand": [],
			"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
	]
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
	var game := reference_dealt(initial, records)
	var state := game.gsm.game_state
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	check(game.act("attach", 0, find_hand(state.players[0], rainbow), state.players[0].active_pokemon), "Godot attaches Rainbow Energy to a Pokémon with ten HP remaining")
	view = native_act(native, 0, {"kind": "attach", "uid": rainbow, "target": {"kind": "active"}})
	var pending := game.gsm.get_pending_decision_snapshot()
	check(pending.get("kind") == "take_prize" and view.phase.kind == "take_prize" and view.actor == 1, "Rainbow Energy's counter immediately knocks out its recipient and awards the opponent a prize")
	if pending.get("kind") != "take_prize": game.dispose(); return
	compare_position(game, rules, view, 0)
	check(game.act("prize", 1, 0), "Godot takes the attachment knockout prize")
	view = native_act(native, 1, {"kind": "take_prize", "slot": 0})
	check(game.act("promote", 0, 0, state.players[0].bench[0]), "Godot promotes after the attachment knockout")
	view = native_act(native, 0, {"kind": "promote", "bench": 0})
	check(view.phase.kind == "main" and view.actor == 0 and view.turn == 5, "attachment knockout resumes the same turn after prizes and promotion")
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_RAINBOW_ATTACHMENT_KNOCKOUT_PASS")

func check_deck_arrangements(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var grass := "CSM1DC_GRA"
	var supporter := "CSM1DC_295"
	var item := "CSM1DC_247"
	var rotom := "CSM1DC_266"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for reorder: bool in [true, false]:
		for size: int in [1, 5]:
			var deck := [fire, item, supporter, water, grass].slice(0, size)
			var players := [
				{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [rotom, rotom],
					"deck": deck, "prizes": [fire], "discard": []},
				{"active": {"uid": "CSM1DC_077", "damage": 0, "energy": []}, "bench": [], "hand": [],
					"deck": [fire, fire], "prizes": [fire], "discard": []},
			]
			var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
			var game := reference_dealt(initial, records)
			var state := game.gsm.game_state
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			check(game.act("declare_trainer", 0, find_hand(state.players[0], rotom)), "Godot declares Rotom Dex Poké Finder Mode")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": rotom, "target": null})
			check(view.arrange.top == deck.slice(0, 4) and view.phase.kind == "arrange_peek" and not game.interaction.can_cancel(), "both privately preview the same top cards before choosing a mode")
			check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot confirms the deck preview")
			view = native_act(native, 0, {"kind": "confirm_arrange"})
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the arrangement mode survives a checkpoint")
			native = resumed
			check(game.act("effect_choice", 0, game.interaction.token, null, [0 if reorder else 1]), "Godot chooses rearrangement or whole-deck shuffle")
			view = native_act(native, 0, {"kind": "choose_arrange_mode", "order": reorder})
			if reorder:
				var order := range(mini(4, size)); order.reverse()
				check(game.act("effect_choice", 0, game.interaction.token, null, order), "Godot reverses the inspected top cards")
				for index: int in order: view = native_act(native, 0, {"kind": "select_arrange", "index": index})
				view = native_act(native, 0, {"kind": "confirm_arrange"})
			compare_position(game, rules, view, 0)
			check(int(view.random_events) == (0 if reorder or size == 1 else 1), "reordering consumes no shuffle event and a one-card shuffle consumes none")
			check(game.act("declare_trainer", 0, find_hand(state.players[0], rotom)), "Godot reopens the resulting deck top")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": rotom, "target": null})
			var top: Array = game.interaction.current_step().items.map(func(card: CardInstance) -> String: return card.card_data.get_uid())
			check(view.arrange.top == top, "the resulting physical deck order matches on the next inspection")
			if reorder:
				var expected := deck.slice(0, 4); expected.reverse()
				check(view.arrange.top == expected, "the first selected card is the new top card")
			game.dispose()
	for empty_own: bool in [false, true]:
		var hiker := "CSM1DC_312"
		var players := [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [hiker],
				"deck": [] if empty_own else [fire, water], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_077", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [grass, fire, supporter], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_trainer", 0, find_hand(state.players[0], hiker)), "Godot declares Hiker")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": hiker, "target": null})
		check(view.arrange.top.is_empty() and game.interaction.can_cancel(), "Hiker reveals no deck before choosing a side")
		check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels before inspecting a deck")
		view = native_act(native, 0, {"kind": "cancel_arrange"})
		compare_position(game, rules, view, 0)
		check(game.act("declare_trainer", 0, find_hand(state.players[0], hiker)), "Godot declares Hiker again")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": hiker, "target": null})
		check(game.act("effect_choice", 0, game.interaction.token, null, [0 if empty_own else 1]), "Godot chooses the opposing deck")
		view = native_act(native, 0, {"kind": "choose_arrange_side", "side": 1})
		check(view.arrange.top == [grass, fire, supporter] and not game.interaction.can_cancel(), "Hiker inspects the opposing top cards and commits the choice")
		check(game.act("effect_choice", 0, game.interaction.token, null, [2]), "Godot keeps the chosen Supporter on top")
		view = native_act(native, 0, {"kind": "choose_arrange_top", "index": 2})
		compare_position(game, rules, view, 0)
		check(game.act("end", 0), "Godot ends the turn after Hiker")
		view = native_act(native, 0, {"kind": "end"})
		check(state.players[1].hand[0].card_data.get_uid() == supporter, "the opponent draws the retained top card")
		compare_position(game, rules, view, 0)
		game.dispose()
	for ability: bool in [false, true]:
		var lapras := "CSM1cC_014"
		var players := [
			{"active": {"uid": "CSM1DC_028" if ability else "CSM1aC_065", "damage": 0, "energy": []},
				"bench": [{"uid": lapras, "damage": 0, "energy": []}] if ability else [], "hand": [],
				"deck": [fire, supporter, water], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_077", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if ability:
			check(game.act("declare_ability", 0, 0, state.players[0].bench[0]), "Godot uses Lapras's deck arrangement ability")
			view = native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "bench", "index": 0}, "index": 0})
		else:
			check(game.act("declare_attack", 0, 0), "Godot uses Alolan Diglett's deck arrangement attack")
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		var order := [1, 0] if ability else [2, 1, 0]
		check(game.act("effect_choice", 0, game.interaction.token, null, order), "Godot selects the complete top-card order")
		for index: int in order: view = native_act(native, 0, {"kind": "select_arrange", "index": index})
		view = native_act(native, 0, {"kind": "confirm_arrange"})
		compare_position(game, rules, view, 0)
		if ability:
			check(game.act("end", 0), "Godot ends after the arrangement ability")
			view = native_act(native, 0, {"kind": "end"})
		check(game.act("end", 1), "Godot returns to the arranging player's turn")
		view = native_act(native, 1, {"kind": "end"})
		check(state.players[0].hand[0].card_data.get_uid() == (supporter if ability else water), "the next turn draws the new top card")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_DECK_ARRANGEMENTS_PASS cases=8")

func check_shedinja_life_vessel(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var vessel := "CSM1bC_073"
	var basic := "CSM1DC_028"
	var goggles := "CSM1aC_135"
	var band := "CSM1DC_269"
	var tower := "CSM1aC_149"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["basic", "gx", "poison", "tower", "genesect"]:
		var carrier: String = "CSM1aC_004" if mode == "gx" else "CSM1aC_086" if mode == "genesect" else basic
		var enemy: String = "CSM1aC_004" if mode == "genesect" else basic
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": carrier, "damage": 240 if mode == "gx" else 40 if mode == "genesect" else 60,
				"energy": [], "tool": band if mode == "genesect" else null, "conditions": {"poisoned": true} if mode == "poison" else {}},
				"bench": [{"uid": vessel, "damage": 0, "energy": [fire], "tool": goggles, "underneath": ["CSM1bC_019"]},
					{"uid": "CSM1DC_001", "damage": 0, "energy": []}], "hand": [tower] if mode == "tower" else [],
				"deck": [fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
			{"active": {"uid": enemy, "damage": 0, "energy": [fire, fire, fire] if mode == "genesect" else [fire]},
				"bench": [], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var source := own.bench[0]
		source.pokemon_stack.push_front(CardInstance.create(records["CSM1bC_019"], 0))
		source.attached_tool = CardInstance.create(records[goggles], 0)
		if mode == "genesect": own.active_pokemon.attached_tool = CardInstance.create(records[band], 0)
		if mode == "poison": own.active_pokemon.set_status("poisoned", true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_ability", 0, 0, source), "Godot declares Life Vessel from the Bench")
		view = native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "bench", "index": 0}, "index": 0})
		check(view.phase.kind == "life_vessel_target" and game.interaction.current_step().id == "b_shedinja_target", "both engines ask for an eligible recipient")
		if mode == "basic":
			check(game.act("cancel_effect", 0, game.interaction.token), "Godot can cancel before choosing the Life Vessel target")
			view = native_act(native, 0, {"kind": "cancel_life_vessel"})
			check(game.act("declare_ability", 0, 0, source), "Godot can declare Life Vessel after cancellation")
			view = native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "bench", "index": 0}, "index": 0})
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var restored: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(restored, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Life Vessel's target choice survives replay")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot attaches Shedinja to the Active")
		view = native_act(native, 0, {"kind": "choose_life_vessel", "target": {"kind": "active"}})
		check(normalized(native_act(restored, 0, {"kind": "choose_life_vessel", "target": {"kind": "active"}})) == normalized(view), "restored Life Vessel resolves identically")
		check(view.board[0].discard == [fire, goggles, "CSM1bC_019"], "Shedinja discards its attachments and evolution card, retaining its own Pokémon identity")
		check((view.board[0].active.get("extra_tools", []) == [vessel] if mode == "genesect" else view.board[0].active.tool == vessel), "Life Vessel occupies an available Tool slot")
		compare_position(game, rules, view, 0)
		if mode == "tower":
			check(game.act("declare_play_stadium", 0, find_hand(own, tower)), "Godot suppresses Tools with Faba's Laboratory")
			view = native_act(native, 0, {"kind": "play_stadium", "uid": tower})
		check(game.act("end", 0), "Godot advances to the knockout")
		view = native_act(native, 0, {"kind": "end"})
		if mode != "poison":
			check(game.act("declare_attack", 1, 0), "Godot knocks out the Life Vessel holder")
			view = native_act(native, 1, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		var prizes := 1 if mode in ["gx", "tower", "genesect"] else 0
		check(view.phase.kind == ("take_prize" if prizes else "promote"), "Life Vessel reduces the prize count on attack and between-turn knockouts unless suppressed")
		if prizes: check(view.phase.remaining == prizes, "the opponent takes the reduced number of prizes")
		check(view.board[0].discard.has(vessel), "the attached Pokémon card goes to the discard pile with the carrier")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_SHEDINJA_LIFE_VESSEL_PASS cases=5")

func check_shedinja_active_promotion(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
		{"active": {"uid": "CSM1bC_073", "damage": 0, "energy": []},
			"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
	]}
	var game := reference_dealt(initial, records)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	check(game.act("declare_ability", 0, 0, game.gsm.game_state.players[0].active_pokemon), "Godot declares Life Vessel from the Active")
	var view := native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "active"}, "index": 0})
	check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot attaches Life Vessel to its only Benched Pokémon")
	view = native_act(native, 0, {"kind": "choose_life_vessel", "target": {"kind": "bench", "index": 0}})
	check(game.gsm.get_pending_decision_snapshot().get("kind") == "send_out", "removing the Active Pokémon requests a replacement before play continues")
	check(view.phase.kind == "promote" and view.actor == 0 and view.board[0].bench[0].tool == "CSM1bC_073", "Rust requests the same replacement with Shedinja attached")
	check(game.act("promote", 0, 0, game.gsm.game_state.players[0].bench[0]), "Godot promotes the vessel's recipient")
	view = native_act(native, 0, {"kind": "promote", "bench": 0})
	check(view.phase.kind == "main" and view.actor == 0 and view.turn == 5, "promotion returns to the same turn")
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_SHEDINJA_ACTIVE_PROMOTION_PASS")

func check_double_tool_removal(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var band := "CSM1DC_269"
	var goggles := "CSM1aC_135"
	var blower := "CSM1DC_252"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for selection: Array in [[0], [1], [1, 0]]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [blower],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_086", "damage": 0, "energy": [], "tool": band, "extra_tools": [goggles]},
				"bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var target := game.gsm.game_state.players[1].active_pokemon
		target.attached_tools.append(CardInstance.create(records[band], 1))
		target.attached_tools.append(CardInstance.create(records[goggles], 1))
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], blower)), "Godot declares Field Blower")
		var view := native_act(native, 0, {"kind": "play_trainer", "uid": blower, "target": null})
		check(view.attachments.candidates.size() == 2 and game.interaction.current_step().items.size() == 2, "Field Blower lists both physical Tools")
		for index: int in selection: view = native_act(native, 0, {"kind": "select_attachment", "index": index})
		check(game.act("effect_choice", 0, game.interaction.token, null, selection), "Godot removes the chosen Tools")
		view = native_act(native, 0, {"kind": "confirm_attachments"})
		check(view.board[1].discard == selection.map(func(index: int) -> String: return [band, goggles][index]), "Tools are discarded in the physical selection order")
		compare_position(game, rules, view, 0)
		game.dispose()
	for knockout: bool in [false, true]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1aC_004" if knockout else "CSM1cC_109", "damage": 0, "energy": [fire, fire, fire] if knockout else [fire]},
				"bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_086", "damage": 70 if knockout else 0, "energy": [], "tool": band, "extra_tools": [goggles]},
				"bench": [{"uid": "CSM1DC_001", "damage": 0, "energy": []}], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var target := game.gsm.game_state.players[1].active_pokemon
		target.attached_tools.append(CardInstance.create(records[band], 1))
		target.attached_tools.append(CardInstance.create(records[goggles], 1))
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot attacks a Pokémon with two Tools")
		var view := native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(view.board[1].discard == (["CSM1aC_086", band, goggles] if knockout else [band, goggles]), "both Tools leave the field on removal or knockout")
		if not knockout: check(view.board[1].active.damage == 10, "Tool removal happens before Metal Goggles can reduce the damage")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_DOUBLE_TOOL_REMOVAL_PASS cases=5")

func check_double_tool_cleanup(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var band := "CSM1DC_269"
	var goggles := "CSM1aC_135"
	var switch_item := "CSM1DC_257"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for keep in [0, 1]:
		var initial := {"acting_side": 1, "first_side": 0, "turn": 6, "players": [
			{"active": {"uid": "CSM1aC_086", "damage": 0, "energy": [], "tool": band, "extra_tools": [goggles]},
				"bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [{"uid": "CSM1cC_026", "damage": 0, "energy": []}],
				"hand": [switch_item], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		state.players[0].active_pokemon.attached_tools.append(CardInstance.create(records[band], 0))
		state.players[0].active_pokemon.attached_tools.append(CardInstance.create(records[goggles], 0))
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("trainer", 1, find_hand(state.players[1], switch_item), state.players[1].bench[0]), "Godot brings Freezing Gaze into the active spot")
		var view := native_act(native, 1, {"kind": "switch", "item": switch_item, "bench": 0})
		check(view.phase.kind == "tool_limit_cleanup" and view.actor == 0 and game.interaction != null, "Genesect's owner chooses a Tool when its Ability is disabled")
		check(view.tool_limit.tools == [band, goggles] and not game.interaction.can_cancel(), "both Tools remain visible during the mandatory choice")
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var restored: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(restored, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the Tool-limit choice survives a checkpoint")
		check(game.act("effect_choice", 0, game.interaction.token, null, [keep]), "Godot keeps the chosen Tool")
		view = native_act(native, 0, {"kind": "keep_tool", "index": keep})
		check(normalized(native_act(restored, 0, {"kind": "keep_tool", "index": keep})) == normalized(view), "restored Tool cleanup resolves identically")
		check(view.board[0].active.tool == ([band, goggles][keep]) and view.board[0].discard == [[goggles, band][keep]], "the other physical Tool goes to the discard pile")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_DOUBLE_TOOL_CLEANUP_PASS cases=2")

func check_double_tools(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var metal := "CSM1DC_MET"
	var band := "CSM1DC_269"
	var genesect := "CSM1aC_086"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
		{"active": {"uid": genesect, "damage": 0, "energy": [metal, metal, metal]}, "bench": [], "hand": [band, band, band],
			"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		{"active": {"uid": "CSM1aC_004", "damage": 0, "energy": []}, "bench": [], "hand": [],
			"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
	]}
	var game := reference_dealt(initial, records)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	for n in 2:
		var own := game.gsm.game_state.players[0]
		check(game.act("declare_tool", 0, find_hand(own, band)), "Godot declares a Tool on Genesect GX")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot attaches a Tool to Genesect GX")
		view = native_act(native, 0, {"kind": "attach_tool", "uid": band, "target": {"kind": "active"}})
	check(not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "attach_tool" and action.uid == band), "Genesect cannot attach a third Tool")
	check(game.act("declare_attack", 0, 0), "Godot attacks with two Choice Bands")
	view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
	check(view.board[1].active.damage == 190, "both Choice Bands add thirty damage against a GX")
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_DOUBLE_TOOLS_PASS")

func check_legacy_victory_star(rules: Dictionary) -> void:
	var light := "CSM1DC_LIG"
	var fire := "CSM1DC_FIR"
	var pika := "CSM1DC_078"
	var victini := "CSM1aC_022"
	var own_deck := {pika: 4, victini: 4, light: 52}
	var enemy_deck := {"CSM1DC_028": 4, fire: 56}
	for reroll: bool in [false, true]:
		var found := false
		for seed_value in 256:
			var game := Match.new(spec, false, own_deck, {"deck": own_deck, "opponent": enemy_deck, "seed": seed_value, "actions": []})
			var state := game.gsm.game_state
			var chooser: int = game.gsm.get_pending_decision_snapshot().owner_player_index
			check(game.act("first", chooser, chooser == 0), "Godot chooses the Victory Star fixture's first player")
			var pending := game.gsm.get_pending_decision_snapshot()
			if pending.get("kind") == "mulligan_extra_draw": check(game.act("bonus", int(pending.owner_player_index), 0), "Godot declines the mulligan bonus")
			var own := state.players[0]
			if find_hand(own, pika) == null or find_hand(own, victini) == null or find_hand(own, light) == null:
				game.dispose(); continue
			check(game.act("lead", 0, find_hand(own, pika)) and game.act("reserve", 0, find_hand(own, victini)), "Godot places Pikachu and Victini")
			var enemy_basic: CardInstance
			for card: CardInstance in state.players[1].hand:
				if card.is_basic_pokemon(): enemy_basic = card; break
			check(game.act("lead", 1, enemy_basic) and game.act("ready", 1), "Godot starts the Victory Star fixture")
			check(game.act("attach", 0, find_hand(own, light), own.active_pokemon), "Godot attaches Pikachu's Energy")
			check(game.act("end", 0) and game.act("end", 1), "Godot reaches Pikachu's attack turn")
			check(game.act("declare_attack", 0, 0), "Godot records a Victory Star coin group")
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var import_log := func() -> Dictionary:
				return command(native, {"kind": "restore_legacy", "rules": rules,
					"save": {"seed": seed_value, "deck": own_deck, "opponent": enemy_deck, "actions": game.journal}})
			var view: Dictionary = import_log.call()
			check(view.phase.kind == "victory_choice" and normalized(view.victory_coins) == normalized(game.interaction.victory_results), "legacy import restores the revealed coin group")
			check(game.act("effect_choice", 0, game.interaction.token, null, [1 if reroll else 0]), "Godot records the Victory Star choice")
			view = import_log.call()
			if reroll:
				check(view.phase.kind == "victory_result" and normalized(view.victory_coins) == normalized(game.interaction.victory_results), "legacy import restores the rerolled group")
				check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot records reroll confirmation")
				view = import_log.call()
			check(view.random_events == game.gsm.random_event_port.event_cursor(), "legacy Victory Star restores the random stream")
			compare_position(game, rules, view, 0)
			found = true
			game.dispose()
			break
		check(found, "a deterministic seed exercises the Victory Star legacy journal")
	print("RUST_LEGACY_VICTORY_STAR_PASS cases=2")

func check_jirachi_off_turn(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
		{"active": {"uid": "CSM1DC_028", "damage": 60, "energy": [], "conditions": {"poisoned": true}},
			"bench": [{"uid": "CSM1DC_001", "damage": 0, "energy": []}], "hand": [],
			"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
			"deck": [fire, fire], "prizes": ["CSM1aC_078", fire, fire], "discard": []},
	]}
	var game := reference_dealt(initial, records)
	game.gsm.game_state.players[0].active_pokemon.set_status("poisoned", true)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	check(game.act("end", 0), "poison knocks out the current player's Pokémon between turns")
	view = native_act(native, 0, {"kind": "end"})
	check(game.act("prize", 1, 0), "the other player takes Jirachi from a facedown prize")
	view = native_act(native, 1, {"kind": "take_prize", "slot": 0})
	check(game.interaction == null, "Wish Upon a Star cannot trigger during the opponent's turn")
	check(game.gsm.game_state.players[1].hand.any(func(card: CardInstance) -> bool: return card.card_data.get_uid() == "CSM1aC_078"), "Jirachi goes to the opponent's hand when its timing is ineligible")
	check(view.phase.kind != "jirachi_prize", "Rust does not offer an off-turn Prize Ability")
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_JIRACHI_OFF_TURN_PASS")

func check_jirachi_prize_and_dream(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var jirachi := "CSM1aC_078"
	var basic := "CSM1DC_028"
	var backup := "CSM1DC_001"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["accept", "decline", "full", "last"]:
		var bench: Array = []
		if mode == "full":
			for n in 5: bench.append({"uid": backup, "damage": 0, "energy": []})
		var initial := {"seed": 0, "acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": basic, "damage": 0, "energy": [fire]}, "bench": bench, "hand": [],
				"deck": [fire, fire, fire], "prizes": [jirachi] if mode == "last" else [jirachi, fire, fire], "discard": []},
			{"active": {"uid": basic, "damage": 60, "energy": []},
				"bench": [{"uid": backup, "damage": 0, "energy": []}], "hand": [],
				"deck": [fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot knocks out the opposing Pokémon")
		var view := native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(game.act("prize", 0, 0), "Godot takes facedown Jirachi as a prize")
		view = native_act(native, 0, {"kind": "take_prize", "slot": 0})
		if mode != "full":
			check(view.phase.kind == "jirachi_prize" and game.interaction != null and game.interaction.current_step().id == "b_jirachi_use", "Wish Upon a Star interrupts the prize continuation")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var restored: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(restored, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the Jirachi prize decision survives replay")
			var use_ability := mode != "decline"
			check(game.act("effect_choice", 0, game.interaction.token, null, [0 if use_ability else 1]), "Godot resolves the Jirachi decision")
			view = native_act(native, 0, {"kind": "choose_jirachi_prize", "use_ability": use_ability})
			check(normalized(native_act(restored, 0, {"kind": "choose_jirachi_prize", "use_ability": use_ability})) == normalized(view), "restored Jirachi choice matches")
			check(view.board[0].bench.size() == (1 if use_ability else 0), "only an accepted Jirachi joins the Bench")
			if mode == "accept":
				check(view.phase.kind == "take_prize" and view.phase.remaining == 1, "accepting Jirachi awards one extra prize")
				check(game.act("prize", 0, 1), "Godot takes the extra prize")
				view = native_act(native, 0, {"kind": "take_prize", "slot": 1})
		else:
			check(game.interaction == null and view.board[0].bench.size() == 5, "a full Bench leaves Jirachi in hand")
		compare_position(game, rules, view, 0)
		game.dispose()
	var face_up_initial := {"seed": 0, "acting_side": 0, "first_side": 0, "turn": 5, "players": [
		{"active": {"uid": "CSM1DC_179", "damage": 0, "energy": ["CSM1DC_MET", fire, fire, fire]},
			"bench": [], "hand": [], "deck": [fire, fire, fire], "prizes": [jirachi, fire, fire], "discard": []},
		{"active": {"uid": basic, "damage": 0, "energy": []}, "bench": [{"uid": backup, "damage": 0, "energy": []}],
			"hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
	]}
	var revealed_game := reference_dealt(face_up_initial, records)
	var revealed_native: RefCounted = ClassDB.instantiate("PtcgBattle")
	command(revealed_native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": face_up_initial}})
	check(revealed_game.act("declare_attack", 0, 2), "Celesteela reveals its prizes while knocking out the opponent")
	var revealed_view := native_act(revealed_native, 0, {"kind": "attack", "index": 2, "target": {"kind": "active"}})
	check(revealed_game.act("prize", 0, 0), "Godot takes face-up Jirachi")
	revealed_view = native_act(revealed_native, 0, {"kind": "take_prize", "slot": 0})
	check(revealed_game.interaction == null and revealed_view.phase.kind != "jirachi_prize", "a revealed prize cannot activate Wish Upon a Star")
	compare_position(revealed_game, rules, revealed_view, 0)
	revealed_game.dispose()
	for mode: String in ["stay", "retreat", "evolve", "shield"]:
		var defender := "CSM1bC_113" if mode == "shield" else basic
		var initial := {"seed": 0, "acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": jirachi, "damage": 0, "energy": [fire, fire, fire]}, "bench": [], "hand": [],
				"deck": [fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
			{"active": {"uid": defender, "damage": 0, "energy": [fire]},
				"bench": [{"uid": backup, "damage": 0, "energy": []}], "hand": ["CSM1DC_029"] if mode == "evolve" else [],
				"deck": [fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot uses Doom Dream")
		var view := native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(view.board[1].active.damage == 10, "Doom Dream first deals ten damage")
		compare_position(game, rules, view, 0)
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var restored: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(restored, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Doom Dream survives a checkpoint")
		if mode == "retreat":
			check(game.act("retreat", 1, 0, game.gsm.game_state.players[1].bench[0], [0]), "the target retreats to remove Doom Dream")
			view = native_act(native, 1, {"kind": "retreat", "bench": 0, "energy": [0]})
		elif mode == "evolve":
			var own := game.gsm.game_state.players[1]
			check(game.act("evolve", 1, find_hand(own, "CSM1DC_029"), own.active_pokemon), "the target evolves to remove Doom Dream")
			view = native_act(native, 1, {"kind": "evolve", "uid": "CSM1DC_029", "target": {"kind": "active"}})
		check(game.act("end", 1), "the opponent completes its turn")
		view = native_act(native, 1, {"kind": "end"})
		if mode == "stay":
			check(view.phase.kind == "take_prize" and view.board[1].discard.has(basic), "Doom Dream knocks out the unchanged target at the end of the opponent's turn")
		else:
			check(view.phase.kind == "main" and not view.board[1].discard.has(defender), "switching, evolution or effect protection prevents Doom Dream")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_JIRACHI_PRIZE_AND_DREAM_PASS cases=9")

func check_victory_star(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var light := "CSM1DC_LIG"
	var victim := "CSM1aC_004"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for attacker: String in ["CSM1DC_078", "CSM1DC_082"]:
		for seed_value in [0, 1, 2, 3, 4, 5]:
			for reroll: bool in [false, true]:
				var initial := {"seed": seed_value, "acting_side": 0, "first_side": 0, "turn": 5, "players": [
					{"active": {"uid": attacker, "damage": 0, "energy": [light, light]},
						"bench": [{"uid": "CSM1aC_022", "damage": 0, "energy": []}, {"uid": "CSM1aC_022", "damage": 0, "energy": []}],
						"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
					{"active": {"uid": victim, "damage": 0, "energy": []}, "bench": [], "hand": [],
						"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
				]}
				var game := reference_dealt(initial, records)
				var native: RefCounted = ClassDB.instantiate("PtcgBattle")
				var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
				check(game.act("declare_attack", 0, 0), "Godot declares a coin attack with two Victory Star sources")
				view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
				check(view.phase.kind == "victory_choice" and game.interaction.current_step().id == "a_victory_choice", "both expose the non-cancellable reroll decision")
				check(not game.interaction.can_cancel() and normalized(view.victory_coins) == normalized(game.interaction.victory_results), "both expose the same initial coin group")
				check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "initial coins consume the same random stream")
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var restored: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(restored, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the revealed coin group survives checkpoint replay")
				check(game.act("effect_choice", 0, game.interaction.token, null, [1 if reroll else 0]), "Godot accepts the Victory Star choice")
				view = native_act(native, 0, {"kind": "choose_victory_star", "reroll": reroll})
				var restored_view := native_act(restored, 0, {"kind": "choose_victory_star", "reroll": reroll})
				check(normalized(restored_view) == normalized(view), "restored reroll choice remains deterministic")
				if reroll:
					check(view.phase.kind == "victory_result" and game.interaction.current_step().id == "a_victory_result", "reroll results require confirmation")
					check(normalized(view.victory_coins) == normalized(game.interaction.victory_results), "rerolled coins agree")
					check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot confirms rerolled coins")
					view = native_act(native, 0, {"kind": "confirm_victory_star"})
					check(normalized(native_act(restored, 0, {"kind": "confirm_victory_star"})) == normalized(view), "reroll confirmation restores deterministically")
				check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "using the chosen coins does not roll again")
				compare_position(game, rules, view, 0)
				game.dispose()
	print("RUST_VICTORY_STAR_PASS cases=24")

func check_trainer_immunity(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var double := "CSM1DC_324"
	var basic := "CSM1DC_028"
	var fairy := "CSM1DC_198"
	var buzz := "CSM1cC_088"
	var guzma := "CSM1DC_281"
	var rope := "CSM1DC_260"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["immune_active", "immune_bench", "buzz_supporter", "buzz_item"]:
		var enemy_active: String = "CSM1DC_094" if mode == "immune_active" else fairy if mode.begins_with("buzz") else basic
		var enemy_bench := [{"uid": "CSM1aC_029" if mode == "immune_bench" else basic, "damage": 0, "energy": []}]
		if mode.begins_with("buzz"): enemy_bench.append({"uid": buzz, "damage": 0, "energy": []})
		var item: String = rope if mode == "buzz_item" else guzma
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": basic, "damage": 0, "energy": []}, "bench": [{"uid": "CSM1DC_001", "damage": 0, "energy": []}],
				"hand": [item], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": enemy_active, "damage": 0, "energy": []}, "bench": enemy_bench, "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot declares the switching Trainer")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": item, "target": null})
		var chooser := 1 if mode == "buzz_item" else 0
		check(game.act("effect_choice", chooser, game.interaction.token, null, [0]), "the player chooses the opposing replacement")
		view = native_act(native, chooser, {"kind": "choose_switch_bench", "bench": 0})
		if mode != "buzz_item":
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses its own replacement")
			view = native_act(native, 0, {"kind": "choose_switch_bench", "bench": 0})
		check(view.board[1].active.uid == (basic if mode == "buzz_item" else enemy_active), "Trainer protection blocks the affected switch while Items bypass Mysterious Buzz")
		if mode != "buzz_item": check(view.board[0].active.uid == "CSM1DC_001", "Guzma still switches its user's Pokémon")
		compare_position(game, rules, view, 0); game.dispose()
	for mode: String in ["immune_item", "buzz_item", "buzz_supporter"]:
		var item := "CSM1aC_139" if mode == "buzz_supporter" else "CSM1aC_122"
		var shield := mode == "immune_item"
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": basic, "damage": 0, "energy": []}, "bench": [], "hand": [item],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_094" if shield else fairy, "damage": 0, "energy": [double]},
				"bench": [] if shield else [{"uid": buzz, "damage": 0, "energy": []}], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var legal: bool = mode == "buzz_item"
		check(game.can_train(0, find_hand(own, item)) == legal
			and view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "play_trainer" and action.uid == item) == legal, "protected attachments are excluded from the Trainer's choices")
		if legal:
			check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot declares Enhanced Hammer")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": item, "target": null})
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses the special Energy")
			view = native_act(native, 0, {"kind": "select_attachment", "index": 0})
			view = native_act(native, 0, {"kind": "confirm_attachments"})
			check(view.board[1].active.energy.is_empty(), "Mysterious Buzz does not prevent an Item from removing Energy")
		compare_position(game, rules, view, 0); game.dispose()
	var cyrus := "CSM1cC_136"
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
		{"active": {"uid": "CSM1cC_035", "damage": 0, "energy": [water]}, "bench": [], "hand": [cyrus],
			"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		{"active": {"uid": basic, "damage": 0, "energy": []}, "bench": [
			{"uid": "CSM1DC_094", "damage": 0, "energy": []}, {"uid": fairy, "damage": 0, "energy": []},
			{"uid": buzz, "damage": 0, "energy": []}, {"uid": basic, "damage": 0, "energy": []}],
			"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
	]}
	var game := reference_dealt(initial, records)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], cyrus)), "Godot declares Cyrus")
	view = native_act(native, 0, {"kind": "play_trainer", "uid": cyrus, "target": null})
	check(game.act("effect_choice", 1, game.interaction.token, null, [2, 3]), "the opponent chooses two Pokémon to keep")
	view = native_act(native, 1, {"kind": "keep_cyrus_bench", "indices": [2, 3]})
	check(view.board[1].bench.size() == 4, "Cyrus also leaves unchosen protected Pokémon on the Bench")
	compare_position(game, rules, view, 0); game.dispose()
	print("RUST_TRAINER_IMMUNITY_PASS cases=8")

func check_hydreigon(rules: Dictionary) -> void:
	var hydreigon := "CSM1bC_096"
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var dark := "CSM1DC_DAR"
	var basic := "CSM1DC_028"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["keep", "discard_source", "cancel", "insufficient", "attack", "decline", "no_enemy_energy", "attack_cancel"]:
		var attack: bool = mode in ["attack", "decline", "no_enemy_energy", "attack_cancel"]
		var bench := []
		if not attack:
			bench.append({"uid": hydreigon, "damage": 0, "energy": []})
			for _i in (2 if mode == "insufficient" else 4): bench.append({"uid": basic, "damage": 0, "energy": [fire]})
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": hydreigon if attack else basic, "damage": 0, "energy": [dark, dark, fire] if attack else []},
				"bench": bench, "hand": [], "deck": [fire, fire], "prizes": [fire, fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": [] if mode == "no_enemy_energy" else [fire, water]},
				"bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if mode == "insufficient":
			check(not game.gsm.effect_processor.can_use_ability(own.bench[0], game.gsm.game_state, 0)
				and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability"), "Culling requires more than three Benched Pokémon")
		elif not attack:
			check(game.act("declare_ability", 0, 0, own.bench[0]), "Godot declares Culling")
			view = native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "bench", "index": 0}, "index": 0})
			check(view.phase.kind == "culling_bench" and game.interaction.current_step().id == "a_culling_keep", "both engines choose three Pokémon to keep")
			if mode == "cancel":
				check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels Culling")
				view = native_act(native, 0, {"kind": "cancel_culling"})
			else:
				var choices := [4, 2, 0] if mode == "keep" else [3, 2, 1]
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Culling's pending choice survives checkpoint replay")
				check(game.act("effect_choice", 0, game.interaction.token, null, choices), "Godot keeps the chosen Pokémon")
				view = native_act(resumed, 0, {"kind": "keep_culling_bench", "indices": choices})
				check(view.board[0].bench.size() == 3 and view.board[1].prizes_remaining == 3, "Culling discards every other stack without awarding prizes")
		else:
			check(game.act("declare_attack", 0, 0), "Godot declares Dark Destruction")
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			check(view.phase.kind == "dual_energy_own" and game.interaction.current_step().id == "a_sacrifice_own", "both engines offer an optional own Energy discard")
			if mode == "attack_cancel":
				check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels the attack before choosing Energy")
				view = native_act(native, 0, {"kind": "cancel_attack"})
			elif mode == "decline":
				check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot declines the Energy discard")
				view = native_act(native, 0, {"kind": "decline_dual_energy"})
			else:
				check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot chooses an own Energy")
				view = native_act(native, 0, {"kind": "choose_dual_energy", "index": 1})
				if mode == "attack":
					check(view.phase.kind == "dual_energy_opponent" and game.interaction.current_step().id == "a_sacrifice_opponent", "the opposing Energy choice follows payment")
					check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses an opposing Energy")
					view = native_act(native, 0, {"kind": "choose_dual_energy", "index": 0})
			if mode != "attack_cancel": check(view.board[1].active.damage == 120 and view.actor == 1, "Dark Destruction resolves damage and ends the turn")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_HYDREIGON_PASS cases=8")

func check_energy_bomb(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var lightning := "CSM1DC_LIG"
	var prism := "CSM1aC_150"
	var basic := "CSM1DC_028"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := []
	for uid: String in ["CSM1bC_050", "CSM1bC_165", "CSM1bC_186"]: cases.append({"uid": uid, "mode": "accelerate"})
	for mode: String in ["active", "cancel", "whiff", "empty"]: cases.append({"uid": "CSM1bC_050", "mode": mode})
	for test: Dictionary in cases:
		var is_active: bool = test.mode == "active"
		var empty: bool = test.mode == "empty"
		var source := {"uid": test.uid, "damage": 0, "energy": [] if empty else [water, prism]}
		var bench := [{"uid": basic, "damage": 0, "energy": []}, {"uid": "CSM1aC_090", "damage": 0, "energy": []}]
		if not is_active: bench.push_front(source)
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": source if is_active else {"uid": basic, "damage": 0, "energy": []}, "bench": bench, "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire, fire], "discard": [] if empty else [fire, "CSM1DC_247", lightning]},
			{"active": {"uid": basic, "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var source_slot: PokemonSlot = own.active_pokemon if is_active else own.bench[0]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var source_action := {"kind": "active"} if is_active else {"kind": "bench", "index": 0}
		check(game.act("declare_ability", 0, 0, source_slot), "Godot declares Energy Bomb")
		view = native_act(native, 0, {"kind": "activate_ability", "source": source_action, "index": 0})
		if not empty:
			check(view.phase.kind == "energy_bomb_select" and game.interaction.current_step().id == "a_zone_cards", "both engines offer discarded and source-attached Energy")
			if test.mode == "cancel":
				check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels Energy Bomb")
				view = native_act(native, 0, {"kind": "cancel_bomb"})
				check(view.phase.kind == "main" and view.board[0].bench[0].energy == [water, prism], "cancelling leaves the source and Energy in play")
				compare_position(game, rules, view, 0); game.dispose(); continue
			var choices: Array = [] if test.mode == "whiff" else [2, 0, 3]
			check(game.act("effect_choice", 0, game.interaction.token, null, choices), "Godot selects Energy in physical order")
			for index: int in choices: view = native_act(native, 0, {"kind": "select_bomb_energy", "index": index})
			view = native_act(native, 0, {"kind": "confirm_bomb_energy"})
			if not choices.is_empty():
				check(view.phase.kind == "energy_bomb_target" and game.interaction.current_step().id == "a_zone_assign", "Energy may only be assigned to non-GX Pokémon")
				var pairs: Array = [[0, 0], [1, 0], [2, 0]] if is_active else [[0, 1], [1, 0], [2, 1]]
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "pending Energy Bomb assignments survive checkpoint replay")
				native = resumed
				check(game.act("effect_choice", 0, game.interaction.token, null, pairs), "Godot assigns the selected Energy")
				for pair: Array in pairs:
					var target := {"kind": "bench", "index": 0} if is_active else {"kind": "active"} if int(pair[1]) == 0 else {"kind": "bench", "index": 1}
					view = native_act(native, 0, {"kind": "assign_bomb_energy", "target": target})
		check(view.phase.kind == "take_prize" and view.actor == 1, "Energy Bomb knocks out its GX source")
		if not empty: check(view.board[0].lost == [prism], "discarded Prism Star Energy enters the lost zone")
		if test.mode == "accelerate":
			check(view.board[0].active.energy == [fire] and view.board[0].bench[0].energy == [water], "Energy Bomb attaches selected Energy without retrieving the banished Prism Star")
		check(game.act("prize", 1, 0), "the opponent takes the first GX prize")
		view = native_act(native, 1, {"kind": "take_prize", "slot": 0})
		check(game.act("prize", 1, 1), "the opponent takes the second GX prize")
		view = native_act(native, 1, {"kind": "take_prize", "slot": 1})
		if is_active:
			check(game.act("promote", 0, 0, own.bench[0]), "Godot promotes a replacement")
			view = native_act(native, 0, {"kind": "promote", "bench": 0})
		check(view.phase.kind == "main" and view.actor == 0 and view.turn == 5, "play returns to the same turn after Energy Bomb")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ENERGY_BOMB_PASS cases=7")

func check_magic_counter_transfer(rules: Dictionary) -> void:
	var lele := "CSM1DC_198"
	var fire := "CSM1DC_FIR"
	var fairy := "CSM1DC_FAI"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["distribute", "same", "cancel", "whiff", "no_damage", "knockout"]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": lele, "damage": 0, "energy": [fairy, double]}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_090", "damage": 0 if mode == "no_damage" else 30, "energy": []},
				"bench": [{"uid": "CSM1DC_028", "damage": 0 if mode == "no_damage" else 20, "energy": []},
					{"uid": "CSM1DC_001", "damage": 60 if mode == "knockout" else 0, "energy": []}],
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 1), "Godot declares Magical Swap")
		view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		if mode == "no_damage":
			check(game.interaction == null and view.phase.kind == "main" and view.actor == 1, "Magical Swap needs no choice without counters")
		elif mode == "cancel":
			check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels counter removal")
			view = native_act(native, 0, {"kind": "cancel_attack"})
			check(view.phase.kind == "main" and view.actor == 0, "cancelling leaves the attack unused")
		else:
			check(view.phase.kind == "magic_counter_remove" and game.interaction.current_step().id == "a_counter_remove", "both engines choose counters to remove")
			var removals: Array = [] if mode == "whiff" else [[0, 1]] if mode in ["same", "knockout"] else [[0, 2], [1, 1]]
			check(game.act("effect_choice", 0, game.interaction.token, null, removals), "Godot selects the counters to remove")
			for pair: Array in removals:
				for _i in int(pair[1]):
					view = native_act(native, 0, {"kind": "select_magic_counter", "target": {"kind": "active"} if int(pair[0]) == 0 else {"kind": "bench", "index": 0}})
			view = native_act(native, 0, {"kind": "confirm_magic_counters"})
			if not removals.is_empty():
				check(view.phase.kind == "magic_counter_place" and game.interaction.current_step().id == "a_counter_place", "removed counters must all be placed")
				var placements: Array = [[0, 1]] if mode == "same" else [[2, 1]] if mode == "knockout" else [[2, 2], [0, 1]]
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "selected removal counters survive checkpoint replay")
				native = resumed
				check(game.act("effect_choice", 0, game.interaction.token, null, placements), "Godot places the removed counters")
				for pair: Array in placements:
					for _i in int(pair[1]):
						view = native_act(native, 0, {"kind": "select_magic_counter", "target": {"kind": "active"} if int(pair[0]) == 0 else {"kind": "bench", "index": int(pair[0]) - 1}})
				view = native_act(native, 0, {"kind": "confirm_magic_counters"})
				if mode == "distribute":
					check(view.board[1].active.damage == 20 and view.board[1].bench[0].damage == 10 and view.board[1].bench[1].damage == 20, "Magical Swap moves exactly the chosen counters")
				if mode == "same": check(view.board[1].active.damage == 30, "a counter may be returned to its source")
				if mode == "knockout": check(view.phase.kind == "take_prize" and view.board[1].bench.size() == 1, "counter placement can knock out a benched Pokémon")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_MAGIC_COUNTER_TRANSFER_PASS cases=6")

func check_harmonics(rules: Dictionary) -> void:
	var primarina := "CSM1DC_076"
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var warp := "CSM1bC_151"
	var rainbow := "CSM1aC_151"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["attach", "decline", "no_energy", "warp", "knockout"]:
		var first: String = warp if mode == "warp" else rainbow if mode == "knockout" else fire
		var hand: Array = [first] if mode in ["no_energy", "knockout"] else [first, water]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_028", "damage": 60 if mode == "knockout" else 0, "energy": []},
				"bench": [{"uid": primarina, "damage": 0, "energy": []}, {"uid": "CSM1DC_001", "damage": 0, "energy": []}],
				"hand": hand, "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("attach", 0, find_hand(own, first), own.active_pokemon), "Godot attaches the first Energy")
		view = native_act(native, 0, {"kind": "attach", "uid": first, "target": {"kind": "active"}})
		if mode == "knockout":
			check(view.phase.kind == "take_prize" and not view.has("harmony_target") and not game.gsm.game_state.shared_turn_flags.has("b_harmony"), "Harmonics does not offer a second attachment to a knocked-out Pokémon")
			game.dispose(); continue
		if mode == "warp":
			check(view.phase.kind == "warp_energy_choice" and game.interaction.current_step().id == "a_warp_target", "Warp Energy switches before Harmonics")
			check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot switches the original active to the bench")
			view = native_act(native, 0, {"kind": "choose_warp_bench", "bench": 1})
		check(view.phase.kind == "harmony_choice" and game.interaction.current_step().id == "b_harmony_energy", "both engines offer Harmonics after the first attachment")
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the pending Harmonics choice survives checkpoint replay")
		var use_energy := mode in ["attach", "warp"]
		check(game.act("effect_choice", 0, game.interaction.token, null, [0] if use_energy else []), "Godot resolves the optional second attachment")
		view = native_act(resumed, 0, {"kind": "choose_harmony_energy", "index": 0 if use_energy else null})
		if mode == "warp":
			check(view.board[0].active.uid == "CSM1DC_001" and view.board[0].bench[1].energy == [warp, water], "Harmonics follows the same Pokémon when Warp Energy moves it")
		else:
			check(view.board[0].active.energy == ([fire, water] if use_energy else [fire]), "the optional Energy attaches only to the original target")
		check(not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "attach"), "Harmonics does not grant another normal attachment")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_HARMONICS_PASS cases=5")

func check_roadblock(rules: Dictionary) -> void:
	var sudowoodo := "CSM1cC_037"
	var fire := "CSM1DC_FIR"
	var basic := "CSM1DC_028"
	var dark := "CSM1DC_DAR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["enter", "attack", "blocked"]:
		var blocked := mode == "blocked"
		var own_bench := []
		var enemy_bench := []
		for _i in (4 if blocked else 0): own_bench.append({"uid": basic, "damage": 0, "energy": []})
		for _i in (0 if blocked else 5): enemy_bench.append({"uid": basic, "damage": 0, "energy": []})
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_056" if mode == "attack" else basic, "damage": 0, "energy": [dark] if mode == "attack" else []},
				"bench": own_bench, "hand": [basic] if blocked else [sudowoodo] if mode == "enter" else [],
				"deck": [sudowoodo, fire] if mode == "attack" else [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": sudowoodo if blocked else basic, "damage": 0, "energy": []}, "bench": enemy_bench,
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if blocked:
			check(not game.can_bench(0, find_hand(own, basic)) and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "bench"), "Roadblock prevents a fifth opposing Bench Pokémon")
			compare_position(game, rules, view, 0); game.dispose(); continue
		if mode == "enter":
			check(game.act("bench", 0, find_hand(own, sudowoodo)), "Godot places Sudowoodo on the bench")
			view = native_act(native, 0, {"kind": "bench", "uid": sudowoodo})
		else:
			check(game.act("declare_attack", 0, 0), "Godot searches for a Basic Pokémon")
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects Sudowoodo from the deck")
			view = native_act(native, 0, {"kind": "select_zone", "index": 0})
			view = native_act(native, 0, {"kind": "confirm_zone"})
		check(view.phase.kind == "bench_limit_cleanup" and view.actor == 1 and game.interaction != null
			and game.interaction.chooser() == 1, "the opponent chooses which excess Bench Pokémon to discard")
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the pending Bench cleanup survives checkpoint replay")
		check(game.act("effect_choice", 1, game.interaction.token, null, [2]), "Godot discards the chosen opposing Bench Pokémon")
		view = native_act(resumed, 1, {"kind": "discard_bench_for_limit", "bench": 2})
		check(view.board[1].bench.size() == 4 and view.board[1].discard == [basic] and view.board[0].prizes_remaining == 2, "Roadblock discards the chosen Pokémon without a prize")
		if mode == "attack": check(view.actor == 1 and view.turn == 6, "the search attack ends after Bench cleanup")
		else: check(view.actor == 0 and view.turn == 5, "normal play resumes after Bench cleanup")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ROADBLOCK_PASS cases=3")

func check_extra_turn_attack(rules: Dictionary) -> void:
	var dialga := "CSM1aC_081"
	var fire := "CSM1DC_FIR"
	var metal := "CSM1DC_MET"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["normal", "poison", "knockout", "empty_deck"]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": dialga, "damage": 0, "energy": [metal, metal, metal, double],
				"conditions": {"poisoned": true} if mode == "poison" else {}}, "bench": [], "hand": [],
				"deck": [] if mode == "empty_deck" else [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028" if mode == "knockout" else "CSM1aC_090", "damage": 0, "energy": []},
				"bench": [{"uid": "CSM1DC_001", "damage": 0, "energy": []}] if mode == "knockout" else [],
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		if mode == "poison": game.gsm.game_state.players[0].active_pokemon.set_status("poisoned", true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 2), "Godot declares Timeless GX")
		view = native_act(native, 0, {"kind": "attack", "index": 2, "target": {"kind": "active"}})
		if mode == "knockout":
			check(view.phase.kind == "take_prize", "a knockout resolves its prize before the extra turn")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the pending extra turn survives checkpoint replay")
			native = resumed
			check(game.act("prize", 0, 0), "Godot takes the knockout prize")
			view = native_act(native, 0, {"kind": "take_prize", "slot": 0})
			check(game.act("promote", 1, 0, game.gsm.game_state.players[1].bench[0]), "Godot promotes the replacement")
			view = native_act(native, 1, {"kind": "promote", "bench": 0})
		if mode == "empty_deck":
			check(view.phase.kind == "won" and view.phase.side == 1, "the extra-turn player loses when their draw deck is empty")
		else:
			check(view.phase.kind == "main" and view.actor == 0 and view.turn == 6 and view.gx_used[0], "the attacker draws and starts one extra turn with GX already used")
			if mode == "poison": check(view.board[0].active.damage == 10, "poison resolves before the extra turn begins")
		compare_position(game, rules, view, 0)
		if mode == "normal":
			check(game.act("end", 0), "Godot ends the extra turn")
			view = native_act(native, 0, {"kind": "end"})
			check(view.actor == 1 and view.turn == 7, "play returns to the opponent after exactly one extra turn")
			compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_EXTRA_TURN_ATTACK_PASS cases=4")

func check_voltage_start(rules: Dictionary) -> void:
	var manectric := "CSM1bC_058"
	var basic := "CSM1DC_028"
	var fire := "CSM1DC_FIR"
	for first in [0, 1]:
		for position: String in ["active", "bench"]:
			var decks := [[manectric, basic], [manectric, basic]]
			for deck: Array in decks:
				while deck.size() < 60: deck.append(fire)
			var initial := {"first_side": first, "ordered_decks": decks}
			var game := reference_opening(initial)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			for side in 2:
				var own := game.gsm.game_state.players[side]
				var is_second: bool = side != first
				var offered: bool = view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "lead" and action.uid == manectric)
				check(offered == is_second and game.gsm.can_setup_card(side, find_hand(own, manectric)) == is_second, "Voltage Start is offered only to the second player")
				var lead: String = manectric if is_second and position == "active" else basic
				check(game.act("lead", side, find_hand(own, lead)), "Godot places the chosen setup Pokémon")
				view = native_act(native, side, {"kind": "lead", "uid": lead})
				if is_second and position == "bench":
					check(game.act("reserve", side, find_hand(own, manectric)), "Godot places Manectric on the bench during setup")
					view = native_act(native, side, {"kind": "bench", "uid": manectric})
				if side == 1: check(game.act("ready", side), "Godot starts the battle")
				view = native_act(native, side, {"kind": "ready"})
				compare_position(game, rules, view, 1 if side == 0 else 0)
			check(view.board[1 - first].active.uid == (manectric if position == "active" else basic), "Manectric occupies the chosen setup spot")
			if position == "bench": check(view.board[1 - first].bench[0].uid == manectric, "Manectric remains a Stage 1 on the bench")
			game.dispose()
	print("RUST_VOLTAGE_START_PASS cases=4")

func check_early_and_field_evolution(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var charmander := "CSM1DC_028"
	var charmeleon := "CSM1DC_029"
	var bulbasaur := "CSM1DC_001"
	var ivysaur := "CSM1DC_002"
	var charizard := "CSM1aC_004"
	var meganium := "CSM1bC_009"
	var leafeon := "CSM1bC_025"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["early", "cancel", "no_match", "field", "whiff"]:
		var field_attack: bool = mode in ["field", "whiff"]
		var active := {"uid": leafeon if field_attack else charmander, "damage": 20, "energy": [grass]}
		var bench := [{"uid": charmander, "damage": 0, "energy": [fire]}, {"uid": bulbasaur, "damage": 10, "energy": []}] if field_attack else [{"uid": meganium, "damage": 0, "energy": []}]
		var deck := [fire, charmeleon, ivysaur, fire] if field_attack else [fire, fire]
		var hand := [] if field_attack else [ivysaur] if mode == "no_match" else [charizard, ivysaur]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": active, "bench": bench, "hand": hand, "deck": deck, "prizes": [fire, fire], "discard": []},
			{"active": {"uid": charmander, "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if mode == "no_match":
			check(not game.gsm.effect_processor.can_use_ability(own.bench[0], game.gsm.game_state, 0)
				and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability"), "Early Herb needs a compatible Stage 2 in hand")
			compare_position(game, rules, view, 0); game.dispose(); continue
		if field_attack:
			check(game.act("declare_attack", 0, 1), "Godot declares Grand Bloom GX")
			view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		else:
			check(game.act("declare_ability", 0, 0, own.bench[0]), "Godot declares Early Herb")
			view = native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "bench", "index": 0}, "index": 0})
		check(view.phase.kind == "zone_select" and game.interaction.current_step().id == "b_evolutions", "both engines select compatible evolution cards")
		if mode == "cancel":
			check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels Early Herb before selection")
			view = native_act(native, 0, {"kind": "cancel_zone"})
			compare_position(game, rules, view, 0); game.dispose(); continue
		var choices := [] if mode == "whiff" else [1, 0] if field_attack else [0]
		var eligible: Array = game.interaction.current_step().items.map(func(card: CardInstance) -> int: return (own.deck if field_attack else own.hand).find(card))
		check(normalized(view.zone.eligible) == normalized(eligible), "the same compatible evolution cards are offered")
		check(game.act("effect_choice", 0, game.interaction.token, null, choices), "Godot selects the evolution cards")
		for index: int in choices: view = native_act(native, 0, {"kind": "select_zone", "index": eligible[index]})
		view = native_act(native, 0, {"kind": "confirm_zone"})
		if not choices.is_empty():
			check(view.phase.kind == "zone_target" and game.interaction.current_step().id == "b_evolve_assign", "both engines assign each card to a matching Basic")
			var pairs := [[0, 2], [1, 1]] if field_attack else [[0, 0]]
			check(game.act("effect_choice", 0, game.interaction.token, null, pairs), "Godot assigns each evolution")
			if field_attack:
				check(view.legal_actions.size() == 1 and int(view.legal_actions[0].target.index) == 1, "Ivysaur can only evolve the matching benched Bulbasaur")
				view = native_act(native, 0, {"kind": "assign_zone", "target": {"kind": "bench", "index": 1}})
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "partial evolution assignments survive checkpoint replay")
				view = native_act(resumed, 0, {"kind": "assign_zone", "target": {"kind": "bench", "index": 0}})
				check(view.board[0].bench[0].uid == charmeleon and view.board[0].bench[0].energy == [fire]
					and view.board[0].bench[1].uid == ivysaur and view.board[0].bench[1].damage == 10, "Grand Bloom evolves both Basics while preserving attachments and damage")
			else:
				view = native_act(native, 0, {"kind": "assign_zone", "target": {"kind": "active"}})
				check(view.board[0].active.uid == charizard and view.board[0].active.underneath == [charmander]
					and view.board[0].active.energy == [grass], "Early Herb evolves directly to the matching Stage 2")
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "evolution search consumes the same shuffle")
		game.dispose()
	print("RUST_EARLY_AND_FIELD_EVOLUTION_PASS cases=5")

func check_skiploom_replacement(rules: Dictionary) -> void:
	var skiploom := "CSM1bC_011"
	var hoppip := "CSM1bC_010"
	var jumpluff := "CSM1bC_012"
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var tool := "CSM1DC_269"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["active", "bench", "whiff", "empty"]:
		var member := {"uid": skiploom, "underneath": [hoppip], "damage": 40, "energy": [grass], "tool": tool}
		var is_active := mode == "active"
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": member if is_active else {"uid": "CSM1DC_028", "damage": 0, "energy": []},
				"bench": [] if is_active else [member], "hand": [],
				"deck": [] if mode == "empty" else [fire, fire] if mode == "whiff" else [fire, jumpluff, fire],
				"prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var source_slot: PokemonSlot = own.active_pokemon if is_active else own.bench[0]
		source_slot.pokemon_stack.push_front(CardInstance.create(records[hoppip], 0))
		source_slot.attached_tool = CardInstance.create(records[tool], 0)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var source := {"kind": "active"} if is_active else {"kind": "bench", "index": 0}
		var offered: bool = view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability" and action.source.kind == source.kind)
		if mode == "empty":
			check(not offered and not game.gsm.effect_processor.can_use_ability(source_slot, game.gsm.game_state, 0), "Sky Meadow requires a nonempty deck")
		else:
			check(offered and game.act("declare_ability", 0, 0, source_slot), "Godot declares Sky Meadow")
			view = native_act(native, 0, {"kind": "activate_ability", "source": source, "index": 0})
			check(view.phase.kind == "zone_select" and game.interaction.current_step().id == "b_evolutions", "both engines search for Jumpluff")
			var choices := [] if mode == "whiff" else [0]
			check(game.act("effect_choice", 0, game.interaction.token, null, choices), "Godot resolves the Jumpluff search")
			if not choices.is_empty(): view = native_act(native, 0, {"kind": "select_zone", "index": 1})
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the Jumpluff search survives a checkpoint")
			view = native_act(resumed, 0, {"kind": "confirm_zone"})
			if mode != "whiff":
				var replacement: Dictionary = view.board[0].active if is_active else view.board[0].bench[0]
				check(replacement.uid == jumpluff and replacement.damage == 0 and replacement.energy.is_empty() and not replacement.has("tool"), "Jumpluff replaces the old Pokémon as a fresh slot")
				check(view.board[0].lost == [hoppip, skiploom, grass, tool], "the whole stack, Energy and tool enter the lost zone in order")
			else:
				check(view.board[0].bench[0].uid == skiploom and not view.board[0].has("lost"), "an empty search leaves the Pokémon in play")
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Sky Meadow preserves the shuffle sequence")
		game.dispose()
	print("RUST_SKIPLOOM_REPLACEMENT_PASS cases=4")

func check_hoopa_distributed_damage(rules: Dictionary) -> void:
	var hoopa := "CSM1bC_098"
	var fire := "CSM1DC_FIR"
	var dark := "CSM1DC_DAR"
	var active_gx := "CSM1aC_090"
	var bench_gx := "CSM1cC_064"
	var helmet := "CSM1DC_270"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["grouped", "repeated", "single", "cancel", "empty"]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": hoopa, "damage": 0, "energy": [dark, dark, dark]}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028" if mode == "empty" else active_gx, "damage": 0, "energy": [], "tool": null if mode == "empty" else helmet},
				"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}] if mode == "empty" else [
					{"uid": bench_gx, "damage": 0, "energy": []}, {"uid": "CSM1DC_028", "damage": 0, "energy": []}],
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		if mode != "empty": game.gsm.game_state.players[1].active_pokemon.attached_tool = CardInstance.create(records[helmet], 1)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 2), "Godot declares Devil's Hand GX")
		view = native_act(native, 0, {"kind": "attack", "index": 2, "target": {"kind": "active"}})
		if mode == "empty":
			check(game.interaction == null and view.phase.kind == "main" and view.actor == 1, "the GX attack finishes when there are no eligible targets")
		elif mode == "cancel":
			check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels the damage distribution")
			view = native_act(native, 0, {"kind": "cancel_attack"})
			check(view.phase.kind == "main" and view.board[1].active.damage == 0, "cancelling leaves both fields unchanged")
		else:
			check(view.phase.kind == "damage_targets" and view.damage_targets.required == 6 and view.damage_targets.targets.size() == 2
				and game.interaction.current_step().id == "b_hoopa_hits", "both engines require six hits and exclude regular Pokémon")
			var pairs: Array = [[0, 6]] if mode == "single" else [[0, 1], [0, 1], [1, 4]] if mode == "repeated" else [[0, 2], [1, 4]]
			check(game.act("effect_choice", 0, game.interaction.token, null, pairs), "Godot assigns all six hits")
			var count_active := 6 if mode == "single" else 2
			for _i in count_active: view = native_act(native, 0, {"kind": "select_damage_target", "target": {"kind": "active"}})
			if mode != "single":
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "a partial hit distribution survives checkpoint replay")
				native = resumed
				for _i in 4: view = native_act(native, 0, {"kind": "select_damage_target", "target": {"kind": "bench", "index": 0}})
			view = native_act(native, 0, {"kind": "confirm_damage_targets"})
			check(view.board[1].active.damage == (150 if mode == "single" else 30), "the helmet reduces the total damage on its wearer once")
			check(game.gsm.game_state.players[1].active_pokemon.damage_counters == (150 if mode == "single" else 30), "Godot applies the helmet once to the target's total assigned damage")
			check(view.board[1].bench[0].damage == (0 if mode == "single" else 120) and view.board[1].bench[1].damage == 0, "only selected GX Pokémon take their allocated damage")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_HOOPA_DISTRIBUTED_DAMAGE_PASS cases=5")

func check_cheek_energy_attack(rules: Dictionary) -> void:
	var pachirisu := "CSM1bC_059"
	var togedemaru := "CSM1bC_068"
	var fire := "CSM1DC_FIR"
	var lightning := "CSM1DC_LIG"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["two", "one", "whiff", "no_target"]:
		var bench := [{"uid": "CSM1DC_028", "damage": 0, "energy": []}]
		if mode != "no_target":
			bench = [{"uid": togedemaru, "damage": 0, "energy": []}, {"uid": pachirisu, "damage": 0, "energy": []},
				{"uid": "CSM1DC_028", "damage": 0, "energy": []}]
		var deck := [fire, lightning, double] if mode == "one" else [fire, lightning, double, lightning]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": pachirisu, "damage": 0, "energy": [lightning]}, "bench": bench, "hand": [],
				"deck": deck, "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot declares Nuzzle Generator")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		if mode == "no_target":
			check(game.interaction == null and view.phase.kind == "main", "Nuzzle Generator skips choices without eligible benched Pokémon")
		else:
			var step: Dictionary = game.interaction.current_step()
			var eligible: Array = step.items.map(func(card: CardInstance) -> int: return own.deck.find(card))
			check(normalized(view.zone.eligible) == normalized(eligible) and int(view.zone.max) == (1 if mode == "one" else 2), "the search is limited by matching Energy and eligible bench targets")
			var choices := [] if mode == "whiff" else [0] if mode == "one" else [1, 0]
			check(game.act("effect_choice", 0, game.interaction.token, null, choices), "Godot selects the deck Energy")
			for index: int in choices: view = native_act(native, 0, {"kind": "select_zone", "index": eligible[index]})
			view = native_act(native, 0, {"kind": "confirm_zone"})
			if not choices.is_empty():
				step = game.interaction.current_step()
				check(step.id == "a_zone_assign" and step.target_items.size() == 2, "only Pokémon with Nuzzle can receive Energy")
				var pairs := [[0, 1]] if mode == "one" else [[0, 1], [1, 0]]
				check(game.act("effect_choice", 0, game.interaction.token, null, pairs), "Godot assigns each Energy to a different Pokémon")
				view = native_act(native, 0, {"kind": "assign_zone", "target": {"kind": "bench", "index": 1}})
				if mode == "two":
					check(not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "assign_zone" and int(action.target.index) == 1), "a target cannot receive two Energy")
					var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
					var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
					check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the partial Energy assignment survives checkpoint replay")
					view = native_act(resumed, 0, {"kind": "assign_zone", "target": {"kind": "bench", "index": 0}})
				check(view.board[0].bench[1].energy == [lightning] and view.board[0].bench[2].energy.is_empty(), "only the selected eligible target receives Energy")
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "the Energy search consumes the same shuffle")
		game.dispose()
	print("RUST_CHEEK_ENERGY_ATTACK_PASS cases=4")

func check_opponent_discard_bench_ability(rules: Dictionary) -> void:
	var uid := "CSM1aC_040"
	var parent: String = rules.pokemon[uid].evolves_from[0]
	var fire := "CSM1DC_FIR"
	var basic := "CSM1DC_001"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["normal", "own_full", "opponent_full", "no_basic", "decline"]:
		var own_bench := [{"uid": parent, "damage": 0, "energy": []}]
		var enemy_bench := []
		if mode == "own_full":
			for _i in 4: own_bench.append({"uid": "CSM1DC_028", "damage": 0, "energy": []})
		if mode == "opponent_full":
			for _i in 5: enemy_bench.append({"uid": "CSM1DC_028", "damage": 0, "energy": []})
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": own_bench,
				"hand": [uid], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": enemy_bench,
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": [fire] if mode == "no_basic" else [fire, basic]},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("evolve", 0, find_hand(own, uid), own.bench[0]), "Godot evolves Banette")
		view = native_act(native, 0, {"kind": "evolve", "uid": uid, "target": {"kind": "bench", "index": 0}})
		if mode in ["opponent_full", "no_basic"]:
			check(game.interaction == null and view.phase.kind == "main", "Red Eyes requires an available opposing bench and a Basic in the opposing discard")
		elif mode == "decline":
			check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot declines Red Eyes")
			view = native_act(native, 0, {"kind": "choose_bench_ability", "use_ability": false})
		else:
			check(view.phase.kind == "bench_ability_choice" and game.interaction.current_step().id == "a_trigger_use", "both engines offer Red Eyes on evolution")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot accepts Red Eyes")
			view = native_act(native, 0, {"kind": "choose_bench_ability", "use_ability": true})
			check(view.phase.kind == "zone_select" and normalized(view.zone.eligible) == normalized([1]), "only the opposing Basic can be chosen")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the opposing discard choice survives a checkpoint")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot places the Basic on the opposing bench")
			view = native_act(resumed, 0, {"kind": "select_zone", "index": 1})
			view = native_act(resumed, 0, {"kind": "confirm_zone"})
			check(view.board[1].bench[0].uid == basic and view.board[1].discard == [fire], "Red Eyes moves the opposing Basic to its own bench")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_OPPONENT_DISCARD_BENCH_PASS cases=5")

func check_promote_energy_ability(rules: Dictionary) -> void:
	var xerneas := "CSM1cC_085"
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var fairy := "CSM1DC_FAI"
	var double := "CSM1DC_324"
	var item := "CSM1DC_257"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["retreat", "switch", "decline", "empty"]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": [fire]},
				"bench": [{"uid": xerneas, "damage": 0, "energy": [fairy]},
					{"uid": "CSM1DC_001", "damage": 0, "energy": [] if mode == "empty" else [water, double]}],
				"hand": [item] if mode == "switch" else [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if mode == "switch":
			check(game.act("trainer", 0, find_hand(own, item), own.bench[0]), "Godot switches Xerneas into the active spot")
			view = native_act(native, 0, {"kind": "switch", "item": item, "bench": 0})
		else:
			check(game.act("retreat", 0, 0, own.bench[0], [0]), "Godot retreats into Xerneas")
			view = native_act(native, 0, {"kind": "retreat", "bench": 0, "energy": [0]})
		if mode == "empty":
			check(game.interaction == null and view.phase.kind == "main", "Xerneas has no trigger when there is no Energy to move")
		elif mode == "decline":
			check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot declines Life Path")
			view = native_act(native, 0, {"kind": "choose_bench_ability", "use_ability": false})
		else:
			check(view.phase.kind == "bench_ability_choice" and game.interaction.current_step().id == "a_trigger_use", "both engines offer Life Path after switching in")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot accepts Life Path")
			view = native_act(native, 0, {"kind": "choose_bench_ability", "use_ability": true})
			check(view.phase.kind == "transfer_select" and not game.interaction.can_cancel(), "accepted Life Path selects attached Energy")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Life Path's pending transfer survives a checkpoint")
			check(game.act("effect_choice", 0, game.interaction.token, null, [1, 0]), "Godot selects Energy in order")
			view = native_act(resumed, 0, {"kind": "select_transfer_energy", "index": 1})
			view = native_act(resumed, 0, {"kind": "select_transfer_energy", "index": 0})
			view = native_act(resumed, 0, {"kind": "confirm_transfer_energy"})
			check(view.board[0].active.energy == [fairy, double, water] and view.board[0].bench[0].energy.is_empty(), "Life Path transfers the selected physical Energy onto Xerneas")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_PROMOTE_ENERGY_ABILITY_PASS cases=4")

func check_energy_transfers(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var lightning := "CSM1DC_LIG"
	var double := "CSM1DC_324"
	var koko := "CSM1bC_070"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for selected: Array in [[2, 0], [], [-1], [-2]]:
		var players := [
			{"active": {"uid": "CSM1DC_209", "damage": 50, "energy": [lightning, double, lightning] if selected != [-2] else [fire, double]},
				"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": [lightning] if selected != [-2] else []}],
				"hand": [koko], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_077", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("bench", 0, find_hand(state.players[0], koko)), "Godot benches Tapu Koko GX")
		view = native_act(native, 0, {"kind": "bench", "uid": koko})
		if selected == [-2]:
			check(game.interaction == null and view.phase.kind == "main", "no Lightning Energy means no entry ability trigger")
		else:
			check(game.act("effect_choice", 0, game.interaction.token, null, [1 if selected == [-1] else 0]), "Godot chooses whether to use Aero Trail")
			view = native_act(native, 0, {"kind": "choose_bench_ability", "use_ability": selected != [-1]})
			if selected != [-1]:
				check(view.phase.kind == "transfer_select" and view.transfer.entries.size() == 3 and not game.interaction.can_cancel(), "entry Energy transfer offers only matching attached cards and cannot cancel after acceptance")
				check(game.act("effect_choice", 0, game.interaction.token, null, selected), "Godot chooses the Energy cards to transfer")
				for index: int in selected: view = native_act(native, 0, {"kind": "select_transfer_energy", "index": index})
				view = native_act(native, 0, {"kind": "confirm_transfer_energy"})
		if selected == [2, 0]:
			check(view.board[0].active.uid == koko and view.board[0].active.energy == [lightning, lightning], "Aero Trail moves selected cards and switches its source to the active spot")
			check(view.board[0].bench[1].uid == "CSM1DC_209" and view.board[0].bench[1].damage == 50 and view.board[0].bench[1].energy == [double, lightning], "Energy transfer preserves the remaining order and does not heal as a hand attachment")
		else:
			check(view.board[0].active.uid == "CSM1DC_209" and view.board[0].bench[1].energy.is_empty(), "declining or moving no Energy keeps Tapu Koko on the bench")
		compare_position(game, rules, view, 0)
		game.dispose()
	for uid: String in ["CSM1DC_204", "CSM1cC_035"]:
		var wishiwashi := uid == "CSM1cC_035"
		var energy := [water, water, water, double] if wishiwashi else [fire, water, double]
		var selected := [3, 0, 2, 1] if wishiwashi else [2]
		var destinations := [0, 1, 0, 1] if wishiwashi else [1]
		var players := [
			{"active": {"uid": uid, "damage": 0, "energy": energy},
				"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": [fire]}, {"uid": "CSM1DC_001", "damage": 0, "energy": []}],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_077", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var attack_index := 2 if wishiwashi else 1
		check(game.act("declare_attack", 0, attack_index), "Godot declares the attack that transfers Energy after damage")
		view = native_act(native, 0, {"kind": "attack", "index": attack_index, "target": {"kind": "active"}})
		if not wishiwashi:
			check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels the Energy transfer before choosing")
			view = native_act(native, 0, {"kind": "cancel_transfer"})
			compare_position(game, rules, view, 0)
			check(game.act("declare_attack", 0, attack_index), "Godot reopens the transfer attack")
			view = native_act(native, 0, {"kind": "attack", "index": attack_index, "target": {"kind": "active"}})
		check(game.act("effect_choice", 0, game.interaction.token, null, selected), "Godot selects the ordered attached Energy")
		for index: int in selected: view = native_act(native, 0, {"kind": "select_transfer_energy", "index": index})
		view = native_act(native, 0, {"kind": "confirm_transfer_energy"})
		check(game.interaction.current_step().id == "a_move_assign" and view.phase.kind == "transfer_target", "both engines await Energy assignments without paying or dealing damage")
		check(view.board[0].active.energy == energy and view.board[1].active.damage == 0, "selection leaves the board unchanged until all assignments are complete")
		var pairs := []
		for index in destinations.size(): pairs.append([index, destinations[index]])
		check(game.act("effect_choice", 0, game.interaction.token, null, pairs), "Godot assigns the Energy to bench targets")
		for index in destinations.size():
			if index == destinations.size() - 1:
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "a partial Energy assignment survives checkpoint replay")
				native = resumed
			view = native_act(native, 0, {"kind": "assign_transfer_energy", "target": {"kind": "bench", "index": destinations[index]}})
		check(view.board[1].active.damage == (220 if wishiwashi else 80), "transferring Energy after damage does not invalidate the paid attack cost")
		check(view.board[0].active.energy == ([] if wishiwashi else [fire, water]), "only selected physical Energy leaves the attacker")
		check(view.board[0].bench[0].energy == ([fire, double, water] if wishiwashi else [fire]) and view.board[0].bench[1].energy == ([water, water] if wishiwashi else [double]), "destinations preserve the selected append order")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ENERGY_TRANSFERS_PASS cases=6")

func check_attack_gusts(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var fighting := "CSM1DC_FIG"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"uid": "CSM1DC_053", "energy": [], "chooser": 1, "damage": 0},
		{"uid": "CSM1DC_132", "energy": [fighting, double], "chooser": 1, "damage": 60},
		{"uid": "CSM1DC_132", "energy": [fighting, double], "chooser": 1, "damage": 60, "knockout": true},
		{"uid": "CSM1DC_181", "index": 1, "energy": [double], "chooser": 0, "damage": 0, "cancel": true},
		{"uid": "CSM1DC_053", "energy": [], "chooser": 1, "damage": 0, "empty": true},
		{"uid": "CSM1DC_132", "energy": [fighting, double], "chooser": 1, "damage": 60, "confused": true},
	]
	for test: Dictionary in cases:
		var active := {"uid": test.uid, "damage": 0, "energy": test.energy}
		if test.get("confused", false): active["conditions"] = {"movement": "confused"}
		var players := [
			{"active": active, "bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_012", "damage": 170 if test.get("knockout", false) else 0, "energy": [], "conditions": {"movement": "asleep"}},
				"bench": [] if test.get("empty", false) else [{"uid": "CSM1DC_028", "damage": 0, "energy": []}],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		state.players[1].active_pokemon.set_status("asleep", true)
		if test.get("confused", false): state.players[0].active_pokemon.set_status("confused", true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var index: int = test.get("index", 0)
		var action := {"kind": "attack", "index": index, "target": {"kind": "active"}}
		check(game.act("declare_attack", 0, index), "Godot declares the attack switching the opposing active Pokémon")
		view = native_act(native, 0, action)
		if test.get("empty", false):
			check(game.interaction == null and view.phase.kind == "main" and view.actor == 1, "an empty opposing bench needs no switch choice")
			compare_position(game, rules, view, 0)
			game.dispose()
			continue
		check(view.phase.kind == "trainer_field_switch" and view.actor == test.chooser and game.interaction.chooser() == test.chooser, "attack switching uses the correct chooser before damage")
		check(view.board[1].active.damage == (170 if test.get("knockout", false) else 0), "declaring the attack does not deal damage before its choice")
		if test.get("confused", false): check(not game.interaction.can_cancel() and not view.legal_actions.any(func(candidate: Dictionary) -> bool: return candidate.kind == "cancel_trainer"), "a successful confusion check commits the switch attack")
		if test.get("cancel", false):
			check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels the uncommitted gust attack")
			view = native_act(native, 0, {"kind": "cancel_trainer"})
			compare_position(game, rules, view, 0)
			check(game.act("declare_attack", 0, index), "Godot declares the gust again")
			view = native_act(native, 0, action)
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "a pending opposing switch preserves the actor across replay")
		native = resumed
		check(game.act("effect_choice", test.chooser, game.interaction.token, null, [0]), "Godot selects the replacement Pokémon")
		view = native_act(native, test.chooser, {"kind": "choose_switch_bench", "bench": 0})
		check(view.board[1].active.uid == "CSM1DC_028" and view.board[1].active.damage == 0, "damage hits the old active before switching")
		if test.get("knockout", false):
			check(view.phase.kind == "take_prize" and view.phase.remaining == 2 and view.board[1].bench.is_empty(), "the switched-out GX still yields two knockout prizes")
		else:
			check(view.board[1].bench[0].damage == test.damage and not view.board[1].bench[0].has("conditions"), "the outgoing active retains damage and clears sleep before checkup")
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "attack switching preserves confusion and checkup coins")
		game.dispose()
	print("RUST_ATTACK_GUSTS_PASS cases=", cases.size())

func check_paid_energy_abilities(rules: Dictionary) -> void:
	var water := "CSM1DC_WAT"
	var lightning := "CSM1DC_LIG"
	var fire := "CSM1DC_FIR"
	var rainbow := "CSM1aC_151"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Dictionary in [
		{"uid": "CSM1cC_033", "mode": "pay", "hand": [fire, water, rainbow]},
		{"uid": "CSM1cC_033", "mode": "cancel", "hand": [fire, water]},
		{"uid": "CSM1cC_033", "mode": "wrong", "hand": [fire, rainbow]},
		{"uid": "CSM1cC_033", "mode": "no_bench", "hand": [water]},
		{"uid": "CSM1bC_054", "mode": "pay", "hand": [lightning, fire, lightning]},
		{"uid": "CSM1bC_054", "mode": "cancel", "hand": [lightning, lightning]},
		{"uid": "CSM1bC_054", "mode": "wrong", "hand": [lightning, fire, rainbow]},
	]:
		var is_switch: bool = test.uid == "CSM1cC_033"
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []},
				"bench": [{"uid": test.uid, "damage": 0, "energy": []}], "hand": test.hand,
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []},
				"bench": [] if test.mode == "no_bench" else [{"uid": "CSM1DC_001", "damage": 0, "energy": []}],
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var source := {"kind": "bench", "index": 0}
		var offered: bool = view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability" and action.source.kind == "bench" and int(action.source.index) == 0)
		if test.mode in ["wrong", "no_bench"]:
			check(not offered and not game.gsm.effect_processor.can_use_ability(game.gsm.game_state.players[0].bench[0], game.gsm.game_state, 0), "the ability requires enough correctly typed Energy and an available switch")
			game.dispose(); continue
		check(offered, "Rust offers the paid Energy ability: " + str([test, view.legal_actions]))
		check(game.act("declare_ability", 0, 0, game.gsm.game_state.players[0].bench[0]), "Godot declares the paid Energy ability: " + str(test))
		view = native_act(native, 0, {"kind": "activate_ability", "source": source, "index": 0})
		check(view.phase.kind == "zone_select" and game.interaction.current_step().id == "a_discard_cost", "both engines select the Energy cost")
		if test.mode == "cancel":
			check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels the unpaid ability")
			view = native_act(native, 0, {"kind": "cancel_zone"})
			check(view.phase.kind == "main" and view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability" and action.source.kind == "bench" and int(action.source.index) == 0), "cancelling preserves the ability")
			compare_position(game, rules, view, 0); game.dispose(); continue
		var choices := [0] if is_switch else [1, 0]
		check(game.act("effect_choice", 0, game.interaction.token, null, choices), "Godot selects Energy in physical order")
		if is_switch:
			view = native_act(native, 0, {"kind": "select_zone", "index": 1})
		else:
			view = native_act(native, 0, {"kind": "select_zone", "index": 2})
			view = native_act(native, 0, {"kind": "select_zone", "index": 0})
		view = native_act(native, 0, {"kind": "confirm_zone"})
		if is_switch:
			check(view.phase.kind == "trainer_field_switch" and view.actor == 1 and game.interaction.chooser() == 1, "the opponent chooses the replacement after the Water Energy selection")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the pending paid switch survives checkpoint replay")
			check(game.act("effect_choice", 1, game.interaction.token, null, [0]), "the opponent selects the benched Pokémon")
			view = native_act(resumed, 1, {"kind": "choose_switch_bench", "bench": 0})
			check(view.board[1].active.uid == "CSM1DC_001" and view.board[0].discard == [water], "the selected Water Energy is discarded and the opponent switches")
		else:
			check(view.board[0].lost == [lightning, lightning] and view.board[1].active.conditions.movement == "paralyzed", "two Lightning Energy are banished and the opponent is paralyzed")
		check(view.phase.kind == "main" and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability" and action.source.kind == "bench" and int(action.source.index) == 0), "the paid ability is used once this turn")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_PAID_ENERGY_ABILITIES_PASS cases=7")

func check_switch_abilities(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"uid": "CSM1DC_041", "chooser": 1, "cancel": true},
		{"uid": "CSM1aC_090", "chooser": 0, "own": true},
		{"uid": "CSM1DC_058", "chooser": 1, "active": true},
		{"uid": "CSM1DC_058", "chooser": 1, "offered": false},
		{"uid": "CSM1DC_143", "chooser": 0, "evolve": true},
		{"uid": "CSM1DC_041", "chooser": 1, "empty_enemy": true, "offered": false},
	]
	for test: Dictionary in cases:
		var is_active: bool = test.get("active", false)
		var parent: String = rules.pokemon[test.uid].evolves_from[0] if test.get("evolve", false) else test.uid
		var players := [
			{"active": {"uid": test.uid if is_active else "CSM1DC_028", "damage": 0, "energy": []},
				"bench": [{"uid": "CSM1DC_028" if is_active else parent, "damage": 0, "energy": []}],
				"hand": [test.uid] if test.get("evolve", false) else [], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1aC_012", "damage": 20, "energy": [], "conditions": {"movement": "asleep"}},
				"bench": [] if test.get("empty_enemy", false) else [{"uid": "CSM1DC_001", "damage": 0, "energy": []}],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		state.players[1].active_pokemon.set_status("asleep", true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var source := {"kind": "active"} if is_active else {"kind": "bench", "index": 0}
		if not test.get("offered", true):
			check(not game.gsm.effect_processor.can_use_ability(select_slot(state.players[0], source), state, 0), "switching ability requires the active source or an eligible bench")
			compare_position(game, rules, view, 0)
			game.dispose()
			continue
		if test.get("evolve", false):
			check(game.act("evolve", 0, find_hand(state.players[0], test.uid), state.players[0].bench[0]), "Godot evolves Lycanroc GX")
			view = native_act(native, 0, {"kind": "evolve", "uid": test.uid, "target": source})
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot accepts Bloodthirsty Eyes")
			view = native_act(native, 0, {"kind": "choose_bench_ability", "use_ability": true})
			check(not game.interaction.can_cancel() and not view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "cancel_trainer"), "an accepted evolution trigger cannot be cancelled")
		else:
			check(game.act("declare_ability", 0, 0, select_slot(state.players[0], source)), "Godot activates switching ability " + test.uid)
			view = native_act(native, 0, {"kind": "activate_ability", "index": 0, "source": source})
		check(view.phase.kind == "trainer_field_switch" and view.actor == test.chooser and game.interaction.chooser() == test.chooser, "the proper player chooses the replacement")
		if test.get("cancel", false):
			check(game.act("cancel_effect", test.chooser, game.interaction.token), "Godot cancels the uncommitted switching ability")
			view = native_act(native, test.chooser, {"kind": "cancel_trainer"})
			compare_position(game, rules, view, 0)
			check(game.act("declare_ability", 0, 0, select_slot(state.players[0], source)), "Godot reopens the unused switching ability")
			view = native_act(native, 0, {"kind": "activate_ability", "index": 0, "source": source})
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the switching ability preserves its chooser across replay")
		native = resumed
		check(game.act("effect_choice", test.chooser, game.interaction.token, null, [0]), "Godot chooses the benched replacement")
		view = native_act(native, test.chooser, {"kind": "choose_switch_bench", "bench": 0})
		check(view.phase.kind == "main" and view.actor == 0 and view.turn == 5, "ability switching returns to the same player's main phase")
		if test.get("own", false): check(view.board[0].active.uid == test.uid, "the switched-in source retains its used ability marker")
		else: check(view.board[1].active.uid == "CSM1DC_001" and not view.board[1].bench[0].has("conditions"), "the outgoing Pokémon loses special conditions")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_SWITCH_ABILITIES_PASS cases=", cases.size())

func check_additional_attack_conditions(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Dictionary in [
		{"uid": "CSM1DC_068", "energy": [fire], "turn": 2, "side": 1, "prizes": 2, "index": 0, "allowed": true},
		{"uid": "CSM1DC_068", "energy": [fire], "turn": 3, "side": 0, "prizes": 2, "index": 0, "allowed": false},
		{"uid": "CSM1DC_068", "energy": [fire], "turn": 4, "side": 1, "prizes": 2, "index": 0, "allowed": false},
		{"uid": "CSM1aC_106", "energy": ["CSM1DC_PSY", "CSM1DC_MET"], "turn": 5, "side": 0, "prizes": 3, "index": 1, "allowed": true},
		{"uid": "CSM1aC_106", "energy": ["CSM1DC_PSY", "CSM1DC_MET"], "turn": 5, "side": 0, "prizes": 4, "index": 1, "allowed": false},
	]:
		var prizes := []; prizes.resize(test.prizes); prizes.fill(fire)
		var players := []
		for side in 2:
			players.append({"active": {"uid": test.uid if side == test.side else "CSM1aC_012", "damage": 0, "energy": test.energy if side == test.side else []},
				"bench": [], "hand": [], "deck": [fire, fire], "prizes": prizes, "discard": []})
		var initial := {"acting_side": test.side, "first_side": 0, "turn": test.turn, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var offered: bool = view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "attack" and action.index == test.index)
		check(offered == test.allowed, "attack availability enforces the second-player opening and combined prize limit")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ADDITIONAL_ATTACK_CONDITIONS_PASS")

func check_simple_attack_rules(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var water := "CSM1DC_WAT"
	var fairy := "CSM1DC_FAI"
	var double := "CSM1DC_324"
	var item := "CSM1DC_247"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"uid": "CSM1DC_008", "energy": [grass], "damage": 60, "initial_damage": 100, "own_damage": 40},
		{"uid": "CSM1DC_077", "index": 2, "energy": [double], "damage": 0, "initial_damage": 100, "own_damage": 0, "team_heal": true},
		{"uid": "CSM1cC_096", "index": 2, "energy": [fairy, double], "damage": 110, "initial_damage": 100, "own_damage": 0, "team_heal": true},
		{"uid": "CSM1DC_037", "index": 1, "energy": [fire, fire, double], "damage": 150, "own_damage": 100, "mill": 3},
		{"uid": "CSM1bC_099", "energy": ["CSM1DC_DAR", "CSM1DC_DAR", "CSM1DC_DAR", "CSM1DC_DAR"], "damage": 160, "own_damage": 100, "mill": 3},
		{"uid": "CSM1bC_099", "energy": ["CSM1DC_DAR", "CSM1DC_DAR", "CSM1DC_DAR", "CSM1DC_DAR"], "damage": 160, "own_damage": 100, "mill": 0, "prizes": 3},
		{"uid": "CSM1bC_117", "index": 2, "energy": [fire], "damage": 0, "own_damage": 100, "hand": 5},
		{"uid": "CSM1bC_107", "energy": [fire], "damage": 0, "own_damage": 50},
		{"uid": "CSM1DC_033", "energy": [fire], "damage": 0, "own_damage": 30, "hand": 3},
		{"uid": "CSM1DC_086", "energy": [fire], "damage": 0, "own_damage": 40, "hand": 3},
		{"uid": "CSM1DC_191", "energy": [fairy], "damage": 10, "own_damage": 30, "coins": 1},
		{"uid": "CSM1bC_003", "energy": [grass, grass, double], "damage": 120, "own_damage": 100, "coins": 2},
		{"uid": "CSM1cC_057", "energy": ["CSM1DC_FIG"], "damage": 80, "initial_damage": 30, "own_damage": 60},
		{"uid": "CSM1cC_102", "energy": [double, fire], "damage": 80, "own_damage": 100, "coins": 1},
		{"uid": "CSM1cC_102", "index": 1, "energy": [double, double, fire], "damage": 0, "own_damage": 100},
		{"uid": "CSM1cC_102", "index": 1, "energy": [double, double, fire], "damage": 180, "own_damage": 100, "asleep": true, "coins": 1},
		{"uid": "CSM1cC_008", "index": 1, "energy": [water, double], "damage": 160, "own_damage": 100, "clear_defender": true},
		{"uid": "CSM1aC_053", "index": 1, "energy": [fire], "damage": 0, "own_damage": 50},
		{"uid": "CSM1bC_022", "energy": [grass], "damage": 0, "own_damage": 100},
	]
	for test: Dictionary in cases:
		var own_damage: int = test.get("initial_damage", test.own_damage)
		var active := {"uid": test.uid, "damage": own_damage, "energy": test.energy}
		if test.get("asleep", false): active["conditions"] = {"movement": "asleep"}
		var enemy_active := {"uid": "CSM1cC_054", "damage": 0, "energy": []}
		if test.get("clear_defender", false): enemy_active["conditions"] = {"movement": "paralyzed"}
		var prizes := []
		prizes.resize(test.get("prizes", 2)); prizes.fill(fire)
		var players := [
			{"active": active, "bench": [{"uid": "CSM1DC_028", "damage": 20, "energy": []}, {"uid": "CSM1DC_001", "damage": 30, "energy": []}],
				"hand": [fire, item], "deck": [fire, item, grass], "prizes": prizes, "discard": []},
			{"active": enemy_active, "bench": [{"uid": "CSM1aC_012", "damage": 0, "energy": []}], "hand": [fire, item],
				"deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		if test.get("asleep", false): state.players[0].active_pokemon.set_status("asleep", true)
		if test.get("clear_defender", false): state.players[1].active_pokemon.set_status("paralyzed", true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var index: int = test.get("index", 0)
		check(game.act("declare_attack", 0, index), "Godot declares simple attack rule " + test.uid)
		view = native_act(native, 0, {"kind": "attack", "index": index, "target": {"kind": "active"}})
		check(view.board[1].active.damage == test.damage and view.board[0].active.damage == test.own_damage,
			"independent damage and healing arithmetic for " + test.uid)
		if test.has("mill"): check(view.board[0].deck_count == 3 - test.mill and view.board[0].discard.size() == test.mill, "self milling respects the deck size and prize parity")
		if test.has("hand"): check(view.board[0].hand_count == test.hand, "hand effects draw the intended number")
		if test.has("coins"): check(int(view.random_events) == test.coins, "status outcomes and self sleep consume the intended coin count")
		if test.get("team_heal", false): check(view.board[0].bench[0].damage == 0 and view.board[0].bench[1].damage == 0, "team healing reaches each benched Pokémon")
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "simple attack effects preserve the random stream")
		game.dispose()
	print("RUST_SIMPLE_ATTACK_RULES_PASS cases=", cases.size())

func check_draw_abilities(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var item := "CSM1DC_247"
	var supporter := "CSM1DC_295"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"uid": "CSM1aC_118", "hand": [fire], "deck": [item, supporter, fire], "expected": 3},
		{"uid": "CSM1aC_118", "hand": [], "deck": [], "expected": 0},
		{"uid": "CSM1aC_118", "hand": [fire, fire, fire], "deck": [item], "offered": false, "expected": 3},
		{"uid": "CSM1cC_002", "hand": [], "deck": [item, supporter, fire], "expected": 1},
		{"uid": "CSM1cC_002", "hand": [], "deck": [], "offered": false, "expected": 0},
		{"uid": "CSM1bC_062", "hand": [fire, item], "deck": [fire, supporter, item], "expected": 3},
		{"uid": "CSM1cC_024", "hand": [fire, item], "deck": [fire, supporter, item], "expected": 4, "discard": 1},
	]
	for test: Dictionary in cases:
		var players := [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [{"uid": test.uid, "damage": 0, "energy": []}],
				"hand": test.hand, "deck": test.deck, "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1aC_012", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var expected: bool = test.get("offered", true)
		check(game.gsm.effect_processor.can_use_ability(state.players[0].bench[0], state, 0) == expected, "draw ability availability matches its hand and deck preconditions")
		if expected:
			var action := {"kind": "activate_ability", "index": 0, "source": {"kind": "bench", "index": 0}}
			check(game.act("declare_ability", 0, 0, state.players[0].bench[0]), "Godot declares the draw ability " + test.uid)
			view = native_act(native, 0, action)
			if test.has("discard"):
				check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels the unpaid discard cost")
				view = native_act(native, 0, {"kind": "cancel_zone"})
				compare_position(game, rules, view, 0)
				check(game.act("declare_ability", 0, 0, state.players[0].bench[0]), "Godot reopens the unused draw ability")
				view = native_act(native, 0, action)
				check(game.interaction.current_step().id == "discard_card", "the draw ability chooses one hand card before drawing")
				check(game.act("effect_choice", 0, game.interaction.token, null, [test.discard]), "Godot discards the chosen hand card")
				view = native_act(native, 0, {"kind": "select_zone", "index": test.discard})
				view = native_act(native, 0, {"kind": "confirm_zone"})
		check(view.board[0].hand_count == test.expected, "draw abilities draw the required count or stop at an empty deck")
		compare_position(game, rules, view, 0)
		game.dispose()
	for use_ability: bool in [false, true]:
		var marshadow := "CSM1aC_060"
		var players := [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [marshadow, fire, item],
				"deck": ["CSM1DC_GRA", supporter], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1aC_012", "damage": 0, "energy": []}, "bench": [], "hand": [item, supporter],
				"deck": [fire, fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("bench", 0, find_hand(game.gsm.game_state.players[0], marshadow)), "Godot benches Marshadow")
		view = native_act(native, 0, {"kind": "bench", "uid": marshadow})
		check(game.act("effect_choice", 0, game.interaction.token, null, [0 if use_ability else 1]), "Godot chooses whether to use Let Loose")
		view = native_act(native, 0, {"kind": "choose_bench_ability", "use_ability": use_ability})
		check(view.board[0].hand_count == (4 if use_ability else 2) and view.board[1].hand_count == (4 if use_ability else 2), "Let Loose shuffles both hands and draws four only when accepted")
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Let Loose shuffles the acting player's deck first")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_DRAW_ABILITIES_PASS cases=9")

func check_hand_trainers_and_abilities(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var double := "CSM1DC_324"
	var supporter := "CSM1DC_295"
	var item := "CSM1DC_247"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"uid": "CSM1DC_226", "selected": [0], "hand": [fire, item, supporter], "discard": []},
		{"uid": "CSM1DC_226", "selected": [2], "hand": [fire, item, supporter], "discard": [supporter]},
		{"uid": "CSM1DC_287", "selected": [1, 0], "hand": [fire, item, double, supporter], "discard": [double, fire]},
		{"uid": "CSM1DC_287", "selected": [], "hand": [item, supporter], "discard": []},
		{"uid": "CSM1DC_220", "selected": [], "hand": [fire, item, supporter], "discard": [], "ability": true},
	]
	for test: Dictionary in cases:
		var players := [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []},
				"bench": [{"uid": test.uid, "damage": 0, "energy": []}] if test.get("ability", false) else [],
				"hand": [] if test.get("ability", false) else [test.uid], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1aC_012", "damage": 0, "energy": []}, "bench": [], "hand": test.hand,
				"deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var state := game.gsm.game_state
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if test.get("ability", false):
			check(game.act("declare_ability", 0, 0, state.players[0].bench[0]), "Godot activates Search the Premises from the bench")
			view = native_act(native, 0, {"kind": "activate_ability", "index": 0, "source": {"kind": "bench", "index": 0}})
		else:
			check(game.act("declare_trainer", 0, find_hand(state.players[0], test.uid)), "Godot declares hand interference " + test.uid)
			view = native_act(native, 0, {"kind": "play_trainer", "uid": test.uid, "target": null})
		var eligible: Array = view.attack_hand.eligible
		check(game.act("effect_choice", 0, game.interaction.token, null, test.selected), "Godot chooses opponent hand cards")
		for index: int in test.selected: view = native_act(native, 0, {"kind": "select_attack_hand", "index": eligible[index]})
		view = native_act(native, 0, {"kind": "confirm_attack_hand"})
		check(view.phase.kind == "main" and view.board[1].discard == test.discard, "hand effects respect hidden Supporter guesses and visible Energy filters")
		if test.get("ability", false):
			check(not game.gsm.effect_processor.can_use_ability(state.players[0].bench[0], state, 0), "the inspection ability is used once per turn")
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "hand trainer or ability resolution survives checkpoint replay")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_HAND_TRAINERS_AND_ABILITIES_PASS")

func check_lost_and_unown(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var supporter := "CSM1DC_295"
	var item := "CSM1DC_247"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for condition: String in ["hand", "damage", "lost"]:
		for threshold: bool in [false, true]:
			var uid: String = {"hand": "CSM1aC_036", "damage": "CSM1aC_035", "lost": "CSM1aC_037"}[condition]
			var hand := []
			if condition == "hand": hand.resize(35 if threshold else 34); hand.fill(fire)
			var lost := []
			if condition == "lost":
				lost.resize(12 if threshold else 11); lost.fill(supporter); lost.append(item)
			var bench := []
			if condition == "damage":
				for damage: int in [200, 200, 200, 60 if threshold else 59]: bench.append({"uid": "CSM1aC_012", "damage": damage, "energy": []})
			var players := [
				{"active": {"uid": uid, "damage": 0, "energy": []}, "bench": bench, "hand": hand,
					"deck": [fire, fire], "prizes": [fire], "discard": []},
				{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
					"deck": [fire, fire], "prizes": [fire], "discard": [], "lost": lost},
			]
			var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
			var game := reference_dealt(initial, records)
			var state := game.gsm.game_state
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			var offered: bool = view.legal_actions.any(func(action: Dictionary) -> bool: return action.kind == "activate_ability" and action.source.kind == "active")
			check(offered == threshold and state.players[0].active_pokemon.get_card_data().name == "未知图腾", "Unown requires the exact " + condition + " threshold")
			check(game.gsm.effect_processor.can_use_ability(state.players[0].active_pokemon, state, 0) == threshold, "Godot agrees on the alternate victory threshold")
			if threshold:
				check(game.act("declare_ability", 0, 0, state.players[0].active_pokemon), "Godot uses Unown's victory ability")
				view = native_act(native, 0, {"kind": "activate_ability", "index": 0, "source": {"kind": "active"}})
				check(view.phase.kind == "won" and view.phase.side == 0 and view.phase.reason == "unown", "Unown wins without ending the turn or taking prizes")
			compare_position(game, rules, view, 0)
			game.dispose()
	var players := [
		{"active": {"uid": "CSM1aC_032", "damage": 0, "energy": ["CSM1DC_324"]}, "bench": [], "hand": [],
			"deck": [fire, fire], "prizes": [fire], "discard": [], "lost": ["CSM1DC_028", fire, "CSM1DC_001", "CSM1DC_028"]},
		{"active": {"uid": "CSM1aC_012", "damage": 0, "energy": []}, "bench": [], "hand": [],
			"deck": [fire, fire], "prizes": [fire], "discard": []},
	]
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
	var game := reference_dealt(initial, records)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	check(game.act("declare_attack", 0, 0), "Godot uses Lost March")
	view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
	check(view.board[1].active.damage == 60, "Lost March counts three lost Pokémon and excludes Energy")
	compare_position(game, rules, view, 0)
	game.dispose()
	players[0].active = {"uid": "CSM1DC_028", "damage": 0, "energy": []}
	players[0].hand = ["CSM1bC_127", item, supporter]
	players[0].lost = []
	game = reference_dealt(initial, records)
	native = ClassDB.instantiate("PtcgBattle")
	view = command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], "CSM1bC_127")), "Godot declares Lost Blender")
	view = native_act(native, 0, {"kind": "play_trainer", "uid": "CSM1bC_127", "target": null})
	check(game.act("effect_choice", 0, game.interaction.token, null, [1, 0]), "Godot sends two chosen cards to the Lost Zone")
	view = native_act(native, 0, {"kind": "select_zone", "index": 2})
	view = native_act(native, 0, {"kind": "select_zone", "index": 1})
	view = native_act(native, 0, {"kind": "confirm_zone"})
	check(view.board[0].lost == [supporter, item] and view.board[0].discard == ["CSM1bC_127"], "Lost Blender preserves choice order and discards only itself")
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_LOST_AND_UNOWN_PASS")

func check_moomoo_milk(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var milk := "CSM1bC_125"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var players := [
		{"active": {"uid": "CSM1aC_012", "damage": 100, "energy": []}, "bench": [], "hand": [milk],
			"deck": [fire, fire], "prizes": [fire], "discard": []},
		{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
			"deck": [fire, fire], "prizes": [fire], "discard": []},
	]
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
	var game := reference_dealt(initial, records)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	check(game.act("declare_trainer", 0, find_hand(game.gsm.game_state.players[0], milk)), "Godot declares Moomoo Milk")
	check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the healing target")
	view = native_act(native, 0, {"kind": "play_trainer", "uid": milk, "target": {"kind": "active"}})
	check(int(view.random_events) == 2, "Milk flips exactly two coins after choosing the target")
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_MOOMOO_MILK_PASS")

func check_attack_hands(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var item := "CSM1DC_247"
	var supporter := "CSM1DC_295"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"uid": "CSM1aC_050", "energy": ["CSM1DC_PSY"], "hand": [fire, item, supporter], "selected": [1], "damage": 0},
		{"uid": "CSM1aC_050", "energy": ["CSM1DC_PSY"], "hand": [], "damage": 0},
		{"uid": "CSM1DC_152", "index": 1, "energy": ["CSM1DC_DAR", "CSM1DC_324"], "hand": [fire, item, supporter], "selected": [2], "damage": 50},
		{"uid": "CSM1DC_217", "index": 1, "energy": ["CSM1DC_324"], "hand": [item, fire, supporter, item], "selected": [], "damage": 0},
		{"uid": "CSM1cC_011", "energy": ["CSM1DC_WAT"], "hand": [fire, item, supporter], "selected": [1], "damage": 0},
		{"uid": "CSM1bC_072", "index": 1, "energy": ["CSM1DC_LIG"], "hand": [fire, item, supporter], "selected": [2], "damage": 0},
		{"uid": "CSM1DC_021", "energy": ["CSM1DC_PSY", "CSM1DC_324"], "hand": [item, fire, supporter], "selected": [], "damage": 60},
		{"uid": "CSM1cC_113", "energy": ["CSM1DC_324"], "hand": ["CSM1DC_028", fire, supporter], "selected": [], "damage": 100},
	]
	for test: Dictionary in cases:
		var players := [
			{"active": {"uid": test.uid, "damage": 0, "energy": test.energy}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_012", "damage": 0, "energy": []}, "bench": [], "hand": test.hand,
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var attack_index: int = test.get("index", 0)
		check(game.act("declare_attack", 0, attack_index), "Godot declares the hand interaction attack " + test.uid)
		view = native_act(native, 0, {"kind": "attack", "index": attack_index, "target": {"kind": "active"}})
		if view.phase.kind == "attack_hand":
			check(game.interaction.current_step().id == "a_hand_cards", "both engines await the hand choice")
			check(game.act("effect_choice", 0, game.interaction.token, null, test.selected), "Godot selects opponent hand cards")
			for index: int in test.selected: view = native_act(native, 0, {"kind": "select_attack_hand", "index": index})
			view = native_act(native, 0, {"kind": "confirm_attack_hand"})
			if view.phase.kind == "attack_hand_reveal":
				check(game.interaction.current_step().id == "a_hand_reveal" and view.attack_hand.cards[1] == item and view.attack_hand.cards[0] == null,
					"only the selected hidden card becomes public before returning it to the deck")
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "a hand reveal survives a checkpoint")
				native = resumed
				check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot confirms the revealed hand card")
				view = native_act(native, 0, {"kind": "confirm_attack_hand"})
		check(view.board[1].active.damage == test.damage, "hand inspection preserves independently calculated damage")
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "hand-to-deck effects shuffle with the same random stream")
		game.dispose()
	print("RUST_ATTACK_HANDS_PASS cases=", cases.size())

func check_attack_costs(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var psychic := "CSM1DC_PSY"
	var double := "CSM1DC_324"
	var item := "CSM1DC_247"
	var supporter := "CSM1DC_295"
	var tool := "CSM1DC_269"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"uid": "CSM1aC_012", "energy": [fire, fire, double], "selected": [1, 0], "expected": 150},
		{"uid": "CSM1aC_012", "energy": [fire, fire, double], "selected": [], "expected": 50},
		{"uid": "CSM1bC_076", "energy": [], "hand": [fire, item, supporter], "selected": [2, 0], "expected": 80},
		{"uid": "CSM1bC_076", "energy": [], "selected": [], "expected": 0},
		{"uid": "CSM1cC_071", "energy": ["CSM1DC_FAI"], "hand": [fire, item, supporter], "selected": [1, 0], "expected": 40},
		{"uid": "CSM1aC_045", "energy": [psychic, double], "selected": [1, 0], "expected": 70},
		{"uid": "CSM1aC_051", "index": 1, "energy": [double], "selected": [1, 0], "expected": 90},
		{"uid": "CSM1aC_051", "index": 1, "energy": [double], "selected": [], "expected": 10, "cancel": true},
		{"uid": "CSM1bC_041", "index": 1, "energy": ["CSM1DC_GRA", "CSM1DC_GRA", double], "pay": true, "expected": 180},
		{"uid": "CSM1bC_041", "index": 1, "energy": ["CSM1DC_GRA", "CSM1DC_GRA", double], "pay": false, "expected": 120},
		{"uid": "CSM1aC_059", "energy": [psychic, psychic, double], "expected": 130},
		{"uid": "CSM1aC_059", "energy": [fire, fire, double], "expected": 10},
		{"uid": "CSM1bC_109", "energy": [double, fire], "hand": ["CSM1bC_125", item, "CSM1bC_125"], "selected": [1, 0], "expected": 120},
	]
	for test: Dictionary in cases:
		var bench := [{"uid": "CSM1DC_028", "damage": 0, "energy": [fire]}, {"uid": "CSM1DC_001", "damage": 0, "energy": []}]
		if test.uid == "CSM1aC_051":
			bench[0]["tool"] = tool
			bench[1]["tool"] = "CSM1aC_133"
		if test.uid == "CSM1aC_045": bench[0]["tool"] = tool
		var players := [
			{"active": {"uid": test.uid, "damage": 0, "energy": test.energy}, "bench": bench,
				"hand": test.get("hand", []), "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_012", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		for index in bench.size():
			if bench[index].has("tool"): own.bench[index].attached_tool = CardInstance.create(records[bench[index].tool], 0)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var attack_index: int = test.get("index", 0)
		check(game.act("declare_attack", 0, attack_index), "Godot declares variable cost attack " + test.uid)
		view = native_act(native, 0, {"kind": "attack", "index": attack_index, "target": {"kind": "active"}})
		if test.get("cancel", false):
			check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels the optional Tool cost")
			view = native_act(native, 0, {"kind": "cancel_attack"})
			compare_position(game, rules, view, 0)
			check(game.act("declare_attack", 0, attack_index), "Godot reopens a cancelled cost")
			view = native_act(native, 0, {"kind": "attack", "index": attack_index, "target": {"kind": "active"}})
		if view.phase.kind == "attack_cost":
			var step: Dictionary = game.interaction.current_step()
			if test.has("pay"):
				check(game.act("effect_choice", 0, game.interaction.token, null, [0 if test.pay else 1]), "Godot chooses all Energy or none")
				view = native_act(native, 0, {"kind": "choose_attack_cost", "pay": test.pay})
			else:
				check(step.items.size() == view.attack_cost.candidates.size(), "both cost menus expose the same eligible cards")
				for index: int in test.selected: view = native_act(native, 0, {"kind": "select_attack_cost", "index": index})
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "partial attack payment survives checkpoint replay")
				native = resumed
				check(game.act("effect_choice", 0, game.interaction.token, null, test.selected), "Godot pays the selected attack cost")
				view = native_act(native, 0, {"kind": "confirm_attack_cost"})
		check(view.board[1].active.damage == test.expected, "variable cost damage follows independent arithmetic for " + test.uid)
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ATTACK_COSTS_PASS cases=", cases.size())

func check_counter_rules(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var psychic := "CSM1DC_PSY"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[false, false], [false, true], [true, false]]:
		var evolve: bool = test[0]
		var knockout: bool = test[1]
		var uid := "CSM1cC_031" if evolve else "CSM1DC_025"
		var players := [
			{"active": {"uid": "CSM1aC_031", "damage": 0, "energy": []},
				"bench": [{"uid": "CSM1DC_071" if evolve else uid, "damage": 0, "energy": []}],
				"hand": [uid] if evolve else [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_031", "damage": 170 if knockout else 0, "energy": [], "tool": "CSM1aC_133"},
				"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		game.gsm.game_state.players[1].active_pokemon.attached_tool = CardInstance.create(records["CSM1aC_133"], 1)
		var own := game.gsm.game_state.players[0]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if evolve:
			check(game.act("evolve", 0, find_hand(own, uid), own.bench[0]), "Godot evolves into the counter ability")
			view = native_act(native, 0, {"kind": "evolve", "uid": uid, "target": {"kind": "bench", "index": 0}})
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot uses the evolution counter trigger")
			view = native_act(native, 0, {"kind": "choose_bench_ability", "use_ability": true})
		else:
			check(game.act("declare_ability", 0, 0, own.bench[0]), "Godot activates Feather Arrow")
			view = native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "bench", "index": 0}, "index": 0})
		check(view.phase.kind == "counter_placement" and game.interaction.current_step().id == "a_counter_target", "both engines await the counter target")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses the active target")
		view = native_act(native, 0, {"kind": "place_counter", "target": {"kind": "active"}})
		check(game.interaction == null and view.phase.kind == ("take_prize" if knockout else "main"), "ability counters neither end the turn nor trigger Spell Tag")
		if not knockout: check(view.board[1].active.damage == 20, "ability counters ignore Psychic weakness")
		compare_position(game, rules, view, 0)
		game.dispose()
	for shield: bool in [false, true]:
		var enemy_bench := [{"uid": "CSM1DC_028", "damage": 0, "energy": []}]
		if shield: enemy_bench.append({"uid": "CSM1DC_123", "damage": 0, "energy": []})
		var players := [
			{"active": {"uid": "CSM1DC_102", "damage": 0, "energy": [psychic]}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_031", "damage": 0, "energy": []}, "bench": enemy_bench,
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 1), "Godot declares counter distribution")
		view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		check(game.interaction.can_cancel() and view.counters.remaining == 3, "both engines allow cancellation before counter allocation")
		view = native_act(native, 0, {"kind": "place_counter", "target": {"kind": "active"}})
		check(view.board[1].active.damage == 0, "a partial counter choice does not apply damage")
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "partial counter distribution survives replay")
		native = resumed
		check(game.act("effect_choice", 0, game.interaction.token, null, [[0, 2], [1, 1]]), "Godot distributes three counters")
		view = native_act(native, 0, {"kind": "place_counter", "target": {"kind": "active"}})
		view = native_act(native, 0, {"kind": "place_counter", "target": {"kind": "bench", "index": 0}})
		check(view.board[1].active.damage == 20 and view.board[1].bench[0].damage == (0 if shield else 10), "counter placement respects Machoke without weakness multipliers")
		compare_position(game, rules, view, 0)
		game.dispose()
	var players := [
		{"active": {"uid": "CSM1DC_110", "damage": 0, "energy": [psychic]}, "bench": [],
			"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		{"active": {"uid": "CSM1aC_031", "damage": 180, "energy": [], "tool": "CSM1aC_133"},
			"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": [],
			"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
	]
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
	var game := reference_dealt(initial, records)
	game.gsm.game_state.players[1].active_pokemon.attached_tool = CardInstance.create(records["CSM1aC_133"], 1)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
	check(game.act("declare_attack", 0, 0), "Godot attacks with Will-O-Wisp counters")
	view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
	check(game.interaction == null and view.phase.kind == "take_prize", "attack counter placement is not direct damage for Spell Tag")
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_COUNTER_RULES_PASS")

func check_attack_switches(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[true, true, true, false], [true, true, false, false], [true, true, true, true], [true, false, false, false], [false, true, true, false],
		[true, true, true, false, 0], [true, true, true, false, 1], [true, true, true, false, 2],
		[false, true, true, false, 0], [false, true, true, false, 1], [false, true, true, false, 2]]:
		var optional: bool = test[0]
		var has_bench: bool = test[1]
		var choose_switch: bool = test[2]
		var knockout: bool = test[3]
		var chosen_bench: int = test[4] if test.size() > 4 else 0
		var bench := [{"uid": "CSM1DC_028", "damage": 0, "energy": []}] if has_bench else []
		if test.size() > 4:
			bench.append({"uid": "CSM1DC_001", "damage": 0, "energy": []})
			bench.append({"uid": "CSM1DC_077", "damage": 0, "energy": []})
		var uid := "CSM1DC_097" if optional else "CSM1DC_157"
		var players := [
			{"active": {"uid": uid, "damage": 0, "energy": [double] if optional else ["CSM1DC_DAR"], "conditions": {"poisoned": true}},
				"bench": bench,
				"hand": [], "deck": [fire, fire], "discard": [], "prizes": [fire, fire]},
			{"active": {"uid": "CSM1aC_031", "damage": 160 if knockout else 0, "energy": []},
				"bench": [{"uid": "CSM1DC_001", "damage": 0, "energy": []}],
				"hand": [], "deck": [fire, fire], "discard": [], "prizes": [fire, fire]},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		own.active_pokemon.set_status("poisoned", true)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot declares the switch attack")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		if has_bench:
			check(game.interaction != null and int(game.interaction.current_step().min_select) == (0 if optional else 1), "attack switching preserves optional and mandatory choices")
			check(view.phase.kind == "attack_switch" and game.interaction.can_cancel(), "both engines wait for a cancellable bench choice before damage")
			check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels the switch attack")
			view = native_act(native, 0, {"kind": "cancel_attack"})
			compare_position(game, rules, view, 0)
			check(game.act("declare_attack", 0, 0), "Godot redeclares the switch attack")
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "the pending switch attack survives a checkpoint")
			native = resumed
			check(game.act("effect_choice", 0, game.interaction.token, null, [chosen_bench] if choose_switch else []), "Godot resolves the attack's switch choice")
			view = native_act(native, 0, {"kind": "choose_attack_switch", "bench": chosen_bench if choose_switch else null})
		var switched := has_bench and choose_switch
		check(view.board[0].active.uid == (bench[chosen_bench].uid if switched else uid), "the attack preserves the selected active Pokémon")
		check(view.board[0].active.damage == (0 if switched else 10), "switching occurs before poison checkup")
		if switched:
			check(not view.board[0].bench[chosen_bench].has("conditions"), "the outgoing attacker loses its special conditions")
			var expected_order: Array = bench.map(func(pokemon: Dictionary) -> String: return pokemon.uid)
			expected_order[chosen_bench] = uid
			check(view.board[0].bench.map(func(pokemon: Dictionary) -> String: return pokemon.uid) == expected_order, "attack switching replaces the incoming Pokémon's original bench position")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ATTACK_SWITCHES_PASS cases=11")

func check_low_hp_bonus_regression(rules: Dictionary) -> void:
	var metal := "CSM1DC_MET"
	var fire := "CSM1DC_FIR"
	var defender := {"uid": "CSM1DC_077", "damage": 0, "energy": []}
	for uid: String in ["CSM1DC_166", "CSM1aC_070", "CSM1aC_198"]:
		for damage: int in [0, 100, 110, 120]:
			check_formula_case(rules, {"uid": uid, "damage": damage, "energy": [metal, fire]}, [], [], [],
				defender, [], 0, 160 if damage >= 110 else 80, "")
	for damage: int in [140, 150]:
		var dumbbells := "CSM1bC_132"
		check_formula_case(rules, {"uid": "CSM1DC_166", "damage": damage, "energy": [metal, fire]}, [], [dumbbells], [],
			defender, [], 0, 160 if damage == 150 else 80, "", dumbbells)
	check_formula_case(rules, {"uid": "CSM1DC_028", "damage": 0, "energy": [fire]},
		[{"uid": "CSM1DC_166", "damage": 120, "energy": []}], [], [], defender, [], 0, 10, "")
	var belt := "CSM1aC_134"
	check_formula_case(rules, {"uid": "CSM1DC_028", "damage": 40, "energy": [fire]}, [], [belt], [], defender, [], 0, 70, "", belt)
	check_formula_case(rules, {"uid": "CSM1DC_166", "damage": 110, "energy": [metal, "CSM1DC_324"]}, [], [], [],
		{"uid": "CSM1cC_054", "damage": 0, "energy": []}, [], 1, 180, "")
	print("RUST_LOW_HP_BONUS_REGRESSION_PASS cases=17")

func check_shared_passives(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var psychic := "CSM1DC_PSY"
	var metal := "CSM1DC_MET"
	var lightning := "CSM1DC_LIG"
	var grass := "CSM1DC_GRA"
	var caster := {"uid": "CSM1aC_031", "damage": 0, "energy": [psychic, psychic]}
	var fluffy := {"uid": "CSM1DC_145", "damage": 0, "energy": []}
	check_formula_case(rules, caster, [], [], [], fluffy, [], 0, 90, "")
	check_formula_case(rules, {"uid": "CSM1DC_028", "damage": 0, "energy": [fire]}, [], [], [], fluffy, [], 0, 10, "")
	for basic: bool in [false, true]:
		check_formula_case(rules, caster, [], [], [], {"uid": "CSM1aC_097", "damage": 0, "energy": [fire] if basic else []}, [], 0, 40 if basic else 60, "")
	check_formula_case(rules, {"uid": "CSM1DC_028", "damage": 0, "energy": [fire]}, [], [], [], {"uid": "CSM1aC_080", "damage": 0, "energy": []}, [], 0, 0, "")
	var shield := {"uid": "CSM1aC_095", "damage": 0, "energy": []}
	check_formula_case(rules, caster, [], [], [], {"uid": "CSM1cC_064", "damage": 0, "energy": []}, [shield, shield], 0, 100, "")
	for support_count in 3:
		var support := []
		for _i in support_count: support.append({"uid": "CSM1cC_095", "damage": 0, "energy": []})
		check_formula_case(rules, {"uid": "CSM1bC_104", "damage": 0, "energy": [grass, lightning, fire]}, support, [], [],
			{"uid": "CSM1aC_031", "damage": 0, "energy": []}, [], 0, 60 + 20 * support_count, "")
	var weather := {"uid": "CSM1bC_024", "damage": 0, "energy": []}
	check_formula_case(rules, {"uid": "CSM1DC_028", "damage": 0, "energy": [fire]}, [], [], [],
		{"uid": "CSM1DC_001", "damage": 0, "energy": []}, [weather], 0, 10, "")
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [["CSM1DC_209", "CSM1aC_099", 5, true], ["CSM1cC_050", "CSM1aC_099", 5, false],
		["CSM1bC_038", "CSM1DC_001", 1, true], ["CSM1bC_038", "CSM1DC_001", 2, true], ["CSM1bC_038", "CSM1DC_001", 5, false]]:
		var players := [
			{"active": {"uid": test[0], "damage": 0, "energy": []}, "bench": [{"uid": test[1], "damage": 0, "energy": []}],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": test[2], "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		check((game.gsm.effect_processor.get_effective_retreat_cost(game.gsm.game_state.players[0].active_pokemon, game.gsm.game_state) == 0) == test[3], "retreat passives honor GX restrictions and the opening-turn limit: %s reason=%s" % [test, game.gsm.rule_validator.get_retreat_unusable_reason(game.gsm.game_state, 0, game.gsm.effect_processor)])
		compare_position(game, rules, view, 0)
		game.dispose()
	for bench_shield: bool in [false, true]:
		var enemy_bench := [{"uid": "CSM1aC_031", "damage": 0, "energy": [fire]}]
		if bench_shield: enemy_bench.append({"uid": "CSM1DC_123", "damage": 0, "energy": []})
		var players := [
			{"active": {"uid": "CSM1DC_085", "damage": 0, "energy": [lightning, lightning, lightning, lightning]},
				"bench": [], "hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_031", "damage": 0, "energy": [fire]}, "bench": enemy_bench,
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		check(game.act("declare_attack", 0, 2), "Godot tests spread damage against Machoke's team shield")
		view = native_act(native, 0, {"kind": "attack", "index": 2, "target": {"kind": "active"}})
		check(view.board[1].active.damage == 100 and view.board[1].bench[0].damage == (0 if bench_shield else 100), "Machoke protects only its team's bench from opposing attack damage")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_SHARED_PASSIVES_PASS")

func check_zygarde_rules(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var fighting := "CSM1DC_FIG"
	var double := "CSM1DC_324"
	var attacker := {"uid": "CSM1DC_141", "damage": 0, "energy": [fighting]}
	var defender := {"uid": "CSM1DC_085", "damage": 0, "energy": []}
	check_formula_case(rules, attacker, [], [], [], defender, [], 0, 30, "")
	check_formula_case(rules, attacker, [], [], [], defender, [{"uid": "CSM1cC_064", "damage": 0, "energy": []}], 0, 60, "")
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for gx_opponent: bool in [true, false]:
		var players := [
			{"active": {"uid": "CSM1cC_054", "damage": 0, "energy": [fighting, fighting, double]}, "bench": [],
				"hand": [], "deck": [fire, fire, fire, fire, fire], "discard": [], "prizes": [fire, fire]},
			{"active": {"uid": "CSM1cC_050" if gx_opponent else "CSM1DC_209", "damage": 0, "energy": [fighting]},
				"bench": [] if gx_opponent else [{"uid": "CSM1DC_028", "damage": 0, "energy": [fire]}],
				"hand": [], "deck": [fire, fire, fire, fire, fire], "discard": [], "prizes": [fire, fire]},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		check(game.act("declare_attack", 0, 2), "Godot uses Verdict GX")
		view = native_act(native, 0, {"kind": "attack", "index": 2, "target": {"kind": "active"}})
		if not gx_opponent:
			check(game.act("prize", 0, 0), "Godot takes the knockout prize")
			view = native_act(native, 0, {"kind": "take_prize", "slot": 0})
			check(game.act("promote", 1, 0, game.gsm.game_state.players[1].bench[0]), "Godot promotes the ordinary attacker")
			view = native_act(native, 1, {"kind": "promote", "bench": 0})
		check(game.act("declare_attack", 1, 0), "Godot tests the GX-only damage guard")
		view = native_act(native, 1, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(view.board[0].active.damage == (0 if gx_opponent else 10), "Verdict GX blocks GX attackers and permits ordinary attackers")
		compare_position(game, rules, view, 0)
		check(game.act("end", 0), "Godot advances beyond the guard duration")
		view = native_act(native, 0, {"kind": "end"})
		check(game.act("declare_attack", 1, 0), "Godot attacks after guard expiry")
		view = native_act(native, 1, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(view.board[0].active.damage == (30 if gx_opponent else 20), "the GX guard expires after one opposing turn")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ZYGARDE_RULES_PASS")

func check_mill_abilities(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var metal := "CSM1DC_MET"
	var grass := "CSM1DC_GRA"
	var item := "CSM1DC_247"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"uid": "CSM1bC_104", "trigger": "bench", "deck": [fire, item, grass, item], "discard": [metal, fire], "choice": 0, "energy": [metal]},
		{"uid": "CSM1bC_104", "trigger": "bench", "deck": [fire, item, grass, item], "discard": [metal, fire], "choice": 3, "energy": [grass]},
		{"uid": "CSM1bC_104", "trigger": "bench", "deck": [item, item], "discard": [], "energy": []},
		{"uid": "CSM1aC_003", "trigger": "evolve", "deck": [fire, metal, "CSM1DC_324", fire, item], "discard": [grass], "energy": [fire, fire]},
		{"uid": "CSM1aC_003", "trigger": "evolve", "deck": [item, item], "discard": [], "energy": []},
		{"uid": "CSM1aC_012", "trigger": "normal", "deck": [fire, item], "discard": [], "energy": [fire]},
		{"uid": "CSM1aC_012", "trigger": "normal", "deck": [item, fire], "discard": [], "energy": []},
	]
	for test: Dictionary in cases:
		var native_rules := rules.duplicate(true)
		# This fixture isolates Magcargo's ability while its separate attack-cost rule is still pending.
		if not native_rules.pokemon.has(test.uid):
			native_rules.pokemon[test.uid] = {"hp": 210, "mechanic": "GX", "element": "R", "attacks": [], "evolution_stage": 1,
				"ability": {"kind": "mill_attach", "trigger": "normal", "once": true, "count": 1, "mode": "top_basic"}}
			native_rules.card_names[test.uid] = records[test.uid].name
			native_rules.card_kinds[test.uid] = "pokemon"
		var parent: String = native_rules.pokemon[test.uid].evolves_from[0] if test.trigger == "evolve" else test.uid
		var players := [
			{"active": {"uid": "CSM1DC_209", "damage": 40, "energy": []},
				"bench": [] if test.trigger == "bench" else [{"uid": parent, "damage": 0, "energy": []}],
				"hand": [] if test.trigger == "normal" else [test.uid], "deck": test.deck, "discard": test.discard, "prizes": [fire]},
			{"active": {"uid": "CSM1aC_031", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "discard": [], "prizes": [fire]},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": native_rules, "initial": initial}})
		if test.trigger == "normal":
			check(game.act("declare_ability", 0, 0, own.bench[0]), "Godot activates the mill ability")
			view = native_act(native, 0, {"kind": "activate_ability", "source": {"kind": "bench", "index": 0}, "index": 0})
		else:
			check(game.act(test.trigger, 0, find_hand(own, test.uid), null if test.trigger == "bench" else own.bench[0]), "Godot creates a mill ability trigger")
			var action := {"kind": "bench", "uid": test.uid} if test.trigger == "bench" else {"kind": "evolve", "uid": test.uid, "target": {"kind": "bench", "index": 0}}
			view = native_act(native, 0, action)
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot uses the triggered mill ability")
			view = native_act(native, 0, {"kind": "choose_bench_ability", "use_ability": true})
		var step: Dictionary = game.interaction.current_step()
		var top: Array = step.items.map(func(card: CardInstance) -> String: return card.card_data.get_uid())
		check(step.id == "b_mill_view" and top == view.mill_ability.top, "both engines show the same private deck top without discarding yet")
		check(own.deck.size() == test.deck.size() and own.discard_pile.size() == test.discard.size(), "viewing the deck delays the discard until resolution")
		check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot confirms the top-card preview")
		view = native_act(native, 0, {"kind": "confirm_ability_mill"})
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "a pending mill ability survives replay")
		native = resumed
		if test.has("choice"):
			step = game.interaction.current_step()
			var energy: Array = step.items.map(func(card: CardInstance) -> String: return card.card_data.get_uid())
			check(energy == view.mill_ability.energy, "Rayquaza can select old discard Energy or a newly milled card in physical order")
			check(game.act("effect_choice", 0, game.interaction.token, null, [test.choice]), "Godot selects the milled ability Energy")
			view = native_act(native, 0, {"kind": "choose_ability_mill_energy", "index": test.choice})
		elif view.phase.kind == "ability_mill_target":
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot assigns the top basic Energy")
			view = native_act(native, 0, {"kind": "choose_ability_mill_target", "target": {"kind": "active"}})
		var recipient: PokemonSlot = own.active_pokemon if test.uid == "CSM1aC_012" else own.bench[0]
		check(recipient.attached_energy.map(func(card: CardInstance) -> String: return card.card_data.get_uid()) == test.energy,
			"the mill ability attaches exactly the intended Energy cards")
		check(own.active_pokemon.damage_counters == 40 and int(view.random_events) == 0, "milling does not trigger hand attachment healing or consume shuffle randomness")
		compare_position(game, native_rules, view, 0)
		game.dispose()
	print("RUST_MILL_ABILITIES_PASS cases=", cases.size())

func check_zone_abilities(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var psychic := "CSM1DC_PSY"
	var metal := "CSM1DC_MET"
	var fairy := "CSM1DC_FAI"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := [
		{"uid": "CSM1DC_116", "trigger": "bench", "source": "deck", "destination": "hand"},
		{"uid": "CSM1bC_013", "trigger": "bench", "source": "deck", "destination": "discard"},
		{"uid": "CSM1bC_013", "trigger": "bench", "source": "deck", "destination": "discard", "decline": true},
		{"uid": "CSM1aC_076", "trigger": "normal", "source": "discard", "destination": "attach", "field": "active"},
		{"uid": "CSM1aC_049", "trigger": "normal", "source": "discard", "destination": "attach", "field": "one_bench"},
		{"uid": "CSM1aC_069", "trigger": "normal", "source": "hand", "destination": "attach", "repeat": true},
		{"uid": "CSM1cC_076", "trigger": "normal", "source": "hand", "destination": "attach"},
		{"uid": "CSM1bC_111", "trigger": "evolve", "source": "discard", "destination": "hand"},
		{"uid": "CSM1bC_016", "trigger": "normal", "source": "deck", "destination": "hand", "empty": true},
	]
	for test: Dictionary in cases:
		var source_rule: Dictionary = rules.pokemon[test.uid]
		var member := {"uid": test.uid, "damage": 0, "energy": []}
		if test.trigger == "evolve": member.uid = source_rule.evolves_from[0]
		var hand: Array = [fairy, metal, metal]
		if test.trigger in ["bench", "evolve"]: hand.append(test.uid)
		var players := [
			{"active": {"uid": "CSM1DC_209", "damage": 40, "energy": []},
				"bench": [] if test.trigger == "bench" else [member], "hand": hand,
				"deck": [fire, psychic, metal, "CSM1DC_247"] if not test.get("empty", false) else [fire],
				"discard": [psychic, "CSM1DC_293", "CSM1DC_247", metal], "prizes": [fire, fire]},
			{"active": {"uid": "CSM1aC_031", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "discard": [], "prizes": [fire, fire]},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var source := {"kind": "bench", "index": 0}
		if test.trigger == "normal":
			compare_position(game, rules, view, 0)
			check(game.act("declare_ability", 0, 0, own.bench[0]), "Godot activates a shared zone ability: " + test.uid)
			view = native_act(native, 0, {"kind": "activate_ability", "source": source, "index": 0})
		else:
			check(game.act("bench" if test.trigger == "bench" else "evolve", 0, find_hand(own, test.uid), null if test.trigger == "bench" else own.bench[0]), "Godot creates the ability trigger")
			var action := {"kind": "bench", "uid": test.uid} if test.trigger == "bench" else {"kind": "evolve", "uid": test.uid, "target": source}
			view = native_act(native, 0, action)
			check(game.interaction != null and game.interaction.current_step().id == "a_trigger_use" and view.phase.kind == "bench_ability_choice", "both engines offer the optional trigger")
			var use_ability: bool = not test.get("decline", false)
			check(game.act("effect_choice", 0, game.interaction.token, null, [0 if use_ability else 1]), "Godot accepts or declines the trigger")
			view = native_act(native, 0, {"kind": "choose_bench_ability", "use_ability": use_ability})
			if not use_ability:
				check(int(view.random_events) == 0 and own.discard_pile.size() == 4, "declining Shuckle does not change the deck or discard")
				compare_position(game, rules, view, 0)
				game.dispose()
				continue
		var step: Dictionary = game.interaction.current_step()
		var zone_cards: Array = own.deck if test.source == "deck" else own.discard_pile if test.source == "discard" else own.hand
		var eligible: Array = step.items.map(func(card: CardInstance) -> int: return zone_cards.find(card))
		check(step.id == "a_zone_cards" and normalized(eligible) == normalized(view.zone.eligible), "ability candidates match the original zone and filter")
		var chosen_uid: String = "" if eligible.is_empty() else zone_cards[int(eligible[0])].card_data.get_uid()
		var selected: Array = [] if eligible.is_empty() else [0]
		check(game.act("effect_choice", 0, game.interaction.token, null, selected), "Godot selects an ability card")
		if not eligible.is_empty(): view = native_act(native, 0, {"kind": "select_zone", "index": eligible[0]})
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "ability selection survives a checkpoint")
		view = native_act(native, 0, {"kind": "confirm_zone"})
		if test.destination == "attach" and not eligible.is_empty() and test.get("field", "") != "active":
			step = game.interaction.current_step()
			var target := {"kind": "bench", "index": 0} if test.get("field", "") == "one_bench" else {"kind": "active"}
			check(game.act("effect_choice", 0, game.interaction.token, null, [0] if test.get("field", "") == "one_bench" else [[0, 0]]), "Godot assigns the ability Energy")
			view = native_act(native, 0, {"kind": "assign_zone", "target": target})
		if test.destination == "attach":
			check(own.active_pokemon.damage_counters == (0 if test.source == "hand" else 40), "only Energy attached from the hand triggers Miltank healing")
		if test.get("empty", false): check(chosen_uid == "" and own.deck.size() == 1, "an empty deck search still resolves and shuffles")
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "zone ability shuffle cursor agrees")
		check(game.gsm.effect_processor.can_use_ability(own.bench[0], game.gsm.game_state, 0) == test.get("repeat", false), "the source's once per turn limit agrees")
		game.dispose()
	print("RUST_ZONE_ABILITIES_PASS cases=", cases.size())

func check_sample_deck_games(rules: Dictionary) -> void:
	var samples: Array = [
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/zekrom-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/dual-p-09-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/lucario-gx-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/dual-c-09-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/zygarde-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/tapu-lele-gx-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/necrozma-gx-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/raichu-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/dual-r-09-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/drampa-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/snorlax-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/bewear-gx-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/rayquaza-gx-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/pheromosa-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/shuckle-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/dual-n-06-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/dual-d-02-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/dual-w-02-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/alolan-exeggutor-gx-deck.json")),
		JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/tapu-bulu-deck.json")),
	]
	for name: String in ["bewear", "decidueye", "silvally", "dragonite-gx", "xerneas-gx", "dual-p-01", "dual-c-06", "shenzhen-3", "shenzhen-1", "lurantis", "dual-d-01", "dual-n-02", "shanghai-7-2", "dual-r-03", "ho-oh", "magcargo", "tapu-fini", "dual-w-04", "gx-csm1ac_058", "scizor", "sceptile", "lapras-gx", "tapu-koko", "gx-csm1bc_086", "gx-csm1ac_041", "gx-csm1dc_143", "glaceon-gx", "wishiwashi", "yveltal", "gx-csm1cc_076", "leafeon", "dual-f-07", "electrode", "dual-y-09"]:
		samples.append(JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/" + name + "-deck.json")))
	for name: String in ["incineroar", "blaziken", "salazzle", "gx-csm1ac_081", "dual-c-02", "gx-csm1ac_076", "gx-csm1ac_086", "gx-csm1ac_093"]:
		samples.append(JSON.parse_string(FileAccess.get_file_as_string("res://fixtures/" + name + "-deck.json")))
	samples.append({"CSM1DC_078": 4, "CSM1aC_022": 4, "CSM1DC_LIG": 52})
	samples.append({"CSM1bC_019": 4, "CSM1bC_073": 4, "CSM1DC_028": 4, "CSM1DC_FIR": 48})
	var ordered: Array = []
	samples.append({"CSM1DC_208": 4, "CSM1DC_295": 4, "CSM1DC_FIR": 52})
	samples.append({"CSM1cC_065": 4, "CSM1DC_087": 4, "CSM1DC_304": 4, "CSM1DC_FIG": 48})
	samples.append({"CSM1cC_092": 4, "CSM1DC_295": 4, "CSM1DC_FAI": 52})
	samples.append({"CSM1bC_108": 4, "CSM1cC_082": 4, "CSM1cC_151": 4, "CSM1DC_FAI": 48})
	samples.append({"CSM1DC_157": 4, "CSM1DC_158": 4, "CSM1DC_DAR": 52})
	for sample: Dictionary in samples:
		var deck: Array = []
		for uid: String in rules.catalog_order:
			for _i in int(sample.get(uid, 0)): deck.append(uid)
		check(deck.size() == 60, "sample deck contains 60 translated cards")
		ordered.append(deck)
	var cases := [[0, 0, 3], [0, 0, 21], [0, 1, 3], [1, 0, 21],
		[2, 0, 3], [0, 2, 3], [2, 0, 21], [0, 2, 21],
		[3, 0, 3], [0, 3, 3], [3, 0, 21], [0, 3, 21],
		[4, 0, 3], [0, 4, 3], [4, 0, 21], [0, 4, 21],
		[5, 0, 3], [0, 5, 3], [5, 0, 21], [0, 5, 21],
		[6, 0, 3], [0, 6, 3], [6, 0, 21], [0, 6, 21],
		[7, 0, 3], [0, 7, 3], [7, 0, 21], [0, 7, 21],
		[8, 0, 3], [0, 8, 3], [8, 0, 21], [0, 8, 21],
		[9, 0, 3], [0, 9, 3], [9, 0, 21], [0, 9, 21],
		[10, 0, 3], [0, 10, 3], [10, 0, 21], [0, 10, 21],
		[11, 0, 3], [0, 11, 3], [11, 0, 21], [0, 11, 21],
		[12, 0, 3], [0, 12, 3], [12, 0, 21], [0, 12, 21],
		[13, 0, 3], [0, 13, 3], [13, 0, 21], [0, 13, 21],
		[14, 0, 3], [0, 14, 3], [14, 0, 21], [0, 14, 21],
		[15, 0, 3], [0, 15, 3], [15, 0, 21], [0, 15, 21],
		[16, 0, 3], [0, 16, 3], [16, 0, 21], [0, 16, 21],
		[17, 0, 3], [0, 17, 3], [17, 0, 21], [0, 17, 21],
		[18, 0, 3], [0, 18, 3], [18, 0, 21], [0, 18, 21],
		[19, 0, 3], [0, 19, 3], [19, 0, 21], [0, 19, 21]]
	for index in range(20, samples.size()):
		for seed_value in [3, 21]: cases.append_array([[index, 0, seed_value], [0, index, seed_value]])
	var evolved_games := 0
	for test: Array in cases:
		var first: int = test[0]
		var second: int = test[1]
		var seed_value: int = test[2]
		var own_counts: Dictionary = samples[first]
		var enemy_counts: Dictionary = samples[second]
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var game := Match.new(spec, false, own_counts,
			{"deck": own_counts, "opponent": enemy_counts, "seed": seed_value, "actions": []})
		check(game.restored, "Godot starts the sample deck")
		var view := command(native, {"kind": "start", "config": {
			"schema": 2, "rules": rules, "initial": {"seed": seed_value, "decks": [ordered[first], ordered[second]]}}})
		var chooser: int = game.gsm.get_pending_decision_snapshot().owner_player_index
		check(int(view.actor) == chooser and game.act("first", chooser, true), "both engines choose the same first player")
		view = native_act(native, chooser, {"kind": "choose_first", "wants_first": true})
		var pending := game.gsm.get_pending_decision_snapshot()
		if pending.get("kind") == "mulligan_extra_draw":
			var beneficiary: int = pending.owner_player_index
			check(game.act("bonus", beneficiary, 0), "Godot declines the mulligan bonus")
			view = native_act(native, beneficiary, {"kind": "mulligan_draw", "count": 0})
		for side in 2:
			var candidates := setup_legal(game, side)
			var lead: Dictionary = candidates[0]
			check(game.act("lead", side, find_hand(game.gsm.game_state.players[side], lead.uid)), "Godot places a Basic")
			view = native_act(native, side, lead)
			if side == 1: check(game.act("ready", side), "Godot starts the sample game")
			view = native_act(native, side, {"kind": "ready"})
		compare_position(game, rules, view, 0)
		var attacks := 0
		var moves := 0
		var evolutions := 0
		while view.phase.kind != "won" and moves < 500:
			moves += 1
			var actor: int = view.actor
			var own := game.gsm.game_state.players[actor]
			var action: Dictionary = {}
			if view.phase.kind == "copy_supporter_choice":
				check(game.interaction != null and game.interaction.current_step().id == "b_copy_supporter", "both engines reveal the opposing hand")
				check(game.act("effect_choice", actor, game.interaction.token, null, []), "Godot declines to copy a Supporter")
				action = {"kind": "choose_copied_supporter", "index": null}
			elif view.phase.kind == "jirachi_prize":
				check(game.interaction != null and game.interaction.current_step().id == "b_jirachi_use", "both engines offer Jirachi's Prize Ability")
				check(game.act("effect_choice", actor, game.interaction.token, null, [0]), "Godot accepts Jirachi's Prize Ability")
				action = {"kind": "choose_jirachi_prize", "use_ability": true}
			elif view.phase.kind == "victory_choice":
				var reroll: bool = moves % 2 == 0
				check(game.interaction != null and game.interaction.current_step().id == "a_victory_choice", "both engines offer Victory Star")
				check(game.act("effect_choice", actor, game.interaction.token, null, [1 if reroll else 0]), "Godot resolves Victory Star")
				action = {"kind": "choose_victory_star", "reroll": reroll}
			elif view.phase.kind == "victory_result":
				check(game.act("effect_choice", actor, game.interaction.token, null, []), "Godot confirms Victory Star")
				action = {"kind": "confirm_victory_star"}
			elif view.phase.kind == "attack_draw_to_hand":
				check(game.interaction != null and game.interaction.current_step().id == "draw_to_hand_size_choice", "both engines offer the optional attack draw")
				check(game.act("effect_choice", actor, game.interaction.token, null, [1]), "Godot accepts the optional attack draw")
				action = {"kind": "choose_attack_draw", "draw": true}
			elif view.phase.kind == "energy_evolution_choice":
				check(game.interaction != null and game.interaction.current_step().id == "a_trigger_use", "both engines offer Energy Evolution")
				check(game.act("effect_choice", actor, game.interaction.token, null, [1]), "Godot declines Energy Evolution")
				action = {"kind": "choose_energy_evolution", "use_ability": false}
			elif view.phase.kind == "bench_ability_choice":
				check(game.interaction != null and game.interaction.current_step().id == "a_trigger_use", "both engines offer the bench Ability")
				check(game.act("effect_choice", actor, game.interaction.token, null, [1]), "Godot declines the bench Ability")
				action = {"kind": "choose_bench_ability", "use_ability": false}
			elif view.phase.kind == "defender_attack_lock":
				check(game.interaction != null and game.interaction.current_step().id == "defender_attack_name_lock", "both engines ask which opposing attack to lock")
				check(game.act("effect_choice", actor, game.interaction.token, null, [0]), "Godot chooses the opposing attack")
				action = {"kind": "choose_defender_attack_lock", "index": 0}
			elif view.phase.kind == "take_prize":
				action = view.legal_actions[0]
				check(game.act("prize", actor, int(action.slot)), "Godot takes the same prize")
			elif view.phase.kind == "promote":
				action = view.legal_actions[0]
				check(game.act("promote", actor, 0, own.bench[int(action.bench)]), "Godot promotes the same Pokémon")
			elif view.phase.kind == "main":
				if own.bench.size() < 2:
					for candidate: Dictionary in view.legal_actions:
						if candidate.kind == "bench": action = candidate; break
				if action.is_empty():
					for candidate: Dictionary in view.legal_actions:
						if candidate.kind == "attach" and candidate.target.kind == "active": action = candidate; break
				if action.is_empty() and (first >= 2 or second >= 2):
					for candidate: Dictionary in view.legal_actions:
						if candidate.kind == "evolve": action = candidate; break
				if action.is_empty():
					for candidate: Dictionary in view.legal_actions:
						if candidate.kind != "attack": continue
						var attack: Dictionary = rules.pokemon[own.active_pokemon.get_card_data().get_uid()].attacks[int(candidate.index)]
						if attack.get("zone") != null or attack.get("payment_bonus") != null: continue
						var spread: Variant = attack.get("spread")
						if spread != null and spread.scope in ["opponent_any", "opponent_bench", "own_bench"]: continue
						if attack.effects.any(func(effect: Dictionary) -> bool: return effect.kind in ["discard_energy", "heal_bench", "switch_self", "counters", "hand", "gust", "transfer", "arrange", "motion", "attachments", "coin_discard_energy", "healing", "discard_both_active_energy", "optional_discard_stadium", "peek_opponent_prize", "take_own_prize"]): continue
						action = candidate
						break
				if action.is_empty(): action = {"kind": "end"}
				match action.kind:
					"bench": check(game.act("bench", actor, find_hand(own, action.uid)), "Godot benches a Basic")
					"attach": check(game.act("attach", actor, find_hand(own, action.uid), own.active_pokemon), "Godot attaches Energy")
					"evolve":
						check(game.act("evolve", actor, find_hand(own, action.uid), select_slot(own, action.target)), "Godot evolves the chosen Pokémon")
						evolutions += 1
					"attack":
						check(game.act("declare_attack", actor, int(action.index)), "Godot attacks")
						check(game.interaction == null or game.interaction.current_step().id in ["defender_attack_name_lock", "a_victory_choice", "draw_to_hand_size_choice", "b_copy_supporter"], "sample attack has only a supported selection")
						attacks += 1
					"end":
						var accepted := game.act("end", actor)
						if not accepted:
							check(false, "Godot cannot end sample turn %s; interaction=%s journal=%s" % [state_for_diagnostic(game), game.interaction.current_step() if game.interaction != null else null, game.journal])
							game.dispose()
							return
			else:
				check(false, "unexpected sample game phase " + str(view.phase))
			view = native_act(native, actor, action)
			if view.phase.kind not in ["energy_evolution_choice", "bench_ability_choice", "defender_attack_lock", "victory_choice", "victory_result", "jirachi_prize", "attack_draw_to_hand", "copy_supporter_choice"]: compare_position(game, rules, view, 0)
			check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "sample game random streams agree")
			if moves == 10:
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				var restored := command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})
				check(normalized(restored) == normalized(view), "sample game checkpoint restores")
				native = resumed
				var legacy: RefCounted = ClassDB.instantiate("PtcgBattle")
				var old_save := {"seed": seed_value, "deck": own_counts, "opponent": enemy_counts,
					"actions": game.journal, "coin": true}
				var imported := command(legacy, {"kind": "restore_legacy", "rules": rules, "save": old_save})
				check(normalized(imported) == normalized(view), "sample Godot save restores to the same Rust position")
		check(view.phase.kind == "won" and game.gsm.game_state.is_game_over() and attacks > 0,
			"sample deck game reaches the same result after attacks")
		if evolutions > 0: evolved_games += 1
		print("RUST_SAMPLE_GAME decks=", first, "/", second, " seed=", seed_value, " turns=", view.turn, " attacks=", attacks, " evolutions=", evolutions, " actions=", moves)
		game.dispose()
	check(evolved_games > 0, "sample games exercise evolution")
	print("RUST_SAMPLE_DECK_GAMES_PASS games=", cases.size())

func state_for_diagnostic(game: Match) -> String:
	return "%s:%s" % [game.gsm.game_state.current_player_index, game.gsm.game_state.turn_number]

func check_energy_evolution(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var dark := "CSM1DC_DAR"
	var eevee := "CSM1cC_101"
	var umbreon := "CSM1bC_082"
	# Umbreon's revenge bonus is still pending; these fixture rules use its printed
	# damage for a position with no previous-turn knockout, to test the evolution.
	var fixture_rules := rules.duplicate(true)
	fixture_rules.pokemon[umbreon] = {
		"hp": 110, "mechanic": "Regular", "element": "D", "weakness": "F", "resistance": "P",
		"retreat": 1, "evolution_stage": 1, "evolves_from": [eevee], "attacks": [
			{"cost": ["D"], "damage": {"kind": "fixed", "amount": 30}, "target": "active"},
			{"cost": ["D", "C"], "damage": {"kind": "fixed", "amount": 60}, "target": "active"},
		]}
	fixture_rules.card_kinds[umbreon] = "pokemon"
	fixture_rules.card_names[umbreon] = "月亮伊布"
	var records := {}
	for entry: Dictionary in spec.cards:
		records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[dark, true, true], [dark, false, false], [fire, true, false]]:
		var energy: String = test[0]
		var use_ability: bool = test[1]
		var evolve: bool = test[2]
		var players := [
			{"active": {"uid": eevee, "damage": 0, "energy": []}, "bench": [], "hand": [energy],
				"deck": [fire, umbreon, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 1, "players": players}
		var game := Match.new(spec, true)
		game.gsm.register_a_effects(spec)
		game.gsm.random_event_port.configure_seed(0)
		var state := game.gsm.game_state
		state.turn_number = 1
		state.current_player_index = 0
		state.first_player_index = 0
		state.phase = GameState.GamePhase.MAIN
		for side in 2:
			var player := state.players[side]
			var source: Dictionary = players[side]
			player.random_event_port = game.gsm.random_event_port
			player.active_pokemon = make_slot(game, records, source.active, side)
			player.bench.clear()
			player.hand.clear()
			player.deck.clear()
			player.discard_pile.clear()
			for uid: String in source.hand: player.hand.append(CardInstance.create(records[uid], side))
			for uid: String in source.deck: player.deck.append(CardInstance.create(records[uid], side))
			var prizes: Array[CardInstance] = []
			for uid: String in source.prizes: prizes.append(CardInstance.create(records[uid], side))
			player.set_prizes(prizes)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": fixture_rules}})
		var own := state.players[0]
		check(game.act("attach", 0, find_hand(own, energy), own.active_pokemon), "Godot attaches basic Energy to Eevee")
		view = native_act(native, 0, {"kind": "attach", "uid": energy, "target": {"kind": "active"}})
		check(game.interaction != null and game.interaction.current_step().id == "a_trigger_use" and view.phase.kind == "energy_evolution_choice",
			"both engines ask whether to use Energy Evolution")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0 if use_ability else 1]), "Godot chooses whether to evolve")
		view = native_act(native, 0, {"kind": "choose_energy_evolution", "use_ability": use_ability})
		if use_ability:
			var step: Dictionary = game.interaction.current_step()
			var items: Array = step.items
			var indices := items.map(func(card: CardInstance) -> int: return own.deck.find(card))
			check(step.id == "a_deck_evolution" and normalized(view.zone.eligible) == normalized(indices),
				"Energy Evolution filters by the attached Energy type")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0] if evolve else []), "Godot confirms evolution selection")
			if evolve: view = native_act(native, 0, {"kind": "select_zone", "index": indices[0]})
			view = native_act(native, 0, {"kind": "confirm_zone"})
		compare_position(game, fixture_rules, view, 0)
		check(own.active_pokemon.get_card_data().get_uid() == (umbreon if evolve else eevee), "Energy Evolution preserves the chosen outcome")
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Energy Evolution shuffles identically")
		game.dispose()
	check_formula_case(rules, {"uid": eevee, "damage": 0, "energy": [fire]}, [], [], [],
		{"uid": "CSM1DC_028", "damage": 0, "energy": []}, [], 0, 0, "")
	print("RUST_ENERGY_EVOLUTION_PASS")

func check_stellar_wish(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var wish := "CSM1aC_077"
	var potion := "CSM1DC_237"
	var ball := "CSM1DC_247"
	var records := {}
	for entry: Dictionary in spec.cards:
		records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[true, true], [true, false], [false, false]]:
		var has_target: bool = test[0]
		var select: bool = test[1]
		var deck := [fire, potion if has_target else fire, water, ball if has_target else water, fire, potion]
		var players := [
			{"active": {"uid": wish, "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": deck, "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, water], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := Match.new(spec, true)
		game.gsm.register_a_effects(spec)
		game.gsm.random_event_port.configure_seed(0)
		var state := game.gsm.game_state
		state.turn_number = 5
		state.current_player_index = 0
		state.first_player_index = 0
		state.phase = GameState.GamePhase.MAIN
		for side in 2:
			var player := state.players[side]
			var source: Dictionary = players[side]
			player.random_event_port = game.gsm.random_event_port
			player.active_pokemon = make_slot(game, records, source.active, side)
			player.bench.clear()
			player.hand.clear()
			player.deck.clear()
			player.discard_pile.clear()
			for uid: String in source.deck: player.deck.append(CardInstance.create(records[uid], side))
			var prizes: Array[CardInstance] = []
			for uid: String in source.prizes: prizes.append(CardInstance.create(records[uid], side))
			player.set_prizes(prizes)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := state.players[0]
		var ability := {"kind": "activate_ability", "source": {"kind": "active"}, "index": 0}
		check(game.gsm.effect_processor.can_use_ability(own.active_pokemon, state, 0) and action_keys([ability])[0] in action_keys(view.legal_actions),
			"both engines allow Stellar Wish")
		compare_position(game, rules, view, 0)
		check(game.act("declare_ability", 0, 0, own.active_pokemon), "Godot declares Stellar Wish")
		view = native_act(native, 0, ability)
		var step: Dictionary = game.interaction.current_step()
		var cards: Array = step.items
		var indices := cards.map(func(card: CardInstance) -> int: return own.deck.find(card))
		check(normalized(view.zone.eligible) == normalized(indices), "Stellar Wish finds the same Trainers in the top five")
		check(view.zone.cards.size() == 5 and view.zone.min == 0 and view.zone.max == int(has_target),
			"Stellar Wish allows zero or one card")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0] if select else []), "Godot resolves Stellar Wish")
		if select:
			view = native_act(native, 0, {"kind": "select_zone", "index": indices[0]})
		view = native_act(native, 0, {"kind": "confirm_zone"})
		compare_position(game, rules, view, 0)
		check(own.active_pokemon.status_conditions.asleep and view.board[0].active.conditions.movement == "asleep",
			"Stellar Wish makes Jirachi asleep")
		check(not game.gsm.effect_processor.can_use_ability(own.active_pokemon, state, 0) and action_keys([ability])[0] not in action_keys(view.legal_actions),
			"Stellar Wish cannot be used twice in a turn")
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Stellar Wish shuffles identically")
		game.dispose()
	print("RUST_STELLAR_WISH_PASS")

func check_beast_ball(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var grass := "CSM1DC_GRA"
	var ball := "CSM1aC_119"
	var beast := "CSM1bC_043"
	var records := {}
	for entry: Dictionary in spec.cards:
		records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[true, true], [true, false], [false, false]]:
		var has_beast: bool = test[0]
		var swap: bool = test[1]
		var prize_uid: String = beast if has_beast else fire
		var basic := {"uid": "CSM1DC_028", "damage": 0, "energy": []}
		var players := [
			{"active": basic, "bench": [], "hand": [ball, ball], "deck": [fire, water],
				"prizes": [fire, null, prize_uid, grass], "discard": []},
			{"active": basic, "bench": [], "hand": [], "deck": [fire, water],
				"prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := Match.new(spec, true)
		game.gsm.register_a_effects(spec)
		game.gsm.random_event_port.configure_seed(0)
		var state := game.gsm.game_state
		state.turn_number = 5
		state.current_player_index = 0
		state.first_player_index = 0
		state.phase = GameState.GamePhase.MAIN
		for side in 2:
			var player := state.players[side]
			var source: Dictionary = players[side]
			player.random_event_port = game.gsm.random_event_port
			player.active_pokemon = make_slot(game, records, source.active, side)
			player.bench.clear()
			player.hand.clear()
			player.deck.clear()
			player.discard_pile.clear()
			for uid: String in source.hand: player.hand.append(CardInstance.create(records[uid], side))
			for uid: String in source.deck: player.deck.append(CardInstance.create(records[uid], side))
			var prizes: Array[CardInstance] = []
			for uid: Variant in source.prizes:
				prizes.append(CardInstance.create(records[water if uid == null else uid], side))
			player.set_prizes(prizes)
			if side == 0:
				player.prizes.erase(player.get_prize_at_slot(1))
				player.prize_layout[1] = null
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := state.players[0]
		check(game.act("declare_trainer", 0, find_hand(own, ball)), "Godot declares Beast Ball")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": ball, "target": null})
		var step: Dictionary = game.interaction.current_step()
		check(step.id == "b_beast_prize" and step.items.size() == int(has_beast), "Godot lists only Ultra Beast prizes")
		check(normalized(view.beast_ball.slots) == normalized(prize_layout_uids(own)), "Beast Ball reveals the same prize slots")
		var available: Array = view.legal_actions.filter(func(action: Dictionary) -> bool:
			return action.kind == "choose_beast_prize" and action.slot != null)
		check(available.size() == int(has_beast) and (not has_beast or int(available[0].slot) == 2),
			"Rust lists the same eligible prize slot")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0] if swap else []),
			"Godot resolves the optional exchange")
		view = native_act(native, 0, {"kind": "choose_beast_prize", "slot": 2 if swap else null})
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Beast Ball shuffles identically")
		check(game.act("declare_trainer", 0, find_hand(own, ball)), "Godot reveals the shuffled prizes")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": ball, "target": null})
		check(normalized(view.beast_ball.slots) == normalized(prize_layout_uids(own)), "shuffled prize positions agree")
		game.dispose()
	print("RUST_BEAST_BALL_PASS")

func check_rotom_dex(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var grass := "CSM1DC_GRA"
	var beast := "CSM1bC_043"
	var ball := "CSM1aC_119"
	var dex := "CSM1DC_265"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[false, false], [true, false], [true, true]]:
		var swap: bool = test[0]
		var take_prize: bool = test[1]
		var players := [
			{"active": {"uid": "CSM1DC_040", "damage": 0, "energy": [fire, fire]}, "bench": [],
				"hand": [ball, dex, ball], "deck": [fire, water, grass, fire],
				"prizes": [fire, null, beast, water, grass], "discard": []},
			{"active": {"uid": "CSM1DC_001", "damage": 10, "energy": []},
				"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		check(game.act("declare_trainer", 0, find_hand(own, ball)), "Godot declares Beast Ball before Rotom Dex")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": ball, "target": null})
		check(game.act("effect_choice", 0, game.interaction.token, null, [0] if swap else []), "Godot resolves the Beast Ball")
		view = native_act(native, 0, {"kind": "choose_beast_prize", "slot": 2 if swap else null})
		if take_prize:
			check(game.act("declare_attack", 0, 0), "Godot knocks out the defender after the prize shuffle")
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			var prize_slot := 0
			while own.get_prize_at_slot(prize_slot) == null: prize_slot += 1
			check(game.act("prize", 0, prize_slot), "Godot takes a shuffled prize")
			view = native_act(native, 0, {"kind": "take_prize", "slot": prize_slot})
			var enemy := game.gsm.game_state.players[1]
			check(game.act("promote", 1, 0, enemy.bench[0]), "Godot promotes the opposing Pokémon")
			view = native_act(native, 1, {"kind": "promote", "bench": 0})
			check(game.act("end", 1), "opponent ends before Rotom Dex")
			view = native_act(native, 1, {"kind": "end"})
		var checkpoint: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var restored: RefCounted = ClassDB.instantiate("PtcgBattle")
		var restored_view := command(restored, {"kind": "restore", "checkpoint": checkpoint.checkpoint})
		check(normalized(restored_view) == normalized(view), "shuffled prize state survives restore")
		check(game.act("declare_trainer", 0, find_hand(own, dex)), "Godot resets the prizes with Rotom Dex")
		var reset := {"kind": "play_trainer", "uid": dex, "target": null}
		view = native_act(native, 0, reset)
		restored_view = native_act(restored, 0, reset)
		check(normalized(restored_view) == normalized(view), "restored prize order resets identically")
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Rotom Dex shuffles the same deck")
		compare_position(game, rules, view, 0)
		check(game.act("declare_trainer", 0, find_hand(own, ball)), "Godot reveals reset prizes with a second Beast Ball")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": ball, "target": null})
		check(normalized(view.beast_ball.slots) == normalized(prize_layout_uids(own)),
			"Rotom Dex uses the original prize order, then compacts the new layout")
		game.dispose()
	print("RUST_ROTOM_DEX_PASS")

func check_duplicate_prize_order(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var grass := "CSM1DC_GRA"
	var beast := "CSM1bC_043"
	var ball := "CSM1aC_119"
	var dex := "CSM1DC_265"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var players := [
		{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [],
			"hand": [ball, ball, ball, dex], "deck": [water, fire, grass, water],
			"prizes": [beast, fire, beast, water, grass], "discard": []},
		{"active": {"uid": "CSM1DC_001", "damage": 0, "energy": []}, "bench": [],
			"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
	]
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
	var game := reference_dealt(initial, records)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
	var own := game.gsm.game_state.players[0]
	check(game.act("declare_trainer", 0, find_hand(own, ball)), "Godot declares the first Beast Ball")
	view = native_act(native, 0, {"kind": "play_trainer", "uid": ball, "target": null})
	check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot shuffles the identical prizes")
	view = native_act(native, 0, {"kind": "choose_beast_prize", "slot": null})
	check(game.act("declare_trainer", 0, find_hand(own, ball)), "Godot declares the second Beast Ball")
	view = native_act(native, 0, {"kind": "play_trainer", "uid": ball, "target": null})
	var cards: Array = game.interaction.current_step().items
	var chosen_slot: int = own.get_prize_layout().find(cards[1])
	check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot swaps the second identical Beast")
	view = native_act(native, 0, {"kind": "choose_beast_prize", "slot": chosen_slot})
	var checkpoint: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
	var restored: RefCounted = ClassDB.instantiate("PtcgBattle")
	var restored_view := command(restored, {"kind": "restore", "checkpoint": checkpoint.checkpoint})
	check(normalized(restored_view) == normalized(view), "duplicate prize identities survive checkpoint replay")
	check(game.act("declare_trainer", 0, find_hand(own, dex)), "Godot resets the duplicate prizes")
	view = native_act(native, 0, {"kind": "play_trainer", "uid": dex, "target": null})
	restored_view = native_act(restored, 0, {"kind": "play_trainer", "uid": dex, "target": null})
	check(normalized(restored_view) == normalized(view), "restored duplicate prizes reset identically")
	check(game.act("declare_trainer", 0, find_hand(own, ball)), "Godot reveals the duplicate-prize reset")
	view = native_act(native, 0, {"kind": "play_trainer", "uid": ball, "target": null})
	check(normalized(view.beast_ball.slots) == normalized(prize_layout_uids(own)),
		"duplicate prize identities preserve their original order across shuffles and swaps")
	game.dispose()
	print("RUST_DUPLICATE_PRIZE_ORDER_PASS")

func prize_layout_uids(player: PlayerState) -> Array:
	return player.get_prize_layout().map(func(card: Variant) -> Variant:
		return card.card_data.get_uid() if card != null else null)

func check_beast_ring(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var ring := "CSM1aC_125"
	var basic := {"uid": "CSM1DC_028", "damage": 0, "energy": []}
	var beast := {"uid": "CSM1bC_043", "damage": 0, "energy": []}
	var records := {}
	for entry: Dictionary in spec.cards:
		records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[2, true], [3, true], [4, true], [5, true], [3, false]]:
		var count: int = test[0]
		var has_beast: bool = test[1]
		var players := [
			{"active": basic, "bench": [beast] if has_beast else [], "hand": [ring],
				"deck": [fire, water, "CSM1DC_001", fire], "prizes": [fire], "discard": []},
			{"active": basic, "bench": [], "hand": [], "deck": [fire, fire],
				"prizes": [], "discard": []},
		]
		for _i in count: players[1].prizes.append(fire)
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := Match.new(spec, true)
		game.gsm.register_a_effects(spec)
		game.gsm.random_event_port.configure_seed(0)
		var state := game.gsm.game_state
		state.turn_number = 5
		state.current_player_index = 0
		state.first_player_index = 0
		state.phase = GameState.GamePhase.MAIN
		for side in 2:
			var player := state.players[side]
			var source: Dictionary = players[side]
			player.random_event_port = game.gsm.random_event_port
			player.active_pokemon = make_slot(game, records, source.active, side)
			player.bench.clear()
			for member: Dictionary in source.bench: player.bench.append(make_slot(game, records, member, side))
			player.hand.clear()
			player.deck.clear()
			player.discard_pile.clear()
			for uid: String in source.hand: player.hand.append(CardInstance.create(records[uid], side))
			for uid: String in source.deck: player.deck.append(CardInstance.create(records[uid], side))
			var prizes: Array[CardInstance] = []
			for uid: String in source.prizes: prizes.append(CardInstance.create(records[uid], side))
			player.set_prizes(prizes)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := state.players[0]
		var ring_card := find_hand(own, ring)
		var play := {"kind": "play_trainer", "uid": ring, "target": null}
		var allowed: bool = count in [3, 4] and has_beast
		check(game.can_train(0, ring_card) == allowed and (play in view.legal_actions) == allowed,
			"Beast Ring agrees on prizes and Ultra Beast eligibility")
		if allowed:
			check(game.act("declare_trainer", 0, ring_card), "Godot declares Beast Ring")
			view = native_act(native, 0, play)
			var step: Dictionary = game.interaction.current_step()
			var items: Array = step.items
			var indices := items.map(func(card: CardInstance) -> int: return own.deck.find(card))
			check(normalized(view.zone.eligible) == normalized(indices), "Beast Ring finds basic Energy")
			var selected := [0, 1] if count == 3 else []
			check(game.act("effect_choice", 0, game.interaction.token, null, selected), "Godot selects up to two Energy")
			for index: int in selected:
				view = native_act(native, 0, {"kind": "select_zone", "index": indices[index]})
			view = native_act(native, 0, {"kind": "confirm_zone"})
			if not selected.is_empty():
				step = game.interaction.current_step()
				check(step.id == "a_zone_target" and step.items == [own.bench[0]], "only Ultra Beast is a recipient")
				check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot attaches Energy to the Ultra Beast")
				view = native_act(native, 0, {"kind": "assign_zone", "target": {"kind": "bench", "index": 0}})
			compare_position(game, rules, view, 0)
			check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Beast Ring shuffles identically")
		game.dispose()
	print("RUST_BEAST_RING_PASS")

func check_zinnia(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var psychic := "CSM1DC_PSY"
	var zinnia := "CSM1DC_298"
	var dragon := "CSM1DC_202"
	var entei := "CSM1aC_013"
	var double := "CSM1DC_324"
	var active := {"kind": "active"}
	var decks := [["CSM1DC_001", dragon, zinnia, fire, psychic], [entei, double, fire]]
	for deck: Array in decks:
		while deck.size() < 60: deck.append(fire)
	var initial := {"first_side": 0, "ordered_decks": decks}
	var game := reference_opening(initial)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
	var state := game.gsm.game_state
	var own := state.players[0]
	var enemy := state.players[1]
	for entry: Array in [["lead", "CSM1DC_001"], ["reserve", dragon]]:
		check(game.act(entry[0], 0, find_hand(own, entry[1])), "Godot places Zinnia's Pokémon")
		view = native_act(native, 0, {"kind": "lead" if entry[0] == "lead" else "bench", "uid": entry[1]})
	view = native_act(native, 0, {"kind": "ready"})
	check(game.act("lead", 1, find_hand(enemy, entei)), "Godot places Entei GX")
	view = native_act(native, 1, {"kind": "lead", "uid": entei})
	check(game.act("ready", 1), "Godot starts the knockout fixture")
	view = native_act(native, 1, {"kind": "ready"})
	check(game.act("end", 0), "first player ends")
	view = native_act(native, 0, {"kind": "end"})
	check(game.act("attach", 1, find_hand(enemy, double), enemy.active_pokemon), "Entei attaches Double Colorless")
	view = native_act(native, 1, {"kind": "attach", "uid": double, "target": active})
	check(game.act("end", 1), "opponent ends")
	view = native_act(native, 1, {"kind": "end"})
	check(not game.can_train(0, find_hand(own, zinnia)) and not {"kind": "play_trainer", "uid": zinnia, "target": null} in view.legal_actions,
		"Zinnia is unavailable before an opposing-turn knockout")
	check(game.act("end", 0), "player ends without a knockout")
	view = native_act(native, 0, {"kind": "end"})
	check(game.act("attach", 1, find_hand(enemy, fire), enemy.active_pokemon), "Entei pays its attack cost")
	view = native_act(native, 1, {"kind": "attach", "uid": fire, "target": active})
	check(game.act("declare_attack", 1, 0), "Entei knocks out the Grass Pokémon")
	view = native_act(native, 1, {"kind": "attack", "index": 0, "target": active})
	check(game.act("prize", 1, 0), "opponent takes a prize")
	view = native_act(native, 1, {"kind": "take_prize", "slot": 0})
	check(game.act("promote", 0, 0, own.bench[0]), "Kyurem is promoted")
	view = native_act(native, 0, {"kind": "promote", "bench": 0})
	compare_position(game, rules, view, 0)
	check(game.act("declare_trainer", 0, find_hand(own, zinnia)), "Godot allows Zinnia after the knockout")
	view = native_act(native, 0, {"kind": "play_trainer", "uid": zinnia, "target": null})
	var step: Dictionary = game.interaction.current_step()
	var items: Array = step.items
	var eligible: Array = items.map(func(card: CardInstance) -> int: return own.hand.find(card))
	check(normalized(view.zone.eligible) == normalized(eligible), "Zinnia finds the same basic Energy")
	check(game.act("effect_choice", 0, game.interaction.token, null, [0, 1]), "Godot selects two Energy cards")
	view = native_act(native, 0, {"kind": "select_zone", "index": eligible[0]})
	view = native_act(native, 0, {"kind": "select_zone", "index": eligible[1]})
	view = native_act(native, 0, {"kind": "confirm_zone"})
	step = game.interaction.current_step()
	check(step.id == "a_zone_target" and game.act("effect_choice", 0, game.interaction.token, null, [0]),
		"Godot attaches both Energy cards to the Dragon Pokémon")
	view = native_act(native, 0, {"kind": "assign_zone", "target": active})
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_ZINNIA_PASS")

func check_energy_recycler(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var shellos := "CSM1DC_066"
	var recycler := "CSM1DC_231"
	for mode in 2:
		var decks := [[shellos, "CSM1DC_001", recycler, fire], ["CSM1DC_028"]]
		for deck: Array in decks:
			while deck.size() < 60: deck.append(fire)
		var initial := {"first_side": 0, "ordered_decks": decks}
		var game := reference_opening(initial)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var state := game.gsm.game_state
		var own := state.players[0]
		var enemy := state.players[1]
		for entry: Array in [["lead", shellos], ["reserve", "CSM1DC_001"]]:
			check(game.act(entry[0], 0, find_hand(own, entry[1])), "Godot places Recycler Pokémon")
			view = native_act(native, 0, {"kind": "lead" if entry[0] == "lead" else "bench", "uid": entry[1]})
		view = native_act(native, 0, {"kind": "ready"})
		check(game.act("lead", 1, find_hand(enemy, "CSM1DC_028")), "Godot places Recycler's opponent")
		view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_028"})
		check(game.act("ready", 1), "Godot starts Recycler's fixture")
		view = native_act(native, 1, {"kind": "ready"})
		check(game.act("attach", 0, find_hand(own, fire), own.active_pokemon), "Godot attaches Energy")
		view = native_act(native, 0, {"kind": "attach", "uid": fire, "target": {"kind": "active"}})
		check(game.act("retreat", 0, 0, own.bench[0], [0]), "Godot discards Energy to retreat")
		view = native_act(native, 0, {"kind": "retreat", "bench": 0, "energy": [0]})
		check(game.act("declare_trainer", 0, find_hand(own, recycler)), "Godot declares Energy Recycler")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": recycler, "target": null})
		check(game.interaction.current_step().id == "b_trainer_mode" and view.phase.kind == "trainer_mode",
			"both engines offer Recycler's two modes")
		check(game.act("effect_choice", 0, game.interaction.token, null, [mode]), "Godot chooses Recycler mode")
		view = native_act(native, 0, {"kind": "choose_trainer_mode", "mode": mode})
		var step: Dictionary = game.interaction.current_step()
		var items: Array = step.items
		var eligible: Array = items.map(func(card: CardInstance) -> int: return own.discard_pile.find(card))
		check(normalized(view.zone.eligible) == normalized(eligible) and int(view.zone.min) == 1,
			"both modes require the available discarded Energy")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects discarded Energy")
		view = native_act(native, 0, {"kind": "select_zone", "index": eligible[0]})
		view = native_act(native, 0, {"kind": "confirm_zone"})
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Recycler's shuffle agrees")
		game.dispose()
	print("RUST_ENERGY_RECYCLER_PASS")

func check_tate_liza(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var supporter := "CSM1DC_300"
	for mode in 2:
		var decks := [["CSM1DC_028", "CSM1DC_001", supporter], ["CSM1DC_028"]]
		for deck: Array in decks:
			while deck.size() < 60: deck.append(fire)
		var initial := {"first_side": 0, "ordered_decks": decks}
		var game := reference_opening(initial)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var state := game.gsm.game_state
		var own := state.players[0]
		var enemy := state.players[1]
		for entry: Array in [["lead", "CSM1DC_028"], ["reserve", "CSM1DC_001"]]:
			check(game.act(entry[0], 0, find_hand(own, entry[1])), "Godot places Tate & Liza's Pokémon")
			view = native_act(native, 0, {"kind": "lead" if entry[0] == "lead" else "bench", "uid": entry[1]})
		view = native_act(native, 0, {"kind": "ready"})
		check(game.act("lead", 1, find_hand(enemy, "CSM1DC_028")), "Godot places Tate & Liza's opponent")
		view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_028"})
		check(game.act("ready", 1), "Godot starts Tate & Liza's fixture")
		view = native_act(native, 1, {"kind": "ready"})
		for side in 2:
			check(game.act("end", side), "Godot advances to the supporter's turn")
			view = native_act(native, side, {"kind": "end"})
		check(game.act("declare_trainer", 0, find_hand(own, supporter)), "Godot declares Tate & Liza")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": supporter, "target": null})
		check(game.interaction.current_step().id == "b_trainer_mode" and view.phase.kind == "trainer_mode",
			"both engines offer Tate & Liza's modes")
		check(game.act("effect_choice", 0, game.interaction.token, null, [mode]), "Godot chooses the supporter mode")
		view = native_act(native, 0, {"kind": "choose_trainer_mode", "mode": mode})
		if mode == 1:
			check(game.interaction.current_step().id == "a_switch_0" and view.phase.kind == "trainer_switch",
				"both engines request a replacement Pokémon")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses a replacement")
			view = native_act(native, 0, {"kind": "choose_trainer_bench", "bench": 0})
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "supporter shuffle agrees")
		game.dispose()
	print("RUST_TATE_LIZA_PASS")

func check_rescue_stretcher(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var item := "CSM1DC_264"
	var records := {}
	for entry: Dictionary in spec.cards:
		records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode in 2:
		var players := [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [item],
				"deck": [fire, fire, fire, fire], "prizes": [fire, fire], "discard": ["CSM1DC_001", fire, "CSM1DC_004"]},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]
		var game := Match.new(spec, true)
		game.gsm.register_a_effects(spec)
		game.gsm.random_event_port.configure_seed(0)
		var state := game.gsm.game_state
		state.turn_number = 5
		state.current_player_index = 0
		state.first_player_index = 0
		state.phase = GameState.GamePhase.MAIN
		for side in 2:
			var player := state.players[side]
			var source: Dictionary = players[side]
			player.random_event_port = game.gsm.random_event_port
			player.active_pokemon = make_slot(game, records, source.active, side)
			player.bench.clear()
			player.hand.clear()
			player.deck.clear()
			player.discard_pile.clear()
			for uid: String in source.hand: player.hand.append(CardInstance.create(records[uid], side))
			for uid: String in source.deck: player.deck.append(CardInstance.create(records[uid], side))
			for uid: String in source.discard: player.discard_pile.append(CardInstance.create(records[uid], side))
			var prizes: Array[CardInstance] = []
			for uid: String in source.prizes: prizes.append(CardInstance.create(records[uid], side))
			player.set_prizes(prizes)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules,
			"initial": {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}}})
		var own := state.players[0]
		for attempt in 2:
			check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot declares Rescue Stretcher")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": item, "target": null})
			check(game.interaction.current_step().id == "a_stretcher_mode" and view.phase.kind == "trainer_mode",
				"both offer the Pokémon recovery modes")
			if attempt == 0:
				check(game.act("cancel_effect", 0, game.interaction.token), "Godot can cancel the recovery mode")
				view = native_act(native, 0, {"kind": "cancel_trainer"})
				compare_position(game, rules, view, 0)
				continue
			check(game.act("effect_choice", 0, game.interaction.token, null, [mode]), "Godot selects a recovery mode")
			view = native_act(native, 0, {"kind": "choose_trainer_mode", "mode": mode})
			var items: Array = game.interaction.current_step().items
			var eligible: Array = items.map(func(card: CardInstance) -> int: return own.discard_pile.find(card))
			check(normalized(view.zone.eligible) == normalized(eligible), "both find the discarded Pokémon")
			var choices := [0] if mode == 0 else [0, 1]
			for index: int in choices:
				view = native_act(native, 0, {"kind": "select_zone", "index": eligible[index]})
			check(game.act("effect_choice", 0, game.interaction.token, null, choices), "Godot recovers the Pokémon")
			view = native_act(native, 0, {"kind": "confirm_zone"})
			compare_position(game, rules, view, 0)
			check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "recovery shuffle agrees")
		game.dispose()
	print("RUST_RESCUE_STRETCHER_PASS")

func check_discard_draw_supporters(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	for supporter: String in ["CSM1DC_279", "CSM1DC_304", "CSM1DC_307"]:
		var decks := [["CSM1DC_028", supporter], ["CSM1DC_001"]]
		for deck: Array in decks:
			while deck.size() < 60: deck.append(fire)
		var initial := {"first_side": 0, "ordered_decks": decks}
		var game := reference_opening(initial)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var state := game.gsm.game_state
		var own := state.players[0]
		var enemy := state.players[1]
		check(game.act("lead", 0, find_hand(own, "CSM1DC_028")), "Godot places draw supporter's Pokémon")
		view = native_act(native, 0, {"kind": "lead", "uid": "CSM1DC_028"})
		view = native_act(native, 0, {"kind": "ready"})
		check(game.act("lead", 1, find_hand(enemy, "CSM1DC_001")), "Godot places the opponent")
		view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_001"})
		check(game.act("ready", 1), "Godot starts the supporter fixture")
		view = native_act(native, 1, {"kind": "ready"})
		for side in 2:
			check(game.act("end", side), "Godot advances to the supporter's turn")
			view = native_act(native, side, {"kind": "end"})
		check(game.act("declare_trainer", 0, find_hand(own, supporter)), "Godot declares the draw supporter")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": supporter, "target": null})
		var step: Dictionary = game.interaction.current_step()
		var items: Array = step.items
		var eligible: Array = items.map(func(card: CardInstance) -> int: return own.hand.find(card))
		check(normalized(view.zone.eligible) == normalized(eligible), "both exclude the supporter from its discard choice")
		var count := 4 if supporter == "CSM1DC_279" else (1 if supporter == "CSM1DC_307" else 2)
		var choices := []
		for index in count:
			choices.append(index)
			view = native_act(native, 0, {"kind": "select_zone", "index": eligible[index]})
		check(game.act("effect_choice", 0, game.interaction.token, null, choices), "Godot discards the chosen cards")
		view = native_act(native, 0, {"kind": "confirm_zone"})
		compare_position(game, rules, view, 0)
		check(own.hand.size() == (5 if supporter == "CSM1DC_279" else 9), "supporter draws the correct number")
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "supporter's shuffle agrees")
		game.dispose()
	print("RUST_DISCARD_DRAW_SUPPORTERS_PASS")

func check_healing_rules(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var records := {}
	for entry: Dictionary in spec.cards:
		records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for scenario: Array in [["CSM1DC_238", 30, []], ["CSM1DC_238", 40, []], ["CSM1DC_292", 40, [grass]]]:
		var uid: String = scenario[0]
		var damage: int = scenario[1]
		var energy: Array = scenario[2]
		var players := [
			{"active": {"uid": "CSM1DC_028", "damage": damage, "energy": energy}, "bench": [],
				"hand": [uid], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_001", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]
		var game := Match.new(spec, true)
		game.gsm.register_a_effects(spec)
		var state := game.gsm.game_state
		state.turn_number = 5
		state.current_player_index = 0
		state.first_player_index = 0
		state.phase = GameState.GamePhase.MAIN
		for side in 2:
			var player := state.players[side]
			var source: Dictionary = players[side]
			player.active_pokemon = make_slot(game, records, source.active, side)
			player.bench.clear()
			player.hand.clear()
			player.deck.clear()
			player.discard_pile.clear()
			for held: String in source.hand: player.hand.append(CardInstance.create(records[held], side))
			for held: String in source.deck: player.deck.append(CardInstance.create(records[held], side))
			var prizes: Array[CardInstance] = []
			for held: String in source.prizes: prizes.append(CardInstance.create(records[held], side))
			player.set_prizes(prizes)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules,
			"initial": {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}}})
		var source := find_hand(state.players[0], uid)
		var action := {"kind": "play_trainer", "uid": uid, "target": {"kind": "active"}}
		if damage == 30:
			check(not game.can_train(0, source) and not action in view.legal_actions, "both reject the potion above 30 remaining HP")
		else:
			check(game.act("declare_trainer", 0, source), "Godot declares the healing card")
			check(game.interaction.current_step().id == "a_heal_target", "Godot asks for a healing target")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot heals the selected Pokémon")
			view = native_act(native, 0, action)
			compare_position(game, rules, view, 0)
			check(int(view.board[0].active.damage) == 0, "the healing card removes all fixture damage")
		game.dispose()
	print("RUST_HEALING_RULES_PASS")

func check_lana(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var lana := "CSM1DC_286"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for allowed: bool in [false, true]:
		var players := [
			{"active": {"uid": "CSM1DC_210", "damage": 80, "energy": [water] if allowed else [fire]},
				"bench": [{"uid": "CSM1DC_001", "damage": 20, "energy": [water] if allowed else [fire]},
					{"uid": "CSM1DC_028", "damage": 40, "energy": [fire]},
					{"uid": "CSM1DC_001", "damage": 0, "energy": [water]}],
				"hand": [lana, "CSM1DC_295"], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		check(game.can_train(0, find_hand(own, lana)) == allowed, "Lana requires damage on a Water Energy holder")
		compare_position(game, rules, view, 0)
		if allowed:
			check(game.act("declare_trainer", 0, find_hand(own, lana)), "Godot plays Lana")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": lana, "target": null})
			check(own.active_pokemon.damage_counters == 30 and own.bench[0].damage_counters == 0
				and own.bench[1].damage_counters == 40, "Lana heals every Water Energy holder by up to 50")
			compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_LANA_PASS")

func check_kahili(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var supporter := "CSM1DC_277"
	var heads := 0
	var tails := 0
	for seed_value in [0, 1, 2, 3, 4, 5]:
		var decks := [["CSM1DC_028", supporter, "CSM1DC_295"], ["CSM1DC_001"]]
		for deck: Array in decks:
			while deck.size() < 60: deck.append(fire)
		var initial := {"first_side": 0, "ordered_decks": decks, "seed": seed_value}
		var game := reference_opening(initial)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var state := game.gsm.game_state
		var own := state.players[0]
		var enemy := state.players[1]
		check(game.act("lead", 0, find_hand(own, "CSM1DC_028")), "Godot places Kahili's Pokémon")
		view = native_act(native, 0, {"kind": "lead", "uid": "CSM1DC_028"})
		view = native_act(native, 0, {"kind": "ready"})
		check(game.act("lead", 1, find_hand(enemy, "CSM1DC_001")) and game.act("ready", 1), "Godot begins Kahili's fixture")
		view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_001"})
		view = native_act(native, 1, {"kind": "ready"})
		for side in 2:
			check(game.act("end", side), "Godot advances to Kahili's turn")
			view = native_act(native, side, {"kind": "end"})
		var hand_before := own.hand.size()
		check(game.act("declare_trainer", 0, find_hand(own, supporter)), "Godot plays Kahili")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": supporter, "target": null})
		var returned := find_hand(own, supporter) != null
		if returned: heads += 1
		else: tails += 1
		check(own.hand.size() == hand_before + (2 if returned else 1), "Kahili draws two and returns only on heads")
		check(not game.can_train(0, find_hand(own, "CSM1DC_295")), "Kahili consumes the Supporter use even on heads")
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Kahili uses the same coin stream")
		compare_position(game, rules, view, 0)
		game.dispose()
	check(heads > 0 and tails > 0, "Kahili exercises both coin outcomes")
	print("RUST_KAHILI_PASS")

func check_tv_reporter(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var supporter := "CSM1DC_291"
	for from_deck in [false, true]:
		var decks := [["CSM1DC_028", supporter, "CSM1DC_GRA"], ["CSM1DC_001"]]
		for deck: Array in decks:
			while deck.size() < 60: deck.append(fire)
		decks[0][15] = "CSM1DC_GRA"
		decks[0][16] = "CSM1DC_WAT"
		var initial := {"first_side": 0, "ordered_decks": decks}
		var game := reference_opening(initial)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var state := game.gsm.game_state
		var own := state.players[0]
		var enemy := state.players[1]
		check(game.act("lead", 0, find_hand(own, "CSM1DC_028")), "Godot places TV reporter's Pokémon")
		view = native_act(native, 0, {"kind": "lead", "uid": "CSM1DC_028"})
		view = native_act(native, 0, {"kind": "ready"})
		check(game.act("lead", 1, find_hand(enemy, "CSM1DC_001")), "Godot places the opponent")
		view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_001"})
		check(game.act("ready", 1), "Godot starts the TV reporter fixture")
		view = native_act(native, 1, {"kind": "ready"})
		for side in 2:
			check(game.act("end", side), "Godot advances to TV reporter's turn")
			view = native_act(native, side, {"kind": "end"})
		check(game.act("declare_trainer", 0, find_hand(own, supporter)), "Godot declares TV reporter")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": supporter, "target": null})
		var step: Dictionary = game.interaction.current_step()
		var items: Array = step.items
		var top: Array = own.deck.slice(0, 3).map(func(card: CardInstance) -> String: return card.card_data.get_uid())
		check(step.id == "b_tv_discard" and normalized(view.tv.top) == normalized(top), "both expose the next three cards")
		var chosen := own.hand.size() if from_deck else 0
		var index: int = own.deck.find(items[chosen]) if from_deck else own.hand.find(items[chosen])
		check(game.act("effect_choice", 0, game.interaction.token, null, [chosen]), "Godot discards the chosen card after drawing")
		view = native_act(native, 0, {"kind": "choose_tv_discard", "source": "deck_top" if from_deck else "hand", "index": index})
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_TV_REPORTER_PASS")

func check_mars(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var supporter := "CSM1DC_303"
	var decks := [["CSM1DC_028", supporter], ["CSM1DC_001", "CSM1DC_GRA"]]
	for deck: Array in decks:
		while deck.size() < 60: deck.append(fire)
	var initial := {"first_side": 0, "ordered_decks": decks}
	var game := reference_opening(initial)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
	var state := game.gsm.game_state
	var own := state.players[0]
	var enemy := state.players[1]
	check(game.act("lead", 0, find_hand(own, "CSM1DC_028")), "Godot places Mars's Pokémon")
	view = native_act(native, 0, {"kind": "lead", "uid": "CSM1DC_028"})
	view = native_act(native, 0, {"kind": "ready"})
	check(game.act("lead", 1, find_hand(enemy, "CSM1DC_001")), "Godot places Mars's opponent")
	view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_001"})
	check(game.act("ready", 1), "Godot starts Mars's fixture")
	view = native_act(native, 1, {"kind": "ready"})
	for side in 2:
		check(game.act("end", side), "Godot advances to Mars's turn")
		view = native_act(native, side, {"kind": "end"})
	check(game.act("declare_trainer", 0, find_hand(own, supporter)), "Godot declares Mars")
	view = native_act(native, 0, {"kind": "play_trainer", "uid": supporter, "target": null})
	var step: Dictionary = game.interaction.current_step()
	check(step.id == "a_hand_cards" and step.visible_scope == "opponent_hand_hidden"
		and view.phase.kind == "trainer_opponent_hand" and not view.has("zone") and not view.has("tv"),
		"neither choice reveals the opponent's hidden cards")
	check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses a hidden card")
	view = native_act(native, 0, {"kind": "choose_opponent_hand", "index": 0})
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_MARS_PASS")

func check_switch_trainers(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	for uid: String in ["CSM1DC_225", "CSM1DC_281"]:
		var decks := [["CSM1DC_028", "CSM1DC_001", uid], ["CSM1DC_028", "CSM1DC_001"]]
		for deck: Array in decks:
			while deck.size() < 60: deck.append(fire)
		var initial := {"first_side": 0, "ordered_decks": decks}
		var game := reference_opening(initial)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var state := game.gsm.game_state
		for side in 2:
			var player := state.players[side]
			for entry: Array in [["lead", "CSM1DC_028"], ["reserve", "CSM1DC_001"]]:
				check(game.act(entry[0], side, find_hand(player, entry[1])), "Godot places switching fixture Pokémon")
				view = native_act(native, side, {"kind": "lead" if entry[0] == "lead" else "bench", "uid": entry[1]})
			if side == 1: check(game.act("ready", side), "Godot starts switching fixture")
			view = native_act(native, side, {"kind": "ready"})
		for side in 2:
			check(game.act("end", side), "Godot advances to the trainer's turn")
			view = native_act(native, side, {"kind": "end"})
		for attempt in 2:
			check(game.act("declare_trainer", 0, find_hand(state.players[0], uid)), "Godot declares the switching trainer")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": uid, "target": null})
			var chooser: int = game.interaction.chooser()
			check(int(view.actor) == chooser and chooser == (1 if uid == "CSM1DC_225" else 0),
				"the intended player chooses the opponent's replacement")
			if attempt == 0:
				check(game.act("cancel_effect", chooser, game.interaction.token), "Godot can cancel the first switch choice")
				view = native_act(native, chooser, {"kind": "cancel_trainer"})
				compare_position(game, rules, view, 0)
				continue
			check(game.act("effect_choice", chooser, game.interaction.token, null, [0]), "Godot selects the opposing replacement")
			view = native_act(native, chooser, {"kind": "choose_switch_bench", "bench": 0})
			check(int(view.actor) == 0 and game.interaction.chooser() == 0 and not game.interaction.can_cancel(),
				"the trainer owner selects their replacement without cancelling")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the owner's replacement")
			view = native_act(native, 0, {"kind": "choose_switch_bench", "bench": 0})
			compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_SWITCH_TRAINERS_PASS")

func check_water_switch(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var item := "CSM1DC_227"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [["CSM1DC_066", true, true], ["CSM1DC_028", true, false], ["CSM1DC_066", false, false]]:
		var players := [
			{"active": {"uid": test[0], "damage": 40, "energy": []},
				"bench": [{"uid": "CSM1DC_001", "damage": 0, "energy": []},
					{"uid": "CSM1DC_028", "damage": 0, "energy": []}] if test[1] else [],
				"hand": [item], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		check(game.can_train(0, find_hand(own, item)) == test[2], "Water switch requires an active Water Pokémon and a bench")
		compare_position(game, rules, view, 0)
		if test[2]:
			for attempt in 2:
				check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot declares the Water switch")
				view = native_act(native, 0, {"kind": "play_trainer", "uid": item, "target": null})
				if attempt == 0:
					check(game.act("cancel_effect", 0, game.interaction.token), "Godot can cancel the Water switch")
					view = native_act(native, 0, {"kind": "cancel_trainer"})
					compare_position(game, rules, view, 0)
				else:
					check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot chooses its replacement")
					view = native_act(native, 0, {"kind": "choose_switch_bench", "bench": 1})
					check(own.bench.back().damage_counters == 10, "the outgoing Water Pokémon heals 30")
					compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_WATER_SWITCH_PASS")

func check_energy_switch(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var double := "CSM1DC_324"
	var item := "CSM1DC_232"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[[fire, double], true, true], [[double], true, false], [[fire], false, false]]:
		var players := [
			{"active": {"uid": "CSM1DC_209", "damage": 0, "energy": test[0]},
				"bench": [{"uid": "CSM1cC_101", "damage": 20, "energy": [water]},
					{"uid": "CSM1DC_001", "damage": 0, "energy": []}] if test[1] else [],
				"hand": [item], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		# The second fixture has another basic Energy on Eevee, so the item is still playable.
		if test[1] and not test[2]: players[0].bench[0].energy = [double]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		check(game.can_train(0, find_hand(own, item)) == test[2], "Energy Switch needs basic Energy and another Pokémon")
		compare_position(game, rules, view, 0)
		if test[2]:
			var action := {"kind": "move_energy", "item": item, "source": {"kind": "active"},
				"index": 0, "target": {"kind": "bench", "index": 0}}
			check(action_keys(view.legal_actions).has(normalized(action)), "Energy Switch exposes the intended basic Energy transfer")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var restored: RefCounted = ClassDB.instantiate("PtcgBattle")
			var restored_view := command(restored, {"kind": "restore", "checkpoint": saved.checkpoint})
			var illegal := {"kind": "move_energy", "item": item, "source": {"kind": "active"},
				"index": 1, "target": {"kind": "bench", "index": 0}}
			var rejected: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "act", "side": 0, "action": illegal})))
			check(rejected.status == "error" and normalized(command(native, {"kind": "position"})) == normalized(view),
				"special Energy is rejected without changing the battle")
			check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot declares Energy Switch")
			var step: Dictionary = game.interaction.current_step()
			var source_index: int = step.source_items.find(own.active_pokemon.attached_energy[0])
			var target_index: int = step.target_items.find(own.bench[0])
			check(game.act("effect_choice", 0, game.interaction.token, null, [[source_index, target_index]]), "Godot moves basic Energy to Eevee")
			view = native_act(native, 0, action)
			restored_view = native_act(restored, 0, action)
			check(normalized(restored_view) == normalized(view), "Energy Switch resolves identically after restoring")
			check(game.interaction == null and view.phase.kind == "main" and own.bench[0].damage_counters == 20,
				"moving Energy does not trigger hand-attachment healing or evolution")
			compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_ENERGY_SWITCH_PASS")

func check_rainbow_brush(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var double := "CSM1DC_324"
	var item := "CSM1DC_263"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[double, true, 1], [fire, true, 0], [double, false, -1], ["", true, -1]]:
		var players := [
			{"active": {"uid": "CSM1cC_101", "damage": 20, "energy": [] if test[0] == "" else [test[0]]}, "bench": [],
				"hand": [item], "deck": [double, water, fire] if test[1] else [double], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		check(game.can_train(0, find_hand(own, item)) == (test[2] >= 0), "Rainbow Brush requires attached Energy and a basic Energy in the deck")
		compare_position(game, rules, view, 0)
		if test[2] < 0:
			game.dispose()
			continue
		check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot declares Rainbow Brush")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": item, "target": null})
		check(view.phase.kind == "brush_energy" and game.interaction.can_cancel(), "attached Energy choice is cancellable")
		check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels Rainbow Brush")
		view = native_act(native, 0, {"kind": "cancel_trainer"})
		compare_position(game, rules, view, 0)
		check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot redeclares Rainbow Brush")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": item, "target": null})
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the attached Energy card")
		view = native_act(native, 0, {"kind": "choose_brush_energy", "source": {"kind": "active"}, "index": 0})
		var step: Dictionary = game.interaction.current_step()
		check(step.id == "b_exchange_new" and not game.interaction.can_cancel() and int(step.min_select) == 0,
			"the private deck search allows an empty result without cancelling")
		check(view.brush.deck == [double, water, fire] and normalized(view.brush.eligible) == normalized([1, 2]), "Rainbow Brush exposes only basic Energy choices in deck order")
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var restored: RefCounted = ClassDB.instantiate("PtcgBattle")
		var restored_view := command(restored, {"kind": "restore", "checkpoint": saved.checkpoint})
		check(normalized(restored_view) == normalized(view), "Rainbow Brush restores the selected attached Energy")
		var selected: Array = [0] if test[2] == 1 else []
		check(game.act("effect_choice", 0, game.interaction.token, null, selected), "Godot confirms Rainbow Brush search")
		var action := {"kind": "choose_brush_replacement", "index": 1 if test[2] == 1 else null}
		view = native_act(native, 0, action)
		restored_view = native_act(restored, 0, action)
		check(normalized(restored_view) == normalized(view), "Rainbow Brush shuffle replays identically")
		check(own.active_pokemon.damage_counters == 20 and game.interaction == null, "an exchange does not trigger hand attachment healing or evolution")
		check(own.active_pokemon.attached_energy[0].card_data.get_uid() == (water if test[2] == 1 else fire), "Rainbow Brush replaces the selected physical Energy")
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "Rainbow Brush consumes the same shuffle events even with an empty search")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_RAINBOW_BRUSH_PASS")

func check_bewear_gx(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var double := "CSM1DC_324"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for has_bench: bool in [true, false]:
		var players := [
			{"active": {"uid": "CSM1cC_115", "damage": 0, "energy": [double, double]}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_100", "damage": 0, "energy": [fire], "tool": "CSM1aC_133"},
				"bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}] if has_bench else [],
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		game.gsm.game_state.players[1].active_pokemon.attached_tool = CardInstance.create(records["CSM1aC_133"], 1)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		check(game.act("declare_attack", 0, 2), "Godot uses Big Throw GX")
		view = native_act(native, 0, {"kind": "attack", "index": 2, "target": {"kind": "active"}})
		check(view.board[0].prizes_remaining == 2 and view.board[1].discard == ["CSM1DC_100", fire, "CSM1aC_133"],
			"Big Throw GX discards the Pokémon and attachments without taking prizes or triggering Spell Tag")
		check(view.gx_used == [true, false], "Big Throw GX consumes the GX attack")
		compare_position(game, rules, view, 0)
		if has_bench:
			check(view.phase.kind == "promote" and view.actor == 1, "the opponent chooses the replacement")
			check(game.act("promote", 1, 0, game.gsm.game_state.players[1].bench[0]), "Godot promotes after a direct discard")
			view = native_act(native, 1, {"kind": "promote", "bench": 0})
			compare_position(game, rules, view, 0)
		else:
			check(view.phase.kind == "won" and view.phase.reason == "no_pokemon", "discarding the last Pokémon ends the game")
		game.dispose()
	print("RUST_BEWEAR_GX_PASS")

func check_spell_tag(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var double := "CSM1DC_324"
	var tag := "CSM1aC_133"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[true, false, false], [false, false, false], [true, true, false], [true, false, true]]:
		var psychic: bool = test[0]
		var goggles: bool = test[1]
		var counter_knockout: bool = test[2]
		var players := [
			{"active": {"uid": "CSM1DC_169" if goggles else "CSM1cC_115", "damage": 0,
				"energy": ["CSM1DC_MET", "CSM1DC_MET", double] if goggles else [double, double]},
				"bench": [{"uid": "CSM1DC_028", "damage": 40 if counter_knockout else 0, "energy": []}],
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_100" if psychic else "CSM1DC_028", "damage": 0, "energy": [], "tool": tag},
				"bench": [{"uid": "CSM1DC_001", "damage": 0, "energy": []}],
				"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		if goggles: players[0].active.tool = "CSM1aC_135"
		var game := reference_dealt(initial, records)
		game.gsm.game_state.players[1].active_pokemon.attached_tool = CardInstance.create(records[tag], 1)
		if goggles: game.gsm.game_state.players[0].active_pokemon.attached_tool = CardInstance.create(records["CSM1aC_135"], 0)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var attack_index := 1 if goggles else 0
		check(game.act("declare_attack", 0, attack_index), "Godot attacks the Spell Tag holder")
		view = native_act(native, 0, {"kind": "attack", "index": attack_index, "target": {"kind": "active"}})
		if psychic:
			check(game.interaction != null and game.interaction.current_step().id == "b_spell_counters"
				and int(view.actor) == 1 and view.phase.kind == "spell_counters", "the Psychic holder's owner allocates four counters before prizes")
			view = native_act(native, 1, {"kind": "place_spell_counter", "target": {"kind": "active"}})
			view = native_act(native, 1, {"kind": "place_spell_counter", "target": {"kind": "bench", "index": 0}})
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var restored: RefCounted = ClassDB.instantiate("PtcgBattle")
			var restored_view := command(restored, {"kind": "restore", "checkpoint": saved.checkpoint})
			check(normalized(restored_view) == normalized(view), "Spell Tag restores a partial counter allocation")
			check(game.act("effect_choice", 1, game.interaction.token, null, [[0, 1], [1, 3]]), "Godot splits four counters across active and bench")
			for _counter in 2:
				var action := {"kind": "place_spell_counter", "target": {"kind": "bench", "index": 0}}
				view = native_act(native, 1, action)
				restored_view = native_act(restored, 1, action)
			check(normalized(restored_view) == normalized(view), "restored Spell Tag finishes identically")
			check(view.board[0].active.damage == (0 if goggles else 10) and view.board[0].bench[0].damage == (70 if counter_knockout else 30),
				"Spell Tag places counters without weakness and respects Metal Goggles")
		else:
			check(game.interaction == null and view.phase.kind == "take_prize", "a non Psychic holder does not trigger Spell Tag")
		compare_position(game, rules, view, 0)
		if counter_knockout:
			check(game.act("prize", 0, 0), "Godot takes the prize for the Spell Tag holder")
			view = native_act(native, 0, {"kind": "take_prize", "slot": 0})
			compare_position(game, rules, view, 0)
		game.dispose()
	# Checkup damage does not qualify as an attack damage knockout.
	var players := [
		{"active": {"uid": "CSM1cC_101", "damage": 0, "energy": [fire]}, "bench": [],
			"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		{"active": {"uid": "CSM1DC_100", "damage": 60, "energy": [], "tool": tag, "conditions": {"poisoned": true}},
			"bench": [{"uid": "CSM1DC_001", "damage": 0, "energy": []}],
			"hand": [], "deck": [fire, fire], "prizes": [fire, fire], "discard": []},
	]
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
	var game := reference_dealt(initial, records)
	game.gsm.game_state.players[1].active_pokemon.attached_tool = CardInstance.create(records[tag], 1)
	game.gsm.game_state.players[1].active_pokemon.set_status("poisoned", true)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
	check(game.act("declare_attack", 0, 0), "Godot uses a draw attack before poison checkup")
	view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
	check(game.interaction == null and view.phase.kind == "take_prize" and view.board[0].active.damage == 0,
		"a poison knockout does not trigger Spell Tag")
	compare_position(game, rules, view, 0)
	game.dispose()
	print("RUST_SPELL_TAG_PASS")

func check_multi_switch(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var double := "CSM1DC_324"
	var item := "CSM1aC_127"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for energy: String in [fire, double, ""]:
		var players := [
			{"active": {"uid": "CSM1cC_101", "damage": 20, "energy": [fire]},
				"bench": [{"uid": "CSM1DC_209", "damage": 0, "energy": [] if energy == "" else [energy]},
					{"uid": "CSM1DC_001", "damage": 0, "energy": []}],
				"hand": [item], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		check(game.can_train(0, find_hand(own, item)) == (energy != ""), "Multi Switch needs Energy on the bench")
		compare_position(game, rules, view, 0)
		if energy != "":
			var illegal := {"kind": "move_energy", "item": item, "source": {"kind": "active"},
				"index": 0, "target": {"kind": "bench", "index": 0}}
			var rejected: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "act", "side": 0, "action": illegal})))
			check(rejected.status == "error" and normalized(command(native, {"kind": "position"})) == normalized(view),
				"Multi Switch rejects movement from the active Pokémon")
			check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot declares Multi Switch")
			var items: Array = game.interaction.current_step().items
			var index: int = items.find(own.bench[0].attached_energy[0])
			check(game.act("effect_choice", 0, game.interaction.token, null, [index]), "Godot transfers Energy to the active Pokémon")
			view = native_act(native, 0, {"kind": "move_energy", "item": item, "source": {"kind": "bench", "index": 0},
				"index": 0, "target": {"kind": "active"}})
			check(game.interaction == null and view.phase.kind == "main" and not view.has("energy_evolution_source"),
				"moving Energy does not trigger Energy Evolution")
			compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_MULTI_SWITCH_PASS")

func check_remove_attachments(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var active := {"kind": "active"}
	for mode: String in ["blower", "hammer", "drill"]:
		var blower := mode == "blower"
		var item := "CSM1DC_252" if blower else ("CSM1aC_122" if mode == "hammer" else "CSM1DC_245")
		var decks := [["CSM1DC_028", item, "CSM1DC_269", "CSM1DC_148"], ["CSM1DC_001", "CSM1bC_129", "CSM1DC_324"]]
		for deck: Array in decks:
			while deck.size() < 60: deck.append(fire)
		var initial := {"first_side": 0, "ordered_decks": decks}
		var game := reference_opening(initial)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var state := game.gsm.game_state
		var own := state.players[0]
		var enemy := state.players[1]
		check(game.act("lead", 0, find_hand(own, "CSM1DC_028")), "Godot places attachment fixture Pokémon")
		view = native_act(native, 0, {"kind": "lead", "uid": "CSM1DC_028"})
		view = native_act(native, 0, {"kind": "ready"})
		check(game.act("lead", 1, find_hand(enemy, "CSM1DC_001")), "Godot places the opponent")
		view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_001"})
		check(game.act("ready", 1), "Godot starts the attachment fixture")
		view = native_act(native, 1, {"kind": "ready"})
		if blower:
			check(game.act("declare_tool", 0, find_hand(own, "CSM1DC_269")), "Godot declares own Tool")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot attaches own Tool")
			view = native_act(native, 0, {"kind": "attach_tool", "uid": "CSM1DC_269", "target": active})
		check(game.act("end", 0), "first player ends")
		view = native_act(native, 0, {"kind": "end"})
		if blower or mode == "drill":
			check(game.act("declare_tool", 1, find_hand(enemy, "CSM1bC_129")), "Godot declares opponent Tool")
			check(game.act("effect_choice", 1, game.interaction.token, null, [0]), "Godot attaches opponent Tool")
			view = native_act(native, 1, {"kind": "attach_tool", "uid": "CSM1bC_129", "target": active})
		else:
			check(game.act("attach", 1, find_hand(enemy, "CSM1DC_324"), enemy.active_pokemon), "Godot attaches special Energy")
			view = native_act(native, 1, {"kind": "attach", "uid": "CSM1DC_324", "target": active})
		check(game.act("end", 1), "opponent ends")
		view = native_act(native, 1, {"kind": "end"})
		check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot declares attachment removal")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": item, "target": null})
		if mode == "drill":
			var cost_items: Array = game.interaction.current_step().items
			var cost_indices: Array = cost_items.map(func(card: CardInstance) -> int: return own.hand.find(card))
			check(view.phase.kind == "trainer_attachment_cost" and normalized(view.attachments.cost.eligible) == normalized(cost_indices),
				"both require a Darkness Pokémon as the drill's cost")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the drill's cost")
			view = native_act(native, 0, {"kind": "select_trainer_cost", "index": cost_indices[0]})
			view = native_act(native, 0, {"kind": "confirm_trainer_cost"})
		var choices: Array = game.interaction.current_step().items
		check(view.phase.kind == "trainer_attachments" and view.attachments.candidates.size() == choices.size(),
			"both expose the same removable attachments")
		var selected := [0, 1] if blower else [0]
		for index: int in selected:
			view = native_act(native, 0, {"kind": "select_attachment", "index": index})
		check(game.act("effect_choice", 0, game.interaction.token, null, selected), "Godot removes the chosen attachments")
		view = native_act(native, 0, {"kind": "confirm_attachments"})
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_REMOVE_ATTACHMENTS_PASS")

func check_counter_catcher(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var item := "CSM1DC_236"
	var slot := {"uid": "CSM1DC_028", "damage": 0, "energy": []}
	var bench := {"uid": "CSM1DC_001", "damage": 0, "energy": []}
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[2, 1, true, true], [1, 1, true, false], [1, 2, true, false], [2, 1, false, false]]:
		var players := [
			{"active": slot, "bench": [], "hand": [item], "deck": [fire, fire],
				"prizes": [fire, fire].slice(0, test[0]), "discard": []},
			{"active": slot, "bench": [bench] if test[2] else [], "hand": [], "deck": [fire, fire],
				"prizes": [fire, fire].slice(0, test[1]), "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		var allowed: bool = game.can_train(0, find_hand(own, item))
		check(allowed == test[3], "Counter Catcher requires a prize deficit and an opposing bench")
		compare_position(game, rules, view, 0)
		if allowed:
			check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot declares Counter Catcher")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": item, "target": null})
			check(game.interaction.current_step().id == "opponent_bench_target" and view.phase.kind == "trainer_field_switch",
				"both offer the opposing bench")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses the opposing replacement")
			view = native_act(native, 0, {"kind": "choose_switch_bench", "bench": 0})
			compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_COUNTER_CATCHER_PASS")

func check_coin_target_trainers(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var double := "CSM1DC_324"
	for item: String in ["CSM1DC_239", "CSM1DC_258"]:
		var heads_count := 0
		var tails_count := 0
		for seed_value in [0, 1, 2, 3, 4, 5]:
			var decks := [["CSM1DC_028", item], ["CSM1DC_028", "CSM1DC_001", fire, double]]
			for deck: Array in decks:
				while deck.size() < 60: deck.append(fire)
			var initial := {"first_side": 0, "ordered_decks": decks, "seed": seed_value}
			var game := reference_opening(initial)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
			var state := game.gsm.game_state
			var own := state.players[0]
			var enemy := state.players[1]
			check(game.act("lead", 0, find_hand(own, "CSM1DC_028")), "Godot places coin trainer's Pokémon")
			view = native_act(native, 0, {"kind": "lead", "uid": "CSM1DC_028"})
			view = native_act(native, 0, {"kind": "ready"})
			check(game.act("lead", 1, find_hand(enemy, "CSM1DC_028")), "Godot places the opponent")
			view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_028"})
			check(game.act("reserve", 1, find_hand(enemy, "CSM1DC_001")), "Godot places the opposing bench")
			view = native_act(native, 1, {"kind": "bench", "uid": "CSM1DC_001"})
			check(game.act("ready", 1), "Godot starts the coin trainer fixture")
			view = native_act(native, 1, {"kind": "ready"})
			check(game.act("end", 0), "first player ends")
			view = native_act(native, 0, {"kind": "end"})
			var attached: String = fire if seed_value % 2 == 0 else double
			check(game.act("attach", 1, find_hand(enemy, attached), enemy.active_pokemon), "Godot attaches opposing Energy")
			view = native_act(native, 1, {"kind": "attach", "uid": attached, "target": {"kind": "active"}})
			check(game.act("end", 1), "opponent ends")
			view = native_act(native, 1, {"kind": "end"})
			check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot flips for the target trainer")
			view = native_act(native, 0, {"kind": "play_trainer", "uid": item, "target": null})
			check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "target trainer flips agree")
			if game.interaction == null:
				tails_count += 1
				check(view.phase.kind == "main", "tails consumes the trainer without a selection")
			else:
				heads_count += 1
				check(not game.interaction.can_cancel() and not view.legal_actions.has({"kind": "cancel_trainer"}),
					"heads commits the trainer before its target is chosen")
				var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var restored: RefCounted = ClassDB.instantiate("PtcgBattle")
				var restored_view := command(restored, {"kind": "restore", "checkpoint": saved.checkpoint})
				check(normalized(restored_view) == normalized(view), "the pending coin target survives a checkpoint")
				var step: Dictionary = game.interaction.current_step()
				if item == "CSM1DC_258":
					check(step.id == "opponent_bench_target" and view.phase.kind == "trainer_field_switch", "both select the opposing bench")
					check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses the opposing replacement")
					var action := {"kind": "choose_switch_bench", "bench": 0}
					view = native_act(native, 0, action)
					restored_view = native_act(restored, 0, action)
				else:
					check(step.id == "target_pokemon" and view.phase.kind == "trainer_attachments"
						and view.attachments.candidates.size() == step.items.size(), "both list the opposing attached Energy")
					check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot discards the selected Energy")
					view = native_act(native, 0, {"kind": "select_attachment", "index": 0})
					restored_view = native_act(restored, 0, {"kind": "select_attachment", "index": 0})
					view = native_act(native, 0, {"kind": "confirm_attachments"})
					restored_view = native_act(restored, 0, {"kind": "confirm_attachments"})
				check(normalized(restored_view) == normalized(view), "restored coin target resolves identically")
			compare_position(game, rules, view, 0)
			game.dispose()
		check(heads_count > 0 and tails_count > 0, "target trainer exercises heads and tails")
	print("RUST_COIN_TARGET_TRAINERS_PASS")

func check_custom_catcher(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var item := "CSM1bC_120"
	var records := {}
	for entry: Dictionary in spec.cards:
		records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for paired in [false, true]:
		var hand := [item, item] if paired else [item]
		var bench := [{"uid": "CSM1DC_001", "damage": 0, "energy": []}] if paired else []
		var players := [
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": [], "hand": hand,
				"deck": [fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1DC_028", "damage": 0, "energy": []}, "bench": bench, "hand": [],
				"deck": [fire, fire], "prizes": [fire, fire], "discard": []},
		]
		var game := Match.new(spec, true)
		game.gsm.register_a_effects(spec)
		var state := game.gsm.game_state
		state.turn_number = 5
		state.current_player_index = 0
		state.first_player_index = 0
		state.phase = GameState.GamePhase.MAIN
		for side in 2:
			var player := state.players[side]
			var source: Dictionary = players[side]
			player.active_pokemon = make_slot(game, records, source.active, side)
			player.bench.clear()
			for member: Dictionary in source.bench: player.bench.append(make_slot(game, records, member, side))
			player.hand.clear()
			player.deck.clear()
			player.discard_pile.clear()
			for uid: String in source.hand: player.hand.append(CardInstance.create(records[uid], side))
			for uid: String in source.deck: player.deck.append(CardInstance.create(records[uid], side))
			var prizes: Array[CardInstance] = []
			for uid: String in source.prizes: prizes.append(CardInstance.create(records[uid], side))
			player.set_prizes(prizes)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules,
			"initial": {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}}})
		var own := state.players[0]
		check(game.act("declare_trainer", 0, find_hand(own, item)), "Godot declares Custom Catcher")
		view = native_act(native, 0, {"kind": "play_trainer", "uid": item, "target": null})
		var step: Dictionary = game.interaction.current_step()
		var count := 2 if paired else 1
		var mode_index: int = step.items.find_custom(func(option: Dictionary) -> bool: return option.number == count)
		check(mode_index >= 0 and game.act("effect_choice", 0, game.interaction.token, null, [mode_index]),
			"Godot chooses the number of Catchers")
		view = native_act(native, 0, {"kind": "choose_pair_count", "count": count})
		if paired:
			step = game.interaction.current_step()
			var partner: CardInstance = step.items[0]
			var index := own.hand.find(partner)
			check(normalized(view.pair.eligible) == normalized([index]), "both select the other copy")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the partner")
			view = native_act(native, 0, {"kind": "choose_pair_partner", "index": index})
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the opposing replacement")
			view = native_act(native, 0, {"kind": "choose_pair_target", "bench": 0})
		compare_position(game, rules, view, 0)
		check(own.hand.size() == (0 if paired else 3), "the chosen Catcher mode resolves correctly")
		game.dispose()
	print("RUST_CUSTOM_CATCHER_PASS")

func check_attack_restrictions(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var active := {"kind": "active"}
	var decks := [["CSM1DC_007", grass], ["CSM1DC_028", "CSM1DC_001", fire]]
	for deck: Array in decks:
		while deck.size() < 60: deck.append(fire)
	check_ordered_match({"schema": 2, "rules": rules,
		"initial": {"first_side": 0, "ordered_decks": decks}, "actions": [
			{"kind": "lead", "uid": "CSM1DC_007"}, {"kind": "ready"},
			{"kind": "lead", "uid": "CSM1DC_028"}, {"kind": "bench", "uid": "CSM1DC_001"}, {"kind": "ready"},
			{"kind": "attach", "uid": grass, "target": active}, {"kind": "end"},
			{"kind": "attach", "uid": fire, "target": active}, {"kind": "end"},
			{"kind": "attack", "index": 0, "target": active},
			{"kind": "end"}, {"kind": "end"},
			{"kind": "retreat", "bench": 0, "energy": [0]},
		]}, false)
	decks = [["CSM1aC_064", "CSM1DC_324", "CSM1DC_001", "CSM1DC_257", "CSM1DC_257"], ["CSM1DC_028"]]
	for deck: Array in decks:
		while deck.size() < 60: deck.append(fire)
	check_ordered_match({"schema": 2, "rules": rules,
		"initial": {"first_side": 0, "ordered_decks": decks}, "actions": [
			{"kind": "lead", "uid": "CSM1aC_064"}, {"kind": "bench", "uid": "CSM1DC_001"}, {"kind": "ready"},
			{"kind": "lead", "uid": "CSM1DC_028"}, {"kind": "ready"},
			{"kind": "attach", "uid": "CSM1DC_324", "target": active}, {"kind": "end"}, {"kind": "end"},
			{"kind": "attack", "index": 0, "target": active}, {"kind": "end"},
			{"kind": "switch", "item": "CSM1DC_257", "bench": 0},
			{"kind": "switch", "item": "CSM1DC_257", "bench": 0},
		]}, false)
	decks = [["CSM1aC_046", "CSM1DC_PSY"], ["CSM1DC_028"]]
	for deck: Array in decks:
		while deck.size() < 60: deck.append(fire)
	check_ordered_match({"schema": 2, "rules": rules,
		"initial": {"first_side": 0, "ordered_decks": decks}, "actions": [
			{"kind": "lead", "uid": "CSM1aC_046"}, {"kind": "ready"},
			{"kind": "lead", "uid": "CSM1DC_028"}, {"kind": "ready"},
			{"kind": "attach", "uid": "CSM1DC_PSY", "target": active}, {"kind": "end"}, {"kind": "end"},
			{"kind": "attack", "index": 0, "target": active},
		]}, false)
	print("RUST_ATTACK_RESTRICTIONS_PASS")

func check_rare_candy(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var decks := [["CSM1DC_028", "CSM1DC_028", "CSM1DC_253", "CSM1aC_004"], ["CSM1DC_001"]]
	for deck: Array in decks:
		while deck.size() < 60: deck.append(fire)
	check_ordered_match({"schema": 2, "rules": rules,
		"initial": {"first_side": 0, "ordered_decks": decks}, "actions": [
			{"kind": "lead", "uid": "CSM1DC_028"}, {"kind": "ready"},
			{"kind": "lead", "uid": "CSM1DC_001"}, {"kind": "ready"},
			{"kind": "end"}, {"kind": "end"},
			{"kind": "bench", "uid": "CSM1DC_028"},
			{"kind": "rare_candy", "item": "CSM1DC_253", "evolution": "CSM1aC_004", "target": {"kind": "active"}},
		]}, false)
	print("RUST_RARE_CANDY_PASS")

func check_formula_metrics(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var water := "CSM1DC_WAT"
	var basic := {"uid": "CSM1DC_001", "damage": 0, "energy": []}
	var defender := {"uid": "CSM1DC_065", "damage": 0, "energy": []}
	var attacker := {"uid": "CSM1bC_005", "damage": 0, "energy": [grass]}
	check_formula_case(rules, attacker, [], [], [fire, grass, water, "CSM1DC_FIG", "CSM1DC_PSY", "CSM1DC_LIG", fire],
		defender, [], 0, 120, "")
	attacker = {"uid": "CSM1DC_065", "damage": 0, "energy": [water, fire]}
	check_formula_case(rules, attacker, [basic], [], [], defender, [basic, basic], 0, 60, "")
	attacker = {"uid": "CSM1DC_134", "damage": 0, "energy": ["CSM1DC_FIG"]}
	check_formula_case(rules, attacker, [], ["CSM1DC_323"], [], defender, [], 1, 40, "CSM1DC_323")
	attacker = {"uid": "CSM1DC_009", "damage": 0, "energy": [fire, fire]}
	check_formula_case(rules, attacker, [], [], [], defender, [], 0, -1, "")
	print("RUST_FORMULA_METRICS_PASS")

func check_copied_supporter_opponent_choice(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var fairy := "CSM1DC_FAI"
	var cyrus := "CSM1cC_136"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for attacker: String in ["CSM1DC_208", "CSM1cC_082"]:
		var fixture_rules := rules.duplicate(true)
		fixture_rules.pokemon[attacker].element = "W"
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "seed": 21, "players": [
			{"active": {"uid": attacker, "damage": 0, "energy": [fire]}, "bench": [], "hand": [],
			 "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": "CSM1cC_092", "damage": 0, "energy": [fairy, fire]},
			 "bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}, {"uid": "CSM1DC_001", "damage": 0, "energy": []},
				{"uid": "CSM1DC_004", "damage": 0, "energy": []}, {"uid": "CSM1DC_022", "damage": 0, "energy": []}],
			 "hand": [cyrus], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		game.gsm.game_state.players[0].active_pokemon.get_card_data().energy_type = "W"
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": fixture_rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot starts the copied Supporter attack")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects Cyrus")
		view = native_act(native, 0, {"kind": "choose_copied_supporter", "index": 0})
		check(view.phase.kind == "cyrus_bench" and view.actor == 1 and game.interaction.chooser() == 1, "the opponent owns the copied Supporter decision")
		check(game.act("effect_choice", 1, game.interaction.token, null, [0, 1]), "the opponent keeps two Pokémon")
		view = native_act(native, 1, {"kind": "keep_cyrus_bench", "indices": [0, 1]})
		compare_position(game, fixture_rules, view, 0)
		check(game.act("declare_attack", 1, 1), "Mimikyu can copy the preceding attack")
		view = native_act(native, 1, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		check(view.phase.kind == "copy_attack_choice" and game.interaction != null and game.interaction.current_step().id == "copied_attack", "the prior attack is recorded even when the opponent made the final choice")
		game.dispose()
	print("RUST_COPIED_SUPPORTER_OPPONENT_CHOICE_PASS cases=2")

func check_copied_supporter_boundaries(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var double := "CSM1DC_324"
	var stadium := "CSM1aC_148"
	var cards := {"used": "CSM1DC_295", "gust": "CSM1DC_281", "bonnie": "CSM1cC_145", "attachment": "CSM1aC_139"}
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := 0
	for attacker: String in ["CSM1DC_208", "CSM1cC_082"]:
		for mode: String in cards:
			var supporter: String = cards[mode]
			var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
				{"active": {"uid": attacker, "damage": 0, "energy": [fire]}, "bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}],
				 "hand": ["CSM1DC_295"] if mode == "used" else [stadium] if mode == "bonnie" else [],
				 "deck": [fire, fire, fire, fire, fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
				{"active": {"uid": "CSM1DC_094" if mode in ["gust", "attachment"] else "CSM1aC_090", "damage": 0, "energy": [double] if mode == "attachment" else []},
				 "bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}] if mode == "gust" else [], "hand": [supporter],
				 "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			var own := game.gsm.game_state.players[0]
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			if mode == "used":
				check(game.act("declare_trainer", 0, find_hand(own, "CSM1DC_295")), "Godot plays a Supporter before attacking")
				view = native_act(native, 0, {"kind": "draw_supporter", "uid": "CSM1DC_295"})
			elif mode == "bonnie":
				check(game.act("declare_play_stadium", 0, find_hand(own, stadium)), "Godot plays a Prism Star Stadium")
				view = native_act(native, 0, {"kind": "play_stadium", "uid": stadium})
			check(game.act("declare_attack", 0, 0), "Godot starts the Supporter-copy attack")
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			check(not game.interaction.can_cancel() and not view.legal_actions.has({"kind": "cancel_attack"}), "the revealed hand commits the attack")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the copied Supporter")
			view = native_act(native, 0, {"kind": "choose_copied_supporter", "index": 0})
			if mode == "gust":
				for side in [1, 0]:
					check(game.interaction.current_step().id == "a_switch_" + str(side), "copied Guzma exposes the normal choices")
					check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot switches the chosen Pokémon")
					view = native_act(native, 0, {"kind": "choose_switch_bench", "bench": 0})
				check(view.board[1].active.uid == "CSM1DC_028", "a copied effect uses a Pokémon source against Trainer immunity")
			elif mode == "attachment":
				check(view.phase.kind == "trainer_attachments" and game.interaction.current_step().id == "a_attached_cards", "the copied effect can select Energy protected from Trainers")
				view = native_act(native, 0, {"kind": "select_attachment", "index": 0})
				check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot removes the chosen Special Energy")
				view = native_act(native, 0, {"kind": "confirm_attachments"})
				check(view.board[1].active.energy.is_empty(), "the copied effect removes the Energy")
			elif mode == "bonnie":
				check(not view.has("stadium") and view.board[0].lost == [stadium], "copied Bonnie discards a Prism Star Stadium to the Lost Zone")
			elif mode == "used": check(view.board[0].hand_count == 6, "the copied draw works after playing a Supporter this turn")
			compare_position(game, rules, view, 0)
			game.dispose()
			cases += 1
	print("RUST_COPIED_SUPPORTER_BOUNDARIES_PASS cases=", cases)

func check_copied_supporter_branches(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var water := "CSM1DC_WAT"
	var dark_basic := "CSM1DC_148"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cards := {"ingo": "CSM1DC_294", "tate_draw": "CSM1DC_300", "tate_switch": "CSM1DC_300", "nanu": "CSM1DC_282", "kiawe": "CSM1DC_275"}
	var cases := 0
	for attacker: String in ["CSM1DC_208", "CSM1cC_082"]:
		for mode: String in cards:
			var supporter: String = cards[mode]
			var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "seed": 21, "players": [
				{"active": {"uid": attacker, "damage": 20 if mode == "nanu" else 0, "energy": [fire]},
				 "bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": [fire, water],
				 "deck": [fire, fire, water, fire, fire, fire, fire], "prizes": [fire, fire], "discard": [dark_basic]},
				{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": [], "hand": [supporter],
				 "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			check(game.act("declare_attack", 0, 0), "Godot declares the Supporter-copying attack")
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses the Supporter")
			view = native_act(native, 0, {"kind": "choose_copied_supporter", "index": 0})
			match mode:
				"ingo":
					check(view.phase.kind == "trainer_peek" and game.interaction.current_step().id == "b_trainer_peek", "copied Ingo & Emmet shows the deck top")
					check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot confirms the deck preview")
					view = native_act(native, 0, {"kind": "confirm_trainer_peek"})
					check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot draws from the bottom")
					view = native_act(native, 0, {"kind": "choose_trainer_mode", "mode": 1})
				"tate_draw", "tate_switch":
					var choice := 1 if mode == "tate_switch" else 0
					check(view.phase.kind == "trainer_mode" and game.interaction.current_step().id == "b_trainer_mode", "copied Tate & Liza offers both effects")
					check(game.act("effect_choice", 0, game.interaction.token, null, [choice]), "Godot selects a branch")
					view = native_act(native, 0, {"kind": "choose_trainer_mode", "mode": choice})
					if choice == 1:
						check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot switches the attacker")
						view = native_act(native, 0, {"kind": "choose_trainer_bench", "bench": 0})
				"nanu":
					check(view.phase.kind == "nanu_target" and game.interaction.current_step().id == "b_exchange_old", "copied Nanu selects a field Pokémon")
					check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the attacker")
					view = native_act(native, 0, {"kind": "choose_nanu_target", "target": {"kind": "active"}})
					check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot replaces the attacker from discard")
					view = native_act(native, 0, {"kind": "choose_nanu_replacement", "index": 0})
				"kiawe":
					check(view.phase.kind == "zone_select" and game.interaction.current_step().id == "a_zone_cards", "copied Kiawe searches the deck")
					view = native_act(native, 0, {"kind": "select_zone", "index": 0})
					view = native_act(native, 0, {"kind": "select_zone", "index": 1})
					check(game.act("effect_choice", 0, game.interaction.token, null, [0, 1]), "Godot chooses two Fire Energy")
					view = native_act(native, 0, {"kind": "confirm_zone"})
					check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot attaches the chosen Energy")
					view = native_act(native, 0, {"kind": "assign_zone", "target": {"kind": "active"}})
			check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "copied Supporter branches preserve the random stream")
			compare_position(game, rules, view, 0)
			game.dispose()
			cases += 1
	print("RUST_COPIED_SUPPORTER_BRANCHES_PASS cases=", cases)

func check_copied_gladion(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var gladion := "CSM1DC_283"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for attacker: String in ["CSM1DC_208", "CSM1cC_082"]:
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": attacker, "damage": 0, "energy": [fire]}, "bench": [], "hand": [],
			 "deck": [fire, fire, fire], "prizes": [fire, fire, fire], "discard": []},
			{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": [], "hand": [gladion],
			 "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var own := game.gsm.game_state.players[0]
		var total := game.gsm.count_player_total_cards(0)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_attack", 0, 0), "Godot opens the Supporter-copy attack")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects Gladion's effect")
		view = native_act(native, 0, {"kind": "choose_copied_supporter", "index": 0})
		check(game.interaction == null and view.phase.kind != "gladion_prize", "a copied Gladion cannot exchange a prize without a physical Gladion")
		if game.interaction != null: check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "the pre-fix prize choice resolves")
		if view.phase.kind == "gladion_prize": view = native_act(native, 0, {"kind": "choose_gladion_prize", "slot": 0})
		check(game.gsm.count_player_total_cards(0) == total and own.prizes.size() == 3 and view.board[0].prizes_remaining == 3 and view.board[0].hand_count == 0, "the copied effect neither creates a card nor exchanges a prize")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_COPIED_GLADION_PASS cases=2")

func check_nested_copied_supporters(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var dark := "CSM1DC_DAR"
	var fighting := "CSM1DC_FIG"
	var smeargle := "CSM1DC_208"
	var hau := "CSM1DC_295"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["granted", "copied", "copied_hala"]:
		var granted := mode == "granted"
		var supporter := "CSM1DC_296" if mode == "copied_hala" else hau
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": [
			{"active": {"uid": "CSM1cC_065" if granted else "CSM1DC_158", "damage": 0, "energy": [fighting] if granted else [dark, dark]},
			 "bench": [], "hand": [], "deck": [fire, fire, fire, fire, fire, fire, fire, fire, fire, fire], "prizes": [fire, fire], "discard": [smeargle] if granted else []},
			{"active": {"uid": "CSM1aC_090" if granted else smeargle, "damage": 0, "energy": []},
			 "bench": [], "hand": [supporter], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		check(game.act("declare_granted_attack" if granted else "declare_attack", 0, 0 if granted else 1), "Godot starts the nested Supporter copy")
		view = native_act(native, 0, {"kind": "granted_attack" if granted else "attack", "index": 0 if granted else 1, "target": {"kind": "active"}})
		if not granted:
			check(view.phase.kind == "copy_attack_choice" and game.interaction.current_step().id == "copied_attack", "Zoroark first chooses Smeargle's attack")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot copies Smeargle's attack")
			view = native_act(native, 0, {"kind": "choose_copied_attack", "index": 0})
		check(view.phase.kind == "copy_supporter_choice" and game.interaction.current_step().id == "b_copy_supporter", "the delegated attack reveals the opposing Supporter")
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "nested copy selection survives a checkpoint")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot copies the Supporter's draw")
		view = native_act(resumed, 0, {"kind": "choose_copied_supporter", "index": 0})
		check(view.gx_used[0] == not granted and view.board[0].hand_count == (4 if mode == "copied_hala" else 3), "the copied draw observes GX use before the outer attack is recorded")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_NESTED_COPIED_SUPPORTERS_PASS cases=3")

func check_legacy_delegated_attacks(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var dark := "CSM1DC_DAR"
	var fairy := "CSM1DC_FAI"
	var enemy_deck := {"CSM1DC_028": 4, fire: 56}
	for mode: String in ["memory", "shadow", "opponent", "previous"]:
		var own_deck: Dictionary
		var basic: String
		var energy: String
		match mode:
			"memory": basic = "CSM1DC_028"; energy = "CSM1cC_151"; own_deck = {basic: 4, "CSM1DC_029": 4, energy: 4, fire: 48}
			"shadow": basic = "CSM1cC_065"; energy = "CSM1DC_FIG"; own_deck = {basic: 4, "CSM1DC_087": 4, "CSM1DC_304": 4, energy: 48}
			"opponent": basic = "CSM1DC_157"; energy = dark; own_deck = {basic: 4, "CSM1DC_158": 4, energy: 52}
			_: basic = "CSM1cC_092"; energy = fairy; own_deck = {basic: 4, "CSM1DC_295": 4, energy: 52}
		var found := false
		for seed_value in 512:
			var game := Match.new(spec, false, own_deck, {"deck": own_deck, "opponent": enemy_deck, "seed": seed_value, "actions": []})
			var state := game.gsm.game_state
			var chooser: int = game.gsm.get_pending_decision_snapshot().owner_player_index
			check(game.act("first", chooser, chooser == 0), "Godot selects the first player for delegated attack replay")
			var pending := game.gsm.get_pending_decision_snapshot()
			if pending.get("kind") == "mulligan_extra_draw": check(game.act("bonus", int(pending.owner_player_index), 0), "Godot declines the mulligan bonus")
			var own := state.players[0]
			var enemy := state.players[1]
			var evolution := "CSM1DC_029" if mode == "memory" else "CSM1DC_158" if mode == "opponent" else ""
			var energies := own.hand.filter(func(card: CardInstance) -> bool: return card.card_data.get_uid() == energy)
			if find_hand(own, basic) == null or energies.size() < (2 if mode in ["opponent", "previous", "shadow"] else 1) or find_hand(enemy, "CSM1DC_028") == null or mode == "previous" and find_hand(enemy, fire) == null or not evolution.is_empty() and find_hand(own, evolution) == null or mode == "shadow" and (find_hand(own, "CSM1DC_087") == null or find_hand(own, "CSM1DC_304") == null):
				game.dispose(); continue
			check(game.act("lead", 0, find_hand(own, basic)) and game.act("lead", 1, find_hand(enemy, "CSM1DC_028")) and game.act("ready", 1), "Godot starts the delegated attack game")
			check(game.act("attach", 0, find_hand(own, energy), own.active_pokemon) and game.act("end", 0), "Godot prepares the first Energy")
			if mode == "previous":
				check(game.act("attach", 1, find_hand(enemy, fire), enemy.active_pokemon) and game.act("declare_attack", 1, 0), "the opponent records a previous attack")
			else: check(game.act("end", 1), "Godot advances to the next turn")
			if mode in ["opponent", "previous"]: check(game.act("attach", 0, find_hand(own, energy), own.active_pokemon), "Godot attaches the second Energy")
			if not evolution.is_empty(): check(game.act("evolve", 0, find_hand(own, evolution), own.active_pokemon), "Godot evolves the attacker")
			if mode == "shadow":
				var minun := find_hand(own, "CSM1DC_087")
				var extra := find_hand(own, energy)
				check(game.act("declare_trainer", 0, find_hand(own, "CSM1DC_304")), "Godot declares the discard Supporter")
				var items: Array = game.interaction.current_step().items
				check(game.act("effect_choice", 0, game.interaction.token, null, [items.find(minun), items.find(extra)]), "Godot discards a Basic Pokémon and Energy")
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var import_log := func() -> Dictionary:
				return command(native, {"kind": "restore_legacy", "rules": rules,
					"save": {"seed": seed_value, "deck": own_deck, "opponent": enemy_deck, "actions": game.journal}})
			var view: Dictionary = import_log.call()
			compare_position(game, rules, view, 0)
			check(game.act("declare_granted_attack" if mode in ["memory", "shadow"] else "declare_attack", 0, 0 if mode in ["memory", "shadow"] else 1), "Godot records the delegated attack")
			view = import_log.call()
			if mode == "shadow":
				check(view.phase.kind == "zone_select" and game.interaction.current_step().id == "b_draw_discard", "old save restores the granted follow-up")
				check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot records the granted discard choice")
				view = import_log.call()
			elif mode in ["opponent", "previous"]:
				check(view.phase.kind == "copy_attack_choice" and game.interaction.current_step().id == "copied_attack", "old save restores the copied attack selection")
				var checkpoint: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
				check(normalized(command(resumed, {"kind": "restore", "checkpoint": checkpoint.checkpoint})) == normalized(view), "an imported copied attack choice survives a checkpoint")
				check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot records the copied move")
				view = import_log.call()
			compare_position(game, rules, view, 0)
			check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "delegated attack replay preserves randomness")
			found = true
			game.dispose()
			break
		check(found, "a seeded opening exercises the old delegated attack journal: " + mode)
	print("RUST_LEGACY_DELEGATED_ATTACKS_PASS cases=4")

func check_legacy_copied_supporters(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var supporter := "CSM1DC_304"
	var enemy_deck := {"CSM1DC_028": 4, supporter: 4, fire: 52}
	for evolved: bool in [false, true]:
		var basic := "CSM1bC_108" if evolved else "CSM1DC_208"
		var own_deck := {basic: 4, "CSM1cC_082": 4, fire: 52} if evolved else {basic: 4, "CSM1DC_295": 4, fire: 52}
		var found := false
		for seed_value in 256:
			var game := Match.new(spec, false, own_deck, {"deck": own_deck, "opponent": enemy_deck, "seed": seed_value, "actions": []})
			var state := game.gsm.game_state
			var chooser: int = game.gsm.get_pending_decision_snapshot().owner_player_index
			check(game.act("first", chooser, chooser == 0), "Godot selects the first player for copied Supporter replay")
			var pending := game.gsm.get_pending_decision_snapshot()
			if pending.get("kind") == "mulligan_extra_draw": check(game.act("bonus", int(pending.owner_player_index), 0), "Godot declines the mulligan bonus")
			var own := state.players[0]
			var enemy := state.players[1]
			if find_hand(own, basic) == null or find_hand(own, fire) == null or find_hand(enemy, "CSM1DC_028") == null or find_hand(enemy, supporter) == null or evolved and find_hand(own, "CSM1cC_082") == null:
				game.dispose(); continue
			check(game.act("lead", 0, find_hand(own, basic)) and game.act("lead", 1, find_hand(enemy, "CSM1DC_028")) and game.act("ready", 1), "Godot starts a copied Supporter game")
			check(game.act("attach", 0, find_hand(own, fire), own.active_pokemon) and game.act("end", 0) and game.act("end", 1), "Godot prepares the copying attacker")
			if evolved: check(game.act("evolve", 0, find_hand(own, "CSM1cC_082"), own.active_pokemon), "Godot evolves Sylveon")
			check(game.act("declare_attack", 0, 0), "Godot records the copied Supporter declaration")
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var import_log := func() -> Dictionary:
				return command(native, {"kind": "restore_legacy", "rules": rules,
					"save": {"seed": seed_value, "deck": own_deck, "opponent": enemy_deck, "actions": game.journal}})
			var view: Dictionary = import_log.call()
			check(view.phase.kind == "copy_supporter_choice", "old save restores the revealed Supporter choice")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot records the copied Supporter")
			view = import_log.call()
			check(view.phase.kind == "zone_cost" and game.interaction.current_step().id == "a_trainer_discard", "old save restores the copied Supporter's cost choice")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "an imported copied Supporter choice survives a checkpoint")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0, 1]), "Godot records the copied Supporter's cost")
			view = import_log.call()
			compare_position(game, rules, view, 0)
			check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "copied Supporter replay preserves randomness")
			found = true
			game.dispose()
			break
		check(found, "a seeded opening exercises the old Supporter-copy journal")
	print("RUST_LEGACY_COPIED_SUPPORTERS_PASS cases=2")

func check_copied_supporter_effects(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var grass := "CSM1DC_GRA"
	var water := "CSM1DC_WAT"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cards := {"shuffle": "CSM1DC_274", "copycat": "CSM1DC_311", "tv_hand": "CSM1DC_291", "tv_deck": "CSM1DC_291",
		"search": "CSM1DC_301", "heal": "CSM1DC_292", "gust": "CSM1DC_281", "hand": "CSM1DC_287",
		"mars_self": "CSM1DC_303", "mars_other": "CSM1DC_303", "motion": "CSM1cC_137", "cancel": "CSM1DC_304"}
	var cases := 0
	for attacker: String in ["CSM1DC_208", "CSM1cC_082"]:
		for mode: String in cards:
			var supporter: String = cards[mode]
			var own_hand := [fire, supporter, fire]
			var enemy_hand := [fire, supporter, water]
			var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "seed": 21, "players": [
				{"active": {"uid": attacker, "damage": 30 if mode in ["heal", "motion"] else 0, "energy": [grass]},
				 "bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": own_hand,
				 "deck": ["CSM1DC_001", fire, grass, water, fire, fire, fire], "prizes": [fire, fire], "discard": []},
				{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": [{"uid": "CSM1DC_028", "damage": 0, "energy": []}], "hand": enemy_hand,
				 "deck": [fire, fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			check(game.act("declare_attack", 0, 0), "Godot declares Supporter-copy test " + mode)
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the copied Supporter")
			view = native_act(native, 0, {"kind": "choose_copied_supporter", "index": 1})
			match mode:
				"tv_hand", "tv_deck":
					check(view.phase.kind == "trainer_tv" and game.interaction.current_step().id == "b_tv_discard", "TV Reporter offers the actual hand and top of deck")
					var from_deck := mode == "tv_deck"
					check(game.act("effect_choice", 0, game.interaction.token, null, [3 if from_deck else 1]), "Godot chooses a card for TV Reporter")
					view = native_act(native, 0, {"kind": "choose_tv_discard", "source": "deck_top" if from_deck else "hand", "index": 0 if from_deck else 1})
				"search":
					check(view.phase.kind == "zone_select" and game.interaction.current_step().id == "a_zone_cards", "the copied Supporter exposes its deck search")
					view = native_act(native, 0, {"kind": "select_zone", "index": 0})
					check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot searches for a Basic Pokémon")
					view = native_act(native, 0, {"kind": "confirm_zone"})
				"heal":
					check(view.phase.kind == "copy_supporter_heal_target" and game.interaction.current_step().id == "a_heal_target", "the copied Supporter chooses its healing target")
					check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot heals the attacker")
					view = native_act(native, 0, {"kind": "choose_copied_supporter_heal", "target": {"kind": "active"}})
				"gust":
					for side in [1, 0]:
						check(view.phase.kind == "trainer_field_switch" and game.interaction.current_step().id == "a_switch_" + str(side), "the copied Guzma selects both replacements")
						check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses the replacement")
						view = native_act(native, 0, {"kind": "choose_switch_bench", "bench": 0})
				"hand":
					check(view.phase.kind == "attack_hand" and game.interaction.current_step().id == "a_hand_cards", "the copied Supporter selects opposing Energy")
					view = native_act(native, 0, {"kind": "select_attack_hand", "index": 0})
					view = native_act(native, 0, {"kind": "select_attack_hand", "index": 2})
					check(game.act("effect_choice", 0, game.interaction.token, null, [0, 1]), "Godot discards the selected opposing Energy")
					view = native_act(native, 0, {"kind": "confirm_attack_hand"})
				"mars_self", "mars_other":
					check(view.phase.kind == "trainer_opponent_hand" and game.interaction.current_step().id == "a_hand_cards", "Mars offers the opposing hand")
					var chosen := 1 if mode == "mars_self" else 2
					check(game.act("effect_choice", 0, game.interaction.token, null, [chosen]), "Godot chooses a hidden opposing card")
					view = native_act(native, 0, {"kind": "choose_opponent_hand", "index": chosen})
				"motion":
					check(view.phase.kind == "motion_targets" and game.interaction.current_step().id == "a_motion_targets", "Acerola chooses the damaged attacker")
					view = native_act(native, 0, {"kind": "select_motion", "target": {"kind": "active"}})
					check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the active Pokémon")
					view = native_act(native, 0, {"kind": "confirm_motion"})
					check(view.phase.kind == "motion_replacement" and game.interaction.current_step().id == "a_motion_replacement", "Acerola chooses the replacement")
					check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot chooses the replacement")
					view = native_act(native, 0, {"kind": "choose_motion_replacement", "bench": 0})
				"cancel":
					check(not game.interaction.can_cancel() and not view.legal_actions.has({"kind": "cancel_zone"}), "revealing the opposing hand commits the copying attack")
					view = native_act(native, 0, {"kind": "select_zone", "index": 0})
					view = native_act(native, 0, {"kind": "select_zone", "index": 1})
					check(game.act("effect_choice", 0, game.interaction.token, null, [0, 1]), "Godot completes the copied Supporter cost")
					view = native_act(native, 0, {"kind": "confirm_zone"})
			check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "copied Supporter random stream agrees for " + mode)
			compare_position(game, rules, view, 0)
			game.dispose()
			cases += 1
	print("RUST_COPIED_SUPPORTER_EFFECTS_PASS cases=", cases)

func check_copied_supporters(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	var cases := 0
	for attacker: String in ["CSM1DC_208", "CSM1cC_082"]:
		for mode: String in ["draw", "kahili", "decline", "empty", "unavailable", "cost"]:
			var supporter := "CSM1DC_277" if mode == "kahili" else "CSM1DC_304" if mode in ["cost", "unavailable"] else "CSM1DC_295"
			var own_hand: Array = [] if mode == "unavailable" else [fire, supporter, fire]
			var opponent_hand: Array = [fire, fire] if mode == "empty" else [fire, supporter, fire]
			var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "seed": 21, "players": [
				{"active": {"uid": attacker, "damage": 0, "energy": [fire]}, "bench": [], "hand": own_hand,
				 "deck": [fire, fire, fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
				{"active": {"uid": "CSM1aC_090", "damage": 0, "energy": []}, "bench": [], "hand": opponent_hand,
				 "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
			]}
			var game := reference_dealt(initial, records)
			var native: RefCounted = ClassDB.instantiate("PtcgBattle")
			var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
			check(game.act("declare_attack", 0, 0), "Godot declares the Supporter-copying attack")
			view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
			check(view.phase.kind == "copy_supporter_choice" and game.interaction.current_step().id == "b_copy_supporter", "both engines reveal the opponent's hand and offer Supporters")
			check(normalized(view.copy_supporter.hand) == normalized(opponent_hand) and normalized(view.copy_supporter.eligible) == normalized([] if mode == "empty" else [1]), "only Supporters are eligible and the full opposing hand is visible")
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "Supporter selection survives a checkpoint")
			var decline := mode in ["decline", "empty"]
			check(game.act("effect_choice", 0, game.interaction.token, null, [] if decline else [0]), "Godot chooses or declines a Supporter")
			view = native_act(resumed, 0, {"kind": "choose_copied_supporter", "index": null if decline else 1})
			if mode == "cost":
				check(view.phase.kind == "zone_cost" and game.interaction.current_step().id == "a_trainer_discard", "a copied Supporter exposes its own hand costs")
				check(normalized(view.zone.eligible) == normalized([0, 1, 2]), "the owner's real copy of the Supporter remains eligible as a cost")
				view = native_act(resumed, 0, {"kind": "select_zone", "index": 0})
				view = native_act(resumed, 0, {"kind": "select_zone", "index": 1})
				check(game.act("effect_choice", 0, game.interaction.token, null, [0, 1]), "Godot pays both selected hand cards")
				view = native_act(resumed, 0, {"kind": "confirm_zone"})
			if not decline:
				check(view.board[1].discard == ([supporter] if attacker == "CSM1cC_082" else []), "only Sylveon discards the physical opponent Supporter")
			check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "copied Supporter effects consume the same random stream")
			compare_position(game, rules, view, 0)
			game.dispose()
			cases += 1
	print("RUST_COPIED_SUPPORTERS_PASS cases=", cases)

func check_copied_attacks(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var dark := "CSM1DC_DAR"
	var fairy := "CSM1DC_FAI"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["bench_damage", "followup", "victory", "previous", "previous_gx", "no_previous"]:
		var mimic := mode in ["previous", "previous_gx", "no_previous"]
		var copy_source := "CSM1DC_087" if mode == "followup" else "CSM1DC_023" if mode == "victory" else "CSM1DC_029"
		var enemy := "CSM1cC_065" if mode == "previous_gx" else "CSM1DC_028" if mimic else "CSM1aC_090"
		var enemy_energy: Array = ["CSM1DC_FIG"] if mode == "previous_gx" else [fire] if mimic else []
		var initial := {"acting_side": 1 if mimic else 0, "first_side": 1 if mimic else 0, "turn": 5, "seed": 21, "players": [
			{"active": {"uid": "CSM1cC_092" if mimic else "CSM1DC_158", "damage": 0, "energy": [fairy, fire] if mimic else [dark, dark]},
			 "bench": [{"uid": "CSM1aC_022", "damage": 0, "energy": []}] if mode == "victory" else [], "hand": [fire, fire], "deck": [fire, fire, fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
			{"active": {"uid": enemy, "damage": 0, "energy": enemy_energy}, "bench": [] if mimic else [{"uid": copy_source, "damage": 0, "energy": []}],
			 "hand": [], "deck": [fire, fire, fire, fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		if mimic:
			if mode == "no_previous":
				check(game.act("end", 1), "the opponent ends without attacking")
				view = native_act(native, 1, {"kind": "end"})
			else:
				var index := 1 if mode == "previous_gx" else 0
				check(game.act("declare_attack", 1, index), "the opponent attacks on the preceding turn")
				view = native_act(native, 1, {"kind": "attack", "index": index, "target": {"kind": "active"}})
		check(game.act("declare_attack", 0, 1), "Godot declares the copying attack")
		view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		if mode in ["previous_gx", "no_previous"]:
			check(game.interaction == null and view.phase.kind != "copy_attack_choice", "Mimikyu cannot copy a GX or a nonexistent previous attack")
			compare_position(game, rules, view, 0)
			game.dispose()
			continue
		check(view.phase.kind == "copy_attack_choice" and game.interaction.current_step().id == "copied_attack", "both engines ask which attack to copy")
		if mode == "bench_damage":
			check(game.interaction.can_cancel() and view.legal_actions.has({"kind": "cancel_attack"}), "the first copied-attack choice can be cancelled")
			check(game.act("cancel_effect", 0, game.interaction.token), "Godot cancels before selecting the copied attack")
			view = native_act(native, 0, {"kind": "cancel_attack"})
			compare_position(game, rules, view, 0)
			check(game.act("declare_attack", 0, 1), "Godot declares the GX attack again")
			view = native_act(native, 0, {"kind": "attack", "index": 1, "target": {"kind": "active"}})
		var choice := 0 if mimic else 2 if mode == "followup" else 3
		check(view.copy_attack.options.size() == game.interaction.current_step().items.size(), "copied attack choices preserve opposing field order")
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "a pending copy survives checkpoint restoration")
		check(game.act("effect_choice", 0, game.interaction.token, null, [choice]), "Godot chooses the copied attack")
		view = native_act(resumed, 0, {"kind": "choose_copied_attack", "index": choice})
		if mode == "followup":
			check(view.phase.kind == "zone_select" and game.interaction.current_step().id == "b_draw_discard", "the copied attack offers its own additional choices")
			check(not game.interaction.can_cancel() and not view.legal_actions.has({"kind": "cancel_zone"}), "selecting the copied attack commits its follow-up")
			view = native_act(resumed, 0, {"kind": "select_zone", "index": 0})
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot resolves the copied discard choice")
			view = native_act(resumed, 0, {"kind": "confirm_zone"})
		elif mode == "victory":
			check(view.phase.kind == "victory_choice" and game.interaction.current_step().id == "a_victory_choice", "copied attack coins are offered to Victory Star")
			check(game.act("effect_choice", 0, game.interaction.token, null, [1]), "Godot rerolls the copied attack")
			view = native_act(resumed, 0, {"kind": "choose_victory_star", "reroll": true})
			check(game.act("effect_choice", 0, game.interaction.token, null, []), "Godot confirms the reroll")
			view = native_act(resumed, 0, {"kind": "confirm_victory_star"})
		if mode == "bench_damage": check(view.board[1].active.damage == 70 and view.gx_used[0], "the copied move uses the attacker's type, ignores the copied Energy cost and spends the outer GX")
		if mode == "previous": check(view.board[1].active.damage == 10 and not view.gx_used[0], "Mimikyu uses the opponent's preceding non-GX attack")
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "copied attacks consume the same random stream")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_COPIED_ATTACKS_PASS cases=6")

func check_granted_attacks(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for mode: String in ["shadow_damage", "shadow_choices", "shadow_gx", "shadow_gx_spent", "shadow_suppressed", "memory", "memory_twice"]:
		var memory := mode.begins_with("memory")
		var attacker := {"uid": "CSM1aC_004" if memory else "CSM1cC_065", "damage": 0,
			"energy": ["CSM1cC_151", fire] if memory else [fire]}
		if memory:
			attacker.underneath = ["CSM1DC_028", "CSM1DC_029"]
			if mode == "memory_twice": attacker.energy.append("CSM1cC_151")
		var discard: Array = [] if memory else ["CSM1DC_028", "CSM1DC_028", "CSM1DC_029", "CSM1DC_087"]
		if mode in ["shadow_gx", "shadow_gx_spent"]: discard = ["CSM1bC_014"]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "gx_used": [mode == "shadow_gx_spent", false], "players": [
			{"active": attacker, "bench": [], "hand": [fire, fire], "deck": [fire, fire, fire, fire, fire, fire, fire], "prizes": [fire, fire], "discard": discard},
			{"active": {"uid": "CSM1cC_026" if mode == "shadow_suppressed" else "CSM1aC_090", "damage": 0, "energy": []},
			 "bench": [], "hand": [], "deck": [fire, fire, fire], "prizes": [fire, fire], "discard": []},
		]}
		var game := reference_dealt(initial, records)
		game.gsm.gx_used = initial.gx_used.duplicate()
		if memory:
			for index in attacker.underneath.size(): game.gsm.game_state.players[0].active_pokemon.pokemon_stack.insert(index, CardInstance.create(records[attacker.underneath[index]], 0))
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "rules": rules, "initial": initial}})
		var expected_count := 8 if mode == "memory_twice" else 4 if mode in ["memory", "shadow_damage", "shadow_choices"] else 0 if mode == "shadow_suppressed" else 2
		var grants: Array = game.gsm.effect_processor.get_granted_attacks(game.gsm.game_state.players[0].active_pokemon, game.gsm.game_state)
		check(grants.size() == expected_count and view.get("granted_attacks", []).size() == expected_count, "both engines expose each available earlier attack with the right deduplication")
		compare_position(game, rules, view, 0)
		if mode in ["shadow_gx_spent", "shadow_suppressed", "memory_twice"]:
			game.dispose()
			continue
		var selected := 2 if mode in ["shadow_choices", "memory"] else 1 if mode == "shadow_gx" else 0
		check(game.act("declare_granted_attack", 0, selected), "Godot declares the granted attack")
		view = native_act(native, 0, {"kind": "granted_attack", "index": selected, "target": {"kind": "active"}})
		if mode == "shadow_choices":
			check(view.phase.kind == "zone_select" and game.interaction.current_step().id == "b_draw_discard", "a granted attack exposes its original follow-up choice")
			view = native_act(native, 0, {"kind": "select_zone", "index": 0})
			var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
			var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
			check(normalized(command(resumed, {"kind": "restore", "checkpoint": saved.checkpoint})) == normalized(view), "a granted attack choice survives checkpoint restoration")
			check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects the discarded card")
			view = native_act(resumed, 0, {"kind": "confirm_zone"})
		if mode == "shadow_gx": check(view.gx_used[0] and view.board[1].active.get("conditions", {}).get("movement") == "paralyzed", "the granted GX attack spends the GX opportunity and applies its condition")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_GRANTED_ATTACKS_PASS cases=7")

func check_memory(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var memory := "CSM1cC_128"
	var defender := {"uid": "CSM1aC_004", "damage": 0, "energy": []}
	var silvally := {"uid": "CSM1cC_117", "damage": 0, "energy": [fire, fire, fire]}
	check_formula_case(rules, silvally, [], [memory], [], defender, [], 0, 240, "", memory)
	var charmander := {"uid": "CSM1DC_028", "damage": 0, "energy": [fire]}
	check_formula_case(rules, charmander, [], [memory], [], defender, [], 0, 10, "", memory)
	print("RUST_MEMORY_PASS")

func check_raikou_gx(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var lightning := "CSM1DC_LIG"
	var attacker := {"uid": "CSM1DC_085", "damage": 0, "energy": [lightning, lightning, lightning, lightning]}
	var defender := {"uid": "CSM1DC_079", "damage": 0, "energy": [fire]}
	var charged := {"uid": "CSM1aC_004", "damage": 0, "energy": [fire]}
	var uncharged := {"uid": "CSM1DC_028", "damage": 0, "energy": []}
	check_formula_case(rules, attacker, [], [], [], defender, [], 1, 150, "")
	check_formula_case(rules, attacker, [], [], [], defender, [charged, uncharged], 2, 100, "")
	defender.energy = []
	check_formula_case(rules, attacker, [], [], [], defender, [uncharged], 2, 0, "")
	print("RUST_RAIKOU_GX_PASS")

func check_formula_case(rules: Dictionary, attacker: Dictionary, own_bench: Array, hand: Array,
		discard: Array, defender: Dictionary, enemy_bench: Array, attack_index: int,
		expected_damage: int, stadium: String, memory: String = "", prize_counts: Array = []) -> void:
	var fire := "CSM1DC_FIR"
	var players := [
		{"active": attacker, "bench": own_bench, "hand": hand, "discard": discard,
			"deck": [fire, fire], "prizes": [fire, fire]},
		{"active": defender, "bench": enemy_bench, "hand": [], "discard": [],
			"deck": [fire, fire], "prizes": [fire, fire]},
	]
	if not prize_counts.is_empty():
		for side in 2:
			players[side].prizes.resize(prize_counts[side]); players[side].prizes.fill(fire)
	var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
	var game := Match.new(spec, true)
	game.gsm.register_a_effects(spec)
	game.gsm.random_event_port.configure_seed(int(initial.get("seed", 0)))
	var state := game.gsm.game_state
	state.turn_number = 5
	state.current_player_index = 0
	state.first_player_index = 0
	state.phase = GameState.GamePhase.MAIN
	var records := {}
	for entry: Dictionary in spec.cards:
		records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for side in 2:
		var player := state.players[side]
		var source: Dictionary = players[side]
		player.active_pokemon = make_slot(game, records, source.active, side)
		player.bench.clear()
		for member: Dictionary in source.bench:
			player.bench.append(make_slot(game, records, member, side))
		player.hand.clear()
		player.deck.clear()
		player.discard_pile.clear()
		for uid: String in source.hand: player.hand.append(CardInstance.create(records[uid], side))
		for uid: String in source.deck: player.deck.append(CardInstance.create(records[uid], side))
		for uid: String in source.discard: player.discard_pile.append(CardInstance.create(records[uid], side))
		var prizes: Array[CardInstance] = []
		for uid: String in source.prizes: prizes.append(CardInstance.create(records[uid], side))
		player.set_prizes(prizes)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
	if stadium != "":
		check(game.act("declare_play_stadium", 0, find_hand(state.players[0], stadium)), "Godot plays the stadium")
		view = native_act(native, 0, {"kind": "play_stadium", "uid": stadium})
	if memory != "":
		check(game.act("declare_tool", 0, find_hand(state.players[0], memory)), "Godot declares the Memory")
		var items: Array = game.interaction.current_step().items
		check(game.act("effect_choice", 0, game.interaction.token, null,
			[items.find(state.players[0].active_pokemon)]), "Godot attaches the Memory")
		view = native_act(native, 0, {"kind": "attach_tool", "uid": memory, "target": {"kind": "active"}})
		compare_position(game, rules, view, 0)
	check(game.act("declare_attack", 0, attack_index), "Godot performs a formula attack")
	view = native_act(native, 0, {"kind": "attack", "index": attack_index, "target": {"kind": "active"}})
	var original_damage: int = state.players[1].active_pokemon.damage_counters
	check(int(view.board[1].active.damage) == original_damage,
		"formula damage agrees for %s: Rust=%s Godot=%s" % [attacker.uid, view.board[1].active.damage, original_damage])
	if expected_damage >= 0:
		check(original_damage == expected_damage, "formula uses the intended card and field counts")
	check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "formula consumes the same random events")
	compare_position(game, rules, view, 0)
	game.dispose()

func check_basic_bench_search_attacks(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [["CSM1DC_056", 0, 2], ["CSM1DC_155", 4, 1], ["CSM1DC_048", 0, 0], ["CSM1DC_163", 5, 0]]:
		var players := [
			{"active": {"uid": test[0], "damage": 0, "energy": ["CSM1DC_DAR"]}, "bench": [],
				"hand": [], "deck": [fire, "CSM1DC_028", "CSM1DC_100", fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1aC_031", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		for _index in int(test[1]): players[0].bench.append({"uid": "CSM1DC_001", "damage": 0, "energy": []})
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		check(game.act("declare_attack", 0, 0), "Godot declares the Basic Pokémon bench search")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		if int(test[1]) < 5:
			var step: Dictionary = game.interaction.current_step()
			check(step.id == "bombirdier_fast_carrier" and int(view.zone.max) == int(step.max_select), "the search respects bench capacity and the attack's card limit")
			check(not game.interaction.can_cancel() and not action_keys(view.legal_actions).has(normalized({"kind": "cancel_zone"})),
				"a private deck search is committed once the deck is visible")
			var selected: Array = range(int(test[2]))
			check(game.act("effect_choice", 0, game.interaction.token, null, selected), "Godot confirms the Basic Pokémon search")
			for choice: int in selected: view = native_act(native, 0, {"kind": "select_zone", "index": choice + 1})
			view = native_act(native, 0, {"kind": "confirm_zone"})
		check(own.bench.size() == int(test[1]) + int(test[2]), "the attack benches exactly the selected number of Basic Pokémon")
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "the attack preserves shuffle order even with a full bench or empty selection")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_BASIC_BENCH_SEARCH_ATTACKS_PASS")

func check_zone_attacks(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var vulpix := "CSM1cC_003"
	var decks := [[vulpix], ["CSM1DC_001"]]
	for deck: Array in decks:
		while deck.size() < 60:
			deck.append(fire)
	decks[0][17] = "CSM1DC_028"
	decks[0][18] = "CSM1DC_001"
	var initial := {"first_side": 0, "ordered_decks": decks}
	var game := reference_opening(initial)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
	var state := game.gsm.game_state
	var own := state.players[0]
	var enemy := state.players[1]
	check(game.act("lead", 0, find_hand(own, vulpix)), "Godot places Alolan Vulpix")
	view = native_act(native, 0, {"kind": "lead", "uid": vulpix})
	view = native_act(native, 0, {"kind": "ready"})
	check(game.act("lead", 1, find_hand(enemy, "CSM1DC_001")), "Godot places opposing Pokémon")
	view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_001"})
	check(game.act("ready", 1), "Godot starts the battle")
	view = native_act(native, 1, {"kind": "ready"})
	for side in 2:
		check(game.act("end", side), "Godot advances to Vulpix's attack turn")
		view = native_act(native, side, {"kind": "end"})
	check(game.act("declare_attack", 0, 0), "Godot declares Vulpix's deck search")
	view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
	var step: Dictionary = game.interaction.current_step()
	var cards: Array = step.items
	var eligible: Array = cards.map(func(card: CardInstance) -> int: return own.deck.find(card))
	check(step.id == "a_zone_cards" and normalized(view.zone.eligible) == normalized(eligible),
		"both attacks find the same Pokémon in the deck")
	check(int(view.zone.min) == int(step.min_select) and int(view.zone.max) == int(step.max_select),
		"both attacks allow the same number of search choices")
	check(game.act("effect_choice", 0, game.interaction.token, null, [0, 1]), "Godot selects two Pokémon")
	view = native_act(native, 0, {"kind": "select_zone", "index": eligible[0]})
	view = native_act(native, 0, {"kind": "select_zone", "index": eligible[1]})
	view = native_act(native, 0, {"kind": "confirm_zone"})
	compare_position(game, rules, view, 0)
	check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "both attacks shuffle once")
	game.dispose()

	var lightning := "CSM1DC_LIG"
	var shellos := "CSM1DC_066"
	var raikou := "CSM1DC_084"
	decks = [[shellos, raikou, "CSM1DC_001", lightning, lightning], ["CSM1DC_028"]]
	for deck: Array in decks:
		while deck.size() < 60:
			deck.append(fire)
	initial = {"first_side": 0, "ordered_decks": decks}
	game = reference_opening(initial)
	native = ClassDB.instantiate("PtcgBattle")
	view = command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
	state = game.gsm.game_state
	own = state.players[0]
	enemy = state.players[1]
	for entry: Array in [["lead", shellos], ["reserve", raikou], ["reserve", "CSM1DC_001"]]:
		check(game.act(entry[0], 0, find_hand(own, entry[1])), "Godot places attack fixture Pokémon")
		view = native_act(native, 0, {"kind": "lead" if entry[0] == "lead" else "bench", "uid": entry[1]})
	view = native_act(native, 0, {"kind": "ready"})
	check(game.act("lead", 1, find_hand(enemy, "CSM1DC_028")), "Godot places the defender")
	view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_028"})
	check(game.act("ready", 1), "Godot starts the Energy recovery fixture")
	view = native_act(native, 1, {"kind": "ready"})
	check(game.act("attach", 0, find_hand(own, lightning), own.active_pokemon), "Godot attaches Energy to retreat")
	view = native_act(native, 0, {"kind": "attach", "uid": lightning, "target": {"kind": "active"}})
	check(game.act("retreat", 0, 0, own.bench[0], [0]), "Godot retreats and discards Energy")
	view = native_act(native, 0, {"kind": "retreat", "bench": 0, "energy": [0]})
	for side in 2:
		check(game.act("end", side), "Godot advances to Raikou's attack turn")
		view = native_act(native, side, {"kind": "end"})
	check(game.act("attach", 0, find_hand(own, lightning), own.active_pokemon), "Godot pays Raikou's attack cost")
	view = native_act(native, 0, {"kind": "attach", "uid": lightning, "target": {"kind": "active"}})
	check(game.act("declare_attack", 0, 0), "Godot declares Raikou's attack")
	view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
	step = game.interaction.current_step()
	cards = step.items
	eligible = cards.map(func(card: CardInstance) -> int: return own.discard_pile.find(card))
	check(normalized(view.zone.eligible) == normalized(eligible), "both attacks find the same discarded Energy")
	check(game.act("effect_choice", 0, game.interaction.token, null, [0]), "Godot selects discarded Energy")
	view = native_act(native, 0, {"kind": "select_zone", "index": eligible[0]})
	view = native_act(native, 0, {"kind": "confirm_zone"})
	step = game.interaction.current_step()
	var target_index: int = step.target_items.find(own.bench[0])
	check(target_index >= 0 and game.act("effect_choice", 0, game.interaction.token, null, [[0, target_index]]),
		"Godot assigns the recovered Energy to a benched Pokémon")
	view = native_act(native, 0, {"kind": "assign_zone", "target": {"kind": "bench", "index": 0}})
	compare_position(game, rules, view, 0)
	check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "attack recovery preserves the random stream")
	game.dispose()
	print("RUST_ZONE_ATTACKS_PASS")

func check_energy_zone_attacks(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var lightning := "CSM1DC_LIG"
	var double := "CSM1DC_324"
	var eevee := "CSM1cC_101"
	var tests := [
		{"uid": "CSM1DC_210", "index": 0, "energy": [fire], "source": "deck",
			"deck": [fire, lightning, double], "hand": [], "eligible": [0, 1], "select": [0]},
		{"uid": "CSM1DC_210", "index": 0, "energy": [fire], "source": "deck",
			"deck": [fire, lightning], "hand": [], "eligible": [0, 1], "select": []},
		{"uid": "CSM1DC_083", "index": 0, "energy": [fire], "source": "deck",
			"deck": [fire, lightning, lightning, double], "hand": [], "eligible": [1, 2], "select": [0, 1]},
		{"uid": "CSM1aC_024", "index": 0, "energy": [fire], "source": "deck",
			"deck": [lightning, fire, fire, double], "hand": [], "eligible": [1, 2], "select": [0, 1]},
		{"uid": "CSM1aC_024", "index": 0, "energy": [fire], "source": "deck",
			"deck": [lightning, double], "hand": [], "eligible": [], "select": []},
		{"uid": "CSM1aC_024", "index": 2, "energy": [fire, fire, fire, fire], "source": "hand",
			"deck": [fire, lightning], "hand": [fire, lightning, fire], "eligible": [0, 2], "select": [0, 1]},
		{"uid": "CSM1aC_024", "index": 2, "energy": [fire, fire, fire, fire], "source": "hand",
			"deck": [fire, lightning], "hand": [fire], "eligible": [0], "select": []},
		{"uid": "CSM1aC_024", "index": 2, "energy": [fire, fire, fire, fire], "source": "hand",
			"deck": [fire, lightning], "hand": [lightning], "eligible": [], "select": [], "no_step": true},
	]
	var records := {}
	for entry: Dictionary in spec.cards:
		records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Dictionary in tests:
		var players := [
			{"active": {"uid": test.uid, "damage": 0, "energy": test.energy},
				"bench": [{"uid": eevee, "damage": 0, "energy": []}, {"uid": "CSM1DC_028", "damage": 0, "energy": []}],
				"hand": test.hand, "deck": test.deck, "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1aC_031", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, lightning], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := Match.new(spec, true)
		game.gsm.register_a_effects(spec)
		game.gsm.random_event_port.configure_seed(0)
		var state := game.gsm.game_state
		state.turn_number = 5
		state.current_player_index = 0
		state.first_player_index = 0
		state.phase = GameState.GamePhase.MAIN
		for side in 2:
			var player := state.players[side]
			var source: Dictionary = players[side]
			player.random_event_port = game.gsm.random_event_port
			player.active_pokemon = make_slot(game, records, source.active, side)
			player.bench.clear()
			for member: Dictionary in source.bench: player.bench.append(make_slot(game, records, member, side))
			player.hand.clear()
			player.deck.clear()
			player.discard_pile.clear()
			for uid: String in source.hand: player.hand.append(CardInstance.create(records[uid], side))
			for uid: String in source.deck: player.deck.append(CardInstance.create(records[uid], side))
			var prizes: Array[CardInstance] = []
			for uid: String in source.prizes: prizes.append(CardInstance.create(records[uid], side))
			player.set_prizes(prizes)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := state.players[0]
		check(game.act("declare_attack", 0, int(test.index)), "Godot declares Energy acceleration for " + test.uid)
		view = native_act(native, 0, {"kind": "attack", "index": int(test.index), "target": {"kind": "active"}})
		if not test.get("no_step", false):
			var step: Dictionary = game.interaction.current_step()
			var cards: Array = step.items
			var source_cards: Array = own.deck if test.source == "deck" else own.hand
			var indices := cards.map(func(card: CardInstance) -> int: return source_cards.find(card))
			check(step.id == "a_zone_cards" and normalized(indices) == normalized(test.eligible)
				and normalized(view.zone.eligible) == normalized(test.eligible), "both attacks filter the same Energy cards")
			check(int(view.zone.min) == int(step.min_select) and int(view.zone.max) == int(step.max_select),
				"both attacks offer the same Energy selection limits")
			check(game.act("effect_choice", 0, game.interaction.token, null, test.select), "Godot confirms Energy selection")
			for selected: int in test.select:
				view = native_act(native, 0, {"kind": "select_zone", "index": indices[selected]})
			view = native_act(native, 0, {"kind": "confirm_zone"})
			if test.source == "hand" and not test.select.is_empty():
				var checkpoint: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
				var restored: RefCounted = ClassDB.instantiate("PtcgBattle")
				var restored_view := command(restored, {"kind": "restore", "checkpoint": checkpoint.checkpoint})
				check(normalized(restored_view) == normalized(view), "pending attack Energy assignments survive restore")
				step = game.interaction.current_step()
				check(step.id == "a_zone_assign" and step.target_items.size() == 3,
					"both attacks allow Energy to be distributed to the field")
				check(game.act("effect_choice", 0, game.interaction.token, null,
					[[0, step.target_items.find(own.bench[0])], [1, step.target_items.find(own.bench[1])]]),
					"Godot distributes Energy to two Pokémon")
				view = native_act(native, 0, {"kind": "assign_zone", "target": {"kind": "bench", "index": 0}})
				restored_view = native_act(restored, 0, {"kind": "assign_zone", "target": {"kind": "bench", "index": 0}})
				view = native_act(native, 0, {"kind": "assign_zone", "target": {"kind": "bench", "index": 1}})
				restored_view = native_act(restored, 0, {"kind": "assign_zone", "target": {"kind": "bench", "index": 1}})
				check(normalized(restored_view) == normalized(view), "restored attack Energy assignments resolve identically")
		compare_position(game, rules, view, 0)
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(),
			"Energy acceleration consumes the same random events")
		check(int(view.actor) == 1 and not view.has("energy_evolution_source"),
			"Energy attached by an attack ends the turn without a pending evolution")
		game.dispose()
	print("RUST_ENERGY_ZONE_ATTACKS_PASS")

func check_lucario_deck_rules(rules: Dictionary) -> void:
	var fire := "CSM1DC_FIR"
	var fighting := "CSM1DC_FIG"
	var heads := 0
	var tails := 0
	for seed_value in [0, 1, 2, 3, 4, 5]:
		var decks := [["CSM1DC_131", fighting], ["CSM1aC_031"]]
		for deck: Array in decks:
			while deck.size() < 60: deck.append(fire)
		var initial := {"first_side": 0, "ordered_decks": decks, "seed": seed_value}
		var game := reference_opening(initial)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		var enemy := game.gsm.game_state.players[1]
		check(game.act("lead", 0, find_hand(own, "CSM1DC_131")), "Godot places Makuhita")
		view = native_act(native, 0, {"kind": "lead", "uid": "CSM1DC_131"})
		view = native_act(native, 0, {"kind": "ready"})
		check(game.act("lead", 1, find_hand(enemy, "CSM1aC_031")) and game.act("ready", 1), "Godot starts the coin attack fixture")
		view = native_act(native, 1, {"kind": "lead", "uid": "CSM1aC_031"})
		view = native_act(native, 1, {"kind": "ready"})
		check(game.act("attach", 0, find_hand(own, fighting), own.active_pokemon), "Godot pays the coin attack cost")
		view = native_act(native, 0, {"kind": "attach", "uid": fighting, "target": {"kind": "active"}})
		for side in 2:
			check(game.act("end", side), "Godot advances to the attack turn")
			view = native_act(native, side, {"kind": "end"})
		check(game.act("declare_attack", 0, 0), "Godot flips for Makuhita's attack")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		if enemy.active_pokemon.damage_counters == 20: heads += 1
		elif enemy.active_pokemon.damage_counters == 0: tails += 1
		else: check(false, "coin attack produces either 20 or zero damage")
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "coin attack consumes one matching flip")
		compare_position(game, rules, view, 0)
		game.dispose()
	check(heads > 0 and tails > 0, "coin attack exercises heads and tails")

	var records := {}
	for entry: Dictionary in spec.cards: records[entry.set_code + "_" + entry.card_index] = CardData.from_dict(entry)
	for test: Array in [[true, true], [true, false], [false, false]]:
		var has_evolution: bool = test[0]
		var choose_evolution: bool = test[1]
		var players := [
			{"active": {"uid": "CSM1cC_045", "damage": 10, "energy": [fighting]}, "bench": [], "hand": [],
				"deck": [fire, "CSM1cC_046" if has_evolution else "CSM1cC_048", fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1aC_031", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		check(game.act("declare_attack", 0, 0), "Godot declares Gible's evolution attack")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		var step: Dictionary = game.interaction.current_step()
		var indices: Array = step.items.map(func(card: CardInstance) -> int: return own.deck.find(card))
		check(step.id == "a_deck_evolution" and normalized(view.zone.eligible) == normalized(indices)
			and indices.size() == int(has_evolution), "both search for the current Pokémon's evolution")
		if choose_evolution: view = native_act(native, 0, {"kind": "select_zone", "index": indices[0]})
		var saved: Dictionary = JSON.parse_string(native.call("command", JSON.stringify({"kind": "checkpoint"})))
		var restored: RefCounted = ClassDB.instantiate("PtcgBattle")
		var restored_view := command(restored, {"kind": "restore", "checkpoint": saved.checkpoint})
		check(normalized(restored_view) == normalized(view), "evolution search survives a checkpoint")
		check(game.act("effect_choice", 0, game.interaction.token, null, [0] if choose_evolution else []), "Godot resolves the evolution search")
		view = native_act(native, 0, {"kind": "confirm_zone"})
		restored_view = native_act(restored, 0, {"kind": "confirm_zone"})
		check(normalized(restored_view) == normalized(view), "restored evolution search resolves identically")
		check(own.active_pokemon.get_card_data().get_uid() == ("CSM1cC_046" if choose_evolution else "CSM1cC_045"),
			"evolution attack preserves the selection")
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "evolution attack shuffles identically")
		compare_position(game, rules, view, 0)
		game.dispose()

	for same_turn: bool in [false, true]:
		var players := [
			{"active": {"uid": "CSM1cC_048", "damage": 0, "energy": [fighting]}, "bench": [],
				"hand": ["CSM1cC_050"], "deck": [fire, fire], "prizes": [fire], "discard": []},
			{"active": {"uid": "CSM1aC_031", "damage": 0, "energy": []}, "bench": [],
				"hand": [], "deck": [fire, fire], "prizes": [fire], "discard": []},
		]
		var initial := {"acting_side": 0, "first_side": 0, "turn": 5, "players": players}
		var game := reference_dealt(initial, records)
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
		var own := game.gsm.game_state.players[0]
		check(game.act("evolve", 0, find_hand(own, "CSM1cC_050"), own.active_pokemon), "Godot evolves Riolu to Lucario GX")
		view = native_act(native, 0, {"kind": "evolve", "uid": "CSM1cC_050", "target": {"kind": "active"}})
		if not same_turn:
			for side in 2:
				check(game.act("end", side), "Godot advances beyond Lucario's evolution turn")
				view = native_act(native, side, {"kind": "end"})
		check(game.act("declare_attack", 0, 0), "Godot attacks with Lucario GX")
		view = native_act(native, 0, {"kind": "attack", "index": 0, "target": {"kind": "active"}})
		check(game.gsm.game_state.players[1].active_pokemon.damage_counters == (120 if same_turn else 30),
			"Lucario GX gains 90 damage only on its evolution turn")
		compare_position(game, rules, view, 0)
		game.dispose()
	print("RUST_LUCARIO_DECK_RULES_PASS")

func check_zone_trainers(rules: Dictionary) -> void:
	var water := "CSM1DC_WAT"
	var shellos := "CSM1DC_066"
	var patch := "CSM1DC_223"
	var fan_club := "CSM1DC_301"
	var decks := [[shellos, shellos, "CSM1DC_028", patch, fan_club, water, water],
		["CSM1DC_001"]]
	for deck: Array in decks:
		while deck.size() < 60:
			deck.append(water)
	decks[0][20] = "CSM1DC_004"
	var initial := {"first_side": 0, "ordered_decks": decks}
	var game := reference_opening(initial)
	var native: RefCounted = ClassDB.instantiate("PtcgBattle")
	var view := command(native, {"kind": "start", "config": {"schema": 2, "initial": initial, "rules": rules}})
	var state := game.gsm.game_state
	var own := state.players[0]
	var enemy := state.players[1]
	for entry: Array in [["lead", 0, shellos], ["reserve", 0, shellos], ["reserve", 0, "CSM1DC_028"]]:
		var uid: String = entry[2]
		check(game.act(entry[0], 0, find_hand(own, uid)), "original places own opening Pokémon")
		view = native_act(native, 0, {"kind": "lead" if entry[0] == "lead" else "bench", "uid": uid})
	view = native_act(native, 0, {"kind": "ready"})
	check(game.act("lead", 1, find_hand(enemy, "CSM1DC_001")), "original places opposing active")
	view = native_act(native, 1, {"kind": "lead", "uid": "CSM1DC_001"})
	check(game.act("ready", 1), "original starts the first turn")
	view = native_act(native, 1, {"kind": "ready"})
	compare_position(game, rules, view, 0)
	var active := {"kind": "active"}
	check(game.act("attach", 0, find_hand(own, water), own.active_pokemon), "original attaches Water")
	view = native_act(native, 0, {"kind": "attach", "uid": water, "target": active})
	check(game.act("retreat", 0, 0, own.bench[0], [0]), "original retreats and discards Water")
	view = native_act(native, 0, {"kind": "retreat", "bench": 0, "energy": [0]})
	compare_position(game, rules, view, 0)

	var patch_card := find_hand(own, patch)
	var patch_rule := game.gsm.effect_processor.get_effect(patch_card.card_data.effect_id)
	view = native_act(native, 0, {"kind": "play_trainer", "uid": patch, "target": null})
	var eligible := patch_rule.call("legal_cards", patch_card, state) as Array
	var expected_indices := eligible.map(func(card: CardInstance) -> int: return own.discard_pile.find(card))
	check(normalized(view.zone.eligible) == normalized(expected_indices), "Water Patch finds the same basic Water in discard")
	view = native_act(native, 0, {"kind": "select_zone", "index": expected_indices[0]})
	view = native_act(native, 0, {"kind": "confirm_zone"})
	var field := patch_rule.call("field_targets", patch_card, state) as Array
	check(field.size() == 1 and field[0] == own.bench[1], "only a benched Water is eligible in Godot")
	check(action_keys(view.legal_actions) == action_keys([{"kind": "assign_zone", "target": {"kind": "bench", "index": 1}}]),
		"Rust excludes the active Water and the benched Fire Pokémon")
	var ctx := {"a_zone_cards": [eligible[0]], "a_zone_assign": [{"source": eligible[0], "target": field[0]}]}
	check(game.gsm.play_trainer(0, patch_card, [ctx]), "original resolves Water Patch")
	view = native_act(native, 0, {"kind": "assign_zone", "target": {"kind": "bench", "index": 1}})
	compare_position(game, rules, view, 0)

	for side in 2:
		check(game.act("end", side), "original changes turn")
		view = native_act(native, side, {"kind": "end"})
	var fan := find_hand(own, fan_club)
	var search_rule := game.gsm.effect_processor.get_effect(fan.card_data.effect_id)
	view = native_act(native, 0, {"kind": "play_trainer", "uid": fan_club, "target": null})
	var basic_cards := search_rule.call("legal_cards", fan, state) as Array
	var deck_indices := basic_cards.map(func(card: CardInstance) -> int: return own.deck.find(card))
	check(normalized(view.zone.eligible) == normalized(deck_indices), "both engines filter the deck to Basic Pokémon")
	view = native_act(native, 0, {"kind": "select_zone", "index": deck_indices[0]})
	check(game.gsm.play_trainer(0, fan, [{"a_zone_cards": [basic_cards[0]]}]), "original resolves the deck search")
	view = native_act(native, 0, {"kind": "confirm_zone"})
	compare_position(game, rules, view, 0)
	check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "the deck search shuffles once")
	game.dispose()
	print("RUST_ZONE_TRAINERS_PASS")

func check_seeded_openings(fixture: Dictionary) -> void:
	var counts := [{}, {}]
	for side in 2:
		for uid: String in fixture.initial.ordered_decks[side]:
			counts[side][uid] = counts[side].get(uid, 0) + 1
	# Match builds its physical decks in the original catalog order.
	var decks := [[], []]
	for entry: Dictionary in spec.cards:
		var uid: String = entry.set_code + "_" + entry.card_index
		for side in 2:
			for _copy in counts[side].get(uid, 0):
				decks[side].append(uid)
	var mulligan_cases := 0
	for seed_value: int in [0, 1, 3, 9, 21, 637]:
		var native: RefCounted = ClassDB.instantiate("PtcgBattle")
		var game := Match.new(spec, false, counts[0],
			{"deck": counts[0], "opponent": counts[1], "seed": seed_value, "actions": []})
		check(game.restored, "seeded original match starts")
		var state := game.gsm.game_state
		var view := command(native, {"kind": "start", "config": {
			"schema": 2, "rules": fixture.rules, "initial": {"seed": seed_value, "decks": decks}}})
		var pending := game.gsm.get_pending_decision_snapshot()
		var chooser: int = pending.owner_player_index
		check(pending.kind == "choose_starting_player" and view.actor == chooser,
			"seeded coin selects the same chooser")
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "both decks shuffle in the same order")
		var wants_first := seed_value % 2 == 0
		check(game.act("first", chooser, wants_first), "Godot accepts first player choice")
		view = command(native, {"kind": "act", "side": chooser, "action": {"kind": "choose_first", "wants_first": wants_first}})
		pending = game.gsm.get_pending_decision_snapshot()
		if pending.get("kind") == "mulligan_extra_draw":
			mulligan_cases += 1
			var beneficiary: int = pending.owner_player_index
			check(int(view.actor) == beneficiary and view.phase.kind == "mulligan" and int(view.phase.available) == int(pending.mulligan_count),
				"mulligan bonus belongs to the same player and has the same limit")
			var draw := mini(2, int(view.phase.available))
			check(game.act("bonus", beneficiary, draw), "Godot accepts bonus cards")
			view = command(native, {"kind": "act", "side": beneficiary, "action": {"kind": "mulligan_draw", "count": draw}})
		check(int(view.random_events) == game.gsm.random_event_port.event_cursor(), "same number of mulligan shuffles")
		for side in 2:
			var candidates := setup_legal(game, side)
			compare_position(game, fixture.rules, view, side)
			var lead: Dictionary = candidates[0]
			var original := state.players[side]
			check(game.act("lead", side, find_hand(original, lead.uid)), "Godot puts the same shuffled Basic in play")
			view = command(native, {"kind": "act", "side": side, "action": lead})
			if side == 1:
				check(game.act("ready", side), "Godot deals prizes")
			view = command(native, {"kind": "act", "side": side, "action": {"kind": "ready"}})
		compare_position(game, fixture.rules, view, 0)
		for _turn in 3:
			var side := int(view.actor)
			check(game.act("end", side), "Godot advances the seeded turn")
			view = command(native, {"kind": "act", "side": side, "action": {"kind": "end"}})
			compare_position(game, fixture.rules, view, 0)
		var save := {"seed": seed_value, "deck": counts[0], "opponent": counts[1],
			"actions": game.journal, "coin": true}
		var resumed: RefCounted = ClassDB.instantiate("PtcgBattle")
		var restored := command(resumed, {"kind": "restore_legacy", "rules": fixture.rules, "save": save})
		check(normalized(restored) == normalized(view), "old Godot journal restores the same native position")
		var invalid := save.duplicate(true)
		invalid.actions.append(["unsupported_legacy_command", 0, 0, 0])
		var rejected: Dictionary = JSON.parse_string(resumed.call("command", JSON.stringify(wire_integers({
			"kind": "restore_legacy", "rules": fixture.rules, "save": invalid,
		}))))
		check(rejected.status == "error", "unsupported old save fails without replacing the current battle")
		check(normalized(command(resumed, {"kind": "position"})) == normalized(view), "failed migration preserves the current native state")
		game.dispose()
	check(mulligan_cases > 0, "seeded fixtures exercise the mulligan bonus")
	print("RUST_SEEDED_OPENING_PASS seeds=6 mulligans=", mulligan_cases)


func command(native: RefCounted, input: Dictionary) -> Dictionary:
	var result: Dictionary = JSON.parse_string(native.call("command", JSON.stringify(wire_integers(input))))
	check(result.get("status") == "ok", "Rust accepts " + str(input.get("action", input.kind)) + " " + str(result.get("message", "")))
	return result.position

func reference_dealt(initial: Dictionary, records: Dictionary) -> Match:
	var game := Match.new(spec, true)
	game.gsm.register_a_effects(spec)
	game.gsm.random_event_port.configure_seed(int(initial.get("seed", 0)))
	var state := game.gsm.game_state
	state.current_player_index = int(initial.acting_side)
	state.first_player_index = int(initial.first_side)
	state.turn_number = int(initial.turn)
	state.phase = GameState.GamePhase.MAIN
	for side in 2:
		var player := state.players[side]
		var source: Dictionary = initial.players[side]
		player.random_event_port = game.gsm.random_event_port
		player.active_pokemon = make_slot(game, records, source.active, side)
		player.bench.clear()
		for member: Dictionary in source.bench: player.bench.append(make_slot(game, records, member, side))
		player.hand.clear()
		player.deck.clear()
		player.discard_pile.clear()
		for uid: String in source.hand: player.hand.append(CardInstance.create(records[uid], side))
		for uid: String in source.deck: player.deck.append(CardInstance.create(records[uid], side))
		for uid: String in source.discard: player.discard_pile.append(CardInstance.create(records[uid], side))
		player.lost_zone.clear()
		for uid: String in source.get("lost", []): player.lost_zone.append(CardInstance.create(records[uid], side))
		var prizes: Array[CardInstance] = []
		for uid: Variant in source.prizes:
			prizes.append(CardInstance.create(records["CSM1DC_FIR" if uid == null else uid], side))
		player.set_prizes(prizes)
		for index in source.prizes.size():
			if source.prizes[index] == null:
				player.prizes.erase(player.get_prize_at_slot(index))
				player.prize_layout[index] = null
	return game

func reference_opening(initial: Dictionary) -> Match:
	var game := Match.new(spec, true)
	game.gsm.register_a_effects(spec)
	game.gsm.random_event_port.configure_seed(int(initial.get("seed", 0)))
	var state := game.gsm.game_state
	state.current_player_index = int(initial.first_side)
	state.first_player_index = int(initial.first_side)
	state.turn_number = 0
	state.phase = GameState.GamePhase.SETUP_PLACE
	var records := {}
	for entry: Dictionary in spec.cards:
		records[entry.set_code + "_" + entry.card_index] = entry
	for side in 2:
		var player := state.players[side]
		player.random_event_port = game.gsm.random_event_port
		player.active_pokemon = null
		player.bench.clear()
		player.hand.clear()
		player.deck.clear()
		player.discard_pile.clear()
		var no_prizes: Array[CardInstance] = []
		player.set_prizes(no_prizes)
		var cards := {}
		for index in initial.ordered_decks[side].size():
			var uid: String = initial.ordered_decks[side][index]
			if not cards.has(uid):
				cards[uid] = CardData.from_dict(records[uid])
			var card := CardInstance.create(cards[uid], side)
			if index < 7:
				player.hand.append(card)
			else:
				player.deck.append(card)
	return game

func compare_position(game: Match, rules: Dictionary, view: Dictionary, setup_side: int) -> void:
	var state := game.gsm.game_state
	var pending := game.gsm.get_pending_decision_snapshot()
	var side := state.current_player_index
	var phase := phase_view(game, side)
	var actor: Variant = int(pending.get("owner_player_index", side))
	var setup := state.turn_number == 0
	if setup:
		phase = {"kind": "setup"}
		actor = setup_side
	if game.interaction != null and game.interaction.current_step().id == "basic_pokemon":
		phase = {"kind": "search_deck"}
		var card_items: Array = game.interaction.current_step().card_items
		var visible_deck := card_items.map(func(card: CardInstance) -> String: return card.card_data.get_uid())
		check(view.search_deck == visible_deck, "deck search exposes the same private library to the acting player")
	else:
		check(not view.has("search_deck") and not view.has("search_choices"), "deck identities stay private outside the search")
	if game.interaction != null and game.interaction.current_step().id == "a_warp_target":
		phase = {"kind": "warp_energy_choice"}
	if state.is_game_over():
		actor = null
	if game.interaction != null and game.interaction.current_step().id == "recover_energy":
		phase = {"kind": "recover_discard"}
	check(view.actor == actor and int(view.turn) == state.turn_number,
		"turn and action owner agree: native %s/%s Godot %s/%s phase %s" % [view.actor, view.turn, actor, state.turn_number, view.phase])
	check(normalized(view.phase) == normalized(phase), "phase agrees")
	var board: Array = state.players.map(player_view)
	for player_index in 2:
		var player := state.players[player_index]
		if player.active_pokemon != null:
			add_evolution_stack(board[player_index].active, player.active_pokemon)
		for index in player.bench.size():
			add_evolution_stack(board[player_index].bench[index], player.bench[index])
	check(normalized(view.board) == normalized(board), "complete public board agrees on turn %s" % state.turn_number)
	var stadium: Variant = null
	if state.stadium_card != null:
		stadium = {"uid": state.stadium_card.card_data.get_uid(), "owner": state.stadium_owner_index}
	check(normalized(view.get("stadium")) == normalized(stadium), "stadium and its owner agree")
	check(view.gx_used == game.gsm.gx_used, "GX availability agrees")
	var candidates: Array[Dictionary] = []
	if not state.is_game_over():
		candidates = setup_legal(game, setup_side) if setup else turn_legal(game, rules, side, phase.kind)
	check(action_keys(view.legal_actions) == action_keys(candidates),
		"legal actions agree on turn %s, native %s, Godot %s" % [state.turn_number, view.legal_actions, candidates])

func setup_legal(game: Match, side: int) -> Array[Dictionary]:
	var own := game.gsm.game_state.players[side]
	var actions: Array[Dictionary] = []
	var seen := {}
	if own.active_pokemon != null:
		actions.append({"kind": "ready"})
	for card in own.hand:
		var uid := card.card_data.get_uid()
		if not seen.has(uid) and game.gsm.can_setup_card(side, card):
			seen[uid] = true
			actions.append({"kind": "lead" if own.active_pokemon == null else "bench", "uid": uid})
	return actions

func turn_legal(game: Match, rules: Dictionary, side: int, phase: String) -> Array[Dictionary]:
	if phase == "warp_energy_choice":
		var choices: Array[Dictionary] = []
		for index in game.gsm.game_state.players[side].bench.size(): choices.append({"kind": "choose_warp_bench", "bench": index})
		return choices
	if phase == "take_prize" or phase == "promote":
		var owner: int = game.gsm.get_pending_decision_snapshot().owner_player_index
		return legal_view(game, rules, owner if phase == "take_prize" else 1 - owner)
	if phase == "recover_discard":
		var actions: Array[Dictionary] = [{"kind": "cancel_recovery"}, {"kind": "select_discard", "indices": []}]
		for card: CardInstance in game.interaction.current_step().items:
			actions.append({"kind": "select_discard", "indices": [game.gsm.game_state.players[side].discard_pile.find(card)]})
		return actions
	if phase == "search_deck":
		var actions: Array[Dictionary] = [{"kind": "search_basic", "index": null}]
		for card: CardInstance in game.interaction.current_step().items:
			actions.append({"kind": "search_basic", "index": game.gsm.game_state.players[side].deck.find(card)})
		return actions
	var actions := legal_view(game, rules, side)
	if phase != "main":
		return actions
	var active_slot := game.gsm.game_state.players[side].active_pokemon
	var enemy := game.gsm.game_state.players[1 - side]
	var known: Array = rules.pokemon[active_slot.get_card_data().get_uid()].attacks
	for source_slot: PokemonSlot in game.gsm.game_state.players[side].get_all_pokemon():
		var ability_rule: Variant = rules.pokemon[source_slot.get_card_data().get_uid()].get("ability")
		if ability_rule != null and ability_rule.kind in ["stellar_wish", "zone", "mill_attach", "counters", "unown_victory", "hand", "draw", "field_switch", "transfer", "arrange", "attachments", "status", "healing", "discard_fossil", "burning_energy", "bench_shuffle", "shady", "energy_bomb", "culling", "life_vessel"] and game.gsm.effect_processor.can_use_ability(source_slot, game.gsm.game_state, 0):
			var source := {"kind": "active"} if source_slot == active_slot else {"kind": "bench", "index": game.gsm.game_state.players[side].bench.find(source_slot)}
			actions.append({"kind": "activate_ability", "source": source, "index": 0})
	for index in known.size():
		var spread: Variant = known[index].get("spread")
		if spread == null or spread.scope not in ["opponent_any", "opponent_bench"] or spread.get("count", 1) > 1 or spread.get("after_payment", false) or not game.gsm.can_use_attack(side, index):
			continue
		for effect: BaseEffect in game.gsm.effect_processor.get_attack_effects_for_slot(active_slot, index):
			for step: Dictionary in effect.get_attack_interaction_steps(active_slot.get_top_card(), active_slot.get_attacks()[index], game.gsm.game_state):
				if step.id != "a_damage_targets":
					continue
				actions = actions.filter(func(action: Dictionary) -> bool: return action.kind != "attack" or action.index != index)
				for target: PokemonSlot in step.items:
					var slot := {"kind": "active"} if target == enemy.active_pokemon else {"kind": "bench", "index": enemy.bench.find(target)}
					actions.append({"kind": "attack", "index": index, "target": slot})
	actions.append({"kind": "end"})
	var gsm := game.gsm
	var state := gsm.game_state
	var own := state.players[side]
	var granted := gsm.effect_processor.get_granted_attacks(active_slot, state)
	for index in granted.size():
		var attack: Dictionary = granted[index]
		if not gsm.rule_validator.can_use_granted_attack(state, side, active_slot, attack, gsm.effect_processor): continue
		var recipe: Variant = null
		for uid: String in rules.pokemon:
			if rules.card_effect_ids.get(uid) == attack.original_effect_id:
				recipe = rules.pokemon[uid].attacks[int(attack.original_attack_index)]
				break
		if recipe == null: continue
		var spread: Variant = recipe.get("spread")
		if spread != null and spread.scope in ["opponent_any", "opponent_bench"] and spread.get("count", 1) == 1 and not spread.get("after_payment", false):
			for step: Dictionary in gsm.effect_processor.get_granted_attack_interaction_steps(active_slot, attack, state):
				if step.id != "a_damage_targets": continue
				for target: PokemonSlot in step.items:
					var target_slot := {"kind": "active"} if target == enemy.active_pokemon else {"kind": "bench", "index": enemy.bench.find(target)}
					actions.append({"kind": "granted_attack", "index": index, "target": target_slot})
		else: actions.append({"kind": "granted_attack", "index": index, "target": {"kind": "active"}})
	if gsm.can_use_stadium_effect(side): actions.append({"kind": "use_stadium"})
	for index in own.discard_pile.size():
		if gsm.can_use_a_discard_ability(side, own.discard_pile[index]): actions.append({"kind": "use_discard_ability", "index": index})
	for index in own.hand.size():
		if gsm.can_use_hand_ability(side, own.hand[index]): actions.append({"kind": "use_hand_ability", "index": index})
	var seen := {}
	for card in own.hand:
		var uid := card.card_data.get_uid()
		if seen.has(uid):
			continue
		seen[uid] = true
		if game.can_bench(side, card):
			actions.append({"kind": "bench", "uid": uid})
		if rules.draw_supporters.has(uid) and game.can_train(side, card):
			actions.append({"kind": "draw_supporter", "uid": uid})
		if (rules.colorless_energy.has(uid) or rules.get("special_energy", {}).has(uid)) and game.can_attach(side, card):
			for slot in own.get_all_pokemon():
				var target := {"kind": "active"} if slot == own.active_pokemon else {"kind": "bench", "index": own.bench.find(slot)}
				actions.append({"kind": "attach", "uid": uid, "target": target})
		if rules.tools.has(uid) and card.card_data.card_type == "Tool":
			for slot in game.field_targets(side, card):
				var target := {"kind": "active"} if slot == own.active_pokemon else {"kind": "bench", "index": own.bench.find(slot)}
				actions.append({"kind": "attach_tool", "uid": uid, "target": target})
		if rules.stadiums.has(uid) and gsm.rule_validator.can_play_stadium(state, side, card, gsm.effect_processor):
			actions.append({"kind": "play_stadium", "uid": uid})
		if uid in rules.rare_candy_items and game.can_train(side, card):
			var effect: BaseEffect = gsm.effect_processor.get_effect(card.card_data.effect_id)
			var evolution_seen := {}
			for evolution: CardInstance in own.hand:
				var evolution_uid := evolution.card_data.get_uid()
				if evolution_seen.has(evolution_uid): continue
				evolution_seen[evolution_uid] = true
				for slot: PokemonSlot in own.get_all_pokemon():
					if effect.call("_can_rare_candy_evolve", evolution, slot, state):
						var target := {"kind": "active"} if slot == own.active_pokemon else {"kind": "bench", "index": own.bench.find(slot)}
						actions.append({"kind": "rare_candy", "item": uid, "evolution": evolution_uid, "target": target})
		if rules.zone_trainers.has(uid) and game.can_train(side, card):
			actions.append({"kind": "play_trainer", "uid": uid, "target": null})
		if rules.trainers.has(uid) and game.can_train(side, card):
			if rules.trainers[uid].kind == "heal":
				var effect: BaseEffect = gsm.effect_processor.get_effect(card.card_data.effect_id)
				for slot: PokemonSlot in own.get_all_pokemon():
					if slot.damage_counters > 0 and gsm.effect_processor.can_heal_pokemon(slot, state) and (not effect.has_method("candidates") or slot in effect.call("candidates", card, state)):
						var target := {"kind": "active"} if slot == own.active_pokemon else {"kind": "bench", "index": own.bench.find(slot)}
						actions.append({"kind": "play_trainer", "uid": uid, "target": target})
			elif rules.trainers[uid].kind in ["energy_switch", "multi_switch"]:
				var multi: bool = rules.trainers[uid].kind == "multi_switch"
				for source_slot: PokemonSlot in own.get_all_pokemon():
					if multi and source_slot == own.active_pokemon: continue
					var source := {"kind": "active"} if source_slot == own.active_pokemon else {"kind": "bench", "index": own.bench.find(source_slot)}
					for index in source_slot.attached_energy.size():
						if not multi and source_slot.attached_energy[index].card_data.card_type != "Basic Energy": continue
						for target_slot: PokemonSlot in own.get_all_pokemon():
							if target_slot == source_slot: continue
							if multi and target_slot != own.active_pokemon: continue
							var target := {"kind": "active"} if target_slot == own.active_pokemon else {"kind": "bench", "index": own.bench.find(target_slot)}
							actions.append({"kind": "move_energy", "item": uid, "source": source, "index": index, "target": target})
			else:
				actions.append({"kind": "play_trainer", "uid": uid, "target": null})
		for slot: PokemonSlot in own.get_all_pokemon():
			if gsm.rule_validator.can_evolve(state, side, slot, card, gsm.effect_processor):
				var target := {"kind": "active"} if slot == own.active_pokemon else {"kind": "bench", "index": own.bench.find(slot)}
				actions.append({"kind": "evolve", "uid": uid, "target": target})
	if gsm.rule_validator.can_retreat(state, side, gsm.effect_processor):
		var cost := gsm.effect_processor.get_effective_retreat_cost(own.active_pokemon, state)
		for payment in retreat_payments(own.active_pokemon, gsm.effect_processor, state, cost):
			for index in own.bench.size():
				actions.append({"kind": "retreat", "bench": index, "energy": payment})
	return actions

func retreat_payments(slot: PokemonSlot, processor: EffectProcessor, state: GameState, cost: int) -> Array:
	var result := []
	collect_retreat_payments(slot, processor, state, cost, 0, 0, 999, [], result, {})
	return result

func collect_retreat_payments(slot: PokemonSlot, processor: EffectProcessor, state: GameState, cost: int,
		start: int, units: int, least: int, indices: Array, result: Array, combinations: Dictionary) -> void:
	if units >= cost:
		var uids := indices.map(func(index: int) -> String: return slot.attached_energy[index].card_data.get_uid())
		uids.sort()
		if units - least < cost and not combinations.has(uids):
			combinations[uids] = true
			result.append(indices.duplicate())
		return
	var seen := {}
	for index in range(start, slot.attached_energy.size()):
		var card: CardInstance = slot.attached_energy[index]
		var uid := card.card_data.get_uid()
		if seen.has(uid): continue
		seen[uid] = true
		var count := processor.get_energy_colorless_count(card, state)
		if count <= 0: continue
		indices.append(index)
		collect_retreat_payments(slot, processor, state, cost, index + 1, units + count, mini(least, count), indices, result, combinations)
		indices.pop_back()

func normalized(value: Variant) -> String:
	return JSON.stringify(JSON.parse_string(JSON.stringify(value)))

func action_keys(actions: Array) -> Array:
	var keys := actions.map(normalized)
	keys.sort()
	return keys

func add_evolution_stack(view: Dictionary, slot: PokemonSlot) -> void:
	if slot.attached_tool != null:
		view["tool"] = slot.attached_tool.card_data.get_uid()
	if slot.attached_tools.size() > 1:
		view["extra_tools"] = slot.attached_tools.slice(1).map(func(card: CardInstance) -> String: return card.card_data.get_uid())
	var conditions := {}
	for key in ["poisoned", "burned"]:
		if slot.status_conditions.get(key, false):
			conditions[key] = true
	for key in ["asleep", "paralyzed", "confused"]:
		if slot.status_conditions.get(key, false):
			conditions["movement"] = key
	if not conditions.is_empty():
		view["conditions"] = conditions
	if slot.pokemon_stack.size() > 1:
		view["underneath"] = slot.pokemon_stack.slice(0, -1).map(
			func(card: CardInstance) -> String: return card.card_data.get_uid())

# Godot's JSON reader materializes integers as floats. Native commands use integer fields.
func wire_integers(value: Variant) -> Variant:
	if value is float:
		return int(value)
	if value is Array:
		return value.map(wire_integers)
	if value is Dictionary:
		var result := {}
		for key in value:
			result[key] = wire_integers(value[key])
		return result
	return value
