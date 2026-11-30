extends RefCounted
## Runtime battle faces reuse the gallery's compact, already bundled WebP illustrations.
static var images: Dictionary = {}

static func read(path: String) -> Texture2D:
	if not path.ends_with(".bin"): return load(path)
	if not images.has(path):
		var decoded := Image.new()
		if decoded.load_webp_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
			push_error("Cannot read card illustration " + path)
			return null
		images[path]=ImageTexture.create_from_image(decoded)
	return images[path]
