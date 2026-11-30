extends "a_shared_engine_check.gd"

func exercise(record: Dictionary) -> bool:
	var game:=fixture()
	var state:=game.gsm.game_state
	var p:=state.players[0]
	var source:=p.bench[0]
	source.get_top_card().card_data=root.get_node("CardDatabase").get_card(record.set_code,record.card_index)
	var name: String=record.abilities[0].name
	source.turn_evolved=state.turn_number
	source.mark_entered_bench_from_hand(state.turn_number)
	if spec.a_effects[record.effect_id].ability.get("trigger","normal")!="normal": state.shared_turn_flags.a_trigger_source=source.get_top_card().instance_id
	state.shared_turn_flags.a_trigger_energy_type="P"
	for uid: String in ["CSM1DC_FAI","CSM1DC_PSY","CSM1DC_LIG"]: add_hand(game,uid)
	for uid: String in ["CSM1DC_PSY","CSM1DC_MET"]:
		var card:=add_hand(game,uid)
		p.hand.erase(card); p.discard_pile.append(card)
	for uid: String in ["CSM1DC_PSY","CSM1DC_LIG"]:
		var card:=add_hand(game,uid)
		p.hand.erase(card); p.active_pokemon.attached_energy.append(card)
	for side in 2:
		var tool:=add_hand(game,"CSM1DC_268",side)
		state.players[side].hand.erase(tool)
		state.players[side].active_pokemon.attached_tool=tool
	var special:=add_hand(game,"CSM1aC_151",1)
	state.players[1].hand.erase(special); state.players[1].active_pokemon.attached_energy.append(special)
	add_hand(game,"CSM1DC_295",1)
	if name=="能量进化":
		var evo:=add_hand(game,"CSM1aC_034")
		p.hand.erase(evo); p.deck.push_front(evo)
	if name=="淘汰":
		for n in 3:
			var extra:=add_hand(game,"CSM1DC_028")
			p.hand.erase(extra)
			var spot:=PokemonSlot.new()
			spot.pokemon_stack.append(extra); p.bench.append(spot)
	if name=="号令": p.deck.append_array(p.hand); p.hand.clear()
	if name=="初始化":
		var evo:=add_hand(game,"CSM1DC_029",1)
		state.players[1].hand.erase(evo); state.players[1].active_pokemon.pokemon_stack.append(evo)
	check(game.gsm.effect_processor.can_use_ability(source,state,0),"catalog ability available "+name)
	if not game.act("declare_ability",0,0,source):
		check(false,"catalog ability declares "+name); game.dispose(); return false
	for choice in 40:
		if game.interaction==null: break
		if not game.act("effect_choice",game.interaction.chooser(),game.interaction.token,null,game.ai_choices()):
			check(false,"catalog ability choice "+name+" / "+str(game.interaction.current_step().id)); game.dispose(); return false
	check(game.interaction==null,"catalog ability completes "+name)
	check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"catalog ability conserves cards "+name)
	game.dispose()
	return not failed

func run() -> void:
	spec=JSON.parse_string(FileAccess.get_file_as_string("res://data.json"))
	var count:=0
	for record: Dictionary in spec.cards:
		if record.card_type!="Pokemon" or record.abilities.is_empty(): continue
		var recipe: Dictionary=spec.a_effects[record.effect_id].ability
		var script: String=recipe.get("script","")
		if not recipe.has("ability_effect") and recipe.get("class","")!="DrawCards" and not "AbilityDraw" in script and not "AbilityDiscardDrawAny" in script: continue
		if not exercise(record): quit(1); return
		count+=1
		if count%10==0: await process_frame
	if not failed: print("A_CATALOG_ABILITIES_PASS cards=",count," checks=",checked)
	quit(1 if failed else 0)
