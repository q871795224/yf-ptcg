extends "pack_open_check.gd"

const Adventure=preload("res://AdventureRoom.gd")
const Starters=preload("res://AdventureStarters.gd")

func batch() -> void:
	await tap(find(room,"赫"))
	await ready_for("inspect")
	await tap(find(room,"5 张装"))
	await tap(find(room,"一次 1 包"))
	await tap_at(room.wrapper.get_global_rect().get_center())
	await ready_for("cut")
	check(room.wrapper.stack_size==10,"ten pouches share a cut")
	await swipe_seal()
	var pending: Dictionary=lobby.packs.pending().duplicate(true)
	check(pending.pulls.size()==250 and pending.pack_size==25 and pending.quantity==10,"250 pulls from one gesture")
	var gaps: Dictionary={"RR":0,"S":0,"SR":0,"SSR":0,"UR":0}
	var tally: Dictionary={}
	for i in 10:
		var grades: Array=[]
		var foils:=0
		for pull: Dictionary in pending.pulls.slice(i*25,i*25+25):
			var card: Dictionary=lobby.by_id[pull.id]
			grades.append(card.rarity)
			foils+=int(lobby.packs.is_foil(card))
			tally[pull.id]=int(tally.get(pull.id,0))+1
			check(tally[pull.id]==pull.copies,"NEW and cumulative copy snapshot")
		check(foils>=5,"each 25-card pack has its five foils")
		for grade: String in gaps:
			gaps[grade]=0 if grade in grades else gaps[grade]+1
	check(gaps==lobby.packs.state.misses and tally==lobby.packs.counts(),"batch counters and collection committed once")
	room.view_card(126)
	lobby.queue_free()
	await settle()
	await enter()
	check(room.cursor==126 and lobby.packs.pending().pulls==pending.pulls,"batch restores exact reveal")
	await tap(find(room,"开封结果"))
	await tap(find(room,"下页"))
	check(room.result_page==1,"results accessible beyond first nine")
	await tap(find(room,"继续"))
	check(lobby.packs.counts()==tally,"batch closed without duplicate grant")
	for size in [5,25]:
		for quantity in [1,10]:
			check(lobby.packs.open(2,size,quantity) and lobby.packs.pending().pulls.size()==size*quantity,"supported pack formats")
			lobby.packs.finish()

func adventure() -> void:
	lobby.home()
	var old_battle:=Store.read(Store.BATTLE)
	await tap(find(lobby.page,"训练家冒险"))
	var offers: Array=lobby.packs.state.adventure.offers.duplicate()
	lobby.home()
	await tap(find(lobby.page,"训练家冒险"))
	check(lobby.packs.state.adventure.offers==offers and offers.size()==3,"three stable choices")
	for i in 20:
		for j in 20: check(lobby.deck_ready(Starters.deck(i,j)),"legal 60-card half pairing")
	await tap(find(lobby.page,"查看牌组"))
	await tap(find(lobby.overlay,"选择这副"))
	var route: Dictionary=lobby.packs.state.adventure
	check(route.step==1 and lobby.deck_ready(route.deck),"starter ready for rival")
	await tap(find(lobby.page,"调整冒险牌组"))
	await tap(find(lobby.overlay,"保存"))
	for step in range(1,4):
		await tap(find(lobby.page,"开始挑战"))
		var seed_value: int=lobby.board.game.battle_seed
		check(lobby.board.game.save_path==Adventure.BATTLE and lobby.board.game.restored,"battle launched with adventure decks")
		lobby.leave()
		await tap(find(lobby.page,"继续挑战"))
		check(lobby.board.game.battle_seed==seed_value,"fresh lobby resumes same battle")
		# Exercise the terminal checkpoint boundary separately from engine battle simulations.
		lobby.board.game.gsm.game_state.winner_index=0
		lobby.board.game.gsm.game_state.phase=GameState.GamePhase.GAME_OVER
		lobby.board.game.checkpoint()
		lobby.leave()
		check(lobby.packs.state.adventure.step==step+1,"one victory advances exactly one stop")
		if step==1:
			await tap(find(lobby.page,"领取首胜补充包"))
			room=lobby.page.get_child(0)
			await tap(find(room,"泽"))
			await ready_for("inspect")
			await tap_at(room.wrapper.get_global_rect().get_center())
			await ready_for("cut")
			await swipe_seal()
			check(not lobby.packs.state.adventure.reward_due and lobby.packs.pending().pulls.size()==5,"one real reward pack")
			await tap(find(room,"开封结果"))
			await tap(find(room,"继续"))
		else: await tap(find(lobby.page,"领取 3 枚代币"))
	var coins: int=lobby.packs.state.adventure.coins
	var copies:=int(lobby.packs.counts().get("1334",0))
	await tap(find(lobby.page,"巢穴球"))
	check(lobby.packs.state.adventure.coins==coins-2 and lobby.packs.counts()["1334"]==copies+1,"shop charges and grants together")
	lobby.home()
	await tap(find(lobby.page,"训练家冒险"))
	check(find(lobby.page,"巢穴球").disabled and old_battle==Store.read(Store.BATTLE),"shop saved independently from free battle")

func run() -> void:
	if not OS.get_user_data_dir().contains("yf-ptcg-a-theme-test"): quit(1); return
	create_timer(75).timeout.connect(func(): push_error("ADVENTURE_BATCH_TIMEOUT"); quit(1))
	DirAccess.remove_absolute(Packs.PATH)
	DirAccess.remove_absolute(Adventure.BATTLE)
	await enter()
	await batch()
	await adventure()
	if not failed: print("ADVENTURE_BATCH_PASS checks=",checks)
	quit(1 if failed else 0)
