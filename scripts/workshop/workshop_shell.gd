class_name WorkshopShell
extends RefCounted

const GARDEN: Shader = preload("res://assets/textures/workshop/garden.gdshader")

var g: WorkshopGeometry
var d: WorkshopDressing
var garden: ShaderMaterial

func _init(geometry: WorkshopGeometry, dressing: WorkshopDressing) -> void:
	g = geometry
	d = dressing

func room(root: Node3D, stage: int) -> void:
	var foundation := g.plain("3e3025", 0.0, 0.93)
	var trim := d.walnut if stage > 2 else d.oak
	var plaster := g.plain(["be9372", "dec09a", "b0afa0", "9c9a78", "cbba99"][stage - 1], 0.0, 0.96)
	var wainscot := g.timber(["527167", "55756c", "3d6460", "304f4e", "314c47"][stage - 1], "2f423a", 0.46, 1.0)
	var outdoor := g.plain("3e4948", 0.05, 0.91)
	var floor_colors: Array[String] = ["977054", "a6784f", "b58459", "936448", "ad7850", "966a43"]
	if stage >= 2:
		floor_colors = ["9c754d", "ac8050", "bd8e5f", "a47a53", "ab814b", "a88051"]
	if stage == 4:
		floor_colors = ["826141", "92714c", "9c7449", "94704b", "977746", "967451"]
	if stage >= 5:
		floor_colors = ["ad8052", "a77a4d", "ba8a5f", "ae8458", "a77c4b", "b1865a"]
	var floor_mats: Array[Material] = []
	for color: String in floor_colors:
		floor_mats.append(g.timber(color, "573425", 0.55))
	g.bevel_box(root, Vector3(0, -0.58, 0), Vector3(200, 0.30, 200), outdoor, 0.04, Vector3.ZERO, false)
	g.bevel_box(root, Vector3(0, -0.20, -0.23), Vector3(12.39, 0.39, 8.85), foundation, 0.13)
	g.bevel_box(root, Vector3(0, -0.19, -0.23), Vector3(12.42, 0.065, 8.88), d.walnut, 0.026)
	var rng := RandomNumberGenerator.new()
	rng.seed = 17231
	for row: int in range(24):
		var z := -4.33 + row * 0.36
		var a := -6.04
		var b := minf(6.04, a + rng.randf_range(0.92, 3.25))
		while a < 5.99:
			var length := b - a
			var color_index := rng.randi_range(0, floor_mats.size() - 1)
			g.bevel_box(root, Vector3((a + b) * 0.5, 0.013, z), Vector3(length - 0.018, 0.079, 0.353),
				floor_mats[color_index], 0.009, Vector3.ZERO, false)
			if row % 3 == 0:
				g.cylinder(root, Vector3(a + 0.087, 0.055, z - 0.10), 0.010, 0.004, d.aged, Vector3.ZERO, -1, 6, false)
				g.cylinder(root, Vector3(a + 0.087, 0.055, z + 0.10), 0.010, 0.004, d.aged, Vector3.ZERO, -1, 6, false)
			a = b
			b = minf(b + rng.randf_range(2.75, 4.5), 6.06)
	g.bevel_box(root, Vector3(0, 0.012, 4.21), Vector3(12.3, 0.16, 0.16), trim, 0.047)
	g.bevel_box(root, Vector3(6.115, 0.012, -0.12), Vector3(0.15, 0.16, 8.61), trim, 0.047)
	g.bevel_box(root, Vector3(-6.04, 2.16, -0.43), Vector3(0.26, 4.38, 7.98), plaster, 0.08)
	g.bevel_box(root, Vector3(-6.015, 0.66, -0.43), Vector3(0.34, 1.30, 7.98), wainscot, 0.018)
	g.bevel_box(root, Vector3(-6, 1.31, -0.43), Vector3(0.36, 0.13, 7.98), trim, 0.024)
	g.bevel_box(root, Vector3(-6, 4.36, -0.43), Vector3(0.38, 0.14, 8.04), d.walnut, 0.042)
	g.bevel_box(root, Vector3(-6, 0.095, -0.43), Vector3(0.37, 0.13, 8.04), trim, 0.023)
	# Solid wall meets the window opening on all four sides.
	g.bevel_box(root, Vector3(-4.82, 2.78, -4.42), Vector3(2.63, 3.13, 0.28), plaster, 0.035)
	g.bevel_box(root, Vector3(2.47, 2.78, -4.42), Vector3(7.28, 3.13, 0.28), plaster, 0.035)
	g.bevel_box(root, Vector3(-2.34, 4.19, -4.42), Vector3(2.79, 0.34, 0.28), plaster, 0.035)
	g.bevel_box(root, Vector3(-2.34, 1.65, -4.42), Vector3(2.79, 0.76, 0.28), plaster, 0.035)
	g.bevel_box(root, Vector3(0, 0.67, -4.38), Vector3(12.16, 1.35, 0.33), wainscot, 0.018)
	g.bevel_box(root, Vector3(0, 1.31, -4.37), Vector3(12.22, 0.12, 0.37), trim, 0.027)
	g.bevel_box(root, Vector3(0, 4.36, -4.38), Vector3(12.25, 0.14, 0.39), d.walnut, 0.041)
	g.bevel_box(root, Vector3(0, 0.095, -4.37), Vector3(12.24, 0.13, 0.37), trim, 0.023)
	for x: int in range(32):
		g.bevel_box(root, Vector3(-5.92 + x * 0.38, 0.68, -4.209), Vector3(0.022, 1.18, 0.026), d.teal, 0.007)
	for z: int in range(20):
		g.bevel_box(root, Vector3(-5.836, 0.68, -4.03 + z * 0.38), Vector3(0.026, 1.18, 0.02), d.teal, 0.007)
	for x: float in [-5.893, 6.055]:
		g.bevel_box(root, Vector3(x, 2.16, -4.31), Vector3(0.23, 4.36, 0.29), trim, 0.034)
	g.bevel_box(root, Vector3(-5.954, 2.16, 3.51), Vector3(0.31, 4.39, 0.22), trim, 0.044)
	if stage >= 2:
		for pos: Vector3 in [Vector3(-4.39, 0.061, 2.74), Vector3(2.58, 0.061, 3.12)]:
			g.bevel_box(root, pos, Vector3(1.42, 0.027, 1.58), d.teal, 0.019, Vector3.ZERO, false)
			for index: int in range(5):
				g.bevel_box(root, pos + Vector3(0, 0.014, -0.67 + 0.335 * index),
					Vector3(1.37, 0.01, 0.025), d.aged, 0.002, Vector3.ZERO, false)

func window(root: Node3D, stage: int) -> void:
	garden = ShaderMaterial.new()
	garden.shader = GARDEN
	g.decal(root, Vector3(0, 0, -0.23), Vector2(2.75, 2.07), garden, Vector3.ZERO)
	for x: float in [-1.35, 1.35]:
		g.bevel_box(root, Vector3(x, 0, -0.012), Vector3(0.19, 2.25, 0.31), d.walnut, 0.032)
		g.bevel_box(root, Vector3(x, 0, 0.145), Vector3(0.085, 2.11, 0.059), d.honey, 0.021)
	for y: float in [-1.045, 1.058]:
		g.bevel_box(root, Vector3(0, y, 0.001), Vector3(2.87, 0.19, 0.33), d.walnut, 0.032)
		g.bevel_box(root, Vector3(0, y, 0.16), Vector3(2.75, 0.073, 0.041), d.honey, 0.017)
	for x: float in [-0.45, 0.45]:
		g.bevel_box(root, Vector3(x, 0, 0.036), Vector3(0.079, 2.035, 0.14), d.oak, 0.02)
	g.bevel_box(root, Vector3(0, -0.04, 0.046), Vector3(2.55, 0.073, 0.19), d.oak, 0.02)
	g.bevel_box(root, Vector3(0, -1.087, 0.15), Vector3(3.02, 0.16, 0.57), d.honey, 0.037)
	g.rod(root, Vector3(-1.58, 1.22, 0.22), Vector3(1.58, 1.22, 0.22), 0.027, d.brass)
	for sign_x: float in [-1.0, 1.0]:
		g.sphere(root, Vector3(sign_x * 1.61, 1.22, 0.22), Vector3.ONE * 0.093, d.brass)
		for fold: int in range(5):
			var x := sign_x * (1.09 + (fold * 0.11))
			var drape_height := 0.89 + sin(fold * 0.6) * 0.28
			var fabric := d.teal if stage >= 3 else d.rust
			g.cylinder(root, Vector3(x, 1.17 - drape_height * 0.48, 0.235 + (fold % 2) * 0.064),
				0.083, drape_height, fabric, Vector3(0, 0, sign_x * (4 + fold)), 0.072, 10)
			g.ring(root, Vector3(x, 1.21, 0.22), 0.048, 0.017, d.brass, Vector3(0, 0, 90))
	g.bevel_box(root, Vector3(0, -0.098, 0.16), Vector3(0.21, 0.023, 0.045), d.brass, 0.006)

func door(root: Node3D, stage: int) -> void:
	var paint := d.teal if stage > 1 else d.walnut
	g.bevel_box(root, Vector3(0, 1.49, -0.034), Vector3(1.78, 2.98, 0.24), d.walnut, 0.052)
	g.bevel_box(root, Vector3(0, 1.48, 0.105), Vector3(1.52, 2.81, 0.13), paint, 0.043)
	for x: float in [-0.816, 0.816]:
		g.bevel_box(root, Vector3(x, 1.50, 0.17), Vector3(0.15, 2.99, 0.12), d.oak, 0.03)
	g.bevel_box(root, Vector3(0, 2.96, 0.17), Vector3(1.77, 0.16, 0.13), d.oak, 0.03)
	g.bevel_box(root, Vector3(0, 0.07, 0.20), Vector3(1.75, 0.12, 0.25), d.aged, 0.02)
	for y: float in [0.62, 1.16, 2.28]:
		g.bevel_box(root, Vector3(0, y, 0.181), Vector3(1.21, 0.41, 0.045), d.walnut, 0.026)
		g.bevel_box(root, Vector3(0, y, 0.212), Vector3(1.10, 0.32, 0.05), paint, 0.019)
	g.bevel_box(root, Vector3(0, 1.80, 0.19), Vector3(1.22, 0.41, 0.043), d.walnut, 0.026)
	g.bevel_box(root, Vector3(0, 1.80, 0.219), Vector3(1.13, 0.33, 0.033), g.plain("d6b071", 0.23, 0.41, 0.16), 0.014)
	for x: float in [-0.39, -0.13, 0.13, 0.39]:
		g.bevel_box(root, Vector3(x, 1.80, 0.24), Vector3(0.027, 0.36, 0.042), d.walnut, 0.007)
	g.sphere(root, Vector3(0.58, 1.37, 0.28), Vector3.ONE * 0.105, d.brass)
	g.bevel_box(root, Vector3(0, 3.29, 0.111), Vector3(1.92, 0.45, 0.11), d.walnut, 0.052)
	g.bevel_box(root, Vector3(0, 3.29, 0.176), Vector3(1.74, 0.34, 0.032), d.teal, 0.029)
	g.label(root, "REPAIR SHOP" if stage < 5 else "MUSEUM", Vector3(0, 3.30, 0.201), 0.151, "eed6aa")

func rack(root: Node3D, stage: int) -> void:
	g.bevel_box(root, Vector3(0, 1.42, 0), Vector3(2.48, 2.73, 0.16), d.walnut)
	for y: float in [0.4, 1.18, 1.93, 2.69]:
		g.bevel_box(root, Vector3(0, y, 0.31), Vector3(2.56, 0.125, 0.67), d.oak, 0.03)
	for x: float in [-1.16, 1.16]:
		g.bevel_box(root, Vector3(x, 1.46, 0.31), Vector3(0.14, 2.86, 0.66), d.walnut, 0.03)
		for y: float in [0.40, 1.18, 1.93, 2.69]:
			g.cylinder(root, Vector3(x, y, 0.65), 0.025, 0.02, d.brass, Vector3(90, 0, 0), -1, 8)
	for index: int in range(3):
		d.box(root, Vector3(-0.83 + 0.65 * index, 0.47, 0.25), Vector3(0.54, 0.32 + index * 0.055, 0.49),
			d.teal if index != 1 else d.rust, ["LENSES", "BELTS", "WIRE"][index])
	d.books(root, Vector3(-1.01, 1.25, 0.37), 6, 7831)
	d.box(root, Vector3(0.80, 1.25, 0.31), Vector3(0.44, 0.28, 0.48), d.rust, "PINS")
	for index: int in range(3):
		var x := -0.90 + index * 0.33
		g.cylinder(root, Vector3(x, 2.13 + (index % 2) * 0.05, 0.37), 0.14, 0.32 + (index % 2) * 0.08,
			d.teal if index == 1 else d.aged, Vector3.ZERO, 0.13)
		g.cylinder(root, Vector3(x, 2.31 + (index % 2) * 0.10, 0.37), 0.146, 0.063, d.brass)
	d.box(root, Vector3(0.72, 2.00, 0.31), Vector3(0.68, 0.30, 0.49), d.walnut, "BELLOWS")
	for i: int in range(2):
		d.box(root, Vector3(0.57, 2.75 + i * 0.26, 0.22), Vector3(0.83 - i * 0.17, 0.25, 0.52),
			d.rust if i == 1 else d.teal)
	if stage > 2:
		g.bevel_box(root, Vector3(0, 2.63, 0.59), Vector3(2.28, 0.047, 0.077), d.brass, 0.012)

func tool_wall(root: Node3D) -> void:
	g.bevel_box(root, Vector3(0, 0, 0), Vector3(2.18, 1.28, 0.13), d.walnut, 0.045)
	g.bevel_box(root, Vector3(0, 0, 0.077), Vector3(2.02, 1.12, 0.06), d.oak, 0.028)
	for row: int in range(5):
		for col: int in range(12):
			g.cylinder(root, Vector3(-0.885 + col * 0.16, -0.4 + row * 0.20, 0.112), 0.018, 0.01, d.walnut,
				Vector3(90, 0, 0), -1, 6, false)
	for i: int in range(5):
		var angles := Vector3(90, 0, i * 12.0 - 8.0)
		var at := Vector3(-0.77 + i * 0.38, 0.28 - (i % 2) * 0.23, 0.174)
		g.rod(root, at - Vector3.UP * 0.27, at + Vector3.UP * 0.1, 0.028, d.iron, 8)
		g.cylinder(root, at - Vector3.UP * 0.24, 0.059, 0.218, d.rust if i % 3 == 1 else d.teal,
			Vector3(0, 0, 7 * i), 0.046, 8)
		g.ring(root, at + Vector3.UP * 0.13, 0.071 + i * 0.004, 0.035, d.iron, angles)

func blueprint(root: Node3D, title: String, dimensions: Vector2) -> void:
	var navy := g.plain("36575e")
	g.bevel_box(root, Vector3.ZERO, Vector3(dimensions.x + 0.083, dimensions.y + 0.081, 0.095), d.walnut, 0.024)
	g.bevel_box(root, Vector3(0, 0, 0.055), Vector3(dimensions.x, dimensions.y, 0.034), navy, 0.018)
	g.label(root, title, Vector3(0, dimensions.y * 0.35, 0.08), dimensions.y * 0.105, "f0d7ab")
	var outline := g.plain("88a796")
	for row: int in range(6):
		var y := -dimensions.y * 0.37 + row * dimensions.y * 0.12
		g.bevel_box(root, Vector3(0, y, 0.078), Vector3(dimensions.x * 0.84, 0.006, 0.004), outline,
			0.001, Vector3.ZERO, false)
	for column: int in range(9):
		var x := (column * 0.10 - 0.4) * dimensions.x
		g.bevel_box(root, Vector3(x, -0.057, 0.078), Vector3(0.006, dimensions.y * 0.63, 0.004), outline,
			0.001, Vector3.ZERO, false)
	g.ring(root, Vector3(-0.20 * dimensions.x, 0, 0.087), 0.157 * dimensions.y, 0.014, d.cream,
		Vector3(90, 0, 0))
	g.ring(root, Vector3(0.13 * dimensions.x, -0.12 * dimensions.y, 0.087), 0.109 * dimensions.y, 0.012, d.cream,
		Vector3(90, 0, 0))
	g.rod(root, Vector3(-0.20 * dimensions.x, 0, 0.089), Vector3(0.13 * dimensions.x, -0.12 * dimensions.y, 0.089), 0.009, d.cream, 5)

func photo(root: Node3D, title: String, angle: float) -> void:
	root.rotation_degrees.z = angle
	g.bevel_box(root, Vector3.ZERO, Vector3(0.58, 0.72, 0.12), d.aged, 0.028)
	g.bevel_box(root, Vector3(0, 0, 0.069), Vector3(0.49, 0.62, 0.027), d.paper, 0.012)
	g.bevel_box(root, Vector3(0, 0.037, 0.087), Vector3(0.40, 0.44, 0.012),
		g.plain("c29464"), 0.008, Vector3.ZERO, false)
	g.sphere(root, Vector3(-0.08, -0.050, 0.095), Vector3(0.22, 0.26, 0.016), d.aged, Vector3.ZERO, false)
	g.sphere(root, Vector3(-0.08, 0.082, 0.1), Vector3(0.094, 0.109, 0.014), d.paper, Vector3.ZERO, false)
	g.sphere(root, Vector3(0.105, -0.096, 0.095), Vector3(0.16, 0.21, 0.02), d.walnut, Vector3.ZERO, false)
	g.sphere(root, Vector3(0.105, 0.022, 0.1), Vector3(0.081, 0.096, 0.02), d.paper, Vector3.ZERO, false)
	g.label(root, title, Vector3(0, -0.239, 0.09), 0.050, "68503a")

func counter(root: Node3D, stage: int) -> void:
	g.bevel_box(root, Vector3(0, 0.56, 0), Vector3(2.02, 1.06, 0.98), d.walnut, 0.061)
	g.bevel_box(root, Vector3(0, 1.13, 0), Vector3(2.24, 0.16, 1.15), d.honey, 0.058)
	g.bevel_box(root, Vector3(0, 0.56, 0.521), Vector3(1.80, 0.62, 0.075), d.teal, 0.042)
	g.bevel_box(root, Vector3(0, 0.56, 0.562), Vector3(1.63, 0.46, 0.032), d.oak, 0.018)
	g.label(root, "DROP-OFF" if stage == 1 else "ORDERS", Vector3(0, 0.57, 0.586), 0.171, "ffe1a8")
	g.cylinder(root, Vector3(-0.74, 1.249, 0.32), 0.119, 0.07, d.iron, Vector3.ZERO, 0.103)
	g.sphere(root, Vector3(-0.74, 1.29, 0.32), Vector3(0.211, 0.169, 0.211), d.brass)
	g.cylinder(root, Vector3(-0.74, 1.37, 0.32), 0.026, 0.052, d.gold)
	d.box(root, Vector3(0.61, 1.21, -0.10), Vector3(0.62, 0.29, 0.40), d.teal, "PAID")
	g.bevel_box(root, Vector3(-0.17, 1.225, 0.22), Vector3(0.47, 0.032, 0.37), d.paper, 0.008,
		Vector3(0, 7, 0), false)
	g.label(root, "RECEIPTS", Vector3(-0.17, 1.25, 0.22), 0.059, "805438", Vector3(-90, -7, 0))

func writing_desk(root: Node3D, stage: int) -> void:
	for x: float in [-0.84, 0.84]:
		for z: float in [-0.44, 0.44]:
			g.bevel_box(root, Vector3(x, 0.52, z), Vector3(0.13, 1.07, 0.17), d.walnut, 0.025)
	g.bevel_box(root, Vector3(0, 1.11, 0), Vector3(1.98, 0.166, 1.18), d.oak, 0.048)
	g.bevel_box(root, Vector3(0.22, 1.203, 0.18), Vector3(1.11, 0.021, 0.61), d.teal, 0.015)
	d.drawer(root, Vector3(-0.51, 0.91, 0.52), 0.8, 0.22, d.oak)
	d.drawer(root, Vector3(0.49, 0.91, 0.52), 0.8, 0.22, d.oak)
	for i: int in range(3):
		g.bevel_box(root, Vector3(0.16, 1.228 + i * 0.014, 0.24), Vector3(0.58, 0.015, 0.42), d.paper,
			0.004, Vector3(0, -15 + i * 6, 0))
	g.label(root, "FIELD NOTES", Vector3(0.16, 1.268, 0.24), 0.064, "654937", Vector3(-90, 3, 0))
	d.books(root, Vector3(0.07, 1.195, -0.36), 5, 7362)
	if stage >= 4:
		g.cylinder(root, Vector3(-0.64, 1.22, 0.12), 0.24, 0.058, d.brass)
		g.rod(root, Vector3(-0.64, 1.28, 0.12), Vector3(-0.64, 1.61, 0.12), 0.033, d.brass)
		g.ring(root, Vector3(-0.64, 1.74, 0.12), 0.18, 0.036, d.brass, Vector3(44, 21, 0))
