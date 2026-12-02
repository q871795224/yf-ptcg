extends "b_remaining_check.gd"

func choose_cards(game: Match,cards: Array) -> bool:
	if game.interaction==null: check(false,"expected a card selection"); return false
	var step:=game.interaction.current_step()
	var indices: Array=[]
	for card: Variant in cards:
		indices.append(step.items.find(card))
	return game.act("effect_choice",game.interaction.chooser(),game.interaction.token,null,indices)

func total(game: Match) -> void:
	check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"both physical decks conserve sixty cards")

func hand_abilities_and_harmonics() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var original:=state.players[0].active_pokemon
	var minior:=add_hand(game,"CSM1cC_062")
	check(game.act("declare_hand_ability",0,minior),"Minior uses Starfall from hand")
	check(state.players[0].active_pokemon.get_top_card()==minior and original in state.players[0].bench,"Starfall brings Minior directly Active and benches former Active")
	var trumbeak:=add_hand(game,"CSM1cC_110")
	var supporter:=add_hand(game,"CSM1DC_284",1)
	state.players[1].hand.erase(supporter)
	state.players[1].deck.push_front(supporter)
	check(game.act("declare_hand_ability",0,trumbeak),"Trumbeak declares from hand")
	check(choose_cards(game,[supporter]),"Mountain Pass chooses the top Supporter")
	check(trumbeak in state.players[0].lost_zone and supporter in state.players[1].lost_zone,"Mountain Pass loses itself and the selected Supporter")
	check(not game.act("declare_hand_ability",0,trumbeak),"a lost Trumbeak cannot activate again")
	replace_slot_card(game,state.players[0].bench[0],"CSM1DC_076")
	var first:=add_hand(game,"CSM1DC_FIR")
	var second:=add_hand(game,"CSM1DC_WAT")
	var third:=add_hand(game,"CSM1DC_GRA")
	var active:=state.players[0].active_pokemon
	check(game.act("attach",0,first,active),"Harmonics first manual attachment")
	check(game.interaction!=null and game.interaction.kind=="b_harmony","Harmonics offers an optional second Energy")
	check(choose_cards(game,[second]),"Harmonics chooses the second Energy")
	check(active.attached_energy==[first,second] and game.interaction==null,"Harmonics attaches to the same Pokémon without a third prompt")
	check(not game.act("attach",0,third,active),"Harmonics still uses this turn's manual attachment")
	total(game)
	game.dispose()

func evolution_and_bomb() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	replace_slot_card(game,own,"CSM1bC_009")
	var basic: PokemonSlot=state.players[0].bench[0]
	replace_slot_card(game,basic,"CSM1DC_028")
	basic.turn_played=state.turn_number
	var charizard:=add_hand(game,"CSM1DC_030")
	check(game.act("declare_ability",0,0,own),"Meganium can evolve a newly played Basic")
	check(choose_cards(game,[charizard]),"Early Ripening Herb selects the Stage 2")
	check(game.act("effect_choice",0,game.interaction.token,null,[[0,1]]),"assign Stage 2 to its Basic")
	check(basic.get_top_card()==charizard and basic.pokemon_stack.size()==2,"Meganium skips Stage 1")
	check(not game.act("declare_ability",0,0,own),"Meganium is once per turn")
	total(game)
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	own=state.players[0].active_pokemon
	replace_slot_card(game,own,"CSM1bC_011")
	var former:=own.get_top_card()
	own.damage_counters=20
	var attached:=put_energy(game,own,"CSM1DC_GRA")
	var jumpluff:=search_fixture(game,"CSM1bC_012",state.players[0].deck)
	check(game.act("declare_ability",0,0,own),"Skiploom searches for Jumpluff")
	check(choose_cards(game,[jumpluff]),"Skiploom selects Jumpluff")
	check(state.players[0].active_pokemon.get_top_card()==jumpluff and state.players[0].active_pokemon.damage_counters==0,"Sky-High Claws replaces the entire old slot")
	check(former in state.players[0].lost_zone and attached in state.players[0].lost_zone,"Skiploom and attached Energy enter the Lost Zone")
	total(game)
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	var electrode: PokemonSlot=state.players[0].bench[0]
	replace_slot_card(game,electrode,"CSM1bC_050")
	var energy:=put_energy(game,electrode,"CSM1DC_LIG")
	var recipient:=state.players[0].active_pokemon
	check(game.act("declare_ability",0,0,electrode),"Electrode GX uses Energy Bomb")
	check(choose_cards(game,[energy]),"Energy Bomb may recover its own former attached Energy")
	check(game.act("effect_choice",0,game.interaction.token,null,[[0,0]]),"Energy Bomb attaches to a non-GX")
	check(energy in recipient.attached_energy and electrode not in state.players[0].bench,"Energy Bomb accelerates and knocks out Electrode")
	var pending:=game.gsm.get_pending_decision_snapshot()
	check(pending.kind=="take_prize" and pending.count==2,"self-KO gives the opponent two GX prizes")
	total(game)
	game.dispose()

func fossil_and_setup() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var fossil:=add_hand(game,"CSM1cC_125")
	check(fossil.card_data.card_type=="Item" and not game.gsm.can_setup_card(0,fossil),"Fossil is an Item and cannot be a starter")
	check(game.act("declare_trainer",0,fossil),"Mysterious Fossil plays as an Item")
	var slot: PokemonSlot=state.players[0].bench.back()
	check(slot.get_top_card()==fossil and slot.get_max_hp()==60 and slot.get_card_data().is_basic_pokemon(),"on the field Fossil is a sixty-HP Basic")
	check(fossil.card_data.card_type=="Item","Fossil's physical data stays Item")
	var aerodactyl:=add_hand(game,"CSM1cC_063")
	# Select the actual Fossil evolution present in the pinned launch pool.
	var found:=false
	for record: Dictionary in spec.cards:
		if record.get("evolves_from","")=="谜之化石":
			aerodactyl.card_data=CardData.from_dict(record)
			found=true
			break
	check(found,"launch pool contains a Fossil evolution")
	slot.turn_played=state.turn_number-2
	check(game.act("evolve",0,aerodactyl,slot),"Fossil evolves using the field Basic identity")
	check(slot.get_card_data().field_pokemon_hp==0 and slot.pokemon_stack[0].card_data.card_type=="Item","evolved fossil keeps its Item under the evolution")
	var second:=add_hand(game,"CSM1cC_125")
	check(game.act("declare_trainer",0,second),"a second Fossil plays")
	var second_slot: PokemonSlot=state.players[0].bench.back()
	second_slot.effects.append({"type":"ability_disabled","turn":state.turn_number})
	check(game.act("declare_ability",0,0,second_slot),"voluntary Fossil discard works even under ability suppression")
	check(second in state.players[0].discard_pile and second_slot not in state.players[0].bench,"discarding Fossil removes it without a KO")
	check(game.gsm.get_pending_decision_snapshot().is_empty(),"voluntary Fossil discard grants no prize")
	var third:=add_hand(game,"CSM1cC_125")
	check(game.act("declare_trainer",0,third),"a Fossil can be played again for a return-to-hand check")
	var third_slot: PokemonSlot=state.players[0].bench.back()
	var outgoing:=state.players[0].active_pokemon
	check(preload("res://scripts/engine/BattleFieldTransitionService.gd").switch_active_with_bench(state,0,third_slot,"fossil_test"),"Fossil can be switched into Active")
	check(not game.gsm.rule_validator.can_retreat(state,0,game.gsm.effect_processor),"an Active Fossil cannot retreat even for zero Energy")
	check(preload("res://scripts/engine/BattleFieldTransitionService.gd").switch_active_with_bench(state,0,outgoing,"fossil_test"),"switch Fossil back to the Bench")
	preload("res://AFieldMotion.gd").new("own","hand").execute(outgoing.get_top_card(),[{"a_motion_targets":[third_slot]}],state)
	check(third in state.players[0].hand and third.card_data.card_type=="Item" and not third.is_basic_pokemon(),"a returned Fossil is an Item again")
	var manectric:=add_hand(game,"CSM1bC_058")
	state.first_player_index=1
	check(game.gsm.can_setup_card(0,manectric) and not game.gsm.can_setup_card(1,manectric),"Voltage Start allows only the second player's setup")
	total(game)
	game.dispose()

func beast_ball_and_jirachi() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var beast:=add_hand(game,"CSM1aC_095")
	player.hand.erase(beast)
	player.deck.append(player.prizes[0])
	player.prizes[0]=beast
	for prize: CardInstance in player.prizes: prize.face_up=false
	player.reset_prize_layout()
	var ball:=add_hand(game,"CSM1aC_119")
	check(game.act("declare_trainer",0,ball),"Beast Ball inspects facedown prizes")
	check(choose_cards(game,[beast]),"Beast Ball selects an Ultra Beast")
	check(beast in player.hand and ball in player.prizes and player.prizes.size()==6,"Beast Ball physically replaces the prize")
	check(not ball.face_up,"Beast Ball becomes a facedown prize")
	total(game)
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	player=state.players[0]
	var jirachi:=add_hand(game,"CSM1aC_078")
	player.hand.erase(jirachi)
	player.deck.append(player.prizes[0])
	player.prizes[0]=jirachi
	jirachi.face_up=false
	player.reset_prize_layout()
	var own:=player.active_pokemon
	var enemy:=state.players[1].active_pokemon
	replace_slot_card(game,own,"CSM1DC_028")
	for n in 4: put_energy(game,own,"CSM1DC_FIR")
	enemy.damage_counters=enemy.get_max_hp()-10
	check(game.act("declare_attack",0,0),"attack earns a prize")
	check(game.act("prize",0,0),"take the facedown Jirachi")
	check(game.interaction!=null and game.interaction.kind=="b_jirachi_prize","Wish Upon a Star interrupts normal prize continuation")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"accept Wish Upon a Star")
	check(player.bench.any(func(slot: PokemonSlot): return slot.get_top_card()==jirachi) and jirachi not in player.hand,"Jirachi enters the Bench from prizes")
	check(game.gsm.get_pending_decision_snapshot().get("count")==1,"Jirachi awards one additional prize")
	check(game.act("prize",0,1),"choose the additional prize")
	check(player.prizes.size()==4,"one attack plus Jirachi took two prizes")
	total(game)
	game.dispose()

func spell_tag() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var enemy:=state.players[1].active_pokemon
	replace_slot_card(game,own,"CSM1DC_028")
	replace_slot_card(game,enemy,"CSM1aC_040")
	var tag:=add_hand(game,"CSM1aC_133",1)
	state.players[1].hand.erase(tag)
	enemy.attached_tools.append(tag)
	for n in 4: put_energy(game,own,"CSM1DC_FIR")
	enemy.damage_counters=enemy.get_max_hp()-10
	check(game.act("declare_attack",0,0),"knock out a Psychic Pokémon holding Spell Tag")
	check(game.interaction!=null and game.interaction.kind=="amulet_of_hope_knockout","Spell Tag requests its KO interaction")
	check(game.act("effect_choice",1,game.interaction.token,null,[[0,4]]),"defender chooses all four counters on the attacker")
	check(own.damage_counters==40,"Spell Tag places four counters without weakness")
	check(tag in state.players[1].discard_pile,"Spell Tag is discarded with its holder")
	check(game.gsm.get_pending_decision_snapshot().get("kind")=="take_prize","Spell Tag returns to normal prize settlement")
	total(game)
	game.dispose()

func run() -> void:
	spec=Catalog.battle_spec()
	hand_abilities_and_harmonics()
	evolution_and_bomb()
	fossil_and_setup()
	beast_ball_and_jirachi()
	spell_tag()
	if not failed: print("B_COMPLETION_PASS checks=",checked)
	quit(1 if failed else 0)
