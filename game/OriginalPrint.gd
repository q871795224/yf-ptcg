extends RefCounted
## Fetch only when the player requests a Chinese print that isn't bundled.
static func switch_label(card: Dictionary, alternate: bool) -> String:
	if card.has("full_print") and not preload("res://CardArt.gd").uses_gx_template(card): return "简中原版" if alternate else "英文参考"
	return "模板" if alternate else "简中原版"

static func show_chinese(host: Control,card: Dictionary,display: Callable,failed: Callable) -> void:
	if card.has("cn_original"):
		display.call(load(card.cn_original))
		return
	var url:=str(card.get("cn_url",""))
	if url.is_empty(): failed.call(); return
	var dir: String=OS.get_cache_dir().path_join("yf-ptcg-originals")
	DirAccess.make_dir_recursive_absolute(dir)
	var path:=dir.path_join(url.sha256_text()+".png")
	var image:=Image.new()
	if FileAccess.file_exists(path) and image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK:
		display.call(ImageTexture.create_from_image(image))
		return
	var request:=HTTPRequest.new()
	request.timeout=7.
	request.body_size_limit=2097152
	host.add_child(request)
	if request.request(url)!=OK:
		request.queue_free()
		failed.call()
		return
	var reply: Array=await request.request_completed
	request.queue_free()
	if reply[0]!=HTTPRequest.RESULT_SUCCESS or reply[1]!=200 or image.load_png_from_buffer(reply[3])!=OK:
		failed.call()
		return
	var output:=FileAccess.open(path,FileAccess.WRITE)
	if output: output.store_buffer(reply[3]); output.close()
	display.call(ImageTexture.create_from_image(image))
