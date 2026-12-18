class_name SalvageSaveManager
extends RefCounted

const VERSION := 2
const DEFAULT_PATH := "user://salvage-shop.json"

var path: String
var message: String = ""
var recovered: bool = false


func _init(save_path: String = DEFAULT_PATH) -> void:
	path = save_path


func read(validator: Callable) -> Dictionary:
	message = ""
	recovered = false
	var data := _read_valid(path, validator)
	if not data.is_empty():
		return data
	for fallback: String in [path + ".tmp", path + ".bak"]:
		data = _read_valid(fallback, validator)
		if not data.is_empty():
			recovered = true
			message = "Recovered a usable workshop save."
			return data
	if FileAccess.file_exists(path) or FileAccess.file_exists(path + ".tmp") or FileAccess.file_exists(path + ".bak"):
		message = "The workshop save could not be read. Damaged files will be preserved."
	return {}


func read_backup(validator: Callable) -> Dictionary:
	return _read_valid(path + ".bak", validator)


func write(state: Dictionary, validator: Callable) -> bool:
	var temporary := path + ".tmp"
	var backup := path + ".bak"
	var previous := _read_valid(path, validator)
	if previous.is_empty() and not _preserve_if_invalid(path, validator):
		return false
	if not _preserve_if_invalid(temporary, validator):
		return false
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		message = "Could not open a temporary workshop save."
		return false
	file.store_string(JSON.stringify({"version": VERSION, "state": state}))
	file.flush()
	file = null
	if _read_valid(temporary, validator).is_empty():
		message = "The temporary workshop save did not pass validation."
		return false
	if not previous.is_empty():
		if not _preserve_if_invalid(backup, validator):
			return false
		var pending_backup := backup + ".tmp"
		if DirAccess.copy_absolute(path, pending_backup) != OK or DirAccess.rename_absolute(pending_backup, backup) != OK:
			message = "Could not replace the workshop backup."
			return false
	if DirAccess.rename_absolute(temporary, path) != OK:
		message = "Could not replace the workshop save."
		return false
	message = ""
	return true


func _preserve_if_invalid(file_path: String, validator: Callable) -> bool:
	if not FileAccess.file_exists(file_path) or not _read_valid(file_path, validator).is_empty():
		return true
	var preserved := "%s.recovery-%d-%d" % [file_path, int(Time.get_unix_time_from_system()), Time.get_ticks_usec()]
	if DirAccess.copy_absolute(file_path, preserved) != OK:
		message = "An unreadable save could not be preserved. The existing file was kept."
		return false
	return true


func _read_valid(file_path: String, validator: Callable) -> Dictionary:
	if not FileAccess.file_exists(file_path):
		return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(file_path)) != OK:
		return {}
	var envelope: Variant = parser.data
	if not envelope is Dictionary or not envelope.get("state") is Dictionary:
		return {}
	var version: int = int(envelope.get("version", 0))
	if version < 1 or version > VERSION:
		return {}
	var state: Dictionary = envelope.state
	if version == 1:
		state = _migrate_v1(state)
	if not validator.call(state):
		return {}
	return state


static func _migrate_v1(state: Dictionary) -> Dictionary:
	if not state.has("parts") and state.has("mechanical_parts"):
		state.parts = state.mechanical_parts
	if not state.has("components") and state.has("electronic_components"):
		state.components = state.electronic_components
	if not state.has("last_seen"):
		state.last_seen = state.get("logical_time", 0)
	if state.get("items") is Array:
		for entry: Variant in state.items:
			if entry is Dictionary:
				entry["customer_order"] = entry.get("customer_order", "")
				entry["material_paid"] = entry.get("material_paid", int(entry.get("step", 0)) > 0)
	return state
