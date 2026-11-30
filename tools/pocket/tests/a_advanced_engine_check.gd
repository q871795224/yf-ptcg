extends "a_shared_engine_check.gd"

class FixedPort extends RandomEventPort:
	var values: Array=[]
	var calls:=0
	func _init(results: Array) -> void: values=results.duplicate()
	func coin(_metadata: Dictionary={}) -> bool:
		calls+=1
		assert(not values.is_empty(),"unexpected coin")
		return bool(values.pop_front())

func set_coins(game: Match,values: Array) -> FixedPort:
	var port:=FixedPort.new(values)
	var flipper:=preload("res://APlannedCoins.gd").new(port)
	game.gsm.coin_flipper=flipper
	game.gsm.effect_processor.coin_flipper=flipper
	return port

func revival_and_shadow_hunt() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var darkrai:=add_hand(game,"CSM1bC_086")
	var dark:=add_hand(game,"CSM1DC_DAR")
	for card: CardInstance in [darkrai,dark]: state.players[0].hand.erase(card); state.players[0].discard_pile.append(card)
	check(game.act("declare_discard_ability",0,state.players[0].discard_pile.find(darkrai)),"Restoration activates from discard")
	check(game.interaction!=null and game.act("effect_choice",0,game.interaction.token,null,[0]),"Restoration selects Dark Energy")
	check(state.players[0].bench.back().get_top_card()==darkrai and dark in state.players[0].bench.back().attached_energy,"Restoration benches Darkrai with selected Energy")
	check(game.gsm.count_player_total_cards(0)==60,"Restoration conserves cards")
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	replace_slot_card(game,own,"CSM1cC_065")
	var resh:=add_hand(game,"CSM1DC_042")
	state.players[0].hand.erase(resh); state.players[0].discard_pile.append(resh)
	for n in 2:
		var fight:=add_hand(game,"CSM1DC_FIG")
		state.players[0].hand.erase(fight); own.attached_energy.append(fight)
	own.damage_counters=20
	var granted:=game.gsm.effect_processor.get_granted_attacks(own,state)
	check(granted.size()==2,"Shadow Hunt lists both attacks of discarded Basic")
	check(game.gsm.rule_validator.can_use_granted_attack(state,0,own,granted[0],game.gsm.effect_processor),"Shadow Hunt pays actual copied attack cost")
	check(not game.gsm.rule_validator.can_use_granted_attack(state,0,own,granted[1],game.gsm.effect_processor),"Shadow Hunt rejects missing Fire requirements")
	replace_slot_card(game,state.players[1].active_pokemon,"CSM1bC_003")
	check(not game.gsm.rule_validator.can_use_granted_attack(state,0,own,granted[0],game.gsm.effect_processor),"Bitter Pollen also blocks Shadow Hunt attacks")
	replace_slot_card(game,state.players[1].active_pokemon,"CSM1DC_028")
	check(game.gsm.get_granted_preview_damage(0,granted[0])==40,"Shadow Hunt formula uses Marshadow damage counters")
	check(game.act("declare_granted_attack",0,0),"Shadow Hunt uses native granted-attack path")
	check(state.players[1].active_pokemon.damage_counters==40 and state.current_player_index==1,"Shadow Hunt deals damage and ends turn")
	game.dispose()

func victory_star_and_confusion() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	replace_slot_card(game,own,"CSM1DC_078")
	replace_slot_card(game,state.players[0].bench[0],"CSM1aC_022")
	var light:=add_hand(game,"CSM1DC_LIG")
	state.players[0].hand.erase(light); own.attached_energy.append(light)
	var enemy:=state.players[1].active_pokemon
	enemy.get_top_card().card_data=enemy.get_card_data().duplicate(true); enemy.get_card_data().hp=5000
	var port:=set_coins(game,[false,true,true,false,false])
	check(game.act("declare_attack",0,0),"coin attack with Victory Star declared")
	check(game.interaction!=null and game.interaction.current_step().id=="a_victory_choice","Victory Star offers immediate reroll after initial coins")
	check(port.calls==1 and not game.interaction.can_cancel(),"initial tails is committed and cannot be retried by cancellation")
	check(game.act("effect_choice",0,game.interaction.token,null,[1]),"choose Victory Star reroll")
	check(port.calls==4 and game.interaction.current_step().id=="a_victory_result","reroll rolls until tails and shows final group")
	check(game.act("effect_choice",0,game.interaction.token,null,[]),"confirm rerolled group")
	check(enemy.damage_counters==40 and port.calls==4,"attack consumes rerolled group without drawing coins twice")
	state.current_player_index=0; state.turn_number=5; state.phase=GameState.GamePhase.MAIN
	check(not game.gsm.effect_processor.can_use_victory_star(0,state),"Victory Star shared once-per-turn limit")
	check(game.act("declare_attack",0,0) and game.interaction==null and port.calls==5,"same-turn second attack cannot reroll again")
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	promote_gx(game); energy(game,3)
	own=state.players[0].active_pokemon
	own.set_status("confused",true)
	port=set_coins(game,[false,true])
	var before:=state.players[1].deck.size()
	check(game.act("declare_attack",0,2),"confused GX declaration accepted")
	check(game.interaction==null and own.damage_counters==30,"failed confusion does not open attack effect choices")
	check(not game.gsm.gx_used[0] and state.players[1].deck.size()==before-1,"failed confusion preserves GX and does not execute milling")
	state.current_player_index=0; state.turn_number=7; state.phase=GameState.GamePhase.MAIN
	check(game.act("declare_attack",0,2),"GX can be tried after confusion failure")
	check(game.gsm.gx_used[0] and port.calls==2,"confusion is resolved once for successful declaration")
	game.dispose()

func victory_resume() -> void:
	var counts:={"CSM1DC_078":4,"CSM1aC_022":4,"CSM1DC_295":4,"CSM1DC_313":4,"CSM1DC_247":4,"CSM1DC_LIG":40}
	var game: Match
	var pika: CardInstance
	var victini: CardInstance
	var light: CardInstance
	for seed_value in range(200,350):
		game=Match.new(spec,false,counts,{"seed":seed_value,"deck":counts,"opponent":spec.theme_deck,"actions":[]})
		opening(game)
		for card: CardInstance in game.gsm.game_state.players[0].hand:
			match card.card_data.get_uid():
				"CSM1DC_078": pika=card
				"CSM1aC_022": victini=card
				"CSM1DC_LIG": light=card
		if pika!=null and victini!=null and light!=null: break
		pika=null; victini=null; light=null; game.dispose()
	check(pika!=null and victini!=null,"find deterministic Victory Star replay opening")
	if pika==null or victini==null: return
	check(game.act("lead",0,pika) and game.act("reserve",0,victini),"Victory Star replay setup")
	for card: CardInstance in game.gsm.game_state.players[1].hand:
		if card.is_basic_pokemon(): check(game.act("lead",1,card),"opponent setup"); break
	check(game.act("ready",0),"Victory Star replay ready")
	check(game.act("attach",0,light,game.gsm.game_state.players[0].active_pokemon),"Victory Star replay Energy")
	check(game.act("end",0) and game.act("end",1),"advance past first-player attack restriction")
	check(game.act("declare_attack",0,0),"persist initial Victory Star dice")
	var restored:=Match.new(spec,false,{}, {"seed":game.battle_seed,"deck":game.chosen,"opponent":game.opponent_deck,"actions":game.journal})
	check(restored.restored and restored.interaction.victory_results==game.interaction.victory_results,"restore exact initial coin group")
	for current: Match in [game,restored]:
		check(current.act("effect_choice",0,current.interaction.token,null,[1]),"reroll original and restored")
	check(restored.interaction.victory_results==game.interaction.victory_results,"restored reroll group is identical")
	for current: Match in [game,restored]: check(current.act("effect_choice",0,current.interaction.token,null,[]),"commit original and restored group")
	check(snapshot(restored)==snapshot(game),"reroll replay restores exact final zones and phase")
	check(restored.gsm.coin_flipper._rng.state==game.gsm.coin_flipper._rng.state,"reroll replay preserves future RNG state")
	game.dispose(); restored.dispose()

func run() -> void:
	spec=JSON.parse_string(FileAccess.get_file_as_string("res://data.json"))
	revival_and_shadow_hunt()
	victory_star_and_confusion()
	victory_resume()
	if failed: quit(1); return
	print("A_ADVANCED_ENGINE_PASS checks=",checked)
	quit()
