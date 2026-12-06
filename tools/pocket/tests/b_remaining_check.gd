extends "b_resume_check.gd"

func replace_named(game: Match,target: PokemonSlot,name: String) -> void:
	for record: Dictionary in spec.cards:
		if record.name==name:
			replace_slot_card(game,target,record.set_code+"_"+record.card_index)
			return
	check(false,"named fixture exists: "+name)

func add_bench(game: Match,uid: String,side:=0) -> PokemonSlot:
	var card:=add_hand(game,uid,side)
	game.gsm.game_state.players[side].hand.erase(card)
	var target:=PokemonSlot.new()
	target.pokemon_stack.append(card)
	game.gsm.game_state.players[side].bench.append(target)
	return target

func add_lost_supporter(game: Match) -> void:
	var card:=add_hand(game,"CSM1DC_284",1)
	var player:=game.gsm.game_state.players[1]
	player.hand.erase(card)
	player.lost_zone.append(card)

func alternate_wins() -> void:
	for kind in ["hand","damage","lost"]:
		var game:=fixture()
		var state:=game.gsm.game_state
		var own:=state.players[0]
		var uid: String={"hand":"CSM1aC_036","damage":"CSM1aC_035","lost":"CSM1aC_037"}[kind]
		replace_slot_card(game,own.active_pokemon,uid)
		var source:=own.active_pokemon
		if kind=="hand":
			for i in 34: add_hand(game,"CSM1DC_FIR")
		elif kind=="lost":
			for i in 11: add_lost_supporter(game)
		else:
			replace_slot_card(game,own.bench[0],"CSM1aC_095")
			for i in 4: add_bench(game,"CSM1aC_095")
			for target: PokemonSlot in own.bench: target.damage_counters=130
		check(not game.act("declare_ability",0,0,source),"Unown below threshold: "+kind)
		if kind=="hand": add_hand(game,"CSM1DC_FIR")
		elif kind=="lost": add_lost_supporter(game)
		else: own.bench[0].damage_counters+=10
		check(game.act("declare_ability",0,0,source),"Unown wins at the exact threshold: "+kind)
		check(state.is_game_over() and state.winner_index==0,"alternate win reaches normal game-over state")
		check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"alternate win conserves both decks")
		game.dispose()

func passive_boundaries() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var reserve: PokemonSlot=state.players[0].bench[0]
	var enemy:=state.players[1].active_pokemon
	var processor:=game.gsm.effect_processor
	replace_slot_card(game,own,"CSM1aC_020")
	replace_slot_card(game,reserve,"CSM1aC_020")
	check(processor.get_burn_damage_bonus(enemy,state)==40,"two Infernape still make Burn total sixty")
	check(processor.get_burn_damage_bonus(state.players[1].bench[0],state)==0,"Infernape does not enhance Bench Burn")
	replace_slot_card(game,reserve,"CSM1cC_034")
	replace_named(game,own,"弱丁鱼GX")
	var printed_hp:=own.get_card_data().hp
	check(processor.get_effective_max_hp(own,state)==printed_hp+20,"Schooling raises Wishiwashi GX HP by twenty")
	check(processor.get_attacker_modifier(own,state,enemy)==20,"Schooling raises Active damage by twenty")
	check(processor.get_attacker_modifier(own,state,state.players[1].bench[0])==0,"Schooling leaves Bench damage unchanged")
	replace_slot_card(game,reserve,"CSM1bC_024")
	replace_slot_card(game,own,"CSM1DC_001")
	check(processor.get_weakness_value_override(enemy,own,state)=="x1","Cherrim removes allied Grass weakness")
	replace_slot_card(game,own,"CSM1DC_028")
	check(processor.get_weakness_value_override(enemy,own,state)!="x1","Cherrim leaves other weaknesses intact")
	replace_slot_card(game,reserve,"CSM1bC_017")
	replace_slot_card(game,enemy,"CSM1aC_095")
	put_energy(game,own,"CSM1DC_GRA")
	check(processor.is_damage_prevented_by_defender_ability(enemy,own,state),"Sceptile shields a Grass-powered ally from an Ultra Beast")
	check(not processor.is_attack_effect_prevented_by_defender_ability(enemy,own,state),"Sceptile does not prevent attack effects")
	replace_slot_card(game,enemy,"CSM1DC_028")
	check(not processor.is_damage_prevented_by_defender_ability(enemy,own,state),"ordinary attackers bypass Sceptile")
	replace_slot_card(game,own,"CSM1cC_052")
	check(processor.get_attacker_modifier(own,state,enemy)==60 and processor.get_defender_modifier(own,state,enemy)==-30,"Tyrant Heart works at equal field counts")
	add_bench(game,"CSM1DC_028")
	check(processor.get_attacker_modifier(own,state,enemy)==0 and processor.get_defender_modifier(own,state,enemy)==0,"Tyrant Heart switches off with a larger own field")
	game.dispose()

func counter_moves_and_extra_turn() -> void:
	for uid in ["CSM1DC_108","CSM1DC_195"]:
		var game:=fixture()
		var state:=game.gsm.game_state
		var own:=state.players[0].active_pokemon
		var reserve: PokemonSlot=state.players[0].bench[0]
		var enemy:=state.players[1].active_pokemon
		replace_slot_card(game,own,uid)
		replace_slot_card(game,enemy,"CSM1aC_095")
		replace_slot_card(game,reserve,"CSM1aC_095")
		own.damage_counters=50
		reserve.damage_counters=30
		put_energy(game,own,"CSM1DC_324")
		put_energy(game,own,"CSM1DC_FAI")
		if uid=="CSM1DC_195": put_energy(game,own,"CSM1DC_FAI")
		check(game.act("declare_attack",0,0 if uid=="CSM1DC_108" else 2),"field counter transfer declares")
		check(enemy.damage_counters==(70 if uid=="CSM1DC_108" else 80),"field transfer places exact counters")
		check(own.damage_counters==(10 if uid=="CSM1DC_108" else 0) and reserve.damage_counters==0,"field transfer removes only the transferred counters")
		check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"counter transfer conserves cards")
		game.dispose()
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	replace_slot_card(game,own,"CSM1aC_081")
	replace_slot_card(game,state.players[1].active_pokemon,"CSM1aC_099")
	for uid in ["CSM1DC_MET","CSM1DC_MET","CSM1DC_MET","CSM1DC_324"]: put_energy(game,own,uid)
	var turn:=state.turn_number
	check(game.act("declare_attack",0,2),"Timeless GX declares")
	check(state.current_player_index==0 and state.turn_number==turn+1,"Timeless GX gives the same player a new turn")
	check(game.gsm.gx_used[0] and not state.vstar_power_used[0],"extra GX turn does not consume a VSTAR power")
	check(game.act("end",0) and state.current_player_index==1,"only one extra turn is granted")
	game.dispose()

func search_constraints_and_survival() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var support:=search_fixture(game,"CSM1DC_284",state.players[0].deck)
	var support2:=search_fixture(game,"CSM1DC_285",state.players[0].deck)
	var stadium:=search_fixture(game,"CSM1DC_315",state.players[0].deck)
	replace_slot_card(game,own,"CSM1DC_140")
	put_energy(game,own,"CSM1DC_FIG")
	check(game.act("declare_attack",0,0),"Diamond Gate searches")
	var step:=game.interaction.current_step()
	check(not game.act("effect_choice",0,game.interaction.token,null,[step.items.find(support),step.items.find(support2)]),"Diamond Gate rejects two Supporters")
	check(game.act("effect_choice",0,game.interaction.token,null,[step.items.find(support),step.items.find(stadium)]),"Diamond Gate takes one Supporter and one Stadium")
	check(support in state.players[0].hand and stadium in state.players[0].hand,"Diamond Gate moves both chosen cards")
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	own=state.players[0].active_pokemon
	replace_slot_card(game,own,"CSM1aC_011")
	var chosen:=search_fixture(game,"CSM1DC_FIG",state.players[0].deck)
	check(game.act("declare_ability",0,0,own),"Smooth Over declares")
	step=game.interaction.current_step()
	check(game.act("effect_choice",0,game.interaction.token,null,[step.items.find(chosen)]),"Smooth Over selects a deck card")
	check(state.players[0].deck[0]==chosen,"Smooth Over shuffles only the remaining deck")
	game.dispose()
	for damaged in [false,true]:
		game=fixture()
		state=game.gsm.game_state
		own=state.players[0].active_pokemon
		var enemy:=state.players[1].active_pokemon
		replace_slot_card(game,own,"CSM1cC_039")
		replace_slot_card(game,enemy,"CSM1aC_099")
		own.damage_counters=10 if damaged else 0
		var processor:=game.gsm.effect_processor
		var previous:=own.damage_counters
		own.damage_counters=300
		check(processor.apply_attack_damage_survival_tool(own,enemy,state,previous)==not damaged,"Sturdy applies only from full HP")
		if not damaged: check(processor.get_effective_remaining_hp(own,state)==10,"Sturdy leaves exactly ten HP")
		game.dispose()

func double_tool_cleanup() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	replace_slot_card(game,own,"CSM1aC_086")
	for uid in ["CSM1aC_129","CSM1aC_131"]:
		var tool:=add_hand(game,uid)
		check(game.act("declare_tool",0,tool),"Genesect GX can declare another Tool")
		var step:=game.interaction.current_step()
		check(game.act("effect_choice",0,game.interaction.token,null,[step.items.find(own)]),"Genesect GX attaches the Tool")
	check(own.attached_tools.size()==2,"Double Drive allows two attached Tools")
	var keep:=own.attached_tools[1]
	own.effects.append({"type":"ability_disabled","turn":state.turn_number})
	check(not game.gsm._enforce_current_tool_limits(),"losing Double Drive requires cleanup")
	game.ensure_pending_interaction()
	check(game.interaction!=null and game.interaction.kind=="tool_limit_cleanup","cleanup uses the normal selection UI")
	check(game.act("effect_choice",0,game.interaction.token,null,[1]),"owner chooses which Tool to keep")
	check(own.attached_tools==[keep] and game.gsm.get_pending_decision_snapshot().is_empty(),"cleanup leaves one chosen Tool and resumes play")
	check(game.gsm.count_player_total_cards(0)==60,"Tool cleanup conserves cards")
	game.dispose()

func freezing_gaze_blocks_ai_restoration() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var enemy:=state.players[1].active_pokemon
	var original_enemy:=enemy.get_card_data()
	var darkrai:=add_hand(game,"CSM1bC_086")
	player.hand.erase(darkrai)
	player.discard_pile.append(darkrai)
	var index:=player.discard_pile.find(darkrai)
	replace_slot_card(game,enemy,"CSM1cC_026")
	check(game.opponent_action(0).get("action")!="discard_ability","AI skips Restoration under Freezing Gaze")
	check(not game.act("declare_discard_ability",0,index),"engine rejects Restoration under Freezing Gaze")
	enemy.get_top_card().card_data=original_enemy
	var action:=game.opponent_action(0)
	check(action.get("action")=="discard_ability" and action.get("index")==index,"AI chooses legal Restoration after Freezing Gaze leaves")
	check(game.act("declare_discard_ability",0,index),"legal Restoration completes")
	check(player.bench.back().get_top_card()==darkrai,"Restoration moves Darkrai to the Bench")
	game.dispose()

func call_and_retreat_can_promote_the_searched_pokemon() -> void:
	var game:=fixture()
	var player:=game.gsm.game_state.players[0]
	var original_active:=player.active_pokemon
	var original_bench: PokemonSlot=player.bench[0]
	replace_slot_card(game,original_active,"CSM1DC_207")
	put_energy(game,original_active,"CSM1DC_FIR")
	var summoned:=add_hand(game,"CSM1DC_028")
	player.hand.erase(summoned)
	player.deck.append(summoned)
	check(game.act("declare_attack",0,0),"Call and Retreat starts the deck search")
	var search:=game.interaction.current_step()
	check(summoned in search.items,"the search offers the Basic Pokémon")
	check(game.act("effect_choice",0,game.interaction.token,null,[search.items.find(summoned)]),
		"Call and Retreat accepts the searched Pokémon")
	var switch_step:=game.interaction.current_step()
	check(switch_step.id=="b_call_switch" and switch_step.items==[original_bench,summoned],
		"switch choice includes both the existing Bench slot and the newly searched card")
	check(game.act("effect_choice",0,game.interaction.token,null,[1]),"choose the newly searched card")
	check(player.active_pokemon.get_top_card()==summoned and original_active in player.bench,
		"the newly searched Pokémon becomes Active")
	check(game.gsm.count_player_total_cards(0)==60,"Call and Retreat conserves cards")
	game.dispose()

func run() -> void:
	spec=Catalog.battle_spec()
	alternate_wins()
	passive_boundaries()
	counter_moves_and_extra_turn()
	search_constraints_and_survival()
	double_tool_cleanup()
	freezing_gaze_blocks_ai_restoration()
	call_and_retreat_can_promote_the_searched_pokemon()
	if not failed: print("B_REMAINING_PASS checks=",checked)
	quit(1 if failed else 0)
