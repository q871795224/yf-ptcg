extends RefCounted
## Runtime battle faces reuse the gallery's compact, already bundled WebP illustrations.
static var images: Dictionary = {}

static func uses_gx_template(value: Dictionary) -> bool:
	return str(value.get("name","")).ends_with("GX") and value.get("rarity","") in ["RR","无标记"]

## Ordinary GX prints have a clean illustration above the first move. Keep
## their Chinese text native-resolution, just like the other framed cards.
## Full-art SR/SSR/UR prints retain their existing complete-print presentation.
static func template_record(value: Dictionary) -> Dictionary:
	if not uses_gx_template(value) or not value.has("full_print"): return value
	var reference: String=value.get("reference","")
	if reference.is_empty(): return value
	var source:=read(reference)
	if source==null: return value
	var result:=value.duplicate(true)
	var art:=AtlasTexture.new()
	art.atlas=source
	# Stay below the evolution tab and above the first attack's printed text.
	var bottom:=float(value.get("template_art_bottom",.408))
	var height:=source.get_height()*(bottom-.17)
	height=minf(height,source.get_width()*.78*473./764.)
	var width:=minf(source.get_width()*.78,height*764./473.)
	art.region=Rect2(Vector2(source.get_width()*.17,source.get_height()*.17),Vector2(width,height))
	result.erase("full_print")
	result.erase("foil_relief")
	result.artwork_texture=art
	return result

static func read(path: String) -> Texture2D:
	if not path.ends_with(".bin"): return load(path)
	if not images.has(path):
		var decoded := Image.new()
		if decoded.load_webp_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
			push_error("Cannot read card illustration " + path)
			return null
		images[path]=ImageTexture.create_from_image(decoded)
	return images[path]
