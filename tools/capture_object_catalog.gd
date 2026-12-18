extends SceneTree
## Capture alpha thumbnails from the same cache used by the inventory cards.

const Cache = preload("res://scripts/objects/object_thumbnail_cache.gd")
const Models = preload("res://scripts/objects/object_models.gd")
const CAPTURE_DIR := "user://object_catalog"

var _pending: int = 0
var _failed: bool = false
var _captures: Dictionary = {}


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("The catalog capture needs a graphics display.")
		quit(1)
		return
	var destination: String = ProjectSettings.globalize_path(CAPTURE_DIR)
	if DirAccess.make_dir_recursive_absolute(destination) != OK:
		push_error("Could not create %s" % destination)
		quit(1)
		return
	var cache := Cache.new()
	root.add_child(cache)
	cache.texture_ready.connect(_save)
	for id: String in Models.CATALOG_IDS:
		for restored: bool in [false, true]:
			_pending += 1
			cache.texture_for(id, restored)


func _save(id: String, restored: bool, texture: Texture2D) -> void:
	var image: Image = texture.get_image()
	var name_suffix: String = "_restored.png" if restored else "_damaged.png"
	if image.is_empty() or image.get_used_rect().get_area() < 100 or image.save_png(CAPTURE_DIR.path_join(id + name_suffix)) != OK:
		push_error("Rendered thumbnail could not be saved for %s%s" % [id, name_suffix])
		_failed = true
	_captures[id + name_suffix] = image
	_pending -= 1
	if _pending == 0:
		_save_sheets()
		print("Object catalog capture complete at %s" % ProjectSettings.globalize_path(CAPTURE_DIR))
		quit(1 if _failed else 0)


func _save_sheets() -> void:
	const FAMILIES := ["toys", "electronics", "timepieces", "antiques", "inventions", "relics"]
	for index: int in FAMILIES.size():
		var start: int = index * Models.FAMILY_SIZE
		var names: Array = Models.CATALOG_IDS.slice(start, start + Models.FAMILY_SIZE)
		var keys: Array[String] = []
		for id: String in names:
			keys.append(id + "_restored.png")
		_save_sheet(keys, 5, FAMILIES[index] + "_sheet.png")
	var benchmark: Array[String] = []
	for suffix: String in ["_damaged.png", "_restored.png"]:
		for id: String in ["tin_robot", "wooden_radio", "desk_fan", "golden_clockwork_dragon"]:
			benchmark.append(id + suffix)
	_save_sheet(benchmark, 4, "benchmark_comparison.png")


func _save_sheet(keys: Array[String], columns: int, filename: String) -> void:
	var size: Vector2i = Cache.THUMBNAIL_SIZE
	var rows: int = ceili(float(keys.size()) / float(columns))
	var sheet := Image.create_empty(size.x * columns, size.y * rows, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("#342d2b"))
	for index: int in keys.size():
		var capture: Image = _captures[keys[index]]
		sheet.blend_rect(capture, Rect2i(Vector2i.ZERO, size), Vector2i(index % columns * size.x, index / columns * size.y))
	if sheet.save_png(CAPTURE_DIR.path_join(filename)) != OK:
		push_error("Could not save QA contact sheet %s" % filename)
		_failed = true
