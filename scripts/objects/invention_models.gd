extends "res://scripts/objects/model_kit.gd"


func magnetic_compass_machine() -> void:
	footed_base(Vector3(1.41, 0.21, 0.82), NAVY)
	box(Vector3(0, 0.645, -0.261), Vector3(1.11, 0.73, 0.298), TEAL, "enamel", 0.084)
	var face := assembly(Vector3(0, 0.67, -0.097), Vector3(-20, 0, 0))
	dial(Vector3.ZERO, 0.319, 12, false, BRASS, face)
	var needle := joint(Vector3(0, 0, 0.083), Vector3.BACK, 2.2, 1.35, 0.0, face)
	ball(Vector3(0, 0.15, 0), Vector3(0.066, 0.31, 0.033), CRIMSON, "enamel", needle)
	ball(Vector3(0, -0.111, 0), Vector3(0.053, 0.23, 0.034), NAVY, "enamel", needle)
	disc(Vector3(0, 0, 0.023), 0.047, 0.035, BRASS, "brass", needle)
	for side: float in [-1.0, 1.0]:
		var x: float = side * 0.512
		cylinder(Vector3(x, 0.447, 0.25), 0.125, 0.421, COPPER, "brass")
		for index: int in 7:
			ring(Vector3(x, 0.278 + index * 0.051, 0.25), 0.123, 0.034, GOLD, "brass").rotation_degrees.x = 0.0
		tube(PackedVector3Array([Vector3(x, 0.656, 0.25), Vector3(x, 0.789, 0.25), Vector3(x, 0.822, 0.128), Vector3(x * 0.777, 0.82, -0.052)]), 0.031, COPPER, "metal")
	front_text(Vector3(0, 0.146, 0.416), "DECLINATION  UNIT", 0.64, LIGHT_BRASS)


func miniature_steam_engine() -> void:
	footed_base(Vector3(1.58, 0.179, 0.72), WALNUT)
	var boiler := assembly(Vector3(-0.32, 0.49, -0.045), Vector3(0, 90, 0))
	disc(Vector3.ZERO, 0.245, 0.762, COPPER, "metal", boiler)
	for depth: float in [-0.35, -0.12, 0.30]:
		ring(Vector3(0, 0, depth), 0.246, 0.046, BRASS, "brass", boiler)
	disc(Vector3(0, 0, 0.401), 0.226, 0.068, DARK, "metal", boiler)
	cylinder(Vector3(-0.54, 0.845, -0.044), 0.07, 0.349, DARK, "metal")
	cylinder(Vector3(-0.54, 1.027, -0.044), 0.112, 0.089, BRASS, "brass")
	dial(Vector3(-0.26, 0.805, 0.10), 0.131, 8, false)
	tube(PackedVector3Array([Vector3(-0.32, 0.731, 0.191), Vector3(-0.32, 0.598, 0.30), Vector3(-0.23, 0.395, 0.31), Vector3(0.124, 0.395, 0.31)]), 0.027, BRASS, "brass")
	box(Vector3(0.094, 0.305, 0.24), Vector3(0.36, 0.176, 0.24), BRASS, "brass", 0.036)
	box(Vector3(0.452, 0.347, -0.052), Vector3(0.158, 0.36, 0.46), TEAL, "enamel", 0.049)
	var wheel := joint(Vector3(0.46, 0.494, 0.205), Vector3.BACK, 4.1)
	ring(Vector3.ZERO, 0.304, 0.069, RUST, "enamel", wheel)
	for index: int in 6:
		var angle: float = TAU * float(index) / 6.0
		rod(Vector3.ZERO, Vector3(sin(angle) * 0.281, cos(angle) * 0.281, 0), 0.028, BRASS, "brass", wheel)
	var crank := joint(Vector3(0.46, 0.494, 0.27), Vector3.BACK, 4.1)
	rod(Vector3.ZERO, Vector3(-0.22, -0.075, 0), 0.036, STEEL, "metal", crank)
	disc(Vector3.ZERO, 0.065, 0.093, BRASS, "brass", wheel)


func mechanical_calculator() -> void:
	footed_base(Vector3(1.5, 0.219, 0.96), DARK)
	box(Vector3(0, 0.497, -0.251), Vector3(1.44, 0.538, 0.528), TEAL, "enamel", 0.073)
	box(Vector3(0, 0.501, 0.029), Vector3(1.254, 0.342, 0.065), BRASS, "brass", 0.038)
	box(Vector3(0, 0.501, 0.069), Vector3(1.19, 0.261, 0.036), CHARCOAL, "metal", 0.027)
	for index: int in 7:
		var x: float = (index - 3) * 0.151
		box(Vector3(x, 0.51, 0.093), Vector3(0.126, 0.169, 0.029), PAPER, "enamel", 0.022)
		front_text(Vector3(x, 0.515, 0.113), str((index * index + 3) % 10), 0.069, INK)
		box(Vector3(x, 0.273, 0.255), Vector3(0.032, 0.044, 0.307), DARK, "metal", 0.004)
		rod(Vector3(x, 0.301, 0.375 - index * 0.032), Vector3(x, 0.389, 0.365 - index * 0.032), 0.019, STEEL)
		ball(Vector3(x, 0.39, 0.365 - index * 0.032), Vector3(0.077, 0.062, 0.077), RUST, "enamel")
	var crank := joint(Vector3(0.758, 0.419, -0.165), Vector3.RIGHT, 1.9)
	rod(Vector3.ZERO, Vector3(0.067, 0.19, 0), 0.027, BRASS, "brass", crank)
	rod(Vector3(0.067, 0.19, 0), Vector3(0.24, 0.19, 0), 0.047, WALNUT, "wood", crank)


func weather_prediction_device() -> void:
	footed_base(Vector3(1.21, 0.185, 0.557), WALNUT)
	box(Vector3(0, 0.688, -0.023), Vector3(0.87, 1.048, 0.385), SAGE, "enamel", 0.083)
	dial(Vector3(0, 0.871, 0.183), 0.363, 16, true, BRASS)
	for side: float in [-1.0, 1.0]:
		var x: float = side * 0.27
		box(Vector3(x, 0.405, 0.181), Vector3(0.174, 0.271, 0.07), BRASS, "brass", 0.021)
		box(Vector3(x, 0.405, 0.226), Vector3(0.126, 0.22, 0.029), Color("#6a8c8d"), "glass", 0.017)
		box(Vector3(x, 0.397, 0.246), Vector3(0.043, 0.134 if side > 0.0 else 0.089, 0.009), WARM_GLOW, "glow", 0.009)
	front_text(Vector3(0, 0.461, 0.172), "RAIN", 0.182, INK)
	front_text(Vector3(0, 0.356, 0.172), "FAIR", 0.182, INK)
	cylinder(Vector3(0, 1.293, -0.027), 0.06, 0.194, BRASS, "brass")
	var vanes := joint(Vector3(0, 1.393, -0.027), Vector3.UP, 1.62)
	for index: int in 3:
		var angle: float = TAU * float(index) / 3.0
		var end := Vector3(sin(angle), 0, cos(angle)) * 0.243
		rod(Vector3.ZERO, end, 0.018, BRASS, "brass", vanes)
		ball(end, Vector3(0.156, 0.088, 0.102), COPPER, "metal", vanes)


func brass_orrery() -> void:
	cylinder(Vector3(0, 0.072, 0), 0.628, 0.144, WALNUT, "wood", null, 0.92)
	cylinder(Vector3(0, 0.164, 0), 0.556, 0.068, BRASS, "brass")
	cylinder(Vector3(0, 0.308, 0), 0.14, 0.27, COPPER, "brass", null, 0.70)
	rod(Vector3(0, 0.36, 0), Vector3(0, 0.911, 0), 0.041, BRASS, "brass")
	ball(Vector3(0, 0.903, 0), Vector3.ONE * 0.28, WARM_GLOW, "glow")
	for index: int in 4:
		var height: float = 0.42 + index * 0.103
		var radius: float = 0.668 - index * 0.112
		var color: Color = [Color("#b47858"), SKY, CRIMSON, MINT][index]
		var rotor := joint(Vector3(0, height, 0), Vector3.UP, 1.04 + index * 0.38, 0.0, index * 1.7)
		ring(Vector3.ZERO, radius, 0.023, BRASS, "brass", rotor).rotation_degrees.x = 0.0
		rod(Vector3.ZERO, Vector3(radius, 0, 0), 0.021, BRASS, "brass", rotor)
		ball(Vector3(radius, 0.027, 0), Vector3.ONE * (0.19 - index * 0.024), color, "enamel", rotor)
	for index: int in 12:
		var angle: float = TAU * float(index) / 12.0
		ball(Vector3(sin(angle) * 0.501, 0.204, cos(angle) * 0.501), Vector3.ONE * 0.036, LIGHT_BRASS, "brass")


func pneumatic_messenger() -> void:
	footed_base(Vector3(1.053, 0.18, 0.66), DARK)
	box(Vector3(0, 0.53, -0.145), Vector3(0.845, 0.577, 0.363), COPPER, "metal", 0.071)
	for side: float in [-1.0, 1.0]:
		cylinder(Vector3(side * 0.335, 0.502, 0.16), 0.15, 0.56, BRASS, "brass")
		cylinder(Vector3(side * 0.335, 0.765, 0.16), 0.174, 0.077, NAVY, "enamel")
	var tube_path := arc_points(Vector3(0, 0.832, 0.125), 0.333, 0.0, PI, 19)
	tube(tube_path, 0.082, NAVY, "paint")
	for index: int in [0, 3, 8, 12, 16, 19]:
		ball(tube_path[index], Vector3.ONE * 0.179, COPPER, "metal")
	cylinder(Vector3(0, 0.513, 0.23), 0.125, 0.471, Color("#769896"), "glass")
	for y: float in [0.294, 0.735]:
		cylinder(Vector3(0, y, 0.23), 0.139, 0.066, BRASS, "brass")
	var capsule := joint(Vector3(0, 0.49, 0.338), Vector3.BACK, 2.62, 0.29)
	box(Vector3.ZERO, Vector3(0.136, 0.196, 0.048), PAPER, "paper", 0.029, capsule)
	front_text(Vector3(0, 0.013, 0.028), "EXP.", 0.111, CRIMSON, capsule)
	dial(Vector3(0, 0.992, 0.16), 0.141, 8, true)


func mechanical_bird() -> void:
	cylinder(Vector3(0, 0.082, 0), 0.417, 0.164, WALNUT, "wood")
	cylinder(Vector3(0, 0.287, 0), 0.05, 0.32, BRASS, "brass")
	rod(Vector3(-0.332, 0.44, 0), Vector3(0.331, 0.44, 0), 0.044, WALNUT, "wood")
	var torso := joint(Vector3(0, 0.752, 0), Vector3.UP, 1.93, 0.25)
	ball(Vector3.ZERO, Vector3(0.407, 0.467, 0.705), TEAL, "enamel", torso).rotation_degrees.x = 29.0
	ball(Vector3(0, 0.24, 0.263), Vector3(0.344, 0.343, 0.364), BRASS, "brass", torso)
	ball(Vector3(0, 0.201, 0.461), Vector3(0.112, 0.109, 0.256), COPPER, "metal", torso)
	for side: float in [-1.0, 1.0]:
		ball(Vector3(side * 0.121, 0.26, 0.393), Vector3(0.071, 0.073, 0.043), NAVY, "glass", torso)
		var wing := joint(Vector3(side * 0.15, 0.044, 0.05), Vector3.FORWARD, 3.35, 0.25, side * PI / 2.0, torso)
		for index: int in 4:
			ball(Vector3(side * (0.075 + index * 0.024), 0.03 - index * 0.048, -0.12 - index * 0.038), Vector3(0.156, 0.173, 0.53), COPPER if index % 2 == 0 else BRASS, "brass", wing).rotation_degrees.x = 17.0
		rod(Vector3(side * 0.085, 0.45, 0.12), Vector3(side * 0.096, 0.629, 0.097), 0.027, BRASS, "brass")
	for index: int in 3:
		ball(Vector3((index - 1) * 0.093, -0.143, -0.358), Vector3(0.114, 0.096, 0.509), NAVY if index == 1 else TEAL, "enamel", torso).rotation_degrees.x = -40.0


func automatic_drawing_machine() -> void:
	footed_base(Vector3(1.47, 0.152, 1.01), WALNUT)
	box(Vector3(0, 0.245, 0.05), Vector3(1.12, 0.028, 0.702), PAPER, "paper", 0.018)
	var drawing := PackedVector3Array()
	for index: int in 65:
		var angle: float = TAU * float(index) / 64.0
		var r: float = 0.161 + 0.072 * cos(angle * 5.0)
		drawing.append(Vector3(-0.06 + r * cos(angle), 0.262, 0.12 + r * sin(angle)))
	tube(drawing, 0.005, RUST, "paper")
	for x: float in [-0.54, 0.54]:
		cylinder(Vector3(x, 0.493, -0.332), 0.042, 0.473, BRASS, "brass")
	rod(Vector3(-0.54, 0.753, -0.332), Vector3(0.54, 0.753, -0.332), 0.047, BRASS, "brass")
	box(Vector3(0.141, 0.746, -0.297), Vector3(0.37, 0.224, 0.161), RUST, "enamel", 0.045)
	var arm := joint(Vector3(0.148, 0.667, -0.225), Vector3.UP, 1.82, 0.46)
	tube(PackedVector3Array([Vector3.ZERO, Vector3(0.174, -0.027, 0.204), Vector3(0.094, -0.145, 0.331), Vector3(-0.085, -0.17, 0.391)]), 0.041, BRASS, "brass", arm)
	rod(Vector3(-0.084, -0.391, 0.391), Vector3(-0.084, -0.109, 0.391), 0.031, TEAL, "enamel", arm)
	var cog := joint(Vector3(0.111, 0.755, -0.191), Vector3.BACK, 3.31)
	gear(Vector3.ZERO, 0.146, 13, GOLD, cog)
	front_text(Vector3(0, 0.148, 0.511), "STUDIO No.  7", 0.58, LIGHT_BRASS)


func crystal_receiver() -> void:
	footed_base(Vector3(1.44, 0.206, 0.763), WALNUT)
	box(Vector3(0.33, 0.392, -0.119), Vector3(0.62, 0.388, 0.509), TEAL, "enamel", 0.088)
	dial(Vector3(0.334, 0.419, 0.152), 0.173, 10, false)
	var crystal := joint(Vector3(-0.35, 0.499, 0.03), Vector3.UP, 0.58)
	for index: int in 4:
		var mount := assembly(Vector3((index - 1.5) * 0.105, -0.109, (index % 2) * 0.078), Vector3(index * 7.0, index * 16.0, index * 17.0 - 25.0), crystal)
		var facet := cylinder(Vector3(0, 0.102, 0), 0.09, 0.36 + index * 0.078, Color("#72b9a9"), "glass", mount, 0.36)
		var crystal_mesh := (facet.mesh as CylinderMesh).duplicate() as CylinderMesh
		crystal_mesh.radial_segments = 5
		facet.mesh = crystal_mesh
		cylinder(Vector3(0, 0.088, 0.073), 0.042, 0.235, Color("#82f2ce"), "glow", mount, 0.33)
	ring(Vector3(-0.35, 0.268, 0.03), 0.275, 0.052, BRASS, "brass").rotation_degrees.x = 0.0
	tube(PackedVector3Array([Vector3(0.29, 0.608, -0.129), Vector3(0.29, 0.86, -0.129), Vector3(0.028, 1.06, -0.149), Vector3(-0.389, 0.904, -0.138)]), 0.028, COPPER, "metal")
	for x: float in [-0.16, 0.16]:
		cylinder(Vector3(x, 0.304, 0.304), 0.036, 0.121, BRASS, "brass")


func perpetual_motion_sculpture() -> void:
	cylinder(Vector3(0, 0.072, 0), 0.531, 0.144, DARK, "metal")
	cylinder(Vector3(0, 0.166, 0), 0.404, 0.056, BRASS, "brass")
	rod(Vector3(0, 0.19, 0), Vector3(0, 0.977, 0), 0.057, TEAL, "enamel")
	var sculpture := assembly(Vector3(0, 0.84, 0), Vector3(-15, 0, 0))
	for index: int in 3:
		var rotor := joint(Vector3.ZERO, [Vector3.UP, Vector3.RIGHT, Vector3.BACK][index], 0.75 + index * 0.61, 0.0, index * 1.77, sculpture)
		var ring_radius: float = 0.565 - 0.142 * index
		ring(Vector3.ZERO, ring_radius, 0.041, [BRASS, COPPER, STEEL][index], "metal", rotor)
		for side: float in [-1.0, 1.0]:
			ball(Vector3(side * ring_radius, 0, 0), Vector3.ONE * 0.139, TEAL if index == 1 else BRASS, "enamel", rotor)
	ball(Vector3(0, 0.84, 0), Vector3.ONE * 0.208, WARM_GLOW, "glow")
	front_text(Vector3(0, 0.073, 0.532), "THE EVERSPIN", 0.52, LIGHT_BRASS)


func footed_base(size: Vector3, color: Color) -> void:
	feet(size.x * 0.36, size.z * 0.31, 0.054)
	box(Vector3(0, size.y * 0.5 + 0.059, 0), size, color, "wood" if color == WALNUT else "enamel", 0.061)
	box(Vector3(0, size.y + 0.053, 0), size * Vector3(0.91, 0.17, 0.89), BRASS, "brass", 0.016)
