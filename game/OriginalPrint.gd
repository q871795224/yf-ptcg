extends RefCounted
## Fetch only when the player requests a Chinese print that isn't bundled.
static func show_chinese(host: Control,uid: String,display: Callable,failed: Callable) -> void:
	var parts:=uid.rsplit("_",true,1)
	if parts.size()!=2: failed.call(); return
	var dir: String=OS.get_cache_dir().path_join("yf-ptcg-originals")
	DirAccess.make_dir_recursive_absolute(dir)
	var path:=dir.path_join(uid+".png")
	var image:=Image.new()
	if FileAccess.file_exists(path) and image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK:
		display.call(ImageTexture.create_from_image(image))
		return
	var request:=HTTPRequest.new()
	request.timeout=7.
	request.body_size_limit=2097152
	host.add_child(request)
	var url:="https://tcg.mik.moe/static/img/%s/%s.png"%[parts[0].uri_encode(),parts[1].uri_encode()]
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
