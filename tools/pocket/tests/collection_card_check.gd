extends "standard_a_touch_check.gd"

func snap(name: String) -> void:
	# The portrait scene composites a card viewport into a 3D viewport and then into the window.
	if DisplayServer.get_name()!="headless":
		for i in 3: RenderingServer.force_draw(false)
	await super.snap(name)

func run() -> void:
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	var lobby:=Lobby.new()
	root.add_child(lobby)
	lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lobby.gallery()
	await settle()
	var samples:=["CSM1cC_076","CSM1cC_178","CSM1cC_199","CSM1DC_249","CSM1cC_139","CSM1cC_184","CSM1bC_181","CSM1aC_004","CSM1aC_168","CSM1aC_190","CSM1bC_189"]
	for uid: String in samples:
		for card: Dictionary in lobby.catalog:
			if card.uid!=uid: continue
			lobby.open_detail(card)
			await settle()
			await snap("face-"+uid)
			if card.name=="沙奈朵GX" and card.rarity!="RR":
				var face: Control=lobby.inspector.layer
				check(face.art_plate.texture.resource_path==card.full_print and face.move_rows.is_empty(),"complete uncropped Chinese Gardevoir print")
			if card.rarity=="RR":
				var live: Control=lobby.inspector.layer
				check(live.move_rows.size()>0 and live.surface.get_shader_parameter("art_bottom")>0.,"RR has live rules and foil window")
			if card.name=="高级球":
				var face: Control=lobby.inspector.layer
				check(face.move_rows[0].body_only() and not str(face.card.attacks[0].text).contains("任意张物品卡"),"Ultra Ball shows the effect without generic item copy")
			if card.sub=="支援者":
				var face: Control=lobby.inspector.layer
				check(face.move_rows.size()==1 and face.move_rows[0].body_only(),"supporter has a single body-only effect")
				check(not str(face.card.attacks[0].text).contains("只可以使用1张"),"rendered supporter hides shared reminder")
			lobby.original=true
			lobby.card_detail(card)
			await settle()
			await snap("reference-"+uid)
			break
	for c: Dictionary in lobby.catalog:
		if c.sub!="宝可梦道具": continue
		var record:=preload("res://LayeredFace.gd").display_record(lobby.template_data(c))
		check(record.tag=="道具" and "任意张物品卡" not in str(record.attacks),"tool tag and shared reminder for every print")
	var reverse_types: Dictionary={}
	for card: Dictionary in lobby.catalog:
		if not card.reverse or card.kind!="宝可梦" or reverse_types.has(card.element): continue
		reverse_types[card.element]=true
		lobby.open_detail(card)
		await settle()
		var face: Control=lobby.inspector.layer
		check(face.surface.get_shader_parameter("reverse_print")==true,"reverse finish for "+card.element)
		await snap("reverse-"+str(card.rules.energy_type))
		if DisplayServer.get_name()!="headless":
			check(lobby.inspector.view.get_texture().get_image().get_pixel(220,320).a>.9,"visible reverse card "+card.element)
	check(reverse_types.size()==11,"all eleven reverse affinities rendered")
	lobby.queue_free();await settle()
	if not failed: print("COLLECTION_CARD_PASS checks=",checks)
	quit(1 if failed else 0)
