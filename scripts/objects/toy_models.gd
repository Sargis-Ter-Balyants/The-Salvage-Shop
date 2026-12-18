extends "res://scripts/objects/model_kit.gd"


func tin_robot() -> void:
	var torso := joint(Vector3(0, 0.89, 0), Vector3.UP, 2.7, 0.085)
	box(Vector3.ZERO, Vector3(0.83, 0.66, 0.50), NAVY, "metal", 0.105, torso)
	var cover_start: int = torso.get_child_count()
	box(Vector3(0, 0.055, 0.255), Vector3(0.65, 0.42, 0.066), TEAL, "enamel", 0.065, torso)
	box(Vector3(0, 0.09, 0.30), Vector3(0.43, 0.24, 0.04), BRASS, "brass", 0.045, torso)
	box(Vector3(0, 0.09, 0.327), Vector3(0.36, 0.18, 0.026), CHARCOAL, "rubber", 0.032, torso)
	for index: int in 7:
		var height: float = 0.03 + sin(float(index) * 0.72) * 0.021
		box(Vector3((index - 3) * 0.041, 0.076 + height * 0.5, 0.343), Vector3(0.017, height, 0.008), WARM_GLOW if index == 3 or index == 4 else ORANGE, "glow" if index == 3 else "metal", 0.004, torso)

	var internals := hinge_service_cover(torso, cover_start, Vector3(-0.329, 0.055, 0.258), Vector3(0, -107, 0))
	box(Vector3(0, 0.055, 0.266), Vector3(0.61, 0.40, 0.043), DARK, "metal", 0.04, internals)
	var drive := joint(Vector3(-0.127, 0.101, 0.302), Vector3.BACK, 2.1, 0.0, 0.0, internals)
	var idler := joint(Vector3(0.11, 0.032, 0.302), Vector3.BACK, -2.75, 0.0, 0.0, internals)
	gear(Vector3.ZERO, 0.151, 14, GOLD, drive)
	gear(Vector3.ZERO, 0.126, 11, STEEL, idler)
	rod(Vector3(-0.269, -0.086, 0.305), Vector3(0.256, -0.086, 0.305), 0.016, COPPER, "metal", internals)
	front_text(Vector3(0, -0.15, 0.26), "PIP   •   04", 0.4, LIGHT_BRASS, torso)
	box(Vector3(0, -0.28, 0), Vector3(0.77, 0.12, 0.49), RUST, "enamel", 0.040, torso)
	for side: float in [-1.0, 1.0]:
		var arm := joint(Vector3(side * 0.44, 0.15, -0.005), Vector3.RIGHT, 2.7, 0.31, side * PI / 2.0, torso)
		var shoulder := cylinder(Vector3(side * 0.054, 0, 0), 0.13, 0.145, STEEL, "metal", arm)
		shoulder.rotation_degrees.z = 90.0
		ball(Vector3(side * 0.105, -0.179, 0.0), Vector3(0.165, 0.39, 0.177), TEAL, "enamel", arm).rotation_degrees.z = side * 10.0
		cylinder(Vector3(side * 0.128, -0.32, 0.01), 0.087, 0.075, BRASS, "brass", arm)
		tube(arc_points(Vector3(side * 0.128, -0.414, 0.018), 0.063, 0.05, PI - 0.05, 8), 0.022, RUST, "metal", arm)
		var leg := joint(Vector3(side * 0.213, 0.45, 0), Vector3.RIGHT, 2.7, 0.10, -side * PI / 2.0)
		box(Vector3(0, -0.12, 0), Vector3(0.19, 0.30, 0.18), STEEL, "metal", 0.048, leg)
		disc(Vector3(0, -0.205, 0.106), 0.065, 0.035, BRASS, "metal", leg)
		box(Vector3(0, -0.346, 0.105), Vector3(0.29, 0.19, 0.44), RUST, "enamel", 0.068, leg)
		box(Vector3(0, -0.41, 0.108), Vector3(0.28, 0.072, 0.43), CHARCOAL, "rubber", 0.026, leg)
		screw(Vector3(side * 0.267, 0.199, 0.292), 0.66, torso)
	cylinder(Vector3(0, 0.383, 0), 0.13, 0.16, BRASS, "brass", torso)
	var head := joint(Vector3(0, 0.62, 0), Vector3.UP, 1.35, 0.15, 0.5, torso)
	box(Vector3.ZERO, Vector3(0.68, 0.47, 0.48), TEAL, "enamel", 0.109, head)
	box(Vector3(0, 0.03, 0.239), Vector3(0.54, 0.26, 0.045), CHARCOAL, "metal", 0.06, head)
	for site: float in [-1.0, 1.0]:
		var ear := cylinder(Vector3(site * 0.356, 0.02, 0), 0.097, 0.073, RUST, "enamel", head)
		ear.rotation_degrees.z = 90.0
		disc(Vector3(site * 0.144, 0.04, 0.272), 0.082, 0.028, BRASS, "brass", head)
		ball(Vector3(site * 0.144, 0.04, 0.291), Vector3(0.107, 0.107, 0.051), GREEN_GLOW, "glow", head)
		ball(Vector3(site * 0.144 - 0.014, 0.058, 0.313), Vector3(0.026, 0.030, 0.014), IVORY, "enamel", head)
	box(Vector3(0, -0.147, 0.247), Vector3(0.27, 0.052, 0.029), BRASS, "brass", 0.019, head)
	for x: float in [-0.061, 0.0, 0.061]:
		box(Vector3(x, -0.147, 0.265), Vector3(0.021, 0.017, 0.005), INK, "metal", 0.004, head)
	var antenna := joint(Vector3(-0.11, 0.218, 0.015), Vector3.BACK, 2.7, 0.19, 1.2, head)
	rod(Vector3.ZERO, Vector3(-0.05, 0.19, 0), 0.017, BRASS, "brass", antenna)
	ball(Vector3(-0.05, 0.19, 0), Vector3(0.085, 0.085, 0.085), RUST, "enamel", antenna)
	var key := joint(Vector3(0, 0.91, -0.43), Vector3.BACK, 1.45)
	rod(Vector3.ZERO, Vector3(0, 0, 0.27), 0.031, BRASS, "brass", key)
	for site: float in [-1.0, 1.0]:
		ring(Vector3(site * 0.082, 0, 0), 0.066, 0.035, BRASS, "brass", key)


func wind_up_duck() -> void:
	var body := joint(Vector3(0, 0.43, 0), Vector3.RIGHT, 3.1, 0.13)
	ball(Vector3.ZERO, Vector3(0.74, 0.70, 1.11), GOLD, "enamel", body)
	ball(Vector3(0, 0.17, -0.45), Vector3(0.52, 0.36, 0.50), GOLD.lightened(0.18), "enamel", body).rotation_degrees.x = -29.0
	ball(Vector3(0, 0.42, 0.31), Vector3(0.62, 0.61, 0.61), GOLD.lightened(0.12), "enamel", body)
	ball(Vector3(0, 0.31, 0.62), Vector3(0.49, 0.142, 0.38), ORANGE, "enamel", body)
	box(Vector3(0, 0.291, 0.638), Vector3(0.39, 0.019, 0.272), RUST, "paint", 0.008, body)
	for side: float in [-1.0, 1.0]:
		ball(Vector3(side * 0.21, 0.48, 0.512), Vector3(0.089, 0.122, 0.075), INK, "enamel", body)
		ball(Vector3(side * 0.222, 0.505, 0.543), Vector3(0.027, 0.032, 0.018), IVORY, "enamel", body)
		ball(Vector3(side * 0.332, 0.037, -0.06), Vector3(0.148, 0.425, 0.66), ORANGE, "enamel", body).rotation_degrees.x = 24.0
		ball(Vector3(side * 0.18, -0.363, 0.18), Vector3(0.27, 0.16, 0.41), ORANGE, "enamel", body)
	_key(Vector3(0, 0.13, -0.638), body)


func mechanical_monkey() -> void:
	var motion := joint(Vector3(0, 0.57, 0), Vector3.BACK, 2.8, 0.065)
	ball(Vector3.ZERO, Vector3(0.7, 0.62, 0.46), Color("#926445"), "cloth", motion)
	box(Vector3(0, 0.005, 0.162), Vector3(0.45, 0.47, 0.16), CRIMSON, "cloth", 0.078, motion)
	for side: float in [-1.0, 1.0]:
		ball(Vector3(side * 0.195, -0.32, 0.10), Vector3(0.23, 0.25, 0.33), WALNUT, "cloth", motion)
		ball(Vector3(side * 0.195, -0.47, 0.209), Vector3(0.26, 0.18, 0.34), IVORY, "cloth", motion)
		ball(Vector3(side * 0.32, 0.45, 0), Vector3(0.21, 0.25, 0.18), OAK, "cloth", motion)
		ball(Vector3(side * 0.32, 0.45, 0.077), Vector3(0.121, 0.148, 0.049), ORANGE, "cloth", motion)
		var hand := joint(Vector3(side * 0.36, 0.096, 0.016), Vector3.UP, 3.2, 0.45, side * PI * 0.5, motion)
		rod(Vector3.ZERO, Vector3(-side * 0.13, -0.04, 0.42), 0.075, WALNUT, "cloth", hand)
		ball(Vector3(-side * 0.13, -0.04, 0.42), Vector3(0.173, 0.16, 0.155), OAK, "cloth", hand)
		var cymbal := cylinder(Vector3(-side * 0.18, -0.04, 0.43), 0.18, 0.031, BRASS, "brass", hand)
		cymbal.rotation_degrees.z = 77.0 * side
	ball(Vector3(0, 0.42, 0), Vector3(0.64, 0.55, 0.46), WALNUT, "cloth", motion)
	ball(Vector3(0, 0.38, 0.173), Vector3(0.46, 0.37, 0.24), IVORY, "cloth", motion)
	for x: float in [-0.103, 0.103]:
		ball(Vector3(x, 0.45, 0.274), Vector3(0.073, 0.091, 0.049), INK, "enamel", motion)
	ball(Vector3(0, 0.314, 0.275), Vector3(0.218, 0.122, 0.10), OAK, "cloth", motion)
	cylinder(Vector3(0, 0.68, 0), 0.194, 0.051, BRASS, "brass", motion)
	cylinder(Vector3(0, 0.745, 0), 0.138, 0.13, CRIMSON, "cloth", motion, 0.83)
	_key(Vector3(0, 0.60, -0.31))


func clockwork_train() -> void:
	box(Vector3(0, 0.30, 0), Vector3(1.86, 0.16, 0.60), CRIMSON, "paint", 0.053)
	var locomotive := assembly(Vector3.ZERO, Vector3(0, 90, 0))
	disc(Vector3(0, 0.56, 0.25), 0.22, 0.94, TEAL, "enamel", locomotive)
	disc(Vector3(0, 0.56, 0.72), 0.211, 0.066, DARK, "metal", locomotive)
	for depth: float in [-0.13, 0.21, 0.57]:
		ring(Vector3(0, 0.56, depth), 0.217, 0.038, BRASS, "brass", locomotive)
	cylinder(Vector3(0, 0.806, 0.50), 0.094, 0.25, DARK, "metal", locomotive, 0.85)
	cylinder(Vector3(0, 0.942, 0.50), 0.154, 0.066, BRASS, "brass", locomotive, 0.86)
	ball(Vector3(0, 0.809, 0.02), Vector3(0.17, 0.24, 0.17), BRASS, "brass", locomotive)
	box(Vector3(-0.53, 0.60, 0), Vector3(0.49, 0.53, 0.59), TEAL, "enamel", 0.059)
	box(Vector3(-0.53, 0.885, 0), Vector3(0.58, 0.11, 0.69), CRIMSON, "enamel", 0.039)
	for side: float in [-1.0, 1.0]:
		box(Vector3(-0.548, 0.646, side * 0.302), Vector3(0.28, 0.21, 0.028), BRASS, "brass", 0.045)
		box(Vector3(-0.548, 0.646, side * 0.320), Vector3(0.224, 0.154, 0.022), Color("#537477"), "glass", 0.035)
		for x: float in [-0.62, 0.012, 0.60]:
			_spoked_wheel(Vector3(x, 0.164, side * 0.34), 0.156, CRIMSON)
		rod(Vector3(-0.54, 0.158, side * 0.432), Vector3(0.65, 0.158, side * 0.432), 0.026, STEEL)
	box(Vector3(0.942, 0.242, 0), Vector3(0.193, 0.2, 0.60), RUST, "metal", 0.03)
	ball(Vector3(0, 0.566, 0.772), Vector3(0.135, 0.135, 0.082), WARM_GLOW, "glow", locomotive)
	front_text(Vector3(-0.52, 0.467, 0.317), "No.  13", 0.286, LIGHT_BRASS)


func toy_airplane() -> void:
	var plane := joint(Vector3(0, 0.358, 0), Vector3.BACK, 2.1, 0.102)
	ball(Vector3(0, 0.12, 0.11), Vector3(0.42, 0.46, 1.60), CRIMSON, "enamel", plane)
	ball(Vector3(0, 0.10, -0.56), Vector3(0.26, 0.255, 1.07), RUST, "enamel", plane)
	box(Vector3(0, 0.022, 0.12), Vector3(1.88, 0.101, 0.466), IVORY, "enamel", 0.05, plane)
	box(Vector3(0, 0.481, 0.12), Vector3(1.92, 0.10, 0.46), CRIMSON, "enamel", 0.049, plane)
	box(Vector3(0, 0.098, -0.755), Vector3(0.69, 0.079, 0.28), IVORY, "enamel", 0.033, plane)
	ball(Vector3(0, 0.253, -0.77), Vector3(0.095, 0.44, 0.33), CRIMSON, "enamel", plane)
	ball(Vector3(0, 0.315, -0.17), Vector3(0.26, 0.15, 0.43), NAVY, "glass", plane)
	for x: float in [-0.63, 0.63]:
		rod(Vector3(x, 0.06, 0.275), Vector3(x, 0.463, -0.07), 0.026, WALNUT, "wood", plane)
		rod(Vector3(x, 0.06, -0.06), Vector3(x, 0.463, 0.267), 0.021, STEEL, "metal", plane)
	for x: float in [-0.235, 0.235]:
		rod(Vector3(x, 0.13, 0.19), Vector3(x * 1.39, -0.24, 0.39), 0.035, BRASS, "brass", plane)
		var tyre := cylinder(Vector3(x * 1.39, -0.26, 0.39), 0.112, 0.084, DARK, "rubber", plane)
		tyre.rotation_degrees.z = 90.0
	var prop := joint(Vector3(0, 0.128, 0.957), Vector3.BACK, 8.0, 0.0, 0.66, plane)
	ball(Vector3(0, 0, 0.026), Vector3(0.116, 0.75, 0.069), WALNUT, "wood", prop)
	disc(Vector3(0, 0, 0.065), 0.088, 0.093, BRASS, "brass", prop)
	cylinder(Vector3(0, 0.035, -0.46), 0.28, 0.07, WALNUT, "wood")


func jumping_frog() -> void:
	var hop := joint(Vector3(0, 0.28, 0), Vector3.RIGHT, 2.8, 0.16)
	ball(Vector3(0, 0.135, 0), Vector3(1.01, 0.68, 0.95), SAGE, "enamel", hop)
	ball(Vector3(0, 0.106, 0.37), Vector3(0.77, 0.38, 0.25), MINT, "enamel", hop)
	for side: float in [-1.0, 1.0]:
		ball(Vector3(side * 0.35, 0.41, 0.17), Vector3(0.35, 0.36, 0.37), SAGE, "enamel", hop)
		ball(Vector3(side * 0.35, 0.444, 0.326), Vector3(0.206, 0.219, 0.089), IVORY, "enamel", hop)
		ball(Vector3(side * 0.364, 0.451, 0.368), Vector3(0.084, 0.121, 0.031), DARK, "enamel", hop)
		ball(Vector3(side * 0.47, 0.043, -0.066), Vector3(0.47, 0.36, 0.60), TEAL, "enamel", hop).rotation_degrees.y = side * 26.0
		ball(Vector3(side * 0.41, -0.152, 0.374), Vector3(0.38, 0.187, 0.477), SAGE, "enamel", hop)
		for toe: int in 3:
			ball(Vector3(side * 0.40 + (toe - 1) * 0.087, -0.174, 0.547), Vector3(0.116, 0.087, 0.158), MINT, "enamel", hop)
	tube(PackedVector3Array([Vector3(-0.31, 0.125, 0.452), Vector3(-0.175, 0.065, 0.488), Vector3(0, 0.048, 0.50), Vector3(0.175, 0.065, 0.488), Vector3(0.31, 0.125, 0.452)]), 0.016, DARK, "metal", hop)
	_key(Vector3(0, 0.365, -0.52))


func dancing_ballerina() -> void:
	cylinder(Vector3(0, 0.096, 0), 0.45, 0.192, CRIMSON, "enamel")
	cylinder(Vector3(0, 0.199, 0), 0.41, 0.043, BRASS, "brass")
	var turn := joint(Vector3(0, 0.215, 0), Vector3.UP, 1.25)
	ball(Vector3(-0.085, 0.402, 0.042), Vector3(0.097, 0.71, 0.089), Color("#cf9d77"), "enamel", turn).rotation_degrees.z = -8.0
	ball(Vector3(0.17, 0.51, 0.05), Vector3(0.089, 0.54, 0.089), Color("#cf9d77"), "enamel", turn).rotation_degrees.z = 54.0
	ball(Vector3(-0.125, 0.07, 0.066), Vector3(0.106, 0.155, 0.16), Color("#c76f7a"), "enamel", turn)
	var skirt := cylinder(Vector3(0, 0.695, 0), 0.4, 0.15, Color("#df9ca0"), "cloth", turn, 0.1)
	skirt.rotation_degrees.z = -7.0
	for shift: float in [-0.032, 0.0, 0.039]:
		ball(Vector3(0, 0.65 + shift, 0), Vector3(0.77 - shift * 3.0, 0.071, 0.68 - shift * 3.0), Color("#edb9b0"), "cloth", turn)
	ball(Vector3(0, 0.857, 0), Vector3(0.238, 0.34, 0.18), Color("#c76f7a"), "enamel", turn)
	for side: float in [-1.0, 1.0]:
		tube(PackedVector3Array([Vector3(side * 0.098, 0.954, 0), Vector3(side * 0.28, 1.075, 0), Vector3(side * 0.222, 1.30, 0.014), Vector3(side * 0.092, 1.37, 0.04)]), 0.039, Color("#cf9d77"), "enamel", turn)
	ball(Vector3(0, 1.06, 0), Vector3(0.205, 0.241, 0.196), Color("#cf9d77"), "enamel", turn)
	ball(Vector3(0, 1.132, -0.047), Vector3(0.212, 0.18, 0.181), WALNUT, "enamel", turn)
	ball(Vector3(0, 1.235, -0.091), Vector3(0.116, 0.124, 0.114), WALNUT, "enamel", turn)
	front_text(Vector3(0, 0.105, 0.452), "ODILE", 0.27, LIGHT_BRASS)


func brass_beetle() -> void:
	var shell := joint(Vector3(0, 0.38, 0), Vector3.BACK, 2.1, 0.08)
	ball(Vector3(0, 0, -0.18), Vector3(0.86, 0.60, 1.17), INK, "metal", shell)
	for side: float in [-1.0, 1.0]:
		var cover := joint(Vector3(side * 0.18, 0.07, -0.17), Vector3.FORWARD, 2.1, 0.14, side * PI, shell)
		ball(Vector3.ZERO, Vector3(0.473, 0.56, 1.136), BRASS, "brass", cover).rotation_degrees.y = side * 3.5
		for row: int in 3:
			var z: float = row * 0.25 - 0.34
			var leg := joint(Vector3(side * 0.24, -0.078, z), Vector3.UP, 3.0, 0.13, row * 0.9, shell)
			tube(PackedVector3Array([Vector3.ZERO, Vector3(side * 0.35, 0.02, -0.08), Vector3(side * 0.51, -0.24, 0.025)]), 0.042, COPPER, "metal", leg)
		tube(PackedVector3Array([Vector3(side * 0.099, 0.078, 0.62), Vector3(side * 0.22, 0.264, 0.76), Vector3(side * 0.28, 0.27, 0.88)]), 0.024, BRASS, "brass", shell)
		ball(Vector3(side * 0.199, 0.039, 0.553), Vector3(0.111, 0.134, 0.121), TEAL, "glass", shell)
	ball(Vector3(0, 0.034, 0.405), Vector3(0.58, 0.42, 0.45), COPPER, "brass", shell)


func mechanical_elephant() -> void:
	var torso := joint(Vector3(0, 0.57, 0), Vector3.BACK, 2.4, 0.057)
	ball(Vector3(0, 0.14, -0.18), Vector3(0.83, 0.82, 1.16), SKY, "enamel", torso)
	box(Vector3(0, 0.478, -0.17), Vector3(0.69, 0.11, 0.63), CRIMSON, "cloth", 0.043, torso)
	box(Vector3(0, 0.512, -0.17), Vector3(0.44, 0.058, 0.40), GOLD, "cloth", 0.025, torso)
	ball(Vector3(0, 0.226, 0.349), Vector3(0.68, 0.71, 0.64), SKY, "enamel", torso)
	for side: float in [-1.0, 1.0]:
		for z: float in [-0.44, 0.24]:
			var leg := joint(Vector3(side * 0.255, -0.008, z), Vector3.RIGHT, 2.4, 0.15, z * 5.0 + side * PI, torso)
			cylinder(Vector3(0, -0.233, 0), 0.143, 0.47, SKY, "enamel", leg, 1.03)
			cylinder(Vector3(0, -0.445, 0), 0.149, 0.097, DARK, "metal", leg)
		ball(Vector3(side * 0.386, 0.245, 0.312), Vector3(0.48, 0.57, 0.156), NAVY, "enamel", torso).rotation_degrees.y = side * 29.0
		ball(Vector3(side * 0.391, 0.245, 0.379), Vector3(0.33, 0.42, 0.077), Color("#cc8c73"), "enamel", torso).rotation_degrees.y = side * 28.0
		ball(Vector3(side * 0.21, 0.304, 0.606), Vector3(0.084, 0.097, 0.048), INK, "enamel", torso)
		rod(Vector3(side * 0.18, 0.1, 0.563), Vector3(side * 0.206, 0.058, 0.79), 0.042, IVORY, "enamel", torso)
	var trunk := joint(Vector3(0, 0.185, 0.58), Vector3.BACK, 2.2, 0.20, 0.0, torso)
	tube(PackedVector3Array([Vector3.ZERO, Vector3(0, -0.13, 0.13), Vector3(0, -0.19, 0.29), Vector3(0, -0.12, 0.42), Vector3(0, 0.013, 0.46)]), 0.077, SKY, "enamel", trunk)
	ball(Vector3(0, 0.026, 0.46), Vector3(0.15, 0.13, 0.15), SKY, "enamel", trunk)
	_key(Vector3(0, 0.63, -0.79))


func miniature_carousel() -> void:
	cylinder(Vector3(0, 0.127, 0), 0.68, 0.25, CRIMSON, "enamel", null, 0.96)
	cylinder(Vector3(0, 0.259, 0), 0.656, 0.055, BRASS, "brass")
	var turn := joint(Vector3(0, 0.28, 0), Vector3.UP, 0.82)
	cylinder(Vector3(0, 0.02, 0), 0.601, 0.068, IVORY, "enamel", turn)
	cylinder(Vector3(0, 0.43, 0), 0.11, 0.86, BRASS, "brass", turn)
	for index: int in 4:
		var angle: float = TAU * float(index) * 0.25
		var mount := assembly(Vector3(sin(angle), 0.0, cos(angle)) * 0.408, Vector3(0, rad_to_deg(angle) + 90.0, 0), turn)
		cylinder(Vector3(0, 0.405, 0), 0.025, 0.81, BRASS, "brass", mount)
		ball(Vector3(0, 0.41, -0.02), Vector3(0.186, 0.18, 0.31), IVORY, "enamel", mount)
		ball(Vector3(0, 0.51, 0.125), Vector3(0.13, 0.20, 0.15), IVORY, "enamel", mount).rotation_degrees.x = -36.0
		box(Vector3(0, 0.494, -0.035), Vector3(0.168, 0.065, 0.105), TEAL, "enamel", 0.028, mount)
		for sign_value: float in [-1.0, 1.0]:
			for side: float in [-1.0, 1.0]:
				rod(Vector3(side * 0.05, 0.385, sign_value * 0.096), Vector3(side * 0.067, 0.255, sign_value * 0.16), 0.027, IVORY, "enamel", mount)
	cylinder(Vector3(0, 0.926, 0), 0.694, 0.105, GOLD, "enamel", turn)
	cylinder(Vector3(0, 1.087, 0), 0.694, 0.27, CRIMSON, "enamel", turn, 0.14)
	for index: int in 12:
		var angle: float = TAU * float(index) / 12.0
		var direction := Vector3(sin(angle), 0.0, cos(angle))
		rod(direction * 0.655 + Vector3(0, 0.996, 0), direction * 0.099 + Vector3(0, 1.224, 0), 0.023, LIGHT_BRASS, "brass", turn)
		ball(direction * 0.686 + Vector3(0, 0.918, 0), Vector3(0.066, 0.076, 0.066), WARM_GLOW, "glow", turn)
	ball(Vector3(0, 1.262, 0), Vector3(0.17, 0.15, 0.17), BRASS, "brass", turn)


func _key(at: Vector3, parent: Node3D = null) -> void:
	var key := joint(at, Vector3.BACK, 1.7, 0.0, 0.2, parent)
	rod(Vector3.ZERO, Vector3(0, 0, 0.19), 0.025, BRASS, "brass", key)
	for side: float in [-1.0, 1.0]:
		ring(Vector3(side * 0.05, 0, 0), 0.052, 0.029, BRASS, "brass", key)


func _spoked_wheel(at: Vector3, radius: float, enamel: Color) -> void:
	var wheel := joint(at, Vector3.BACK, 4.0)
	disc(Vector3.ZERO, radius * 0.96, 0.10, DARK, "metal", wheel)
	disc(Vector3(0, 0, 0.055), radius * 0.81, 0.03, enamel, "enamel", wheel)
	for index: int in 5:
		var angle: float = TAU * index / 5.0
		var spoke: Vector3 = Vector3(sin(angle), cos(angle), 0) * radius * 0.68
		rod(Vector3(0, 0, 0.076), spoke + Vector3(0, 0, 0.076), 0.015, BRASS, "brass", wheel)
	disc(Vector3(0, 0, 0.085), radius * 0.19, 0.032, BRASS, "brass", wheel)
