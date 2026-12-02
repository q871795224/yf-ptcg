extends "a_shared_engine_check.gd"

const Catalog = preload("res://LaunchCatalog.gd")
const Registry = preload("res://ARegistry.gd")
var pack: Dictionary

func load_pack_card(game: Match,number: String) -> CardInstance:
	var uid:="CSM1.5C_"+number
	var record: Dictionary=pack.cards[uid]
	var card_data:=CardData.from_dict(record)
	var records: Array=pack.printings.filter(func(p): return p.uid==uid)
	var recipe: Dictionary=pack.coverage[records[0].source_rules_key].recipe
	var recipes:=Registry.register(game.gsm,{"cards":[record],"a_effects":{card_data.effect_id:recipe}})
	game.gsm.a_recipes.merge(recipes,true)
	var player:=game.gsm.game_state.players[0]
	var card:=CardInstance.create(card_data,0)
	player.deck.pop_back()
	player.hand.append(card)
	return card

func deck_candidate(game: Match,uid: String) -> CardInstance:
	var card:=add_hand(game,uid)
	var player:=game.gsm.game_state.players[0]
	player.hand.erase(card)
	player.deck.push_front(card)
	return card

func choose(game: Match,card: CardInstance) -> void:
	var session:=game.interaction
	var step:=session.current_step()
	var index: int=step.items.find(card)
	check(index>=0,"requested card is a legal choice")
	check(game.act("effect_choice",session.chooser(),session.token,null,[index]),"commit search selection")

func run() -> void:
	pack=JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]))
	spec=Catalog.battle_spec()
	check(pack.cards.size()==88 and pack.printings.size()==131,"first pack contains all pinned-source prints")
	for card: Dictionary in pack.cards.values():
		check(root.get_node("CardDatabase").get_card(card.set_code,card.card_index)==null,"future pack excluded from game loader")
	var game:=fixture()
	var player:=game.gsm.game_state.players[0]
	var elm:=load_pack_card(game,"044")
	var low_hp:=deck_candidate(game,"CSM1DC_088")
	var high_hp:=deck_candidate(game,"CSM1DC_014")
	check(game.act("declare_trainer",0,elm),"normal supporter declaration")
	var items: Array=game.interaction.current_step().items
	check(low_hp in items and high_hp not in items,"Elm searches up to 60 HP and rejects 80 HP")
	choose(game,low_hp)
	check(low_hp in player.hand and elm in player.discard_pile,"search adds exact selection and discards Supporter")
	var treasure:=load_pack_card(game,"040")
	var goomy:=deck_candidate(game,"CSM1aC_100")
	check(game.act("declare_trainer",0,treasure),"normal item declaration")
	choose(game,low_hp)
	items=game.interaction.current_step().items
	check(goomy in items and high_hp not in items,"Mysterious Treasure restricts search to printed types")
	choose(game,goomy)
	check(goomy in player.hand and low_hp in player.discard_pile and treasure in player.discard_pile,"search pays exactly one discard")
	check(game.gsm.count_player_total_cards(0)==60,"isolated pack effects conserve cards")
	game.dispose()
	stadium_and_apricorn()
	unit_energy()
	opposing_stages()
	nuzzle_search()
	necrozma_forms()
	shields_and_opening()
	checkup_stadiums()
	if not failed: print("CSM15_EXPANSION_PASS checks=",checked)
	quit(1 if failed else 0)

func place_pack_pokemon(game: Match,number: String,target: PokemonSlot) -> void:
	var card:=load_pack_card(game,number)
	var player:=game.gsm.game_state.players[0]
	player.hand.erase(card)
	player.deck.append(target.get_top_card())
	target.pokemon_stack[0]=card

func supply_energy(game: Match,target: PokemonSlot,uid: String,count: int) -> void:
	var player:=game.gsm.game_state.players[0]
	for _i in count:
		var card:=add_hand(game,uid)
		player.hand.erase(card)
		target.attached_energy.append(card)

func durable_opponent(game: Match) -> PokemonSlot:
	var target:=game.gsm.game_state.players[1].active_pokemon
	target.get_top_card().card_data=target.get_card_data().duplicate(true)
	target.get_card_data().hp=500
	return target

func checkup_stadiums() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var active:=state.players[0].active_pokemon
	var opponent:=durable_opponent(game)
	var reserve: PokemonSlot=state.players[1].bench[0]
	var shrine:=load_pack_card(game,"054")
	var field:=load_pack_card(game,"055")
	replace_slot_card(game,active,"CSM1DC_025")
	replace_slot_card(game,reserve,"CSM1DC_121")
	check(game.act("declare_play_stadium",0,shrine),"Shrine enters play as an isolated Stadium")
	check(game.act("end",0),"Shrine runs during the first checkup")
	check(active.damage_counters==10 and reserve.damage_counters==10 and opponent.damage_counters==0,"Shrine affects GX on both sides and skips regular Pokémon")
	check(game.act("end",1) and active.damage_counters==20 and reserve.damage_counters==20,"Shrine triggers during the other player's checkup")
	replace_slot_card(game,active,"CSM1DC_028")
	active.get_top_card().card_data=active.get_card_data().duplicate(true)
	check(game.act("declare_play_stadium",0,field) and state.stadium_card==field,"Devoured Field replaces Shrine")
	opponent.get_card_data().weakness_energy="D"
	opponent.get_card_data().weakness_value="×2"
	check(game.gsm.get_attack_preview_damage(0,0)==10,"Stadium skips other types")
	active.get_card_data().energy_type="N"
	check(game.gsm.get_attack_preview_damage(0,0)==20,"Dragon attacks gain 10")
	active.get_card_data().energy_type="D"
	check(game.gsm.get_attack_preview_damage(0,0)==40,"Darkness bonus applies before weakness")
	check(game.gsm.effect_processor.get_attacker_modifier(active,state,reserve)==0,"there is no bonus against the Bench")
	supply_energy(game,active,"CSM1DC_DAR",1)
	check(game.act("declare_attack",0,0) and opponent.damage_counters==40,"declared attack uses the previewed bonus")
	check(reserve.damage_counters==20,"replaced Shrine no longer adds counters")
	check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"both Stadiums conserve the decks")
	game.dispose()

func shields_and_opening() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var foe:=state.players[1]
	place_pack_pokemon(game,"028",player.active_pokemon)
	replace_slot_card(game,foe.active_pokemon,"CSM1DC_125")
	var processor:=game.gsm.effect_processor
	check(processor.is_damage_prevented_by_defender_ability(foe.active_pokemon,player.active_pokemon,state),"Hoopa blocks GX damage")
	check(processor.is_attack_effect_prevented_by_defender_ability(foe.active_pokemon,player.active_pokemon,state),"Hoopa blocks GX effects too")
	replace_slot_card(game,foe.active_pokemon,"CSM1DC_028")
	check(not processor.is_damage_prevented_by_defender_ability(foe.active_pokemon,player.active_pokemon,state),"Hoopa permits ordinary attack damage")
	replace_slot_card(game,player.active_pokemon,"CSM1DC_181")
	replace_slot_card(game,foe.active_pokemon,"CSM1DC_125")
	var charm:=load_pack_card(game,"043")
	check(game.act("declare_tool",0,charm),"expansion Fighting charm opens attachment")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"attach Fighting charm")
	check(processor.is_damage_prevented_by_defender_ability(foe.active_pokemon,player.active_pokemon,state),"Fighting charm blocks Fighting GX damage")
	check(not processor.is_attack_effect_prevented_by_defender_ability(foe.active_pokemon,player.active_pokemon,state),"Fighting charm still allows effects")
	place_pack_pokemon(game,"025",player.active_pokemon)
	supply_energy(game,player.active_pokemon,"CSM1DC_DAR",1)
	var reserve: PokemonSlot=foe.bench[0]
	var attached:=add_hand(game,"CSM1DC_PSY",1)
	foe.hand.erase(attached)
	reserve.attached_energy.append(attached)
	check(not game.act("declare_attack",0,0),"Sneasel attack rejects a later turn")
	state.first_player_index=1
	state.turn_number=2
	check(game.act("declare_attack",0,0),"Sneasel may attack on the second player's first turn")
	choose(game,attached)
	check(attached in foe.discard_pile and reserve.attached_energy.is_empty(),"Sneasel discards the opponent's Bench attachment")
	check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"interactions conserve both decks")
	game.dispose()

func necrozma_forms() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var reserve: PokemonSlot=player.bench[0]
	place_pack_pokemon(game,"021",reserve)
	check(game.act("declare_ability",0,0,reserve) and player.active_pokemon==reserve,"Invasion promotes its source from the Bench")
	check(not game.act("declare_ability",0,0,reserve),"Invasion is unavailable from Active")
	supply_energy(game,reserve,"CSM1DC_PSY",3)
	var enemy:=durable_opponent(game)
	enemy.get_card_data().resistance_energy="P"
	enemy.get_card_data().resistance_value="-20"
	check(game.gsm.get_attack_preview_damage(0,0)==120,"Dark Flash ignores Psychic Resistance")
	check(not game.act("declare_attack",0,1),"Moon's Eclipse rejects an equal Prize count")
	state.players[1].take_prize_card(state.players[1].prizes[0])
	check(game.act("declare_attack",0,1) and enemy.damage_counters==160,"Moon's Eclipse uses Resistance and marks GX")
	check(game.gsm.gx_used[0] and game.gsm.effect_processor.is_damage_prevented_by_defender_ability(enemy,reserve,state) and game.gsm.effect_processor.is_attack_effect_prevented_by_defender_ability(enemy,reserve,state),"Moon's Eclipse shields from opposing damage and effects")
	check(game.gsm.count_player_total_cards(0)==60,"Dawn Wings conserves all cards")
	game.dispose()

	game=fixture()
	state=game.gsm.game_state
	var active:=state.players[0].active_pokemon
	place_pack_pokemon(game,"035",active)
	supply_energy(game,active,"CSM1DC_MET",4)
	enemy=durable_opponent(game)
	check(not game.act("declare_attack",0,2),"Sun's Eclipse rejects an equal Prize count")
	state.players[1].take_prize_card(state.players[1].prizes[0])
	check(game.gsm.can_use_attack(0,2),"Sun's Eclipse unlocks when the opponent leads")
	check(game.act("declare_attack",0,1),"Meteor Tempest first asks which energy to discard")
	check(game.act("effect_choice",0,game.interaction.token,null,[0,1,2]),"pay three of four Metal Energy")
	check(active.attached_energy.size()==1 and enemy.damage_counters==220,"Meteor Tempest discards three Energy and deals printed damage")
	check(game.gsm.count_player_total_cards(0)==60,"Dusk Mane conserves all cards")
	game.dispose()

func stadium_and_apricorn() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var apricorn:=load_pack_card(game,"047")
	var ball:=deck_candidate(game,"CSM1DC_247")
	var potion:=deck_candidate(game,"CSM1DC_237")
	check(game.act("declare_trainer",0,apricorn),"Apricorn Maker declaration")
	var items: Array=game.interaction.current_step().items
	check(ball in items and potion not in items,"search only accepts Items with 球 in the name")
	choose(game,ball)
	check(ball in player.hand and apricorn in player.discard_pile,"Apricorn Maker moves the selected Item")
	var mountain:=load_pack_card(game,"056")
	var metal:=add_hand(game,"CSM1DC_MET")
	var fire:=add_hand(game,"CSM1DC_FIR")
	player.hand.erase(metal)
	player.hand.erase(fire)
	player.discard_pile.append(metal)
	player.discard_pile.append(fire)
	check(game.act("declare_play_stadium",0,mountain),"Mt. Coronet enters the Stadium zone")
	check(game.act("declare_stadium",0),"Mt. Coronet offers a turn action")
	items=game.interaction.current_step().items
	check(metal in items and fire not in items,"Mt. Coronet filters the current player's discard pile")
	choose(game,metal)
	check(metal in player.hand and fire in player.discard_pile,"Mt. Coronet recovers Metal Energy")
	check(not game.act("declare_stadium",0),"Mt. Coronet can be used only once per turn")
	check(game.gsm.count_player_total_cards(0)==60,"stadium and supporter conserve cards")
	game.dispose()

func opposing_stages() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var opponent:=state.players[1]
	var active:=opponent.active_pokemon
	var reserve: PokemonSlot=opponent.bench[0]
	var evelyn:=load_pack_card(game,"051")
	var dana:=load_pack_card(game,"052")
	var morgan:=load_pack_card(game,"053")
	var lightning:=add_hand(game,"CSM1DC_LIG",1)
	var fire:=add_hand(game,"CSM1DC_FIR",1)
	opponent.hand.erase(lightning)
	opponent.hand.erase(fire)
	active.attached_energy.append(lightning)
	reserve.attached_energy.append(fire)
	check(not game.act("declare_trainer",0,evelyn) and not game.act("declare_trainer",0,dana),"a Basic does not unlock evolved-stage Supporters")
	replace_slot_card(game,active,"CSM1DC_002")
	check(not game.act("declare_trainer",0,evelyn) and not game.act("declare_trainer",0,morgan),"Stage 1 excludes the other two Supporters")
	var held:=player.hand.size()
	check(game.act("declare_trainer",0,dana) and game.interaction==null,"Stage 1 Supporter draws immediately")
	check(player.hand.size()==held+3 and dana in player.discard_pile,"draw four and spend one Supporter")
	state.supporter_used_this_turn=false
	replace_slot_card(game,active,"CSM1DC_003")
	check(game.act("declare_trainer",0,evelyn),"Stage 2 Supporter opens unrestricted search")
	var step:=game.interaction.current_step()
	check(step.max_select==2 and step.min_select==0,"Stage 2 search permits up to two cards")
	var first: CardInstance=step.items[0]
	var second: CardInstance=step.items[1]
	check(game.act("effect_choice",0,game.interaction.token,null,[0,1]),"choose two unrestricted cards")
	check(first in player.hand and second in player.hand,"selected cards obtained")
	state.supporter_used_this_turn=false
	replace_slot_card(game,active,"CSM1DC_028")
	check(game.act("declare_trainer",0,morgan),"Basic-stage Supporter declares")
	check(game.interaction.current_step().items==[lightning],"only the opponent's Active Energy is selectable")
	choose(game,lightning)
	check(opponent.deck.front()==lightning and lightning not in active.attached_energy and fire in reserve.attached_energy,"move chosen attachment to top of the opponent's deck")
	check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"all three Supporters conserve cards")
	game.dispose()

func nuzzle_search() -> void:
	var game:=fixture()
	var player:=game.gsm.game_state.players[0]
	var emolga:=load_pack_card(game,"008")
	var reserve: PokemonSlot=player.bench[0]
	player.hand.erase(emolga)
	player.deck.append(reserve.get_top_card())
	reserve.pokemon_stack[0]=emolga
	var target:=deck_candidate(game,"CSM1bC_068")
	var not_target:=deck_candidate(game,"CSM1DC_028")
	check(game.act("declare_ability",0,0,reserve),"Emolga activates from the Bench")
	var choices: Array=game.interaction.current_step().items
	check(target in choices and not_target not in choices,"Nuzzle search matches the printed attack")
	choose(game,target)
	check(target in player.hand and not game.act("declare_ability",0,0,reserve),"search activates once per turn per Emolga")
	check(game.gsm.count_player_total_cards(0)==60,"ability conserves cards")
	game.dispose()

func unit_energy() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var player:=state.players[0]
	var active:=player.active_pokemon
	var processor:=game.gsm.effect_processor
	var validator:=game.gsm.rule_validator
	var temple:=CardData.new()
	temple.card_type="Stadium"
	temple.effect_id="test_suppress_special_energy"
	processor.register_effect(temple.effect_id,preload("res://scripts/effects/stadium_effects/EffectTempleOfSinnoh.gd").new())
	for variant: Array in [["058","GRW","L"],["059","LPM","F"],["060","FDY","G"]]:
		var energy:=load_pack_card(game,variant[0])
		var types:=PackedStringArray(variant[1].split(""))
		check(processor.get_energy_types(energy,state)==PackedStringArray(["C"]),"in hand Unit Energy provides only Colorless")
		state.energy_attached_this_turn=false
		check(game.act("attach",0,energy,active),"use the normal special Energy attachment")
		check(processor.get_energy_types(energy,state)==types,"provides exactly the three printed types on the field")
		for type: String in types:
			check(validator.has_enough_energy(active,type,processor,state),"can pay one printed requirement "+type)
		check(not validator.has_enough_energy(active,variant[1].substr(0,2),processor,state),"one card cannot pay two requirements")
		check(not validator.has_enough_energy(active,variant[2],processor,state),"cannot pay an unrelated type")
		state.stadium_card=CardInstance.create(temple,0)
		check(processor.get_energy_types(energy,state)==PackedStringArray(["C"]),"special Energy suppression downgrades to Colorless")
		state.stadium_card=null
		active.attached_energy.erase(energy)
		player.discard_pile.append(energy)
		check(processor.get_energy_types(energy,state)==PackedStringArray(["C"]),"discarded Unit Energy provides only Colorless")
		check(game.gsm.count_player_total_cards(0)==60,"attachment and movement preserve card count")
	game.dispose()
