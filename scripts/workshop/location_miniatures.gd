extends RefCounted
## Five illustrated sourcing areas share the shop's materials and unit scale.

var _g: WorkshopGeometry
var _d: WorkshopDressing
var _s: WorkshopShell

func build(id: String) -> Node3D:
	_g = WorkshopGeometry.new()
	_d = WorkshopDressing.new(_g)
	_s = WorkshopShell.new(_g, _d)
	var root := Node3D.new()
	var scenery := _g.group(root, Vector3.ZERO)
	_g.batch(scenery)
	match id:
		"garage":
			_garage(scenery)
		"flea":
			_flea(scenery)
		"warehouse":
			_warehouse(scenery)
		"auction":
			_auction(scenery)
		"estate":
			_estate(scenery)
	_g.finish()
	var color: Color = {
		"garage": Color("c7b085"), "flea": Color("aab2a1"), "warehouse": Color("798d8a"),
		"auction": Color("ac8076"), "estate": Color("738e83"),
	}[id]
	var atmosphere := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = color
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("e0e3c5")
	environment.ambient_light_energy = 0.88
	environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	atmosphere.environment = environment
	root.add_child(atmosphere)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-49, -24, 0)
	sun.light_energy = 1.52
	sun.light_color = Color("ffdc9f")
	sun.shadow_enabled = true
	sun.shadow_blur = 1.65
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	root.add_child(sun)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 3.90
	camera.position = Vector3(2.6, 3.96, 10.0)
	root.add_child(camera)
	camera.look_at_from_position(camera.position, Vector3(0, 1.26, 0))
	camera.current = true
	return root

func _ground(root: Node3D, palette: String, edge: float = 6.2) -> void:
	_g.bevel_box(root, Vector3(0, -0.24, 0), Vector3(edge * 2.0, 0.41, 5.05), _g.plain(palette), 0.12)

func _garage(root: Node3D) -> void:
	_ground(root, "b7a478")
	var clapboard := _g.plain("97a17d")
	var shade := _g.plain("4b6357")
	_g.bevel_box(root, Vector3(-0.62, 1.34, -1.42), Vector3(6.72, 2.73, 0.26), clapboard, 0.045)
	for row: int in range(9):
		_g.bevel_box(root, Vector3(-0.62, 0.21 + row * 0.31, -1.258), Vector3(6.65, 0.12, 0.07),
			clapboard, 0.016)
	_g.bevel_box(root, Vector3(-0.62, 2.93, -1.23), Vector3(7.13, 0.33, 0.66), shade, 0.07)
	for col: int in range(22):
		_g.bevel_box(root, Vector3(-3.95 + col * 0.337, 3.03, -1.1), Vector3(0.29, 0.19, 0.70), shade, 0.024)
	_g.bevel_box(root, Vector3(-1.17, 1.21, -1.16), Vector3(3.85, 2.42, 0.12), _d.walnut, 0.046)
	for row: int in range(7):
		_g.bevel_box(root, Vector3(-1.17, 0.21 + row * 0.32, -1.078), Vector3(3.62, 0.277, 0.13),
			_d.honey, 0.013)
	_g.bevel_box(root, Vector3(-3.08, 1.25, -1.04), Vector3(0.16, 2.60, 0.16), _d.cream)
	_g.bevel_box(root, Vector3(0.75, 1.25, -1.04), Vector3(0.16, 2.60, 0.16), _d.cream)
	var sign_board := _g.group(root, Vector3(-3.95, 0, 1.17), Vector3(0, -8, 0))
	_g.bevel_box(sign_board, Vector3(0, 0.74, 0), Vector3(1.53, 0.71, 0.13), _d.rust, 0.05)
	_g.bevel_box(sign_board, Vector3(0, 0.34, -0.03), Vector3(0.11, 0.68, 0.11), _d.walnut)
	_g.label(sign_board, "YARD SALE", Vector3(0, 0.75, 0.08), 0.20, "f4dcab")
	_d.crate(root, Vector3(-2.09, 0, 0.84), Vector3(1.2, 0.54, 0.85), 9.5, "BRIC-À-BRAC")
	_d.crate(root, Vector3(-0.76, 0, 1.34), Vector3(0.85, 0.44, 0.71), -11, "TOOLS")
	var table := _g.group(root, Vector3(2.22, 0, 0.54))
	_s.writing_desk(table, 1)
	_d.box(root, Vector3(1.65, 1.18, 0.44), Vector3(0.67, 0.31, 0.59), _d.rust, "MENDING")
	_plant(root, Vector3(4.04, 0, 0.07), 1.38, 900)
	_plant(root, Vector3(-4.72, 0, -0.38), 0.90, 122)
	_g.bevel_box(root, Vector3(4.73, 0.06, 1.66), Vector3(1.07, 0.12, 0.82), _d.aged, 0.14)

func _flea(root: Node3D) -> void:
	_ground(root, "a6a98a")
	var stripe := _g.plain("b77661")
	var cool := _g.plain("5e8071")
	for index: int in range(3):
		var stall := _g.group(root, Vector3(-3.07 + index * 2.96, 0, -0.28 + (index % 2) * 0.08))
		for x: float in [-1.13, 1.13]:
			for z: float in [-0.79, 0.80]:
				_g.bevel_box(stall, Vector3(x, 1.09, z), Vector3(0.09, 2.17, 0.11), _d.walnut)
		_g.bevel_box(stall, Vector3(0, 0.78, 0.09), Vector3(2.38, 0.12, 1.25), _d.oak, 0.049)
		_g.bevel_box(stall, Vector3(0, 0.44, 0.65), Vector3(2.34, 0.48, 0.08), cool if index == 1 else stripe, 0.036)
		for col: int in range(8):
			var at := Vector3(-1.04 + col * 0.295, 2.15, 0)
			var material := _d.cream if col % 2 == 0 else (cool if index == 1 else stripe)
			_g.bevel_box(stall, at, Vector3(0.30, 0.09, 1.86), material, 0.025, Vector3(10, 0, 0))
			_g.bevel_box(stall, at + Vector3(0, -0.15, 0.94), Vector3(0.30, 0.19, 0.08), material, 0.046)
		_d.books(stall, Vector3(-0.96, 0.82, 0.11), 5, 6015 + index)
		_d.box(stall, Vector3(0.67, 0.83, 0.14), Vector3(0.65, 0.36, 0.55), _d.teal, ["CLOCKS", "PRINTS", "RADIOS"][index])
	_plant(root, Vector3(4.27, 0, 0), 0.87, 911)
	_d.crate(root, Vector3(2.23, 0, 1.48), Vector3(0.98, 0.52, 0.78), 8.5, "FLEA MARKET")
	_d.stool(_g.group(root, Vector3(-3.75, 0, 1.19)))

func _warehouse(root: Node3D) -> void:
	_ground(root, "839387")
	var brick := _g.plain("748481")
	var brick_light := _g.plain("80928d")
	_g.bevel_box(root, Vector3(0, 1.54, -1.62), Vector3(11.1, 3.2, 0.24), brick, 0.058)
	for row: int in range(7):
		for col: int in range(13):
			if (row + col) % 4 != 0:
				continue
			_g.bevel_box(root, Vector3(-5.08 + col * 0.82 + 0.26 * (row % 2), 0.24 + row * 0.43, -1.482),
				Vector3(0.74, 0.34, 0.033), brick_light, 0.018)
	_g.bevel_box(root, Vector3(0, 3.11, -1.42), Vector3(11.33, 0.18, 0.25), _d.iron)
	for x: float in [-3.33, 0.04, 3.40]:
		var item := _g.group(root, Vector3(x, 2.08, -1.41))
		_g.bevel_box(item, Vector3.ZERO, Vector3(2.02, 1.27, 0.18), _d.iron, 0.035)
		for col: int in range(5):
			for row: int in range(2):
				var glass := _g.plain("b5c0a0" if (row + col) % 3 != 0 else "8c9e90", 0, 0.50, 0.16)
				_g.bevel_box(item, Vector3(-0.70 + col * 0.35, -0.245 + row * 0.49, 0.105), Vector3(0.317, 0.449, 0.06), glass, 0.015)
	for index: int in range(6):
		var x := -4.17 + index * 1.49
		var z := sin(index * 2.12) * 0.51 + 0.38
		var size := Vector3(1.12 + index * 0.03, 0.60 + (index % 2) * 0.26, 0.99)
		_d.crate(root, Vector3(x, 0, z), size, 7.0 * (index % 3 - 1), "%d-%02d" % [index + 1, 13 + index])
		if index in [0, 3, 5]:
			_d.crate(root, Vector3(x, size.y - 0.04, z), size * Vector3(0.84, 0.72, 0.81), 13.0, "FRAGILE")
	for x: float in [-2.3, 2.5]:
		_g.rod(root, Vector3(x, 3.05, -1.5), Vector3(x, 1.75, -0.55), 0.039, _d.iron, 8)
		_g.cylinder(root, Vector3(x, 1.71, -0.55), 0.26, 0.14, _d.iron, Vector3.ZERO, 0.13)

func _auction(root: Node3D) -> void:
	_ground(root, "957a72")
	var wall := _g.plain("76626d")
	var velvet := _g.plain("7d443a")
	_g.bevel_box(root, Vector3(0, 1.54, -1.52), Vector3(10.77, 3.15, 0.28), wall, 0.052)
	_g.bevel_box(root, Vector3(0, 2.95, -1.31), Vector3(10.91, 0.13, 0.20), _d.brass, 0.025)
	for x: float in [-5.04, -2.65, 2.65, 5.04]:
		_g.bevel_box(root, Vector3(x, 1.45, -1.34), Vector3(0.27, 2.88, 0.27), _d.walnut)
		_g.cylinder(root, Vector3(x, 0.21, -1.11), 0.22, 0.29, _d.brass, Vector3.ZERO, 0.18)
	for row: int in range(10):
		var x := -2.37 + row * 0.53
		_g.cylinder(root, Vector3(x, 1.88 - sin(row * PI / 9.0) * 0.17, -1.30), 0.20, 1.74, velvet,
			Vector3(0, 0, 3.0 - row * 0.69), 0.29)
	_g.bevel_box(root, Vector3(0, 0.26, 0.61), Vector3(8.14, 0.55, 2.44), _d.walnut, 0.06)
	_g.bevel_box(root, Vector3(0, 0.56, 0.61), Vector3(8.21, 0.13, 2.47), velvet, 0.048)
	_g.bevel_box(root, Vector3(0, 0.38, 1.88), Vector3(8.09, 0.066, 0.051), _d.brass, 0.007)
	for index: int in range(3):
		var x := (index - 1) * 2.68
		var pos := Vector3(x, 0.88, sin(index * 2.0) * 0.11)
		_g.cylinder(root, pos, 0.48, 0.54, _d.walnut, Vector3.ZERO, 0.47)
		_g.cylinder(root, pos + Vector3.UP * 0.3, 0.51, 0.092, _d.brass)
		var id: String = ["golden_clockwork_dragon", "mantel_clock", "pocket_watch"][index]
		if id in ObjectModels.CATALOG_IDS:
			var model := ObjectModels.build(id, true)
			model.position = pos + Vector3.UP * 0.35
			model.scale = Vector3.ONE * 0.49
			model.rotation_degrees.y = -7.0 + index * 7.0
			ObjectModels.set_animation(model, false)
			root.add_child(model)
		_g.label(root, "LOT %02d" % (index + 7), pos + Vector3(0, -0.03, 0.49), 0.128, "efd8b0")

func _estate(root: Node3D) -> void:
	_ground(root, "749282")
	var stone := _g.plain("b6a78a")
	var dome := _g.plain("5d8175", 0.20, 0.4)
	_g.bevel_box(root, Vector3(-0.02, 0.86, -0.65), Vector3(6.69, 1.65, 1.49), stone, 0.10)
	_g.bevel_box(root, Vector3(-0.02, 1.75, -0.67), Vector3(6.90, 0.25, 1.68), dome, 0.082)
	for x: float in [-2.89, -2.18, 2.22, 2.90]:
		_g.bevel_box(root, Vector3(x, 0.98, 0.12), Vector3(0.40, 0.65, 0.09), _d.oak)
		_g.bevel_box(root, Vector3(x, 0.98, 0.185), Vector3(0.31, 0.53, 0.049), _g.plain("e4ba73", 0, 0.41, 0.54))
	var tower := _g.group(root, Vector3(0, 0.0, 0.01))
	_g.cylinder(tower, Vector3(0, 0.95, 0), 1.35, 1.91, stone, Vector3.ZERO, 1.34, 24)
	_g.cylinder(tower, Vector3(0, 1.91, 0), 1.42, 0.23, _d.brass, Vector3.ZERO, 1.39, 28)
	_g.sphere(tower, Vector3(0, 1.93, -0.03), Vector3(2.73, 2.58, 2.64), dome)
	_g.bevel_box(tower, Vector3(0, 2.58, 0.89), Vector3(0.44, 0.27, 0.47), _d.iron, 0.063,
		Vector3(-35, 0, 0))
	_g.rod(tower, Vector3(0, 2.48, 0.94), Vector3(0.01, 3.09, 1.29), 0.105, _d.brass, 16)
	_g.cylinder(tower, Vector3(0.01, 3.07, 1.28), 0.18, 0.23, _d.brass, Vector3(29, 0, 0), 0.197, 18)
	_g.cylinder(tower, Vector3(0.013, 3.18, 1.33), 0.158, 0.035, _d.teal, Vector3(29, 0, 0), 0.16, 18)
	_g.bevel_box(tower, Vector3(0, 0.55, 1.32), Vector3(0.67, 1.12, 0.19), _d.walnut, 0.085)
	_g.bevel_box(tower, Vector3(0, 0.068, 1.61), Vector3(1.22, 0.17, 0.69), _d.aged, 0.049)
	_g.ring(tower, Vector3(0, 1.36, 1.34), 0.20, 0.067, _d.brass, Vector3(90, 0, 0))
	for i: int in range(5):
		var sign_x := -1 if i < 2 else 1
		var x := sign_x * (3.39 + (i % 3) * 0.72)
		_plant(root, Vector3(x, 0, (i % 2) * 0.94 - 0.75), 1.11 + (i % 3) * 0.32, 453 + i * 13)
	_d.crate(root, Vector3(1.75, 0, 1.28), Vector3(0.69, 0.51, 0.57), -11, "ARCHIVE")

func _plant(root: Node3D, at: Vector3, size: float, seed: int) -> void:
	var plant := _g.group(root, at)
	_d.plant_pot(plant, size * 0.65)
	_d.plant_leaves(_g.group(plant, Vector3.UP * size * 0.31), size, seed)
