extends "a_shared_engine_check.gd"

func exercise(record: Dictionary) -> bool:
	var game:=fixture()
	var state:=game.gsm.game_state
	var p:=state.players[0]
	var uid: String=record.set_code+"_"+record.card_index
	var card:=add_hand(game,uid)
	for prize: CardInstance in p.prizes: prize.face_up=false
	var taken: CardInstance=state.players[1].prizes[0]
	state.players[1].take_prize_card(taken)
	for code: String in ["CSM1DC_FIR","CSM1aC_151"]:
		var energy:=add_hand(game,code,1)
		state.players[1].hand.erase(energy)
		state.players[1].active_pokemon.attached_energy.append(energy)
	if card.get_name()=="水补丁": replace_slot_card(game,p.bench[0],"CSM1DC_054")
	for n in 3: add_hand(game,"CSM1DC_FIR")
	add_hand(game,"CSM1aC_004")
	for item: String in ["CSM1DC_295","CSM1DC_FIR","CSM1DC_237"]: add_hand(game,item,1)
	for source: PokemonSlot in p.get_all_pokemon():
		source.damage_counters=30 if card.get_name()=="伤害转移器" else 20
		for item: String in ["CSM1DC_FIR","CSM1DC_WAT"]:
			var energy:=add_hand(game,item)
			p.hand.erase(energy); source.attached_energy.append(energy)
	for item: String in ["CSM1DC_FIR","CSM1DC_FIR","CSM1DC_FIR","CSM1DC_WAT","CSM1DC_295","CSM1DC_028","CSM1DC_043"]:
		var discarded:=add_hand(game,item)
		p.hand.erase(discarded); p.discard_pile.append(discarded)
	if card.card_data.name=="场地吹风机":
		var tool:=add_hand(game,"CSM1DC_268")
		p.hand.erase(tool); p.bench[0].attached_tool=tool
	var kind: String={"Tool":"tool","Stadium":"play_stadium"}.get(record.card_type,"trainer")
	if record.card_type in ["Basic Energy","Special Energy"]:
		check(game.act("attach",0,card,p.active_pokemon),"catalog Energy attaches "+uid)
	elif kind=="trainer" and not game.can_train(0,card):
		check(false,"catalog card fixture cannot exercise "+uid+" "+card.get_name())
		game.dispose(); return false
	else:
		if not game.act("declare_"+kind,0,card):
			check(false,"catalog card declaration "+uid)
			game.dispose(); return false
		for choice in 40:
			if game.interaction==null: break
			var side:=game.interaction.chooser()
			var token:=game.interaction.token
			var step:=game.interaction.current_step()
			if not game.act("effect_choice",side,token,null,game.ai_choices()):
				check(false,"catalog card choice "+uid+" / "+str(step.id))
				game.dispose(); return false
		check(game.interaction==null,"catalog card completes "+uid)
	check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"catalog card conserves cards "+uid)
	game.dispose()
	return not failed

func run() -> void:
	spec=JSON.parse_string(FileAccess.get_file_as_string("res://data.json"))
	var cards:=0
	for record: Dictionary in spec.cards:
		if record.card_type=="Pokemon": continue
		if not exercise(record): quit(1); return
		cards+=1
		if cards%10==0: await process_frame
	if failed: quit(1); return
	print("A_CATALOG_TRAINERS_PASS cards=",cards," checks=",checked)
	quit()
