extends "a_shared_engine_check.gd"
## Exercise every recognized printed attack through its ordinary serialized command path.

func exercise_attack(record: Dictionary,index: int) -> bool:
	var game:=fixture()
	var state:=game.gsm.game_state
	var own:=state.players[0].active_pokemon
	own.get_top_card().card_data=root.get_node("CardDatabase").get_card(record.set_code,record.card_index)
	for target: PokemonSlot in state.players[1].get_all_pokemon():
		target.get_top_card().card_data=target.get_card_data().duplicate(true)
		target.get_card_data().hp=50000
	for suffix: String in ["DAR","FAI","FIG","FIR","GRA","LIG","MET","PSY","WAT"]:
		for n in 5:
			var card:=add_hand(game,"CSM1DC_"+suffix)
			state.players[0].hand.erase(card)
			own.attached_energy.append(card)
	var uid: String=record.set_code+"_"+record.card_index
	if not game.act("declare_attack",0,index):
		check(false,"catalog attack declaration "+uid+" / "+str(index))
		game.dispose()
		return false
	for choice in 40:
		if game.interaction==null: break
		var side:=game.interaction.chooser()
		var token:=game.interaction.token
		var step:=game.interaction.current_step()
		if not game.act("effect_choice",side,token,null,game.ai_choices()):
			check(false,"catalog choice "+uid+" / "+str(index)+" / "+str(step.id))
			game.dispose()
			return false
	check(game.interaction==null,"catalog attack completes "+uid+" / "+str(index))
	check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"catalog attack conserves cards "+uid)
	game.dispose()
	return not failed

func run() -> void:
	spec=JSON.parse_string(FileAccess.get_file_as_string("res://data.json"))
	var pokemon:=0
	var attacks:=0
	for record: Dictionary in spec.cards:
		if record.card_type!="Pokemon": continue
		for i in record.attacks.size():
			if not exercise_attack(record,i): quit(1); return
			attacks+=1
		pokemon+=1
		if pokemon%10==0: await process_frame
	if failed: quit(1); return
	print("A_CATALOG_BATTLE_PASS cards=",pokemon," attacks=",attacks," checks=",checked)
	quit()
