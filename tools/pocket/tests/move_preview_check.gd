extends "standard_a_touch_check.gd"

const Preview=preload("res://MovePreviewBoard.gd")

func run() -> void:
	create_timer(40).timeout.connect(func(): push_error("MOVE_PREVIEW_TIMEOUT"); quit(1))
	check(OS.get_user_data_dir().contains("yf-ptcg-a-theme-test"),"isolated preview test")
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	var saved_battle:=FileAccess.get_file_as_bytes(Store.BATTLE) if FileAccess.file_exists(Store.BATTLE) else PackedByteArray()
	var had_save:=FileAccess.file_exists(Store.BATTLE)
	var lobby:=Lobby.new()
	root.add_child(lobby)
	lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await settle()
	await tap(find(lobby.page,"卡牌图鉴"))
	var search: LineEdit=lobby.page.find_children("*","LineEdit",true,false)[0]
	search.text="锹农炮虫GX"
	search.text_changed.emit(search.text)
	await settle()
	var tile: Button
	for candidate: Button in lobby.page.find_children("*","Button",true,false):
		if candidate.has_meta("card_id") and candidate.tooltip_text=="锹农炮虫GX":
			tile=candidate
			break
	check(tile!=null,"Vikavolt GX is in the collection")
	await tap(tile)
	await snap("move-preview-01-card")
	await tap(find(lobby.overlay,"试放招式"))
	for child in lobby.get_children():
		if child is Preview: board=child
	check(is_instance_valid(board) and not lobby.overlay.visible,"starts the preview board from the selected card")
	check(board.selected_card.name=="锹农炮虫GX" and board.active_target.get_card_data().hp==250,"selected attacker and neutral target")
	check(not board.game.persistent and board.game.native==null,"fixture has no persistence or native replay")
	await snap("move-preview-02-board")
	for attempt in 2:
		await tap(find(board.hud,"超电磁炮"))
		var last_frame:=-1
		var advanced:=false
		for i in 120:
			for sprite: Sprite2D in board.hud.find_children("*","Sprite2D",true,false):
				if sprite.texture==Preview.RAILGUN and sprite.frame!=last_frame:
					last_frame=sprite.frame
					advanced=last_frame>=15
			if advanced: break
			await create_timer(.03).timeout
		check(advanced,"railgun sprite reaches the hit frame")
		if attempt==0: await snap("move-preview-03-railgun")
		await wait_idle()
		check(board.active_target.damage_counters==180 and board.remaining_hp(board.active_target)==70,"every playback resets and presents 180 damage")
		check(board.game.gsm.game_state.current_player_index==0 and board.game.journal.is_empty(),"no turn or journal changes")
	await tap(find(board.hud,"充电光束"))
	await wait_idle()
	check(board.active_target.damage_counters==50,"another attack uses the standard presentation with printed damage")
	await tap(find(board.hud,"返回"))
	check(lobby.overlay.visible and is_instance_valid(find(lobby.overlay,"试放招式")),"returns to the same card detail")
	check(FileAccess.file_exists(Store.BATTLE)==had_save,"battle save existence unchanged")
	if had_save: check(FileAccess.get_file_as_bytes(Store.BATTLE)==saved_battle,"existing battle save contents unchanged")
	await tap(find(lobby.overlay,"完成"))
	check(lobby.page.visible and search.text=="锹农炮虫GX","collection search survives preview")
	print("MOVE_PREVIEW_OK ",checks)
	quit(0)
