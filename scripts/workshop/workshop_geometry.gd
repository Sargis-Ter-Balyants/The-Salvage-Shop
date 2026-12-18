class_name WorkshopGeometry
extends RefCounted
## Lightweight reusable bevel, prop and material kit for the room.

const TIMBER: Shader = preload("res://assets/textures/workshop/timber.gdshader")
const GLOW: Shader = preload("res://assets/textures/workshop/window_glow.gdshader")
const FACE_NORMALS: Array[Vector3] = [
	Vector3.LEFT, Vector3.RIGHT, Vector3.DOWN, Vector3.UP, Vector3.FORWARD, Vector3.BACK,
]

var _bevel_meshes: Dictionary = {}
var _cylinders: Dictionary = {}
var _spheres: Dictionary = {}
var _materials: Dictionary = {}
var _batch_jobs: Dictionary = {}
var _batch_target: Node3D

func finish() -> void:
	if not is_instance_valid(_batch_target):
		return
	for value: Variant in _batch_jobs.values():
		var job: Dictionary = value
		var surface: SurfaceTool = job.surface
		surface.set_material(job.material)
		var geometry := MeshInstance3D.new()
		geometry.mesh = surface.commit()
		geometry.cast_shadow = job.shadow
		_batch_target.add_child(geometry)
	_batch_jobs.clear()
	_batch_target = null

func batch(parent: Node3D) -> void:
	finish()
	_batch_target = parent

func plain(hex: String, metal: float = 0.0, roughness: float = 0.76, emission: float = 0.0) -> StandardMaterial3D:
	var key := "plain:%s:%s:%s:%s" % [hex, metal, roughness, emission]
	if _materials.has(key):
		return _materials[key] as StandardMaterial3D
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(html(hex))
	mat.metallic = metal
	mat.roughness = roughness
	if emission > 0.0:
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		mat.emission_energy_multiplier = emission
	_materials[key] = mat
	return mat

func timber(base: String, grain: String, strength: float = 0.36, direction: float = 0.0) -> ShaderMaterial:
	var key := "timber:%s:%s:%s:%s" % [base, grain, strength, direction]
	if _materials.has(key):
		return _materials[key] as ShaderMaterial
	var mat := ShaderMaterial.new()
	mat.shader = TIMBER
	mat.set_shader_parameter("base_color", Color(html(base)))
	mat.set_shader_parameter("grain_color", Color(html(grain)))
	mat.set_shader_parameter("grain_strength", strength)
	mat.set_shader_parameter("direction", direction)
	_materials[key] = mat
	return mat

func glow(hex: String, intensity: float, is_shaft: bool = false) -> ShaderMaterial:
	var key := "glow:%s:%s:%s" % [hex, intensity, is_shaft]
	if _materials.has(key):
		return _materials[key] as ShaderMaterial
	var mat := ShaderMaterial.new()
	mat.shader = GLOW
	var color := Color(html(hex))
	color.a = intensity
	mat.set_shader_parameter("light_color", color)
	mat.set_shader_parameter("shaft", is_shaft)
	_materials[key] = mat
	return mat

func html(value: String) -> String:
	return value if value.begins_with("#") else "#" + value

func group(parent: Node3D, at: Vector3, angles: Vector3 = Vector3.ZERO) -> Node3D:
	var child := Node3D.new()
	child.position = at
	child.rotation_degrees = angles
	parent.add_child(child)
	return child

func bevel_box(parent: Node3D, at: Vector3, dimensions: Vector3, material: Material, radius: float = 0.035,
		angles: Vector3 = Vector3.ZERO, shadow: bool = true) -> MeshInstance3D:
	var key := "%s/%s" % [dimensions, radius]
	if not _bevel_meshes.has(key):
		_bevel_meshes[key] = _create_beveled_box(dimensions, radius)
	return put(parent, _bevel_meshes[key] as Mesh, at, material, angles, shadow)

func cylinder(parent: Node3D, at: Vector3, radius: float, height: float, material: Material,
		angles: Vector3 = Vector3.ZERO, top: float = -1.0, segments: int = 16,
		shadow: bool = true) -> MeshInstance3D:
	var key := "%s/%s/%s/%s" % [radius, height, top, segments]
	if not _cylinders.has(key):
		var mesh := CylinderMesh.new()
		mesh.radial_segments = segments
		mesh.rings = 0
		mesh.top_radius = radius if top < 0.0 else top
		mesh.bottom_radius = radius
		mesh.height = height
		_cylinders[key] = mesh
	return put(parent, _cylinders[key] as Mesh, at, material, angles, shadow)

func sphere(parent: Node3D, at: Vector3, dimensions: Vector3, material: Material,
		angles: Vector3 = Vector3.ZERO, shadow: bool = true) -> MeshInstance3D:
	const RADIUS := 0.5
	var key := str(RADIUS)
	if not _spheres.has(key):
		var mesh := SphereMesh.new()
		mesh.radius = RADIUS
		mesh.height = RADIUS * 2.0
		mesh.radial_segments = 14
		mesh.rings = 7
		_spheres[key] = mesh
	return put(parent, _spheres[key] as Mesh, at, material, angles, shadow, dimensions)

func ring(parent: Node3D, at: Vector3, radius: float, wall: float, material: Material,
		angles: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var key := "ring/%s/%s" % [radius, wall]
	if not _cylinders.has(key):
		var mesh := TorusMesh.new()
		mesh.inner_radius = radius - wall * 0.5
		mesh.outer_radius = radius + wall * 0.5
		mesh.rings = 20
		mesh.ring_segments = 7
		_cylinders[key] = mesh
	return put(parent, _cylinders[key] as Mesh, at, material, angles)

func rod(parent: Node3D, start: Vector3, end: Vector3, radius: float, material: Material,
		segments: int = 12) -> MeshInstance3D:
	var line := end - start
	var quat := Quaternion(Vector3.UP, line.normalized())
	var angles := Basis(quat).get_euler() * (180.0 / PI)
	return cylinder(parent, start.lerp(end, 0.5), radius, line.length(), material, angles, -1.0, segments)

func put(parent: Node3D, mesh: Mesh, at: Vector3, material: Material, angles: Vector3 = Vector3.ZERO,
		shadow: bool = true, scaling: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mode := GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var basis := Basis.from_euler(angles * (PI / 180.0)).scaled_local(scaling)
	var transform := Transform3D(basis, at)
	if is_instance_valid(_batch_target):
		var key := "%s/%s" % [material.get_instance_id(), mode]
		if not _batch_jobs.has(key):
			_batch_jobs[key] = {"surface": SurfaceTool.new(), "material": material, "shadow": mode}
		var surface: SurfaceTool = _batch_jobs[key].surface
		var local_transform := Transform3D.IDENTITY
		var node := parent
		while node != _batch_target and node != null:
			local_transform = node.transform * local_transform
			node = node.get_parent() as Node3D
		assert(node == _batch_target)
		surface.append_from(mesh, 0, local_transform * transform)
		return null
	var geometry := MeshInstance3D.new()
	geometry.mesh = mesh
	geometry.material_override = material
	geometry.cast_shadow = mode
	geometry.transform = transform
	parent.add_child(geometry)
	return geometry

func decal(parent: Node3D, at: Vector3, dimensions: Vector2, material: Material,
		angles: Vector3 = Vector3(-90.0, 0.0, 0.0)) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = dimensions
	return put(parent, quad, at, material, angles, false)

func label(parent: Node3D, value: String, at: Vector3, height: float, color: String,
		angles: Vector3 = Vector3.ZERO) -> Label3D:
	var lettering := Label3D.new()
	lettering.text = value
	lettering.pixel_size = height / 40.0
	lettering.position = at
	lettering.rotation_degrees = angles
	lettering.font_size = 38
	lettering.outline_size = 0
	lettering.modulate = Color(html(color))
	lettering.shaded = true
	lettering.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	parent.add_child(lettering)
	return lettering

func _create_beveled_box(dimensions: Vector3, radius: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := dimensions * 0.5
	var inset := clampf(radius, 0.0001, minf(half.x, minf(half.y, half.z)) * 0.76)
	for normal: Vector3 in FACE_NORMALS:
		var face_axis := normal.abs().max_axis_index()
		var axis_u := (face_axis + 1) % 3
		var axis_v := (face_axis + 2) % 3
		var center := normal * half[face_axis]
		var across := Vector3.ZERO
		var upright := Vector3.ZERO
		across[axis_u] = half[axis_u] - inset
		upright[axis_v] = half[axis_v] - inset
		_polygon(surface, [center - across - upright, center + across - upright,
			center + across + upright, center - across + upright], normal, dimensions)
	for axis: int in range(3):
		var u := (axis + 1) % 3
		var v := (axis + 2) % 3
		for sign_u: float in [-1.0, 1.0]:
			for sign_v: float in [-1.0, 1.0]:
				var a := Vector3.ZERO
				var b := Vector3.ZERO
				var normal := Vector3.ZERO
				var end := Vector3.ZERO
				a[u] = half[u] * sign_u
				a[v] = (half[v] - inset) * sign_v
				b[u] = (half[u] - inset) * sign_u
				b[v] = half[v] * sign_v
				normal[u] = sign_u
				normal[v] = sign_v
				end[axis] = half[axis] - inset
				_polygon(surface, [a - end, a + end, b + end, b - end], normal.normalized(), dimensions)
	for sign_x: float in [-1.0, 1.0]:
		for sign_y: float in [-1.0, 1.0]:
			for sign_z: float in [-1.0, 1.0]:
				var normal := Vector3(sign_x, sign_y, sign_z)
				var inner := (half - Vector3.ONE * inset) * normal
				_polygon(surface, [inner + Vector3(sign_x * inset, 0, 0), inner + Vector3(0, sign_y * inset, 0),
					inner + Vector3(0, 0, sign_z * inset)], normal.normalized(), dimensions)
	surface.index()
	return surface.commit()

func _polygon(surface: SurfaceTool, points: Array[Vector3], normal: Vector3, dimensions: Vector3) -> void:
	if (points[1] - points[0]).cross(points[2] - points[0]).dot(normal) > 0.0:
		points.reverse()
	var main_axis := normal.abs().max_axis_index()
	var u := 2 if main_axis == 0 else 0
	var v := 2 if main_axis == 1 else 1
	for index: int in range(1, points.size() - 1):
		for point: Vector3 in [points[0], points[index], points[index + 1]]:
			surface.set_normal(normal)
			surface.set_uv(Vector2(point[u] / dimensions[u], point[v] / dimensions[v]) + Vector2.ONE * 0.5)
			surface.add_vertex(point)
