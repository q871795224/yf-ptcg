extends "a_shared_engine_check.gd"

func attach_fixture(game: Match,slot: PokemonSlot,uid: String,side:=0) -> CardInstance:
	var card:=add_hand(game,uid,side)
	game.gsm.game_state.players[side].hand.erase(card)
	card.face_up=true
	slot.attached_energy.append(card)
	return card

func choose(game: Match,indices: Array) -> bool:
	return game.interaction!=null and game.act("effect_choice",game.interaction.chooser(),game.interaction.token,null,indices)

func baton() -> void:
	for transfer in [false,true]:
		var game:=fixture()
		var state:=game.gsm.game_state
		var p:=state.players[0]
		var victim:=p.active_pokemon
		var receiver:=p.bench[0]
		check(game.act("declare_tool",0,add_hand(game,"CSM1DC_273"),victim),"Wishful Baton attaches normally")
		check(choose(game,[0]),"choose actual Baton attachment target")
		for n in 3: attach_fixture(game,victim,"CSM1DC_FIR")
		promote_gx(game,1); energy(game,3,1)
		state.current_player_index=1; state.turn_number=6
		check(game.act("declare_attack",1,0),"opponent deals attack-damage KO")
		check(game.interaction!=null and game.interaction.current_step().id=="a_baton_energy","one Bench and three Energy still offer optional Baton choice")
		check(choose(game,[0,1] if transfer else []),"choose two Energy or decline Baton")
		if transfer:
			check(game.interaction.current_step().id=="a_baton_target","Baton asks for actual receiving Bench")
			check(choose(game,[0]),"Baton receiver selected")
		check(receiver.attached_energy.size()==(2 if transfer else 0),"Baton moves exactly selected Energy")
		check(victim.get_top_card() in p.discard_pile,"Baton finalizes knockout")
		check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"Baton conserves both decks")
		game.dispose()

func counters() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	replace_slot_card(game,own,"CSM1DC_198")
	attach_fixture(game,own,"CSM1DC_FAI"); attach_fixture(game,own,"CSM1DC_FIR")
	var enemy:=state.players[1].active_pokemon
	var bench:=state.players[1].bench[0]
	enemy.damage_counters=20; bench.damage_counters=10
	check(game.act("declare_attack",0,1),"Magic Swap declaration")
	check(not choose(game,[[0,3]]),"Magic Swap cannot remove more counters than present")
	check(choose(game,[[0,2]]),"Magic Swap removes two counters")
	check(game.interaction.current_step().id=="a_counter_place","Magic Swap opens distribution")
	check(not choose(game,[[1,1]]),"Magic Swap must place exactly the removed total")
	check(choose(game,[[1,2]]),"Magic Swap places selected counters on Bench")
	check(enemy.damage_counters==0 and bench.damage_counters==30,"Magic Swap conserves total counters across real targets")
	game.dispose()
	game=fixture(); state=game.gsm.game_state
	own=state.players[0].active_pokemon
	replace_slot_card(game,own,"CSM1DC_198")
	attach_fixture(game,own,"CSM1DC_FAI"); attach_fixture(game,own,"CSM1DC_FIR")
	state.players[1].active_pokemon.damage_counters=20
	replace_slot_card(game,state.players[1].bench[0],"CSM1DC_123")
	check(game.act("declare_attack",0,1) and choose(game,[[0,2]]),"Magic Swap with Machoke on Bench")
	check(state.players[1].bench[0] not in game.interaction.current_step().target_items,"Machoke blocks redistributed counters on Bench")
	check(choose(game,[[0,2]]),"Magic Swap can return counters to unprotected Active")
	game.dispose()
	game=fixture(); state=game.gsm.game_state
	own=state.players[0].active_pokemon
	bench=state.players[0].bench[0]
	own.damage_counters=30; bench.damage_counters=50
	check(game.act("declare_trainer",0,add_hand(game,"CSM1DC_244")),"Damage Mover normal declaration")
	check(choose(game,[0]) and choose(game,[0]),"Damage Mover selects source then different target")
	check(own.damage_counters==0 and bench.get_top_card() in state.players[0].discard_pile,"Damage Mover transfers three counters and can cause KO")
	check(game.gsm.count_player_total_cards(0)==60,"Damage Mover KO conserves cards")
	game.dispose()

func deck_evolution_and_stadium() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var p:=state.players[0]
	var own:=p.active_pokemon
	replace_slot_card(game,own,"CSM1cC_101")
	var evo:=add_hand(game,"CSM1aC_034")
	p.hand.erase(evo); p.deck.push_front(evo)
	check(game.act("declare_play_stadium",0,add_hand(game,"CSM1DC_322")),"Po Town enters")
	state.turn_number=1; own.turn_played=1
	check(game.act("attach",0,add_hand(game,"CSM1DC_PSY"),own),"first-turn Energy Evolution trigger from actual hand attachment")
	check(game.interaction!=null and game.interaction.current_step().id=="a_trigger_use","Energy Evolution opens immediate optional window")
	check(choose(game,[0]),"accept Energy Evolution")
	check(choose(game,[game.interaction.current_step().items.find(evo)]),"choose matching Psychic evolution from deck")
	check(own.get_pokemon_name()=="太阳伊布GX" and own.damage_counters==0,"deck evolution works on first turn without Po Town hand-evolution counters")
	check(evo.face_up and game.gsm.count_player_total_cards(0)==60,"deck evolution exposes field card and conserves deck")
	game.dispose()
	game=fixture(); state=game.gsm.game_state
	check(game.act("declare_play_stadium",0,add_hand(game,"CSM1DC_319")),"Brooklet Hill enters")
	for side in 2:
		state.current_player_index=side; state.turn_number=5+side
		p=state.players[side]
		var water:=add_hand(game,"CSM1DC_054",side)
		p.hand.erase(water); p.deck.append(water)
		check(game.act("declare_stadium",side),"both sides can use Brooklet Hill")
		check(choose(game,[game.interaction.current_step().items.find(water)]),"Brooklet searches acting player's deck")
		check(p.bench.back().get_top_card()==water and water.face_up,"Brooklet benches acting player's Water Basic")
		check(not game.gsm.can_use_stadium_effect(side),"Brooklet is once per turn for each side")
	game.dispose()

func devolve_clears_effects() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var enemy:=state.players[1].active_pokemon
	var evolved:=add_hand(game,"CSM1DC_029",1)
	state.players[1].hand.erase(evolved); enemy.pokemon_stack.append(evolved)
	enemy.effects.append({"type":"attack_lock_all","turn":state.turn_number})
	enemy.set_status("poisoned",true)
	var effect:=preload("res://AUtility.gd").new("devolve")
	effect.execute(state.players[0].active_pokemon.get_top_card(),[],state)
	check(enemy.get_pokemon_name()=="小火龙" and enemy.effects.is_empty() and not enemy.has_any_status(),"devolution removes attack effects and status")
	game.dispose()

func prizes_taken() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var card:=own.get_top_card()
	preload("res://APrizeEffect.gd").new("take").resolve(card,state,{"a_prize_card":[state.players[0].prizes[0]]})
	preload("res://APrizeEffect.gd").new("add_opponent").resolve(state.players[1].active_pokemon.get_top_card(),state,{})
	check(state.players[0].prizes.size()==7,"new prize cards can increase remaining total beyond six")
	replace_slot_card(game,own,"CSM1DC_049")
	check(game.gsm.get_attack_preview_damage(0,0)==50,"Salazzle counts one actual prize taken after two prizes were added")
	game.dispose()

func multi_energy_movement() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	replace_slot_card(game,own,"CSM1DC_204")
	var double:=attach_fixture(game,own,"CSM1DC_324")
	attach_fixture(game,own,"CSM1DC_FIR")
	check(game.act("declare_attack",0,1),"Drampa's Power Cyclone declares with Double Colorless")
	check(game.interaction!=null and double in game.interaction.current_step().items,"Energy movement can select a whole Double Colorless card")
	if game.interaction!=null and double in game.interaction.current_step().items:
		check(choose(game,[game.interaction.current_step().items.find(double)]),"select Double Colorless to move")
		check(choose(game,[[0,0]]),"assign whole Energy card to Bench")
		check(double in state.players[0].bench[0].attached_energy and own.attached_energy.size()==1,"Energy movement preserves the unsplit special Energy card")
	game.dispose()

func run() -> void:
	spec=JSON.parse_string(FileAccess.get_file_as_string("res://data.json"))
	baton()
	counters()
	deck_evolution_and_stadium()
	devolve_clears_effects()
	prizes_taken()
	multi_energy_movement()
	if not failed: print("A_TRANSFER_ENGINE_PASS checks=",checked)
	quit(1 if failed else 0)
