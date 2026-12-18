class_name WorkshopDressing
extends RefCounted
## Authored furniture and set dressing drawn from the shared workshop geometry kit.

var g: WorkshopGeometry
var walnut: Material
var oak: Material
var honey: Material
var cream: Material
var paper: Material
var teal: Material
var rust: Material
var brass: Material
var aged: Material
var iron: Material
var gold: Material
var green: Material
var dark_green: Material

func _init(geometry: WorkshopGeometry) -> void:
	g = geometry
	walnut = g.timber("67422f", "281b16", 0.61)
	oak = g.timber("ac7245", "533627", 0.53)
	honey = g.timber("c48f58", "784831", 0.47)
	cream = g.plain("e7cfa5", 0.0, 0.86)
	paper = g.plain("f1d49e", 0.0, 0.92)
	teal = g.plain("285b59", 0.14)
	rust = g.plain("a64e32", 0.16)
	brass = g.plain("ad7737", 0.66, 0.37)
	aged = g.plain("725141", 0.41, 0.58)
	iron = g.plain("384449", 0.44, 0.39)
	gold = g.plain("efbc68", 0.46, 0.32)
	green = g.plain("667547", 0.0, 0.88)
	dark_green = g.plain("424f33", 0.0, 0.89)

func bench(root: Node3D, stage: int, upgrades: Dictionary) -> void:
	var wood := walnut if stage > 2 else oak
	g.bevel_box(root, Vector3(0, 1.12, 0.0), Vector3(3.92, 0.27, 1.85), wood, 0.07)
	for row: int in range(7):
		g.bevel_box(root, Vector3(0, 1.23, (row - 3) * 0.255), Vector3(3.89, 0.09, 0.253),
			honey if row % 3 == 0 else oak, 0.012)
	for x: float in [-1.66, 1.66]:
		for z: float in [-0.66, 0.66]:
			g.bevel_box(root, Vector3(x, 0.60, z), Vector3(0.25, 1.22, 0.26), wood, 0.042)
			g.bevel_box(root, Vector3(x, 0.15, z), Vector3(0.27, 0.13, 0.29), iron if stage > 2 else walnut, 0.03)
			for dy: float in [0.99, 0.29]:
				g.cylinder(root, Vector3(x, dy, z + 0.141), 0.026, 0.022, brass, Vector3(90, 0, 0), -1, 8)
	for z: float in [-0.65, 0.65]:
		g.bevel_box(root, Vector3(0, 0.29, z), Vector3(3.5, 0.12, 0.11), wood)
	g.bevel_box(root, Vector3(-0.25, 0.46, 0), Vector3(2.67, 0.10, 1.38), walnut)
	for col: int in range(2):
		drawer(root, Vector3(-1.08 + col * 0.94, 0.88, 0.71), 0.86, 0.22, oak)
	box(root, Vector3(-0.58, 0.51, -0.09), Vector3(0.82, 0.31, 0.58), teal, "SPRINGS")
	g.bevel_box(root, Vector3(0.25, 1.283, -0.06), Vector3(2.02, 0.026, 1.38), teal, 0.022)
	var seam := g.plain("688578")
	for x: float in [-0.701, 1.20]:
		g.bevel_box(root, Vector3(x, 1.297, -0.06), Vector3(0.012, 0.006, 1.27), seam, 0.002, Vector3.ZERO, false)
	for z: float in [-0.687, 0.565]:
		g.bevel_box(root, Vector3(0.25, 1.297, z), Vector3(1.91, 0.006, 0.012), seam, 0.002, Vector3.ZERO, false)
	g.bevel_box(root, Vector3(-1.54, 1.30, 0.54), Vector3(0.64, 0.025, 0.47), paper, 0.01, Vector3(0, 17, 0), false)
	g.label(root, "M. VALE\nJOB No. 001", Vector3(-1.55, 1.316, 0.54), 0.073, "764b33", Vector3(-90, -17, 0))
	var vise := g.group(root, Vector3(1.62, 1.24, 0.59))
	g.bevel_box(vise, Vector3(0, 0.02, 0), Vector3(0.43, 0.14, 0.50), iron)
	for z: float in [-0.18, 0.22]:
		g.bevel_box(vise, Vector3(0, 0.15, z), Vector3(0.46, 0.16, 0.12), teal)
		g.bevel_box(vise, Vector3(0, 0.2, z), Vector3(0.47, 0.055, 0.126), aged)
	g.cylinder(vise, Vector3(0, 0, 0.34), 0.045, 0.25, brass, Vector3(90, 0, 0))
	g.rod(vise, Vector3(-0.21, -0.09, 0.42), Vector3(0.18, 0.12, 0.42), 0.026, aged)
	screwdriver(root, Vector3(-0.94, 1.33, 0.03), 31.0, rust)
	screwdriver(root, Vector3(-0.96, 1.32, 0.31), -7.0, brass)
	for index: int in range(4):
		g.cylinder(root, Vector3(1.48 + index * 0.10, 1.296, -0.23 + sin(index) * 0.11), 0.036, 0.036, brass,
			Vector3.ZERO, -1.0, 6, false)
	brush(root, Vector3(1.58, 1.31, -0.60), 25.0)
	if int(upgrades.get("reinforced_bench", 0)) > 0 or stage > 2:
		for x: float in [-1.86, 1.86]:
			g.bevel_box(root, Vector3(x, 1.15, 0.84), Vector3(0.17, 0.26, 0.105), brass, 0.029)
	if int(upgrades.get("component_organizer", 0)) > 0 or stage > 2:
		box(root, Vector3(1.39, 1.27, -0.56), Vector3(0.53, 0.19, 0.44), rust, "PARTS")

func desk_lamp(root: Node3D, high_quality: bool) -> Vector3:
	g.cylinder(root, Vector3(0, 0.043, 0), 0.22, 0.085, iron, Vector3.ZERO, 0.17)
	g.cylinder(root, Vector3(0, 0.088, 0), 0.16, 0.04, brass)
	g.rod(root, Vector3(0, 0.10, 0), Vector3(-0.11, 0.72, -0.07), 0.032, brass)
	g.rod(root, Vector3(-0.11, 0.72, -0.07), Vector3(0.31, 0.92, 0.0), 0.028, brass)
	for at: Vector3 in [Vector3(0, 0.12, 0), Vector3(-0.11, 0.72, -0.07), Vector3(0.31, 0.90, 0.0)]:
		g.sphere(root, at, Vector3.ONE * 0.10, brass)
	var shade := g.group(root, Vector3(0.37, 0.82, 0.0), Vector3(0, 0, 21))
	g.cylinder(shade, Vector3(0, 0.025, 0), 0.265, 0.24, teal if high_quality else rust, Vector3.ZERO, 0.10, 24)
	g.ring(shade, Vector3(0, -0.099, 0), 0.258, 0.035, brass)
	g.cylinder(shade, Vector3(0, -0.102, 0), 0.235, 0.012, g.plain("ffe0a2", 0.0, 0.65, 0.92), Vector3.ZERO,
		0.236, 24, false)
	g.sphere(shade, Vector3(0, -0.117, 0), Vector3(0.12, 0.077, 0.12), g.plain("ffedb5", 0.0, 0.7, 1.25),
		Vector3.ZERO, false)
	return Vector3(0.36, 0.70, 0.04)

func cabinet(root: Node3D, width: float, height: float, stage: int, slots: Array[Transform3D], rows: int, columns: int) -> void:
	var trim := brass if stage > 2 else oak
	var left := width * -0.5 + 0.08
	var right := -left
	g.bevel_box(root, Vector3(0, height / 2.0, -0.385), Vector3(width, height, 0.14), walnut)
	g.bevel_box(root, Vector3(0, 0.32, 0.02), Vector3(width + 0.12, 0.48, 0.91), walnut, 0.035)
	g.bevel_box(root, Vector3(0, 0.12, 0.02), Vector3(width + 0.18, 0.18, 0.97), oak, 0.045)
	g.bevel_box(root, Vector3(0, height, 0.02), Vector3(width + 0.22, 0.18, 0.97), oak, 0.046)
	for x: float in [left, right]:
		g.bevel_box(root, Vector3(x, height * 0.52, 0.03), Vector3(0.16, height, 0.84), walnut)
		g.bevel_box(root, Vector3(x, height * 0.54, 0.47), Vector3(0.073, height - 0.28, 0.046), trim, 0.01)
	for row: int in range(rows):
		var y := 0.64 + row * ((height - 0.65) / float(rows))
		g.bevel_box(root, Vector3(0, y, 0), Vector3(width - 0.18, 0.13, 0.81), honey, 0.021)
		g.bevel_box(root, Vector3(0, y - 0.007, 0.423), Vector3(width - 0.12, 0.055, 0.028), trim, 0.008)
		for col: int in range(columns):
			var x := (col - (columns - 1) / 2.0) * width / (columns + 0.18)
			slots.append(root.transform * Transform3D(Basis.IDENTITY, Vector3(x, y + 0.089, 0.08)))
			g.bevel_box(root, Vector3(x, y + 0.077, 0.073), Vector3(width / (columns + 0.97), 0.025, 0.52), teal, 0.013)
			g.bevel_box(root, Vector3(x, y - 0.03, 0.445), Vector3(0.24, 0.064, 0.021), brass, 0.006)
			g.label(root, "%02d" % slots.size(), Vector3(x, y - 0.03, 0.459), 0.057, "291d18")
	for col: int in range(3):
		drawer(root, Vector3((col - 1) * width / 3.06, 0.35, 0.49), width / 3.35, 0.27, oak)
	if stage >= 3:
		var glass := g.glow("adc8b8", 0.23)
		for x: float in [left + 0.082, right - 0.082]:
			g.decal(root, Vector3(x, (height + 0.63) * 0.5, 0.03), Vector2(0.81, height - 0.72),
				glass, Vector3(0, 90, 0))
		g.bevel_box(root, Vector3(0, height - 0.14, 0.25), Vector3(width * 0.83, 0.07, 0.09),
			g.plain("ffca70", 0.13, 0.52, 0.43), 0.021, Vector3.ZERO, false)

func drawer(root: Node3D, at: Vector3, width: float, height: float, material: Material) -> void:
	var item := g.group(root, at)
	g.bevel_box(item, Vector3.ZERO, Vector3(width, height, 0.084), material, 0.026)
	g.bevel_box(item, Vector3(0, 0, 0.052), Vector3(width * 0.42, height * 0.34, 0.022), brass, 0.015)
	g.rod(item, Vector3(-width * 0.15, 0, 0.08), Vector3(width * 0.15, 0, 0.08), 0.021, iron)

func crate(root: Node3D, at: Vector3, size: Vector3, angle: float, mark: String) -> void:
	var item := g.group(root, at, Vector3(0, angle, 0))
	var wall_thickness := 0.09
	g.bevel_box(item, Vector3(0, 0.09, 0), Vector3(size.x, 0.16, size.z), walnut)
	for index: int in range(3):
		var y := 0.21 + index * ((size.y - 0.13) / 3.0)
		var board_height := (size.y - 0.15) / 3.0
		for z: float in [-size.z / 2.0, size.z / 2.0]:
			g.bevel_box(item, Vector3(0, y, z), Vector3(size.x, board_height, wall_thickness),
				honey if index == 1 else oak, 0.013)
		for x: float in [-size.x / 2.0, size.x / 2.0]:
			g.bevel_box(item, Vector3(x, y, 0), Vector3(wall_thickness, board_height, size.z), oak, 0.013)
	for x: float in [-(size.x * 0.5 - 0.10), size.x * 0.5 - 0.10]:
		for z: float in [-size.z * 0.5 - 0.055, size.z * 0.5 + 0.055]:
			g.bevel_box(item, Vector3(x, size.y * 0.51, z), Vector3(0.13, size.y * 0.93, 0.045), walnut, 0.014)
			for y: float in [size.y * 0.17, size.y * 0.75]:
				g.cylinder(item, Vector3(x, y, z + 0.026), 0.018, 0.012, iron, Vector3(90, 0, 0), -1, 6)
	g.bevel_box(item, Vector3(0, size.y * 0.53, size.z * 0.5 + 0.053), Vector3(size.x * 0.53, 0.145, 0.018),
		paper, 0.005, Vector3(0, 0, -5), false)
	g.label(item, mark, Vector3(0, size.y * 0.53, size.z * 0.5 + 0.068), 0.083, "805839", Vector3(0, 0, -5))

func box(root: Node3D, at: Vector3, size: Vector3, material: Material, mark: String = "") -> void:
	g.bevel_box(root, at + Vector3(0, size.y * 0.46, 0), size * Vector3(1, 0.93, 1), material, 0.028)
	g.bevel_box(root, at + Vector3(0, size.y - 0.035, 0), Vector3(size.x + 0.029, 0.071, size.z + 0.029), material, 0.014)
	g.bevel_box(root, at + Vector3(0, size.y / 2.5, size.z / 2.0 + 0.006), Vector3(size.x * 0.47, 0.077, 0.023), brass, 0.011)
	if not mark.is_empty():
		g.label(root, mark, at + Vector3(0, size.y / 2.5, size.z / 2.0 + 0.021), 0.053, "231914")

func books(root: Node3D, at: Vector3, count: int, seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var bindings: Array[Material] = [teal, rust, green, walnut, iron]
	var x := at.x
	for index: int in range(count):
		var h := rng.randf_range(0.33, 0.61)
		var w := rng.randf_range(0.10, 0.21)
		var binding: Material = bindings[index % bindings.size()]
		x += w / 2.0
		var center := Vector3(x, at.y + h / 2.0, at.z + rng.randf_range(-0.055, 0.055))
		g.bevel_box(root, center, Vector3(w, h, 0.24), binding, 0.014)
		g.bevel_box(root, center + Vector3(0, 0.0, -0.025), Vector3(w * 0.7, h - 0.035, 0.235), paper, 0.009)
		for row: float in [-0.36, 0.32, 0.39]:
			g.bevel_box(root, center + Vector3(0, h * row, 0.123), Vector3(w * 0.72, 0.015, 0.009), brass,
				0.004, Vector3.ZERO, false)
		x += w * 0.64

func plant_pot(root: Node3D, size: float) -> void:
	g.cylinder(root, Vector3(0, size * 0.24, 0), size * 0.23, size * 0.48, rust, Vector3.ZERO,
		size * 0.36)
	g.ring(root, Vector3(0, size * 0.49, 0), size * 0.35, size * 0.056, brass)
	g.cylinder(root, Vector3(0, size * 0.467, 0), size * 0.318, size * 0.04, walnut)

func plant_leaves(root: Node3D, size: float, seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for index: int in range(8):
		var angle := index * 2.399963 + rng.randf_range(-0.37, 0.37)
		var radius := rng.randf_range(0.17, 0.58) * size
		var height := rng.randf_range(0.31, 0.88) * size
		var point := Vector3(cos(angle) * radius, height, sin(angle) * radius)
		g.rod(root, Vector3.ZERO, point, size * 0.024, dark_green, 6)
		var direction := Vector3(cos(angle), 0.45, sin(angle)).normalized()
		var leaf := g.group(root, point + direction * size * 0.155)
		leaf.basis = Basis(Quaternion(Vector3.UP, direction))
		g.sphere(leaf, Vector3.ZERO, Vector3(size * 0.31, size * 0.45, size * 0.086),
			green if index % 3 != 1 else dark_green)

func stool(root: Node3D) -> void:
	for i: int in range(4):
		var angle := PI * 0.25 + i * PI * 0.5
		var spread := Vector3(cos(angle), 0, sin(angle))
		g.rod(root, spread * 0.435 + Vector3.UP * 0.04, spread * 0.27 + Vector3.UP * 0.61, 0.077, walnut, 12)
		g.rod(root, spread * 0.39 + Vector3.UP * 0.20,
			spread.rotated(Vector3.UP, PI * 0.5) * 0.39 + Vector3.UP * 0.20, 0.034, brass, 12)
	g.cylinder(root, Vector3(0, 0.64, 0), 0.43, 0.14, honey, Vector3.ZERO, 0.422, 32)
	g.cylinder(root, Vector3(0, 0.716, 0), 0.396, 0.075, rust, Vector3.ZERO, 0.382, 32)

func screwdriver(root: Node3D, at: Vector3, yaw: float, grip: Material) -> void:
	var item := g.group(root, at, Vector3(0, yaw, 0))
	g.cylinder(item, Vector3(0, 0, 0), 0.044, 0.25, grip, Vector3(90, 0, 0), 0.050, 9)
	g.cylinder(item, Vector3(0, 0, -0.22), 0.015, 0.19, iron, Vector3(90, 0, 0), -1, 8)
	g.bevel_box(item, Vector3(0, 0, -0.32), Vector3(0.04, 0.012, 0.035), iron, 0.004)
	g.ring(item, Vector3(0, 0, -0.111), 0.041, 0.012, brass, Vector3(90, 0, 0))

func brush(root: Node3D, at: Vector3, yaw: float) -> void:
	var item := g.group(root, at, Vector3(0, yaw, 0))
	g.bevel_box(item, Vector3(0, 0.038, -0.1), Vector3(0.18, 0.065, 0.37), walnut, 0.025)
	g.cylinder(item, Vector3(0, 0.034, 0.18), 0.028, 0.28, honey, Vector3(90, 0, 0), 0.039, 9)
	for x: float in [-0.065, -0.019, 0.028, 0.074]:
		g.bevel_box(item, Vector3(x, 0.01, -0.12), Vector3(0.033, 0.043, 0.29), paper, 0.007)

func clock_body(root: Node3D) -> void:
	g.cylinder(root, Vector3.ZERO, 0.52, 0.15, walnut, Vector3(90, 0, 0), -1, 32)
	g.cylinder(root, Vector3(0, 0, 0.081), 0.437, 0.024, paper, Vector3(90, 0, 0), -1, 32)
	g.ring(root, Vector3(0, 0, 0.10), 0.445, 0.045, brass, Vector3(90, 0, 0))
	for mark: int in range(12):
		var angle := mark * TAU / 12.0
		var at := Vector3(sin(angle), cos(angle), 0) * 0.38 + Vector3.BACK * 0.10
		g.bevel_box(root, at, Vector3(0.028, 0.063 if mark % 3 == 0 else 0.035, 0.012), iron, 0.003,
			Vector3(0, 0, -rad_to_deg(angle)), false)

func fan_body(root: Node3D) -> void:
	g.cylinder(root, Vector3(0, 0.057, 0), 0.25, 0.10, teal, Vector3.ZERO, 0.194)
	g.rod(root, Vector3.UP * 0.10, Vector3(0, 0.49, -0.06), 0.073, iron)
	g.cylinder(root, Vector3(0, 0.51, -0.066), 0.153, 0.13, teal, Vector3(90, 0, 0), -1, 18)
	g.ring(root, Vector3(0, 0.51, 0.09), 0.365, 0.04, brass, Vector3(90, 0, 0))
	g.ring(root, Vector3(0, 0.51, 0.027), 0.343, 0.026, iron, Vector3(90, 0, 0))
	for mark: int in range(16):
		var angle := mark * TAU / 16.0
		var point := Vector3(sin(angle) * 0.348, 0.51 + cos(angle) * 0.348, 0)
		g.rod(root, point + Vector3.BACK * 0.03, point * Vector3(1, 1, 0) + Vector3.BACK * 0.09, 0.011, brass, 6)

func fan_blades(root: Node3D) -> void:
	for mark: int in range(4):
		var blade := g.group(root, Vector3.ZERO, Vector3(0, 0, 90.0 * mark))
		g.sphere(blade, Vector3(0.047, 0.174, 0), Vector3(0.18, 0.326, 0.034), rust, Vector3(0, 0, -22))
	g.cylinder(root, Vector3(0, 0, 0.05), 0.077, 0.08, brass, Vector3(90, 0, 0), -1, 18)
