class_name WorkshopView
extends Node3D
## Interior, physical navigation and restoration camera shared by all shop stages.

signal zone_activated(zone: String)

const MODEL_PATH := "res://scripts/objects/object_models.gd"
const BENCH_ORIGIN := Vector3(0.0, 0.0, 0.25)
const BENCH_MOUNT := BENCH_ORIGIN + Vector3(0.25, 1.312, -0.035)
const HOME_TARGET := Vector3(0.0, 1.79, -0.14)
const HOME_SIZE := 10.98
const BENCH_SIZE := 3.35
const MUSEUM_EXHIBIT := Vector3(-2.39, 0.05, 2.86)
const INHERITANCE := "grandfathers_final_invention"
const ZONES := {
	"bench": AABB(Vector3(-1.8, 0.46, -0.63), Vector3(3.65, 1.56, 1.82)),
	"inventory": AABB(Vector3(-4.88, 0.07, 0.23), Vector3(2.05, 1.39, 1.73)),
	"display": AABB(Vector3(3.10, 0.31, -4.06), Vector3(2.86, 3.38, 1.15)),
	"upgrades": AABB(Vector3(-5.83, 0.68, -3.66), Vector3(1.23, 2.83, 1.72)),
	"orders": AABB(Vector3(3.28, 0.2, 0.35), Vector3(2.24, 1.37, 1.35)),
	"sourcing": AABB(Vector3(0.65, 0.8, -4.23), Vector3(2.05, 2.63, 0.66)),
	"research": AABB(Vector3(-3.3, 0.5, -3.51), Vector3(2.06, 1.56, 1.27)),
}
const ZONE_NAMES := {
	"bench": "Workbench", "inventory": "Salvage", "display": "Collection",
	"upgrades": "Upgrades", "orders": "Orders", "sourcing": "Sourcing map", "research": "Research",
}

var camera: Camera3D
var restoration_mount: Node3D
var zone_input_enabled := true
var _stage := 1
var _upgrades: Dictionary = {}
var _display_ids: Array = []
var _display_slots: Array[Transform3D] = []
var _display_sizes: Array[float] = []
var _cabinet_zones: Array[AABB] = []
var _display_models: Node3D
var _bench_props: Node3D
var _bench_robot: Node3D
var _interior: Node3D
var _weather: Node3D
var _daylight: DirectionalLight3D
var _fill: DirectionalLight3D
var _bench_light: SpotLight3D
var _env: Environment
var _geometry := WorkshopGeometry.new()
var _dressing := WorkshopDressing.new(_geometry)
var _shell := WorkshopShell.new(_geometry, _dressing)
var _clock_minute: Node3D
var _clock_hour: Node3D
var _fan: Node3D
var _machine: Node3D
var _ghost: Label3D
var _indicators: Node3D
var _leaves: Array[Node3D] = []
var _dust: MultiMeshInstance3D
var _dust_seed: Array[Vector3] = []
var _rain: MultiMeshInstance3D
var _showers := false
var _reduced_motion := false
var _reduced_effects := false
var _shadows := true
var _time_of_day := 0.25
var _display_decor := false
var _focused := false
var _zoom := 1.0
var _home_zoom := 1.0
var _home_yaw := 0.43
var _pointer_down := Vector2.INF
var _touch := -1
var _view_tween: Tween
var _elapsed := 0.0
var _hover_clock := 0.0
var _hovered_volume := AABB()
var _day_base := 1.0

func _ready() -> void:
	_setup_scene()
	_build_workshop()
	get_viewport().size_changed.connect(_resize_framing)
	focus_restoration(_focused, true)

func set_progression(stage: int, upgrades: Dictionary = {}) -> void:
	var next := clampi(stage, 1, 5)
	if next == _stage and _upgrades == upgrades:
		return
	_stage = next
	_upgrades = upgrades.duplicate(true)
	if is_node_ready():
		_build_workshop()

func set_displayed(object_ids: Array) -> void:
	if _display_ids == object_ids and _display_models != null:
		return
	_display_ids = object_ids.duplicate()
	if is_node_ready():
		_rebuild_display()

func set_collection_decoration(enabled: bool) -> void:
	if _display_decor == enabled:
		return
	_display_decor = enabled
	if is_node_ready():
		_build_workshop()

func set_preferences(reduced_motion: bool, reduced_effects: bool, time_of_day: float = 0.25) -> void:
	_reduced_motion = reduced_motion
	_reduced_effects = reduced_effects
	_time_of_day = fposmod(time_of_day, 1.0)
	if is_node_ready():
		_update_ambience()
		_set_model_motion()

func set_shadows(enabled: bool) -> void:
	_shadows = enabled
	if is_instance_valid(_daylight):
		_daylight.shadow_enabled = enabled

func set_rain(enabled: bool) -> void:
	_showers = enabled
	if is_instance_valid(_rain):
		_rain.visible = enabled and not _reduced_effects
		_update_ambience()

func focus_restoration(enabled: bool, immediate: bool = false) -> void:
	_focused = enabled
	if not is_instance_valid(camera):
		return
	_bench_props.visible = not _focused
	_bench_light.light_energy = 2.15 if _focused else 0.70
	_ghost.hide()
	_aim_camera(immediate)

func set_restoration_zoom(factor: float) -> void:
	_zoom = clampf(factor, 0.80, 1.5)
	if _focused:
		_aim_camera()

func pick_zone(screen_position: Vector2) -> String:
	if _focused or not zone_input_enabled or not is_instance_valid(camera):
		return ""
	var start := camera.project_ray_origin(screen_position)
	var end := start + camera.project_ray_normal(screen_position) * 35.0
	var best := 35.0
	var found := ""
	for key: String in ZONES:
		var volumes: Array = _cabinet_zones if key == "display" else [ZONES[key]]
		for volume: AABB in volumes:
			var hit: Variant = volume.intersects_segment(to_local(start), to_local(end))
			if not hit is Vector3:
				continue
			var distance := to_global(hit).distance_to(start)
			if distance < best:
				best = distance
				found = key
				_hovered_volume = volume
	return found

func _setup_scene() -> void:
	_env = Environment.new()
	_env.background_mode = Environment.BG_COLOR
	_env.background_color = Color("263744")
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color("bdc9b4")
	_env.ambient_light_energy = 0.59
	_env.tonemap_mode = Environment.TONE_MAPPER_AGX
	_env.tonemap_exposure = 1.02
	var atmosphere := WorldEnvironment.new()
	atmosphere.environment = _env
	add_child(atmosphere)
	_daylight = DirectionalLight3D.new()
	_daylight.rotation_degrees = Vector3(-56, -136, 0)
	_daylight.light_color = Color("ffdaa7")
	_daylight.light_energy = 1.75
	_daylight.light_angular_distance = 4.0
	_daylight.shadow_blur = 2.1
	_daylight.shadow_enabled = _shadows
	_daylight.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_daylight.directional_shadow_max_distance = 23.0
	_daylight.shadow_bias = 0.056
	_daylight.shadow_normal_bias = 0.65
	add_child(_daylight)
	_fill = DirectionalLight3D.new()
	_fill.light_color = Color("a7c5d4")
	_fill.light_energy = 0.45
	_fill.rotation_degrees = Vector3(-38, 30, 0)
	add_child(_fill)
	_bench_light = SpotLight3D.new()
	_bench_light.light_color = Color("ffe1a4")
	_bench_light.spot_angle = 38.0
	_bench_light.spot_range = 5.5
	_bench_light.spot_angle_attenuation = 0.41
	_bench_light.position = BENCH_ORIGIN + Vector3(-1.04, 3.40, 2.20)
	add_child(_bench_light)
	_bench_light.look_at(to_global(BENCH_MOUNT + Vector3(0, 0.61, 0)))
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	camera.near = 0.05
	camera.far = 95.0
	camera.current = true
	add_child(camera)
	restoration_mount = _geometry.group(self, BENCH_MOUNT)
	restoration_mount.name = "RestorationMount"
	_display_models = _geometry.group(self, Vector3.ZERO)
	_bench_props = _geometry.group(self, BENCH_MOUNT)
	_weather = _geometry.group(self, Vector3.ZERO)
	_indicators = _geometry.group(self, Vector3.ZERO)
	_ghost = _geometry.label(_indicators, "", Vector3.ZERO, 0.22, "fff0c9")
	_ghost.shaded = false
	_ghost.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_ghost.alpha_cut = Label3D.ALPHA_CUT_DISABLED
	_ghost.outline_size = 12
	_ghost.outline_modulate = Color("34251e")
	_ghost.no_depth_test = true
	_ghost.hide()
	_setup_weather()

func _build_workshop() -> void:
	if is_instance_valid(_interior):
		remove_child(_interior)
		_interior.queue_free()
	_interior = _geometry.group(self, Vector3.ZERO)
	_interior.name = "Interior"
	_display_slots.clear()
	_display_sizes.clear()
	_cabinet_zones.clear()
	_leaves.clear()
	_machine = null
	_geometry.batch(_interior)
	_shell.room(_interior, _stage)
	_shell.window(_geometry.group(_interior, Vector3(-2.34, 2.95, -4.24)), _stage)
	_shell.door(_geometry.group(_interior, Vector3(1.78, 0.03, -4.12)), _stage)
	_shell.rack(_geometry.group(_interior, Vector3(-5.71, 0.07, -2.73), Vector3(0, 90, 0)), _stage)
	_shell.tool_wall(_geometry.group(_interior, Vector3(-5.78, 3.12, 0.18), Vector3(0, 90, 0)))
	_shell.photo(_geometry.group(_interior, Vector3(-5.77, 3.22, 1.68), Vector3(0, 90, 0)), "THE OPENING", -5.0)
	_shell.blueprint(_geometry.group(_interior, Vector3(-5.77, 3.35, -0.89), Vector3(0, 90, 0)), "HOUR DRIVE", Vector2(0.87, 0.66))
	_shell.photo(_geometry.group(_interior, Vector3(0.17, 2.26, -4.19)), "ELI & ADA", -3.0)
	_shell.blueprint(_geometry.group(_interior, Vector3(-4.04, 2.83, -4.16)), "LOT 03 / ENGINE", Vector2(0.85, 0.61))
	_shell.writing_desk(_geometry.group(_interior, Vector3(-2.23, 0.05, -3.12)), _stage)
	_shell.counter(_geometry.group(_interior, Vector3(4.31, 0.05, 0.73), Vector3(0, -4, 0)), _stage)
	_dressing.bench(_geometry.group(_interior, BENCH_ORIGIN), _stage, _upgrades)
	_dressing.desk_lamp(_geometry.group(_interior, BENCH_ORIGIN + Vector3(-1.60, 1.27, -0.51)),
		_stage > 2 or int(_upgrades.get("adjustable_lighting", 0)) > 0)
	_dressing.stool(_geometry.group(_interior, Vector3(1.03, 0.055, 1.93)))
	_dressing.crate(_interior, Vector3(-3.98, 0.06, 0.91), Vector3(1.38, 0.72, 1.03), 7.0, "SALVAGE")
	_dressing.crate(_interior, Vector3(-3.88, 0.76, 0.87), Vector3(1.12, 0.50, 0.86), -6.0, "VALE & CO.")
	_dressing.crate(_interior, Vector3(-4.70, 0.06, 2.21), Vector3(0.91, 0.48, 0.88), -10.0, "NO. 09")
	if _stage >= 2 or _owns("salvage_shelves"):
		_dressing.crate(_interior, Vector3(-5.18, 0.06, 0.63), Vector3(0.84, 0.53, 0.76), 3.0, "TOOLS")
	var cabinet_rows := 3 if _stage >= 3 else 2
	var case_stage := maxi(_stage, 3) if _owns("glass_exhibition_cases") else _stage
	_cabinet(Vector3(4.38, 0.055, -3.62), 2.74, 3.53 if _stage >= 3 else 2.61, cabinet_rows, 3, case_stage)
	if _stage >= 2 or _owns("display_shelves"):
		_cabinet(Vector3(-5.29, 0.05, 1.16), 2.47, 2.28, 2, 3, case_stage, 90)
	if _stage >= 3:
		_cabinet(Vector3(-0.36, 0.05, -3.65), 1.4, 2.57, 3, 2, case_stage)
		_cabinet(Vector3(-4.22, 0.05, -3.64), 1.53, 1.55, 1, 3, case_stage)
	if _stage >= 4:
		_shell.writing_desk(_geometry.group(_interior, Vector3(4.63, 0.05, 3.01), Vector3(0, -11, 0)), _stage)
	if _stage >= 5:
		_exhibit_station(_geometry.group(_interior, MUSEUM_EXHIBIT))
		_cabinet_zones.append(AABB(MUSEUM_EXHIBIT + Vector3(-0.7, 0.1, -0.7), Vector3(1.4, 2.2, 1.4)))
	_place_stage_details()
	_make_umbra()
	_make_night_fixtures()
	var clock := _geometry.group(_interior, Vector3(0.12, 3.55, -4.18))
	_dressing.clock_body(clock)
	var fan_stand := _geometry.group(_interior, Vector3(3.87, 1.26, 0.65), Vector3(0, -10, 0))
	_dressing.fan_body(fan_stand)
	var back_pot := _geometry.group(_interior, Vector3(-3.52, 1.98, -3.83))
	_dressing.plant_pot(back_pot, 0.58)
	var front_pot := _geometry.group(_interior, Vector3(5.79, 0.06, 2.30))
	_dressing.plant_pot(front_pot, 0.99)
	_geometry.finish()
	if _stage >= 5:
		_museum_lighting()
	_clock_minute = _geometry.group(clock, Vector3(0, 0, 0.118))
	_clock_hour = _geometry.group(clock, Vector3(0, 0, 0.128))
	_geometry.bevel_box(_clock_minute, Vector3(0, 0.115, 0), Vector3(0.029, 0.328, 0.016), _dressing.iron, 0.006)
	_geometry.bevel_box(_clock_hour, Vector3(0, 0.091, 0), Vector3(0.048, 0.25, 0.019), _dressing.rust, 0.006)
	_geometry.cylinder(clock, Vector3(0, 0, 0.15), 0.045, 0.024, _dressing.brass, Vector3(90, 0, 0))
	_fan = _geometry.group(fan_stand, Vector3(0, 0.51, 0.026))
	_geometry.batch(_fan)
	_dressing.fan_blades(_fan)
	_geometry.finish()
	_sway_plant(back_pot, 0.58, 9)
	_sway_plant(front_pot, 0.99, 23)
	if _stage >= 4 or _owns("mechanical_assistant"):
		_make_assistant()
	_add_sunbeams()
	_rebuild_display()
	_rebuild_bench_props()
	_update_ambience()

func _cabinet(at: Vector3, width: float, height: float, rows: int, columns: int, glass_stage: int,
		yaw: float = 0.0) -> void:
	var stand := _geometry.group(_interior, at, Vector3(0, yaw, 0))
	var first := _display_slots.size()
	_dressing.cabinet(stand, width, height, glass_stage, _display_slots, rows, columns)
	var local_bounds := AABB(Vector3(-width * 0.53, 0.18, -0.47), Vector3(width * 1.06, height, 1.07))
	_cabinet_zones.append(stand.transform * local_bounds)
	var width_scale := (width / float(columns) - 0.10) / 1.68
	var height_scale := ((height - 0.65) / float(rows) - 0.13) / 1.68
	for index: int in range(first, _display_slots.size()):
		_display_sizes.append(minf(width_scale, height_scale))

func _owns(key: String) -> bool:
	return int(_upgrades.get(key, 0)) > 0

func _place_stage_details() -> void:
	if _stage == 1:
		_inherited_wear()
	if _stage >= 4:
		_artisan_trim()
	if _stage >= 5:
		_museum_textiles()
	if _stage >= 2 or _owns("shop_sign"):
		var sign_board := _geometry.group(_interior, Vector3(-0.88, 1.76, -4.175), Vector3(0, 0, -3))
		_geometry.bevel_box(sign_board, Vector3.ZERO, Vector3(0.99, 0.36, 0.09), _dressing.teal, 0.039)
		_geometry.label(sign_board, "OPEN", Vector3(0, 0, 0.06), 0.17, "ead9ad")
	if _stage >= 3 or _owns("polishing_wheel"):
		var platform := _geometry.group(_interior, Vector3(-4.81, 0.05, -1.29), Vector3(0, 24, 0))
		_shell.writing_desk(platform, _stage)
		_geometry.cylinder(platform, Vector3(0.45, 1.29, -0.05), 0.21, 0.20, _dressing.rust)
		_geometry.cylinder(platform, Vector3(0.45, 1.48, -0.05), 0.22, 0.13, _dressing.iron, Vector3(90, 0, 0))
		_geometry.ring(platform, Vector3(0.45, 1.48, 0.035), 0.157, 0.025, _dressing.brass, Vector3(90, 0, 0))
	_place_tool_upgrades()
	_place_storage_and_trade_upgrades()
	_place_automation_upgrades()
	if _display_decor or _stage >= 5:
		var panel := _geometry.group(_interior, Vector3(4.35, 3.91, -4.22))
		_geometry.bevel_box(panel, Vector3.ZERO, Vector3(2.93, 0.38, 0.13), _dressing.walnut, 0.039)
		_geometry.label(panel, "THE VALE COLLECTION", Vector3(0, 0, 0.093), 0.139, "f0cb80")

func _inherited_wear() -> void:
	var filler := _geometry.plain("a57b57")
	var patched := _geometry.plain("c28958")
	for side: int in range(3):
		var strip := Vector3(4.00 + side * 0.33, 0.060, 3.72 - side * 0.20)
		_geometry.bevel_box(_interior, strip, Vector3(0.84, 0.02, 0.10), filler, 0.012, Vector3(0, 7, 0), false)
		_geometry.cylinder(_interior, strip + Vector3(0.32, 0.013, 0), 0.015, 0.018, _dressing.aged, Vector3.ZERO,
			-1.0, 8, false)
	var seam := Vector3(-0.43, 3.98, -4.267)
	_geometry.bevel_box(_interior, seam, Vector3(0.043, 0.54, 0.009), filler, 0.002,
		Vector3(0, 0, -28), false)
	_geometry.bevel_box(_interior, seam + Vector3(-0.062, -0.26, 0), Vector3(0.025, 0.28, 0.009), filler, 0.002,
		Vector3(0, 0, 33), false)
	_geometry.bevel_box(_interior, Vector3(5.48, 3.77, -4.26), Vector3(0.47, 0.22, 0.011), patched,
		0.01, Vector3(0, 0, -8), false)
	var spare_lid := _geometry.group(_interior, Vector3(-4.47, 0.37, -0.15), Vector3(-13, 21, 9))
	for strip: int in range(4):
		_geometry.bevel_box(spare_lid, Vector3((strip - 1.5) * 0.177, 0, 0), Vector3(0.17, 0.71, 0.07),
			_dressing.oak, 0.026)
	_geometry.bevel_box(spare_lid, Vector3(0, -0.20, 0.058), Vector3(0.70, 0.079, 0.052), _dressing.walnut)

func _artisan_trim() -> void:
	for x: float in [-3.8, -0.91, 0.58, 3.04, 5.94]:
		_geometry.bevel_box(_interior, Vector3(x, 2.76, -4.262), Vector3(0.047, 3.18, 0.05), _dressing.brass,
			0.014, Vector3.ZERO, false)
	_geometry.bevel_box(_interior, Vector3(0.01, 4.19, -4.245), Vector3(11.83, 0.046, 0.08), _dressing.brass,
		0.014, Vector3.ZERO, false)
	for z: float in [-2.01, -0.90, 0.89, 2.51]:
		_geometry.bevel_box(_interior, Vector3(-5.88, 2.79, z), Vector3(0.05, 3.18, 0.047), _dressing.brass,
			0.014, Vector3.ZERO, false)

func _museum_textiles() -> void:
	var weave := _geometry.timber("32706a", "204140", 0.33)
	var border := _geometry.plain("c59b61", 0.17, 0.78)
	var at := Vector3(-0.13, 0.063, 3.24)
	_geometry.bevel_box(_interior, at, Vector3(5.16, 0.019, 1.27), weave, 0.013, Vector3.ZERO, false)
	for x: float in [-2.47, 2.47]:
		_geometry.bevel_box(_interior, at + Vector3(x, 0.013, 0), Vector3(0.026, 0.008, 1.11), border,
			0.003, Vector3.ZERO, false)
	for z: float in [-0.54, -0.481, 0.481, 0.54]:
		_geometry.bevel_box(_interior, at + Vector3(0, 0.013, z), Vector3(4.96, 0.008, 0.026), border,
			0.003, Vector3.ZERO, false)
	for x: float in [-1.56, 0.0, 1.56]:
		_geometry.bevel_box(_interior, at + Vector3(x, 0.014, 0), Vector3(0.37, 0.008, 0.37), border,
			0.003, Vector3(0, 45, 0), false)
		_geometry.bevel_box(_interior, at + Vector3(x, 0.017, 0), Vector3(0.31, 0.008, 0.31), weave,
			0.003, Vector3(0, 45, 0), false)

func _place_tool_upgrades() -> void:
	if _owns("cleaning_brush"):
		_dressing.brush(_interior, BENCH_ORIGIN + Vector3(-1.66, 1.31, 0.30), 104.0)
	if _owns("precision_screwdriver"):
		_dressing.screwdriver(_interior, BENCH_ORIGIN + Vector3(-1.26, 1.33, 0.25), -26.0, _dressing.teal)
	if _owns("rust_removal_kit"):
		_dressing.box(_interior, BENCH_ORIGIN + Vector3(1.15, 0.52, 0.14), Vector3(0.55, 0.26, 0.52),
			_dressing.iron, "OXIDE")
	if _owns("painting_station"):
		for index: int in range(4):
			var paint := [_dressing.teal, _dressing.rust, _dressing.green, _dressing.cream][index] as Material
			var at := Vector3(-2.97 + index * 0.21, 1.26, -3.44)
			_geometry.cylinder(_interior, at + Vector3.UP * 0.10, 0.091, 0.20, paint)
			_geometry.cylinder(_interior, at + Vector3.UP * 0.21, 0.099, 0.047, _dressing.brass)
	if _owns("precision_magnifier"):
		var at := BENCH_ORIGIN + Vector3(1.78, 1.26, -0.63)
		_geometry.cylinder(_interior, at + Vector3.UP * 0.03, 0.13, 0.06, _dressing.iron)
		_geometry.rod(_interior, at + Vector3.UP * 0.06, at + Vector3(-0.01, 0.51, -0.06), 0.025, _dressing.brass)
		_geometry.ring(_interior, at + Vector3(-0.11, 0.60, -0.02), 0.159, 0.047, _dressing.gold,
			Vector3(62, 28, 0))
	if _owns("advanced_testing_station"):
		var gauge := _geometry.group(_interior, Vector3(2.67, 0.05, -2.53))
		_geometry.bevel_box(gauge, Vector3(0, 0.44, 0), Vector3(0.65, 0.89, 0.63), _dressing.teal)
		_geometry.bevel_box(gauge, Vector3(0, 0.90, 0), Vector3(0.70, 0.18, 0.68), _dressing.iron)
		_geometry.cylinder(gauge, Vector3(0, 0.95, 0.35), 0.124, 0.042, _dressing.paper, Vector3(90, 0, 0))
		_geometry.rod(gauge, Vector3(0, 0.94, 0.379), Vector3(0.073, 0.998, 0.379), 0.014, _dressing.rust, 8)

func _place_storage_and_trade_upgrades() -> void:
	if _owns("storage_drawers"):
		for row: int in range(mini(3, int(_upgrades.storage_drawers))):
			_dressing.drawer(_interior, BENCH_ORIGIN + Vector3(1.10, 0.66 - row * 0.145, 0.67), 0.87, 0.13,
				_dressing.oak)
	if _owns("material_cabinets"):
		var stack := _geometry.group(_interior, Vector3(-5.64, 0.05, 2.78), Vector3(0, 90, 0))
		for row: int in range(3):
			_dressing.box(stack, Vector3.UP * row * 0.32, Vector3(0.63, 0.308, 0.48), _dressing.teal,
				["BRASS", "STEEL", "TIN"][row])
	if _owns("customer_counter"):
		_geometry.bevel_box(_interior, Vector3(4.43, 0.60, 1.302), Vector3(1.76, 0.553, 0.07), _dressing.teal)
		_geometry.label(_interior, "OPEN FOR REPAIRS", Vector3(4.37, 0.59, 1.352), 0.15, "f0d697")
	if _owns("marketing_board"):
		_shell.blueprint(_geometry.group(_interior, Vector3(2.97, 2.32, -4.15), Vector3(0, 0, -3)),
			"NEW STOCK", Vector2(0.64, 0.78))
	if _owns("collector_network"):
		_shell.photo(_geometry.group(_interior, Vector3(0.23, 1.82, -4.10)), "COLLECTOR GUILD", 8.0)
	if _owns("auction_license"):
		_shell.blueprint(_geometry.group(_interior, Vector3(2.89, 3.42, -4.16), Vector3(0, 0, 4)),
			"AUCTION LICENSE", Vector2(0.58, 0.58))

func _place_automation_upgrades() -> void:
	if _owns("cleaning_machine"):
		var cleaner := _geometry.group(_interior, Vector3(2.08, 0.05, -1.87), Vector3(0, -11, 0))
		_geometry.cylinder(cleaner, Vector3(0, 0.46, 0), 0.31, 0.91, _dressing.teal)
		_geometry.cylinder(cleaner, Vector3(0, 0.94, 0), 0.32, 0.13, _dressing.brass)
		_geometry.ring(cleaner, Vector3(0, 0.59, 0.32), 0.16, 0.06, _dressing.brass, Vector3(90, 0, 0))
		_geometry.sphere(cleaner, Vector3(0, 0.59, 0.30), Vector3(0.27, 0.25, 0.12), _dressing.iron)
	if _owns("component_recycler"):
		_dressing.box(_interior, Vector3(-5.25, 0.05, -0.37), Vector3(0.73, 1.08, 0.58), _dressing.rust, "RECYCLE")
	if _owns("expedition_assistant"):
		_dressing.crate(_interior, Vector3(1.42, 0.05, -2.85), Vector3(0.71, 0.51, 0.58), -7.0, "OUTBOUND")
	if _owns("automated_appraisal_station"):
		var at := Vector3(4.97, 1.27, 1.02)
		_geometry.cylinder(_interior, at, 0.32, 0.071, _dressing.iron)
		_geometry.rod(_interior, at, at + Vector3.UP * 0.38, 0.024, _dressing.brass)
		_geometry.rod(_interior, at + Vector3(-0.29, 0.37, 0), at + Vector3(0.29, 0.37, 0), 0.019, _dressing.brass)
		for x: float in [-0.27, 0.27]:
			_geometry.rod(_interior, at + Vector3(x, 0.17, 0), at + Vector3(x, 0.38, 0), 0.012, _dressing.brass, 6)
			_geometry.cylinder(_interior, at + Vector3(x, 0.14, 0), 0.118, 0.042, _dressing.brass)

func _exhibit_station(root: Node3D) -> void:
	for level: int in range(3):
		var span := 0.73 - level * 0.056
		_geometry.cylinder(root, Vector3(0, 0.13 + level * 0.09, 0), span, 0.14, _dressing.walnut)
	_geometry.cylinder(root, Vector3(0, 0.64, 0), 0.50, 0.70, _dressing.teal, Vector3.ZERO, 0.43, 24)
	_geometry.cylinder(root, Vector3(0, 1.03, 0), 0.66, 0.12, _dressing.brass, Vector3.ZERO, 0.68, 28)
	_geometry.cylinder(root, Vector3(0, 1.11, 0), 0.51, 0.065, _dressing.cream, Vector3.ZERO, 0.52)
	_geometry.label(root, "M. VALE", Vector3(0, 0.68, 0.493), 0.18, "fff0d0")

func _museum_lighting() -> void:
	var exhibit := SpotLight3D.new()
	exhibit.light_color = Color("ffbd72")
	exhibit.light_energy = 1.47
	exhibit.spot_angle = 35.0
	exhibit.spot_range = 5.29
	exhibit.spot_angle_attenuation = 0.7
	exhibit.position = MUSEUM_EXHIBIT + Vector3(-0.23, 3.91, 0.21)
	_interior.add_child(exhibit)
	exhibit.look_at(to_global(MUSEUM_EXHIBIT + Vector3.UP * 0.77))

func _make_umbra() -> void:
	var shade := _geometry.glow("2a211b", 0.36)
	for entry: Array in [
		[Vector3(0, 0.059, 0.30), Vector2(4.9, 2.75)],
		[Vector3(4.31, 0.059, 0.75), Vector2(2.69, 2.06)],
		[Vector3(-4.26, 0.059, 0.94), Vector2(2.65, 1.99)],
		[Vector3(4.37, 0.059, -3.44), Vector2(3.89, 1.77)],
	]:
		_geometry.decal(_interior, entry[0], entry[1], shade)

func _make_night_fixtures() -> void:
	for x: float in [-3.86, 3.62]:
		var shade := _geometry.group(_interior, Vector3(x, 3.52, -2.18))
		_geometry.rod(shade, Vector3.ZERO, Vector3(0, 0.68, -2.15), 0.027, _dressing.iron)
		_geometry.cylinder(shade, Vector3.ZERO, 0.32, 0.25, _dressing.teal, Vector3.ZERO, 0.115, 24)
		_geometry.ring(shade, Vector3(0, -0.10, 0), 0.304, 0.055, _dressing.brass)
		_geometry.cylinder(shade, Vector3(0, -0.126, 0), 0.272, 0.019, _geometry.plain("ffe0a2", 0, 0.5, 0.78),
			Vector3.ZERO, 0.272, 24, false)

func _make_assistant() -> void:
	var stand := _geometry.group(_interior, Vector3(4.42, 1.14, 2.83))
	_geometry.cylinder(stand, Vector3(0, 0.14, 0), 0.36, 0.28, _dressing.iron, Vector3.ZERO, 0.33, 14)
	_machine = _geometry.group(stand, Vector3(0, 0.28, 0))
	_geometry.batch(_machine)
	_geometry.rod(_machine, Vector3.ZERO, Vector3(0, 0.56, 0), 0.074, _dressing.brass)
	_geometry.rod(_machine, Vector3(0, 0.56, 0), Vector3(0.45, 0.68, 0.05), 0.063, _dressing.iron)
	_geometry.sphere(_machine, Vector3(0, 0.56, 0), Vector3.ONE * 0.21, _dressing.teal)
	_geometry.bevel_box(_machine, Vector3(0.49, 0.66, 0.046), Vector3(0.21, 0.17, 0.18), _dressing.brass)
	_geometry.finish()

func _sway_plant(pot: Node3D, size: float, seed: int) -> void:
	var leaves := _geometry.group(pot, Vector3.UP * size * 0.49)
	_geometry.batch(leaves)
	_dressing.plant_leaves(leaves, size, seed)
	_geometry.finish()
	_leaves.append(leaves)

func _add_sunbeams() -> void:
	for offset: float in [-0.46, 0.61]:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var top := Vector3(-2.70 + offset, 3.91, -4.02)
		var bottom := Vector3(1.48 + offset, 0.11, 1.21)
		var points: Array[Vector3] = [top - Vector3.RIGHT * 0.16, top + Vector3.RIGHT * 0.16,
			bottom + Vector3.RIGHT * 0.56, bottom - Vector3.RIGHT * 0.56]
		var uv: Array[Vector2] = [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]
		for vertex: int in [0, 1, 2, 0, 2, 3]:
			surface.set_uv(uv[vertex])
			surface.add_vertex(points[vertex])
		var beam := _geometry.put(_interior, surface.commit(), Vector3.ZERO, _geometry.glow("ffc576", 0.090, true),
			Vector3.ZERO, false)
		beam.add_to_group("workshop_shafts")

func _rebuild_display() -> void:
	_clear_children(_display_models)
	_geometry.batch(_display_models)
	for index: int in range(mini(_display_slots.size(), _display_ids.size())):
		var id := String(_display_ids[index])
		if id.is_empty():
			continue
		var slot := _display_slots[index]
		var scaling := _display_sizes[index]
		if _stage == 5 and id == INHERITANCE:
			slot = Transform3D(Basis.IDENTITY, MUSEUM_EXHIBIT + Vector3.UP * 1.146)
			scaling = 0.78
		var item := _build_model(id, true)
		var pose := slot * Transform3D(Basis.from_euler(Vector3.UP * 0.08).scaled_local(
			Vector3.ONE * scaling), Vector3.ZERO)
		_merge_shape(item, pose, _display_models)
		item.free()
	_geometry.finish()
	for part: Node in _display_models.get_children():
		if part is MeshInstance3D:
			part.set_instance_shader_parameter(&"restoration", 1.0)

func _merge_shape(branch: Node3D, placement: Transform3D, destination: Node3D) -> void:
	var pose := placement * branch.transform
	if branch is MeshInstance3D:
		var mesh_node := branch as MeshInstance3D
		if mesh_node.mesh != null and mesh_node.get_active_material(0) != null:
			var basis_info := pose.basis
			_geometry.put(destination, mesh_node.mesh, pose.origin, mesh_node.get_active_material(0),
				basis_info.get_rotation_quaternion().get_euler() * (180.0 / PI), false, basis_info.get_scale())
	elif branch is Label3D:
		var lettering := branch.duplicate() as Label3D
		lettering.transform = pose
		destination.add_child(lettering)
	for child: Node in branch.get_children():
		if child is Node3D:
			_merge_shape(child as Node3D, pose, destination)

func _rebuild_bench_props() -> void:
	_clear_children(_bench_props)
	_bench_props.visible = not _focused
	_bench_robot = _geometry.group(_bench_props, Vector3(0.63, 0.0, -0.27), Vector3(0, 13, 0))
	_bake_bench_object(_bench_robot, "tin_robot", Vector3.ZERO, 0.66)
	var radio := _geometry.group(_bench_props, Vector3(-0.36, 0.0, -0.23), Vector3(0, 7, 0))
	_bake_bench_object(radio, "wooden_radio", Vector3.ZERO, 0.83)
	var shade := _geometry.glow("241a15", 0.37)
	_geometry.decal(radio, Vector3(0.02, 0.001, -0.08), Vector2(1.53, 0.87), shade)
	_geometry.decal(_bench_robot, Vector3(0, 0.001, -0.025), Vector2(0.83, 0.58), shade)

func _bake_bench_object(destination: Node3D, id: String, at: Vector3, scaling: float) -> void:
	var item := _build_model(id, true)
	_geometry.batch(destination)
	_merge_shape(item, Transform3D(Basis.from_scale(Vector3.ONE * scaling), at), destination)
	_geometry.finish()
	item.free()
	for part: Node in destination.get_children():
		if part is MeshInstance3D:
			part.set_instance_shader_parameter(&"restoration", 1.0)

func _build_model(id: String, restored: bool) -> Node3D:
	var kit := load(MODEL_PATH) as GDScript
	return kit.build(id, restored) if kit != null else Node3D.new()

func _set_model_motion() -> void:
	if not ResourceLoader.exists(MODEL_PATH):
		return
	var kit := load(MODEL_PATH) as GDScript
	if kit == null:
		return
	for area: Node3D in [_display_models, _bench_props, restoration_mount]:
		for item: Node in area.get_children():
			if item.has_meta("catalog_id"):
				kit.set_animation(item, not _reduced_motion and float(item.get_meta("restoration", 0.0)) >= 0.98)

func _setup_weather() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 509
	for i: int in range(24):
		_dust_seed.append(Vector3(rng.randf_range(-2.95, 1.97), rng.randf_range(0.72, 3.7), rng.randf_range(-3.95, 0.96)))
	_dust = _multi_weather(_dust_seed.size(), Vector2(0.036, 0.035), _geometry.glow("ffe6b0", 0.59))
	_rain = _multi_weather(18, Vector2(0.022, 0.32), _geometry.glow("b8def4", 0.61))
	_update_weather()

func _multi_weather(count: int, dimensions: Vector2, material: Material) -> MultiMeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = dimensions
	quad.material = material
	var mesh := MultiMesh.new()
	mesh.transform_format = MultiMesh.TRANSFORM_3D
	mesh.mesh = quad
	mesh.instance_count = count
	var cloud := MultiMeshInstance3D.new()
	cloud.multimesh = mesh
	cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_weather.add_child(cloud)
	return cloud

func _update_weather() -> void:
	var orient := camera.basis
	for index: int in range(_dust_seed.size()):
		var seed := _dust_seed[index]
		var offset := Vector3(sin(index * 0.81 + _elapsed * 0.46) * 0.25,
			cos(index * 0.56 + _elapsed * 0.7) * 0.19, sin(index * 0.44 + _elapsed * 0.37) * 0.20)
		var size := 0.58 + (sin(index * 1.34 + _elapsed * 0.34) * 0.33 + 0.33)
		_dust.multimesh.set_instance_transform(index, Transform3D(orient.scaled_local(Vector3.ONE * size), seed + offset))
	if _rain.visible:
		var streak := Basis.from_euler(Vector3(0, 0, -0.17))
		for index: int in range(_rain.multimesh.instance_count):
			var x := -3.65 + fposmod(index * 0.371, 2.54)
			var y := 1.98 + fposmod(index * 0.721 - _elapsed * (2.5 + index * 0.028), 2.09)
			_rain.multimesh.set_instance_transform(index, Transform3D(streak, Vector3(x, y, -4.28)))

func _update_ambience() -> void:
	var sun := clampf(sin(_time_of_day * PI * 2.0) * 0.55 + 0.47, 0.0, 1.0)
	if _showers:
		sun *= 0.54
	_day_base = 0.62 + sun * 1.01
	_daylight.light_color = Color("d59a73").lerp(Color("ffe3ba"), sun)
	_daylight.light_energy = _day_base
	_fill.light_energy = 0.49 + (1.0 - sun) * 0.20
	_env.ambient_light_energy = 0.70 + sun * 0.16
	if _shell.garden != null:
		_shell.garden.set_shader_parameter("daylight", sun)
	_dust.visible = not _reduced_effects
	_rain.visible = _showers and not _reduced_effects
	for beam: Node in get_tree().get_nodes_in_group("workshop_shafts"):
		if beam.get_parent() == _interior:
			(beam as MeshInstance3D).visible = not _reduced_effects and sun > 0.40

func _clear_children(parent: Node3D) -> void:
	for child: Node in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func _resize_framing() -> void:
	_aim_camera(true)

func _aim_camera(immediate: bool = false) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var aspect := viewport_size.x / maxf(1.0, viewport_size.y)
	var target := HOME_TARGET
	var distance := Vector3(sin(_home_yaw) * 15.0, 8.8, cos(_home_yaw) * 15.0)
	var size := HOME_SIZE * _home_zoom * maxf(1.0, 1.56 / aspect)
	if _focused:
		target = BENCH_MOUNT + Vector3(0, 0.72, 0.0)
		distance = Vector3(2.65, 3.04, 9.7)
		size = BENCH_SIZE / _zoom
	if is_instance_valid(_view_tween):
		_view_tween.kill()
	var start := Transform3D(Basis.IDENTITY, to_global(target + distance))
	var destination := start.looking_at(to_global(target), Vector3.UP)
	if immediate or _reduced_motion:
		camera.global_transform = destination
		camera.size = size
	else:
		_view_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_view_tween.tween_property(camera, "global_transform", destination, 0.49)
		_view_tween.tween_property(camera, "size", size, 0.49)

func _process(delta: float) -> void:
	if not _reduced_motion:
		_elapsed += delta
		_daylight.light_energy = _day_base + sin(_elapsed * 0.19) * 0.036
		_fan.rotate_z(delta * -5.0)
		_clock_minute.rotation.z = -2.61 - floorf(_elapsed) * TAU / 60.0
		_clock_hour.rotation.z = 0.70 - _elapsed * TAU / 780.0
		for index: int in range(_leaves.size()):
			_leaves[index].rotation.z = sin(index * 1.28 + _elapsed * 1.6) * 0.032
		if is_instance_valid(_machine):
			_machine.rotation.y = sin(_elapsed * 1.2) * 0.65
		if is_instance_valid(_bench_robot) and not _focused:
			var wind := maxf(0.0, sin(_elapsed * 0.19)) ** 10.0
			_bench_robot.rotation.z = sin(_elapsed * 4.8) * 0.044 * wind
			_bench_robot.rotation.y = deg_to_rad(13.0) + sin(_elapsed * 2.8) * 0.14 * wind
	_hover_clock += delta
	if _hover_clock >= 0.05:
		_hover_clock = 0.0
		if not _reduced_effects and not _reduced_motion:
			_update_weather()
		if not _focused and zone_input_enabled and _touch < 0 and not OS.has_feature("mobile"):
			_show_zone(pick_zone(get_viewport().get_mouse_position()))
		elif _ghost.visible:
			_ghost.hide()

func _show_zone(zone: String) -> void:
	if zone.is_empty() or not is_instance_valid(_ghost):
		_ghost.hide()
		return
	var edge := _hovered_volume.position + _hovered_volume.size * Vector3(0.5, 0.89, 0.97)
	_ghost.position = edge + Vector3.UP * 0.19
	_ghost.text = tr(ZONE_NAMES[zone])
	_ghost.show()

func _unhandled_input(event: InputEvent) -> void:
	if not zone_input_enabled or _focused:
		return
	if event is InputEventMouseButton:
		var click := event as InputEventMouseButton
		if click.button_index == MOUSE_BUTTON_WHEEL_UP or click.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if click.pressed:
				_home_zoom = clampf(_home_zoom + (-0.14 if click.button_index == MOUSE_BUTTON_WHEEL_UP else 0.14), 0.77, 1.31)
				_aim_camera()
		elif click.button_index == MOUSE_BUTTON_LEFT and _touch < 0:
			if click.pressed:
				_pointer_down = click.position
			else:
				_choose_zone(click.position)
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if motion.button_mask & (MOUSE_BUTTON_MASK_RIGHT | MOUSE_BUTTON_MASK_MIDDLE):
			_orbit(motion.relative.x)
	elif event is InputEventScreenTouch:
		var press := event as InputEventScreenTouch
		if press.pressed and _touch < 0:
			_touch = press.index
			_pointer_down = press.position
		elif not press.pressed and press.index == _touch:
			_choose_zone(press.position)
			_touch = -1
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _touch and _pointer_down.distance_to(drag.position) > 29:
			_orbit(drag.relative.x)

func _orbit(delta: float) -> void:
	_home_yaw = clampf(_home_yaw - delta * 0.0026, 0.17, 0.71)
	_aim_camera()

func _choose_zone(point: Vector2) -> void:
	if point.distance_to(_pointer_down) < 26.0:
		var zone := pick_zone(point)
		if not zone.is_empty():
			zone_activated.emit(zone)
			get_viewport().set_input_as_handled()
	_pointer_down = Vector2.INF
