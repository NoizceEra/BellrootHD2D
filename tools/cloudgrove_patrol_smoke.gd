extends SceneTree
const Town := preload("res://scripts/town.gd")
const CloudRealm := preload("res://scripts/cloudgrove.gd")
const Items := preload("res://scripts/items.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var town := Town.new()
	for id in ["luma", "bellin", "finch", "aster", "mira"]:
		if not Town.WALKS.has(id):
			push_error("PATROL_FAIL: missing route " + id)
			quit(1)
			return
		var data: Dictionary = Town.WALKS[id]
		var points: Array = [Items.NPCS[id].at]
		points.append_array(data.points)
		if data.rests.size() < points.size():
			push_error("PATROL_FAIL: missing rest schedule " + id)
			quit(1)
			return
		for p in points:
			if not CloudRealm.walkable(p.x, p.z):
				push_error("PATROL_FAIL: off-island waypoint " + id + " " + str(p))
				quit(1)
				return
		var actor := Sprite3D.new()
		root.add_child(actor)
		actor.position = points[0]
		town.walks[id] = {"points": points, "next": 1, "rest": 0.0, "dir": 0}
		var before: Vector3 = actor.position
		var moved: Vector3 = town._walk_step(id, actor, 0.4, false)
		if moved.length() <= 0.01 or actor.position == before:
			push_error("PATROL_FAIL: resident did not move " + id)
			quit(1)
			return
		before = actor.position
		var blocked: Vector3 = town._walk_step(id, actor, 0.4, true)
		if blocked != Vector3.ZERO or actor.position != before:
			push_error("PATROL_FAIL: resident did not pause for conversation " + id)
			quit(1)
			return
		print("PATROL_PASS: walkable, animated route with conversation pause " + id)
	print("PATROL_PASS: all five Cloudgrove residents have active routines")
	quit(0)
