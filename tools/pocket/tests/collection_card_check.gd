extends "standard_a_touch_check.gd"

func run() -> void:
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	var lobby:=Lobby.new()
	root.add_child(lobby)
	lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lobby.gallery()
	await settle()
	var samples:=["CSM1cC_139","CSM1cC_184","CSM1bC_181","CSM1aC_004","CSM1aC_168","CSM1aC_190","CSM1bC_189"]
	for uid: String in samples:
		for card: Dictionary in lobby.catalog:
			if card.uid!=uid: continue
			lobby.open_detail(card)
			await settle()
			await snap("face-"+uid)
			if card.sub=="支援者":
				var face: Control=lobby.inspector.layer
				check(face.move_rows.size()==1 and face.move_rows[0].body_only(),"supporter has a single body-only effect")
				check(not str(face.card.attacks[0].text).contains("只可以使用1张"),"rendered supporter hides shared reminder")
			lobby.original=true
			lobby.card_detail(card)
			await settle()
			await snap("reference-"+uid)
			break
	lobby.queue_free();await settle()
	if not failed: print("COLLECTION_CARD_PASS checks=",checks)
	quit(1 if failed else 0)
