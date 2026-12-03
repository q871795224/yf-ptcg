extends "adventure_batch_check.gd"

const Route = preload("res://AdventureRoute.gd")

func run() -> void:
	if not OS.get_user_data_dir().contains("yf-ptcg-a-theme-test"): quit(1); return
	lobby=Lobby.new()
	root.add_child(lobby)
	lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var deck:=Starters.deck(5,5)
	var saved: Dictionary=lobby.packs.state.duplicate(true)
	saved.adventure={
		"starter":5,"step":10,"player_name":"续关测试","player_portrait":"red","coins":23,"sold":["1334"],
		"deck":deck,"counts":deck.duplicate(),"enemies":[[6,6],[7,7],[8,8],[9,9],[10,10]],"badges":["灰色徽章"],
		"gym_gift":"1161",
	}
	check(lobby.packs.commit(saved),"write isolated legacy chapter-one completion")
	lobby.adventure_room()
	await settle()
	await tap(find(lobby.page,"继续第 2 章"))
	var room_ui: Control=lobby.page.get_child(0)
	var run_data: Dictionary=lobby.packs.state.adventure
	check(run_data.chapter==2 and run_data.step==1 and Route.global_step(run_data)==10,"legacy chapter completion opens stop ten")
	check(run_data.deck==deck and run_data.counts==deck and run_data.coins==23,"chapter change preserves deck, inventory and coins")
	check(run_data.gym_gifts["1"]=="1161" and run_data.sold.is_empty(),"archive completed gift and refresh the new chapter shop")
	check_opponent_pools(room_ui,run_data)
	var free_save:=Store.read(Store.BATTLE)
	for step in range(1,Route.LAST_STEP+1):
		check(run_data.step==step,"resume enters assigned chapter stop")
		if not Route.is_battle(step):
			await tap(find(lobby.page,"前往"))
		else:
			check(lobby.deck_ready(room_ui.opponent_deck(step)),"opponent has legal 60-card launch deck at "+str(step))
			if not Route.is_road_trainer(2,step):
				check(room_ui.opponent_deck(step)==Route.chapter_opponent(2,step),"chapter two keeps rival and gym decks")
			await tap(find(lobby.page,"开始战斗"))
			var live= lobby.board.game
			check(live.restored and live.gsm.count_player_total_cards(1)==60,"actual match constructs NPC deck at "+str(step))
			var seed_value: int=live.battle_seed
			if step==1:
				lobby.leave()
				await tap(find(lobby.page,"继续挑战"))
				live=lobby.board.game
				check(live.battle_seed==seed_value,"chapter-two match resumes the same seed")
			live.gsm.game_state.winner_index=0
			live.gsm.game_state.phase=GameState.GamePhase.GAME_OVER
			live.checkpoint()
			lobby.leave()
			await tap(find(lobby.page,"领取金币 × 10"))
			await tap(find(lobby.page,"解锁"))
		room_ui=lobby.page.get_child(0)
		run_data=lobby.packs.state.adventure
	check(run_data.step==10 and run_data.badges==["灰色徽章","蓝色徽章"],"second badge appends exactly once")
	check(not run_data.get("reward_due",false),"first-win starter pack is exclusive to chapter one")
	var badges:=["灰色徽章","蓝色徽章"]
	for chapter: int in range(3,Route.CHAPTERS.size()+1):
		var previous_counts: Dictionary=run_data.counts.duplicate()
		await tap(find(lobby.page,"继续第 %d 章"%chapter))
		run_data=lobby.packs.state.adventure
		check(run_data.chapter==chapter and run_data.step==1 and Route.global_step(run_data)==(chapter-1)*9+1,"chapter change opens the next global stop")
		check(run_data.deck==deck and run_data.counts==previous_counts,"chapter change keeps deck and collection")
		for step in range(1,Route.LAST_STEP+1):
			room_ui=lobby.page.get_child(0)
			check(room_ui.run.step==step,"chapter advances to stop "+str(step))
			if not Route.is_battle(step):
				var expected: Array=Route.CHAPTERS[chapter-1].shop_goods[step]
				check(room_ui.featured()==expected,"chapter shop uses its own lineup")
				await tap(find(lobby.page,"前往"))
				continue
			var opponent: Dictionary=room_ui.opponent_deck(step)
			check(lobby.deck_ready(opponent),"chapter has legal deck at "+str(step))
			if Route.is_road_trainer(chapter,step):
				check(Route.gx_decks.any(func(entry: Dictionary): return entry.cards==opponent),"later road trainer uses a GX pool deck")
			else:
				check(opponent==Route.chapter_opponent(chapter,step),"later rival and gym use the existing deck")
			await tap(find(lobby.page,"开始战斗"))
			var live=lobby.board.game
			check(live.opponent_deck==lobby.counts_by_uid(opponent),"real opening uses assigned deck")
			live.gsm.game_state.winner_index=0
			live.gsm.game_state.phase=GameState.GamePhase.GAME_OVER
			live.checkpoint()
			lobby.leave()
			await tap(find(lobby.page,"领取金币 × 10"))
			await tap(find(lobby.page,"解锁"))
		run_data=lobby.packs.state.adventure
		badges.append(["橙色徽章","彩虹徽章","粉红徽章","金色徽章","深红徽章","绿色徽章"][chapter-3])
		check(run_data.step==10 and run_data.badges==badges,"each badge appends exactly once")
		check(Store.read(Packs.PATH).adventure.badges==badges,"badge list survives save reload")
	await champion_fight(badges)
	check(Store.read(Adventure.BATTLE).is_empty() and Store.read(Store.BATTLE)==free_save,"adventure clears only its own resolved match")
	lobby.queue_free()
	await settle()
	if not failed: print("ADVENTURE_ROUTE_PASS chapters=8 champion=1 checks=",checks)
	quit(1 if failed else 0)

func check_opponent_pools(room_ui: Control,run_data: Dictionary) -> void:
	check(Route.gx_decks.size()==93,"all 93 GX decks are available")
	for entry: Dictionary in Route.gx_decks:
		check(lobby.deck_ready(entry.cards),"GX deck is legal: "+str(entry.id))
	room_ui.run=run_data.duplicate(true)
	room_ui.run.chapter=1
	room_ui.run.step=2
	for step in [2,3,5,6]:
		var front:int=room_ui.enemy_pair(step)[0]
		check(room_ui.opponent_deck(step)==Starters.deck(front,Starters.PARTNERS[front]),"chapter one uses a complete starter deck")
	room_ui.run.battle_seed=345
	room_ui.run.battle_opponent=Starters.deck(5,4)
	check(room_ui.opponent_deck(2)==room_ui.run.battle_opponent,"an in-progress legacy opponent is preserved")
	room_ui.run=run_data
	var first_mix:=0
	var second_mix:=0
	for seed_value in 100:
		var gx_count:=0
		for step in Route.ROAD_STEPS:
			if Route.uses_gx_opponent(2,step,seed_value): gx_count+=1
		check(gx_count in [1,2],"chapter two always has a mixture of starter and GX decks")
		first_mix+=int(gx_count==1)
		second_mix+=int(gx_count==2)
	check(first_mix>0 and second_mix>0,"both chapter two allocations exist")
	check(not Route.uses_gx_opponent(2,6,0),"the chapter two apprentice never enters the GX draw")

func champion_fight(badges: Array) -> void:
	check(lobby.deck_ready(Route.CHAMPION_DECK),"Champion has a legal deck")
	check(not Route.has_all_badges({"badges":badges.slice(0,7)}),"seven badges cannot open the Champion battle")
	var archived:=badges.duplicate()
	archived[0]="岩峰徽章"
	check(Route.has_all_badges({"badges":archived}),"legacy first badge counts towards the Champion")
	await tap(find(lobby.page,"挑战联盟冠军"))
	var before: Dictionary=lobby.packs.state.adventure.duplicate(true)
	check(Route.at_champion(before) and Route.global_step(before)==73,"eighth badge leads directly to the final stop")
	await tap(find(lobby.page,"开始战斗"))
	var live=lobby.board.game
	check(lobby.board.battle_names[1]==Route.CHAMPION_NAME and live.opponent_deck==lobby.counts_by_uid(Route.CHAMPION_DECK),"normal match uses the Champion's name and deck")
	var original_seed: int=live.battle_seed
	lobby.leave()
	await tap(find(lobby.page,"继续挑战"))
	check(lobby.board.game.battle_seed==original_seed,"Champion match resumes the same seed")
	await end_route_battle(1)
	var run_data: Dictionary=lobby.packs.state.adventure
	var penalty:=floori(int(before.coins)*.2)
	check(Route.at_champion(run_data) and run_data.badges==badges and run_data.coins==before.coins-penalty,"losing the final battle preserves badges and deducts 20%")
	check(run_data.lives==2 and run_data.loss_offers.size()==2,"Champion loss grants two independent choices and leaves two lives")
	await tap(find(lobby.page,"解锁"))
	await tap(find(lobby.page,"解锁"))
	var after_loss: Dictionary=lobby.packs.state.adventure.duplicate(true)
	await tap(find(lobby.page,"开始战斗"))
	await end_route_battle(0)
	run_data=lobby.packs.state.adventure
	check(Route.is_complete(run_data) and run_data.coins==after_loss.coins+20,"Champion win saves completion and victory payout")
	await tap(find(lobby.page,"领取金币 × 10"))
	await tap(find(lobby.page,"解锁"))
	run_data=lobby.packs.state.adventure
	check(run_data.coins==after_loss.coins+30 and not run_data.has("reward_offers"),"final reward is claimable once")
	var saved:=Store.read(Packs.PATH)
	check(saved.adventure==run_data,"Champion completion persists on disk")
	lobby.home()
	await tap(find(lobby.page,"训练家冒险"))
	await tap(find(lobby.page,"继续冒险"))
	run_data=lobby.packs.state.adventure
	check(Route.is_complete(run_data) and run_data.badges==badges and run_data.coins==after_loss.coins+30,"reopening completion preserves all badges and wallet")
	var buttons: Array=lobby.page.find_children("*","Button",true,false)
	check(not buttons.any(func(b: Button): return b.is_visible_in_tree() and b.text in ["开始战斗","挑战联盟冠军"]),"completed route has no repeat payout action")
