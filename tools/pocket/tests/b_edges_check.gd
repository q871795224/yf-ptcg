extends "b_completion_check.gd"

func supporter_copy_paths() -> void:
	for discard_first in [false,true]:
		var game:=fixture()
		var state:=game.gsm.game_state
		var own:=state.players[0].active_pokemon
		replace_slot_card(game,own,"CSM1cC_082" if discard_first else "CSM1DC_208")
		put_energy(game,own,"CSM1DC_FIR")
		var reporter:=add_hand(game,"CSM1DC_291",1)
		var discard:=search_fixture(game,"CSM1DC_WAT",state.players[0].deck)
		check(game.act("declare_attack",0,0),"declare a Supporter-copying attack")
		check(choose_cards(game,[reporter]),"choose the opponent's TV Reporter")
		check(choose_cards(game,[discard]),"copied TV Reporter discards one of the newly drawn cards")
		check(state.players[0].hand.size()==2 and discard in state.players[0].discard_pile,"copied Supporter draws three and discards one")
		check((reporter in state.players[1].discard_pile)==discard_first,"Sylveon discards the source while Smeargle leaves it in hand")
		total(game)
		game.dispose()

func copy_last_attack() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var enemy:=state.players[1].active_pokemon
	replace_slot_card(game,own,"CSM1cC_092")
	put_energy(game,own,"CSM1DC_FAI")
	put_energy(game,own,"CSM1DC_FIR")
	put_energy(game,enemy,"CSM1DC_FIR")
	state.current_player_index=1
	state.turn_number=6
	check(game.act("declare_attack",1,0),"opponent uses Scratch on its previous turn")
	check(state.current_player_index==0 and state.turn_number==7,"opponent's attack reaches the next own turn")
	# The recorded attack remains usable even after the opponent changes its Active.
	var old:=enemy.get_top_card().card_data
	enemy.get_top_card().card_data=old.duplicate(true)
	enemy.get_top_card().card_data.name="已经换过招式的目标"
	enemy.get_top_card().card_data.attacks=[]
	check(game.act("declare_attack",0,1),"Mimikyu declares Copycat")
	check(game.interaction!=null,"Copycat exposes the actual previous attack")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"copy the remembered Scratch")
	check(enemy.damage_counters==10,"Copycat uses the previous attack after its source's moves change")
	total(game)
	game.dispose()

func shields_and_status_turns() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var enemy:=state.players[1].active_pokemon
	var processor:=game.gsm.effect_processor
	replace_slot_card(game,own,"CSM1aC_095")
	var lusamine:=add_hand(game,"CSM1aC_145")
	check(not game.can_train(0,lusamine),"Lusamine Prism is blocked with six opposing prizes")
	while state.players[1].prizes.size()>3: state.players[1].deck.append(state.players[1].prizes.pop_back())
	check(game.act("declare_trainer",0,lusamine),"Lusamine Prism plays at three opposing prizes")
	check(lusamine in state.players[0].lost_zone,"a used Prism Supporter enters the Lost Zone")
	state.turn_number+=1
	state.current_player_index=1
	check(processor.is_damage_prevented_by_defender_ability(enemy,own,state),"Lusamine protects allied Ultra Beasts on the next opponent turn")
	check(not processor.is_attack_effect_prevented_by_defender_ability(enemy,own,state),"Lusamine still permits attack effects")
	state.turn_number+=1
	check(not processor.is_damage_prevented_by_defender_ability(enemy,own,state),"Lusamine expires after that turn")
	replace_slot_card(game,own,"CSM1aC_061")
	state.current_player_index=0
	state.phase=GameState.GamePhase.MAIN
	state.turn_number=9
	var effect:=preload("res://BPrism.gd").new("no_prizes")
	effect.execute_attack(own,enemy,0,state)
	state.turn_number=10
	check(game.gsm._get_knockout_prize_count(own)==0,"New Birth prevents all next-opponent-turn KO prizes")
	state.turn_number=11
	check(game.gsm._get_knockout_prize_count(own)==1,"New Birth expires on the following own turn")
	game.dispose()

func prism_stadium_actions() -> void:
	for forest in [false,true]:
		var game:=fixture()
		var state:=game.gsm.game_state
		var own:=state.players[0].active_pokemon
		var stadium:=add_hand(game,"CSM1bC_149" if forest else "CSM1aC_148")
		check(game.act("declare_play_stadium",0,stadium),"Prism Stadium enters play")
		var target: Variant
		if forest:
			replace_slot_card(game,own,"CSM1DC_001")
			own.damage_counters=60
			own.set_status("poisoned",true)
			target=own
		else: target=add_hand(game,"CSM1DC_FIR")
		check(game.act("declare_stadium",0),"use the Stadium action")
		check(choose_cards(game,[target]),"choose the Stadium's target or Fire Energy")
		if forest: check(own.damage_counters==0 and not own.has_any_status(),"Life Forest heals sixty and cures statuses")
		else: check(state.players[0].hand.size()==3 and target in state.players[0].discard_pile,"Heat Factory discards Fire Energy to draw three")
		check(not game.act("declare_stadium",0),"Stadium action is once per player's turn")
		total(game)
		game.dispose()

func damage_distribution_and_shedinja() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var enemy:=state.players[1].active_pokemon
	var enemy_bench: PokemonSlot=state.players[1].bench[0]
	replace_slot_card(game,own,"CSM1bC_098")
	replace_slot_card(game,enemy,"CSM1aC_095")
	replace_slot_card(game,enemy_bench,"CSM1DC_017")
	for n in 3: put_energy(game,own,"CSM1DC_DAR")
	check(game.act("declare_attack",0,2),"Hoopa GX declares Rogue Ring's GX damage move")
	check(game.act("effect_choice",0,game.interaction.token,null,[[0,2],[1,4]]),"split six Hoopa selections two and four")
	check(enemy.damage_counters==50 and enemy_bench.damage_counters==120,"Hoopa deals grouped damage with defense applied once and no Bench weakness")
	total(game)
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	own=state.players[0].active_pokemon
	var shedinja: PokemonSlot=state.players[0].bench[0]
	replace_slot_card(game,shedinja,"CSM1bC_073")
	var card:=shedinja.get_top_card()
	check(game.act("declare_ability",0,0,shedinja),"Shedinja declares Life Vessel")
	check(choose_cards(game,[own]),"attach Shedinja as a Tool to the Active")
	check(card in own.attached_tools and shedinja not in state.players[0].bench,"Shedinja leaves the field and occupies a Tool slot")
	check(game.gsm._get_knockout_prize_count(own)==0,"Life Vessel reduces even a non-attack KO's prize by one")
	check(card.card_data.card_type=="Pokemon","Shedinja retains its Pokémon identity outside the attachment")
	total(game)
	game.dispose()

func beast_ball_replay() -> void:
	var counts: Dictionary={"CSM1aC_095":4,"CSM1aC_119":4,"CSM1DC_FIR":52}
	var game: Match
	var ball: CardInstance
	for seed_value in range(30,55):
		game=Match.new(spec,false,counts,{"seed":seed_value,"deck":counts,"opponent":counts,"actions":[]})
		opening(game)
		for side in 2:
			for card: CardInstance in game.gsm.game_state.players[side].hand:
				if card.is_basic_pokemon(): game.act("lead",side,card); break
		game.act("ready",0)
		for card: CardInstance in game.gsm.game_state.players[0].hand:
			if card.card_data.get_uid()=="CSM1aC_119": ball=card; break
		if ball!=null and game.gsm.game_state.players[0].prizes.any(func(card: CardInstance): return card.card_data.is_ultra_beast()): break
		ball=null
		game.dispose()
	check(ball!=null,"deterministic Beast Ball opening exists")
	check(game.act("declare_trainer",0,ball),"start Beast Ball's prize inspection before saving")
	var saved:=var_to_bytes({"seed":game.battle_seed,"deck":game.chosen,"opponent":game.opponent_deck,"actions":game.journal})
	var restored:=Match.new(spec,false,{},bytes_to_var(saved))
	check(restored.restored and restored.interaction!=null,"restore the open prize inspection")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"resolve original Beast Ball swap")
	check(restored.act("effect_choice",0,restored.interaction.token,null,[0]),"resolve restored Beast Ball swap")
	check(snapshot(game)==snapshot(restored),"restored swap preserves all physical zones")
	var original_layout: Array=[]
	var restored_layout: Array=[]
	for card: Variant in game.gsm.game_state.players[0].get_prize_layout(): original_layout.append(card.instance_id if card!=null else -1)
	for card: Variant in restored.gsm.game_state.players[0].get_prize_layout(): restored_layout.append(card.instance_id if card!=null else -1)
	check(original_layout==restored_layout,"restored Beast Ball uses the same seeded prize permutation")
	total(game)
	total(restored)
	game.dispose()
	restored.dispose()

func counter_and_assignment_boundaries() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var enemy:=state.players[1].active_pokemon
	var processor:=game.gsm.effect_processor
	preload("res://BPrism.gd").new("dark_sleep").execute_attack(own,enemy,0,state)
	var coins:=CheckupCoins.new([true,false])
	processor.coin_flipper=coins
	processor.process_pokemon_check(state)
	check(enemy.status_conditions.asleep and coins.calls==2,"Darkrai sleep requires two heads and always flips twice")
	coins=CheckupCoins.new([true,true])
	processor.coin_flipper=coins
	processor.process_pokemon_check(state)
	check(not enemy.status_conditions.asleep and coins.calls==2,"two heads cure Darkrai's sleep")
	replace_slot_card(game,own,"CSM1bC_059")
	put_energy(game,own,"CSM1DC_LIG")
	var first: PokemonSlot=state.players[0].bench[0]
	replace_slot_card(game,first,"CSM1bC_059")
	var second:=add_bench(game,"CSM1bC_059")
	var energy1:=search_fixture(game,"CSM1DC_LIG",state.players[0].deck)
	var energy2:=search_fixture(game,"CSM1DC_LIG",state.players[0].deck)
	check(game.act("declare_attack",0,0),"Pachirisu declares Snuggly Generator")
	check(choose_cards(game,[energy1,energy2]),"choose two Lightning Energy for two Nuzzle Pokémon")
	check(not game.act("effect_choice",0,game.interaction.token,null,[[0,0],[1,0]]),"Generator rejects two Energy assigned to one target")
	check(game.act("effect_choice",0,game.interaction.token,null,[[0,0],[1,1]]),"Generator assigns exactly one Energy to each eligible Bench Pokémon")
	check(energy1 in first.attached_energy and energy2 in second.attached_energy,"both eligible Bench Pokémon receive one Energy")
	total(game)
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	replace_slot_card(game,state.players[0].active_pokemon,"CSM1DC_054")
	var discarded:=add_bench(game,"CSM1DC_028",1)
	add_bench(game,"CSM1DC_028",1)
	var energy:=put_energy(game,discarded,"CSM1aC_150")
	var cyrus:=add_hand(game,"CSM1cC_136")
	check(game.act("declare_trainer",0,cyrus),"Cyrus Prism plays with a Water Active")
	var keep: Array=[state.players[1].bench[0],state.players[1].bench[2]]
	check(choose_cards(game,keep),"opponent chooses two Bench Pokémon to keep")
	check(state.players[1].bench==keep and discarded.get_top_card() in state.players[1].deck and energy in state.players[1].deck,"Cyrus shuffles the entire removed stack including Prism Energy")
	check(cyrus in state.players[0].lost_zone,"Cyrus enters the Lost Zone after resolving")
	total(game)
	game.dispose()

func run() -> void:
	spec=Catalog.battle_spec()
	counter_and_assignment_boundaries()
	beast_ball_replay()
	supporter_copy_paths()
	copy_last_attack()
	shields_and_status_turns()
	prism_stadium_actions()
	damage_distribution_and_shedinja()
	if not failed: print("B_EDGES_PASS checks=",checked)
	quit(1 if failed else 0)
