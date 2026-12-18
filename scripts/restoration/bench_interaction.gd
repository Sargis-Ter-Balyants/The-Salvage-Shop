class_name BenchInteraction
extends Control

signal action(index: int, amount: float)
signal tool_sound(cue: String)
signal feedback(text: String)
signal zoomed(factor: float)

const TITLES := {
	"cleaning": "Lift the dust",
	"rust": "Strip the rust",
	"disassembly": "Open the case",
	"replacement": "Fit the new parts",
	"repair": "Time the gears",
	"polishing": "Bring back the finish",
	"testing": "Test the mechanism",
}
const TOOLS := {
	"cleaning": "Soft brush",
	"rust": "Wire brush",
	"disassembly": "Screwdriver",
	"replacement": "Replacement parts",
	"repair": "Gear key",
	"polishing": "Polishing cloth",
	"testing": "Test controls",
}
const INSTRUCTIONS := {
	"cleaning": "Sweep the brush across each marked patch until the dust clears.",
	"rust": "Scrub back and forth across each rusted patch to expose the metal.",
	"disassembly": "Turn each marked screw clockwise. The case opens as the fasteners loosen.",
	"replacement": "Drag each spare from the parts tray to the matching socket.",
	"repair": "Turn each gear until its bright tooth meets the brass mark.",
	"polishing": "Buff each worn patch in short strokes until the finish returns.",
	"testing": "Wind each marked control clockwise, or press the lit switch on electrical pieces.",
}

const GOLD := Color("#f3c480")
const CREAM := Color("#fff3c9")
const GREEN := Color("#b7d9a1")
const DARK := Color("#2d2119")
const STROKES := {"cleaning": 34.0, "rust": 48.0, "polishing": 43.0}
const CUES := {"cleaning": "brush", "rust": "brush", "disassembly": "screw", "replacement": "metal", "repair": "gear", "polishing": "polish", "testing": "gear"}
const PARTS := ["disc", "square", "hex"]

var mechanic: String
var camera: Camera3D
var model: Node3D
var assistance: bool
var reduced_motion: bool
var reduced_effects: bool
var electrical: bool
var equipped: bool = true
var zoom: float = 1.0
var _landmarks: Array[Vector3] = []
var _strength: PackedFloat32Array = []
var _angles: PackedFloat32Array = []
var _visions: PackedVector2Array = []
var _done: Dictionary = {}
var _dust: Array[Dictionary] = []
var _down: bool
var _orbiting: bool
var _nearest: int = -1
var _part: int = -1
var _pointer: Vector2
var _motion: Vector2
var _drag_distance: float
var _tray: Rect2
var _focus_index: int = -1
var _surface_anchors: Array[Vector3] = []
var _mesh_indices: Array[int] = []
var _tray_style: StyleBoxFlat
var _world_progress: Dictionary = {}

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	mouse_default_cursor_shape = CURSOR_CROSS
	focus_mode = FOCUS_ALL
	_tray_style = ShopStyle.new().style(Color("#3b2a22"), GOLD.darkened(0.4), 10)
	set_process(true)

func configure(view_camera: Camera3D, object: Node3D, step: String, count: int, completed: Dictionary, electric: bool) -> void:
	var object_changed: bool = model != object
	if object_changed or mechanic != step:
		_surface_anchors = _physical_surface(object)
	camera = view_camera
	model = object
	electrical = electric
	if object_changed or mechanic != step or _landmarks.size() != count:
		clear_surface_mask()
		_strength.resize(0)
		_strength.resize(count)
		_angles.resize(0)
		_angles.resize(count)
		_landmarks.clear()
		_down = false
		_part = -1
		_focus_index = -1
		_nearest = -1
		_world_progress.clear()
		for index: int in range(count):
			_landmarks.append(_anchor(index, count))
			_angles[index] = -1.8 if index % 2 == 0 else 1.65
		_prepare_mask()
	mechanic = step
	_done.clear()
	for key: String in completed:
		var index := key.to_int()
		if index < 0 or index >= _strength.size():
			continue
		var amount: float = clampf(float(completed[key]), 0.0, 1.0)
		if amount >= 1.0:
			_done[key] = true
		if STROKES.has(mechanic):
			_strength[index] = amount
	_set_surface_mask(completed)
	_project()
	queue_redraw()

func _process(delta: float) -> void:
	for index: int in range(_dust.size() - 1, -1, -1):
		var mote: Dictionary = _dust[index]
		mote.life = float(mote.life) - delta * 1.9
		mote.point = (mote.point as Vector2) + (mote.velocity as Vector2) * delta
		if float(mote.life) <= 0.0:
			_dust.remove_at(index)
	_project()
	queue_redraw()

func _anchor(index: int, count: int) -> Vector3:
	if _surface_anchors.is_empty():
		return Vector3(0, 0.7, 0.2)
	# Pick adjacent points only after every other region has a target.
	var slot := mini(index, _surface_anchors.size() - 1)
	return _surface_anchors[slot]

func _physical_surface(object: Node3D) -> Array[Vector3]:
	var center := Vector3.ZERO
	var surfaces: Array[AABB] = []
	if not is_instance_valid(object):
		return [Vector3(0, 0.7, 0.2)]
	for child: Node in object.find_children("*", "MeshInstance3D", true, false):
		var mesh := child as MeshInstance3D
		if mesh.mesh == null or not mesh.is_visible_in_tree() or mesh.get_meta("patina_only", false):
			continue
		var bounds := (object.global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
		if bounds.size.length() > 0.07:
			surfaces.append(bounds)
	var total := AABB(Vector3.ZERO, Vector3.ONE * 0.01)
	for bounds: AABB in surfaces:
		total = total.merge(bounds)
	center = total.get_center()
	var anchors: Array[Vector3] = []
	var samples := PackedVector2Array([
		Vector2(0.30, 0.80), Vector2(0.71, 0.78), Vector2(0.47, 0.59), Vector2(0.21, 0.44),
		Vector2(0.82, 0.50), Vector2(0.42, 0.31), Vector2(0.73, 0.23), Vector2(0.54, 0.13),
	])
	for row: int in range(6):
		for column: int in range(6):
			samples.append(Vector2((column + 0.45) / 6.0, (row + 0.55) / 6.0))
	for sample: Vector2 in samples:
		var x := total.position.x + total.size.x * sample.x
		var y := total.position.y + total.size.y * sample.y
		var hit := Vector3(x, y, total.position.z)
		var hit_cost := INF
		for bounds: AABB in surfaces:
			var near_point := Vector3(clampf(x, bounds.position.x, bounds.end.x), clampf(y, bounds.position.y, bounds.end.y), bounds.end.z)
			var cost := Vector2(near_point.x - x, near_point.y - y).length() - near_point.z * 0.07
			if cost < hit_cost:
				hit = near_point
				hit_cost = cost
		hit.z += 0.045
		if not hit.is_equal_approx(center) and anchors.all(func(other: Vector3) -> bool: return Vector2(other.x - hit.x, other.y - hit.y).length() > 0.065):
			anchors.append(hit)
	return anchors

func _prepare_mask() -> void:
	_mesh_indices.clear()
	if not is_instance_valid(model):
		return
	for mesh: MeshInstance3D in model.get_meta("surface_meshes", []):
		var bound: AABB = mesh.get_aabb()
		var location: Vector3 = model.to_local(mesh.to_global(bound.get_center()))
		var nearest := -1
		var distance := INF
		for index: int in range(_landmarks.size()):
			var candidate: float = location.distance_to(_landmarks[index])
			if candidate < distance:
				distance = candidate
				nearest = index
		_mesh_indices.append(nearest)

func _set_surface_mask(completed: Dictionary) -> void:
	if not is_instance_valid(model) or completed == _world_progress:
		return
	var surface_work: bool = STROKES.has(mechanic)
	var meshes: Array = model.get_meta("surface_meshes", [])
	for mesh_index: int in range(_mesh_indices.size()):
		var chosen := _mesh_indices[mesh_index]
		var mesh := meshes[mesh_index] as MeshInstance3D
		if chosen < 0 or not surface_work:
			mesh.set_instance_shader_parameter(&"patch_strength", 0.0)
		else:
			var point := model.to_global(_landmarks[chosen])
			var amount: float = float(completed.get(str(chosen), 0.0))
			mesh.set_instance_shader_parameter(&"restored_patch", Vector4(point.x, point.y, point.z, 0.20))
			mesh.set_instance_shader_parameter(&"patch_strength", amount)
	_world_progress = completed.duplicate()

func clear_surface_mask() -> void:
	if is_instance_valid(model):
		for mesh: MeshInstance3D in model.get_meta("surface_meshes", []):
			mesh.set_instance_shader_parameter(&"patch_strength", 0.0)
	_world_progress.clear()

func _project() -> void:
	_visions.clear()
	if not is_instance_valid(model) or not is_instance_valid(camera):
		return
	var to_local := get_global_transform_with_canvas().affine_inverse()
	for point: Vector3 in _landmarks:
		_visions.append(to_local * camera.unproject_position(model.to_global(point)))
	_tray = Rect2(Vector2(size.x * 0.5 - 103, size.y - 74), Vector2(206, 58))

func _gui_input(event: InputEvent) -> void:
	if not is_instance_valid(model):
		return
	if event is InputEventMouseButton:
		_pointer = event.position
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and event.pressed:
			set_zoom(zoom + (0.1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -0.1))
			accept_event()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_orbiting = event.pressed
			accept_event()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				grab_focus()
				_press(_pointer)
			else:
				_release(_pointer)
			accept_event()
	elif event is InputEventMouseMotion:
		_pointer = event.position
		_motion = event.relative
		if _orbiting:
			rotate_preview(event.relative.x * 0.008)
			accept_event()
		elif _down:
			_drag(_pointer, event.relative)
			accept_event()
	elif event is InputEventKey and event.pressed and not event.echo and assistance:
		if event.keycode in [KEY_LEFT, KEY_RIGHT]:
			_focus_index = posmod(_focus_index + (1 if event.keycode == KEY_RIGHT else -1), maxi(1, _landmarks.size()))
			accept_event()
		elif event.keycode in [KEY_SPACE, KEY_ENTER] and _focus_index >= 0:
			_finish(_focus_index)
			accept_event()

func set_zoom(factor: float) -> void:
	zoom = clampf(factor, 0.85, 1.35)
	zoomed.emit(zoom)

func rotate_preview(radians: float) -> void:
	if is_instance_valid(model):
		model.rotate_y(radians)
		var active_marks := _world_progress.duplicate()
		_world_progress.clear()
		_set_surface_mask(active_marks)

func _press(point: Vector2) -> void:
	_down = true
	_drag_distance = 0.0
	_nearest = _pick(point, 36.0 if assistance else 27.0)
	_focus_index = _nearest
	if mechanic.is_empty():
		_orbiting = true
		return
	if not equipped:
		_orbiting = true
		return
	if mechanic == "replacement":
		_part = _part_at(point)
		return
	if _nearest >= 0 and mechanic == "testing" and electrical:
		_finish(_nearest)
	elif _nearest >= 0 and STROKES.has(mechanic) and assistance:
		_stroke(_nearest, 19.0)

func _drag(point: Vector2, relative: Vector2) -> void:
	_drag_distance += relative.length()
	if not equipped:
		return
	if mechanic.is_empty():
		rotate_preview(relative.x * 0.008)
	elif STROKES.has(mechanic):
		# Subdivide fast swipes so thin marks stay reachable.
		var segments := clampi(ceili(relative.length() / 12.0), 1, 8)
		var started_step := mechanic
		for segment: int in range(segments):
			var sample := point - relative * (float(segment) / float(segments))
			var hit := _pick(sample, 34.0 if assistance else 25.0)
			if hit >= 0:
				_stroke(hit, minf(relative.length() / float(segments), 20.0))
				if mechanic != started_step:
					break
	elif mechanic in ["disassembly", "repair", "testing"] and _nearest >= 0 and _nearest < _visions.size():
		var origin := _visions[_nearest]
		var previous := point - relative - origin
		var current := point - origin
		if current.length() > 69.0 and not assistance:
			return
		var angle := previous.angle_to(current) if previous.length() > 6.0 and current.length() > 6.0 else 0.0
		if assistance:
			angle = signf(angle if not is_zero_approx(angle) else -_angles[_nearest]) * maxf(absf(angle), relative.length() * 0.028)
		if mechanic == "repair":
			_angles[_nearest] = wrapf(_angles[_nearest] + angle, -PI, PI)
			if absf(_angles[_nearest]) < (0.52 if assistance else 0.28) and _drag_distance > 10:
				_finish(_nearest)
		else:
			_strength[_nearest] += maxf(0.0, angle)
			if _strength[_nearest] >= (0.62 if assistance else (1.55 if mechanic == "disassembly" else 2.2)):
				_finish(_nearest)

func _release(point: Vector2) -> void:
	_orbiting = false
	if _down and equipped and mechanic == "replacement" and _part >= 0:
		var hit := _pick(point, 44.0 if assistance else 32.0)
		if hit >= 0:
			if hit % PARTS.size() == _part:
				_finish(hit)
			else:
				feedback.emit(tr("That piece fits a different socket. Match the shapes."))
	if _down and equipped and assistance and _nearest >= 0 and _drag_distance < 6.0:
		if mechanic in ["disassembly", "repair", "testing"]:
			_finish(_nearest)
		elif STROKES.has(mechanic):
			_stroke(_nearest, 18.0)
	_part = -1
	_down = false
	_nearest = -1

func _stroke(index: int, distance: float) -> void:
	if index < 0 or index >= _strength.size() or _done.has(str(index)) or not STROKES.has(mechanic):
		return
	var amount: float = distance / (float(STROKES[mechanic]) * (0.72 if assistance else 1.0))
	if amount <= 0.0:
		return
	_strength[index] = minf(1.0, _strength[index] + amount)
	tool_sound.emit(CUES[mechanic])
	if _strength[index] >= 0.999 and index < _visions.size():
		_done[str(index)] = true
		_burst(_visions[index])
	action.emit(index, amount)

func _finish(index: int) -> void:
	if index < 0 or index >= _landmarks.size() or _done.has(str(index)) or mechanic.is_empty():
		return
	_done[str(index)] = true
	if index < _visions.size():
		_burst(_visions[index])
	tool_sound.emit(CUES.get(mechanic, "metal"))
	action.emit(index, 1.0)

func assisted_action(index: int) -> void:
	if assistance:
		_finish(index)

func _pick(point: Vector2, max_radius: float) -> int:
	var chosen := -1
	var distance := max_radius
	for index: int in range(_visions.size()):
		if _done.has(str(index)):
			continue
		var candidate := point.distance_to(_visions[index])
		if candidate < distance:
			chosen = index
			distance = candidate
	return chosen

func _part_at(point: Vector2) -> int:
	if not _tray.has_point(point):
		return -1
	return clampi(floori((point.x - _tray.position.x) / (_tray.size.x / 3.0)), 0, 2)

func _draw() -> void:
	if mechanic.is_empty():
		return
	for index: int in range(_visions.size()):
		if _done.has(str(index)):
			continue
		var point := _visions[index]
		var radius := 18.0 if STROKES.has(mechanic) else 22.0
		var color := GREEN if _focus_index == index else GOLD
		draw_circle(point, radius, Color(DARK, 0.56))
		draw_arc(point, radius, 0, TAU, 40, Color(color, 0.86), 1.35, true)
		if STROKES.has(mechanic):
			for offset: Vector2 in [Vector2(-5, -3), Vector2(4, -7), Vector2(6, 3), Vector2(-3, 5)]:
				draw_circle(point + offset, 1.5, color)
			var fraction: float = _strength[index]
			if fraction > 0.0:
				draw_arc(point, radius + 3.0, -PI / 2, -PI / 2 + TAU * fraction, 28, GREEN, 2.4, true)
		elif mechanic == "replacement":
			_draw_part(index % 3, point, color)
		elif mechanic == "testing" and electrical:
			draw_circle(point, 7.0, GREEN)
			draw_arc(point, 12.0, 0, TAU, 24, GOLD, 1.6, true)
		else:
			_draw_gear(index, point, color)
	if mechanic == "replacement":
		draw_style_box(_tray_style, _tray)
		for index: int in range(3):
			var point := _tray.position + Vector2((0.5 + index) * _tray.size.x / 3.0, 29.0)
			draw_circle(point, 17, Color("#654b38"))
			_draw_part(index, point, CREAM)
		if _part >= 0:
			draw_circle(_pointer, 19, DARK)
			_draw_part(_part, _pointer, GREEN)
	for mote: Dictionary in _dust:
		draw_circle(mote.point, float(mote.life) * 2.8, Color(GOLD.lerp(CREAM, float(mote.life)), float(mote.life)))

func _draw_gear(index: int, point: Vector2, color: Color) -> void:
	var turn := _angles[index] if mechanic == "repair" else _strength[index] - 1.0
	draw_arc(point, 9.7, 0, TAU, 26, color, 2.0, true)
	for tooth: int in range(8):
		var direction := Vector2.RIGHT.rotated(turn + tooth * TAU / 8.0)
		draw_line(point + direction * 8, point + direction * 13, GREEN if tooth == 0 else color, 2.4, true)
	if mechanic == "repair":
		draw_line(point + Vector2(15, 0), point + Vector2(21, 0), CREAM, 2, true)
	else:
		draw_arc(point, 17.0, -PI / 2, PI * 0.76, 23, color, 1.4, true)
		draw_line(point + Vector2(-12, 12), point + Vector2(-16, 11), color, 1.5, true)
		draw_line(point + Vector2(-12, 12), point + Vector2(-13, 16), color, 1.5, true)

func _draw_part(index: int, point: Vector2, color: Color) -> void:
	match index:
		0:
			draw_arc(point, 7.5, 0, TAU, 24, color, 2.4, true)
			draw_circle(point, 2.5, color)
		1:
			draw_rect(Rect2(point - Vector2(6, 6), Vector2(12, 12)), color, false, 2.2)
		_:
			var vertices := PackedVector2Array()
			for side: int in range(7):
				vertices.append(point + Vector2.from_angle(side * TAU / 6.0) * 9.0)
			draw_polyline(vertices, color, 2.2, true)

func _burst(point: Vector2) -> void:
	if reduced_motion or reduced_effects:
		return
	for index: int in range(7):
		var vector := Vector2.from_angle(index * TAU / 7.0) * float(24 + index * 7)
		_dust.append({"point": point, "velocity": vector, "life": 1.0})
