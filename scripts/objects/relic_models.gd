extends "res://scripts/objects/model_kit.gd"


func captains_compass() -> void:
	var angled := assembly(Vector3(0, 0.249, 0.06), Vector3(-52, 0, 0))
	disc(Vector3.ZERO, 0.518, 0.244, WALNUT, "wood", angled)
	for z: float in [-0.086, 0.071, 0.128]:
		ring(Vector3(0, 0, z), 0.513, 0.044, BRASS, "brass", angled)
	disc(Vector3(0, 0, 0.124), 0.454, 0.045, PAPER, "enamel", angled)
	ring(Vector3(0, 0, 0.154), 0.362, 0.021, RUST, "metal", angled)
	for index: int in 4:
		var angle: float = TAU * float(index) / 4.0
		front_text(Vector3(sin(angle) * 0.39, cos(angle) * 0.39, 0.159), ["N", "E", "S", "W"][index], 0.079, INK, angled)
	var needle := joint(Vector3(0, 0, 0.174), Vector3.BACK, 1.61, 0.29, -0.35, angled)
	ball(Vector3(0, 0.157, 0), Vector3(0.112, 0.322, 0.043), CRIMSON, "enamel", needle)
	ball(Vector3(0, -0.157, 0), Vector3(0.112, 0.325, 0.043), NAVY, "enamel", needle)
	disc(Vector3(0, 0, 0.027), 0.061, 0.048, BRASS, "brass", needle)
	var lid := assembly(Vector3(0, 0.65, -0.425), Vector3(17, 0, 0))
	disc(Vector3.ZERO, 0.518, 0.095, BRASS, "brass", lid)
	disc(Vector3(0, 0, 0.051), 0.449, 0.028, TEAL, "enamel", lid)
	ring(Vector3(0, 0, 0.077), 0.409, 0.019, LIGHT_BRASS, "brass", lid)
	front_text(Vector3(0, 0.099, 0.077), "NORTHBOUND", 0.57, LIGHT_BRASS, lid)
	front_text(Vector3(0, -0.10, 0.077), "E. REED", 0.35, IVORY, lid)


func royal_music_box() -> void:
	var blue := Color("#2e557d")
	for side: float in [-1.0, 1.0]:
		for z: float in [-0.225, 0.225]:
			ball(Vector3(side * 0.435, 0.07, z), Vector3(0.179, 0.145, 0.17), GOLD, "brass")
	box(Vector3(0, 0.283, 0), Vector3(1.176, 0.361, 0.691), blue, "enamel", 0.088)
	box(Vector3(0, 0.443, 0), Vector3(1.21, 0.078, 0.727), GOLD, "brass", 0.032)
	var lid := assembly(Vector3(0, 0.516, -0.297), Vector3(-71, 0, 0))
	box(Vector3(0, 0, 0.338), Vector3(1.182, 0.087, 0.681), blue, "enamel", 0.089, lid)
	box(Vector3(0, -0.052, 0.338), Vector3(0.994, 0.037, 0.537), LIGHT_BRASS, "brass", 0.057, lid)
	box(Vector3(0, -0.078, 0.335), Vector3(0.905, 0.024, 0.457), SKY, "glass", 0.047, lid)
	for x: float in [-0.472, 0.472]:
		ring(Vector3(x, 0.29, 0.349), 0.062, 0.023, GOLD, "brass")
		ball(Vector3(x, 0.289, 0.382), Vector3(0.073, 0.071, 0.039), Color("#963e55"), "glass")
	cylinder(Vector3(0, 0.488, 0.095), 0.34, 0.05, CRIMSON, "cloth")
	var centerpiece := joint(Vector3(0, 0.522, 0.099), Vector3.UP, 0.98)
	ball(Vector3(0, 0.12, 0), Vector3(0.339, 0.26, 0.41), IVORY, "enamel", centerpiece)
	tube(PackedVector3Array([Vector3(0, 0.17, 0.103), Vector3(0, 0.302, 0.17), Vector3(0, 0.394, 0.091), Vector3(0, 0.369, -0.003)]), 0.051, IVORY, "enamel", centerpiece)
	ball(Vector3(0, 0.354, -0.035), Vector3(0.09, 0.076, 0.15), GOLD, "brass", centerpiece)
	for side: float in [-1.0, 1.0]:
		ball(Vector3(side * 0.141, 0.194, -0.027), Vector3(0.103, 0.173, 0.286), GOLD, "brass", centerpiece).rotation_degrees.x = 39.0
	front_text(Vector3(0, 0.277, 0.353), "A  ROYAL  GIFT", 0.56, LIGHT_BRASS)


func lost_inventors_notebook() -> void:
	var pages := assembly(Vector3(0, 0.142, 0.04), Vector3(0, -12, 0))
	for side: float in [-1.0, 1.0]:
		var cover := assembly(Vector3(side * 0.367, 0.0, 0), Vector3(0, 0, side * 9.0), pages)
		box(Vector3.ZERO, Vector3(0.757, 0.101, 0.89), WALNUT, "cloth", 0.044, cover)
		for index: int in 6:
			box(Vector3(-side * 0.014, 0.051 + index * 0.014, 0), Vector3(0.683, 0.015, 0.827), PAPER.darkened((index % 2) * 0.062), "paper", 0.007, cover)
		var sheet := assembly(Vector3(0, 0.133, 0.01), Vector3(-90, 0, 0), cover)
		front_text(Vector3(0, 0.277, 0.001), "MERIDIAN NOTES" if side < 0.0 else "Figure 12.", 0.481, INK, sheet)
		if side < 0.0:
			for index: int in 5:
				box(Vector3(-0.033, 0.148 - index * 0.051, 0.004), Vector3(0.49 - (index % 2) * 0.104, 0.01, 0.006), INK, "paper", 0.0, sheet)
		else:
			for radius: float in [0.092, 0.151, 0.228]:
				ring(Vector3(0, -0.079, 0.004), radius, 0.009, NAVY, "paper", sheet)
			rod(Vector3(-0.192, -0.203, 0.004), Vector3(0.192, 0.074, 0.004), 0.009, NAVY, "paper", sheet)
	rod(Vector3(0, 0.171, -0.401), Vector3(0, 0.158, 0.445), 0.023, WALNUT, "cloth", pages)
	box(Vector3(0.102, 0.143, 0.36), Vector3(0.071, 0.028, 0.482), CRIMSON, "cloth", 0.01).rotation_degrees.y = 18.0
	rod(Vector3(-0.45, 0.161, 0.492), Vector3(0.16, 0.237, 0.306), 0.025, TEAL, "enamel")
	ball(Vector3(-0.451, 0.155, 0.493), Vector3(0.094, 0.057, 0.058), GOLD, "brass")


func silver_automaton() -> void:
	cylinder(Vector3(0, 0.081, 0), 0.447, 0.158, NAVY, "enamel")
	cylinder(Vector3(0, 0.169, 0), 0.418, 0.070, SILVER, "metal")
	var torso := joint(Vector3(0, 0.96, 0), Vector3.UP, 1.79, 0.18)
	ball(Vector3(0, 0.011, 0), Vector3(0.58, 0.575, 0.364), SILVER, "metal", torso)
	disc(Vector3(0, 0.031, 0.195), 0.157, 0.054, DARK, "metal", torso)
	var core := joint(Vector3(0, 0.035, 0.228), Vector3.BACK, 2.34, 0.0, 0.0, torso)
	gear(Vector3.ZERO, 0.132, 12, GOLD, core)
	cylinder(Vector3(0, 0.31, 0), 0.074, 0.129, GOLD, "brass", torso)
	ball(Vector3(0, 0.469, 0.058), Vector3(0.421, 0.386, 0.339), SILVER, "metal", torso)
	box(Vector3(0, 0.496, 0.214), Vector3(0.307, 0.086, 0.045), DARK, "metal", 0.031, torso)
	for side: float in [-1.0, 1.0]:
		ball(Vector3(side * 0.084, 0.496, 0.241), Vector3(0.064, 0.052, 0.023), GREEN_GLOW, "glow", torso)
		var arm := joint(Vector3(side * 0.299, 0.129, 0), Vector3.RIGHT, 2.4, 0.48, side * PI * 0.5, torso)
		for at: Vector3 in [Vector3.ZERO, Vector3(side * 0.122, -0.208, 0.008), Vector3(side * 0.05, -0.362, 0.143)]:
			ball(at, Vector3.ONE * 0.162, SILVER, "metal", arm)
		rod(Vector3.ZERO, Vector3(side * 0.12, -0.211, 0.01), 0.051, GOLD, "brass", arm)
		rod(Vector3(side * 0.12, -0.211, 0.01), Vector3(side * 0.05, -0.36, 0.141), 0.061, SILVER, "metal", arm)
		rod(Vector3(side * 0.117, 0.762, 0), Vector3(side * 0.264, 0.441, 0.036), 0.081, SILVER)
		rod(Vector3(side * 0.264, 0.442, 0.036), Vector3(side * 0.195, 0.237, 0.032), 0.061, GOLD, "brass")
		ball(Vector3(side * 0.267, 0.442, 0.043), Vector3.ONE * 0.189, SILVER, "metal")
		box(Vector3(side * 0.198, 0.243, 0.065), Vector3(0.213, 0.088, 0.299), SILVER, "metal", 0.035)


func celestial_astrolabe() -> void:
	box(Vector3(0, 0.082, 0), Vector3(1.03, 0.163, 0.511), WALNUT, "wood", 0.046)
	var frame := assembly(Vector3(0, 0.748, 0), Vector3(-13, 0, -11))
	disc(Vector3.ZERO, 0.627, 0.091, BRASS, "brass", frame)
	disc(Vector3(0, 0, 0.058), 0.549, 0.031, NAVY, "enamel", frame)
	for radius: float in [0.24, 0.363, 0.469, 0.559, 0.613]:
		ring(Vector3(0, 0, 0.076), radius, 0.017, GOLD, "brass", frame)
	for index: int in 24:
		var angle: float = TAU * index / 24.0
		rod(Vector3(sin(angle) * 0.571, cos(angle) * 0.571, 0.078), Vector3(sin(angle) * 0.594, cos(angle) * 0.594, 0.078), 0.007, INK, "metal", frame)
	var rete := joint(Vector3(0, 0, 0.095), Vector3.BACK, 1.1, 0.0, 0.0, frame)
	ring(Vector3(0.081, 0.052, 0), 0.347, 0.032, LIGHT_BRASS, "brass", rete)
	tube(arc_points(Vector3(0.048, 0.098, 0), 0.337, -1.23, 1.73, 21), 0.018, GOLD, "brass", rete)
	for at: Vector3 in [Vector3(0.273, 0.245, 0), Vector3(-0.218, 0.211, 0), Vector3(0.086, -0.222, 0), Vector3(0.354, -0.12, 0)]:
		rod(Vector3.ZERO, at, 0.014, BRASS, "brass", rete)
		ball(at, Vector3.ONE * 0.072, WARM_GLOW, "glow", rete)
	disc(Vector3(0, 0, 0.041), 0.068, 0.052, GOLD, "brass", rete)
	ring(Vector3(0, 0.72, 0), 0.108, 0.037, BRASS, "brass", frame)


func ancient_mechanical_lock() -> void:
	box(Vector3(0, 0.114, 0.029), Vector3(0.885, 0.23, 0.615), OAK, "wood", 0.044)
	tube(arc_points(Vector3(0.035, 0.822, -0.088), 0.308, 0.0, PI, 18), 0.075, STEEL, "metal")
	rod(Vector3(-0.273, 0.649, -0.088), Vector3(-0.273, 0.822, -0.088), 0.075, STEEL)
	rod(Vector3(0.343, 0.557, -0.088), Vector3(0.343, 0.822, -0.088), 0.075, STEEL)
	box(Vector3(0, 0.516, 0), Vector3(0.879, 0.666, 0.367), COPPER, "metal", 0.111)
	box(Vector3(0, 0.521, 0.201), Vector3(0.793, 0.576, 0.073), WALNUT, "wood", 0.066)
	for x: float in [-0.304, 0.304]:
		for y: float in [0.329, 0.72]:
			screw(Vector3(x, y, 0.248), 0.99)
	for index: int in 2:
		var rotor := joint(Vector3((index - 0.5) * 0.349, 0.585, 0.248), Vector3.BACK, 1.93 * (1.0 - 2.0 * index))
		gear(Vector3.ZERO, 0.203, 14, BRASS if index == 0 else STEEL, rotor)
	disc(Vector3(0, 0.402, 0.25), 0.13, 0.068, BRASS, "brass")
	disc(Vector3(0, 0.429, 0.292), 0.041, 0.022, INK, "metal")
	box(Vector3(0, 0.375, 0.298), Vector3(0.036, 0.104, 0.019), INK, "metal", 0.012)


func golden_clockwork_dragon() -> void:
	box(Vector3(0, 0.08, 0), Vector3(1.67, 0.16, 0.78), CRIMSON, "wood", 0.073)
	box(Vector3(0, 0.174, 0), Vector3(1.59, 0.062, 0.72), DARK, "metal", 0.029)
	var body := joint(Vector3(0.114, 0.608, 0.021), Vector3.UP, 1.45, 0.14)
	ball(Vector3.ZERO, Vector3(0.729, 0.486, 0.449), GOLD, "brass", body)
	var spine := PackedVector3Array([Vector3(0.24, 0.077, 0.0), Vector3(0.4, 0.18, 0.035), Vector3(0.498, 0.391, 0.062), Vector3(0.649, 0.489, 0.105)])
	tube(spine, 0.112, GOLD, "brass", body)
	var head := joint(Vector3(0.668, 0.49, 0.107), Vector3.BACK, 2.4, 0.09, 0.0, body)
	ball(Vector3.ZERO, Vector3(0.33, 0.258, 0.255), GOLD, "brass", head)
	ball(Vector3(0.165, -0.025, 0.049), Vector3(0.239, 0.145, 0.23), COPPER, "metal", head)
	box(Vector3(0.159, -0.074, 0.057), Vector3(0.188, 0.023, 0.181), DARK, "metal", 0.006, head)
	for side: float in [-1.0, 1.0]:
		ball(Vector3(0.045, 0.034, 0.113 * side), Vector3(0.082, 0.057, 0.036), GREEN_GLOW, "glow", head)
		rod(Vector3(-0.062, 0.069, side * 0.077), Vector3(-0.219, 0.308, side * 0.13), 0.031, IVORY, "enamel", head)
		var wing := joint(Vector3(-0.088, 0.122, side * 0.116), Vector3.RIGHT, 2.5, 0.22, side * PI / 2.0, body)
		var joints_at := PackedVector3Array([Vector3.ZERO, Vector3(-0.34, 0.432, side * 0.228), Vector3(-0.675, 0.291, side * 0.544), Vector3(-0.512, 0.071, side * 0.484), Vector3(-0.218, 0.0, side * 0.408)])
		_wing_panel(joints_at, wing)
		for index: int in 2:
			var x: float = -0.235 + index * 0.425
			tube(PackedVector3Array([Vector3(x, -0.066, side * 0.104), Vector3(x - 0.035, -0.23, side * 0.267), Vector3(x + 0.031, -0.396, side * 0.282)]), 0.064, GOLD, "brass", body)
			ball(Vector3(x + 0.05, -0.38, side * 0.284), Vector3(0.20, 0.106, 0.136), BRASS, "brass", body)
	var tail := joint(Vector3(-0.279, -0.031, 0), Vector3.UP, 2.41, 0.23, 0.0, body)
	var tail_path := PackedVector3Array([Vector3.ZERO, Vector3(-0.19, -0.038, 0.04), Vector3(-0.39, -0.142, 0.105), Vector3(-0.529, -0.31, 0.224), Vector3(-0.426, -0.357, 0.378)])
	tube(tail_path, 0.052, GOLD, "brass", tail)
	for at: Vector3 in tail_path:
		ball(at + Vector3(0, 0.045, 0), Vector3(0.075, 0.138, 0.072), COPPER, "brass", tail)
	front_text(Vector3(0, 0.085, 0.391), "AUREL  ·  THE  WATCHER", 0.78, LIGHT_BRASS)


func forgotten_observatory_model() -> void:
	cylinder(Vector3(0, 0.068, 0), 0.646, 0.135, OAK, "wood")
	cylinder(Vector3(0, 0.217, 0), 0.529, 0.187, LIGHT_BRASS, "brass")
	cylinder(Vector3(0, 0.557, 0), 0.489, 0.557, IVORY, "enamel")
	for index: int in 6:
		var angle: float = index * TAU / 6.0
		var direction := Vector3(sin(angle), 0, cos(angle))
		var frame := assembly(direction * 0.488 + Vector3(0, 0.58, 0), Vector3(0, rad_to_deg(angle), 0))
		box(Vector3.ZERO, Vector3(0.187, 0.318, 0.056), WALNUT, "wood", 0.042, frame)
		box(Vector3(0, 0, 0.037), Vector3(0.13, 0.248, 0.041), WARM_GLOW, "glow", 0.029, frame)
		box(Vector3(0, 0.017, 0.065), Vector3(0.137, 0.03, 0.013), WALNUT, "wood", 0.0, frame)
	cylinder(Vector3(0, 0.821, 0), 0.561, 0.115, COPPER, "metal")
	var dome := joint(Vector3(0, 0.89, 0), Vector3.UP, 0.54)
	ball(Vector3(0, 0.09, 0), Vector3(1.056, 0.59, 1.056), TEAL, "metal", dome)
	for radius: float in [0.511, 0.394, 0.276]:
		ring(Vector3(0, 0.077 + (0.511 - radius) * 0.94, 0), radius, 0.014, BRASS, "brass", dome).rotation_degrees.x = 0.0
	box(Vector3(0, 0.202, 0.35), Vector3(0.239, 0.249, 0.282), DARK, "metal", 0.051, dome).rotation_degrees.x = 39.0
	rod(Vector3(0, 0.115, 0.228), Vector3(0, 0.425, 0.719), 0.076, GOLD, "brass", dome)
	ball(Vector3(0, 0.43, 0.725), Vector3(0.155, 0.142, 0.158), SKY, "glass", dome)
	for index: int in 3:
		box(Vector3(0, 0.14 + 0.048 * index, 0.607 - index * 0.056), Vector3(0.283, 0.053, 0.107), OAK, "wood", 0.012)


func the_first_thinking_machine() -> void:
	box(Vector3(0, 0.116, 0), Vector3(1.42, 0.23, 0.91), WALNUT, "wood", 0.082)
	box(Vector3(0, 0.651, -0.132), Vector3(1.15, 1.027, 0.556), NAVY, "enamel", 0.095)
	box(Vector3(0, 0.721, 0.16), Vector3(0.951, 0.74, 0.085), BRASS, "brass", 0.053)
	box(Vector3(0, 0.791, 0.208), Vector3(0.845, 0.523, 0.071), CHARCOAL, "metal", 0.049)
	for index: int in 3:
		var x: float = (index - 1) * 0.237
		var rotor := joint(Vector3(x, 0.781 + 0.048 * (index % 2), 0.258), Vector3.BACK, 1.65 * (1.0 - 2.0 * (index % 2)))
		gear(Vector3.ZERO, 0.167, 16, [BRASS, STEEL, COPPER][index], rotor)
		ball(Vector3(0, 0, 0.084), Vector3.ONE * 0.107, WARM_GLOW, "glow", rotor)
		box(Vector3(x, 0.439, 0.218), Vector3(0.14, 0.102, 0.061), IVORY, "enamel", 0.016)
		front_text(Vector3(x, 0.443, 0.257), ["I", "O", "Σ"][index], 0.06)
	for side: float in [-1.0, 1.0]:
		cylinder(Vector3(side * 0.577, 0.473, 0.12), 0.086, 0.469, BRASS, "brass")
		tube(PackedVector3Array([Vector3(side * 0.577, 0.704, 0.121), Vector3(side * 0.676, 0.959, 0.061), Vector3(side * 0.542, 1.208, -0.031), Vector3(side * 0.26, 1.214, -0.10)]), 0.036, COPPER, "metal")
	box(Vector3(0, 1.212, -0.103), Vector3(0.569, 0.152, 0.402), BRASS, "brass", 0.054)
	front_text(Vector3(0, 0.141, 0.462), "LOGIC  /  MODEL  ONE", 0.60, LIGHT_BRASS)


func grandfathers_final_invention() -> void:
	cylinder(Vector3(0, 0.091, 0), 0.72, 0.183, WALNUT, "wood", null, 0.96)
	cylinder(Vector3(0, 0.207, 0), 0.627, 0.069, GOLD, "brass")
	cylinder(Vector3(0, 0.383, 0), 0.205, 0.292, DARK, "metal", null, 0.67)
	for side: float in [-1.0, 1.0]:
		tube(PackedVector3Array([Vector3(side * 0.441, 0.227, 0), Vector3(side * 0.628, 0.476, 0), Vector3(side * 0.637, 0.917, 0), Vector3(side * 0.459, 1.283, 0), Vector3(side * 0.038, 1.438, 0)]), 0.061, BRASS, "brass")
		rod(Vector3(side * 0.224, 0.252, 0), Vector3(side * 0.282, 0.514, 0.216), 0.04, COPPER)
		ball(Vector3(side * 0.628, 0.867, 0.015), Vector3.ONE * 0.199, GOLD, "brass")

	ball(Vector3(0, 1.435, 0), Vector3(0.154, 0.153, 0.154), GOLD, "brass")
	var center := joint(Vector3(0, 0.843, 0), Vector3.UP, 0.87)
	ring(Vector3.ZERO, 0.459, 0.049, GOLD, "brass", center).rotation_degrees.z = 15.0
	var tilted := assembly(Vector3.ZERO, Vector3(39, -28.0, 36.0), center)
	ring(Vector3.ZERO, 0.412, 0.046, COPPER, "metal", tilted)
	var inner := joint(Vector3.ZERO, Vector3.BACK, 1.75, 0.0, 0.0, tilted)
	ring(Vector3.ZERO, 0.29, 0.039, LIGHT_BRASS, "brass", inner)
	for index: int in 6:
		var angle: float = index * TAU / 6.0
		ball(Vector3(sin(angle) * 0.449, cos(angle) * 0.449, 0), Vector3.ONE * 0.095, GREEN_GLOW, "glow", center)
	ball(Vector3.ZERO, Vector3.ONE * 0.307, Color("#e6bb63"), "glow", center)
	ball(Vector3.ZERO, Vector3(0.194, 0.351, 0.194), WARM_GLOW, "glow", inner)
	ring(Vector3(0, 0.856, 0), 0.535, 0.019, LIGHT_BRASS, "brass").rotation_degrees.x = 0.0
	dial(Vector3(0, 0.321, 0.389), 0.133, 10, true, GOLD, assembly(Vector3.ZERO, Vector3(-14, 0, 0)))
	front_text(Vector3(0, 0.103, 0.721), "FOR  THE  THINGS  WE  KEEP", 0.77, LIGHT_BRASS)


func _wing_panel(points: PackedVector3Array, parent: Node3D) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index: int in range(1, points.size() - 1):
		var a: Vector3 = points[0]
		var b: Vector3 = points[index]
		var c: Vector3 = points[index + 1]
		var normal: Vector3 = (c - a).cross(b - a).normalized()
		for position: Vector3 in [a, b, c]:
			surface.set_normal(normal)
			surface.add_vertex(position)
		for position: Vector3 in [a, c, b]:
			surface.set_normal(-normal)
			surface.add_vertex(position)
	_mesh(Vector3.ZERO, surface.commit(), CRIMSON, "metal", parent)
	for index: int in points.size():
		rod(points[index], points[(index + 1) % points.size()], 0.023, GOLD, "brass", parent)
	for index: int in range(1, points.size() - 1):
		rod(points[0], points[index], 0.018, BRASS, "brass", parent)
