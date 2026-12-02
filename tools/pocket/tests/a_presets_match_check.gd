extends "standard_a_theme_check.gd"

func run() -> void:
	spec=JSON.parse_string(FileAccess.get_file_as_string("res://data.json"))
	var gallery: Array=JSON.parse_string(FileAccess.get_file_as_string("res://gallery.json"))
	var presets: Array=JSON.parse_string(FileAccess.get_file_as_string("res://presets.json"))
	var args:=OS.get_cmdline_user_args()
	if args.size()==2 and args[0]=="--npc-deck":
		var catalog:=preload("res://LaunchCatalog.gd")
		spec=catalog.battle_spec()
		gallery=catalog.gallery()
		var deck: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(args[1]))
		presets=[{"name":deck.id,"cards":deck.cards}]
	if args.size()==2 and args[0]=="--chapter":
		var catalog:=preload("res://LaunchCatalog.gd")
		var route:=preload("res://AdventureRoute.gd")
		var chapter:=int(args[1])
		if chapter<2 or chapter>route.CHAPTERS.size(): quit(1); return
		spec=catalog.battle_spec()
		gallery=catalog.gallery()
		var data: Dictionary=route.CHAPTERS[chapter-1]
		presets=[]
		for step in range(1,route.LAST_STEP+1):
			if route.is_battle(step):
				presets.append({"name":data.trainers[step-1],"cards":route.chapter_opponent(chapter,step)})
		if chapter==route.CHAPTERS.size():
			presets.append({"name":route.CHAMPION_NAME,"cards":route.CHAMPION_DECK})
	var by_id: Dictionary={}
	for card: Dictionary in gallery: by_id[card.id]=card
	var records: Dictionary={}
	for card: Dictionary in spec.cards: records[card.set_code+"_"+card.card_index]=card
	var resumes:=0
	for number in presets.size():
		var preset: Dictionary=presets[number]
		var counts: Dictionary={}
		var names: Dictionary={}
		var basics:=0
		var total:=0
		for id: String in preset.cards:
			var c: Dictionary=by_id[id]
			var n:=int(preset.cards[id])
			check(c.playable,"preset card playable "+c.uid)
			counts[c.uid]=int(counts.get(c.uid,0))+n
			total+=n
			if c.kind=="宝可梦" and c.sub=="基础": basics+=n
			if c.sub!="基本能量":
				names[c.name]=int(names.get(c.name,0))+n
				check(names[c.name]<=4,"preset name limit "+c.name)
		check(total==60 and basics>0,"preset legal "+preset.name)
		if args.size()==2 and args[0]=="--chapter":
			check_npc_evolution_and_energy(counts,records,names,preset.name)
		var game:=Match.new(spec,false,counts,{"seed":3000+number,"deck":counts,"opponent":counts,"actions":[]})
		check(game.restored,"preset starts "+preset.name)
		opening(game)
		for side in 2:
			var p:=game.gsm.game_state.players[side]
			for card: CardInstance in p.hand.duplicate():
				if not card.is_basic_pokemon(): continue
				if p.active_pokemon==null: check(game.act("lead",side,card),"preset lead")
				elif p.bench.size()<3: check(game.act("reserve",side,card),"preset bench")
		check(game.act("ready",0),"preset ready")
		for tick in 2500:
			var state:=game.gsm.game_state
			if state.is_game_over(): break
			var pending:=game.gsm.get_pending_decision_snapshot()
			var side: int=game.interaction.chooser() if game.interaction!=null else pending.get("owner_player_index",state.current_player_index)
			var a:=game.opponent_action(side)
			check(not a.is_empty(),"preset AI action "+preset.name)
			var accepted:=false
			match a.kind:
				"bench", "evolve", "trainer": accepted=game.act(a.kind,side,a.card,a.get("slot"),a.get("choices",[]))
				"energy": accepted=game.act("attach",side,a.card,a.slot)
				"declare": accepted=game.act("declare_"+a.action,side,a.get("card",a.get("index",0)),a.get("slot"))
				"effect_choice": accepted=game.act("effect_choice",side,a.token,null,a.choices)
				"attack": accepted=game.act("declare_attack",side,a.index)
				"granted_attack": accepted=game.act("declare_granted_attack",side,a.index)
				"prize": accepted=game.act("prize",side,a.index)
				"replace": accepted=game.act("promote",side,0,a.slot)
				"retreat": accepted=game.act("retreat",side,0,a.slot,a.choices)
				"end": accepted=game.act("end",side)
			check(accepted,"preset action accepted "+preset.name+" / "+str(a))
			check(game.gsm.count_player_total_cards(0)==60 and game.gsm.count_player_total_cards(1)==60,"preset card conservation "+preset.name)
			if tick%60==0 and not state.is_game_over():
				var restored:=Match.new(spec,false,{}, {"seed":game.battle_seed,"deck":game.chosen,"opponent":game.opponent_deck,"actions":game.journal})
				check(restored.restored and snapshot(restored)==snapshot(game),"preset replay "+preset.name+" / "+str(tick))
				restored.dispose(); resumes+=1
			if tick%80==0: await process_frame
		check(game.gsm.game_state.is_game_over(),"preset reaches terminal "+preset.name)
		print("A_PRESET_GAME ",number," ",preset.name," turn=",game.gsm.game_state.turn_number," actions=",game.journal.size()," winner=",game.gsm.game_state.winner_index)
		game.dispose()
		if failed: quit(1); return
	if not failed: print("A_PRESETS_MATCH_PASS decks=",presets.size()," resumes=",resumes," checks=",checked)
	quit(1 if failed else 0)

func check_npc_evolution_and_energy(counts: Dictionary,records: Dictionary,names: Dictionary,npc: String) -> void:
	var energy: Dictionary={}
	for uid: String in counts:
		var card: Dictionary=records[uid]
		if card.card_type=="Basic Energy":
			energy[card.energy_provides]=int(energy.get(card.energy_provides,0))+int(counts[uid])
	var can_attack:=false
	for uid: String in counts:
		var card: Dictionary=records[uid]
		if str(card.evolves_from).is_empty(): continue
		check(names.has(card.evolves_from),"NPC evolution parent exists for %s / %s"%[npc,card.name])
		for attack: Dictionary in card.attacks:
			var remaining:=energy.duplicate()
			var cost:=CardData.normalize_attack_cost(attack.cost)
			var paid:=true
			for symbol: String in cost:
				if symbol=="C": continue
				remaining[symbol]=int(remaining.get(symbol,0))-1
				if remaining[symbol]<0: paid=false
			if paid and not energy.is_empty(): can_attack=true
	check(can_attack,"NPC has an evolution line with compatible basic Energy: "+npc)
