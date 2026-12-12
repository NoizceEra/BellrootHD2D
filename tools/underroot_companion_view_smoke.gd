extends SceneTree

const CompanionView = preload("res://scripts/underroot/companion_view.gd")
const LIMIT := 2.0


func _initialize() -> void:
	var failures: Array[String] = []
	_check_model("chorling:gleamcoil", "Gleamcoil", failures)
	_check_model("chorling:wayroot", "Wayroot", failures)
	if CompanionView.build("chorling:unknown") != null:
		failures.append("invalid id created a model")
	if failures.is_empty():
		print("underroot_companion_view_smoke: PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _check_model(id: String, expected_name: String, failures: Array[String]) -> void:
	var model := CompanionView.build(id)
	if model == null:
		failures.append("%s returned null" % id)
		return
	if model.name != expected_name:
		failures.append("%s has unexpected name %s" % [id, model.name])
	if model.get_child_count() == 0 or model.get_child_count() > 30:
		failures.append("%s has no visual children" % id)
	_check_children(model, id, failures)
	model.free()


func _check_children(node: Node, id: String, failures: Array[String]) -> void:
	for child in node.get_children():
		if child is CollisionObject3D or child is CollisionShape3D:
			failures.append("%s contains collision node %s" % [id, child.name])
		if child is Node3D:
			var spatial := child as Node3D
			if not spatial.position.is_finite():
				failures.append("%s contains non-finite transform" % id)
			if abs(spatial.position.x) > LIMIT or abs(spatial.position.y) > LIMIT or abs(spatial.position.z) > LIMIT:
				failures.append("%s child %s exceeds position bound" % [id, child.name])
		if child is MeshInstance3D:
			var bounds := (child as MeshInstance3D).get_aabb()
			for corner_index in range(8):
				var corner := bounds.get_endpoint(corner_index)
				var local_corner := (child as Node3D).transform * corner
				if abs(local_corner.x) > LIMIT or abs(local_corner.y) > LIMIT or abs(local_corner.z) > LIMIT:
					failures.append("%s child %s exceeds mesh bound" % [id, child.name])
					break
		_check_children(child, id, failures)
