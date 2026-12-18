extends "res://scripts/objects/model_kit.gd"


func pocket_watch() -> void:
	var rest := assembly(Vector3(0, 0.36, 0.12), Vector3(-33, 0, 0))
	disc(Vector3.ZERO, 0.52, 0.144, WALNUT, "metal", rest)
	ring(Vector3(0, 0, 0.055), 0.517, 0.053, LIGHT_BRASS, "brass", rest)
	dial(Vector3(0, 0, 0.075), 0.49, 12, true, BRASS, rest)
	cylinder(Vector3(0, 0.557, 0), 0.077, 0.129, BRASS, "brass", rest)
	ring(Vector3(0, 0.657, 0), 0.072, 0.023, BRASS, "brass", rest)
	var chain_path := PackedVector3Array([
		rest.transform * Vector3(0, 0.69, -0.028), Vector3(0.148, 0.50, -0.19),
		Vector3(0.259, 0.29, -0.281), Vector3(0.264, 0.16, -0.354), Vector3(0.43, 0.095, -0.338),
		Vector3(0.592, 0.08, -0.194), Vector3(0.744, 0.057, -0.249),
	])
	var chain_index: int = 0
	for index: int in chain_path.size() - 1:
		var from: Vector3 = chain_path[index]
		var to: Vector3 = chain_path[index + 1]
		var links: int = maxi(1, roundi(from.distance_to(to) / 0.067))
		for link: int in links:
			var chain_link := ring(from.lerp(to, float(link) / float(links)), 0.043, 0.015, BRASS, "brass")
			chain_link.rotation_degrees = Vector3(24 + 62 * (chain_index % 2), 19, 29)
			chain_index += 1
	front_text(Vector3(0, 0.23, 0.113), "ORCHARD", 0.38, INK, rest)


func alarm_clock() -> void:
	var body := joint(Vector3(0, 0.575, 0), Vector3.BACK, 7.0, 0.028)
	disc(Vector3.ZERO, 0.466, 0.335, RUST, "enamel", body)
	dial(Vector3(0, 0, 0.174), 0.439, 12, true, STEEL, body)
	for side: float in [-1.0, 1.0]:
		rod(Vector3(side * 0.239, -0.331, 0.035), Vector3(side * 0.35, -0.541, 0.13), 0.045, BRASS, "brass", body)
		var bell := assembly(Vector3(side * 0.323, 0.459, -0.022), Vector3(0, 0, -side * 24.0), body)
		ball(Vector3.ZERO, Vector3(0.417, 0.249, 0.409), RUST, "enamel", bell)
		cylinder(Vector3(0, -0.042, 0), 0.204, 0.054, BRASS, "brass", bell)
		ball(Vector3(0, 0.125, 0), Vector3(0.083, 0.083, 0.083), BRASS, "brass", bell)
	rod(Vector3(0, 0.47, 0), Vector3(0, 0.597, 0), 0.027, BRASS, "brass", body)
	rod(Vector3(-0.085, 0.597, 0), Vector3(0.083, 0.597, 0), 0.026, DARK, "metal", body)


func cuckoo_clock() -> void:
	box(Vector3(0, 0.795, 0), Vector3(0.884, 0.87, 0.399), WALNUT, "wood", 0.045)
	for side: float in [-1.0, 1.0]:
		box(Vector3(side * 0.253, 1.31, 0), Vector3(0.108, 0.69, 0.59), OAK, "wood", 0.032).rotation_degrees.z = side * 45.0
		for course: int in 4:
			box(Vector3(side * (0.08 + course * 0.122), 1.47 - course * 0.112, 0.266), Vector3(0.13, 0.142, 0.084), WALNUT.lightened(float(course) * 0.05), "wood", 0.025).rotation_degrees.z = side * 45.0
	box(Vector3(0, 1.243, 0.06), Vector3(0.47, 0.39, 0.35), OAK, "wood", 0.035)
	box(Vector3(0, 1.227, 0.247), Vector3(0.276, 0.27, 0.061), CHARCOAL, "wood", 0.039)
	var bird := joint(Vector3(0, 1.206, 0.295), Vector3.UP, 2.25, 0.40)
	ball(Vector3(0, -0.034, 0.028), Vector3(0.19, 0.128, 0.24), SAGE, "enamel", bird)
	ball(Vector3(0, 0.036, 0.11), Vector3(0.112, 0.114, 0.134), SAGE, "enamel", bird)
	ball(Vector3(0, 0.029, 0.185), Vector3(0.052, 0.052, 0.082), GOLD, "enamel", bird)
	dial(Vector3(0, 0.807, 0.233), 0.342)
	box(Vector3(0, 0.372, 0), Vector3(0.97, 0.108, 0.49), OAK, "wood", 0.034)
	var pendulum := joint(Vector3(0, 0.381, 0.11), Vector3.BACK, 2.9, 0.233)
	rod(Vector3.ZERO, Vector3(0, -0.332, 0), 0.02, BRASS, "brass", pendulum)
	disc(Vector3(0, -0.322, 0), 0.104, 0.041, BRASS, "brass", pendulum)
	for side: float in [-1.0, 1.0]:
		rod(Vector3(side * 0.274, 0.345, 0.035), Vector3(side * 0.274, 0.11, 0.035), 0.014, STEEL)
		ball(Vector3(side * 0.274, 0.084, 0.035), Vector3(0.105, 0.162, 0.105), WALNUT, "wood")


func mantel_clock() -> void:
	box(Vector3(0, 0.075, 0), Vector3(1.67, 0.15, 0.56), WALNUT, "wood", 0.051)
	box(Vector3(0, 0.173, 0), Vector3(1.54, 0.13, 0.51), OAK, "wood", 0.038)
	ball(Vector3(0, 0.421, 0), Vector3(1.54, 0.76, 0.48), WALNUT, "wood")
	disc(Vector3(0, 0.607, -0.014), 0.494, 0.444, OAK, "wood")
	dial(Vector3(0, 0.603, 0.227), 0.387)
	for x: float in [-0.6, 0.6]:
		ball(Vector3(x, 0.347, 0.231), Vector3(0.238, 0.294, 0.11), OAK.lightened(0.09), "wood")
		disc(Vector3(x, 0.295, 0.291), 0.07, 0.023, BRASS, "brass")
	ring(Vector3(0, 0.603, 0.232), 0.421, 0.036, BRASS, "brass")
	front_text(Vector3(0, 0.178, 0.263), "HART & CO.", 0.40, LIGHT_BRASS)


func brass_stopwatch() -> void:
	var shell := assembly(Vector3(0, 0.46, 0), Vector3(-25, 0, 0))
	disc(Vector3.ZERO, 0.465, 0.215, BRASS, "brass", shell)
	ring(Vector3(0, 0, 0.10), 0.465, 0.047, LIGHT_BRASS, "brass", shell)
	dial(Vector3(0, 0, 0.114), 0.427, 20, true, STEEL, shell)
	disc(Vector3(0, 0.15, 0.163), 0.095, 0.02, SAGE, "enamel", shell)
	var sweep := joint(Vector3(0, -0.04, 0.181), Vector3.BACK, -1.72, 0.0, 0.5, shell)
	box(Vector3(0, 0.138, 0), Vector3(0.019, 0.313, 0.01), RUST, "enamel", 0.0, sweep)
	cylinder(Vector3(0, 0.495, 0), 0.062, 0.125, BRASS, "brass", shell)
	cylinder(Vector3(0, 0.583, 0), 0.114, 0.068, STEEL, "metal", shell)
	ring(Vector3(0, 0.688, 0), 0.099, 0.028, BRASS, "brass", shell)
	rod(Vector3(0.301, 0.31, 0), Vector3(0.393, 0.413, 0), 0.039, BRASS, "brass", shell)
	ball(Vector3(0.414, 0.44, 0), Vector3(0.17, 0.07, 0.12), DARK, "rubber", shell)


func ship_chronometer() -> void:
	box(Vector3(0, 0.174, 0), Vector3(1.22, 0.348, 1.01), WALNUT, "wood", 0.059)
	box(Vector3(0, 0.359, 0), Vector3(1.17, 0.115, 0.952), OAK, "wood", 0.035)
	box(Vector3(0, 0.745, -0.35), Vector3(1.179, 0.687, 0.122), WALNUT, "wood", 0.048).rotation_degrees.x = -13.0
	box(Vector3(0, 0.747, -0.268), Vector3(1.001, 0.498, 0.037), OAK, "wood", 0.038).rotation_degrees.x = -13.0
	front_text(Vector3(0, 0.76, -0.223), "H.M.S.  WREN", 0.49, LIGHT_BRASS)
	var gimbal := joint(Vector3(0, 0.489, 0.075), Vector3.FORWARD, 1.35, 0.28)
	ring(Vector3.ZERO, 0.424, 0.067, BRASS, "brass", gimbal).rotation_degrees = Vector3(30.0, 0, 0)
	var face := assembly(Vector3(0, 0.022, 0.017), Vector3(-62, 0, 0), gimbal)
	disc(Vector3.ZERO, 0.339, 0.116, BRASS, "brass", face)
	dial(Vector3(0, 0, 0.062), 0.32, 12, true, LIGHT_BRASS, face)
	for x: float in [-0.52, 0.52]:
		box(Vector3(x, 0.313, 0.508), Vector3(0.109, 0.178, 0.048), BRASS, "brass", 0.018)
	box(Vector3(0, 0.267, 0.519), Vector3(0.235, 0.153, 0.039), BRASS, "brass", 0.025)
	screw(Vector3(0, 0.263, 0.544))


func astronomical_clock() -> void:
	cylinder(Vector3(0, 0.086, 0), 0.506, 0.173, DARK, "metal")
	disc(Vector3(0, 0.783, -0.02), 0.68, 0.212, NAVY, "enamel")
	disc(Vector3(0, 0.783, 0.097), 0.59, 0.059, CHARCOAL, "metal")
	for radius: float in [0.348, 0.474, 0.557, 0.642]:
		ring(Vector3(0, 0.783, 0.144), radius, 0.023, BRASS, "brass")
	var orbit := joint(Vector3(0, 0.783, 0.162), Vector3.BACK, -0.72)
	rod(Vector3(-0.496, 0, 0), Vector3(0.496, 0, 0), 0.017, BRASS, "brass", orbit)
	ball(Vector3(0.422, 0, 0), Vector3(0.144, 0.144, 0.144), WARM_GLOW, "glow", orbit)
	ball(Vector3(-0.372, 0, 0), Vector3(0.119, 0.119, 0.119), SKY, "metal", orbit)
	for index: int in 12:
		var angle: float = TAU * float(index) / 12.0
		ball(Vector3(sin(angle) * 0.523, 0.783 + cos(angle) * 0.523, 0.137), Vector3.ONE * 0.044, LIGHT_BRASS, "brass")
	dial(Vector3(0, 0.789, 0.194), 0.263, 12, true)
	front_text(Vector3(0, 0.478, 0.15), "SIDEREAL", 0.31, LIGHT_BRASS)


func mechanical_calendar() -> void:
	box(Vector3(0, 0.078, 0), Vector3(1.47, 0.158, 0.65), WALNUT, "wood", 0.051)
	box(Vector3(0, 0.551, 0), Vector3(1.32, 0.904, 0.506), TEAL, "enamel", 0.099)
	box(Vector3(0, 0.604, 0.255), Vector3(1.16, 0.657, 0.065), BRASS, "brass", 0.046)
	box(Vector3(0, 0.604, 0.296), Vector3(1.09, 0.582, 0.054), CHARCOAL, "metal", 0.04)
	for index: int in 3:
		var x: float = (index - 1) * 0.353
		box(Vector3(x, 0.607, 0.332), Vector3(0.307, 0.353, 0.042), IVORY, "paper", 0.022)
		box(Vector3(x, 0.607, 0.36), Vector3(0.301, 0.019, 0.008), OAK, "wood", 0.0)
		front_text(Vector3(x, 0.694, 0.36), ["FRI", "18", "DEC"][index], 0.25, INK)
		front_text(Vector3(x, 0.504, 0.36), ["DAY", "DATE", "MON"][index], 0.158, RUST)
	front_text(Vector3(0, 0.187, 0.262), "EVERY DAY IS A GIFT", 0.69, LIGHT_BRASS)
	var wheel := joint(Vector3(0.719, 0.561, -0.033), Vector3.RIGHT, 1.34)
	ring(Vector3.ZERO, 0.134, 0.036, BRASS, "brass", wheel).rotation_degrees.y = 90.0
	rod(Vector3(0, -0.104, 0), Vector3(0, 0.104, 0), 0.019, BRASS, "brass", wheel)


func antique_metronome() -> void:
	box(Vector3(0, 0.078, 0), Vector3(0.742, 0.153, 0.59), WALNUT, "wood", 0.038)
	var body := cylinder(Vector3(0, 0.661, -0.021), 0.458, 1.091, OAK, "wood", null, 0.32)
	var body_mesh := body.mesh as CylinderMesh
	body_mesh = body_mesh.duplicate()
	body_mesh.radial_segments = 4
	body.mesh = body_mesh
	body.rotation_degrees.y = 45.0
	body.scale.z = 0.68
	box(Vector3(0, 0.738, 0.202), Vector3(0.17, 0.811, 0.036), BRASS, "brass", 0.022)
	for index: int in 9:
		box(Vector3(0, 0.409 + index * 0.073, 0.229), Vector3(0.107, 0.011, 0.01), INK, "metal", 0.0)
	var pendulum := joint(Vector3(0, 0.239, 0.261), Vector3.BACK, 3.56, 0.37)
	rod(Vector3.ZERO, Vector3(0, 0.91, 0), 0.018, STEEL, "metal", pendulum)
	box(Vector3(0, 0.534, 0), Vector3(0.15, 0.18, 0.071), BRASS, "brass", 0.024, pendulum)
	disc(Vector3(0, 0.023, 0.025), 0.082, 0.04, BRASS, "brass", pendulum)


func golden_pendulum_clock() -> void:
	box(Vector3(0, 0.096, 0), Vector3(0.92, 0.189, 0.52), WALNUT, "wood", 0.046)
	box(Vector3(0, 0.219, 0), Vector3(0.79, 0.105, 0.451), GOLD, "brass", 0.043)
	box(Vector3(0, 0.993, -0.139), Vector3(0.65, 1.507, 0.198), OAK, "wood", 0.049)
	for side: float in [-1.0, 1.0]:
		var x: float = side * 0.333
		cylinder(Vector3(x, 0.915, 0.116), 0.073, 1.38, BRASS, "brass")
		for y: float in [0.287, 0.345, 1.48, 1.54]:
			cylinder(Vector3(x, y, 0.116), 0.095, 0.05, LIGHT_BRASS, "brass")
	box(Vector3(0, 1.624, -0.031), Vector3(0.87, 0.166, 0.44), GOLD, "brass", 0.042)
	disc(Vector3(0, 1.55, 0.10), 0.344, 0.276, GOLD, "brass")
	dial(Vector3(0, 1.465, 0.259), 0.261, 12, true, LIGHT_BRASS)
	var pendulum := joint(Vector3(0, 1.16, 0.168), Vector3.BACK, 2.63, 0.29)
	rod(Vector3.ZERO, Vector3(0, -0.632, 0), 0.027, GOLD, "brass", pendulum)
	disc(Vector3(0, -0.684, 0.019), 0.146, 0.063, LIGHT_BRASS, "brass", pendulum)
	ring(Vector3(0, -0.684, 0.061), 0.109, 0.027, GOLD, "brass", pendulum)
	ball(Vector3(0, 1.896, 0.012), Vector3(0.26, 0.19, 0.26), GOLD, "brass")
