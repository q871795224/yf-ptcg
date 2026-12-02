extends "b_remaining_check.gd"

func deck_ordering() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var potion:=search_fixture(game,"CSM1DC_237",player.deck)
	var pokemon:=search_fixture(game,"CSM1DC_028",player.deck)
	var energy:=search_fixture(game,"CSM1DC_FIR",player.deck)
	var nav:=add_hand(game,"CSM1DC_256")
	check(game.act("declare_trainer",0,nav),"PokéNav privately inspects the top three")
	var step:=game.interaction.current_step()
	check(step.card_items.size()==3 and potion not in step.items,"PokéNav filters Items from its three-card view")
	check(game.act("effect_choice",0,game.interaction.token,null,[step.items.find(energy)]),"PokéNav selects Energy")
	step=game.interaction.current_step()
	check(game.act("effect_choice",0,game.interaction.token,null,[step.items.find(potion),step.items.find(pokemon)]),"PokéNav orders the unchosen cards")
	check(player.deck[0]==potion and player.deck[1]==pokemon and energy in player.hand,"PokéNav preserves the chosen remaining order")
	check(game.gsm.count_player_total_cards(0)==60,"PokéNav conserves cards")
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	player=state.players[0]
	var jirachi:=player.active_pokemon
	replace_slot_card(game,jirachi,"CSM1aC_077")
	var item:=search_fixture(game,"CSM1DC_237",player.deck)
	check(game.act("declare_ability",0,0,jirachi),"Jirachi uses Stellar Wish while Active")
	step=game.interaction.current_step()
	check(step.card_items.size()==5,"Stellar Wish inspects only five cards")
	check(game.act("effect_choice",0,game.interaction.token,null,[step.items.find(item)]),"Stellar Wish selects its Trainer")
	check(item in player.hand and jirachi.status_conditions.asleep,"Stellar Wish takes the Trainer and puts Jirachi to sleep")
	game.dispose()

func energy_transfer_paths() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var reserve: PokemonSlot=state.players[0].bench[0]
	replace_slot_card(game,reserve,"CSM1cC_018")
	var water:=put_energy(game,reserve,"CSM1DC_WAT")
	var water2:=put_energy(game,reserve,"CSM1DC_WAT")
	for energy in [water,water2]:
		check(game.act("declare_ability",0,0,reserve),"Quagsire can repeatedly use Wash Out")
		var step:=game.interaction.current_step()
		check(game.act("effect_choice",0,game.interaction.token,null,[step.items.find(energy)]),"Wash Out transfers one Water Energy")
	check(own.attached_energy==[water,water2] and reserve.attached_energy.is_empty(),"both transfers reach the Active Pokémon")
	check(not state.energy_attached_this_turn,"moving Energy does not use the turn's hand attachment")
	var fire:=put_energy(game,own,"CSM1DC_FIR")
	var articuno:=add_hand(game,"CSM1cC_016")
	check(game.act("bench",0,articuno),"Articuno GX enters from hand")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"accept Legendary Ascent")
	var step:=game.interaction.current_step()
	check(fire not in step.items and water in step.items,"Legendary Ascent selects only Water Energy")
	check(game.act("effect_choice",0,game.interaction.token,null,[step.items.find(water)]),"Legendary Ascent selects a Water Energy")
	check(state.players[0].active_pokemon.get_top_card()==articuno and water in state.players[0].active_pokemon.attached_energy,"Articuno switches in before receiving Energy")
	check(fire in own.attached_energy and water2 in own.attached_energy,"unchosen Energy stays with the former Active")
	check(game.gsm.count_player_total_cards(0)==60,"Energy movement conserves cards")
	game.dispose()

func paired_items() -> void:
	for herb in [false,true]:
		var game:=fixture()
		var state:=game.gsm.game_state
		var own:=state.players[0].active_pokemon
		replace_slot_card(game,own,"CSM1aC_095")
		own.damage_counters=100
		own.set_status("poisoned",true)
		own.set_status("burned",true)
		var uid: String="CSM1DC_259" if herb else "CSM1bC_120"
		var first:=add_hand(game,uid)
		var second:=add_hand(game,uid)
		var rival: PokemonSlot=state.players[1].bench[0]
		check(game.act("declare_trainer",0,first),"paired Item declares")
		var step:=game.interaction.current_step()
		var pair_index:=0
		for i in step.items.size():
			if int(step.items[i].number)==2: pair_index=i
		check(game.act("effect_choice",0,game.interaction.token,null,[pair_index]),"select simultaneous use of two cards")
		check(game.act("effect_choice",0,game.interaction.token,null,[0]),"select the second physical Item")
		if not herb: check(game.act("effect_choice",0,game.interaction.token,null,[0]),"Custom Catcher chooses the opposing Bench")
		check(first in state.players[0].discard_pile and second in state.players[0].discard_pile,"both Items are spent for one effect")
		if herb: check(own.damage_counters==10 and not own.has_any_status(),"two Mixed Herbs heal ninety and cure all conditions")
		else: check(state.players[1].active_pokemon==rival,"two Custom Catchers perform the chosen switch")
		check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"paired Items conserve both decks")
		game.dispose()

func staged_trainers() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var reporter:=add_hand(game,"CSM1DC_291")
	var drawn:=search_fixture(game,"CSM1DC_FIR",player.deck)
	check(game.act("declare_trainer",0,reporter),"TV Reporter declares")
	var step:=game.interaction.current_step()
	check(drawn in step.items,"Reporter permits discarding a newly drawn card")
	check(game.act("effect_choice",0,game.interaction.token,null,[step.items.find(drawn)]),"choose one of Reporter's new cards")
	check(player.hand.size()==2 and drawn in player.discard_pile,"Reporter draws three before discarding one")
	check(game.gsm.count_player_total_cards(0)==60,"Reporter conserves cards")
	game.dispose()
	for heads in [false,true]:
		game=fixture()
		state=game.gsm.game_state
		player=state.players[0]
		game.gsm.effect_processor.coin_flipper=FixedCoins.new([heads])
		var kahili:=add_hand(game,"CSM1DC_277")
		check(game.act("declare_trainer",0,kahili),"Kahili draws and flips")
		check((kahili in player.hand)==heads and (kahili in player.discard_pile)==not heads,"Kahili returns only on heads")
		check(state.supporter_used_this_turn,"returned Kahili still consumes the turn's Supporter")
		check(game.gsm.count_player_total_cards(0)==60,"Kahili conserves cards")
		game.dispose()

func run() -> void:
	spec=Catalog.battle_spec()
	deck_ordering()
	energy_transfer_paths()
	paired_items()
	staged_trainers()
	if not failed: print("B_WORKFLOW_PASS checks=",checked)
	quit(1 if failed else 0)
