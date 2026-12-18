extends RefCounted
## Shared low-resolution meshes and material finishes for the hand-authored catalog.

const Motion = preload("res://scripts/objects/model_motion.gd")
const PATINA = preload("res://assets/models/patina.gdshader")

const BRASS := Color("#ce9c4c")
const LIGHT_BRASS := Color("#edc479")
const COPPER := Color("#bd6747")
const STEEL := Color("#a4afad")
const SILVER := Color("#c7cbc7")
const DARK := Color("#2b302d")
const CHARCOAL := Color("#302821")
const WALNUT := Color("#643e2f")
const OAK := Color("#ae7750")
const TEAL := Color("#3c8582")
const SAGE := Color("#7b9470")
const MINT := Color("#a4c0a6")
const RUST := Color("#b45038")
const CRIMSON := Color("#8c3942")
const NAVY := Color("#31495e")
const SKY := Color("#83a4b5")
const IVORY := Color("#eddfb7")
const PAPER := Color("#efe2bb")
const INK := Color("#403425")
const ORANGE := Color("#d38343")
const GOLD := Color("#dca437")
const GREEN_GLOW := Color("#d3dd95")
const WARM_GLOW := Color("#ffba64")

const FINISHES := {
	"paint": Vector4(0.14, 0.34, 0.0, 1.0),
	"metal": Vector4(0.62, 0.44, 0.0, 1.0),
	"brass": Vector4(0.63, 0.51, 0.0, 1.0),
	"enamel": Vector4(0.08, 0.68, 0.0, 0.64),
	"wood": Vector4(0.0, 0.24, 0.94, 0.66),
	"paper": Vector4(0.0, 0.10, 0.0, 0.32),
	"cloth": Vector4(0.0, 0.05, 0.2, 0.52),
	"rubber": Vector4(0.0, 0.20, 0.0, 0.36),
	"glass": Vector4(0.22, 0.78, 0.0, 0.46),
	"glow": Vector4(0.04, 0.57, 0.0, 0.60),
}

static var _materials: Dictionary = {}
static var _meshes: Dictionary = {}
var root: Node3D = Node3D.new()
var joints: Array[Node3D] = []
var surfaces: Array[MeshInstance3D] = []
var service_hinges: Array[Dictionary] = []


func finish(id: String, restored: bool) -> Node3D:
	var bounds := _bounds(root, Transform3D.IDENTITY)
	var longest: float = maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
	var factor: float = 1.68 / longest if longest > 0.0 else 1.0
	var model: Node3D = Motion.new()
	model.name = StringName(id.to_pascal_case())
	model.set_meta("catalog_id", id)
	model.set_meta("dimensions", bounds.size * factor)
	model.set_meta("surface_meshes", surfaces)
	model.add_child(root)
	root.name = &"Geometry"
	root.scale = Vector3.ONE * factor
	var center: Vector3 = bounds.get_center()
	root.position = -Vector3(center.x, bounds.position.y, center.z) * factor
	for joint: Node3D in joints:
		joint.set_meta("rest_basis", joint.basis)
	model.joints = joints
	model.service_hinges = service_hinges
	model.set_running(restored)
	return model


func joint(at: Vector3, axis: Vector3, speed: float, swing: float = 0.0, phase: float = 0.0, parent: Node3D = null) -> Node3D:
	var child := Node3D.new()
	_parent(parent).add_child(child)
	child.position = at
	child.set_meta("axis", axis.normalized())
	child.set_meta("speed", speed)
	child.set_meta("swing", swing)
	child.set_meta("phase", phase)
	joints.append(child)
	return child


func assembly(at: Vector3, angles: Vector3 = Vector3.ZERO, parent: Node3D = null) -> Node3D:
	var child := Node3D.new()
	_parent(parent).add_child(child)
	child.position = at
	child.rotation_degrees = angles
	return child


func hinge_service_cover(parent: Node3D, first: int, at: Vector3, angle: Vector3) -> Node3D:
	var existing: Array[Node] = parent.get_children().slice(first)
	var hinge := assembly(at, Vector3.ZERO, parent)
	for child: Node3D in existing:
		var transform_in_hinge: Transform3D = hinge.transform.affine_inverse() * child.transform
		parent.remove_child(child)
		hinge.add_child(child)
		child.transform = transform_in_hinge
	var internals := assembly(Vector3.ZERO, Vector3.ZERO, parent)
	internals.hide()
	service_hinges.append({"hinge": hinge, "open_rotation": angle, "internals": internals})
	return internals


func box(at: Vector3, size: Vector3, color: Color, kind: String = "paint", bevel: float = 0.06, parent: Node3D = null) -> MeshInstance3D:
	var key: Array = ["box", size, bevel]
	if not _meshes.has(key):
		_meshes[key] = _rounded_box(size, bevel)
	return _mesh(at, _meshes[key], color, kind, parent)


func ball(at: Vector3, size: Vector3, color: Color, kind: String = "paint", parent: Node3D = null) -> MeshInstance3D:
	if not _meshes.has("sphere"):
		var mesh := SphereMesh.new()
		mesh.radial_segments = 18
		mesh.rings = 9
		mesh.radius = 0.5
		mesh.height = 1.0
		_meshes["sphere"] = mesh
	var part := _mesh(at, _meshes["sphere"], color, kind, parent)
	part.scale = size
	return part


func cylinder(at: Vector3, radius: float, height: float, color: Color, kind: String = "metal", parent: Node3D = null, top_factor: float = 1.0) -> MeshInstance3D:
	var key: Array = ["cyl", radius, height, top_factor]
	if not _meshes.has(key):
		var mesh := CylinderMesh.new()
		mesh.radial_segments = 22
		mesh.rings = 0
		mesh.top_radius = radius * top_factor
		mesh.bottom_radius = radius
		mesh.height = height
		_meshes[key] = mesh
	return _mesh(at, _meshes[key], color, kind, parent)


func disc(at: Vector3, radius: float, depth: float, color: Color, kind: String = "metal", parent: Node3D = null) -> MeshInstance3D:
	var part := cylinder(at, radius, depth, color, kind, parent)
	part.rotation_degrees.x = 90.0
	return part


func ring(at: Vector3, radius: float, thickness: float, color: Color, kind: String = "brass", parent: Node3D = null) -> MeshInstance3D:
	var key: Array = ["ring", radius, thickness]
	if not _meshes.has(key):
		var mesh := TorusMesh.new()
		mesh.rings = 24
		mesh.ring_segments = 8
		mesh.inner_radius = maxf(0.001, radius - thickness * 0.5)
		mesh.outer_radius = radius + thickness * 0.5
		_meshes[key] = mesh
	var part := _mesh(at, _meshes[key], color, kind, parent)
	part.rotation_degrees.x = 90.0
	return part


func tube(points: PackedVector3Array, radius: float, color: Color, kind: String = "metal", parent: Node3D = null) -> void:
	if points.size() < 2:
		return
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[PackedVector3Array] = []
	var normals: Array[PackedVector3Array] = []
	for index: int in points.size():
		var path_direction: Vector3 = (points[mini(index + 1, points.size() - 1)] - points[maxi(0, index - 1)]).normalized()
		var axis: Vector3 = path_direction.cross(Vector3.UP).normalized()
		if axis.length_squared() < 0.1:
			axis = path_direction.cross(Vector3.FORWARD).normalized()
		var tangent: Vector3 = path_direction.cross(axis).normalized()
		# Keep the frame consistent where a path passes through a vertical section.
		if index > 0 and axis.dot(normals[index - 1][0]) < 0.0:
			axis = -axis
			tangent = -tangent
		var vertices := PackedVector3Array()
		var directions := PackedVector3Array()
		for side: int in 8:
			var angle: float = TAU * float(side) / 8.0
			var normal: Vector3 = axis * cos(angle) + tangent * sin(angle)
			vertices.append(points[index] + normal * radius)
			directions.append(normal)
		rings.append(vertices)
		normals.append(directions)
	for index: int in rings.size() - 1:
		for side: int in 8:
			var following: int = (side + 1) % 8
			for corner: Vector2i in [Vector2i(index, side), Vector2i(index + 1, side), Vector2i(index, following),
				Vector2i(index, following), Vector2i(index + 1, side), Vector2i(index + 1, following)]:
				surface.set_normal(normals[corner.x][corner.y])
				surface.add_vertex(rings[corner.x][corner.y])
	surface.index()
	_mesh(Vector3.ZERO, surface.commit(), color, kind, parent)


func rod(start: Vector3, end: Vector3, radius: float, color: Color, kind: String = "metal", parent: Node3D = null) -> MeshInstance3D:
	var offset: Vector3 = end - start
	var part := cylinder((start + end) * 0.5, radius, offset.length(), color, kind, parent)
	part.quaternion = Quaternion(Vector3.UP, offset.normalized())
	return part


func front_text(at: Vector3, text: String, width: float, color: Color = INK, parent: Node3D = null) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font_size = 48
	label.outline_size = 0
	label.pixel_size = width / maxf(29.0 * float(text.length()), 1.0)
	label.modulate = color
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_parent(parent).add_child(label)
	label.position = at
	return label


func screw(at: Vector3, scale_factor: float = 1.0, parent: Node3D = null) -> void:
	disc(at, 0.032 * scale_factor, 0.014 * scale_factor, BRASS, "brass", parent)
	var slot := Vector3(0.0, 0.0, 0.008 * scale_factor)
	box(at + slot, Vector3(0.046, 0.009, 0.003) * scale_factor, CHARCOAL, "metal", 0.0, parent).rotation_degrees.z = 24.0


func feet(width: float, depth: float, y: float, color: Color = CHARCOAL) -> void:
	for x: float in [-width, width]:
		for z: float in [-depth, depth]:
			box(Vector3(x, y, z), Vector3(0.16, y * 2.0, 0.17), color, "rubber", 0.034)


func dial(at: Vector3, radius: float, markings: int = 12, ticking: bool = true, edging: Color = BRASS, parent: Node3D = null) -> void:
	var face := assembly(at, Vector3.ZERO, parent)
	disc(Vector3.ZERO, radius, 0.05, edging, "brass", face)
	disc(Vector3(0, 0, 0.028), radius * 0.87, 0.018, PAPER, "enamel", face)
	ring(Vector3(0, 0, 0.031), radius * 0.80, radius * 0.012, OAK, "metal", face)
	for index: int in markings:
		var angle: float = TAU * float(index) / float(markings)
		var direction := Vector3(sin(angle), cos(angle), 0.0)
		var tall: float = radius * (0.145 if index % 3 == 0 else 0.08)
		var tick := box(direction * radius * 0.72 + Vector3(0, 0, 0.04), Vector3(radius * 0.031, tall, 0.01), INK, "rubber", 0.0, face)
		tick.rotation.z = -angle
	var arm := assembly(Vector3(0.0, 0.0, 0.052), Vector3.ZERO, face)
	var minute := arm
	if ticking:
		minute = joint(Vector3.ZERO, Vector3.BACK, -0.18, 0.0, -0.45, arm)
	box(Vector3(0, radius * 0.24, 0), Vector3(radius * 0.042, radius * 0.52, 0.018), CHARCOAL, "metal", 0.005, minute)
	var hour := assembly(Vector3(0, 0, 0.012), Vector3(0, 0, 49), arm)
	box(Vector3(0, radius * 0.16, 0), Vector3(radius * 0.058, radius * 0.34, 0.018), RUST, "metal", 0.005, hour)
	disc(Vector3(0, 0, 0.072), radius * 0.081, 0.018, edging, "brass", face)


func gear(at: Vector3, radius: float, teeth: int, color: Color = BRASS, parent: Node3D = null) -> Node3D:
	var gear_root := assembly(at, Vector3.ZERO, parent)
	var key: Array = ["gear", radius, teeth]
	if not _meshes.has(key):
		_meshes[key] = _gear_mesh(radius, teeth)
	_mesh(Vector3.ZERO, _meshes[key], color, "brass", gear_root)
	disc(Vector3(0, 0, 0.04), radius * 0.30, 0.036, color.darkened(0.28), "metal", gear_root)
	disc(Vector3(0, 0, 0.066), radius * 0.14, 0.027, LIGHT_BRASS, "metal", gear_root)
	return gear_root


func arc_points(center: Vector3, radius: float, start: float, end: float, length: int = 18) -> PackedVector3Array:
	var vertices := PackedVector3Array()
	for index: int in length + 1:
		var angle: float = lerpf(start, end, float(index) / float(length))
		vertices.append(center + Vector3(cos(angle), sin(angle), 0.0) * radius)
	return vertices


func _mesh(position: Vector3, mesh: Mesh, shade: Color, finish_type: String, parent: Node3D) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = _material(shade, finish_type)
	_parent(parent).add_child(part)
	part.position = position
	surfaces.append(part)
	return part


func _parent(parent: Node3D) -> Node3D:
	return root if parent == null else parent


static func _material(color: Color, kind: String) -> Material:
	var key: Array = [color, kind]
	if _materials.has(key):
		return _materials[key]
	var finish_values: Vector4 = FINISHES.get(kind, FINISHES["paint"])
	var material := ShaderMaterial.new()
	material.shader = PATINA
	material.set_shader_parameter("pigment", color)
	material.set_shader_parameter("metallicness", finish_values.x)
	material.set_shader_parameter("smoothness", finish_values.y)
	material.set_shader_parameter("wood_grain", finish_values.z)
	material.set_shader_parameter("service_wear", finish_values.w)
	material.set_shader_parameter("glow", 1.45 if kind == "glow" else 0.0)
	_materials[key] = material
	return material


static func _bounds(branch: Node3D, transform: Transform3D) -> AABB:
	var result := AABB()
	var initialized := false
	if branch is MeshInstance3D:
		result = transform * (branch as MeshInstance3D).get_aabb()
		initialized = true
	for child: Node in branch.get_children():
		if child is Label3D or not child is Node3D:
			continue
		var child_3d := child as Node3D
		var bounds := _bounds(child_3d, transform * child_3d.transform)
		if bounds.size == Vector3.ZERO:
			continue
		result = result.merge(bounds) if initialized else bounds
		initialized = true
	return result


static func _rounded_box(size: Vector3, radius: float) -> Mesh:
	if radius <= 0.0:
		var plain := BoxMesh.new()
		plain.size = size
		return plain
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half: Vector3 = size * 0.5
	radius = minf(radius, minf(half.x, minf(half.y, half.z)) * 0.97)
	var core: Vector3 = half - Vector3.ONE * radius
	for normal: Vector3 in [Vector3.RIGHT, Vector3.UP, Vector3.BACK, Vector3.LEFT, Vector3.DOWN, Vector3.FORWARD]:
		var u: Vector3 = Vector3.BACK if absf(normal.x) > 0.5 else Vector3.RIGHT
		var v: Vector3 = normal.cross(u)
		var rows := _bevel_samples(v.abs().dot(half), radius)
		var columns := _bevel_samples(u.abs().dot(half), radius)
		var offset: Vector3 = normal * normal.abs().dot(half)
		for row: int in rows.size() - 1:
			for column: int in columns.size() - 1:
				for point: Vector2i in [Vector2i(column, row), Vector2i(column, row + 1), Vector2i(column + 1, row),
					Vector2i(column + 1, row), Vector2i(column, row + 1), Vector2i(column + 1, row + 1)]:
					var projected: Vector3 = offset + u * columns[point.x] + v * rows[point.y]
					var centered: Vector3 = projected.clamp(-core, core)
					var curved_normal: Vector3 = (projected - centered).normalized()
					surface.set_normal(curved_normal)
					surface.add_vertex(centered + curved_normal * radius)
	surface.index()
	return surface.commit()


static func _bevel_samples(half: float, radius: float) -> PackedFloat32Array:
	return PackedFloat32Array([-half, -half + radius * 0.44, -half + radius, half - radius, half - radius * 0.44, half])


static func _gear_mesh(radius: float, teeth: int) -> Mesh:
	var outline := PackedVector2Array()
	for tooth: int in teeth:
		for prong: int in 4:
			var angle: float = TAU * (float(tooth) + float(prong) * 0.25) / float(teeth)
			var reach: float = radius if prong == 1 or prong == 2 else radius * 0.80
			outline.append(Vector2(cos(angle), sin(angle)) * reach)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index: int in outline.size():
		var a: Vector2 = outline[index]
		var b: Vector2 = outline[(index + 1) % outline.size()]
		var af := Vector3(a.x, a.y, 0.026)
		var ab := Vector3(a.x, a.y, -0.026)
		var bf := Vector3(b.x, b.y, 0.026)
		var bb := Vector3(b.x, b.y, -0.026)
		for point: Vector3 in [Vector3(0, 0, 0.026), bf, af]:
			surface.set_normal(Vector3.BACK)
			surface.add_vertex(point)
		for point: Vector3 in [Vector3(0, 0, -0.026), ab, bb]:
			surface.set_normal(Vector3.FORWARD)
			surface.add_vertex(point)
		var normal := Vector3(b.y - a.y, a.x - b.x, 0).normalized()
		for point: Vector3 in [af, bf, ab, bf, bb, ab]:
			surface.set_normal(normal)
			surface.add_vertex(point)
	surface.index()
	return surface.commit()
