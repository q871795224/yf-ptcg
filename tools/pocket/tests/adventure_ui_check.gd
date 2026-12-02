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
	next.adventure={"starter":0,"step":1,"coins":23,"sold":[],"player_name":"阿星","player_portrait":"leaf","deck":deck,"counts":deck.duplicate(),"enemies":[[1,2],[2,3],[3,4],[4,5],[5,6]],"slot":1,"packs":5}
	check(lobby.packs.commit(next),"save reproducible existing-adventure fixture")
	lobby.adventure_room()
	await settle()
	var route_ui: Control=lobby.page.get_child(0)
	var upper: Control=route_ui.get_node("OpponentRegion")
	var lower: Control=route_ui.get_node("PlayerRegion")
	check(upper.position.y<lower.position.y and upper.size==lower.size,"VS uses symmetric regions on the existing adventure page")
	var pack_button:=find(route_ui,"开包")
	var start:=find(route_ui,"开始战斗")
	var adjust:=find(route_ui,"调整冒险牌组")
	check(route_ui.coin_balance.text=="金币 23" and route_ui.pack_balance.text=="5 包","footer labels the two balances")
	check(pack_button.position.y<upper.position.y and not pack_button.disabled,"pack action appears in the header")
	check(start.position.x==upper.position.x and adjust.position.x==upper.position.x and start.size.x==upper.size.x and adjust.size.x==upper.size.x,"battle and deck actions align with the card panels")
	check(route_ui.find_children("*","Label",true,false).any(func(item: Label): return item.text=="第 1 关"),"opening stage shows its current number only")
	check(upper.find_children("*","TextureRect",true,false).size()>0 and lower.find_children("*","TextureRect",true,false).size()>0,"both trainers have portraits")
	check_print(upper,route_ui.signature(route_ui.opponent_deck(1)))
	check_print(lower,route_ui.signature(deck))
	await snap("adventure-existing-page-vs")
	var talk: Button=upper.get_node("OpponentTalk")
	var bubble: Panel=upper.get_node("OpponentSpeech")
	var line: Label=bubble.get_child(0)
	check(talk.text.is_empty() and not bubble.visible,"portrait is the dialogue target")
	await tap(talk)
	check(line.is_visible_in_tree() and line.visible_characters<line.text.length(),"NPC dialogue starts revealing after tapping the portrait")
	await tap(talk)
	var first_line:=line.text
	check(line.visible_characters==-1,"second tap completes the current line")
	await snap("adventure-npc-dialogue")
	await tap(talk)
	check(line.text!=first_line,"another portrait tap displays a different line for the same trainer")
	await tap(upper.get_node("OpponentSignature"))
	var signature: Control=lobby.overlay.get_node("CardInspect")
	check(signature.record.uid==route_ui.signature(route_ui.opponent_deck(1)).uid and signature.floating.visible,"opponent signature opens the floating card")
	await snap("adventure-opponent-signature")
	route_ui.system_back()
	await settle()
	check(lobby.overlay.get_child_count()==0 and upper.is_visible_in_tree(),"closing the signature preserves the VS screen")
	await tap(adjust)
	await snap("adventure-deck-switch-entry")
	await tap(find(lobby.overlay,"添加卡牌"))
	check(lobby.status==null and lobby.page.find_children("*","Button",true,false).all(func(item: Button): return item.text not in ["可用卡牌  ⌄","牌组内  ⌄"]),"add cards removes the inventory count and duplicate deck tabs")
	await tap(find(lobby.page,"全部标签"))
	await tap(find(lobby.overlay,"GX 卡"))
	check(not lobby.matches_list.is_empty() and lobby.matches_list.all(func(card: Dictionary): return card.kind=="宝可梦" and str(card.name).ends_with("GX")),"the GX tag matches only available Pokemon-GX")
	await snap("adventure-gx-filter")
	await tap(find(lobby.page,"查看牌组"))
	route_ui=lobby.page.get_child(0)
	await tap(find(lobby.overlay,"切换牌组"))
	route_ui.system_back()
	await settle()
	check(lobby.route_edit and find(lobby.overlay,"切换牌组")!=null,"system back from slot picker returns to the editor")
	var base_energy: String=deck.keys().filter(func(key): return lobby.by_id[key].sub=="基本能量")[0]
	var other_energy: String="2" if base_energy=="1" else "1"
	lobby.working[base_energy]-=1
	lobby.working[other_energy]=int(lobby.working.get(other_energy,0))+1
	lobby.dirty=true
	await tap(find(lobby.overlay,"切换牌组"))
	route_ui.system_back()
	await settle()
	check(lobby.dirty and lobby.working[base_energy]==deck[base_energy]-1,"back from switch confirmation preserves unsaved edits")
	await tap(find(lobby.overlay,"切换牌组"))
	await tap(find(lobby.overlay,"保存"))
	await tap(find(lobby.overlay,"牌组 2"))
	check(lobby.packs.state.adventure.other_decks["1"][base_energy]==deck[base_energy]-1,"save and switch persists the edited outgoing slot")
	await tap(find(lobby.overlay,"切换牌组"))
	await tap(find(lobby.overlay,"牌组 1"))
	check(lobby.working[base_energy]==deck[base_energy]-1,"switching back opens the saved deck in the editor")
	await tap(find(lobby.overlay,"‹ 返回"))
	route_ui=lobby.page.get_child(0)
	var first: String=route_ui.random_name("")
	var name_value:String=first
	var names: Dictionary={first:true}
	for i in 67:
		name_value=route_ui.random_name(name_value)
		names[name_value]=true
	check(names.size()==68,"all 68 trainer names are suggested once before repeating")
	check(route_ui.random_name(name_value)!=name_value,"new shuffle cannot immediately repeat the last suggestion")
	# The same four copies remain available in every deck slot.
	var id: String=deck.keys().filter(func(key): return lobby.by_id[key].sub!="基本能量")[0]
	next=lobby.packs.state.duplicate(true)
	next.adventure.erase("other_decks")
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
	next.adventure.coin_due=1
	next.adventure.reward_offers=preload("res://AdventureRewards.gd").offers(lobby.catalog,next.adventure)
	check(lobby.packs.commit(next),"persist pending reward")
	route_ui.run=lobby.packs.state.adventure; route_ui.show_route(); await settle()
	var coin_button:=find(lobby.page,"领取金币")
	check(route_ui.find_child("LivesBalance",true,false).text=="3" and coin_button.has_node("CoinIcon"),"reward shows remaining lives and a coin symbol")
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
	route_ui.take_reward_coins()
	check(route_ui.run.coins==wallet+10 and route_ui.run.counts==before and route_ui.run.reward_offers==offers,"ten coins are independent and claimable once")
	await tap(find(lobby.page,"解锁"))
	var saved:=Store.read(Packs.PATH)
	check(saved.adventure.coins==wallet+10 and not saved.adventure.has("reward_offers"),"reward choice survives reload")
	for key: String in offers[0].cards: before[key]=int(before.get(key,0))+int(offers[0].cards[key])
	check(route_ui.run.counts==before,"card reward remains claimable after coins")
	await tap(find(lobby.page,"开包"))
	var packs_ui: Control=lobby.page.get_child(0)
	check(not find(packs_ui,"5 包").disabled and find(packs_ui,"10 包").disabled,"batch button states reflect the remaining count")
	await snap("adventure-pack-picker")
	lobby.queue_free(); await settle()
	if not failed: print("ADVENTURE_UI_PASS checks=",checks)
	quit(1 if failed else 0)
