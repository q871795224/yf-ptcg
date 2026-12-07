extends "pack_open_check.gd"

const Adventure=preload("res://AdventureRoom.gd")
const Starters=preload("res://AdventureStarters.gd")
const CardGrid=preload("res://CollectionGrid.gd")
const Face=preload("res://LayeredFace.gd")
var purchased_featured: String=""

func claim_bundle() -> void:
	var route: Dictionary=lobby.packs.state.adventure
	await snap("reward-choices")
	check(route.reward_offers.size()==3,"victory offers three buildable bundles")
	var categories: Dictionary={}
	for offer: Dictionary in route.reward_offers:
		categories[offer.category]=true
		var names: Dictionary={}
		for id: String in offer.cards:
			var card: Dictionary=lobby.by_id[id]
			check(card.playable and not lobby.packs.is_unlocked(card,true),"offer grants a new playable launch rule")
			check(offer.cards[id]==1 and card.sub!="基本能量","one copy per unlock and no basic energy slot")
			names[card.name]=true
		check(names.size()==4,"each bundle supplies four distinct names")
	check(categories.size()==3,"only one offer per category")
	var before: Dictionary=route.counts.duplicate()
	var personal: Dictionary=lobby.packs.counts().duplicate()
	var chosen: Dictionary=route.reward_offers[0].cards.duplicate()
	var id: String=chosen.keys()[0]
	check(not route.reward_offers[0].has("bonus"),"no basic energy bonus")
	await tap(card_tile(lobby.page,id))
	var inspect: Control=lobby.overlay.get_node("CardInspect")
	check(inspect.record.uid==lobby.by_id[id].uid and inspect.find_children("*","Panel",true,false).is_empty(),"reward opens only the floating card above the reward choices")
	await snap("reward-floating-card")
	await tap(find(lobby.overlay,"×"))
	await tap(find(lobby.page,"解锁"))
	var room: Control=lobby.page.get_child(0)
	room.take_bundle(0)
	for key: String in chosen: before[key]=int(before.get(key,0))+int(chosen[key])
	check(lobby.packs.state.adventure.counts==before and lobby.packs.counts()==personal and not lobby.packs.state.adventure.has("reward_offers"),"bundle grants once to this run and cannot be double-claimed")
	check(room.rewards_pending() and find(lobby.page,"开包").disabled,"unclaimed coins gate progress after the card reward")
	await tap(find(lobby.page,"领取金币"))
	check(not room.rewards_pending(),"collecting the coins completes the reward")

func batch() -> void:
	var slider: HSlider=room.stage.get_node("PackFormat")
	await tap_at(slider.get_global_rect().end-Vector2(5,20))
	check(room.pack_size==25,"select large packs before inspection")
	await tap(find(room,"10 包"))
	await tap(find(room,"赫"))
	await ready_for("inspect")
	check(room.wrapper.pouch.get_child_count()==20,"ten printed fronts and backs rotate during inspection")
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
			tally[pull.id]=int(tally.get(pull.id,0))+int(not pull.has("converted_coins"))
			check(tally[pull.id]==pull.copies,"NEW and capped copy snapshot")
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
	for tile: Node in room.stage.get_children():
		if str(tile.name).begins_with("Print"):
			check(lobby.by_id[str(tile.name).trim_prefix("Print")].rarity in ["RR","S","SR","SSR","UR"],"first page contains only the five higher grades")
	await tap(find(room,"下页"))
	check(room.result_page==1,"results accessible beyond first nine")
	await tap(find(room,"继续"))
	check(lobby.packs.counts()==tally,"batch closed without duplicate grant")
	for size in [5,25]:
		for quantity in [1,5,10]:
			check(lobby.packs.open(2,size,quantity) and lobby.packs.pending().pulls.size()==size*quantity,"supported pack formats")
			lobby.packs.finish()

func adventure_pack_batches() -> void:
	var next: Dictionary=lobby.packs.state.duplicate(true)
	var deck:=Starters.deck(0,Starters.PARTNERS[0])
	next.adventure={"starter":0,"step":1,"player_name":"阿星","deck":deck,"counts":deck.duplicate(),"enemies":[[1,2]],"coins":0,"sold":[],"packs":15}
	check(lobby.packs.commit(next),"start a run with 15 gift packs")
	var personal: Dictionary=lobby.packs.counts().duplicate()
	var misses: Dictionary=lobby.packs.state.misses.duplicate()
	lobby.adventure_room()
	await settle()
	await tap(find(lobby.page,"开包"))
	room=lobby.page.get_child(0)
	await snap("adventure-pack-quantities")
	for count in [5,10]:
		await tap(find(room,"%d 包"%count))
		await tap(find(room,"泽"))
		await ready_for("inspect")
		check(room.wrapper.stack_size==count,"inspection displays the selected pack stack")
		await tap_at(room.wrapper.get_global_rect().get_center())
		await ready_for("cut")
		await swipe_seal()
		var pending: Dictionary=lobby.packs.pending(true).duplicate(true)
		check(pending.quantity==count and pending.pulls.size()==5*count,"one cut opens the entire reward batch")
		check(lobby.packs.adventure_packs()==(10 if count==5 else 0),"the batch deducts exactly the chosen pack count")
		for index in range(4,pending.pulls.size(),5):
			var card: Dictionary=lobby.by_id[pending.pulls[index].id]
			check(card.reverse or card.rarity=="RR" or card.rarity in Packs.SPECIAL,"each individual pack preserves its foil slot")
		if count==5:
			lobby.adventure_room()
			await settle()
			await tap(find(lobby.page,"开包"))
			room=lobby.page.get_child(0)
			check(room.quantity==5 and pending.pulls==lobby.packs.pending(true).pulls,"a partial batch restores the same pulls")
		check(lobby.packs.finish(true),"commit the batch as revealed")
		room.shop()
		await settle()
	check(lobby.packs.counts()==personal and lobby.packs.state.misses==misses,"adventure batches preserve personal collection and guarantee progress")

func adventure() -> void:
	lobby.home()
	var old_battle:=Store.read(Store.BATTLE)
	var personal: Dictionary=lobby.packs.state.duplicate(true)
	personal.counts["964"]=4
	check(lobby.packs.commit(personal) and lobby.packs.open(1),"personal pack queued before entering adventure")
	personal=lobby.packs.state.duplicate(true)
	await tap(find(lobby.page,"训练家冒险"))
	await tap(find(lobby.page,"‹ 返回"))
	check(lobby.scene_name=="home","can leave adventure before naming")
	await tap(find(lobby.page,"训练家冒险"))
	var name_field: LineEdit=lobby.page.find_children("*","LineEdit",true,false)[0]
	var red: Button=lobby.page.find_child("Portrait_red",true,false)
	var leaf: Button=lobby.page.find_child("Portrait_leaf",true,false)
	var red_sprite: TextureRect=red.get_parent().get_child(red.get_index()-1)
	var leaf_sprite: TextureRect=leaf.get_parent().get_child(leaf.get_index()-1)
	await tap(leaf)
	check(red_sprite.material!=null and leaf_sprite.material==null,"only the selected portrait remains in color")
	name_field.text="阿星"
	await tap(red)
	check(name_field.text=="阿星","changing the portrait keeps the current name")
	await tap(leaf)
	name_field.text=""
	name_field.text_changed.emit("")
	await tap(find(lobby.page,"赤红"))
	check(name_field.text=="赤红" and not find(lobby.page,"领取起始牌组").disabled,"fixed name fills the field and enables continuing")
	check(red_sprite.material!=null and leaf_sprite.material==null,"changing the name keeps the selected portrait")
	await snap("trainer-selection")
	var initial:=name_field.text
	await tap(find(lobby.page,"随机取名"))
	check(name_field.text!=initial,"random suggestion changes")
	name_field.text=""
	name_field.text_changed.emit("")
	check(find(lobby.page,"领取起始牌组").disabled,"empty name disables continuing")
	await tap(find(lobby.page,"随机取名"))
	check(not find(lobby.page,"领取起始牌组").disabled,"a suggestion re-enables continuing after clearing the name")
	name_field.text="阿星"
	await tap(find(lobby.page,"领取起始牌组"))
	check(lobby.packs.state.adventure.player_portrait=="leaf","chosen trainer portrait is persisted")
	var offers: Array=lobby.packs.state.adventure.offers.duplicate()
	await tap(find(lobby.page,"‹ 返回"))
	check(lobby.page.find_children("*","LineEdit",true,false)[0].text=="阿星","return to entered name before picking starter")
	await tap(find(lobby.page,"领取起始牌组"))
	lobby.home()
	await tap(find(lobby.page,"训练家冒险"))
	check(lobby.packs.state.adventure.offers==offers and offers.size()==3,"three stable choices")
	for offer: int in offers:
		check_print(lobby.page,lobby.by_id[Starters.LEADS[offer]])
	for i in 20:
		for j in 20: check(lobby.deck_ready(Starters.deck(i,j)),"legal 60-card half pairing")
	await tap(find(lobby.page,"查看牌组"))
	await tap(find(lobby.overlay,"选择这副"))
	var route: Dictionary=lobby.packs.state.adventure
	check(route.step==1 and lobby.deck_ready(route.deck),"starter ready for rival")
	check(route.counts==route.deck and lobby.packs.counts()==personal.counts,"starter belongs only to this run")
	await tap(find(lobby.page,"调整冒险牌组"))
	await tap(find(lobby.overlay,"添加卡牌"))
	for c: Dictionary in lobby.matches_list:
		check(route.counts.has(c.id) or c.sub=="基本能量","picker includes all basic energy and unlocked printings")
	check(lobby.available_copies(lobby.by_id["964"])==0,"personal gold Ultra Ball cannot enter the route")
	var energy_id: String=route.deck.keys().filter(func(id): return lobby.by_id[id].sub=="基本能量")[0]
	check(lobby.available_copies(lobby.by_id[energy_id])==60,"route basic energy is freely available")
	await tap(find(lobby.page,"查看牌组"))
	lobby.working[energy_id]-=1
	lobby.working["964"]=1
	await tap(find(lobby.overlay,"保存"))
	check(not lobby.packs.state.adventure.deck.has("964"),"save rejects a personal-only card")
	await tap(find(lobby.overlay,"返回牌组"))
	lobby.working=route.deck.duplicate()
	await tap(find(lobby.overlay,"保存"))
	for step in range(1,4):
		await tap(find(lobby.page,"继续挑战" if lobby.packs.state.adventure.has("battle_seed") else "开始战斗"))
		var seed_value: int=lobby.board.game.battle_seed
		check(lobby.board.battle_names[0]=="阿星","saved player name reaches battle")
		check(lobby.board.battle_portraits[0]=="leaf","selected portrait reaches prebattle VS")
		if step==1: check(lobby.board.battle_names[1]=="青绿","rival name in battle")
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
		await claim_bundle()
		if step==1:
			check(find(lobby.page,"开始战斗")!=null,"unopened packs never hide the normal battle entry")
			var stage_info: Array= lobby.page.find_children("*","Label",true,false)
			check(stage_info.any(func(label: Label): return label.text=="第 2 关"),"the first reward shows the next stop")
			await tap(find(lobby.page,"开包"))
			room=lobby.page.get_child(0)
			await tap(find(room,"泽"))
			await ready_for("inspect")
			await tap_at(room.wrapper.get_global_rect().get_center())
			await ready_for("cut")
			await swipe_seal()
			check(lobby.packs.adventure_packs()==4 and lobby.packs.pending(true).pulls.size()==5,"one real reward pack")
			var expected: Dictionary=lobby.packs.state.adventure.counts.duplicate()
			for pull: Dictionary in lobby.packs.pending(true).pulls:
				expected[pull.id]-=int(int(pull.get("converted_coins",0))==0)
			var reward: Dictionary=lobby.packs.pending(true).duplicate(true)
			for pull: Dictionary in reward.pulls:
				expected[pull.id]=int(expected.get(pull.id,0))+int(int(pull.get("converted_coins",0))==0)
				check(expected[pull.id]==pull.copies,"reward NEW and copy snapshots use only route inventory")
			check(lobby.packs.counts(true)==expected and lobby.packs.state.counts==personal.counts and lobby.packs.state.misses==personal.misses,"reward grants and guarantee counters stay apart")
			check(lobby.packs.pending()==personal.pending,"pending personal pack can coexist with a reward")
			lobby.home()
			await tap(find(lobby.page,"训练家冒险"))
			await tap(find(lobby.page,"继续冒险"))
			await tap(find(lobby.page,"开包"))
			room=lobby.page.get_child(0)
			check(lobby.packs.pending(true).pulls==reward.pulls,"same unfinished reveal after leaving")
			await tap(find(room,"‹ 返回冒险"))
			await tap(find(lobby.page,"开始战斗"))
			check(lobby.board.game.restored and lobby.packs.pending(true).pulls==reward.pulls,"pending reveal can coexist with a real new battle")
			lobby.leave()
			await tap(find(lobby.page,"开包"))
			room=lobby.page.get_child(0)
			await tap(find(room,"开封结果"))
			await tap(find(room,"返回冒险"))
			check(find(lobby.page,"继续挑战")!=null,"finishing a pack preserves the in-progress second battle")
			check(lobby.packs.counts(true)==expected and lobby.packs.pending()==personal.pending,"finishing reward cannot clear personal reveal")
	await shop_and_slots()
	var coins: int=lobby.packs.state.adventure.coins
	var available:=Adventure.GOODS.filter(func(id): return int(lobby.packs.counts(true).get(id,0))==0)
	if not available.is_empty():
		purchased_featured=available[0]
		await buy_print(purchased_featured)
		check(lobby.packs.state.adventure.coins==coins-2 and lobby.packs.counts(true)[purchased_featured]==1,"shop charges and grants together")
	lobby.home()
	await tap(find(lobby.page,"训练家冒险"))
	await tap(find(lobby.page,"继续冒险"))
	if not purchased_featured.is_empty(): await check_sold(purchased_featured)
	check(old_battle==Store.read(Store.BATTLE),"shop saved independently from free battle")

	await finish_chapter(old_battle)

func shop_and_slots() -> void:
	var before: Dictionary=lobby.packs.state.adventure.duplicate(true)
	var personal: Dictionary=lobby.packs.counts().duplicate()
	var energy: String=before.deck.keys().filter(func(id): return lobby.by_id[id].sub=="基本能量")[0]
	var room_ui: Control=lobby.page.get_child(0)
	var previous:=int(before.counts[energy])
	var alternate: String="1" if energy!="1" else "2"
	await tap(find(lobby.page,"能量"))
	check(not room_ui.on_shelf(lobby.by_id[alternate]),"basic energy is absent from the energy shelf")
	await tap(find(lobby.page,"调整冒险牌组"))
	await tap(find(lobby.overlay,"切换牌组"))
	await tap(find(lobby.overlay,"牌组 2"))
	check(lobby.packs.state.adventure.slot==2 and lobby.packs.state.adventure.deck==before.deck and lobby.packs.counts(true).get(alternate,0)==before.counts.get(alternate,0),"copy a playable deck without adding inventory")
	check(lobby.route_edit and find(lobby.overlay,"切换牌组")!=null,"switching keeps the deck editor open")
	# Slot 1 must still reserve the original maximum.
	lobby.working[energy]-=1
	lobby.working[alternate]=int(lobby.working.get(alternate,0))+1
	await tap(find(lobby.overlay,"保存"))
	room_ui=lobby.page.get_child(0)
	await tap(find(lobby.page,"能量"))
	room_ui.trade(lobby.by_id[energy])
	check(lobby.packs.state.adventure.coins==before.coins and lobby.packs.counts(true)[energy]==previous and lobby.packs.counts()==personal,"trading basic energy changes neither inventory nor coins")
	await tap(find(lobby.page,"调整冒险牌组"))
	await tap(find(lobby.overlay,"切换牌组"))
	await tap(find(lobby.overlay,"牌组 1"))
	await tap(find(lobby.overlay,"‹ 返回"))
	check(lobby.packs.state.adventure.deck==before.deck and lobby.packs.state.adventure.other_decks["2"][energy]==before.deck[energy]-1,"switch restores each independently edited list")
	await tap(find(lobby.page,"精选"))

func end_route_battle(winner: int) -> void:
	lobby.board.game.gsm.game_state.winner_index=winner
	lobby.board.game.gsm.game_state.phase=GameState.GamePhase.GAME_OVER
	lobby.board.game.checkpoint()
	lobby.leave()
	await settle()

func check_print(parent: Control,card: Dictionary) -> void:
	var matched:=false
	for child in parent.find_children("*","Control",true,false):
		if not child is Face: continue
		if child.card.get("uid")!=card.uid: continue
		matched=true
		if card.has("full_print"): check(child.art_plate.texture==load(card.full_print),"GX printing retains complete original composition")
		check(is_equal_approx(child.scale.x,child.scale.y),"GX card keeps uniform scale")
	check(matched,"expected GX visible")

func card_tile(parent: Control,id: String) -> Button:
	for scroll: ScrollContainer in parent.find_children("*","ScrollContainer",true,false):
		var grid=scroll.get_child(0)
		if not grid is CardGrid: continue
		for i in grid.records.size():
			if grid.records[i].id!=id: continue
			scroll.scroll_vertical=floori(i/3.0)*grid.ROW_HEIGHT
			grid.refresh()
			break
	for button: Button in parent.find_children("*","Button",true,false):
		if button.get_meta("card_id","")==id: return button
	check(false,"expected visible card "+id)
	return null

func buy_print(id: String) -> void:
	var shop: Control=lobby.page.get_child(0)
	var index: int=shop.shop_goods().find(lobby.by_id[id])
	if index>=0: shop.turn_shop_page(floori(index/9.0)-shop.shop_page)
	var target:=card_tile(lobby.page,id)
	await settle()
	await tap(target)
	await snap("shop-purchase-"+id)
	await tap(find(lobby.overlay,"购买 1 张"))

func check_sold(id: String) -> void:
	await tap(card_tile(lobby.page,id))
	check(find(lobby.overlay,"已售罄").disabled,"featured stock unavailable after purchase")
	await tap(find(lobby.overlay,"返回"))

func finish_chapter(free_battle: Dictionary) -> void:
	var first_three: Array=lobby.packs.state.adventure.enemies.duplicate(true)
	var old_deck: Dictionary=lobby.packs.state.adventure.deck.duplicate()
	var wallet: int=lobby.packs.state.adventure.coins
	var collection: Dictionary=lobby.packs.counts().duplicate()
	await tap(find(lobby.page,"前往第 5 关"))
	var route: Dictionary=lobby.packs.state.adventure
	check(route.step==5 and route.enemies.size()==5 and route.enemies.slice(0,3)==first_three,"extend the three saved opponents once")
	check(route.deck==old_deck and route.coins==wallet and lobby.packs.counts()==collection and (purchased_featured.is_empty() or purchased_featured in route.sold),"retain old deck, inventory, coins and shop purchase")
	var enemies: Array=route.enemies.duplicate(true)
	var lead_pair: Array=enemies[0]
	var first_enemy: Dictionary=Starters.deck(lead_pair[0],lead_pair[1])
	var rival_lead: String=Starters.LEADS[lead_pair[0]]
	for i in 20:
		var upgraded:=Starters.rival_rematch(i,Starters.PARTNERS[i])
		var base:=Starters.deck(i,Starters.PARTNERS[i])
		check(lobby.deck_ready(upgraded) and upgraded[Starters.LEADS[i]]>base[Starters.LEADS[i]],"all rival lineups reinforce the original GX legally")
	for step in [5,6,7]:
		await tap(find(lobby.page,"开始战斗"))
		var enemy: Dictionary=lobby.board.game.opponent_deck
		if step==7:
			check(enemy[lobby.by_id[rival_lead].uid]>first_enemy[rival_lead],"second rival fields more of the same GX")
		else:
			var pair: Array=enemies[step-2]
			check(enemy==lobby.counts_by_uid(Starters.deck(pair[0],Starters.PARTNERS[pair[0]])),"road trainer uses the complete preset for the persisted front group")
		await end_route_battle(0)
		await claim_bundle()
		check(lobby.packs.state.adventure.step==step+1,"advance after victory")
	check(lobby.deck_ready(Starters.GYM_DECK),"legal gym list")
	await tap(find(lobby.page,"高稀"))
	var shop: Control=lobby.page.get_child(0)
	var gold_ball: Dictionary=lobby.by_id["964"]
	var wallet_before: int=shop.run.coins
	var gold_before:=int(shop.run.counts.get("964",0))
	check(shop.price(gold_ball)==14 and shop.on_shelf(gold_ball) and wallet_before>=14,"summit sells affordable UR at fourteen gold")
	await buy_print("964")
	check(shop.run.coins==wallet_before-14 and shop.run.counts["964"]==gold_before+1,"gold printing enters the adventure pool at listed price")
	if shop.run.coins<14:
		shop.trade(gold_ball)
		check(shop.run.counts["964"]==gold_before+1,"insufficient balance cannot grant a card")
	await tap(find(lobby.page,"精选"))
	var shop_price: int=lobby.packs.state.adventure.coins
	var available:=Adventure.SUMMIT_GOODS.filter(func(id): return int(lobby.packs.counts(true).get(id,0))==0)
	var bought: String=available[0] if not available.is_empty() else ""
	var charged:int=0
	if not bought.is_empty():
		charged=shop.price(lobby.by_id[bought])
		await buy_print(bought)
	await tap(find(lobby.page,"调整冒险牌组"))
	await tap(find(lobby.overlay,"保存"))
	if not bought.is_empty(): await check_sold(bought)
	check(lobby.packs.state.adventure.coins==shop_price-charged and (bought.is_empty() or lobby.packs.counts(true)[bought]==1),"summit shop saves stock, coins and grants while editing")
	await tap(find(lobby.page,"前往尼比道馆"))
	await tap(find(lobby.page,"开始战斗"))
	var gym: Dictionary=lobby.board.game.opponent_deck.duplicate()
	check(lobby.board.battle_names[1]=="小刚","Brock named in battle log")
	check(gym==lobby.counts_by_uid(Starters.GYM_DECK) and gym.has(lobby.by_id[Starters.GYM_LEAD].uid),"gym matches the scout report")
	var seed_value: int=lobby.board.game.battle_seed
	lobby.leave()
	await tap(find(lobby.page,"继续挑战"))
	check(lobby.board.game.battle_seed==seed_value,"gym can resume in progress")
	var stale: Dictionary=Store.read(Adventure.BATTLE)
	stale.winner=0
	await end_route_battle(0)
	await claim_bundle()
	check_print(lobby.page,lobby.by_id[Starters.GYM_LEAD])
	var personal: Dictionary=lobby.packs.counts().duplicate()
	var prior:=int(lobby.packs.counts(true).get("477",0))
	var deck_before: Dictionary=lobby.packs.state.adventure.deck.duplicate()
	await tap(find(lobby.page,"选择馆主赠卡"))
	await tap(card_tile(lobby.overlay,"477"))
	await tap(find(lobby.overlay,"返回选择"))
	await tap(find(lobby.overlay,"返回"))
	lobby.home()
	await tap(find(lobby.page,"训练家冒险"))
	await tap(find(lobby.page,"继续冒险"))
	await tap(find(lobby.page,"选择馆主赠卡"))
	await tap(card_tile(lobby.overlay,"477"))
	await tap(find(lobby.overlay,"兑换" if prior>0 else "领取这张"))
	var chapter: Control=lobby.page.get_child(0)
	chapter.take_gift("477")
	check(lobby.packs.state.adventure.gym_gift=="477" and lobby.packs.counts(true)["477"]==maxi(1,prior) and lobby.packs.counts()==personal and lobby.packs.state.adventure.deck==deck_before,"selected printing is granted at most once and preserves the active deck")
	var completed: Dictionary=lobby.packs.state.adventure.duplicate(true)
	var gift_coins:=int(completed.get("gym_gift_coins",0))
	check(completed.step==10 and completed.badges==["灰色徽章"] and completed.coins==shop_price-charged+22+gift_coins,"first badge and wallet persist together")
	check(Store.write(Adventure.BATTLE,stale),"simulate stale terminal checkpoint after an interrupted cleanup")
	await tap(find(lobby.page,"返回首页"))
	lobby.queue_free()
	await settle()
	await enter()
	lobby.home()
	await tap(find(lobby.page,"训练家冒险"))
	check(lobby.packs.state.adventure==completed and lobby.packs.state.adventure.enemies==enemies,"relaunch preserves the first badge without repeating rewards")
	check(Store.read(Store.BATTLE)==free_battle,"chapter never changes free battle")
	var compatible: Dictionary=lobby.packs.state.duplicate(true)
	compatible.adventure.erase("gym_gift")
	compatible.adventure.erase("gym_leader")
	compatible.adventure.erase("gift_opponent")
	compatible.adventure.badges=["岩峰徽章"]
	check(lobby.packs.commit(compatible),"legacy completed chapter")
	lobby.adventure_room()
	var old_room: Control=lobby.page.get_child(0)
	check(old_room.gym_deck()==Starters.ROARK_DECK and not old_room.gym_deck().has(Starters.GYM_LEAD),"old badge offers the actual former leader lineup")
	old_room.take_gift(Starters.GYM_LEAD)
	check(not old_room.run.has("gym_gift"),"old gift rejects a card outside its actual deck")
	old_room.take_gift(Starters.ROARK_LEAD)
	check(old_room.run.gym_gift==Starters.ROARK_LEAD,"old champion can claim their own leader's gift")
	compatible.adventure=completed
	check(lobby.packs.commit(compatible),"restore completed Brock chapter")
	await restart_checks(completed,free_battle)

func restart_checks(completed: Dictionary,free_battle: Dictionary) -> void:
	# A pre-naming save may have both a full deck and an unfinished battle.
	var next: Dictionary=lobby.packs.state.duplicate(true)
	next.adventure.erase("player_name")
	next.adventure.erase("badges")
	next.adventure.step=7
	next.adventure.battle_seed=7676
	check(lobby.packs.commit(next),"legacy route fixture")
	var checkpoint:={"seed":7676,"deck":lobby.counts_by_uid(completed.deck),"actions":[]}
	check(Store.write(Adventure.BATTLE,checkpoint),"separate in-progress checkpoint")
	lobby.home()
	await tap(find(lobby.page,"训练家冒险"))
	await tap(find(lobby.page,"查看出战牌组"))
	var grid: ScrollContainer=lobby.overlay.find_children("*","ScrollContainer",true,false)[0]
	check(grid.get_child(0).get_child_count()>0,"actual saved deck can be inspected before continuing")
	await tap(find(lobby.overlay,"返回"))
	await tap(find(lobby.page,"继续冒险"))
	var field: LineEdit=lobby.page.find_children("*","LineEdit",true,false)[0]
	field.text="旧训练家"
	await tap(find(lobby.page,"继续冒险"))
	check(find(lobby.page,"继续挑战")!=null and lobby.packs.state.adventure.deck==completed.deck,"continuing legacy save retains its deck and battle")
	await tap(find(lobby.page,"‹ 返回"))
	var old: Dictionary=lobby.packs.state.duplicate(true)
	await tap(find(lobby.page,"重新开始冒险"))
	field=lobby.page.find_children("*","LineEdit",true,false)[0]
	field.text="新训练家"
	await tap(find(lobby.page,"领取起始牌组"))
	var room_ui: Control=lobby.page.get_child(0)
	var offers: Array=room_ui.run.offers.duplicate()
	check(offers.size()==3 and not room_ui.run.has("deck"),"restart requires one of three offered decks")
	await tap(find(lobby.page,"查看牌组"))
	await tap(find(lobby.overlay,"返回"))
	await tap(find(lobby.page,"‹ 返回"))
	check(lobby.page.find_children("*","LineEdit",true,false)[0].text=="新训练家","back from restart selection keeps the draft name")
	lobby.get_window().go_back_requested.emit()
	await settle()
	check(find(lobby.page,"重新开始冒险")!=null,"system back returns to the saved adventure summary")
	check(lobby.packs.state==old and Store.read(Adventure.BATTLE)==checkpoint,"abandoned restart preserves old adventure, collection and battle")
	await tap(find(lobby.page,"重新开始冒险"))
	field=lobby.page.find_children("*","LineEdit",true,false)[0]
	field.text="晴空"
	await tap(find(lobby.page,"领取起始牌组"))
	offers=room_ui.run.offers.duplicate()
	var index:=int(offers[0])
	var expected:=Starters.deck(index,Starters.PARTNERS[index])
	await tap(find(lobby.page,"查看牌组"))
	await tap(find(lobby.overlay,"选择这副"))
	var fresh: Dictionary=lobby.packs.state.adventure
	check(fresh.step==1 and fresh.starter==index and fresh.deck==expected and fresh.player_name=="晴空","new name and exact selected deck start at first rival")
	check(fresh.coins==0 and fresh.sold.is_empty() and not fresh.has("battle_seed") and not fresh.has("badges") and not FileAccess.file_exists(Adventure.BATTLE),"old route and unfinished battle removed after commit")
	check(fresh.counts==expected and not fresh.has("misses") and lobby.packs.pending(true).is_empty(),"restarting carries only the new sixty cards")
	check(lobby.packs.counts()==old.counts and lobby.packs.pending()==old.pending and old.misses==lobby.packs.state.misses and Store.read(Store.BATTLE)==free_battle,"collection, pack guarantees and free battle survive")
	lobby.home()
	await tap(find(lobby.page,"训练家冒险"))
	await tap(find(lobby.page,"继续冒险"))
	await tap(find(lobby.page,"开始战斗"))
	check(lobby.board.game.chosen==lobby.counts_by_uid(expected) and lobby.board.battle_names[0]=="晴空","normal battle uses the newly chosen deck")
	lobby.leave()

func legacy_inventory() -> void:
	var old: Dictionary=lobby.packs.state.duplicate(true)
	var deck:=Starters.deck(0,Starters.PARTNERS[0])
	var edited:=deck.duplicate()
	edited["1"]-=1
	edited["964"]=1
	old.counts={"964":4,"533":1}
	old.adventure={"deck":edited,"starter":0,"sold":["1334"],"step":4}
	old.pending={"series":1,"seen":1,"cursor":0,"reward":true,"pulls":[{"id":"533","copies":9},{"id":"533","copies":10}]}
	check(Store.write(Packs.PATH,old),"old shared-inventory fixture")
	var migrated:=Packs.new(lobby.catalog)
	var owned:=deck.duplicate()
	owned["533"]=2
	owned["964"]=1
	owned["1334"]=int(owned.get("1334",0))+1
	for id: String in owned:
		if lobby.by_id[id].sub!="基本能量": owned[id]=mini(4,int(owned[id]))
	check(migrated.counts(true)==owned and migrated.counts()==old.counts and migrated.state.adventure.deck==edited,"reconstruct starter, bought cards, active deck and pending pulls")
	check(migrated.pending().is_empty() and migrated.pending(true).cursor==0 and migrated.pending(true).pulls[1].copies==2,"legacy pending is moved once and uses adventure copy numbers")
	check(Packs.new(lobby.catalog).state==migrated.state,"migration is persistent and idempotent")
	check(migrated.deck_copies(lobby.by_id["964"],true)==4,"one owned printing permits four deck copies")
	check(migrated.is_unlocked(lobby.by_id["714"],true) and migrated.deck_copies(lobby.by_id["714"],true)==0,"equivalent print shares the rules unlock, and its illustration stays unowned")
	check(migrated.deck_copies(lobby.by_id["533"])==4,"personal inventory also permits four deck copies from a single copy")
	var next:=migrated.state.duplicate(true)
	next.counts.erase("533")
	check(migrated.commit(next),"persist independent owned print selection")
	check(not migrated.is_unlocked(lobby.by_id["533"]) and migrated.is_unlocked(lobby.by_id["533"],true),"unlock lookup respects inventory boundaries")

func unlock_rules() -> void:
	var snapshot: Dictionary=Store.read(Packs.PATH)
	var next:=snapshot.duplicate(true)
	next.adventure.counts["533"]=1
	check(Store.write(Packs.PATH,next),"one-copy adventurer inventory")
	lobby.packs=Packs.new(lobby.catalog)
	check(lobby.owns_route_deck({"533":4}) and lobby.owns_route_deck({"533":2}),"several decks can independently use the same unlock")
	check(not lobby.owns_route_deck({"533":5}) and not lobby.owns_route_deck({"714":1}),"copies stay within limits and require an owned illustration")
	check(Store.write(Packs.PATH,snapshot),"restore isolated scenario")

func legacy_rewards() -> void:
	var saved: Dictionary=Store.read(Packs.PATH)
	saved.adventure.player_name="旧奖励"
	saved.adventure.player_portrait="red"
	saved.adventure.coins=19
	saved.adventure.counts.erase("1336")
	saved.adventure.counts["533"]=1
	saved.adventure.erase("coin_due")
	saved.adventure.reward_offers=[{"title":"战术组合","cards":{"1336":2,"533":3,"1":1},"bonus":{"1":4}}]
	check(Store.write(Packs.PATH,saved),"fixture with pending six-card reward")
	lobby.packs=Packs.new(lobby.catalog)
	lobby.adventure_room()
	await settle()
	check(lobby.packs.state.adventure.reward_offers==saved.adventure.reward_offers,"old reward survives load without reroll")
	await tap(find(lobby.page,"解锁"))
	var owned: Dictionary=lobby.packs.counts(true)
	check(owned["533"]==saved.adventure.counts["533"]+3 and owned["1"]==saved.adventure.counts["1"],"legacy claims retain recorded non-energy counts")
	check(not Packs.new(lobby.catalog).state.adventure.has("reward_offers"),"legacy pending reward clears atomically")
	var exhausted: Dictionary=lobby.packs.state.duplicate(true)
	exhausted.adventure.reward_offers=[]
	check(lobby.packs.commit(exhausted),"fixture for exhausted rewards")
	lobby.adventure_room()
	await settle()
	await tap(find(lobby.page,"领取金币 × 10"))
	await tap(find(lobby.page,"返回路线"))
	var room: Control=lobby.page.get_child(0)
	room.take_reward_coins()
	check(lobby.packs.state.adventure.coins==29 and not lobby.packs.state.adventure.has("reward_offers"),"exhausted offers still grant coins once")

func run() -> void:
	if not OS.get_user_data_dir().contains("yf-ptcg-a-theme-test"): quit(1); return
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	create_timer(75).timeout.connect(func(): push_error("ADVENTURE_BATCH_TIMEOUT"); quit(1))
	DirAccess.remove_absolute(Packs.PATH)
	DirAccess.remove_absolute(Adventure.BATTLE)
	await enter()
	await batch()
	await adventure()
	legacy_inventory()
	unlock_rules()
	await legacy_rewards()
	await adventure_pack_batches()
	lobby.queue_free()
	await settle()
	if not failed: print("ADVENTURE_BATCH_PASS checks=",checks)
	quit(1 if failed else 0)
