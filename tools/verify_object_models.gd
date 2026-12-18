extends SceneTree
## Validate model coverage, orientation metadata, and reversible shader state.

const Models = preload("res://scripts/objects/object_models.gd")
const Catalog = preload("res://scripts/core/salvage_catalog.gd")


func _initialize() -> void:
	call_deferred("_verify")


func _verify() -> void:
	var catalog := Catalog.new()
	var failed: bool = Models.CATALOG_IDS.size() != 60 or catalog.objects.size() != 60
	var seen: Dictionary = {}
	for id: String in Models.CATALOG_IDS:
		if seen.has(id) or not catalog.objects.has(id):
			push_error("Unexpected or duplicate drawable object ID %s" % id)
			failed = true
		seen[id] = true
		var model := Models.build(id)
		root.add_child(model)
		var dimensions: Vector3 = model.get_meta("dimensions", Vector3.ZERO)
		var surfaces: Array = model.get_meta("surface_meshes", [])

		var longest := maxf(dimensions.x, maxf(dimensions.y, dimensions.z))
		if dimensions.x <= 0.0 or dimensions.y <= 0.0 or dimensions.z <= 0.0 or surfaces.size() < 4 or not is_equal_approx(longest, 1.68):
			push_error("Invalid geometry for %s (%s, %d surfaces)" % [id, dimensions, surfaces.size()])
			failed = true
		Models.set_condition(model, 0.5)
		if not is_equal_approx(float(model.get_meta("restoration", -1.0)), 0.5):
			push_error("Condition texture update failed for %s" % id)
			failed = true
		Models.set_animation(model, true)
		var authored_cover: bool = id in ["tin_robot", "wooden_radio"]
		var hinges: Array = model.get("service_hinges")
		if authored_cover != (hinges.size() == 1):
			push_error("Unexpected number of authored service covers on %s" % id)
			failed = true
		if authored_cover and not hinges.is_empty():
			var mechanism: Dictionary = hinges.front()
			var hinge: Node3D = mechanism["hinge"]
			var contents: Node3D = mechanism["internals"]
			Models.set_service_open(model, true, true)
			if not contents.visible or hinge.rotation_degrees.is_zero_approx():
				push_error("Service cover failed to open on %s" % id)
				failed = true
			Models.set_service_open(model, false, true)
			if contents.visible or not hinge.rotation_degrees.is_zero_approx():
				push_error("Service cover failed to close on %s" % id)
				failed = true
		model.free()
	print("Verified %d collectible models." % Models.CATALOG_IDS.size())
	quit(1 if failed else 0)
