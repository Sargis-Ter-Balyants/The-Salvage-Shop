extends SceneTree
## Standalone room verification and screenshots. Lives outside gameplay resources.

const SCENE := preload("res://scenes/workshop/workshop.tscn")

var _room: WorkshopView
var _output := "user://workshop_qa"
var _failures := 0

func _initialize() -> void:
	_work.call_deferred()

func _work() -> void:
	var args := OS.get_cmdline_user_args()
	var out_index := args.find("--out")
	if out_index >= 0 and out_index + 1 < args.size():
		_output = args[out_index + 1]
	_room = SCENE.instantiate() as WorkshopView
	root.add_child(_room)
	if args.has("--check"):
		_verify_workshop()
		quit(1 if _failures else 0)
		return
	assert(DisplayServer.get_name() != "headless", "Run the visual fixture with a rendered display, or pass --check.")
	var destination := ProjectSettings.globalize_path(_output)
	var result := DirAccess.make_dir_recursive_absolute(destination)
	if result != OK:
		push_error("Could not create visual QA output directory at %s (%d)." % [destination, result])
		quit(1)
		return
	print("Workshop QA captures at ", destination)
	await _capture("workshop-opening")
	_room.focus_restoration(true, true)
	var model := ObjectModels.build("tin_robot")
	_room.restoration_mount.add_child(model)
	await _capture("workshop-restoration")
	model.queue_free()
	_room.focus_restoration(false, true)
	var gallery: Array[String] = []
	for index: int in range(24):
		gallery.append(ObjectModels.CATALOG_IDS[index % ObjectModels.CATALOG_IDS.size()])
	if "grandfathers_final_invention" in ObjectModels.CATALOG_IDS:
		gallery[23] = "grandfathers_final_invention"
	for stage: int in range(2, 6):
		_room.set_progression(stage)
		_room.set_displayed(gallery.slice(0, 4 + (stage - 1) * 2 if stage < 5 else 24))
		await _capture("workshop-stage-%d" % stage)
	_room.set_preferences(true, false, 0.65)
	_room.set_rain(true)
	await _capture("workshop-evening-rain")
	quit(1 if _failures else 0)

func _verify_workshop() -> void:
	_check(_room.camera.current, "Workshop camera active")
	_check(_room.restoration_mount.is_inside_tree(), "Restoration mount active")
	for zone: String in WorkshopView.ZONES:
		var box: AABB = WorkshopView.ZONES[zone]
		var shown_at := _room.camera.unproject_position(box.get_center())
		_check(_room.pick_zone(shown_at) == zone, "Reachable physical station %s" % zone)
	for stage: int in range(1, 6):
		var upgrades := {"display_shelves": 3}
		if stage >= 3:
			upgrades["glass_exhibition_cases"] = 3
		_room.set_progression(stage, upgrades)
		var capacity := mini(24, 4 + (stage - 1) * 2 + 6 + (9 if stage >= 3 else 0))
		_check(_room._display_slots.size() >= capacity, "Physical display positions for stage %d" % stage)
	_room.set_displayed(["tin_robot", "", "wooden_radio"])
	_check(_room._display_models.get_child_count() > 0, "Displayed assets register drawable meshes")
	_room.focus_restoration(true, true)
	_check(_room.pick_zone(Vector2(640, 360)).is_empty(), "Restoration suppresses workshop clicks")
	var point := _room.camera.unproject_position(_room.restoration_mount.global_position + Vector3.UP * 0.72)
	_check(point.distance_to(root.get_visible_rect().get_center()) < 1.0, "Inspection presentation centered")
	_room.set_preferences(true, true, 0.72)
	_room.set_rain(true)
	_check(not _room._rain.visible and not _room._dust.visible, "Reduced effects suppress weather particles")
	print("Workshop geometry checks: %d failures" % _failures)

func _capture(tag: String) -> void:
	for index: int in range(8):
		await RenderingServer.frame_post_draw
	var started := Time.get_ticks_usec()
	for index: int in range(45):
		await RenderingServer.frame_post_draw
	var average_ms := (Time.get_ticks_usec() - started) / 45_000.0
	var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var primitives := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var video_bytes := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)
	print("%s | %.2f ms/frame | %d draws | %d primitives | %.1f MiB video | %d nodes" %
		[tag, average_ms, draws, primitives, video_bytes / 1048576.0, get_node_count()])
	var image := root.get_texture().get_image()
	var saved := image != null and image.save_png(_output.path_join(tag + ".png")) == OK
	_check(saved, "Write %s" % tag)

func _check(condition: bool, description: String) -> void:
	if not condition:
		_failures += 1
		push_error(description)
