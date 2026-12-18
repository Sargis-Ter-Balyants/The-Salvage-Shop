extends Node3D
## Motion belongs to the model, so workshop props and inspection share it.

var enabled: bool = false
var joints: Array[Node3D] = []
var service_hinges: Array[Dictionary] = []
var _service_tween: Tween
var _elapsed: float = 0.0


func _ready() -> void:
	set_process(enabled and not joints.is_empty())


func set_running(value: bool) -> void:
	enabled = value
	set_process(enabled and not joints.is_empty())


func set_service_open(opened: bool, immediate: bool) -> void:
	if _service_tween and _service_tween.is_running():
		_service_tween.kill()
	if not immediate and is_inside_tree() and not service_hinges.is_empty():
		_service_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	for mechanism: Dictionary in service_hinges:
		var hinge: Node3D = mechanism["hinge"]
		var interior: Node3D = mechanism["internals"]
		var angles: Vector3 = mechanism["open_rotation"] if opened else Vector3.ZERO
		if immediate or not is_inside_tree():
			hinge.rotation_degrees = angles
			interior.visible = opened
			continue
		if opened:
			interior.show()
		_service_tween.tween_property(hinge, "rotation_degrees", angles, 0.42)
		if not opened:
			_service_tween.tween_callback(interior.hide).set_delay(0.42)


func _process(delta: float) -> void:
	_elapsed += delta
	for joint: Node3D in joints:
		var origin: Basis = joint.get_meta("rest_basis")
		var axis: Vector3 = joint.get_meta("axis")
		var speed: float = joint.get_meta("speed")
		var swing: float = joint.get_meta("swing")
		var phase: float = joint.get_meta("phase")
		var angle: float = _elapsed * speed + phase
		if swing > 0.0:
			angle = sin(angle) * swing
		joint.basis = origin * Basis(axis, angle)
