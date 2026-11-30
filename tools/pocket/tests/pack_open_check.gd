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
	await tap(find(room,"查看配率"))
	await tap(find(lobby.overlay,"关闭"))
	await tap(find(room,"潮歌"))
	await snap("pack-01-shop")
	var at: Vector2=room.wrapper.get_global_rect().get_center()
	pointer(at,true)
	await create_timer(.17).timeout
	pointer(at,false)
	check(lobby.packs.counts().is_empty(),"short released press cancels without drawing")
	# Pick a seed producing a top-tier final slot, without altering the release odds.
	var seeded:=RandomNumberGenerator.new()
	for i in 1000:
		seeded.seed=i
		if seeded.randi_range(0,99)>=93:
			lobby.packs.rng.seed=i
			break
	pointer(at,true)
	await create_timer(.75).timeout
	check(room.wrapper.charge>=.98,"hold charges the foil seal")
	pointer(at,false)
	await ready_for("stack")
	var opened: Array=lobby.packs.pending().pulls.duplicate(true)
	check(opened.size()==5,"one tear persists five printings")
	for pull: Dictionary in opened:
		check(str(lobby.by_id[pull.id].uid).begins_with("CSM1cC_"),"selected series alone supplies pack")
	check(lobby.by_id[opened[4].id].rarity in Packs.SPECIAL,"special final slot uses declared pool")
	await tap(find(room,"翻开第一张"))
	await ready_for("stack")
	await snap("pack-02-card")
	lobby.queue_free()
	await settle()
	await enter()
	check(lobby.packs.pending().pulls==opened and int(lobby.packs.pending().seen)==1,"restart retains the same pack and reveal position")
	for i in range(1,5):
		await tap(find(room,"翻开下一张"))
		if i==4:
			await create_timer(.35).timeout
			await snap("pack-03-silhouette")
		await ready_for("stack")
	await snap("pack-04-foil")
	await tap(find(room,"查看本包收获"))
	await snap("pack-05-results")
	await tap(find(room,"查看收藏"))
	check(lobby.subset=="已收藏","result opens owned printings")
	var copies:=0
	for value: int in lobby.packs.counts().values(): copies+=value
	check(copies==5 and lobby.matches_list.size()==lobby.packs.counts().size(),"reveals and restarts do not award twice")
	await tap(find(lobby.page,"组牌"))
	await tap(find(lobby.overlay,"添加卡牌"))
	var card: Dictionary=lobby.by_id[opened[0].id]
	for c: Dictionary in lobby.matches_list:
		check(lobby.available_copies(c)>0,"adventure picker contains only owned or basic energy")
	lobby.open_detail(card)
	await settle()
	for i in int(lobby.packs.counts()[card.id]): await tap(find(lobby.overlay,"＋"))
	check(find(lobby.overlay,"＋").disabled,"owned count caps copies in adventure deck")
	await tap(find(lobby.overlay,"完成"))
	await tap(find(lobby.page,"查看牌组"))
	await tap(find(lobby.overlay,"保存"))
	check(Store.read(Lobby.ADVENTURE_DECK).cards[card.id]==lobby.packs.counts()[card.id],"owned printing saved in adventure deck")
	check(Store.read(Store.DECKS)==before,"free battle deck store independent of collection")
	lobby.queue_free()
	await settle()
	await enter()
	await tap(find(room,"林影"))
	at=room.wrapper.get_global_rect().get_center()-Vector2(100,0)
	pointer(at,true)
	var motion:=InputEventMouseMotion.new()
	motion.position=at+Vector2(220,0)
	motion.relative=Vector2(220,0)
	motion.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(motion,true)
	pointer(motion.position,false)
	await ready_for("stack")
	await tap(find(room,"翻开第一张"))
	await tap(find(room,"速览"))
	check(room.mode=="results" and lobby.packs.pending().seen==5,"skip during flip cancels animation and shows all cards")
	await tap(find(room,"再开一包"))
	check(lobby.packs.pending().is_empty() and room.mode=="shop","next pack is an explicit new opening")
	if not failed: print("PACK_OPEN_PASS checks=",checks)
	quit(1 if failed else 0)
