extends "b_launch_check.gd"

func put_energy(game: Match,target: PokemonSlot,uid: String) -> CardInstance:
	var card:=add_hand(game,uid,target.get_top_card().owner_index)
	game.gsm.game_state.players[card.owner_index].hand.erase(card)
	target.attached_energy.append(card)
	return card

func ultra_beast_rules() -> void:
	for uid in ["CSM1aC_062","CSM1aC_095","CSM1aC_102"]:
		var game:=fixture()
		var state:=game.gsm.game_state
		var own:=state.players[0].active_pokemon
		var enemy:=state.players[1].active_pokemon
		replace_slot_card(game,own,"CSM1DC_183")
		replace_slot_card(game,enemy,uid)
		var top:=enemy.get_top_card()
		put_energy(game,own,"CSM1DC_FAI")
		put_energy(game,own,"CSM1DC_FIR")
		var beast: bool=uid!="CSM1aC_102"
		check(top.card_data.is_ultra_beast()==beast,"printed Ultra Beast identity: "+uid)
		check(game.act("declare_attack",0,1),"Sublimation GX declares")
		check((top in state.players[1].discard_pile)==beast,"Sublimation KOs only an Ultra Beast")
		check(game.gsm.gx_used[0],"Sublimation consumes the GX attack even without a KO")
		check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"Sublimation conserves both decks")
		game.dispose()
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var bench: PokemonSlot=state.players[0].bench[0]
	var enemy:=state.players[1].active_pokemon
	var processor:=game.gsm.effect_processor
	replace_slot_card(game,own,"CSM1aC_095")
	replace_slot_card(game,bench,"CSM1aC_095")
	check(processor.get_defender_modifier(own,state,enemy)==-20,"two Stakataka GX stack to protect an Ultra Beast")
	replace_slot_card(game,own,"CSM1DC_028")
	check(processor.get_defender_modifier(own,state,enemy)==0,"Ultra Beast defense does not protect ordinary Pokémon")
	game.dispose()

func passive_damage_and_retreat() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var bench: PokemonSlot=state.players[0].bench[0]
	var enemy:=state.players[1].active_pokemon
	var rival: PokemonSlot=state.players[1].bench[0]
	var processor:=game.gsm.effect_processor
	replace_slot_card(game,own,"CSM1DC_030")
	replace_slot_card(game,enemy,"CSM1DC_121")
	replace_slot_card(game,rival,"CSM1aC_095")
	check(processor.get_attacker_modifier(own,state,enemy)==60,"Charizard counts both opposing GX Pokémon")
	check(processor.get_attacker_modifier(own,state,rival)==0,"Charizard does not boost Bench damage")
	replace_slot_card(game,own,"CSM1aC_028")
	check(processor.get_retreat_cost_modifier(own,state)<=-own.get_card_data().retreat_cost,"Litleo retreats freely against an opposing GX")
	replace_slot_card(game,enemy,"CSM1DC_028")
	replace_slot_card(game,rival,"CSM1DC_028")
	check(processor.get_retreat_cost_modifier(own,state)==0,"Litleo loses free retreat when the last opposing GX leaves")
	replace_slot_card(game,bench,"CSM1aC_099")
	check(game.act("retreat",0,0,bench,[]),"Salamence GX allows an allied non-GX to retreat with no Energy")
	check(processor.get_retreat_cost_modifier(bench,state)==0,"Salamence GX does not grant itself free retreat")
	replace_slot_card(game,own,"CSM1bC_014")
	check(processor.is_damage_prevented_by_defender_ability(enemy,own,state),"Shuckle GX blocks a zero-Energy attacker")
	put_energy(game,enemy,"CSM1DC_324")
	check(processor.is_damage_prevented_by_defender_ability(enemy,own,state),"Shuckle GX counts Double Colorless as two Energy")
	put_energy(game,enemy,"CSM1DC_FIR")
	check(not processor.is_damage_prevented_by_defender_ability(enemy,own,state),"three Energy units bypass Shuckle GX")
	check(not processor.is_attack_effect_prevented_by_defender_ability(enemy,own,state),"Shuckle GX allows attack effects")
	check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"passive rules conserve both decks")
	game.dispose()

func beast_ring_and_bill() -> void:
	for prizes in [2,3,4,5]:
		var game:=fixture()
		var state:=game.gsm.game_state
		var own:=state.players[0]
		var enemy:=state.players[1]
		var target: PokemonSlot=own.bench[0]
		replace_slot_card(game,target,"CSM1aC_095")
		while enemy.prizes.size()>prizes: enemy.deck.append(enemy.prizes.pop_back())
		var ring:=add_hand(game,"CSM1aC_125")
		var grass:=search_fixture(game,"CSM1DC_GRA",own.deck)
		var fire:=search_fixture(game,"CSM1DC_FIR",own.deck)
		var allowed: bool=prizes in [3,4]
		check(game.act("declare_trainer",0,ring)==allowed,"Beast Ring prize gate: "+str(prizes))
		if allowed:
			var step:=game.interaction.current_step()
			check(game.act("effect_choice",0,game.interaction.token,null,[step.items.find(grass),step.items.find(fire)]),"select two Beast Ring Energy cards")
			check(game.interaction.current_step().items==[target],"Beast Ring targets only the allied Ultra Beast")
			check(game.act("effect_choice",0,game.interaction.token,null,[0]),"attach both Energy to one Ultra Beast")
			check(grass in target.attached_energy and fire in target.attached_energy,"Beast Ring attaches both selected cards")
		check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"Beast Ring conserves both decks")
		game.dispose()
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0]
	var bill:=add_hand(game,"CSM1DC_307")
	check(not game.act("declare_trainer",0,bill),"Bill cannot be used as the only card in hand")
	var cost:=add_hand(game,"CSM1DC_FIR")
	check(game.act("declare_trainer",0,bill),"Bill declares when a hand card can be shuffled back")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"pay Bill's shuffle-back cost")
	check(own.hand.size()==3 and bill in own.discard_pile,"Bill draws exactly three cards and is discarded")
	check(cost not in own.discard_pile and game.gsm.count_player_total_cards(0)==60,"Bill shuffles its cost without losing cards")
	game.dispose()

func targeted_protection_and_devolve() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var enemy:=state.players[1].active_pokemon
	var processor:=game.gsm.effect_processor
	replace_slot_card(game,own,"CSM1cC_096")
	replace_slot_card(game,enemy,"CSM1aC_095")
	put_energy(game,own,"CSM1DC_FAI")
	put_energy(game,own,"CSM1DC_FIR")
	check(game.act("declare_attack",0,0),"Altaria GX attacks and installs its protection")
	check(processor.is_damage_prevented_by_defender_ability(enemy,own,state),"Altaria GX blocks opposing GX damage next turn")
	check(not processor.is_attack_effect_prevented_by_defender_ability(enemy,own,state),"Altaria GX allows opposing GX attack effects")
	replace_slot_card(game,enemy,"CSM1DC_028")
	check(not processor.is_damage_prevented_by_defender_ability(enemy,own,state),"ordinary attackers bypass Altaria GX protection")
	state.turn_number+=2
	replace_slot_card(game,enemy,"CSM1aC_095")
	check(not processor.is_damage_prevented_by_defender_ability(enemy,own,state),"Altaria GX protection expires")
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	own=state.players[0].active_pokemon
	enemy=state.players[1].active_pokemon
	replace_slot_card(game,own,"CSM1DC_174")
	var evolution:=add_hand(game,"CSM1DC_029",1)
	state.players[1].hand.erase(evolution)
	enemy.pokemon_stack.append(evolution)
	for uid in ["CSM1DC_MET","CSM1DC_FIR","CSM1DC_FIR"]: put_energy(game,own,uid)
	check(game.act("declare_attack",0,0),"Dialga declares Time Erosion against an evolved Pokémon")
	check(evolution in state.players[1].hand and enemy.pokemon_stack.size()==1,"Time Erosion returns only the top Evolution card")
	check(enemy.damage_counters==60,"devolution retains damage counters")
	check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"devolution conserves both decks")
	game.dispose()

func dragon_protection_and_recovery() -> void:
	for heads in [false,true]:
		var game:=fixture()
		var state:=game.gsm.game_state
		var own:=state.players[0].active_pokemon
		var enemy:=state.players[1].active_pokemon
		replace_slot_card(game,own,"CSM1cC_081")
		replace_slot_card(game,enemy,"CSM1aC_099")
		var processor:=game.gsm.effect_processor
		processor.coin_flipper=FixedCoins.new([heads])
		var item:=search_fixture(game,"CSM1DC_249",state.players[0].discard_pile)
		check(game.act("declare_ability",0,0,own),"Florges declares Wondrous Gift")
		if heads:
			check(game.interaction.current_step().items==[item],"Wondrous Gift offers only discarded Items")
			check(game.act("effect_choice",0,game.interaction.token,null,[0]),"choose the discarded Item")
			check(state.players[0].deck[0]==item,"Wondrous Gift returns the Item to the deck top")
		else:
			check(game.interaction==null and item in state.players[0].discard_pile,"tails leaves the discarded Item in place")
		check(not game.act("declare_ability",0,0,own),"Wondrous Gift is used up on either coin result")
		put_energy(game,own,"CSM1DC_FAI")
		put_energy(game,own,"CSM1DC_FAI")
		put_energy(game,own,"CSM1DC_FIR")
		check(game.act("declare_attack",0,0),"Florges declares Mist Guard")
		check(processor.is_damage_prevented_by_defender_ability(enemy,own,state),"Mist Guard blocks Dragon damage next turn")
		check(not processor.is_attack_effect_prevented_by_defender_ability(enemy,own,state),"Mist Guard allows Dragon attack effects")
		replace_slot_card(game,enemy,"CSM1DC_028")
		check(not processor.is_damage_prevented_by_defender_ability(enemy,own,state),"Mist Guard permits non-Dragon damage")
		check(game.gsm.count_player_total_cards(0)==60,"Florges recovery and attack conserve cards")
		game.dispose()

func route_search_and_entry() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var bench: PokemonSlot=state.players[0].bench[0]
	replace_slot_card(game,own,"CSM1cC_049")
	check(not game.act("declare_ability",0,0,own),"Lucario requires allied Garchomp")
	# Find Garchomp by its printed name rather than assuming a particular printing.
	for record: Dictionary in spec.cards:
		if record.name=="烈咬陆鲨":
			replace_slot_card(game,bench,record.set_code+"_"+record.card_index)
			break
	var card:=search_fixture(game,"CSM1DC_FIR",state.players[0].deck)
	check(game.act("declare_ability",0,0,own),"Lucario can search with Garchomp on the Bench")
	var step:=game.interaction.current_step()
	check(game.act("effect_choice",0,game.interaction.token,null,[step.items.find(card)]),"Lucario takes a chosen deck card")
	check(card in state.players[0].hand,"Lucario search resolves to the hand")
	check(not game.act("declare_ability",0,0,own),"Lucario search is once per turn")
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	var shuckle:=add_hand(game,"CSM1bC_013")
	var fire:=search_fixture(game,"CSM1DC_FIR",state.players[0].deck)
	check(game.act("bench",0,shuckle),"Shuckle is played from hand to the Bench")
	check(game.interaction!=null and game.interaction.current_step().id=="a_trigger_use","Shuckle immediately offers Fresh Squeezed")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"accept Fresh Squeezed")
	step=game.interaction.current_step()
	check(step.max_select==3,"Fresh Squeezed searches at most three Energy")
	check(game.act("effect_choice",0,game.interaction.token,null,[step.items.find(fire)]),"choose a basic Energy to discard")
	check(fire in state.players[0].discard_pile,"Fresh Squeezed discards the selected Energy")
	check(game.gsm.count_player_total_cards(0)==60,"Shuckle entry conserves cards")
	game.dispose()
	for count in [0,1,3]:
		game=fixture()
		state=game.gsm.game_state
		own=state.players[0].active_pokemon
		replace_slot_card(game,own,"CSM1DC_061")
		var opponent:=state.players[1]
		while opponent.bench.size()>count: opponent.deck.append_array(opponent.bench.pop_back().pokemon_stack)
		while opponent.bench.size()<count:
			var extra:=PokemonSlot.new()
			var extra_card:=add_hand(game,"CSM1DC_028",1)
			opponent.hand.erase(extra_card)
			extra.pokemon_stack.append(extra_card)
			opponent.bench.append(extra)
		put_energy(game,own,"CSM1DC_FIR")
		check(game.act("declare_attack",0,0),"Luvdisc searches against "+str(count)+" Benched Pokémon")
		if count>0:
			check(game.interaction.current_step().max_select==count,"Luvdisc search is capped by opposing Bench size")
			check(game.act("effect_choice",0,game.interaction.token,null,[]),"Luvdisc may choose no basic Pokémon")
		else: check(game.interaction==null,"Luvdisc has no selection against an empty Bench")
		check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"Luvdisc conserves both decks")
		game.dispose()

func run() -> void:
	spec=Catalog.battle_spec()
	ultra_beast_rules()
	passive_damage_and_retreat()
	beast_ring_and_bill()
	targeted_protection_and_devolve()
	dragon_protection_and_recovery()
	route_search_and_entry()
	if not failed: print("B_RESUME_PASS checks=",checked)
	quit(1 if failed else 0)
