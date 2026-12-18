extends SceneTree
## Renders the five original location illustrations from authored miniature sets.

const IDS := ["garage", "flea", "warehouse", "auction", "estate"]
const WIDTH := 480
const HEIGHT := 152

var _view: SubViewport

func _initialize() -> void:
	_capture_all.call_deferred()

func _capture_all() -> void:
	_view = SubViewport.new()
	_view.size = Vector2i(WIDTH, HEIGHT)
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_view.own_world_3d = true
	_view.msaa_3d = Viewport.MSAA_4X
	root.add_child(_view)
	var builder := preload("res://scripts/workshop/location_miniatures.gd").new()
	for id: String in IDS:
		var scene: Node3D = builder.build(id)
		_view.add_child(scene)
		for index: int in range(7):
			await RenderingServer.frame_post_draw
		var image := _view.get_texture().get_image()
		var path := "res://assets/ui/sourcing/%s.png" % id
		if image == null or image.save_png(path) != OK:
			push_error("Could not write " + path)
			quit(1)
			return
		print(path)
		_view.remove_child(scene)
		scene.queue_free()
	quit()
