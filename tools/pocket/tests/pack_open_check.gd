extends "standard_a_touch_check.gd"

const Packs=preload("res://PackCollection.gd")
var lobby: Control
var room: Control

func enter() -> void:
	lobby=Lobby.new()
	root.add_child(lobby)
	lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await settle()
	await tap(find(lobby.page,"开包"))
	room=lobby.page.get_child(0)

func ready_for(wanted: String) -> void:
	for i in 80:
		if room.mode==wanted and not room.busy: return
		await create_timer(.04).timeout
	check(false,"pack room reaches "+wanted)

func pointer(at: Vector2,down: bool) -> void:
	var event:=InputEventMouseButton.new()
	event.position=at
	event.global_position=at
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=down
	root.push_input(event,true)

func move_pointer(at: Vector2,delta:=Vector2.ZERO) -> void:
	var event:=InputEventMouseMotion.new()
	event.position=at
	event.global_position=at
	event.relative=delta
	event.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(event,true)

func get_seam() -> Rect2:
	var rect: Rect2=room.wrapper.seal_line()
	rect.position+=room.wrapper.global_position
	return rect

func swipe_seal() -> void:
	var seam:=get_seam()
	pointer(seam.position,true)
	move_pointer(seam.position+Vector2(seam.size.x*.52,0))
	move_pointer(seam.end+Vector2(1.,0))
	pointer(seam.end,false)
	await ready_for("cards")

func check_guarantees() -> void:
	var packs: Packs=lobby.packs
	var limits:={"RR":5,"S":10,"SR":15,"SSR":20,"UR":25}
	var fixture:=packs.state.duplicate(true)
	fixture.misses={"RR":4,"S":9,"SR":14,"SSR":19,"UR":24}
	check(packs.commit(fixture) and packs.open(0),"all five deadlines open one pack")
	var ranks: Array=packs.pending().pulls.map(func(p: Dictionary): return lobby.by_id[p.id].rarity)
	for rank: String in limits:
		check(ranks.count(rank)==1,"all due rarities awarded together")
	check(packs.finish(),"close all-foil pack")

	var last: Dictionary={"RR":0,"S":0,"SR":0,"SSR":0,"UR":0}
	var early:=false
	packs.rng.seed=194
	for number in range(1,81):
		var series:=number%3
		check(packs.open(series),"alternating series share progress")
		ranks=packs.pending().pulls.map(func(p: Dictionary): return lobby.by_id[p.id].rarity)
		for rank: String in limits:
			if rank in ranks:
				if number-int(last[rank])<int(limits[rank]): early=true
				last[rank]=number
			var gap:=number-int(last[rank])
			check(gap<int(limits[rank]) and packs.state.misses[rank]==gap,"independent gaps match actual awards")
		check(packs.finish(),"close pack once")
	check(early and not packs.state.misses.has("R"),"early hits reset and plain R has no timer")

func run() -> void:
	if not OS.get_user_data_dir().contains("yf-ptcg-a-theme-test"):
		check(false,"isolated collection save required")
		return
	create_timer(55).timeout.connect(func(): push_error("PACK_TIMEOUT"); quit(1))
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	DirAccess.remove_absolute(Packs.PATH)
	DirAccess.remove_absolute(Lobby.ADVENTURE_DECK)
	var before:=Store.read(Store.DECKS)
	await enter()
	await tap(find(room,"商品与收录"))
	await tap(find(lobby.overlay,"关闭"))
	await snap("pack-01-shop")
	await tap(find(room,"泽"))
	await ready_for("inspect")
	var at: Vector2=room.wrapper.get_global_rect().get_center()
	var edge:=Vector2(8,at.y)
	room.wrapper.yaw=90.
	room.wrapper.pose()
	await tap_at(edge)
	await create_timer(.44).timeout
	check(room.mode=="inspect","empty margin tap does not open")
	pointer(edge,true)
	move_pointer(edge+Vector2(80,0))
	pointer(edge+Vector2(80,0),false)
	check(room.wrapper.yaw>145.,"edge-on pack rotates from the outside margin")
	room.wrapper.yaw=-13.
	pointer(at,true)
	move_pointer(at+Vector2(222,270))
	pointer(at+Vector2(222,270),false)
	check(absf(room.wrapper.yaw)>120. and room.wrapper.pitch==24.,"full yaw and capped pitch")
	await tap_at(at)
	await tap_at(at)
	await create_timer(.46).timeout
	check(room.mode=="inspect" and absf(room.wrapper.yaw)<.1 and absf(room.wrapper.pitch)<.1,"double tap recenters without arming")
	await tap_at(at)
	await ready_for("cut")
	var seam:=get_seam()
	pointer(seam.end,true)
	move_pointer(seam.position)
	pointer(seam.position,false)
	check(lobby.packs.pending().is_empty() and room.wrapper.progress==0.,"right-to-left cannot open")
	pointer(seam.position,true)
	move_pointer(seam.position+Vector2(seam.size.x*.72,0))
	var shade: float=room.dim.color.a
	move_pointer(seam.position+Vector2(seam.size.x*.24,0))
	check(room.wrapper.progress<.26 and room.dim.color.a<shade,"retreat unpeels the same seam and restores light")
	move_pointer(seam.end+Vector2(0.,100.))
	pointer(seam.end,false)
	await create_timer(.35).timeout
	check(room.wrapper.progress==0. and lobby.packs.counts().is_empty(),"leaving band cancels without awarding")
	pointer(seam.position,true)
	await create_timer(.73).timeout
	pointer(seam.position,false)
	check(lobby.packs.pending().is_empty(),"holding alone does not open")
	await swipe_seal()
	var opened: Array=lobby.packs.pending().pulls.duplicate(true)
	check(opened.size()==5,"one tear persists five printings")
	for pull: Dictionary in opened:
		check(str(lobby.by_id[pull.id].uid).begins_with("CSM1cC_"),"selected series alone supplies pack")
	check(opened.filter(func(p: Dictionary): return lobby.packs.is_foil(lobby.by_id[p.id])).size()>=1,"at least one foil in five cards")
	var initial_misses: Dictionary=lobby.packs.state.misses.duplicate()
	await snap("pack-02-card")
	at=room.card_holder.get_global_rect().get_center()
	pointer(at,true)
	move_pointer(at-Vector2(90,0))
	pointer(at-Vector2(90,0),false)
	await settle()
	check(room.cursor==1,"horizontal swipe browses pack")
	await tap(find(room,"‹"))
	check(room.cursor==0 and lobby.packs.pending().seen==2,"backward arrow preserves reveals")
	lobby.queue_free()
	await settle()
	await enter()
	check(lobby.packs.pending().pulls==opened and room.cursor==0,"relaunch restores current card without reroll")
	check(lobby.packs.state.misses==initial_misses,"timers survive relaunch and browsing")
	for i in range(1,5): await tap(find(room,"›"))
	await create_timer(.85).timeout
	await snap("pack-04-foil")
	await tap(find(room,"开封结果"))
	await snap("pack-05-results")
	await tap(find(room,"查看收藏"))
	check(lobby.subset=="已收藏","result opens owned printings")
	var copies:=0
	for value: int in lobby.packs.counts().values(): copies+=value
	var granted:=opened.filter(func(p: Dictionary): return not p.has("converted_coins")).size()
	check(copies==granted and lobby.matches_list.size()==lobby.packs.counts().size(),"reveals and restarts preserve acquisition and conversion")
	await tap(find(lobby.page,"组牌"))
	await tap(find(lobby.overlay,"添加卡牌"))
	var card: Dictionary=lobby.by_id[opened.filter(func(p: Dictionary): return lobby.by_id[p.id].sub!="基本能量")[0].id]
	for c: Dictionary in lobby.matches_list:
		check(lobby.available_copies(c)>0,"adventure picker contains only owned or basic energy")
	lobby.open_detail(card)
	await settle()
	for i in 4: await tap(find(lobby.overlay,"＋"))
	check(find(lobby.overlay,"＋").disabled,"one unlocked print can fill the four-copy limit")
	await tap(find(lobby.overlay,"完成"))
	await tap(find(lobby.page,"查看牌组"))
	await tap(find(lobby.overlay,"保存"))
	check(Store.read(Lobby.ADVENTURE_DECK).cards[card.id]==4,"four deck copies save independently of ownership")
	check(Store.read(Store.DECKS)==before,"free battle deck store independent of collection")
	lobby.queue_free()
	await settle()
	await enter()
	await tap(find(room,"苍"))
	await ready_for("inspect")
	at=room.wrapper.get_global_rect().get_center()
	await tap_at(at)
	await ready_for("cut")
	await swipe_seal()
	await tap(find(room,"开封结果"))
	check(room.mode=="results" and lobby.packs.pending().seen==5,"overview opens even on first card")
	await tap(find(room,"继续"))
	check(lobby.packs.pending().is_empty() and room.mode=="shop","continue returns to picker")
	# Resume an older pending pack with duplicates and different finishes of one card.
	var fixture: Dictionary=lobby.packs.state.duplicate(true)
	fixture.counts["432"]=10
	fixture.counts["636"]=3
	fixture.pending={"series":1,"seen":0,"pulls":[{"id":"636","copies":1},{"id":"432","copies":9},{"id":"636","copies":2},{"id":"636","copies":3},{"id":"432","copies":10}]}
	check(lobby.packs.commit(fixture),"persist mixed pending pack")
	room.view_card(0)
	check(room.card_holder.has_node("FoilReveal"),"reverse foil reveals in first position")
	room.view_card(4)
	check(not room.card_holder.has_node("FoilReveal"),"plain final card flips normally")
	room.skip()
	for id: String in ["636","432"]:
		var tile: Button=room.stage.get_node("Print"+id)
		var labels:=tile.find_children("*","Label",false,false).map(func(l: Label): return l.text)
		check(("×3" if id=="636" else "×2") in labels,"per-pack quantity by printing")
		check(("NEW" in labels)==(id=="636"),"NEW distinguishes first acquisition from owned copies")
	check(room.stage.get_node("Print432").position.x<room.stage.get_node("Print636").position.x,"same-rank print order is stable")
	await tap(find(room,"继续"))
	check_guarantees()
	if not failed: print("PACK_OPEN_PASS checks=",checks)
	quit(1 if failed else 0)
