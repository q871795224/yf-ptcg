extends "standard_a_theme_check.gd"

class FixedCoins extends CoinFlipper:
	var values: Array=[]
	var calls:=0
	func _init(results: Array) -> void: values=results.duplicate()
	func flip() -> bool:
		calls+=1
		return bool(values.pop_front())

func add_hand(game: Match,uid: String,side:=0) -> CardInstance:
	var p:=game.gsm.game_state.players[side]
	p.deck.pop_back()
	var parts:=uid.rsplit("_",true,1)
	var data: CardData=root.get_node("CardDatabase").get_card(parts[0],parts[1])
	check(data!=null,"fixture card exists "+uid)
	var card:=CardInstance.create(data,side)
	p.hand.append(card)
	return card

func damage_order() -> void:
	var game:=fixture()
	var machine:=game.gsm
	var state:=machine.game_state
	var own:=state.players[0].active_pokemon
	var enemy:=state.players[1].active_pokemon
	own.get_top_card().card_data=own.get_card_data().duplicate(true)
	enemy.get_top_card().card_data=enemy.get_card_data().duplicate(true)
	own.get_card_data().energy_type="R"
	own.get_card_data().effect_id="damage_order_test"
	enemy.get_card_data().weakness_energy="R"
	enemy.get_card_data().weakness_value="×2"
	var coins:=FixedCoins.new([true])
	machine.coin_flipper=coins
	machine.a_recipes["damage_order_test"]={"attacks":[{"damage":{"kind":"coin","count":1,"per_heads":20,"base":10}}]}
	var move:=own.get_card_data().attacks[0]
	check(machine._calculate_attack_damage(own,enemy,move,0)==60,"coin bonus is multiplied by weakness")
	check(coins.calls==1,"actual attack consumes one coin")
	check(machine.get_attack_preview_damage(0,0)==40,"preview uses expected coin damage before weakness")
	check(coins.calls==1,"preview never consumes randomness")
	machine.a_recipes["damage_order_test"].attacks[0].damage={"kind":"self_damage","base":20,"per_counter":10}
	own.damage_counters=20
	check(machine._calculate_attack_damage(own,enemy,move,0)==80,"conditional damage is multiplied by weakness")
	machine.a_recipes["damage_order_test"].attacks[0].damage={"kind":"fixed","base":0}
	machine.effect_processor.register_effect("test_buff",preload("res://AEffects.gd").ChoiceBand.new())
	var tool:=CardInstance.create(own.get_card_data().duplicate(true),0)
	tool.card_data.effect_id="test_buff"
	own.attached_tool=tool
	enemy.get_card_data().mechanic="GX"
	var nondamaging:=move.duplicate()
	nondamaging.damage=""
	check(machine._calculate_attack_damage(own,enemy,nondamaging,0)==0,"nondamaging attacks never acquire tool damage")
	game.dispose()

func replace_slot_card(game: Match,target: PokemonSlot,uid: String) -> void:
	var parts:=uid.rsplit("_",true,1)
	var data: CardData=root.get_node("CardDatabase").get_card(parts[0],parts[1])
	check(data!=null,"matrix fixture exists "+uid)
	target.get_top_card().card_data=data

func shared_energy_and_defense() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var processor:=game.gsm.effect_processor
	var own:=state.players[0].active_pokemon
	var bench:=state.players[0].bench[0]
	var enemy:=state.players[1].active_pokemon
	replace_slot_card(game,bench,"CSM1DC_003")
	var grass:=add_hand(game,"CSM1DC_GRA")
	state.players[0].hand.erase(grass)
	own.attached_energy.append(grass)
	check(processor.get_energy_colorless_count(grass,state)==2,"Dense Jungle doubles attached basic Grass")
	var duplicate:=PokemonSlot.new()
	duplicate.pokemon_stack.append(CardInstance.create(bench.get_card_data(),0))
	state.players[0].bench.append(duplicate)
	check(processor.get_energy_colorless_count(grass,state)==2,"Dense Jungle never stacks")
	state.players[0].bench.erase(duplicate)
	own.attached_energy.erase(grass)
	state.players[0].hand.append(grass)
	check(processor.get_energy_colorless_count(grass,state)==1,"Grass in hand is still one energy")
	replace_slot_card(game,bench,"CSM1DC_123")
	check(processor.is_damage_prevented_by_defender_ability(enemy,bench,state),"Machoke protects itself on Bench")
	check(not processor.is_damage_prevented_by_defender_ability(enemy,own,state),"Machoke does not protect Active")
	check(processor.prevents_counter_placement(enemy,bench,state),"Machoke blocks opponent ability counters on Bench")
	check(not processor.prevents_counter_placement(own,bench,state),"Machoke permits own counter placement")
	check(not processor.is_attack_effect_prevented_by_defender_ability(enemy,bench,state),"Machoke does not block unrelated attack effects")
	var dce:=add_hand(game,"CSM1DC_324")
	state.players[0].hand.erase(dce)
	own.attached_energy.append(dce)
	check(processor.get_energy_colorless_count(dce,state)==2,"DCE provides two energy units")
	var counter:=add_hand(game,"CSM1bC_150")
	state.players[0].hand.erase(counter)
	own.attached_energy.append(counter)
	check(processor.get_energy_type(counter,state)=="C","Counter Energy level prizes gives Colorless")
	state.players[1].prizes.pop_back()
	check(processor.get_energy_type(counter,state)=="ANY" and processor.get_energy_colorless_count(counter,state)==2,"Counter Energy behind gives two rainbow units")
	replace_slot_card(game,own,"CSM1aC_004")
	check(own.get_card_data().get_prize_count()==2 and own.get_card_data().is_rule_box_pokemon(),"GX metadata has two prizes and rule box")
	check(processor.get_energy_type(counter,state)=="C","Counter Energy excludes GX")
	game.dispose()

func targeted_damage_and_energy_choices() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var enemy_bench:=state.players[1].bench[0]
	replace_slot_card(game,own,"CSM1DC_023")
	energy(game,1)
	var before:=enemy_bench.damage_counters
	check(game.act("declare_attack",0,0),"target attack enters common selection")
	check(game.interaction!=null and enemy_bench in game.interaction.current_step().items,"targeted attack offers actual Bench slot")
	check(game.act("effect_choice",0,game.interaction.token,null,[1]),"choose opposing Bench for damage")
	check(enemy_bench.damage_counters==before+20,"target attack deals printed Bench damage")
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	own=state.players[0].active_pokemon
	replace_slot_card(game,own,"CSM1DC_044")
	energy(game,2)
	var dce:=add_hand(game,"CSM1DC_324")
	state.players[0].hand.erase(dce)
	own.attached_energy.append(dce)
	check(game.act("declare_attack",0,1),"energy discard attack enters selection")
	check(game.interaction!=null,"energy discard creates choice")
	check(not game.act("effect_choice",0,game.interaction.token,null,[0,2]),"redundant energy discard is rejected")
	check(game.act("effect_choice",0,game.interaction.token,null,[2]),"DCE pays one-energy discard with one card")
	check(dce not in own.attached_energy and dce in state.players[0].discard_pile,"selected Energy card discarded after damage")
	game.dispose()

func zone_acceleration_and_formula() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	# Exercise the shared recipe directly with explicit known choices, independent of the printed UID.
	var zone=preload("res://AZoneEffect.gd").new("discard","attach",2,{"card_type":["Basic Energy"]},"field")
	var a:=add_hand(game,"CSM1DC_FIR")
	var b:=add_hand(game,"CSM1DC_GRA")
	for c: CardInstance in [a,b]: state.players[0].hand.erase(c); state.players[0].discard_pile.append(c)
	var context:={"a_zone_cards":[a,b],"a_zone_assign":[{"source":a,"target":own},{"source":b,"target":state.players[0].bench[0]}]}
	zone.execute(own.get_top_card(),[context],state)
	check(a in own.attached_energy and b in state.players[0].bench[0].attached_energy,"acceleration assigns each Energy to chosen field target")
	check(a not in state.players[0].discard_pile and b not in state.players[0].discard_pile,"acceleration removes cards from source zone")
	var damage=preload("res://ADamage.gd")
	var enemy:=state.players[1].active_pokemon
	check(damage.evaluate({"kind":"energy_count","scope":"own_field","type":"G","base":10,"per_unit":20},own,enemy,state,game.gsm.coin_flipper,game.gsm.effect_processor)==30,"field-energy formula filters energy type")
	check(damage.evaluate({"kind":"pokemon_count","scope":"opponent_bench","base":20,"per_unit":50},own,enemy,state,game.gsm.coin_flipper,game.gsm.effect_processor)==70,"Bench count formula uses opposing side")
	check(game.gsm.count_player_total_cards(0)==60,"acceleration conserves all cards")
	game.dispose()

func counter_ability_and_protection() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var enemy:=state.players[1].bench[0]
	replace_slot_card(game,own,"CSM1DC_025")
	check(game.act("declare_ability",0,0,own),"Feather Arrow ability enters field choice")
	check(game.interaction!=null and enemy in game.interaction.current_step().items,"Feather Arrow offers enemy Bench")
	check(game.act("effect_choice",0,game.interaction.token,null,[1]),"Feather Arrow chooses target")
	check(enemy.damage_counters==20,"Feather Arrow places two counters")
	check(not game.act("declare_ability",0,0,own),"Feather Arrow once per card per turn")
	var processor:=game.gsm.effect_processor
	var protection:=preload("res://AEffects.gd").Protection.new(false,false)
	protection.bind_default_attack_index(0)
	protection.execute_attack(own,enemy,0,state)
	state.turn_number+=1
	check(processor.is_damage_prevented_by_defender_ability(enemy,own,state),"damage-only protection blocks attack damage")
	check(not processor.is_attack_effect_prevented_by_defender_ability(enemy,own,state),"damage-only protection allows other effects")
	own.clear_on_leave_active()
	check(not processor.is_damage_prevented_by_defender_ability(enemy,own,state),"protection disappears after leaving Active")
	state.turn_number+=1
	var toxic:=preload("res://AEffects.gd").ToxicPoison.new(10)
	toxic.execute_attack(own,enemy,0,state)
	check(enemy.status_conditions.poisoned and processor.get_poison_damage_bonus(enemy,state)==90,"toxic poison totals ten counters per check")
	enemy.clear_all_status()
	check(processor.get_poison_damage_bonus(enemy,state)==0,"poison damage override clears with poison")
	game.dispose()

func entry_trigger_resume() -> void:
	var counts: Dictionary=spec.theme_deck.duplicate()
	counts["CSM1DC_FIR"]-=1
	counts["CSM1DC_121"]=1
	var game: Match
	var lele: CardInstance
	for seed_value in range(100,180):
		game=Match.new(spec,false,counts,{"seed":seed_value,"deck":counts,"opponent":spec.theme_deck,"actions":[]})
		opening(game)
		var has_lead:=false
		for card: CardInstance in game.gsm.game_state.players[0].hand:
			if card.card_data.get_uid()=="CSM1DC_121": lele=card
			elif card.is_basic_pokemon(): has_lead=true
		if lele!=null and has_lead: break
		lele=null
		game.dispose()
	check(lele!=null,"entry replay fixture with Tapu Lele")
	if lele==null: return
	for side in 2:
		for card: CardInstance in game.gsm.game_state.players[side].hand:
			if card.is_basic_pokemon() and card!=lele: check(game.act("lead",side,card),"entry fixture lead"); break
	check(game.act("ready",0),"entry fixture ready")
	check(game.act("bench",0,lele),"Tapu Lele played from hand")
	check(game.interaction!=null and game.interaction.current_step().id=="a_trigger_use","entry immediately asks optional ability")
	var restored:=Match.new(spec,false,{}, {"seed":game.battle_seed,"deck":game.chosen,"opponent":game.opponent_deck,"actions":game.journal})
	check(restored.restored and restored.interaction!=null and restored.interaction.current_step().id=="a_trigger_use","restore immediate entry trigger")
	check(game.act("effect_choice",0,game.interaction.token,null,[1]),"decline entry ability")
	check(game.interaction==null and not game.gsm.effect_processor.can_use_ability(game.gsm.game_state.players[0].bench.back(),game.gsm.game_state,0),"declined entry ability cannot be postponed")
	check(restored.act("effect_choice",0,restored.interaction.token,null,[0]),"accept restored entry ability")
	check(restored.interaction!=null and restored.interaction.current_step().id=="a_zone_cards","accepted trigger opens native search")
	check(restored.act("effect_choice",0,restored.interaction.token,null,[]),"entry search may whiff")
	check(restored.interaction==null,"entry search completes and clears trigger")
	game.dispose()
	restored.dispose()

func copied_formula_damage() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var enemy:=state.players[1].active_pokemon
	replace_slot_card(game,own,"CSM1DC_158")
	replace_slot_card(game,state.players[1].bench[0],"CSM1DC_005")
	for n in 2:
		var dark:=add_hand(game,"CSM1DC_DAR")
		state.players[0].hand.erase(dark); own.attached_energy.append(dark)
	enemy.get_top_card().card_data=enemy.get_card_data().duplicate(true)
	enemy.get_card_data().hp=5000
	enemy.get_card_data().weakness_energy="D"
	enemy.get_card_data().weakness_value="×2"
	var coins:=FixedCoins.new([true,true,false])
	game.gsm.coin_flipper=coins
	game.gsm.effect_processor.coin_flipper=coins
	check(game.act("declare_attack",0,1),"Trickster GX enters copied-attack selection")
	check(game.interaction!=null and game.interaction.current_step().items.size()==4,"Trickster includes opposing Bench attacks")
	var option: Dictionary=game.interaction.current_step().items[2]
	game.gsm.effect_processor.a_preview=true
	var preview:=game.gsm._calculate_attack_damage(own,enemy,own.get_card_data().attacks[1],1,[{"copied_attack":[option]}])
	game.gsm.effect_processor.a_preview=false
	check(preview==110 and coins.calls==0,"copied coin-table preview uses expectation without consuming RNG")
	check(game.act("effect_choice",0,game.interaction.token,null,[2]),"copy Bench coin-table attack")
	check(enemy.damage_counters==140 and coins.calls==3,"copied raw formula resolves before the copier's weakness matchup")
	check(game.gsm.gx_used[0],"copied GX consumes one GX allowance")
	game.dispose()

func memory_and_roadblock() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	replace_slot_card(game,own,"CSM1cC_117")
	var memory:=add_hand(game,"CSM1cC_132")
	check(game.act("declare_tool",0,memory),"Memory Tool opens attachment")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"Memory Tool attaches to Silvally")
	check(own.get_energy_type()=="R" and own.get_card_data().energy_type=="C","Memory changes derived type and preserves printed CardData")
	own.remove_attached_tool(memory)
	state.players[0].discard_pile.append(memory)
	check(own.get_energy_type()=="C","Memory type ends when Tool leaves")
	game.dispose()

func evolution_stadiums() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var sea:=add_hand(game,"CSM1DC_316")
	check(game.act("declare_play_stadium",0,sea),"Sea of Nothingness played")
	own.set_status("poisoned",true)
	own.effects.append({"type":"csv10c_poison_damage_bonus","amount":90})
	check(game.act("evolve",0,hand(game,"CSM1DC_029"),own),"evolve under Sea")
	check(own.status_conditions.poisoned and game.gsm.effect_processor.get_poison_damage_bonus(own,state)==90,"Sea preserves poison and its damage override through evolution")
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	own=state.players[0].active_pokemon
	var town:=add_hand(game,"CSM1DC_322")
	check(game.act("declare_play_stadium",0,town),"Po Town played")
	own.damage_counters=50
	var evo:=hand(game,"CSM1DC_029")
	evo.card_data=evo.card_data.duplicate(true)
	evo.card_data.hp=70
	check(game.act("evolve",0,evo,own),"Po Town evolution accepted")
	check(own.damage_counters==80,"Po Town places exactly three counters")
	check(game.gsm.get_pending_decision_snapshot().get("kind")=="take_prize","Po Town evolution knockout resolves immediately")
	game.dispose()

func retreat_and_warp_energy() -> void:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	var pouch:=add_hand(game,"CSM1DC_271")
	check(game.act("declare_tool",0,pouch),"Dash Pouch declaration")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"Dash Pouch attachment")
	energy(game,1)
	var retreat_energy:=own.attached_energy[0]
	check(game.act("retreat",0,0,state.players[0].bench[0],[0]),"retreat with Dash Pouch")
	check(retreat_energy in state.players[0].hand and retreat_energy not in state.players[0].discard_pile,"Dash Pouch returns retreat energy to hand")
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	own=state.players[0].active_pokemon
	own.set_status("poisoned",true)
	var warp:=add_hand(game,"CSM1bC_151")
	check(game.act("attach",0,warp,own),"Warp Energy attachment")
	check(game.interaction!=null and game.interaction.kind=="warp_energy","Warp Energy immediately asks replacement")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"Warp Energy chooses actual Bench slot")
	check(own in state.players[0].bench and warp in own.attached_energy and not own.status_conditions.poisoned,"Warp switches, keeps Energy, and clears outgoing status")
	check(game.gsm.count_player_total_cards(0)==60,"Warp Energy conserves cards")
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	for n in 4:
		var basic:=add_hand(game,"CSM1DC_028",1)
		state.players[1].hand.erase(basic)
		var extra:=PokemonSlot.new()
		extra.pokemon_stack.append(basic)
		extra.turn_played=1
		state.players[1].bench.append(extra)
	var sudo:=add_hand(game,"CSM1cC_037")
	check(game.act("bench",0,sudo),"Roadblock enters own Bench")
	check(game.interaction!=null and game.interaction.kind=="bench_limit_cleanup","Roadblock immediately requires opposing Bench cleanup")
	check(game.interaction!=null and game.interaction.chooser()==1,"Bench cleanup belongs to affected opponent")
	check(game.act("effect_choice",1,game.interaction.token,null,game.ai_choices()),"opponent chooses excess Bench Pokemon")
	check(state.players[1].bench.size()==4,"Roadblock reduces opposing Bench to four")
	check(game.gsm.count_player_total_cards(1)==60,"Bench cleanup conserves cards")
	game.dispose()

func multi_step_choices() -> void:
	var game:=fixture()
	var ball:=add_hand(game,"CSM1DC_249")
	add_hand(game,"CSM1DC_FIR")
	add_hand(game,"CSM1DC_FIR")
	var before:=game.gsm.game_state.players[0].hand.size()
	check(game.act("declare_trainer",0,ball),"declare Ultra Ball")
	check(game.interaction!=null and game.interaction.current_step().id=="discard_cards","upstream discard cost step")
	var token:=game.interaction.token
	check(not game.act("effect_choice",0,token,null,[0,0]),"duplicate cost is rejected")
	check(game.act("effect_choice",0,token,null,[0,1]),"choose two cost cards")
	check(not game.act("effect_choice",0,token,null,[]),"stale step token is rejected")
	check(not game.interaction.can_cancel(),"search cannot cancel after paying declaration cost")
	check(game.act("effect_choice",0,game.interaction.token,null,[]),"explicit failed search is allowed")
	check(game.interaction==null and game.gsm.game_state.players[0].hand.size()==before-3,"failed search still discards cost and Ultra Ball")
	check(game.gsm.count_player_total_cards(0)==60,"multi-step trainer conserves cards")
	game.dispose()

func resume_in_selection() -> void:
	var counts: Dictionary=spec.theme_deck.duplicate()
	counts.erase("CSM1DC_313")
	counts["CSM1DC_249"]=4
	var game: Match
	var ball: CardInstance
	for i in range(100,140):
		game=Match.new(spec,false,counts,{"seed":i,"deck":counts,"opponent":spec.theme_deck,"actions":[]})
		opening(game)
		for c: CardInstance in game.gsm.game_state.players[0].hand:
			if c.card_data.get_uid()=="CSM1DC_249": ball=c; break
		if ball!=null: break
		game.dispose()
	check(ball!=null,"find deterministic opening with Ultra Ball")
	for side in 2:
		for c: CardInstance in game.gsm.game_state.players[side].hand:
			if c.is_basic_pokemon(): check(game.act("lead",side,c),"replay fixture lead"); break
	check(game.act("ready",0),"replay fixture ready")
	check(game.act("declare_trainer",0,ball),"persist declaration")
	check(game.act("effect_choice",0,game.interaction.token,null,[0,1]),"persist discard choice")
	var bytes:=var_to_bytes({"seed":game.battle_seed,"deck":game.chosen,"opponent":game.opponent_deck,"actions":game.journal})
	var restored:=Match.new(spec,false,{},bytes_to_var(bytes))
	check(restored.restored and restored.interaction!=null,"restore unresolved search")
	check(restored.interaction.current_step().id==game.interaction.current_step().id,"restore same selection step")
	check(restored.interaction.token==game.interaction.token,"restore same current window token")
	check(snapshot(restored)==snapshot(game),"restore exact zones before paying cost")
	check(game.act("effect_choice",0,game.interaction.token,null,[0]),"commit original selection")
	check(restored.act("effect_choice",0,restored.interaction.token,null,[0]),"commit restored selection")
	check(snapshot(restored)==snapshot(game),"restored search, cost and shuffle match original")
	game.dispose()
	restored.dispose()

func run() -> void:
	spec=JSON.parse_string(FileAccess.get_file_as_string("res://data.json"))
	damage_order()
	shared_energy_and_defense()
	targeted_damage_and_energy_choices()
	zone_acceleration_and_formula()
	counter_ability_and_protection()
	entry_trigger_resume()
	copied_formula_damage()
	memory_and_roadblock()
	evolution_stadiums()
	retreat_and_warp_energy()
	multi_step_choices()
	resume_in_selection()
	if failed: quit(1); return
	print("A_SHARED_ENGINE_PASS checks=",checked)
	quit()
