extends "standard_a_touch_check.gd"

func card_tile(parent: Node) -> Button:
	for item: Button in parent.find_children("*","Button",true,false):
		if item.has_meta("card_id") and item.is_visible_in_tree(): return item
	check(false,"visible card thumbnail")
	return null

func saved_tile(parent: Node,key: String) -> Button:
	for item: Button in parent.find_children("*","Button",true,false):
		if item.get_meta("deck_name","")==key: return item
	check(false,"saved deck in library: "+key)
	return null

func swipe(start: Vector2,finish: Vector2,touch: bool=false) -> void:
	if touch:
		var down:=InputEventScreenTouch.new()
		down.index=0; down.pressed=true; down.position=start
		root.push_input(down,true)
		for i in range(1,9):
			var motion:=InputEventScreenDrag.new()
			motion.index=0; motion.position=start.lerp(finish,i/8.); motion.relative=(finish-start)/8.
			root.push_input(motion,true)
			await process_frame
		var up:=InputEventScreenTouch.new()
		up.index=0; up.position=finish; up.pressed=false
		root.push_input(up,true)
	else:
		var down:=InputEventMouseButton.new()
		down.button_index=MOUSE_BUTTON_LEFT; down.pressed=true; down.position=start
		root.push_input(down,true)
		for i in range(1,9):
			var motion:=InputEventMouseMotion.new()
			motion.button_mask=MOUSE_BUTTON_MASK_LEFT; motion.position=start.lerp(finish,i/8.); motion.relative=(finish-start)/8.
			root.push_input(motion,true)
			await process_frame
		var up:=InputEventMouseButton.new()
		up.button_index=MOUSE_BUTTON_LEFT; up.position=finish
		root.push_input(up,true)
	await settle()

func run() -> void:
	create_timer(120).timeout.connect(func(): push_error("COLLECTION_TIMEOUT"); quit(1))
	check(OS.get_user_data_dir().contains("yf-ptcg-a-theme-test"),"isolated collection save")
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	DirAccess.remove_absolute(Store.DECKS)
	var lobby:=Lobby.new()
	root.add_child(lobby)
	lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await settle()
	await tap(find(lobby.page,"卡牌图鉴"))
	await snap("collection-01-gallery")
	var initial: Button=card_tile(lobby.page)
	var first_id: String=initial.get_meta("card_id")
	var at:=initial.get_global_rect().get_center()
	await swipe(at+Vector2(0,90),at-Vector2(0,170))
	check(lobby.collection_page==0 and lobby.overlay.get_child_count()==0,"dragging neither turns the page nor opens a card")
	check(lobby.entries.find_children("*","SubViewport",true,false).size()==9,"the first page is full and only renders nine thumbnails")
	check(lobby.status.global_position.y>find(lobby.page,"下页").get_global_rect().end.y,"the collection count is below the page controls")
	check(find(lobby.page,"‹ 上页").disabled,"first page has no previous page")
	await tap(find(lobby.page,"下页"))
	var next_id: String=card_tile(lobby.page).get_meta("card_id")
	check(lobby.collection_page==1 and next_id!=first_id,"next page displays a different batch")
	check(lobby.entries.find_children("*","SubViewport",true,false).size()==9,"evolution grouping does not leave gaps on intermediate pages")
	await tap(card_tile(lobby.page))
	await tap(find(lobby.overlay,"完成"))
	check(lobby.collection_page==1 and card_tile(lobby.page).get_meta("card_id")==next_id,"closing detail stays on the same page")
	await tap(find(lobby.page,"‹ 上页"))
	check(card_tile(lobby.page).get_meta("card_id")==first_id,"previous page restores the original batch")
	await tap(find(lobby.page,"全部卡牌"))
	var scopes: Array=lobby.overlay.find_children("*","Button",true,false).map(func(item: Button): return item.text)
	check(scopes==["全部卡牌","已收藏","关闭"],"the collection scope keeps only all cards and owned cards")
	await tap(find(lobby.overlay,"关闭"))
	check_catalog_order(lobby)
	await tap(find(lobby.page,"下页"))
	var search: LineEdit=lobby.page.find_children("*","LineEdit",true,false)[0]
	search.text="暴雪王"
	search.text_changed.emit(search.text)
	await settle()
	check(lobby.collection_page==0 and lobby.matches_list.size()==1 and card_tile(lobby.page).tooltip_text=="暴雪王","search resets pagination and reaches the matching card")
	search.text=""
	search.text_changed.emit("")
	await tap(lobby.deck_button)
	check(lobby.deck_mode=="library" and lobby.overlay.find_children("*","LineEdit",true,false).is_empty(),"My decks opens library, not an empty editor")
	await snap("collection-02-empty-library")
	await tap(find(lobby.overlay,"预组库"))
	await tap(find(lobby.overlay,"喷火龙GX成长"))
	check(lobby.total()==60,"preset opens sixty-card editor")
	lobby.named.text="喷火龙测试"
	await tap(find(lobby.overlay,"保存"))
	check(Store.read(Store.DECKS).lists.has("喷火龙测试"),"save stores named deck")
	check(lobby.deck_mode=="overview","save returns to deck overview")
	await tap(find(lobby.overlay,"设为出战"))
	check(Store.read(Store.DECKS).active=="喷火龙测试","overview sets active deck")
	await snap("collection-03-overview")
	await tap(find(lobby.overlay,"‹ 返回"))
	check(saved_tile(lobby.overlay,"喷火龙测试")!=null,"saved deck is browsable in library")
	await snap("collection-04-library")
	await tap(saved_tile(lobby.overlay,"喷火龙测试"))
	check(lobby.deck_mode=="overview" and lobby.total()==60,"saved tile opens full deck overview")
	var tile:=card_tile(lobby.overlay)
	check(tile.text.is_empty(),"deck cards are thumbnails rather than name/code rows")
	await tap(tile)
	check(not lobby.detail_editable,"overview card inspection cannot accidentally change deck")
	await tap(find(lobby.overlay,"完成"))
	await tap(find(lobby.overlay,"•••"))
	await tap(find(lobby.overlay,"重命名"))
	lobby.named.text="喷火龙改名"
	await tap(find(lobby.overlay,"保存"))
	var stored:=Store.read(Store.DECKS)
	check(stored.lists.has("喷火龙改名") and not stored.lists.has("喷火龙测试"),"rename replaces original key")
	check(stored.active=="喷火龙改名","rename preserves active deck")
	await tap(find(lobby.overlay,"•••"))
	await tap(find(lobby.overlay,"复制牌组"))
	await tap(find(lobby.overlay,"保存"))
	stored=Store.read(Store.DECKS)
	check(stored.lists.size()==2 and stored.active=="喷火龙改名","copy keeps original and active selection")
	await tap(find(lobby.overlay,"‹ 返回"))
	await tap(find(lobby.overlay,"新建"))
	check(lobby.deck_mode=="edit" and lobby.total()==0,"New explicitly opens an empty editor")
	await tap(find(lobby.overlay,"添加卡牌"))
	check(lobby.gallery_editing,"add cards opens card pool in editing context")
	await tap(card_tile(lobby.page))
	var selected: String=str(lobby.matches_list[0].id)
	await tap(find(lobby.overlay,"＋"))
	check(lobby.total()==1,"normal detail plus adds one card")
	await tap(find(lobby.overlay,"完成"))
	await tap(find(lobby.page,"完成"))
	check(lobby.deck_mode=="edit" and lobby.working.get(selected)==1,"return to editor keeps selected card")
	lobby.named.text="单卡草稿"
	await tap(find(lobby.overlay,"保存"))
	check(Store.read(Store.DECKS).lists["单卡草稿"].size()==1,"incomplete draft still saves")
	check(find(lobby.overlay,"设为出战").disabled,"incomplete deck cannot activate")
	# Exercise finger drag on a deck with more unique cards than fit on a phone.
	lobby.working.clear()
	for i in 30: lobby.working[lobby.catalog[i].id]=1
	lobby.edit_deck()
	await settle()
	tile=card_tile(lobby.overlay)
	at=tile.get_global_rect().get_center()
	await swipe(at+Vector2(0,160),at-Vector2(0,80),true)
	check(lobby.gallery_scroll.scroll_vertical>100,"finger drag over deck thumbnails scrolls")
	check(lobby.overlay.find_children("*","SubViewportContainer",true,false).is_empty(),"finger drag does not inspect a card")
	await snap("collection-05-editor-scrolled")
	for c: Dictionary in lobby.catalog:
		if c.sub=="支援者":
			var source_rule:=str(c.rules.rule)
			var data: Dictionary=lobby.template_data(c)
			check(not str(data.rule).contains("只可以使用1张支援者卡"),"supporter display omits shared once-per-turn reminder")
			check(data.attacks.back().name=="","trainer effects have no synthetic Rule heading")
			check(str(c.rules.rule)==source_rule,"source rule text is retained verbatim, including B texts without the reminder")
	lobby.queue_free(); await settle()
	lobby=Lobby.new();root.add_child(lobby);await settle()
	check(lobby.library.lists.size()==3 and lobby.library.active=="喷火龙改名","all decks and active choice survive restart")
	lobby.queue_free();await settle()
	if not failed: print("COLLECTION_TOUCH_PASS checks=",checks)
	quit(1 if failed else 0)

func check_catalog_order(lobby: Control) -> void:
	var ranks:=["宝可梦","训练家","能量"]
	var trainers:=["支援者","宝可梦道具","竞技场","物品"]
	var categories: Array=[]
	var trainer_types: Array=[]
	var names: Array=[]
	for card: Dictionary in lobby.matches_list:
		if categories.is_empty() or categories.back()!=card.kind: categories.append(card.kind)
		if card.kind=="训练家" and (trainer_types.is_empty() or trainer_types.back()!=card.sub): trainer_types.append(card.sub)
		if names.is_empty() or names.back()!=card.name: names.append(card.name)
	check(categories==ranks and trainer_types==trainers,"catalog order follows categories and trainer subtypes")
	for line: Array in [["妙蛙种子","妙蛙草","妙蛙花"],["蛋蛋","阿罗拉 椰蛋树","阿罗拉 椰蛋树GX"],["小火龙","火恐龙","喷火龙","喷火龙GX"]]:
		var start:=names.find(line[0])
		check(start>=0 and names.slice(start,start+line.size())==line,"evolution line stays consecutive: "+str(line))
	check(names.find("蛋蛋")<names.find("小火龙"),"the cross-type evolution line is anchored to the grass-type basic Pokémon")
