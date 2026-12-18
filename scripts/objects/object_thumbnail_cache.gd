class_name ObjectThumbnailCache
extends Node
## One reusable, transparent studio renders at most one thumbnail per frame.

signal texture_ready(id: String, restored: bool, texture: Texture2D)

const Models = preload("res://scripts/objects/object_models.gd")
const THUMBNAIL_SIZE := Vector2i(256, 220)

var _textures: Dictionary = {}
var _queued: Dictionary = {}
var _queue: Array[Vector2i] = []
var _studio: SubViewport
var _stage: Node3D
var _camera: Camera3D
var _rendering: bool = false


func texture_for(id: String, restored: bool = true) -> Texture2D:
	var index := Models.CATALOG_IDS.find(id)
	if index == -1:
		return null
	var key := Vector2i(index, int(restored))
	if _textures.has(key):
		return _textures[key]
	if DisplayServer.get_name() == "headless" or _queued.has(key):
		return null
	_queued[key] = true
	_queue.append(key)
	if not _rendering:
		_render_next.call_deferred()
	return null


func _render_next() -> void:
	if _rendering or _queue.is_empty() or not is_inside_tree():
		return
	_rendering = true
	if _studio == null:
		_prepare_studio()
	while not _queue.is_empty() and is_inside_tree():
		var key: Vector2i = _queue.pop_front()
		var id: String = Models.CATALOG_IDS[key.x]
		var restored: bool = key.y == 1
		var model := Models.build(id, restored)
		Models.set_animation(model, false)
		_stage.add_child(model)
		var dimensions: Vector3 = model.get_meta("dimensions")
		var center := Vector3(0, dimensions.y * 0.50, 0)
		_camera.position = center + Vector3(2.5, 1.5, 4.1)
		_camera.look_at(center)
		_camera.size = _fit_view(dimensions)
		_studio.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		if not is_instance_valid(model):
			return
		var snapshot := _studio.get_texture().get_image()
		model.free()
		_queued.erase(key)
		if not snapshot.is_empty():
			var texture := ImageTexture.create_from_image(snapshot)
			_textures[key] = texture
			texture_ready.emit(id, restored, texture)
	_rendering = false


func _prepare_studio() -> void:
	_studio = SubViewport.new()
	_studio.name = &"ThumbnailStudio"
	_studio.size = THUMBNAIL_SIZE
	_studio.own_world_3d = true
	_studio.transparent_bg = true
	_studio.msaa_3d = Viewport.MSAA_2X
	_studio.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_studio)
	_stage = Node3D.new()
	_studio.add_child(_stage)
	var studio_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_CLEAR_COLOR
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#e6decb")
	environment.ambient_light_energy = 0.86
	studio_env.environment = environment
	_stage.add_child(studio_env)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-37, -32, -10)
	key.light_color = Color("#ffecd1")
	key.light_energy = 1.88
	_stage.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-25, 151, 0)
	fill.light_color = Color("#aecdd1")
	fill.light_energy = 0.53
	_stage.add_child(fill)
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.current = true
	_stage.add_child(_camera)


func _fit_view(dimensions: Vector3) -> float:
	var right: Vector3 = _camera.global_basis.x.abs()
	var up: Vector3 = _camera.global_basis.y.abs()
	var aspect_ratio: float = float(THUMBNAIL_SIZE.x) / float(THUMBNAIL_SIZE.y)
	var extent: float = maxf(up.dot(dimensions), right.dot(dimensions) / aspect_ratio)
	return extent * 1.10
