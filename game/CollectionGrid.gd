extends Control
## Only visible rows own rendered card faces, even in the full 604-print catalog.
const COLUMNS := 3
const ROW_HEIGHT := 231
var records: Array = []
var builder: Callable
var scroll: ScrollContainer
var tiles: Dictionary = {}

func configure(container: ScrollContainer, values: Array, create_tile: Callable) -> void:
	scroll = container
	records = values
	builder = create_tile
	custom_minimum_size = Vector2(512, ceili(records.size()/3.0)*ROW_HEIGHT)
	scroll.get_v_scroll_bar().value_changed.connect(func(_v): refresh())
	resized.connect(refresh)
	call_deferred("refresh")

func refresh() -> void:
	if not is_inside_tree() or not is_instance_valid(scroll): return
	var first := maxi(0, floori(scroll.scroll_vertical/float(ROW_HEIGHT))-1)*COLUMNS
	var last := mini(records.size(), (ceili((scroll.scroll_vertical+scroll.size.y)/ROW_HEIGHT)+1)*COLUMNS)
	for index: int in tiles.keys():
		if index < first or index >= last:
			var tile: Control = tiles[index]
			remove_child(tile)
			tile.queue_free()
			tiles.erase(index)
	for index in range(first,last):
		if tiles.has(index): continue
		var tile: Control = builder.call(records[index])
		add_child(tile)
		tile.position = Vector2((index%COLUMNS)*172, floori(index/3.0)*ROW_HEIGHT)
		tiles[index] = tile
