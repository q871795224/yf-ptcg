extends "pack_open_check.gd"
const Adventure=preload("res://AdventureRoom.gd")

func run() -> void:
	if not OS.get_user_data_dir().contains("yf-ptcg-a-theme-test"): quit(1); return
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	DirAccess.remove_absolute(Packs.PATH)
	lobby=Lobby.new(); root.add_child(lobby)
	lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await settle()
	legacy_conversion()
	single_print_conversion()
	batch_conversion()
	await reward_conversion()
	await trainer_filters()
	await conversion_feedback()
	lobby.queue_free(); await settle()
	if not failed: print("COLLECTION_ECONOMY_PASS checks=",checks)
	quit(1 if failed else 0)

func legacy_conversion() -> void:
	var deck: Dictionary={"1115":4,"1":56}
	var old: Dictionary={"coins":10,"counts":{"1115":7,"964":6,"574":6,"750":6,"1":99,"unknown-print":8},"pending":{"series":0,"seen":0,"pulls":[{"id":"1115","copies":6},{"id":"1115","copies":7}]},"adventure":{"coins":20,"step":1,"starter":0,"sold":[],"counts":{"1115":9,"1":56},"deck":deck,"other_decks":{"2":deck.duplicate(),"3":deck.duplicate()}}}
	check(Store.write(Packs.PATH,old),"write old uncapped inventories")
	var packs:=Packs.new(lobby.catalog)
	check(packs.counts()["1115"]==4 and packs.counts()["964"]==4,"legacy ordinary and UR printings stop at four")
	check(packs.state.coins==25,"legacy personal surplus gives 3 ordinary + 8 UR + 4 alternate-print coins")
	check(packs.counts()["574"]==4 and packs.counts()["750"]==4,"different finishes keep four copies each")
	check(packs.counts()["1"]==99 and packs.counts()["unknown-print"]==8,"basic energy is unlimited and unknown legacy cards are preserved")
	check(packs.state.adventure.coins==25 and packs.counts(true)["1115"]==4,"adventure surplus credits only adventure wallet")
	check(packs.state.adventure.deck==deck and packs.state.adventure.other_decks["2"]==deck and packs.state.adventure.other_decks["3"]==deck,"shared decks retain all four copies independently")
	check(packs.pending().pulls[0].copies==4 and packs.pending().pulls[0].converted_coins==1 and packs.pending().pulls[1].converted_coins==1,"unfinished legacy pack records its converted cards")
	var snapshot:=packs.state.duplicate(true)
	check(Store.read(Packs.PATH)==snapshot and Packs.new(lobby.catalog).state==snapshot,"loading a converted save does not credit coins again")
	check(packs.view_card(1) and packs.reveal(2) and packs.finish(),"old reveal can be viewed and completed")
	check(packs.state.coins==25 and packs.state.adventure.coins==25,"view and finish do not repeat conversion")
	var failed_input:=packs.state.duplicate(true)
	failed_input.counts["1115"]=12
	var before:=packs.state.duplicate(true)
	packs.readable=false
	check(not packs.commit(failed_input) and packs.state==before and Store.read(Packs.PATH)==before,"failed save does not change counts or wallets")

func single_print_conversion() -> void:
	var next: Dictionary={"coins":10,"counts":{"1336":1,"1":3},"pending":{}}
	var packs:=Packs.new(lobby.catalog)
	var base: Dictionary=lobby.by_id["1336"]
	var gold: Dictionary=lobby.by_id["964"]
	var duplicate:=packs.grant_print(next,base)
	check(duplicate.copies==1 and duplicate.converted_coins==1 and next.coins==11,"duplicate of one ordinary print converts immediately")
	var new_art:=packs.grant_print(next,gold)
	check(new_art.new_art and new_art.copies==1 and next.coins==11,"same rules with new artwork is awarded")
	duplicate=packs.grant_print(next,gold)
	check(duplicate.copies==1 and duplicate.converted_coins==4 and next.coins==15,"duplicate of premium artwork converts at its existing rate")
	var energy:=packs.grant_print(next,lobby.by_id["1"])
	check(energy.copies==4 and not energy.has("converted_coins"),"basic Energy still accumulates")
	check(packs.commit(next) and Packs.new(lobby.catalog).state==next,"conversion and new printings persist once")

func batch_conversion() -> void:
	var packs:=Packs.new(lobby.catalog)
	var counts: Dictionary={}
	for card: Dictionary in lobby.catalog: counts[card.id]=99 if card.sub=="基本能量" else 4
	check(packs.commit({"counts":counts,"coins":7,"pending":{}}),"seed full collection")
	packs.rng.seed=194
	check(packs.open(1,25,10),"250-card batch commits once with auto conversion")
	var sum:=0
	var added_energy: Dictionary={}
	for pull: Dictionary in packs.pending().pulls:
		var card: Dictionary=lobby.by_id[pull.id]
		if card.sub=="基本能量":
			added_energy[pull.id]=int(added_energy.get(pull.id,0))+1
			check(int(pull.get("converted_coins",0))==0 and int(pull.copies)==99+int(added_energy[pull.id]),"basic energy accumulates normally during batch")
		else:
			var expected: int={"RR":2,"S":2,"SR":3,"SSR":4,"UR":4}.get(card.rarity,1)
			check(pull.copies==4 and int(pull.converted_coins)==expected,"duplicates convert at their existing melt price and preserve legacy copies")
			sum+=expected
	check(sum>0 and packs.state.coins==7+sum,"batch wallet matches all converted cards")
	for id: String in packs.counts():
		check(packs.counts()[id]==99+int(added_energy.get(id,0)) if lobby.by_id[id].sub=="基本能量" else packs.counts()[id]==4,"batch inventory respects four-copy cap with basic-energy exemption")
	var snapshot:=packs.state.duplicate(true)
	check(Packs.new(lobby.catalog).pending().pulls==snapshot.pending.pulls,"conversion badges survive pending-pack reload")
	check(packs.view_card(249) and packs.reveal(250) and packs.finish(),"converted batch is fully browsable")
	check(packs.state.coins==7+sum and Packs.new(lobby.catalog).state.coins==7+sum,"browsing and reloading cannot duplicate batch coins")

func reward_conversion() -> void:
	var next: Dictionary=lobby.packs.state.duplicate(true)
	next.adventure={"coins":30,"step":2,"starter":0,"sold":[],"player_name":"测试","player_portrait":"red","deck":{"1115":3,"1":57},"counts":{"1115":3,"1":57,"1334":4},"enemies":[[0,1],[1,2],[2,3]],"reward_offers":[{"title":"主力进化补强","cards":{"1115":12,"1":12}}]}
	check(lobby.packs.commit(next),"save a grant crossing the fourth-copy boundary")
	var personal: Dictionary=lobby.packs.counts().duplicate()
	var personal_coins:=int(lobby.packs.state.get("coins",0))
	lobby.adventure_room(); await settle()
	var route_ui: Control=lobby.page.get_child(0)
	check(route_ui.get_children().size()>0,"old pending reward still opens")
	route_ui.take_bundle(0)
	check(route_ui.run.counts["1115"]==4 and route_ui.run.counts["1"]==57 and route_ui.run.coins==41,"grant keeps one needed Pokémon and converts eleven without granting basic energy")
	route_ui.take_bundle(0)
	check(route_ui.run.coins==41 and not route_ui.run.has("reward_offers"),"reward cannot be converted twice")
	check(lobby.packs.counts()==personal and int(lobby.packs.state.get("coins",0))==personal_coins,"adventure grant leaves collection wallet and cards intact")
	next=lobby.packs.state.duplicate(true); next.adventure.prize="1334"
	check(lobby.packs.commit(next),"legacy single-card reward at full inventory")
	route_ui.run=lobby.packs.state.adventure; route_ui.claim(true)
	check(route_ui.run.coins==42 and route_ui.run.counts["1334"]==4,"legacy single-card rewards also auto convert")
	next=lobby.packs.state.duplicate(true); next.adventure.step=4
	check(lobby.packs.commit(next),"shop at fourth copy")
	route_ui.run=lobby.packs.state.adventure; route_ui.shelf="精选"; route_ui.show_route()
	route_ui.trade_detail(lobby.by_id["1334"]); await settle()
	check(find(lobby.overlay,"已收藏此印刷").disabled,"shop disables buying an owned printing")
	var before: Dictionary=lobby.packs.state.duplicate(true)
	route_ui.trade(lobby.by_id["1334"])
	check(lobby.packs.state==before,"stale shop action cannot waste coins on a duplicate")
	lobby.reset(lobby.overlay)

func trainer_filters() -> void:
	lobby.kind="全部类别"; lobby.subset="全部卡牌"; lobby.term=""; lobby.adventure_edit=false
	lobby.gallery(); await settle()
	await tap(find(lobby.page,"全部类别"))
	await tap(find(lobby.overlay,"宝可梦道具"))
	check(not lobby.matches_list.is_empty(),"equipment filter is available through actual UI")
	for card: Dictionary in lobby.matches_list: check(card.sub=="宝可梦道具","equipment filter excludes ordinary items and other trainers")
	await snap("collection-equipment-filter")
	for subtype: String in ["物品","支援者","竞技场"]:
		lobby.kind=subtype; lobby.gallery(); await settle()
		check(not lobby.matches_list.is_empty(),"trainer subtype has cards: "+subtype)
		for card: Dictionary in lobby.matches_list: check(card.sub==subtype,"trainer subtype matches exact category")
	lobby.open_owned_gallery(); await settle()
	check("金币" in lobby.status.text,"collection wallet is visible separately from adventure coins")

func conversion_feedback() -> void:
	var next: Dictionary=lobby.packs.state.duplicate(true)
	next.counts["1115"]=1
	next.pending={"series":0,"seen":0,"pulls":[{"id":"1115","copies":1,"converted_coins":1},{"id":"964","copies":1,"new_art":true}]}
	check(lobby.packs.commit(next),"pending converted card for UI")
	lobby.pack_room(); await settle()
	room=lobby.page.get_child(0)
	check(room.stage.find_children("*","Label",true,false).any(func(item): return item.text=="重复卡已折为 1 金币"),"card reveal identifies converted duplicate")
	check(not room.stage.find_children("*","Label",true,false).any(func(item): return item.text=="NEW"),"converted single-copy card does not show a new badge")
	if DisplayServer.get_name()!="headless":
		await create_timer(.4).timeout
		for i in 3: RenderingServer.force_draw(false)
	await snap("collection-duplicate-converted")
	room.skip(); await settle()
	check(room.stage.find_children("*","Label",true,false).any(func(item): return item.text=="重复卡折合 +1 金币"),"results summarize duplicate coin income")
	check(room.stage.find_children("*","Label",true,false).any(func(item): return item.text=="新外观"),"results distinguish a newly collected alternate illustration")
	await snap("collection-duplicate-results")
