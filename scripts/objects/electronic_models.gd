extends "res://scripts/objects/model_kit.gd"


func wooden_radio() -> void:
	feet(0.68, 0.30, 0.061)
	box(Vector3(0, 0.125, 0), Vector3(1.75, 0.15, 0.84), WALNUT, "wood", 0.070)
	box(Vector3(0, 0.592, 0), Vector3(1.64, 0.98, 0.78), OAK, "wood", 0.162)
	box(Vector3(0, 0.575, 0.376), Vector3(1.48, 0.81, 0.09), WALNUT, "wood", 0.083)
	box(Vector3(0, 0.58, 0.428), Vector3(1.37, 0.69, 0.037), BRASS, "brass", 0.058)
	box(Vector3(0, 0.58, 0.451), Vector3(1.32, 0.635, 0.037), CHARCOAL, "rubber", 0.055)
	var cover_start: int = root.get_child_count()
	box(Vector3(-0.328, 0.584, 0.474), Vector3(0.60, 0.606, 0.047), WALNUT, "wood", 0.049)
	_speaker(Vector3(-0.328, 0.584, 0.505), 0.267, Color("#b79462"), true)
	var internals := hinge_service_cover(root, cover_start, Vector3(-0.625, 0.584, 0.483), Vector3(0, -114, 0))
	box(Vector3(-0.327, 0.583, 0.477), Vector3(0.573, 0.555, 0.049), DARK, "metal", 0.043, internals)
	box(Vector3(-0.332, 0.546, 0.503), Vector3(0.47, 0.395, 0.031), SAGE, "enamel", 0.024, internals)
	for x: float in [-0.47, -0.331, -0.191]:
		disc(Vector3(x, 0.603, 0.548), 0.047, 0.061, COPPER, "metal", internals)
		ball(Vector3(x, 0.603, 0.582), Vector3(0.067, 0.067, 0.027), WARM_GLOW, "glow", internals)
		rod(Vector3(x, 0.605, 0.531), Vector3(x, 0.437, 0.529), 0.012, BRASS, "brass", internals)
	tube(PackedVector3Array([Vector3(-0.542, 0.716, 0.537), Vector3(-0.522, 0.757, 0.539), Vector3(-0.139, 0.755, 0.539), Vector3(-0.107, 0.699, 0.537)]), 0.012, RUST, "metal", internals)
	box(Vector3(-0.333, 0.416, 0.545), Vector3(0.311, 0.051, 0.033), NAVY, "rubber", 0.01, internals)
	box(Vector3(0.339, 0.711, 0.474), Vector3(0.51, 0.171, 0.057), BRASS, "brass", 0.035)
	box(Vector3(0.339, 0.711, 0.508), Vector3(0.457, 0.123, 0.021), WARM_GLOW, "glow", 0.019)
	for index: int in 13:
		var length: float = 0.039 if index % 3 == 0 else 0.019
		box(Vector3(0.145 + 0.0324 * index, 0.686 + length * 0.5, 0.521), Vector3(0.009, length, 0.007), INK, "metal", 0.0)
	var tuner := joint(Vector3(0.348, 0.713, 0.525), Vector3.UP, 1.1, 0.12)
	box(Vector3(0, 0, 0.011), Vector3(0.010, 0.088, 0.008), RUST, "metal", 0.002, tuner)
	front_text(Vector3(0.34, 0.743, 0.522), "54    80   108", 0.33, INK)
	for x: float in [0.192, 0.48]:
		_knob(Vector3(x, 0.445, 0.48), 0.091, BRASS)
	front_text(Vector3(0.338, 0.311, 0.480), "MARLOW  •  AM", 0.34, LIGHT_BRASS)
	for x: float in [-0.62, 0.62]:
		for y: float in [0.305, 0.867]:
			screw(Vector3(x, y, 0.476), 0.59)
	for x: float in [-0.75, 0.75]:
		box(Vector3(x, 0.584, 0.256), Vector3(0.036, 0.68, 0.236), OAK.lightened(0.18), "wood", 0.011)
		for index: int in 6:
			box(Vector3(x * 1.065, 0.46 + index * 0.047, 0), Vector3(0.022, 0.016, 0.48), INK, "wood", 0.005)
	box(Vector3(0, 1.033, -0.045), Vector3(1.27, 0.082, 0.55), OAK.lightened(0.08), "wood", 0.034)


func _speaker(at: Vector3, radius: float, cloth: Color, brass_trim: bool = false, parent: Node3D = null) -> void:
	var host := assembly(at, Vector3.ZERO, parent)
	disc(Vector3.ZERO, radius, 0.038, DARK, "rubber", host)
	if brass_trim:
		ring(Vector3(0, 0, 0.021), radius * 0.974, radius * 0.075, BRASS, "brass", host)
	disc(Vector3(0, 0, 0.022), radius * 0.887, 0.012, cloth.darkened(0.6), "cloth", host)
	for index: int in 13:
		var y: float = radius * float(index - 6) * 0.127
		var half_span: float = sqrt(maxf(0.0, pow(radius * 0.855, 2) - y * y))
		box(Vector3(0, y, 0.034), Vector3(half_span * 2.0, radius * 0.073, 0.015), cloth, "cloth", 0.008, host)
	for index: int in 9:
		var x: float = radius * float(index - 4) * 0.18
		var half_span: float = sqrt(maxf(0.0, pow(radius * 0.836, 2) - x * x))
		box(Vector3(x, 0, 0.043), Vector3(radius * 0.023, half_span * 2.0, 0.009), cloth.lightened(0.16), "cloth", 0.0, host)


func _knob(at: Vector3, radius: float, metal: Color = STEEL, parent: Node3D = null) -> void:
	disc(at, radius * 1.11, 0.027, metal, "metal", parent)
	disc(at + Vector3(0, 0, radius * 0.27), radius * 0.89, radius * 0.49, CHARCOAL, "rubber", parent)
	disc(at + Vector3(0, 0, radius * 0.53), radius * 0.70, radius * 0.13, metal, "metal", parent)
	box(at + Vector3(0, radius * 0.37, radius * 0.61), Vector3(radius * 0.13, radius * 0.46, 0.008), INK, "metal", 0.001, parent)


func pocket_radio() -> void:
	box(Vector3(0, 0.566, 0), Vector3(0.74, 1.10, 0.29), Color("#e19755"), "enamel", 0.105)
	box(Vector3(0, 0.572, 0.145), Vector3(0.647, 0.988, 0.045), IVORY, "enamel", 0.066)
	_speaker(Vector3(0, 0.467, 0.178), 0.257, Color("#a29882"))
	box(Vector3(0, 0.871, 0.179), Vector3(0.496, 0.117, 0.034), DARK, "rubber", 0.024)
	box(Vector3(0, 0.871, 0.2), Vector3(0.434, 0.078, 0.024), GREEN_GLOW, "glow", 0.015)
	front_text(Vector3(0, 0.875, 0.214), "89.1   FM", 0.34)
	_knob(Vector3(-0.181, 0.172, 0.183), 0.067, BRASS)
	_knob(Vector3(0.181, 0.172, 0.183), 0.067, BRASS)
	rod(Vector3(0.221, 1.024, -0.034), Vector3(0.413, 1.566, -0.034), 0.022, STEEL)
	ball(Vector3(0.42, 1.585, -0.034), Vector3(0.07, 0.07, 0.07), BRASS, "brass")


func cassette_player() -> void:
	box(Vector3(0, 0.467, 0), Vector3(1.26, 0.92, 0.31), TEAL, "enamel", 0.099)
	box(Vector3(0, 0.519, 0.161), Vector3(0.98, 0.581, 0.067), CHARCOAL, "rubber", 0.069)
	box(Vector3(0, 0.553, 0.201), Vector3(0.693, 0.31, 0.039), Color("#668e98"), "glass", 0.042)
	box(Vector3(0, 0.61, 0.224), Vector3(0.58, 0.115, 0.017), IVORY, "paper", 0.009)
	for side: float in [-1.0, 1.0]:
		var reel := joint(Vector3(side * 0.216, 0.504, 0.233), Vector3.BACK, 2.6)
		gear(Vector3.ZERO, 0.101, 9, IVORY, reel)
	for index: int in 4:
		box(Vector3((index - 1.5) * 0.221, 0.17, 0.181), Vector3(0.149, 0.122, 0.081), ORANGE if index == 0 else STEEL, "enamel", 0.021)
	front_text(Vector3(0, 0.845, 0.157), "LARCH  •  STEREO", 0.58, IVORY)
	tube(PackedVector3Array([Vector3(-0.43, 0.913, -0.04), Vector3(-0.43, 1.075, -0.04), Vector3(-0.32, 1.16, -0.04), Vector3(0.31, 1.16, -0.04), Vector3(0.42, 1.079, -0.04), Vector3(0.42, 0.913, -0.04)]), 0.032, DARK, "rubber")


func film_camera() -> void:
	box(Vector3(0, 0.395, 0), Vector3(1.31, 0.70, 0.43), CHARCOAL, "cloth", 0.066)
	box(Vector3(0, 0.685, 0), Vector3(1.32, 0.18, 0.44), SILVER, "metal", 0.036)
	box(Vector3(0, 0.039, 0), Vector3(1.32, 0.075, 0.44), STEEL, "metal", 0.022)
	box(Vector3(-0.253, 0.795, 0), Vector3(0.41, 0.23, 0.38), SILVER, "metal", 0.057)
	box(Vector3(-0.253, 0.783, 0.205), Vector3(0.305, 0.118, 0.058), DARK, "rubber", 0.021)
	box(Vector3(-0.253, 0.783, 0.237), Vector3(0.23, 0.072, 0.019), SKY, "glass", 0.012)
	disc(Vector3(-0.136, 0.385, 0.256), 0.311, 0.109, SILVER, "metal")
	disc(Vector3(-0.136, 0.385, 0.454), 0.266, 0.315, CHARCOAL, "metal")
	for z: float in [0.35, 0.405, 0.50, 0.596]:
		ring(Vector3(-0.136, 0.385, z), 0.268, 0.028, SILVER, "metal")
	ring(Vector3(-0.136, 0.385, 0.621), 0.24, 0.045, DARK, "rubber")
	ball(Vector3(-0.136, 0.385, 0.607), Vector3(0.408, 0.408, 0.113), Color("#466a74"), "glass")
	ball(Vector3(-0.219, 0.456, 0.661), Vector3(0.105, 0.047, 0.013), SKY, "glass")
	cylinder(Vector3(0.42, 0.821, -0.056), 0.117, 0.085, STEEL, "metal")
	cylinder(Vector3(0.42, 0.879, -0.055), 0.057, 0.029, RUST, "enamel")
	front_text(Vector3(0.413, 0.505, 0.22), "VALE 35", 0.31, IVORY)
	disc(Vector3(0.495, 0.27, 0.228), 0.036, 0.018, WARM_GLOW, "glow")


func rotary_telephone() -> void:
	box(Vector3(0, 0.155, 0), Vector3(1.34, 0.29, 0.84), CRIMSON, "enamel", 0.12)
	box(Vector3(0, 0.345, -0.109), Vector3(1.12, 0.38, 0.60), CRIMSON, "enamel", 0.109)
	var face := assembly(Vector3(0, 0.354, 0.332), Vector3(-24, 0, 0))
	disc(Vector3.ZERO, 0.287, 0.08, BRASS, "brass", face)
	disc(Vector3(0, 0, 0.045), 0.265, 0.049, INK, "metal", face)
	var wheel := joint(Vector3(0, 0, 0.074), Vector3.BACK, 1.8, 0.48, 0.0, face)
	disc(Vector3.ZERO, 0.252, 0.039, CRIMSON, "enamel", wheel)
	for index: int in 10:
		var angle: float = 0.56 * index
		disc(Vector3(sin(angle) * 0.173, cos(angle) * 0.173, 0.023), 0.041, 0.011, IVORY, "enamel", wheel)
	disc(Vector3(0, 0, 0.032), 0.097, 0.038, BRASS, "brass", wheel)
	front_text(Vector3(0, 0, 0.054), "BELL", 0.14, INK, wheel)
	ball(Vector3(0, 0.64, -0.20), Vector3(1.25, 0.215, 0.26), CRIMSON, "enamel")
	for side: float in [-1.0, 1.0]:
		ball(Vector3(side * 0.548, 0.546, -0.175), Vector3(0.34, 0.29, 0.46), CRIMSON, "enamel")
		box(Vector3(side * 0.468, 0.392, -0.175), Vector3(0.22, 0.161, 0.39), DARK, "rubber", 0.044)
	var cable := PackedVector3Array()
	for index: int in 45:
		var t: float = float(index) / 44.0
		var angle: float = TAU * t * 7.0
		cable.append(Vector3(0.69 + t * 0.40, 0.095 + 0.036 * sin(angle) + (1.0 - t) * 0.273, -0.13 + 0.044 * cos(angle)))
	tube(cable, 0.013, DARK, "rubber")


func portable_television() -> void:
	feet(0.42, 0.28, 0.095, WALNUT)
	box(Vector3(0, 0.566, 0), Vector3(1.43, 1.01, 0.79), NAVY, "enamel", 0.163)
	box(Vector3(0, 0.561, 0.395), Vector3(1.31, 0.862, 0.118), IVORY, "enamel", 0.11)
	box(Vector3(-0.125, 0.594, 0.464), Vector3(0.948, 0.680, 0.066), CHARCOAL, "rubber", 0.135)
	ball(Vector3(-0.125, 0.594, 0.488), Vector3(0.861, 0.624, 0.231), Color("#718f91"), "glass")
	box(Vector3(-0.14, 0.595, 0.602), Vector3(0.45, 0.014, 0.01), GREEN_GLOW, "glow", 0.005)
	for y: float in [0.82, 0.638]:
		_knob(Vector3(0.46, y, 0.463), 0.068, BRASS)
	for index: int in 5:
		box(Vector3(0.44, 0.30 + index * 0.044, 0.469), Vector3(0.192, 0.014, 0.013), DARK, "rubber", 0.004)
	for side: float in [-1.0, 1.0]:
		rod(Vector3(0, 1.045, 0), Vector3(side * 0.39, 1.501, -0.045), 0.018, STEEL)
		ball(Vector3(side * 0.393, 1.505, -0.045), Vector3(0.053, 0.053, 0.053), BRASS, "brass")


func record_player() -> void:
	feet(0.57, 0.4, 0.065)
	box(Vector3(0, 0.218, 0), Vector3(1.48, 0.324, 1.19), RUST, "enamel", 0.082)
	box(Vector3(0, 0.402, 0), Vector3(1.387, 0.065, 1.10), OAK, "wood", 0.039)
	var platter := joint(Vector3(-0.166, 0.463, 0.043), Vector3.UP, 3.4)
	cylinder(Vector3.ZERO, 0.467, 0.057, STEEL, "metal", platter)
	cylinder(Vector3(0, 0.043, 0), 0.439, 0.041, CHARCOAL, "rubber", platter)
	for index: int in 5:
		ring(Vector3(0, 0.064, 0), 0.232 + index * 0.039, 0.008, DARK.lightened(0.17), "metal", platter).rotation_degrees.x = 0.0
	cylinder(Vector3(0, 0.066, 0), 0.124, 0.01, ORANGE, "paper", platter)
	cylinder(Vector3(0, 0.086, 0), 0.023, 0.051, STEEL, "metal", platter)
	cylinder(Vector3(0.509, 0.458, -0.375), 0.086, 0.10, CHARCOAL, "rubber")
	tube(PackedVector3Array([Vector3(0.506, 0.516, -0.38), Vector3(0.494, 0.582, -0.26), Vector3(0.396, 0.58, 0.188), Vector3(0.294, 0.552, 0.271)]), 0.024, STEEL)
	box(Vector3(0.267, 0.527, 0.29), Vector3(0.125, 0.05, 0.08), CHARCOAL, "rubber", 0.014)
	box(Vector3(0, 0.185, 0.603), Vector3(0.427, 0.131, 0.038), BRASS, "brass", 0.026)
	front_text(Vector3(0, 0.184, 0.626), "NEEDLEWORKS", 0.32, INK)
	for index: int in 3:
		box(Vector3(0.509, 0.448, 0.168 + index * 0.112), Vector3(0.071, 0.030, 0.070), IVORY, "enamel", 0.012)


func tape_recorder() -> void:
	feet(0.56, 0.21, 0.08)
	box(Vector3(0, 0.605, 0), Vector3(1.4, 1.12, 0.52), WALNUT, "wood", 0.074)
	box(Vector3(0, 0.606, 0.261), Vector3(1.27, 0.982, 0.071), STEEL, "metal", 0.042)
	for x: float in [-0.325, 0.325]:
		var spool := joint(Vector3(x, 0.784, 0.317), Vector3.BACK, 2.29)
		disc(Vector3.ZERO, 0.224, 0.045, INK, "rubber", spool)
		ring(Vector3(0, 0, 0.032), 0.234, 0.039, IVORY, "enamel", spool)
		for index: int in 3:
			var angle: float = TAU * float(index) / 3.0
			rod(Vector3(0, 0, 0.032), Vector3(sin(angle) * 0.224, cos(angle) * 0.224, 0.032), 0.027, IVORY, "enamel", spool)
		disc(Vector3(0, 0, 0.044), 0.077, 0.053, BRASS, "brass", spool)
	tube(PackedVector3Array([Vector3(-0.34, 0.565, 0.321), Vector3(-0.19, 0.435, 0.337), Vector3(0.218, 0.435, 0.337), Vector3(0.341, 0.565, 0.321)]), 0.015, INK, "rubber")
	box(Vector3(0, 0.418, 0.315), Vector3(0.41, 0.12, 0.055), DARK, "rubber", 0.022)
	for x: float in [-0.313, -0.105, 0.105, 0.313]:
		_knob(Vector3(x, 0.238, 0.308), 0.077)
	front_text(Vector3(0, 0.15, 0.306), "THREAD  /  TWO TRACK", 0.62, INK)


func vacuum_tube_amplifier() -> void:
	feet(0.60, 0.30, 0.073)
	box(Vector3(0, 0.235, 0), Vector3(1.54, 0.32, 0.82), OAK, "wood", 0.077)
	box(Vector3(0, 0.402, 0), Vector3(1.40, 0.076, 0.754), STEEL, "metal", 0.034)
	box(Vector3(0, 0.209, 0.413), Vector3(1.362, 0.241, 0.084), NAVY, "enamel", 0.034)
	for index: int in 4:
		_knob(Vector3(-0.488 + index * 0.278, 0.213, 0.465), 0.077, BRASS)
	disc(Vector3(0.58, 0.22, 0.468), 0.03, 0.019, WARM_GLOW, "glow")
	for x: float in [-0.5, -0.169, 0.169, 0.5]:
		cylinder(Vector3(x, 0.49, 0.149), 0.129, 0.118, CHARCOAL, "rubber")
		cylinder(Vector3(x, 0.669, 0.149), 0.103, 0.315, Color("#693b31"), "glass")
		ball(Vector3(x, 0.821, 0.149), Vector3(0.205, 0.17, 0.205), Color("#784432"), "glass")
		rod(Vector3(x - 0.027, 0.551, 0.237), Vector3(x + 0.025, 0.793, 0.237), 0.02, WARM_GLOW, "glow")
	for x: float in [-0.418, 0.291]:
		box(Vector3(x, 0.655, -0.168), Vector3(0.44, 0.405, 0.309), DARK, "metal", 0.056)
		for index: int in 6:
			box(Vector3(x + (index - 2.5) * 0.057, 0.862, -0.167), Vector3(0.025, 0.034, 0.27), STEEL, "metal", 0.008)


func slide_projector() -> void:
	feet(0.48, 0.27, 0.071)
	box(Vector3(0, 0.365, -0.038), Vector3(1.19, 0.592, 0.79), Color("#9f9172"), "enamel", 0.099)
	box(Vector3(0.085, 0.448, -0.08), Vector3(1.17, 0.454, 0.71), IVORY, "enamel", 0.076)
	for x: float in [-0.3, -0.08, 0.15, 0.37]:
		for z: float in [-0.25, -0.15, -0.05]:
			box(Vector3(x, 0.682, z), Vector3(0.155, 0.018, 0.041), DARK, "metal", 0.006)
	disc(Vector3(-0.345, 0.42, 0.365), 0.249, 0.131, BRASS, "brass")
	disc(Vector3(-0.345, 0.42, 0.557), 0.198, 0.316, DARK, "rubber")
	for z: float in [0.59, 0.64, 0.695]:
		ring(Vector3(-0.345, 0.42, z), 0.202, 0.028, STEEL, "metal")
	ball(Vector3(-0.345, 0.42, 0.715), Vector3(0.318, 0.318, 0.094), WARM_GLOW, "glow")
	box(Vector3(0.357, 0.626, 0.172), Vector3(0.43, 0.525, 0.066), CRIMSON, "enamel", 0.032)
	box(Vector3(0.357, 0.716, 0.211), Vector3(0.305, 0.283, 0.034), PAPER, "paper", 0.019)
	box(Vector3(0.357, 0.716, 0.235), Vector3(0.215, 0.191, 0.023), Color("#547866"), "glass", 0.012)
	_knob(Vector3(0.378, 0.293, 0.308), 0.084)
	front_text(Vector3(0.347, 0.143, 0.365), "MERIDIAN", 0.4, INK)
