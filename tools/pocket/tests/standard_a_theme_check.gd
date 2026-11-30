extends SceneTree

const Match = preload("res://Match.gd")
var spec: Dictionary
var checked := 0
var failed:=false

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, description: String) -> void:
	if not condition:
		failed=true
		push_error("A_THEME_FAILED " + description)
		quit(1)
		assert(condition, description)
	checked += 1

func opening(game: Match) -> void:
	for step in 30:
		var pending := game.gsm.get_pending_decision_snapshot()
		if pending.get("kind")=="choose_starting_player":
			var side: int = pending.owner_player_index
			check(game.act("first",side,side==0),"starting choice")
		elif pending.get("kind")=="mulligan_extra_draw":
			check(game.act("bonus",pending.owner_player_index,0),"mulligan choice")
		else: return

func take(p: PlayerState, uid: String) -> CardInstance:
	for card: CardInstance in p.deck:
		if card.card_data.get_uid()==uid:
			p.deck.erase(card)
			return card
	check(false,"fixture missing "+uid)
	return null

func slot(p: PlayerState, uid: String) -> PokemonSlot:
	var result := PokemonSlot.new()
	result.pokemon_stack.append(take(p,uid))
	result.turn_played=1
	return result

func fixture() -> Match:
	var game := Match.new(spec,false,spec.theme_deck)
	check(game.restored,"theme deck starts")
	opening(game)
	var state := game.gsm.game_state
	state.phase=GameState.GamePhase.MAIN
	state.turn_number=5
	state.current_player_index=0
	for side in 2:
		var p: PlayerState = state.players[side]
		p.deck.append_array(p.hand)
		p.hand.clear()
		p.active_pokemon=slot(p,"CSM1DC_028")
		p.bench.append(slot(p,"CSM1DC_043"))
		var prizes: Array[CardInstance]=[]
		for i in 6: prizes.append(p.deck.pop_back())
		p.set_prizes(prizes)
	return game

func hand(game: Match, uid: String, side:=0) -> CardInstance:
	var p := game.gsm.game_state.players[side]
	var card := take(p,uid)
	p.hand.append(card)
	return card

func energy(game: Match, count: int, side:=0) -> void:
	var p := game.gsm.game_state.players[side]
	for i in count: p.active_pokemon.attached_energy.append(take(p,"CSM1DC_FIR"))

func promote_gx(game: Match, side:=0) -> void:
	var p := game.gsm.game_state.players[side]
	p.active_pokemon.pokemon_stack.append(take(p,"CSM1DC_029"))
	p.active_pokemon.pokemon_stack.append(take(p,"CSM1aC_004"))

func check_trainers() -> void:
	var game := fixture()
	var state := game.gsm.game_state
	var p := state.players[0]
	var hau := hand(game,"CSM1DC_295")
	var before := p.hand.size()
	check(game.act("trainer",0,hau),"Hau accepted")
	check(p.hand.size()==before+2 and state.supporter_used_this_turn,"Hau draws three and consumes supporter")
	check(not game.act("trainer",0,hand(game,"CSM1DC_295")),"second supporter rejected")
	var potion := hand(game,"CSM1DC_237")
	check(not game.act("trainer",0,potion,p.active_pokemon),"Potion cannot heal undamaged target")
	p.active_pokemon.damage_counters=50
	check(game.act("trainer",0,potion,p.active_pokemon),"Potion accepted")
	check(p.active_pokemon.damage_counters==20,"Potion heals exactly 30")
	var switch_card := hand(game,"CSM1DC_257")
	var next := p.bench[0]
	check(game.act("trainer",0,switch_card,next),"Switch accepted")
	check(p.active_pokemon==next and not state.retreat_used_this_turn,"Switch preserves manual retreat")
	var nest := hand(game,"CSM1DC_247")
	check(not game.act("trainer",0,nest,null,[999]),"invalid Nest Ball choice rejected")
	var chosen := -1
	for i in p.deck.size():
		if p.deck[i].is_basic_pokemon(): chosen=i; break
	var searched: CardInstance=p.deck[chosen]
	check(game.act("trainer",0,nest,null,[chosen]),"Nest Ball accepted")
	check(p.bench.back().get_top_card()==searched and searched not in p.deck,"Nest Ball benches chosen basic")
	check(game.gsm.count_player_total_cards(0)==60,"trainer conservation")
	game.dispose()
	game=fixture()
	state=game.gsm.game_state
	state.turn_number=2
	hand(game,"CSM1DC_FIR")
	check(game.act("trainer",0,hand(game,"CSM1DC_313")),"Lillie first turn accepted")
	check(state.players[0].hand.size()==8,"Lillie draws to eight on own first turn")
	game.dispose()
	game=fixture()
	check(game.act("trainer",0,hand(game,"CSM1DC_313")),"Lillie later accepted")
	check(game.gsm.game_state.players[0].hand.size()==6,"Lillie draws to six later")
	game.dispose()

func check_evolution_and_retreat() -> void:
	var game := fixture()
	var p := game.gsm.game_state.players[0]
	var evo := hand(game,"CSM1DC_029")
	var gx := hand(game,"CSM1aC_004")
	check(game.act("evolve",0,evo,p.active_pokemon),"Charmeleon evolution")
	check(not game.act("evolve",0,gx,p.active_pokemon),"same-turn second evolution rejected")
	game.gsm.game_state.turn_number=7
	check(game.act("evolve",0,gx,p.active_pokemon),"Charizard GX evolution")
	energy(game,3)
	var next := p.bench[0]
	check(not game.act("retreat",0,0,next,[0,0]),"duplicate retreat energy rejected")
	check(game.act("retreat",0,0,next,[0,1]),"manual retreat accepted")
	check(p.active_pokemon==next and p.bench[0].attached_energy.size()==1,"retreat uses selected energies")
	check(game.gsm.count_player_total_cards(0)==60,"evolution and retreat conservation")
	game.dispose()

func check_gx() -> void:
	var game := fixture()
	promote_gx(game)
	energy(game,3)
	var enemy := game.gsm.game_state.players[1]
	var before := enemy.deck.size()
	check(game.act("attack",0,2),"Raging Out GX accepted")
	check(enemy.deck.size()==before-11,"GX mills ten then opponent draws one")
	check(game.gsm.gx_used[0] and not game.gsm.gx_used[1],"GX allowance belongs to player")
	game.gsm.game_state.current_player_index=0
	game.gsm.game_state.turn_number=7
	game.gsm.game_state.phase=GameState.GamePhase.MAIN
	check(not game.act("attack",0,2),"second GX rejected")
	check(game.gsm.count_player_total_cards(1)==60,"GX milling conservation")
	game.dispose()
	game=fixture()
	promote_gx(game,0)
	promote_gx(game,1)
	energy(game,5)
	check(game.act("attack",0,1),"Crimson Storm accepted")
	check(game.gsm.game_state.players[0].active_pokemon.attached_energy.size()==2,"Crimson Storm discards three Fire")
	var pending := game.gsm.get_pending_decision_snapshot()
	check(pending.get("kind")=="take_prize" and pending.get("count")==2,"GX knockout awards two prizes")
	for i in 2:
		var p := game.gsm.game_state.players[0]
		for j in p.get_prize_layout().size():
			if p.get_prize_at_slot(j): check(game.act("prize",0,j),"GX prize accepted"); break
	check(game.gsm.game_state.players[0].prizes.size()==4,"both GX prizes collected")
	check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"GX knockout conservation")
	game.dispose()
	game=fixture()
	promote_gx(game)
	energy(game,3)
	var opponent := game.gsm.game_state.players[1]
	while opponent.deck.size()>10: opponent.discard_pile.append(opponent.deck.pop_back())
	var ai := game.opponent_action(0)
	check(ai.get("kind")=="attack" and ai.get("index")==2,"AI chooses GX for deck-out win")
	check(game.act("attack",0,ai.index) and game.gsm.game_state.winner_index==0,"GX deck-out resolves to victory")
	game.dispose()

func snapshot(game: Match) -> Dictionary:
	var state := game.gsm.game_state
	var data := {"turn":state.turn_number,"side":state.current_player_index,"phase":state.phase,"gx":game.gsm.gx_used.duplicate(),"players":[]}
	for p: PlayerState in state.players:
		var player := {"deck":[],"hand":[],"discard":[],"prizes":[],"slots":[]}
		for pair: Array in [[p.deck,player.deck],[p.hand,player.hand],[p.discard_pile,player.discard],[p.prizes,player.prizes]]:
			for card: CardInstance in pair[0]: pair[1].append(card.card_data.get_uid())
		for spot: PokemonSlot in [p.active_pokemon]+p.bench:
			if spot==null: player.slots.append(null); continue
			var entry := {"stack":[],"energy":[],"damage":spot.damage_counters}
			for card: CardInstance in spot.pokemon_stack: entry.stack.append(card.card_data.get_uid())
			for card: CardInstance in spot.attached_energy: entry.energy.append(card.card_data.get_uid())
			player.slots.append(entry)
		data.players.append(player)
	return data

func full_games() -> void:
	var stats := {"wins":[0,0],"evolve":0,"trainer":0,"gx":0,"resumes":0}
	for seed_value in range(16):
		var game := Match.new(spec,false,spec.theme_deck,{"seed":1000+seed_value,"deck":spec.theme_deck,"opponent":spec.theme_deck,"actions":[]})
		opening(game)
		for side in 2:
			var p := game.gsm.game_state.players[side]
			for card: CardInstance in p.hand.duplicate():
				if not card.is_basic_pokemon(): continue
				if p.active_pokemon==null: check(game.act("lead",side,card),"full game lead")
				elif p.bench.size()<3: check(game.act("reserve",side,card),"full game bench")
		check(game.act("ready",0),"full game ready")
		for tick in 2000:
			var state := game.gsm.game_state
			if state.is_game_over(): break
			var pending := game.gsm.get_pending_decision_snapshot()
			var side: int=game.interaction.chooser() if game.interaction!=null else pending.get("owner_player_index",state.current_player_index)
			var a := game.opponent_action(side)
			if seed_value%4==0 and pending.is_empty() and game.gsm.is_gx_attack(side,2) and game.gsm.can_use_attack(side,2):
				a={"kind":"attack","index":2}
			check(not a.is_empty(),"AI always supplies current legal action")
			var accepted := false
			match a.kind:
				"bench", "evolve", "trainer": accepted=game.act(a.kind,side,a.card,a.get("slot"),a.get("choices",[]))
				"energy": accepted=game.act("attach",side,a.card,a.slot)
				"declare": accepted=game.act("declare_"+a.action,side,a.get("card",a.get("index",0)),a.get("slot"))
				"effect_choice": accepted=game.act("effect_choice",side,a.token,null,a.choices)
				"attack":
					if game.gsm.is_gx_attack(side,a.index): stats.gx+=1
					accepted=game.act("declare_attack",side,a.index)
				"prize": accepted=game.act("prize",side,a.index)
				"replace": accepted=game.act("promote",side,0,a.slot)
				"retreat": accepted=game.act("retreat",side,0,a.slot,a.choices)
				"end": accepted=game.act("end",side)
			check(accepted,"AI action accepted "+str(a.kind))
			if stats.has(a.kind): stats[a.kind]+=1
			check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"full game card conservation")
			if tick%40==0 and not state.is_game_over():
				var restored := Match.new(spec,false,{}, {"seed":game.battle_seed,"deck":game.chosen,"opponent":game.opponent_deck,"actions":game.journal})
				check(restored.restored and snapshot(restored)==snapshot(game),"replay restores exact zones, evolution and GX use")
				restored.dispose()
				stats.resumes+=1
		check(game.gsm.game_state.is_game_over(),"full game terminates")
		stats.wins[game.gsm.game_state.winner_index]+=1
		game.dispose()
	check(stats.evolve>0 and stats.trainer>0 and stats.gx>0,"full games exercise evolution, trainers and GX")
	print("A_THEME_FULL_GAMES ",JSON.stringify(stats))

func run() -> void:
	spec=JSON.parse_string(FileAccess.get_file_as_string("res://data.json"))
	check(spec.cards.size()>=18,"original supported cards retained")
	check_trainers()
	check_evolution_and_retreat()
	check_gx()
	full_games()
	if failed: quit(1); return
	print("A_THEME_PASS checks=",checked)
	quit()
