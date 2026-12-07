extends SceneTree

const Catalog=preload("res://LaunchCatalog.gd")
const Face=preload("res://LayeredFace.gd")
const Lobby=preload("res://Lobby.gd")
var checked:=0

func check(value: bool,message: String) -> void:
	if not value:
		push_error("GENERATED_ART_FAILED "+message)
		quit(1)
		assert(value,message)
	checked+=1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var manifest: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://generated-art.json"))
	var original: Array=JSON.parse_string(FileAccess.get_file_as_string("res://gallery.json"))
	var b_gallery: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://launch-b.json"))
	original.append_array(b_gallery.gallery)
	var originals: Dictionary={}
	for card: Dictionary in original: originals[card.id]=card
	var lobby:=Lobby.new()
	# Bind template data without starting the application or loading player saves.
	var font: Font=load("res://assets/font.ttf")
	var gallery:=Catalog.gallery()
	var affected:=0
	var specimens: Dictionary={}
	for card: Dictionary in gallery:
		check(not card.has("full_print") and not card.has("collection_print"),"all collection cards use rendered faces: "+str(card.id))
		if not card.has("generated_illustration"): continue
		affected+=1
		var prior: Dictionary=originals[card.id]
		var key: String=prior.get("artwork","b-full-"+str(prior.uid))
		var entry: Dictionary=manifest.artworks[key]
		check(card.uid==prior.uid and card.group==prior.group and card.rules==prior.rules,"printing identity and rules stay unchanged")
		if prior.has("reference"):
			check(card.reference==prior.reference and card.cn_original==prior.cn_original,"both original references stay available")
		else:
			check(FileAccess.file_exists(card.cn_original),"B original printing stays available")
		check(card.full_art and not card.has("full_print"),"selected art uses a complete native template")
		var texture:=preload("res://CardArt.gd").read(card.generated_illustration)
		check(texture!=null and texture.get_size()==Vector2(entry.width,entry.height),"selected image decodes at original dimensions")
		var display:=lobby.template_data(card)
		check(display.full_art and display.artwork_texture!=null,"collection template loads the selected artwork")
		check(not display.attacks.is_empty() or not display.abilities.is_empty(),"generated cards retain live Chinese rules, including special Energy")
		if key in ["sm3-147","sm2-140","sm1-15","sma-SV60","sm3-84","sm3-63","sm3-80","sm2-166"]:
			specimens[key]=display
	var expected:=0
	for entry: Dictionary in manifest.artworks.values(): expected+=entry.printing_ids.size()
	check(affected==expected,"every matching printing receives the selected composition")
	var spec:=Catalog.battle_spec()
	var battle:=0
	for card: Dictionary in spec.cards:
		if not card.get("full_art",false): continue
		battle+=1
		check(card.illustration.contains("-generated-art.bin"),"battle uses the same bundled generated artwork")
	check(battle>100,"battle receives the prepared illustrations")
	lobby.page.free()
	lobby.overlay.free()
	lobby.updater.free()
	lobby.free()
	var args:=OS.get_cmdline_user_args()
	if not args.is_empty():
		root.content_scale_size=Vector2i(1344,940)
		root.size=Vector2i(1344,940)
		var stage:=Control.new()
		root.add_child(stage)
		var index:=0
		for key: String in specimens:
			var face:=Face.new()
			stage.add_child(face)
			face.position=Vector2((index%4)*336,(index/4)*470)
			face.size=Face.FACE
			face.scale=Vector2(.4,.4)
			face.bind(specimens[key],font)
			index+=1
		for frame in 5: await process_frame
		RenderingServer.force_draw(false)
		check(root.get_texture().get_image().save_png(args[0])==OK,"rendered full-card specimen sheet")
	print("GENERATED_ART_RUNTIME_PASS printings=",affected," checks=",checked)
	quit(0)
