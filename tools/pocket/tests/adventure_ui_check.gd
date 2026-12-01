extends "adventure_batch_check.gd"

func snap(name: String) -> void:
	if DisplayServer.get_name()!="headless":
		await create_timer(.25).timeout
		for i in 3: RenderingServer.force_draw(false)
	await super.snap(name)

func run() -> void:
	if not OS.get_user_data_dir().contains("yf-ptcg-a-theme-test"): quit(1); return
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	lobby=Lobby.new(); root.add_child(lobby)
	lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var deck:=Starters.deck(0,Starters.PARTNERS[0])
	var next: Dictionary=lobby.packs.state.duplicate(true)
	next.adventure={"starter":0,"step":6,"coins":23,"sold":[],"player_name":"阿星","player_portrait":"leaf","deck":deck,"counts":deck.duplicate(),"enemies":[[1,2],[2,3],[3,4],[4,5],[5,6]],"slot":1}
	check(lobby.packs.commit(next),"save reproducible existing-adventure fixture")
	lobby.adventure_room()
	await settle()
	var route_ui: Control=lobby.page.get_child(0)
	var upper: Control=route_ui.get_node("OpponentRegion")
	var lower: Control=route_ui.get_node("PlayerRegion")
	check(upper.position.y<lower.position.y and upper.size==lower.size,"VS uses symmetric regions on the existing adventure page")
	check(route_ui.get_node("AdventureResources").text=="持有 60 张　　金币 23","resource row shows actual inventory and coins")
	check(upper.find_children("*","TextureRect",true,false).size()>0 and lower.find_children("*","TextureRect",true,false).size()>0,"both trainers have portraits")
	check_print(upper,route_ui.signature(Starters.deck(5,6)))
	check_print(lower,route_ui.signature(deck))
	await snap("adventure-existing-page-vs")
	# The same four copies remain available in every deck slot.
	var id: String=deck.keys().filter(func(key): return lobby.by_id[key].sub!="基本能量")[0]
	next=lobby.packs.state.duplicate(true)
	next.adventure.counts[id]=4
	var energy_id: String=deck.keys().filter(func(key): return lobby.by_id[key].sub=="基本能量")[0]
	next.adventure.deck[energy_id]-=4-int(next.adventure.deck[id])
	next.adventure.deck[id]=4
	check(lobby.packs.commit(next),"four-copy inventory")
	route_ui.run=lobby.packs.state.adventure
	route_ui.switch_slot(2); route_ui.switch_slot(3)
	check(lobby.packs.state.adventure.counts[id]==4 and lobby.packs.state.adventure.deck[id]==4 and lobby.owns_route_deck(lobby.packs.state.adventure.deck),"copying three decks never consumes or sums inventory")
	check(lobby.packs.state.adventure.other_decks["1"][id]==4 and lobby.packs.state.adventure.other_decks["2"][id]==4 and lobby.owns_route_deck(lobby.packs.state.adventure.other_decks["1"]) and lobby.owns_route_deck(lobby.packs.state.adventure.other_decks["2"]),"inactive decks independently reuse owned cards")
	# Reward is committed once, and cannot be claimed as both cards and coins.
	next=lobby.packs.state.duplicate(true)
	next.adventure.reward_offers=preload("res://AdventureRewards.gd").offers(lobby.catalog,next.adventure)
	check(lobby.packs.commit(next),"persist pending reward")
	route_ui.run=lobby.packs.state.adventure; route_ui.show_route(); await settle()
	await snap("adventure-reward-direct-claim")
	var before: Dictionary=route_ui.run.counts.duplicate()
	var wallet: int=route_ui.run.coins
	var offers: Array=route_ui.run.reward_offers.duplicate(true)
	var card_id: String=offers[0].cards.keys()[0]
	await tap(card_tile(lobby.page,card_id))
	var overlay: Control=lobby.overlay.get_node("CardInspect")
	check(overlay.find_children("*","Panel",true,false).is_empty(),"reward floating card adds no information panel")
	await snap("adventure-reward-unframed-card")
	route_ui.system_back(); await settle()
	check(lobby.overlay.get_child_count()==0 and route_ui.run.reward_offers==offers,"system back closes only inspection and preserves pending choices")
	await tap(find(lobby.page,"领取金币 × 10"))
	route_ui.take_reward_coins(); route_ui.take_bundle(0)
	check(route_ui.run.coins==wallet+10 and route_ui.run.counts==before and not route_ui.run.has("reward_offers"),"ten coins are an exclusive single claim")
	var saved:=Store.read(Packs.PATH)
	check(saved.adventure.coins==wallet+10 and not saved.adventure.has("reward_offers"),"reward choice survives reload")
	# A claimed bundle cannot subsequently receive the alternative coins.
	next=lobby.packs.state.duplicate(true); next.adventure.reward_offers=offers
	check(lobby.packs.commit(next),"next battle reward")
	route_ui.run=lobby.packs.state.adventure; route_ui.show_route(); await settle()
	await tap(find(lobby.page,"领取"))
	route_ui.take_reward_coins()
	for key: String in offers[0].cards: before[key]=int(before.get(key,0))+int(offers[0].cards[key])
	check(route_ui.run.coins==wallet+10 and route_ui.run.counts==before,"card claim gives full bundle and blocks alternative coins")
	lobby.queue_free(); await settle()
	if not failed: print("ADVENTURE_UI_PASS checks=",checks)
	quit(1 if failed else 0)
