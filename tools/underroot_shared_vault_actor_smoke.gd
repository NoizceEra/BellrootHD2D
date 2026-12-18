extends SceneTree

const A = preload("res://scripts/underroot/shared_vault_actor.gd")
var failures := 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func state(stage: int, hp: int, phase_max: int) -> Dictionary:
	return {"stage": stage, "hp": hp, "max_hp": phase_max, "consented": true, "ready": true, "contribution": (1 << mini(stage + 1, 3)) - 1, "claimed": false, "expired": false}

func hazard(stage: int, cast: int, shape: String, phase_two := false) -> Dictionary:
	return {"cast": cast, "stage": stage, "shape": shape, "phase_two": phase_two, "origin": {"x": [1138,1150,1162][stage], "z": [405,405,396][stage]}, "axis": {"x": 1, "z": 0}, "remaining_ms": 900}

func _init() -> void:
	var view := A.new()
	root.add_child(view)
	var s0 := state(0, 32, 48)
	var h0 := hazard(0, 7, "disc")
	check(view.apply(s0, h0), "valid stage and cast accepted")
	check(view.get_node_or_null("VaultActor") != null and view.get_node_or_null("Hazard") != null, "actor and warning built")
	check(view.actor.position==Vector3(1138,0,405) and view.warning.position==Vector3(1138,0,405),"authored world position")
	var same_actor := view.get_node("VaultActor")
	var same_warning := view.get_node("Hazard")
	check(view.apply(s0, h0), "duplicate apply accepted")
	check(view.get_node("VaultActor") == same_actor and view.get_node("Hazard") == same_warning, "duplicate apply does not rebuild nodes")
	var malformed := hazard(1, 8, "line")
	malformed.axis = {"x": 0, "z": 0}
	check(not view.apply(state(1, 40, 60), malformed), "malformed line geometry rejected")
	check(view.get_node_or_null("Hazard") == null, "malformed geometry clears warning")
	var wrong_origin:=hazard(1, 8, "line")
	wrong_origin.origin={"x":12,"z":5}
	check(not view.apply(state(1,40,60),wrong_origin),"local-coordinate warning rejected")
	var phase_two := hazard(2, 9, "ring", true)
	check(view.apply(state(2, 40, 80), phase_two), "phase two custodian ring accepted")
	check((view.get_node("Hazard/Shape") as MeshInstance3D).mesh is TorusMesh, "phase two uses authored ring spec")
	var done := state(3, 0, 0)
	done.ready = false
	check(view.apply(done), "completed state accepted")
	check(view.get_child_count() == 0, "completion clears projection")
	check(view.apply(s0, h0), "projection can be rebuilt")
	var expired := s0.duplicate(true)
	expired.expired = true
	expired.ready = false
	check(view.apply(expired), "expired state accepted")
	check(view.get_child_count() == 0, "expiry clears projection")
	print("underroot_shared_vault_actor_smoke: %d failure(s)" % failures)
	quit(1 if failures else 0)
