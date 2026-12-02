extends "adventure_batch_check.gd"

const Route=preload("res://AdventureRoute.gd")

func run() -> void:
	if not OS.get_user_data_dir().contains("yf-ptcg-a-theme-test"): quit(1); return
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	create_timer(70).timeout.connect(func(): push_error("ADVENTURE_PLAYTEST_TIMEOUT"); quit(1))
	lobby=Lobby.new()
	root.add_child(lobby)
	lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var deck:=Starters.deck(0,Starters.PARTNERS[0])
	var fixture: Dictionary={"counts":{"964":1},"pending":{},"coins":80}
	fixture.adventure={"starter":0,"step":1,"coins":100,"sold":[],"player_name":"阿星","player_portrait":"leaf",
		"deck":deck,"counts":deck.duplicate(),"enemies":[[1,2],[2,3],[3,4],[4,5],[5,6]],"first_blue_won":false}
	check(Store.write(Packs.PATH,fixture),"store baseline without new save keys")
	lobby.packs=Packs.new(lobby.catalog)
	lobby.adventure_room()
	await settle()
	await tap(find(lobby.page,"开始战斗"))
	var terminal:=finish_match(0,1,6,"deck_out")
	check(terminal.prizes==[1,6] and terminal.reason=="deck_out","terminal checkpoint retains actual prize counts and special ending")
	lobby.board.render_board()
	check(lobby.board.modal.find_children("*","Label",true,false).all(func(item: Label): return item.text=="胜利"),"victory screen contains only the outcome and its actions")
	await snap("adventure-victory")
	await tap(find(lobby.board.modal,"领取奖励"))
	await settle()
	check(lobby.packs.adventure_packs()==5 and lobby.packs.state.adventure.coins==108,"first Blue win pays five fixed packs plus eight coins")
	check(Store.write(Adventure.BATTLE,terminal),"retry cleanup after a saved reward transaction")
	reload_route()
	await settle()
	check(lobby.packs.adventure_packs()==5 and lobby.packs.state.adventure.coins==108,"stale terminal save cannot pay again")
	await tap(find(lobby.page,"解锁"))
	check(lobby.page.get_child(0).rewards_pending(),"unlocking cards does not skip claiming coins")
	reload_route()
	await settle()
	await tap(find(lobby.page,"领取金币 × 10"))
	check(lobby.packs.state.adventure.coins==118 and lobby.packs.state.adventure.coin_due==0,"card-first claim preserves exactly one coin claim on restart")
	await tap(find(lobby.page,"开始战斗"))
	finish_match(0,2,5,"拿完奖赏卡")
	lobby.leave()
	await settle()
	check(lobby.packs.adventure_packs()==8,"trainer win pays prize difference three")
	await tap(find(lobby.page,"领取金币 × 10"))
	await tap(find(lobby.page,"解锁"))
	await tap(find(lobby.page,"开始战斗"))
	var before: Dictionary=lobby.packs.state.adventure.duplicate(true)
	finish_match(1,2,0,"拿完奖赏卡")
	lobby.leave()
	await settle()
	check(lobby.packs.state.adventure.step==4 and lobby.packs.state.adventure.lives==2,"trainer defeat advances to the shop and consumes one life")
	check(lobby.packs.adventure_packs()==13 and lobby.packs.state.adventure.coins==before.coins-floori(before.coins*.2),"defeat grants five packs and deducts one fifth of current coins")
	await tap(find(lobby.page,"解锁"))
	reload_route()
	await settle()
	check(lobby.packs.state.adventure.loss_offers.size()==1,"second independent compensation choice survives reload")
	await tap(find(lobby.page,"解锁"))
	check(lobby.packs.state.adventure.loss_offers.is_empty(),"two selections clear the compensation")

	# Exercise the actual deck in a restored terminal checkpoint, independently of current gym configuration.
	var advance: Dictionary=lobby.packs.state.duplicate(true)
	advance.adventure.step=9
	advance.adventure.lives=3
	check(lobby.packs.commit(advance),"enter first gym with a fresh three-life fixture")
	lobby.adventure_room()
	await settle()
	await tap(find(lobby.page,"开始战斗"))
	terminal=finish_match(1,4,0,"拿完奖赏卡")
	var played:=Starters.ROARK_DECK
	terminal.opponent=lobby.counts_by_uid(played)
	check(lobby.board.game.opponent_deck!=terminal.opponent and Store.write(Adventure.BATTLE,terminal),"use a distinct, valid historical opponent in the snapshot")
	lobby.leave()
	await settle()
	check(lobby.packs.state.adventure.step==10 and lobby.packs.state.adventure.missed_gyms["1"]==played,"gym defeat stores the actual sixty cards")
	await tap(find(lobby.page,"解锁"))
	await tap(find(lobby.page,"解锁"))
	await tap(find(lobby.page,"继续第 2 章"))
	check(lobby.packs.state.adventure.chapter==2 and not Route.has_badge(lobby.packs.state.adventure,1),"missing badge permits chapter advance")
	advance=lobby.packs.state.duplicate(true)
	advance.adventure.chapter=8
	advance.adventure.step=10
	advance.adventure.badges=[]
	for i in range(1,8): advance.adventure.badges.append(Route.CHAPTERS[i].badge)
	check(lobby.packs.commit(advance),"seed the late route with the recorded missed gym")
	lobby.adventure_room()
	await settle()
	var room: Control=lobby.page.get_child(0)
	room.begin_champion()
	check(not Route.at_champion(lobby.packs.state.adventure),"seven badges cannot start Champion")
	await tap(find(lobby.page,"补打尼比道馆"))
	await tap(find(lobby.page,"开始战斗"))
	check(lobby.board.game.opponent_deck==terminal.opponent,"makeup uses the saved snapshot deck")
	finish_match(1,6,0,"拿完奖赏卡")
	lobby.leave()
	await settle()
	check(lobby.packs.state.adventure.lives==1 and lobby.packs.state.adventure.makeup==1,"failed makeup stays on the same gym with one life")
	await tap(find(lobby.page,"解锁"))
	await tap(find(lobby.page,"解锁"))
	await tap(find(lobby.page,"开始战斗"))
	check(lobby.board.game.opponent_deck==terminal.opponent,"makeup retry uses the same historical deck")
	var packs_before: int=lobby.packs.adventure_packs()
	finish_match(0,5,4,"对手无宝可梦")
	lobby.leave()
	await settle()
	check(lobby.packs.adventure_packs()==packs_before+12,"no opposing Pokémon treats five remaining player prizes as zero")
	await tap(find(lobby.page,"解锁"))
	await tap(find(lobby.page,"领取金币 × 10"))
	await tap(find(lobby.page,"选择馆主赠卡"))
	check(card_tile(lobby.overlay,Starters.ROARK_LEAD)!=null,"makeup gift comes from actual matched deck")
	await tap(find(lobby.overlay,"返回"))
	await tap(find(lobby.page,"挑战联盟冠军"))
	await tap(find(lobby.page,"开始战斗"))
	before=lobby.packs.state.adventure.duplicate(true)
	terminal=finish_match(1,6,0,"deck_out")
	lobby.leave()
	await settle()
	check(lobby.packs.state.adventure.lives==0 and lobby.packs.state.adventure.loss_offers.is_empty(),"third defeat ends the run with no card compensation")
	check(lobby.packs.adventure_packs()==before.packs and lobby.packs.state.adventure.coins==before.coins-floori(before.coins*.2),"third defeat charges coins without granting packs")
	check(Store.write(Adventure.BATTLE,terminal),"stale third defeat checkpoint")
	reload_route()
	await settle()
	check(lobby.packs.state.adventure.coins==before.coins-floori(before.coins*.2) and Route.has_all_badges(lobby.packs.state.adventure),"terminal reload preserves all badges and applies no second penalty")
	check(find(lobby.page,"重新开始冒险")!=null,"terminal screen offers a new run")
	check(lobby.packs.state.counts==fixture.counts and lobby.packs.state.coins==80,"personal collection never changes")
	check(Adventure.victory_packs({"prizes":[6,4]},5)==1,"negative difference still awards one")
	check(Adventure.victory_packs({"prizes":[2,5]},5)==15,"Champion and later Blue wins use multiplier five")
	check(Adventure.victory_packs({"prizes":[6,4],"reason":"对手无宝可梦可派出"},3)==12,"replacement-time absence uses the special victory rule")
	await delayed_blue_win(fixture)
	legacy_pending(fixture)
	if not failed: print("ADVENTURE_PLAYTEST_PASS checks=",checks)
	lobby.queue_free()
	await settle()
	quit(1 if failed else 0)

func finish_match(winner: int,own: int,enemy: int,reason: String) -> Dictionary:
	var match_game: Match=lobby.board.game
	var state: GameState=match_game.gsm.game_state
	for side in 2:
		var player: PlayerState=state.players[side]
		var target:=own if side==0 else enemy
		var cards: Array[CardInstance]=[]
		for i in target: cards.append(player.deck.pop_front())
		player.set_prizes(cards)
	state.winner_index=winner
	state.win_reason=reason
	state.phase=GameState.GamePhase.GAME_OVER
	match_game.checkpoint()
	return Store.read(Adventure.BATTLE)

func reload_route() -> void:
	lobby.packs=Packs.new(lobby.catalog)
	lobby.adventure_room()

func delayed_blue_win(fixture: Dictionary) -> void:
	check(Store.write(Packs.PATH,fixture),"start a separate run for a first Blue loss")
	reload_route()
	await settle()
	await tap(find(lobby.page,"开始战斗"))
	finish_match(1,4,0,"拿完奖赏卡")
	lobby.leave()
	await settle()
	check(lobby.packs.state.adventure.step==2 and not lobby.packs.state.adventure.first_blue_won,"first Blue loss skips the fight and preserves first victory eligibility")
	await tap(find(lobby.page,"解锁"))
	await tap(find(lobby.page,"解锁"))
	var later: Dictionary=lobby.packs.state.duplicate(true)
	later.adventure.step=7
	check(lobby.packs.commit(later),"jump to Blue's next configured stop")
	lobby.adventure_room()
	await settle()
	await tap(find(lobby.page,"开始战斗"))
	finish_match(0,1,6,"deck_out")
	lobby.leave()
	await settle()
	check(lobby.packs.adventure_packs()==10 and lobby.packs.state.adventure.first_blue_won,"first Blue victory pays five even when earlier Blue fight was skipped")

func legacy_pending(fixture: Dictionary) -> void:
	var legacy:=fixture.duplicate(true)
	legacy.adventure.step=2
	legacy.adventure.reward_due=true
	legacy.adventure.reward_offers=[{"title":"旧奖励","cards":{"964":1},"bonus":{"1":4}}]
	check(Store.write(Packs.PATH,legacy),"write old unopened and unclaimed reward")
	var migrated:=Packs.new(lobby.catalog)
	check(migrated.adventure_packs()==1 and migrated.state.adventure.reward_offers==legacy.adventure.reward_offers,"legacy unopened pack and exact offer are preserved")
	check(int(migrated.state.adventure.coin_due)==1 and Packs.new(lobby.catalog).state==migrated.state,"legacy reward migrations run once")
	migrated.rng.seed=194
	check(migrated.open(0,5,1,true),"open migrated pack")
	var pulls: Array=migrated.pending(true).pulls
	var final: Dictionary=lobby.by_id[pulls.back().id]
	check(pulls.size()==5 and (final.reverse or final.rarity in ["RR","S","SR","SSR","UR"]),"fixed fifth slot is reverse or high rarity")
	check(migrated.adventure_packs()==0 and migrated.view_card(2,true),"pack consumption and reveal index persist")
	var restored:=Packs.new(lobby.catalog)
	check(restored.pending(true).pulls==pulls and restored.pending(true).cursor==2 and restored.counts(true)==migrated.counts(true),"resume the same pack without paying or granting cards again")
