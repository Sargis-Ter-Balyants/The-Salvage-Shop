extends "res://scripts/objects/model_kit.gd"


func oil_lantern() -> void:
	cylinder(Vector3(0, 0.111, 0), 0.374, 0.22, TEAL, "enamel", null, 0.92)
	cylinder(Vector3(0, 0.23, 0), 0.293, 0.062, BRASS, "brass")
	ball(Vector3(0, 0.518, 0), Vector3(0.427, 0.625, 0.427), Color("#b99162"), "glass")
	ball(Vector3(0, 0.453, 0.193), Vector3(0.108, 0.26, 0.051), WARM_GLOW, "glow")
	cylinder(Vector3(0, 0.787, 0), 0.296, 0.081, BRASS, "brass")
	cylinder(Vector3(0, 0.892, 0), 0.276, 0.146, TEAL, "enamel", null, 0.5)
	cylinder(Vector3(0, 0.987, 0), 0.179, 0.066, BRASS, "brass")
	for side: float in [-1.0, 1.0]:
		tube(PackedVector3Array([Vector3(side * 0.257, 0.197, 0), Vector3(side * 0.374, 0.35, 0), Vector3(side * 0.369, 0.674, 0), Vector3(side * 0.25, 0.82, 0)]), 0.044, TEAL, "enamel")
		rod(Vector3(side * 0.192, 0.29, 0.2), Vector3(side * 0.179, 0.78, 0.127), 0.015, BRASS, "brass")
	tube(arc_points(Vector3(0, 0.925, 0), 0.312, 0.17, PI - 0.17, 18), 0.026, DARK, "metal")
	disc(Vector3(0.182, 0.191, 0.278), 0.052, 0.045, BRASS, "brass")


func coffee_grinder() -> void:
	box(Vector3(0, 0.272, 0), Vector3(0.786, 0.53, 0.772), WALNUT, "wood", 0.052)
	for y: float in [0.055, 0.519]:
		box(Vector3(0, y, 0), Vector3(0.848, 0.094, 0.833), OAK, "wood", 0.033)
	box(Vector3(0, 0.223, 0.385), Vector3(0.586, 0.287, 0.08), OAK, "wood", 0.032)
	disc(Vector3(0, 0.222, 0.434), 0.061, 0.063, BRASS, "brass")
	ball(Vector3(0, 0.222, 0.478), Vector3(0.123, 0.123, 0.107), DARK, "rubber")
	cylinder(Vector3(0, 0.582, 0), 0.29, 0.081, BRASS, "brass")
	cylinder(Vector3(0, 0.697, 0), 0.148, 0.228, COPPER, "metal", null, 2.05)
	cylinder(Vector3(0, 0.825, 0), 0.328, 0.085, BRASS, "brass")
	cylinder(Vector3(0, 0.87, 0), 0.289, 0.019, WALNUT, "wood")
	var handle := joint(Vector3(0, 0.873, 0), Vector3.UP, 1.7)
	tube(PackedVector3Array([Vector3.ZERO, Vector3(0, 0.21, 0), Vector3(0.33, 0.249, 0), Vector3(0.447, 0.304, 0)]), 0.036, STEEL, "metal", handle)
	ball(Vector3(0.447, 0.379, 0), Vector3(0.144, 0.177, 0.144), WALNUT, "wood", handle)


func typewriter() -> void:
	box(Vector3(0, 0.153, 0), Vector3(1.56, 0.282, 0.978), TEAL, "enamel", 0.09)
	box(Vector3(0, 0.35, -0.195), Vector3(1.46, 0.429, 0.667), TEAL, "enamel", 0.079)
	box(Vector3(0, 0.411, 0.126), Vector3(1.18, 0.048, 0.585), CHARCOAL, "metal", 0.042).rotation_degrees.x = 23.0
	for row: int in 4:
		for col: int in 10:
			var at := Vector3((col - 4.5) * 0.111 + (row - 1.5) * 0.016, 0.344 + row * 0.058, 0.366 - row * 0.12)
			cylinder(at, 0.047, 0.039, DARK, "rubber")
			cylinder(at + Vector3(0, 0.026, 0), 0.037, 0.016, IVORY, "enamel")
	box(Vector3(0, 0.264, 0.443), Vector3(0.498, 0.045, 0.08), IVORY, "enamel", 0.018)
	rod(Vector3(-0.699, 0.612, -0.428), Vector3(0.699, 0.612, -0.428), 0.069, DARK, "rubber")
	for side: float in [-1.0, 1.0]:
		cylinder(Vector3(side * 0.715, 0.613, -0.428), 0.099, 0.10, BRASS, "brass").rotation_degrees.z = 90.0
	var page := assembly(Vector3(0, 0.772, -0.473), Vector3(-13, 0, 0))
	box(Vector3.ZERO, Vector3(0.63, 0.522, 0.021), PAPER, "paper", 0.008, page)
	for index: int in 4:
		box(Vector3(-0.035, 0.127 - index * 0.069, 0.015), Vector3(0.402 - index * 0.035, 0.011, 0.005), INK, "paper", 0.0, page)
	front_text(Vector3(0, 0.144, 0.496), "CORRESPONDENT", 0.50, LIGHT_BRASS)


func sewing_machine() -> void:
	box(Vector3(0, 0.093, 0), Vector3(1.67, 0.186, 0.75), WALNUT, "wood", 0.062)
	box(Vector3(0, 0.195, 0), Vector3(1.48, 0.08, 0.63), DARK, "enamel", 0.032)
	box(Vector3(0.486, 0.61, 0), Vector3(0.376, 0.86, 0.405), DARK, "enamel", 0.116).rotation_degrees.z = 6.0
	box(Vector3(0.01, 1.016, 0), Vector3(1.32, 0.309, 0.40), DARK, "enamel", 0.119)
	box(Vector3(-0.555, 0.849, 0), Vector3(0.305, 0.435, 0.369), DARK, "enamel", 0.087)
	box(Vector3(-0.553, 0.832, 0.192), Vector3(0.206, 0.264, 0.041), BRASS, "brass", 0.031)
	ring(Vector3(0.432, 0.661, 0.207), 0.108, 0.021, GOLD, "brass")
	var wheel := joint(Vector3(0.766, 0.945, 0), Vector3.RIGHT, 3.4)
	ring(Vector3.ZERO, 0.249, 0.057, STEEL, "metal", wheel).rotation_degrees.y = 90.0
	for index: int in 5:
		var angle: float = TAU * float(index) / 5.0
		rod(Vector3.ZERO, Vector3(0, sin(angle) * 0.227, cos(angle) * 0.227), 0.023, STEEL, "metal", wheel)
	var needle := joint(Vector3(-0.611, 0.589, 0.05), Vector3.BACK, 9.0, 0.16)
	rod(Vector3.ZERO, Vector3(0, -0.294, 0.001), 0.011, STEEL, "metal", needle)
	box(Vector3(-0.618, 0.252, 0.06), Vector3(0.255, 0.031, 0.246), STEEL, "metal", 0.014)
	cylinder(Vector3(-0.323, 1.266, -0.079), 0.079, 0.211, CRIMSON, "cloth")
	for y: float in [1.162, 1.366]:
		cylinder(Vector3(-0.323, y, -0.079), 0.099, 0.027, BRASS, "brass")
	front_text(Vector3(0.066, 1.021, 0.208), "LITTLE WREN", 0.47, LIGHT_BRASS)


func desk_fan() -> void:
	cylinder(Vector3(0, 0.103, 0), 0.435, 0.205, TEAL, "enamel", null, 0.79)
	cylinder(Vector3(0, 0.367, 0), 0.084, 0.451, TEAL, "enamel", null, 0.82)
	var motor := joint(Vector3(0, 0.98, -0.108), Vector3.UP, 0.82, 0.2)
	disc(Vector3(0, 0, -0.113), 0.238, 0.378, TEAL, "enamel", motor)
	ring(Vector3(0, 0, 0.075), 0.537, 0.038, STEEL, "metal", motor)
	ring(Vector3(0, 0, 0.245), 0.54, 0.042, STEEL, "metal", motor)
	var rotor := joint(Vector3(0, 0, 0.134), Vector3.BACK, 8.2, 0.0, 0.0, motor)
	for index: int in 4:
		var blade := assembly(Vector3.ZERO, Vector3(0, 0, index * 90.0), rotor)
		ball(Vector3(0.117, 0.273, 0.005), Vector3(0.271, 0.519, 0.056), BRASS, "brass", blade).rotation_degrees.z = -25.0
	disc(Vector3(0, 0, 0.288), 0.114, 0.084, TEAL, "enamel", motor)
	for index: int in 14:
		var angle: float = TAU * float(index) / 14.0
		var direction := Vector3(sin(angle), cos(angle), 0)
		rod(direction * 0.097 + Vector3(0, 0, 0.281), direction * 0.54 + Vector3(0, 0, 0.245), 0.009, STEEL, "metal", motor)
	box(Vector3(0, 0.163, 0.36), Vector3(0.18, 0.075, 0.07), BRASS, "brass", 0.014)


func brass_telescope() -> void:
	for index: int in 3:
		var angle: float = TAU * float(index) / 3.0 + PI / 3.0
		var endpoint := Vector3(cos(angle) * 0.49, 0.047, sin(angle) * 0.49)
		rod(Vector3(0, 0.63, 0), endpoint, 0.055, WALNUT, "wood")
		rod(endpoint, endpoint * 0.88 + Vector3(0, 0.084, 0), 0.058, BRASS, "brass")
	cylinder(Vector3(0, 0.641, 0), 0.143, 0.111, BRASS, "brass")
	var scope := joint(Vector3(0, 0.772, 0), Vector3.RIGHT, 0.75, 0.147)
	scope.rotation_degrees = Vector3(-27, 66, 0)
	disc(Vector3(0, 0, 0.0), 0.156, 1.33, BRASS, "brass", scope)
	disc(Vector3(0, 0, -0.689), 0.112, 0.213, WALNUT, "wood", scope)
	disc(Vector3(0, 0, -0.814), 0.086, 0.091, BRASS, "brass", scope)
	disc(Vector3(0, 0, 0.679), 0.192, 0.136, GOLD, "brass", scope)
	disc(Vector3(0, 0, 0.752), 0.151, 0.044, Color("#4f6c78"), "glass", scope)
	ring(Vector3(0, 0, 0.784), 0.166, 0.028, LIGHT_BRASS, "brass", scope)
	for z: float in [-0.57, -0.34, 0.48, 0.58]:
		ring(Vector3(0, 0, z), 0.157, 0.026, COPPER, "metal", scope)
	disc(Vector3(0, 0, 0), 0.091, 0.044, DARK, "metal", assembly(Vector3(0.167, 0.761, 0), Vector3(0, 90, 0)))


func music_box() -> void:
	box(Vector3(0, 0.186, 0), Vector3(1.049, 0.371, 0.784), CRIMSON, "wood", 0.063)
	box(Vector3(0, 0.379, 0), Vector3(1.037, 0.083, 0.767), BRASS, "brass", 0.034)
	box(Vector3(0, 0.43, 0), Vector3(0.955, 0.065, 0.689), CRIMSON, "cloth", 0.024)
	var lid := assembly(Vector3(0, 0.438, -0.351), Vector3(-55, 0, 0))
	box(Vector3(0, 0, 0.366), Vector3(1.048, 0.108, 0.742), CRIMSON, "wood", 0.051, lid)
	box(Vector3(0, -0.059, 0.358), Vector3(0.913, 0.039, 0.63), DARK, "cloth", 0.042, lid)
	box(Vector3(0, -0.086, 0.36), Vector3(0.66, 0.021, 0.445), SKY, "glass", 0.026, lid)
	var drum := joint(Vector3(0, 0.512, 0.048), Vector3.RIGHT, 2.0)
	cylinder(Vector3.ZERO, 0.102, 0.495, BRASS, "brass", drum).rotation_degrees.z = 90.0
	for index: int in 11:
		var angle: float = index * 1.6
		ball(Vector3((index - 5) * 0.039, sin(angle) * 0.103, cos(angle) * 0.103), Vector3.ONE * 0.024, LIGHT_BRASS, "brass", drum)
	for index: int in 11:
		box(Vector3((index - 5) * 0.039, 0.478, 0.208), Vector3(0.024, 0.045, 0.18), STEEL, "metal", 0.009)
	box(Vector3(0, 0.325, 0.402), Vector3(0.185, 0.146, 0.037), BRASS, "brass", 0.025)
	disc(Vector3(0, 0.314, 0.425), 0.029, 0.015, INK, "metal")


func antique_globe() -> void:
	cylinder(Vector3(0, 0.059, 0), 0.386, 0.118, WALNUT, "wood", null, 0.84)
	cylinder(Vector3(0, 0.189, 0), 0.16, 0.21, OAK, "wood", null, 0.71)
	var arm := assembly(Vector3(0, 0.782, 0), Vector3(0, 15.0, -20.0))
	ring(Vector3.ZERO, 0.553, 0.049, BRASS, "brass", arm)
	var planet := joint(Vector3.ZERO, Vector3.UP, 1.21, 0.0, 0.15, arm)
	ball(Vector3.ZERO, Vector3.ONE * 0.99, Color("#488c91"), "enamel", planet)
	for latitude: float in [-0.305, -0.16, 0.0, 0.16, 0.305]:
		var span: float = sqrt(0.496 * 0.496 - latitude * latitude)
		ring(Vector3(0, latitude, 0), span, 0.009, Color("#698f85"), "metal", planet).rotation_degrees.x = 0.0
	for longitude: int in 5:
		ring(Vector3.ZERO, 0.497, 0.009, Color("#698f85"), "metal", planet).rotation_degrees.y = longitude * 36.0

	if not _meshes.has("globe_inlay"):
		_meshes["globe_inlay"] = _globe_inlay()
	_mesh(Vector3.ZERO, _meshes["globe_inlay"], SAGE.lightened(0.12), "enamel", planet)


func _globe_inlay() -> Mesh:
	# Simplified coastlines, drawn as separate inlays on the plotted glass globe.
	var outlines: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(-167, 64), Vector2(-141, 71), Vector2(-101, 72), Vector2(-80, 64), Vector2(-54, 50),
			Vector2(-68, 46), Vector2(-78, 29), Vector2(-86, 22), Vector2(-87, 13), Vector2(-76, 8),
			Vector2(-84, 8), Vector2(-99, 20), Vector2(-117, 29), Vector2(-126, 49), Vector2(-146, 55)]),
		PackedVector2Array([Vector2(-77, 12), Vector2(-61, 9), Vector2(-51, 3), Vector2(-34, -7), Vector2(-47, -24),
			Vector2(-54, -29), Vector2(-63, -52), Vector2(-73, -54), Vector2(-75, -18), Vector2(-80, -4)]),
		PackedVector2Array([Vector2(-56, 60), Vector2(-49, 77), Vector2(-27, 81), Vector2(-15, 73), Vector2(-28, 61), Vector2(-47, 57)]),
		PackedVector2Array([Vector2(-17, 13), Vector2(-14, 28), Vector2(0, 36), Vector2(15, 35), Vector2(32, 31), Vector2(37, 18),
			Vector2(50, 11), Vector2(40, -12), Vector2(34, -28), Vector2(18, -36), Vector2(11, -22), Vector2(7, 4), Vector2(-6, 5)]),
		PackedVector2Array([Vector2(-10, 35), Vector2(-10, 48), Vector2(5, 54), Vector2(13, 69), Vector2(28, 70), Vector2(39, 61),
			Vector2(58, 67), Vector2(85, 73), Vector2(136, 73), Vector2(166, 64), Vector2(149, 51), Vector2(139, 38),
			Vector2(121, 22), Vector2(110, 20), Vector2(107, 8), Vector2(101, 7), Vector2(93, 18), Vector2(81, 7),
			Vector2(75, 10), Vector2(67, 25), Vector2(56, 25), Vector2(50, 13), Vector2(42, 18), Vector2(34, 33),
			Vector2(24, 40), Vector2(16, 38), Vector2(8, 42), Vector2(1, 39)]),
		PackedVector2Array([Vector2(114, -34), Vector2(112, -22), Vector2(124, -13), Vector2(137, -12), Vector2(139, -16),
			Vector2(145, -11), Vector2(152, -23), Vector2(153, -36), Vector2(144, -39), Vector2(131, -32), Vector2(121, -34)]),
		PackedVector2Array([Vector2(47, -12), Vector2(51, -18), Vector2(47, -26), Vector2(43, -23)]),
	]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for outline: PackedVector2Array in outlines:
		var tris := Geometry2D.triangulate_polygon(outline)
		for index: int in range(0, tris.size(), 3):
			_globe_triangle(surface, outline[tris[index]], outline[tris[index + 1]], outline[tris[index + 2]])
	surface.index()
	return surface.commit()


func _globe_triangle(surface: SurfaceTool, a: Vector2, b: Vector2, c: Vector2) -> void:
	if maxf(a.distance_to(b), maxf(b.distance_to(c), c.distance_to(a))) > 8.0:
		var ab: Vector2 = (a + b) * 0.5
		var bc: Vector2 = (b + c) * 0.5
		var ca: Vector2 = (c + a) * 0.5
		_globe_triangle(surface, a, ab, ca)
		_globe_triangle(surface, ab, b, bc)
		_globe_triangle(surface, ca, bc, c)
		_globe_triangle(surface, ab, bc, ca)
		return
	var p: Vector3 = _globe_normal(a)
	var q: Vector3 = _globe_normal(b)
	var r: Vector3 = _globe_normal(c)
	var vertices: Array[Vector3] = [p, q, r]
	if (r - p).cross(q - p).dot(p) < 0.0:
		vertices = [p, r, q]
	for normal: Vector3 in vertices:
		surface.set_normal(normal)
		surface.add_vertex(normal * 0.505)


func _globe_normal(coordinates: Vector2) -> Vector3:
	var lon: float = deg_to_rad(coordinates.x)
	var lat: float = deg_to_rad(coordinates.y)
	return Vector3(sin(lon) * cos(lat), sin(lat), cos(lon) * cos(lat))



func mechanical_cash_register() -> void:
	box(Vector3(0, 0.175, 0), Vector3(1.48, 0.35, 0.92), WALNUT, "wood", 0.061)
	box(Vector3(0, 0.468, -0.075), Vector3(1.33, 0.52, 0.771), BRASS, "brass", 0.079)
	box(Vector3(0, 0.237, 0.461), Vector3(1.09, 0.212, 0.073), OAK, "wood", 0.035)
	box(Vector3(0, 0.245, 0.505), Vector3(0.229, 0.088, 0.042), BRASS, "brass", 0.024)
	box(Vector3(0, 0.783, -0.298), Vector3(0.912, 0.446, 0.249), BRASS, "brass", 0.063)
	box(Vector3(0, 0.836, -0.163), Vector3(0.732, 0.207, 0.061), CHARCOAL, "metal", 0.026)
	front_text(Vector3(0, 0.843, -0.126), "$  3.75", 0.52, GREEN_GLOW)
	for row: int in 3:
		for index: int in 8:
			var at := Vector3((index - 3.5) * 0.142, 0.457 + row * 0.085, 0.376 - row * 0.143)
			rod(at, at - Vector3(0, 0.123, 0.043), 0.024, STEEL)
			cylinder(at, 0.057, 0.036, IVORY if index < 6 else TEAL, "enamel")
	for x: float in [-0.56, 0.56]:
		gear(Vector3(x, 0.452, 0.350), 0.087, 11, LIGHT_BRASS)
	var lever := joint(Vector3(0.726, 0.566, -0.09), Vector3.RIGHT, 1.22, 0.15)
	rod(Vector3.ZERO, Vector3(0.091, 0.313, 0.003), 0.028, STEEL, "metal", lever)
	ball(Vector3(0.124, 0.316, 0.003), Vector3(0.17, 0.123, 0.119), WALNUT, "wood", lever)


func porcelain_tea_set() -> void:
	var white := Color("#edeee0")
	var blue := Color("#466d91")
	cylinder(Vector3(-0.225, 0.049, -0.11), 0.453, 0.097, white, "enamel", null, 1.05)
	ball(Vector3(-0.225, 0.413, -0.12), Vector3(0.76, 0.664, 0.705), white, "enamel")
	cylinder(Vector3(-0.225, 0.697, -0.12), 0.252, 0.082, blue, "enamel")
	ball(Vector3(-0.225, 0.763, -0.12), Vector3(0.395, 0.132, 0.395), white, "enamel")
	ball(Vector3(-0.225, 0.847, -0.12), Vector3(0.109, 0.104, 0.109), blue, "enamel")
	tube(PackedVector3Array([Vector3(-0.533, 0.492, -0.12), Vector3(-0.787, 0.667, -0.12), Vector3(-0.881, 0.577, -0.12), Vector3(-0.83, 0.333, -0.12), Vector3(-0.533, 0.283, -0.12)]), 0.048, blue, "enamel")
	tube(PackedVector3Array([Vector3(0.065, 0.354, -0.14), Vector3(0.239, 0.443, -0.14), Vector3(0.361, 0.685, -0.14)]), 0.075, white, "enamel")
	ring(Vector3(0.361, 0.679, -0.14), 0.066, 0.024, blue, "enamel").rotation_degrees.x = 17.0
	for pos: Vector3 in [Vector3(0.339, 0, 0.32), Vector3(0.622, 0, -0.15)]:
		var cup := assembly(pos)
		cylinder(Vector3(0, 0.034, 0), 0.243, 0.062, white, "enamel", cup)
		cylinder(Vector3(0, 0.153, 0), 0.139, 0.204, white, "enamel", cup, 1.31)
		ring(Vector3(0, 0.26, 0), 0.18, 0.032, blue, "enamel", cup).rotation_degrees.x = 0.0
		cylinder(Vector3(0, 0.246, 0), 0.156, 0.02, Color("#6c5039"), "glass", cup)
		ring(Vector3(0.166, 0.174, 0), 0.085, 0.028, blue, "enamel", cup)
	for x: int in 5:
		ball(Vector3(-0.225 + (x - 2) * 0.10, 0.44 + sin(x) * 0.05, 0.217 - absf(x - 2) * 0.033), Vector3(0.072, 0.139, 0.033), blue, "enamel").rotation_degrees.z = 25.0
