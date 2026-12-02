extends "a_shared_engine_check.gd"

func exercise(record: Dictionary) -> bool:
	var game:=fixture()
	var state:=game.gsm.game_state
	var p:=state.players[0]
	var uid: String=record.set_code+"_"+record.card_index
	var card:=add_hand(game,uid)
	if record.get("regulation_mark","")=="B":
		replace_slot_card(game,p.active_pokemon,"CSM1DC_054")
		state.last_knockout_turn_against[0]=state.turn_number-1
		state.shared_turn_flags["b_knockout_types:0:%d" % (state.turn_number-1)]=["P","Y"]
		while state.players[1].prizes.size()>4: state.players[1].take_prize_card(state.players[1].prizes[0])
		if card.get_name() in ["赤日◇","水补丁"]: replace_slot_card(game,p.active_pokemon,"CSM1DC_054")
		if card.get_name()=="赤日◇":
			for n in 2:
				var extra:=PokemonSlot.new()
				var pokemon:=add_hand(game,"CSM1DC_028",1)
				state.players[1].hand.erase(pokemon)
				extra.pokemon_stack.append(pokemon)
				state.players[1].bench.append(extra)
		if card.get_name()=="慢出重锤": state.turn_number=2; state.first_player_index=1
		if card.get_name()=="柚丽嘉":
			var stadium:=add_hand(game,"CSM1aC_147")
			check(game.act("declare_play_stadium",0,stadium),"Bonnie fixture has a Stadium")
		for candidate: Dictionary in spec.cards:
			if candidate.card_type=="Pokemon" and candidate.stage=="Basic" and candidate.energy_type=="D":
				add_hand(game,candidate.set_code+"_"+candidate.card_index)
				var dark:=add_hand(game,candidate.set_code+"_"+candidate.card_index)
				p.hand.erase(dark)
				p.discard_card(dark)
				break

	for prize: CardInstance in p.prizes: prize.face_up=false
	var taken: CardInstance=state.players[1].prizes[0]
	state.players[1].take_prize_card(taken)
	for code: String in ["CSM1DC_FIR","CSM1aC_151"]:
		var energy:=add_hand(game,code,1)
		state.players[1].hand.erase(energy)
		state.players[1].active_pokemon.attached_energy.append(energy)
	if card.get_name()=="水补丁": replace_slot_card(game,p.bench[0],"CSM1DC_054")
	if card.get_name()=="希嘉娜": replace_slot_card(game,p.bench[0],"CSM1aC_100")
	if card.get_name()=="异兽之环": replace_slot_card(game,p.bench[0],"CSM1aC_095")
	for n in 3: add_hand(game,"CSM1DC_FIR")
	if record.get("regulation_mark","")=="B":
		for n in 2: add_hand(game,"CSM1DC_WAT")
	add_hand(game,"CSM1aC_004")
	for item: String in ["CSM1DC_295","CSM1DC_FIR","CSM1DC_237"]: add_hand(game,item,1)
	for source: PokemonSlot in p.get_all_pokemon():
		source.damage_counters=source.get_max_hp()-20 if card.get_name()=="绝处逢生药水" else (30 if card.get_name()=="伤害转移器" else 20)
		for item: String in ["CSM1DC_FIR","CSM1DC_WAT","CSM1DC_GRA"]:
			var energy:=add_hand(game,item)
			p.hand.erase(energy); source.attached_energy.append(energy)
	for item: String in ["CSM1DC_FIR","CSM1DC_FIR","CSM1DC_FIR","CSM1DC_WAT","CSM1DC_295","CSM1DC_028","CSM1DC_043","CSM1DC_030"]:
		var discarded:=add_hand(game,item)
		p.hand.erase(discarded); p.discard_pile.append(discarded)
	if card.card_data.name=="场地吹风机":
		var tool:=add_hand(game,"CSM1DC_268")
		p.hand.erase(tool); p.bench[0].attached_tool=tool
	if card.get_name()=="特制捕捉器": add_hand(game,uid)
	if card.get_name()=="夏伯的孤注一掷":
		for held: CardInstance in p.hand.duplicate():
			if held!=card: p.hand.erase(held); p.deck.append(held)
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
	var b_mark: bool="--mark=B" in OS.get_cmdline_user_args()
	spec=preload("res://LaunchCatalog.gd").battle_spec() if b_mark else JSON.parse_string(FileAccess.get_file_as_string("res://data.json"))
	var cards:=0
	for record: Dictionary in spec.cards:
		if record.card_type=="Pokemon": continue
		if b_mark and record.regulation_mark!="B": continue
		if not exercise(record): quit(1); return
		cards+=1
		if cards%10==0: await process_frame
	if failed: quit(1); return
	print("B_CATALOG_TRAINERS_PASS" if b_mark else "A_CATALOG_TRAINERS_PASS"," cards=",cards," checks=",checked)
	quit()
