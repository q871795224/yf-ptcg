extends "a_shared_engine_check.gd"

const Catalog = preload("res://LaunchCatalog.gd")

class CheckupCoins extends FixedCoins:
	func flip_with_metadata(_metadata: Dictionary) -> bool:
		return flip()

func attach(game: Match,pokemon: PokemonSlot,uid: String) -> void:
	var side:=pokemon.get_top_card().owner_index
	var energy_card:=add_hand(game,uid,side)
	check(game.act("attach",side,energy_card,pokemon),"normal energy attachment: "+uid)

func goomy_and_memory() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var defender:=state.players[1].active_pokemon
	var original:=own.get_card_data()
	replace_slot_card(game,defender,"CSM1aC_100")
	replace_slot_card(game,own,"CSM1DC_014")
	attach(game,own,"CSM1DC_GRA")
	var extra:=add_hand(game,"CSM1DC_GRA")
	state.players[0].hand.erase(extra)
	own.attached_energy.append(extra)
	check(not game.gsm.can_use_attack(0,0),"active Goomy adds one Colorless to native attack")
	# Put Goomy on the Bench and move a Fighting Pokémon into the Active Spot.
	var fighting: PokemonSlot=state.players[1].bench[0]
	replace_slot_card(game,fighting,"CSM1DC_123")
	state.players[1].bench[0]=defender
	state.players[1].active_pokemon=fighting
	check(game.gsm.can_use_attack(0,0),"bench Goomy leaves attack cost unchanged")
	check(game.gsm.get_attack_preview_damage(0,0)==60,"Ice Shard adds 40 against Fighting")
	own.get_top_card().card_data=original
	state.players[0].deck.append_array(own.attached_energy)
	own.attached_energy.clear()
	var evolution:=add_hand(game,"CSM1DC_029")
	check(game.act("evolve",0,evolution,own),"Charmander evolves via normal action")
	state.energy_attached_this_turn=false
	attach(game,own,"CSM1cC_151")
	var moves:=game.gsm.effect_processor.get_granted_attacks(own,state)
	check(moves.size()==2 and moves[0].name=="抓","Memory Energy exposes both pre-evolution moves")
	state.players[1].active_pokemon=defender
	state.players[1].bench[0]=fighting
	check(not game.act("declare_granted_attack",0,0,own),"Goomy also taxes the borrowed one-Energy move")
	state.players[1].bench[0]=defender
	state.players[1].active_pokemon=fighting
	check(game.act("declare_granted_attack",0,0,own),"Memory Energy executes the borrowed move")
	check(fighting.damage_counters==10,"borrowed Scratch deals its printed damage")
	game.dispose()

func trainer_healing() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var active:=state.players[0].active_pokemon
	var reserve: PokemonSlot=state.players[0].bench[0]
	replace_slot_card(game,active,"CSM1aC_004")
	var hp:=game.gsm.effect_processor.get_effective_max_hp(active,state)
	var potion:=add_hand(game,"CSM1DC_238")
	active.damage_counters=hp-40
	check(not game.act("declare_trainer",0,potion),"potion cannot target a Pokémon at 40 HP")
	active.damage_counters=hp-30
	check(game.act("declare_trainer",0,potion),"potion works at exactly 30 HP")
	check(game.interaction.current_step().items==[active],"potion lists only the valid target")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"select potion target")
	check(active.damage_counters==hp-150,"potion heals exactly 120")

	var gardenia:=add_hand(game,"CSM1DC_292")
	reserve.damage_counters=10
	check(not game.act("declare_trainer",0,gardenia),"Gardenia requires attached Grass Energy")
	attach(game,active,"CSM1DC_GRA")
	var before:=active.damage_counters
	check(game.act("declare_trainer",0,gardenia),"Grass Energy opens Gardenia selection")
	check(game.interaction.current_step().items==[active],"Gardenia excludes a damaged Pokémon without Grass")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"select Gardenia target")
	check(active.damage_counters==maxi(0,before-80) and reserve.damage_counters==10,"Gardenia heals its target only")

	var coins:=FixedCoins.new([false,true])
	game.gsm.effect_processor.coin_flipper=coins
	active.damage_counters=80
	active.set_status("poisoned",true)
	active.set_status("burned",true)
	var herb:=add_hand(game,"CSM1DC_254")
	check(game.act("declare_trainer",0,herb),"revival herb tails spends the card")
	check(game.interaction==null and active.damage_counters==80 and active.has_any_status(),"tails skips healing and status removal")
	herb=add_hand(game,"CSM1DC_254")
	check(game.act("declare_trainer",0,herb),"revival herb heads opens selection")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"select revival herb target")
	check(coins.calls==2 and active.damage_counters==20 and not active.has_any_status(),"heads heals 60 and clears every status")
	check(game.gsm.count_player_total_cards(0)==60,"healing actions conserve the deck")
	game.dispose()

func search_fixture(game: Match,uid: String,destination: Array) -> CardInstance:
	var card:=add_hand(game,uid)
	game.gsm.game_state.players[0].hand.erase(card)
	destination.push_front(card)
	return card

func trainer_search() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0]
	var opponent:=state.players[1]
	var net:=add_hand(game,"CSM1bC_122")
	var friend:=add_hand(game,"CSM1DC_255")
	var tablet:=add_hand(game,"CSM1DC_235")
	var tablet_reprint:=add_hand(game,"CSM1aC_121")
	var lure:=add_hand(game,"CSM1DC_262")
	var grass:=search_fixture(game,"CSM1DC_GRA",own.deck)
	var bulbasaur:=search_fixture(game,"CSM1DC_001",own.deck)
	var ivysaur:=search_fixture(game,"CSM1DC_002",own.deck)
	var charmander:=search_fixture(game,"CSM1DC_028",own.deck)
	var item:=search_fixture(game,"CSM1DC_249",own.deck)
	var tool:=search_fixture(game,"CSM1DC_269",own.deck)
	check(game.act("declare_trainer",0,net),"Net Ball declares")
	var items: Array=game.interaction.current_step().items
	check(grass in items and bulbasaur in items and ivysaur not in items and charmander not in items,"Net Ball accepts Grass basic or Grass Energy")
	check(game.act("effect_choice",0,game.interaction.token,null,[items.find(grass)]),"Net Ball moves selected Energy")
	check(grass in own.hand and net in own.discard_pile,"selected Energy revealed and obtained")

	replace_slot_card(game,opponent.active_pokemon,"CSM1DC_028")
	for target: PokemonSlot in opponent.bench: replace_slot_card(game,target,"CSM1DC_001")
	check(game.act("declare_trainer",0,friend),"Friend Ball declares")
	items=game.interaction.current_step().items
	check(charmander in items and ivysaur in items and item not in items,"Friend Ball checks both Active and Bench types")
	check(game.act("effect_choice",0,game.interaction.token,null,[items.find(ivysaur)]),"Friend Ball obtains the chosen evolution")
	own.hand.erase(ivysaur)
	own.discard_pile.append(ivysaur)

	var coins:=FixedCoins.new([false,true,true,false,true])
	game.gsm.effect_processor.coin_flipper=coins
	check(game.act("declare_trainer",0,tablet) and game.interaction==null and tablet in own.discard_pile,"Order Pad tails resolves without search")
	check(game.act("declare_trainer",0,tablet_reprint),"Order Pad reverse product performs the same search")
	items=game.interaction.current_step().items
	check(item in items and tool not in items and bulbasaur not in items,"Order Pad searches Items only")
	check(game.act("effect_choice",0,game.interaction.token,null,[items.find(item)]) and item in own.hand,"Order Pad heads yields its Item")
	var charmeleon:=search_fixture(game,"CSM1DC_029",own.discard_pile)
	check(game.act("declare_trainer",0,lure),"Lure Ball declares")
	items=game.interaction.current_step().items
	check(not game.interaction.can_cancel() and items.size()==2,"two heads require two evolved Pokémon from discard")
	check(not game.act("effect_choice",0,game.interaction.token,null,[0]),"Lure Ball cannot decline the second available card")
	check(game.act("effect_choice",0,game.interaction.token,null,[items.find(ivysaur),items.find(charmeleon)]),"Lure Ball returns both cards")
	check(ivysaur in own.hand and charmeleon in own.hand and coins.calls==5,"search results and toss counts are exact")
	check(game.gsm.count_player_total_cards(0)==60,"search actions conserve the deck")
	game.dispose()

func psychic_recharge() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var active:=player.active_pokemon
	var reserve: PokemonSlot=player.bench[0]
	replace_slot_card(game,active,"CSM1aC_049")
	var psychic:=search_fixture(game,"CSM1DC_PSY",player.discard_pile)
	var metal:=search_fixture(game,"CSM1DC_MET",player.discard_pile)
	check(game.act("declare_ability",0,0,active),"Malamar can recharge from the Active Spot")
	check(game.interaction.current_step().items==[psychic],"Psychic Recharge selects only Psychic Energy in discard")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"choose Psychic Energy")
	check(game.interaction.current_step().items==[reserve],"the Active cannot receive Psychic Recharge")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"attach to the Bench")
	check(psychic in reserve.attached_energy and metal in player.discard_pile and not state.energy_attached_this_turn,"recharge preserves the regular attachment")
	check(not game.act("declare_ability",0,0,active),"recharge only once per Malamar")
	check(game.gsm.count_player_total_cards(0)==60,"recharge conserves cards")
	game.dispose()

func ultra_necrozma() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var active:=player.active_pokemon
	var enemy:=state.players[1].active_pokemon
	replace_slot_card(game,active,"CSM1aC_106")
	enemy.get_top_card().card_data=enemy.get_card_data().duplicate(true)
	enemy.get_card_data().hp=400
	var attached: Array[CardInstance]=[]
	for uid: String in ["CSM1DC_PSY","CSM1DC_PSY","CSM1DC_MET","CSM1aC_151"]:
		var energy:=add_hand(game,uid)
		player.hand.erase(energy)
		active.attached_energy.append(energy)
		attached.append(energy)
	check(game.gsm.get_attack_preview_damage(0,0)==180,"Photon Geyser counts each attached basic Psychic card only")
	check(game.act("declare_attack",0,0),"Photon Geyser executes as a normal attack")
	check(enemy.damage_counters==180 and attached[0] in player.discard_pile and attached[1] in player.discard_pile,"Photon Geyser discards both basic Psychic and deals 180")
	check(attached[2] in active.attached_energy and attached[3] in active.attached_energy,"Photon Geyser keeps Metal and special Energy")
	check(game.gsm.count_player_total_cards(0)==60,"Photon Geyser conserves cards")
	game.dispose()

	game=fixture()
	state=game.gsm.game_state
	player=state.players[0]
	active=player.active_pokemon
	replace_slot_card(game,active,"CSM1aC_106")
	attach(game,active,"CSM1DC_PSY")
	state.energy_attached_this_turn=false
	attach(game,active,"CSM1DC_MET")
	for _i in 5: player.take_prize_card(player.prizes[0])
	check(not game.act("declare_attack",0,1),"GX is unavailable with seven combined Prize cards")
	var enemy_player:=state.players[1]
	enemy_player.take_prize_card(enemy_player.prizes[0])
	var targets:=enemy_player.get_all_pokemon()
	for target: PokemonSlot in targets:
		target.get_top_card().card_data=target.get_card_data().duplicate(true)
		target.get_card_data().hp=200
	check(game.act("declare_attack",0,1),"GX becomes legal at six combined Prize cards")
	check(targets.all(func(target: PokemonSlot): return target.damage_counters==60),"GX places six counters on all opposing Pokémon")
	check(game.gsm.gx_used[0] and game.gsm.count_player_total_cards(1)==60,"GX flag and field card count are correct")
	game.dispose()

func acro_bike() -> void:
	var game:=fixture()
	var player:=game.gsm.game_state.players[0]
	var third:=search_fixture(game,"CSM1DC_028",player.deck)
	var second:=search_fixture(game,"CSM1DC_249",player.deck)
	var first:=search_fixture(game,"CSM1DC_PSY",player.deck)
	var bike:=add_hand(game,"CSM1DC_242")
	check(game.act("declare_trainer",0,bike),"Acro Bike opens a private top-of-deck selection")
	var step:=game.interaction.current_step()
	check(step.items==[first,second] and step.visible_scope=="own_deck_top","only the top two cards are visible to the owner")
	check(not game.interaction.can_cancel(),"Acro Bike cannot be cancelled after seeing two cards")
	check(game.act("effect_choice",0,game.interaction.token,null,[1]),"select the second card to keep")
	check(second in player.hand and first in player.discard_pile and player.deck.front()==third,"card kept, other discarded, rest of deck untouched")
	check(game.gsm.count_player_total_cards(0)==60,"Acro Bike conserves cards")
	game.dispose()

func opening_trainers() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var opponent:=state.players[1]
	var hammer:=add_hand(game,"CSM1DC_224")
	var spinner:=add_hand(game,"CSM1bC_119")
	var jasmine:=add_hand(game,"CSM1DC_310")
	var special:=search_fixture(game,"CSM1DC_324",player.deck)
	var opposite: PokemonSlot=opponent.bench[0]
	var energy:=add_hand(game,"CSM1DC_FIR",1)
	opponent.hand.erase(energy)
	opposite.attached_energy.append(energy)
	state.first_player_index=0
	state.turn_number=1
	check(not game.act("declare_trainer",0,hammer),"Hammer is unavailable to the player going first")
	check(game.act("declare_trainer",0,spinner),"Spinner operates without bonus for the first player")
	var step:=game.interaction.current_step()
	check(step.max_select==1 and special not in step.items,"ordinary Spinner search accepts only one basic Energy")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"single basic Energy taken")
	state.first_player_index=1
	state.turn_number=2
	spinner=add_hand(game,"CSM1bC_119")
	check(game.act("declare_trainer",0,spinner),"second player may use enhanced Spinner")
	check(game.interaction.current_step().max_select==3,"second player's first turn raises the search limit to three")
	check(game.act("effect_choice",0,game.interaction.token,null,[0,1,2]),"all three Energy go to hand")
	for _i in 5: search_fixture(game,"CSM1DC_167",player.deck)
	var held:=player.hand.size()
	check(game.act("declare_trainer",0,jasmine),"Jasmine is legal on the second player's first turn")
	step=game.interaction.current_step()
	check(step.max_select==5 and step.items.all(func(c: CardInstance): return c.card_data.card_type=="Pokemon" and c.card_data.energy_type=="M"),"Jasmine searches five Metal Pokémon")
	check(game.act("effect_choice",0,game.interaction.token,null,[0,1,2,3,4]) and player.hand.size()==held+4,"the resolution also uses the enhanced limit")
	check(game.act("declare_trainer",0,hammer),"Hammer declares on the second player's first turn")
	step=game.interaction.current_step()
	check(step.items==[energy] and game.act("effect_choice",0,game.interaction.token,null,[0]),"Hammer can choose a Benched Pokémon's Energy")
	check(energy in opponent.discard_pile and opposite.attached_energy.is_empty(),"selected attachment is discarded")
	state.turn_number=4
	hammer=add_hand(game,"CSM1bC_118")
	var extra:=add_hand(game,"CSM1DC_PSY",1)
	opponent.hand.erase(extra)
	opposite.attached_energy.append(extra)
	check(not game.act("declare_trainer",0,hammer),"Hammer reprint is unavailable on the second turn")
	check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"all opening Trainers conserve cards")
	game.dispose()

func fairy_charms() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var wearer:=player.active_pokemon
	var enemy:=state.players[1].active_pokemon
	replace_slot_card(game,wearer,"CSM1DC_181")
	replace_slot_card(game,enemy,"CSM1DC_121")
	var charm:=add_hand(game,"CSM1cC_134")
	check(game.act("declare_tool",0,charm),"Psychic Fairy Charm enters the normal Tool action")
	var items: Array=game.interaction.current_step().items
	check(game.act("effect_choice",0,game.interaction.token,null,[items.find(wearer)]),"Fairy Charm attaches to the Fairy Pokémon")
	var processor:=game.gsm.effect_processor
	check(processor.is_damage_prevented_by_defender_ability(enemy,wearer,state),"Psychic GX damage is prevented")
	check(not processor.is_attack_effect_prevented_by_defender_ability(enemy,wearer,state),"Charm allows attack effects")
	replace_slot_card(game,enemy,"CSM1DC_118")
	enemy.get_top_card().card_data=enemy.get_card_data().duplicate(true)
	enemy.get_card_data().mechanic=""
	check(not processor.is_damage_prevented_by_defender_ability(enemy,wearer,state),"a matching non-GX Pokémon bypasses the Charm")
	replace_slot_card(game,enemy,"CSM1DC_025")
	check(not processor.is_damage_prevented_by_defender_ability(enemy,wearer,state),"Grass GX bypasses a Psychic Charm")
	replace_slot_card(game,enemy,"CSM1DC_121")
	var lab:=add_hand(game,"CSM1aC_149")
	check(game.act("declare_play_stadium",0,lab),"Tool suppression Stadium enters play")
	check(not processor.is_damage_prevented_by_defender_ability(enemy,wearer,state),"Tool suppression disables Fairy Charm")
	game.dispose()

func burn_stadium() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var first:=state.players[0].active_pokemon
	var second:=state.players[1].active_pokemon
	first.set_status("burned",true)
	second.set_status("burned",true)
	var coins:=CheckupCoins.new([true,true,true,true])
	game.gsm.effect_processor.coin_flipper=coins
	var park:=add_hand(game,"CSM1DC_315")
	check(game.act("declare_play_stadium",0,park) and state.stadium_card==park,"Wela Volcano Park enters the Stadium zone")
	check(game.act("end",0),"ending the turn runs Pokémon Checkup")
	check(coins.calls==2 and first.damage_counters==20 and second.damage_counters==20,"both Burns deal damage and still flip coins")
	check(first.status_conditions.burned and second.status_conditions.burned,"heads cannot recover Burn while the Park is in play")
	var replacement:=add_hand(game,"CSM1aC_149",1)
	check(game.act("declare_play_stadium",1,replacement),"the opponent replaces the Park")
	check(game.act("end",1),"ending the next turn runs another checkup")
	check(coins.calls==4 and first.damage_counters==40 and second.damage_counters==40,"Burn damage continues until recovery")
	check(not first.status_conditions.burned and not second.status_conditions.burned,"heads resumes recovery after the Park is replaced")
	check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"Stadium replacement conserves both decks")
	game.dispose()

func sky_pillar() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var our_active:=state.players[0].active_pokemon
	var our_bench: PokemonSlot=state.players[0].bench[0]
	var their_active:=state.players[1].active_pokemon
	var their_bench: PokemonSlot=state.players[1].bench[0]
	var stadium:=add_hand(game,"CSM1DC_320")
	check(game.act("declare_play_stadium",0,stadium),"Sky Pillar enters the Stadium zone")
	var processor:=game.gsm.effect_processor
	check(processor.is_damage_prevented_by_defender_ability(their_active,our_bench,state),"Sky Pillar protects the Stadium owner's Bench")
	check(processor.is_attack_effect_prevented_by_defender_ability(their_active,our_bench,state),"Sky Pillar protects both sides from opposing attack effects")
	check(not processor.is_damage_prevented_by_defender_ability(our_active,our_bench,state),"Sky Pillar allows a Pokémon's own side to damage its Bench")
	check(not processor.is_attack_effect_prevented_by_defender_ability(our_active,their_active,state),"Sky Pillar leaves the Active Pokémon vulnerable")
	replace_slot_card(game,our_active,"CSM1cC_064")
	attach(game,our_active,"CSM1DC_FIG")
	check(game.act("declare_attack",0,0),"Jet Punch declares with the Stadium in play")
	var choices: Array=game.interaction.current_step().items
	check(game.act("effect_choice",0,game.interaction.token,null,[choices.find(their_bench)]),"Jet Punch targets the protected Bench")
	check(their_active.damage_counters==30 and their_bench.damage_counters==0,"Jet Punch deals damage only to the Active")
	replace_slot_card(game,their_active,"CSM1DC_153")
	attach(game,their_active,"CSM1DC_DAR")
	state.energy_attached_this_turn=false
	attach(game,their_active,"CSM1DC_DAR")
	check(game.act("declare_attack",1,0),"Spell Drop declares with the Stadium in play")
	choices=game.interaction.current_step().target_items
	check(game.act("effect_choice",1,game.interaction.token,null,[[choices.find(our_bench),2],[choices.find(our_active),1]]),"Spell Drop assigns counters to both positions")
	check(our_bench.damage_counters==0 and our_active.damage_counters==10,"only the Active receives attack counters")
	var replacement:=add_hand(game,"CSM1aC_149")
	check(game.act("declare_play_stadium",0,replacement),"another Stadium replaces Sky Pillar")
	check(stadium in state.players[0].discard_pile,"replacement discards Sky Pillar")
	check(not processor.is_attack_effect_prevented_by_defender_ability(our_active,their_bench,state),"Bench attack effects resume after replacement")
	check(game.act("declare_attack",0,0),"Jet Punch declares after replacement")
	choices=game.interaction.current_step().items
	check(game.act("effect_choice",0,game.interaction.token,null,[choices.find(their_bench)]),"Jet Punch again targets the Bench")
	check(their_bench.damage_counters==30,"Bench damage resumes after replacement")
	check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"Sky Pillar and attacks conserve both decks")
	game.dispose()

func search_and_discard_attacks() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var own:=player.active_pokemon
	var opponent:=state.players[1]
	var enemy:=opponent.active_pokemon
	replace_slot_card(game,own,"CSM1DC_034")
	attach(game,own,"CSM1DC_FIR")
	var chosen:=player.deck[2]
	check(game.act("declare_attack",0,0),"Houndoom's Nasty Plot opens a deck search")
	var step:=game.interaction.current_step()
	check(step.visible_scope=="own_full_deck" and step.min_select==1,"Nasty Plot privately requires one card from the full deck")
	check(game.act("effect_choice",0,game.interaction.token,null,[step.items.find(chosen)]),"Nasty Plot selects a card")
	check(chosen in player.hand and chosen not in player.deck,"Nasty Plot obtains the exact selection")
	check(not game.gsm.action_log.any(func(action: GameAction): return action.action_type==GameAction.ActionType.PUBLIC_REVEAL),"Nasty Plot does not reveal the selected card")
	replace_slot_card(game,enemy,"CSM1DC_152")
	attach(game,enemy,"CSM1DC_DAR")
	state.energy_attached_this_turn=false
	attach(game,enemy,"CSM1DC_DAR")
	var kept:=add_hand(game,"CSM1DC_249")
	check(game.act("declare_attack",1,1),"Mightyena's Dark Fang opens a hidden-hand selection")
	step=game.interaction.current_step()
	check(step.visible_scope=="opponent_hand_hidden" and step.labels[0]=="对手手牌 1","Dark Fang shows numbered backs")
	check(game.act("effect_choice",1,game.interaction.token,null,[step.items.find(chosen)]),"Dark Fang discards via the selected back")
	check(game.interaction==null and chosen in player.discard_pile and kept in player.hand,"only the selected hand card is discarded")
	check(own.damage_counters==50,"Dark Fang also deals its printed attack damage")
	check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"search and discard conserve both decks")
	game.dispose()

func typed_cost_and_bench_ability() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var water:=add_hand(game,"CSM1DC_WAT")
	var fire:=add_hand(game,"CSM1DC_FIR")
	var wake:=add_hand(game,"CSM1DC_306")
	check(not game.act("declare_trainer",0,wake),"Crasher Wake requires two Water Energy")
	var second_water:=add_hand(game,"CSM1DC_WAT")
	var selection: Array=[player.deck[0],player.deck[1]]
	check(game.act("declare_trainer",0,wake),"Crasher Wake declares with two Water Energy")
	var cost_items: Array=game.interaction.current_step().items
	check(cost_items==[water,second_water],"only Water Energy appears in the discard cost")
	check(game.act("effect_choice",0,game.interaction.token,null,[0,1]),"Crasher Wake accepts the exact payment")
	var search_items: Array=game.interaction.current_step().items
	check(game.act("effect_choice",0,game.interaction.token,null,[search_items.find(selection[0]),search_items.find(selection[1])]),"Crasher Wake privately searches for two cards")
	check(water in player.discard_pile and second_water in player.discard_pile and fire in player.hand,"Crasher Wake pays only its chosen Water Energy")
	check(selection[0] in player.hand and selection[1] in player.hand,"Crasher Wake gets the chosen cards")
	var bench: PokemonSlot=player.bench[0]
	replace_slot_card(game,bench,"CSM1aC_062")
	check(game.act("declare_ability",0,0,bench),"Charge Up can be used on the Bench")
	var energy_choices: Array=game.interaction.current_step().items
	check(game.act("effect_choice",0,game.interaction.token,null,[energy_choices.find(water)]),"Charge Up takes one Basic Energy from discard")
	check(water in bench.attached_energy and water not in player.active_pokemon.attached_energy,"Charge Up attaches to its Bench source")
	check(not game.act("declare_ability",0,0,bench),"Charge Up may be used only once per turn")
	check(game.gsm.count_player_total_cards(0)==60,"Crasher Wake and Charge Up conserve the deck")
	game.dispose()

func field_and_lost_zone_trainers() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var old_active:=player.active_pokemon
	var replacement: PokemonSlot=player.bench[0]
	var swim:=add_hand(game,"CSM1DC_227")
	check(not game.act("declare_trainer",0,swim),"Switch Raft requires a Water Active")
	replace_slot_card(game,old_active,"CSM1DC_057")
	old_active.damage_counters=50
	check(game.act("declare_trainer",0,swim),"Switch Raft accepts a Water Pokémon")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"Switch Raft selects the new Active")
	check(player.active_pokemon==replacement and old_active in player.bench and old_active.damage_counters==20,"Switch Raft heals the departing Active by 30")
	var mixer:=add_hand(game,"CSM1bC_127")
	var first:=add_hand(game,"CSM1DC_GRA")
	var second:=add_hand(game,"CSM1DC_LIG")
	var drawn: CardInstance=player.deck.front()
	check(game.act("declare_trainer",0,mixer),"Lost Blender declares with two hand cards")
	check(game.act("effect_choice",0,game.interaction.token,null,[0,1]),"Lost Blender accepts payment")
	check(first in player.lost_zone and second in player.lost_zone and drawn in player.hand,"Lost Blender puts the payment in the Lost Zone and draws one")
	var pillar:=add_hand(game,"CSM1DC_320")
	check(game.act("declare_play_stadium",0,pillar),"Sky Pillar enters play before Faba")
	var faba:=add_hand(game,"CSM1aC_139")
	check(game.act("declare_trainer",0,faba),"Faba can choose a Stadium")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"Faba chooses Sky Pillar")
	check(state.stadium_card==null and pillar in player.lost_zone,"Faba puts Sky Pillar in its owner's Lost Zone")
	check(game.gsm.count_player_total_cards(0)==60,"Lost Zone effects conserve all cards")
	game.dispose()

func turn_gate_and_energy_targets() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	state.first_player_index=0
	state.turn_number=1
	replace_slot_card(game,own,"CSM1DC_068")
	attach(game,own,"CSM1DC_DAR")
	check(not game.gsm.can_use_attack(0,0),"Cubchoo cannot use its opening attack when going first")
	replace_slot_card(game,own,"CSM1DC_102")
	check(game.act("declare_attack",0,0),"Sableye may use Quick Hunt when going first")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"Quick Hunt finishes a full-deck search")
	game.dispose()

	game=fixture()
	state=game.gsm.game_state
	own=state.players[0].active_pokemon
	var active:=state.players[1].active_pokemon
	var bench: PokemonSlot=state.players[1].bench[0]
	replace_slot_card(game,own,"CSM1DC_085")
	for _index in 4:
		state.energy_attached_this_turn=false
		attach(game,own,"CSM1DC_LIG")
	active.get_top_card().card_data=active.get_card_data().duplicate(true)
	active.get_card_data().hp=200
	var energy:=add_hand(game,"CSM1DC_GRA",1)
	state.players[1].remove_from_hand(energy)
	active.attached_energy.append(energy)
	check(game.act("declare_attack",0,2),"Raikou GX declares Lightning Storm GX")
	check(active.damage_counters==100 and bench.damage_counters==0,"Lightning Storm hits only opposing Pokémon with Energy")
	check(game.gsm.gx_used[0],"Lightning Storm consumes the GX attack")
	check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"Lightning Storm conserves both decks")
	game.dispose()

func exact_counter_knockout() -> void:
	for counters: int in [30,40]:
		var game:=fixture()
		var state:=game.gsm.game_state
		var attacker:=state.players[0].active_pokemon
		var defender:=state.players[1].active_pokemon
		var defending_card:=defender.get_top_card()
		replace_slot_card(game,attacker,"CSM1DC_162")
		attach(game,attacker,"CSM1DC_DAR")
		defender.damage_counters=counters
		var turn:=state.turn_number
		check(game.act("declare_attack",0,2),"Yveltal GX declares Doom Count GX")
		check((defending_card in state.players[1].discard_pile)==(counters==40),"Doom Count KOs the Active only at exactly four counters")
		check(not state.shared_turn_flags.has("attack_damage_knockout_names:1:%d" % turn),"Doom Count is recorded as an effect")
		game.dispose()

func run() -> void:
	spec=Catalog.battle_spec()
	var count:=0
	var database:=root.get_node("CardDatabase")
	for card: Dictionary in Catalog.b_launch.cards:
		var loaded: CardData=database.get_card(card.set_code,card.card_index)
		check((loaded!=null)==bool(card.playable),"battle registration agrees with full B catalog")
		if loaded!=null:
			check(spec.a_effects.has(loaded.effect_id),"enabled B card has explicit recipe")
			count+=1
	check(count==511 and Catalog.b_launch.pending.is_empty(),"all 511 launch B cards have audited recipes")
	var deck: Dictionary=spec.theme_deck.duplicate()
	deck["CSM1aC_100"]=1
	deck["CSM1DC_FIR"]-=1
	var game:=Match.new(spec,false,deck)
	check(game.restored and game.gsm.count_player_total_cards(0)==60,"normal match builds a mixed A/B deck")
	game.dispose()
	goomy_and_memory()
	trainer_healing()
	trainer_search()
	psychic_recharge()
	ultra_necrozma()
	acro_bike()
	opening_trainers()
	fairy_charms()
	burn_stadium()
	sky_pillar()
	search_and_discard_attacks()
	typed_cost_and_bench_ability()
	field_and_lost_zone_trainers()
	turn_gate_and_energy_targets()
	exact_counter_knockout()
	if not failed: print("B_LAUNCH_PASS cards=",count," checks=",checked)
	quit(1 if failed else 0)
