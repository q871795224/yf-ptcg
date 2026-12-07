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
	var abomasnow: Dictionary=lobby.by_id["1102"]
	var row:=Button.new()
	lobby.add_child(row)
	lobby.thumbnail(row,abomasnow)
	var thumbnail_view: SubViewport=row.get_child(1)
	var thumbnail_face: Control=thumbnail_view.get_child(0)
	check(thumbnail_face.artwork!=null and not thumbnail_face.move_rows.is_empty(),"Abomasnow thumbnail draws the template over a separate illustration")
	row.queue_free()
	lobby.open_detail(abomasnow)
	await settle()
	var rendered_face: Control=lobby.inspector.layer
	check(rendered_face.artwork.get_width()>=480 and not rendered_face.move_rows.is_empty(),
		"Abomasnow details show the high-resolution illustration with rendered Chinese rules")
	await snap("face-CSM1DC_015")
	var abomasnow_inspect: Control=lobby.overlay.get_node("CardInspect")
	await tap(abomasnow_inspect.original)
	check(lobby.inspector.front.texture.get_size().x>=600 and abomasnow_inspect.original.text=="中文卡面",
		"Abomasnow can show the bundled high-resolution English reference")
	await tap(abomasnow_inspect.original)
	lobby.open_detail(lobby.by_id["456"])
	await settle()
	var gx_face: Control=lobby.inspector.layer
	check(gx_face.art_plate.texture.get_size()==Vector2(512,720) and not gx_face.move_rows.is_empty(),
		"B Leafeon GX uses the selected illustration and live Chinese card text")
	var gx_inspect: Control=lobby.overlay.get_node("CardInspect")
	check(gx_inspect.original.visible and gx_inspect.original.text=="原卡参考","the original printing is available on demand")
	await tap(gx_inspect.original)
	check(lobby.inspector.front.texture==preload("res://CardArt.gd").read("res://print_art/b-collection-456.bin"),
		"the original Chinese printing is bundled for comparison")
	await tap(gx_inspect.original)
	var new_art:={"CSM1aC_113":"sm8-160","CSM1DC_151":"sm9-86","CSM1aC_149":"sm6-111"}
	var battle: Dictionary={}
	for card: Dictionary in preload("res://LaunchCatalog.gd").battle_spec().cards:
		battle[card.set_code+"_"+card.card_index]=card
	check(battle["CSM1DC_015"].illustration==abomasnow.collection_illustration,
		"battle uses the same ordinary B illustration as the collection")
	var samples:=["CSM1cC_012","CSM1bC_143","CSM1cC_076","CSM1cC_178","CSM1cC_199","CSM1DC_249","CSM1cC_139","CSM1cC_184","CSM1bC_181","CSM1aC_004","CSM1aC_168","CSM1aC_190","CSM1bC_189","CSM1cC_212","CSM1DC_144","CSM1cC_114"]+new_art.keys()
	for uid: String in samples:
		for card: Dictionary in lobby.catalog:
			if card.uid!=uid: continue
			lobby.open_detail(card)
			await settle()
			await snap("face-"+uid)
			if new_art.has(uid):
				var key: String=new_art[uid]
				var crop: Texture2D=lobby.inspector.layer.artwork
				check(crop!=null and crop.get_width()>600 and crop.get_height()>370,"rendered Chinese card loads the cropped artwork")
				check(card.reference==key and battle[uid].illustration=="res://print_art/"+key+"-art.bin","catalog and battle use the same matching printing")
			if card.has("full_print"):
				var face: Control=lobby.inspector.layer
				check(face.art_plate.texture==load(card.full_print),"GX and full-art faces retain the exact complete Chinese print")
				check(face.move_rows.is_empty() and face.art_plate.stretch_mode==TextureRect.STRETCH_KEEP_ASPECT_CENTERED,"no extra rule text or cropped illustration")
			elif card.has("generated_illustration"):
				var face: Control=lobby.inspector.layer
				check(face.get_script()==preload("res://LayeredFace.gd"),"generated full compositions use the full-card template")
				check(face.art_plate.texture.get_size().y>face.art_plate.texture.get_size().x,"generated portrait composition is preserved")
				check(not face.move_rows.is_empty(),"generated artwork keeps live Chinese rules")
			if card.name=="高级球" and not card.full_art:
				var face: Control=lobby.inspector.layer
				check(face.move_rows[0].body_only() and not str(face.card.attacks[0].text).contains("任意张物品卡"),"Ultra Ball shows the effect without generic item copy")
			if card.sub=="支援者" and not card.full_art:
				var face: Control=lobby.inspector.layer
				check(face.move_rows.size()==1 and face.move_rows[0].body_only(),"supporter has a single body-only effect")
				check(not str(face.card.attacks[0].text).contains("只可以使用1张"),"rendered supporter hides shared reminder")
			var inspect: Control=lobby.overlay.get_node("CardInspect")
			if card.has("reference"):
				check(inspect.original.visible and inspect.original.text=="英文参考","English toggle is enabled for the existing printing")
				await tap(inspect.original)
				check(inspect.original.text=="中文卡面" and lobby.inspector.front.texture==preload("res://CardArt.gd").read("res://print_art/"+str(card.reference)+".bin"),"local reference displays without downloading")
				await tap(inspect.original)
				check(lobby.inspector.front.texture==lobby.inspector.face_view.get_texture(),"Chinese card face is rendered by the game")
			elif card.has("cn_original"):
				check(inspect.original.visible and inspect.original.text=="原卡参考","Chinese print comparison is available")
			else:
				check(not inspect.original.visible,"printing without an English reference hides the toggle")
			await snap("reference-"+uid)
			break
	# Lillie's ordinary reverse and full-art SR share rules but have different available views.
	lobby.open_detail(lobby.by_id["750"])
	await tap(find(lobby.overlay,"英文参考"))
	await tap(find(lobby.overlay,"›"))
	await tap(find(lobby.overlay,"中文卡面"))
	check(lobby.inspector.layer.art_plate.texture.get_image().get_data()==lobby.print_image(lobby.by_id["612"].artwork+"-art").get_image().get_data(),"changing to the SR uses its selected artwork in the Chinese view")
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
