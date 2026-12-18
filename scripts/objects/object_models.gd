class_name ObjectModels
extends RefCounted
## Public production-model API. Models face +Z and stand on their local floor.

const Toys = preload("res://scripts/objects/toy_models.gd")
const Electronics = preload("res://scripts/objects/electronic_models.gd")

const Timepieces = preload("res://scripts/objects/timepiece_models.gd")
const Antiques = preload("res://scripts/objects/antique_models.gd")
const Inventions = preload("res://scripts/objects/invention_models.gd")
const Relics = preload("res://scripts/objects/relic_models.gd")

const CATALOG_IDS: Array[String] = [
	"tin_robot", "wind_up_duck", "mechanical_monkey", "clockwork_train", "toy_airplane",
	"jumping_frog", "dancing_ballerina", "brass_beetle", "mechanical_elephant", "miniature_carousel",
	"wooden_radio", "pocket_radio", "cassette_player", "film_camera", "rotary_telephone",
	"portable_television", "record_player", "tape_recorder", "vacuum_tube_amplifier", "slide_projector",
	"pocket_watch", "alarm_clock", "cuckoo_clock", "mantel_clock", "brass_stopwatch",
	"ship_chronometer", "astronomical_clock", "mechanical_calendar", "antique_metronome", "golden_pendulum_clock",
	"oil_lantern", "coffee_grinder", "typewriter", "sewing_machine", "desk_fan",
	"brass_telescope", "music_box", "antique_globe", "mechanical_cash_register", "porcelain_tea_set",
	"magnetic_compass_machine", "miniature_steam_engine", "mechanical_calculator", "weather_prediction_device",
	"brass_orrery", "pneumatic_messenger", "mechanical_bird", "automatic_drawing_machine",
	"crystal_receiver", "perpetual_motion_sculpture", "captains_compass", "royal_music_box",
	"lost_inventors_notebook", "silver_automaton", "celestial_astrolabe", "ancient_mechanical_lock",
	"golden_clockwork_dragon", "forgotten_observatory_model", "the_first_thinking_machine", "grandfathers_final_invention",
]

const FAMILIES: Array[GDScript] = [Toys, Electronics, Timepieces, Antiques, Inventions, Relics]
const FAMILY_SIZE := 10


static func build(id: String, restored: bool = false) -> Node3D:
	var index: int = CATALOG_IDS.find(id)
	if index < 0:
		push_error("Missing object model for '%s'" % id)
		return Node3D.new()
	var family: GDScript = FAMILIES[index / FAMILY_SIZE]
	var kit: RefCounted = family.new()
	kit.call(id)
	var model: Node3D = kit.finish(id, restored)
	set_condition(model, 1.0 if restored else 0.0)
	return model


static func set_condition(model: Node3D, restored_fraction: float) -> void:
	var condition: float = clampf(restored_fraction, 0.0, 1.0)
	model.set_meta("restoration", condition)
	for mesh: MeshInstance3D in model.get_meta("surface_meshes", []):
		mesh.set_instance_shader_parameter(&"restoration", condition)


static func set_animation(model: Node3D, enabled: bool) -> void:
	if model.has_method("set_running"):
		model.set_running(enabled)


static func set_service_open(model: Node3D, opened: bool, immediate: bool = false) -> void:
	if model.has_method("set_service_open"):
		model.set_service_open(opened, immediate)
