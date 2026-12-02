extends "b_remaining_check.gd"

func prism_zones_and_energy() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var own:=player.active_pokemon
	var enemy:=state.players[1].active_pokemon
	var processor:=game.gsm.effect_processor
	var star:=add_hand(game,"CSM1aC_043")
	check(star.card_data.prism_star and CardData.from_dict(star.card_data.to_dict()).prism_star,"Prism identity survives serialization")
	player.hand.erase(star)
	player.discard_card(star)
	check(star in player.lost_zone and star not in player.discard_pile,"discarding a Prism sends it to the Lost Zone")
	var normal:=add_hand(game,"CSM1DC_FIR")
	player.hand.erase(normal)
	player.discard_card(normal)
	check(normal in player.discard_pile,"ordinary Energy still reaches the discard pile")
	replace_slot_card(game,own,"CSM1aC_095")
	var beast:=put_energy(game,own,"CSM1aC_150")
	check(processor.get_energy_type(beast,state)=="ANY" and processor.get_energy_colorless_count(beast,state)==1,"Beast Energy provides one Rainbow on an Ultra Beast")
	check(processor.get_attacker_modifier(own,state,enemy)==30,"Beast Energy adds thirty to damage against Active")
	check(processor.get_attacker_modifier(own,state,state.players[1].bench[0])==0,"Beast Energy does not boost Bench damage")
	replace_slot_card(game,own,"CSM1DC_028")
	check(processor.get_energy_type(beast,state)=="C" and processor.get_attacker_modifier(own,state,enemy)==0,"Beast Energy is Colorless without a Beast")
	var boost:=put_energy(game,own,"CSM1cC_150")
	check(processor.get_energy_type(boost,state)=="C","Super Boost on a Basic is Colorless")
	replace_slot_card(game,own,"CSM1DC_030")
	check(processor.get_energy_type(boost,state)=="ANY" and processor.get_energy_colorless_count(boost,state)==1,"Super Boost on Stage 2 provides one Rainbow")
	replace_slot_card(game,player.bench[0],"CSM1DC_030")
	add_bench(game,"CSM1DC_030")
	check(processor.get_energy_colorless_count(boost,state)==4,"three Stage 2 make Super Boost provide four Rainbow Energy")
	check(game.gsm.count_player_total_cards(0)==60,"Prism zone and attachment operations conserve cards")
	game.dispose()

func prism_damage() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var own:=player.active_pokemon
	var enemy:=state.players[1].active_pokemon
	replace_slot_card(game,own,"CSM1aC_023")
	replace_slot_card(game,enemy,"CSM1DC_030")
	for n in 2: put_energy(game,own,"CSM1DC_FIR")
	for uid in ["CSM1DC_WAT","CSM1DC_GRA","CSM1DC_324"]:
		var energy:=add_hand(game,uid)
		player.hand.erase(energy)
		player.discard_card(energy)
	check(game.gsm.get_attack_preview_damage(0,0)==40,"Infinity counts only basic Energy in the discard pile")
	check(game.act("declare_attack",0,0),"Infinity attacks")
	check(enemy.damage_counters==40,"Infinity deals its independent forty-damage example")
	check(player.discard_pile.size()==1 and player.discard_pile[0].card_data.card_type=="Special Energy","Infinity shuffles only the revealed basic Energy")
	check(game.gsm.count_player_total_cards(0)==60,"Infinity conserves cards")
	game.dispose()

func field_exchanges() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var own:=player.active_pokemon
	var old:=own.get_top_card()
	own.damage_counters=20
	own.set_status("poisoned",true)
	var energy:=put_energy(game,own,"CSM1DC_FIR")
	var replacement:=add_hand(game,"CSM1bC_087")
	player.hand.erase(replacement)
	# Nanu requires an actual discarded basic, so use a non-Prism Dark Pokémon.
	replacement.card_data=replacement.card_data.duplicate(true)
	replacement.card_data.prism_star=false
	player.discard_card(replacement)
	var nanu:=add_hand(game,"CSM1DC_282")
	check(game.act("declare_trainer",0,nanu),"Nanu declares")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"Nanu chooses the Active Pokémon")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"Nanu chooses a discarded Dark Basic")
	check(own.get_top_card()==replacement and old in player.discard_pile,"Nanu replaces and discards the former Pokémon")
	check(own.damage_counters==20 and own.status_conditions.poisoned and energy in own.attached_energy,"Nanu inherits damage, statuses and Energy")
	check(game.gsm.count_player_total_cards(0)==60,"Nanu conserves cards")
	game.dispose()

func stadium_and_costs() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var processor:=game.gsm.effect_processor
	replace_slot_card(game,own,"CSM1aC_091")
	put_energy(game,own,"CSM1DC_MET")
	check(not game.gsm.can_use_attack(0,0),"Moon Raker normally costs five")
	for player: PlayerState in state.players:
		while player.prizes.size()>3: player.deck.append(player.prizes.pop_back())
	check(game.gsm.can_use_attack(0,0),"six total prizes reduce Moon Raker to one Metal")
	var display: Dictionary=game.gsm.rule_validator.attack_energy_display(own,own.get_card_data().attacks[0],processor,state)
	check(display.cost=="M","Moon Raker UI uses the same reduced cost")
	replace_slot_card(game,own,"CSM1bC_055")
	state.players[0].deck.append_array(own.attached_energy)
	own.attached_energy.clear()
	var mountain:=add_hand(game,"CSM1bC_147")
	check(game.act("declare_play_stadium",0,mountain),"Thunder Mountain enters play")
	check(game.gsm.can_use_attack(0,0),"Thunder Mountain removes the Lightning requirement")
	var blower:=add_hand(game,"CSM1DC_234")
	var attached:=preload("res://AAttachedCards.gd").new("both","ToolOrStadium",2)
	check(mountain not in attached.candidates(blower,state),"Items cannot remove a Prism Stadium")
	check(game.gsm.count_player_total_cards(1)==60,"cost scenarios conserve the opposing deck")
	game.dispose()

func run() -> void:
	spec=Catalog.battle_spec()
	prism_zones_and_energy()
	prism_damage()
	field_exchanges()
	stadium_and_costs()
	if not failed: print("B_PRISM_PASS checks=",checked)
	quit(1 if failed else 0)
