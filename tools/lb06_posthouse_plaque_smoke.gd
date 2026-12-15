extends SceneTree
const MAIN = preload("res://main.tscn")
const ROOMS = preload("res://scripts/interiors.gd")
const LITE = preload("res://scripts/lite.gd")
const ID := "lebellia_posthouse"
const MOUNT := Vector3(1.65, 1.10, -4.454)
var checks := 0
var failures := 0
func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)

func run() -> void:
	var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2)
		return
	var w := MAIN.instantiate()
	root.add_child(w)
	await process_frame
	var g: Node = w.game
	g.save_path = scratch.path_join("posthouse-plaque.json")
	g.new_game("bow")
	g.started = true
	if w.arrival.locked():
		w.arrival.finish()
	w.arrival.story_available = false
	g.hud.close_menus()
	var c := ROOMS.centre(ID)
	g.dungeon._move(c + Vector3(0,0,0.4))
	await physics_frame
	await physics_frame
	var room: Node3D = w.room_stream.live.get(ID)
	check(room != null, "actual Posthouse scene streamed")
	if room == null:
		quit(3)
		return
	var plaque := room.find_child("PosthouseDispatchRoutePlaque", true, false) as Node3D
	check(plaque != null and room.find_children("PosthouseDispatchRoutePlaque", "Node3D", true, false).size() == 1, "one pinned plaque in the Posthouse")
	if plaque == null:
		quit(4)
		return
	check(plaque.global_position.distance_to(c + MOUNT) < .002 and plaque.global_basis.is_equal_approx(Basis.IDENTITY), "flush mount with enamel facing visitors")
	var query := PhysicsRayQueryParameters3D.create(c + Vector3(MOUNT.x, 1.42, -4.15), c + Vector3(MOUNT.x, 1.42, -4.80), 1)
	var wall: Dictionary = w.get_world_3d().direct_space_state.intersect_ray(query)
	var wall_point: Vector3 = wall.get("position", Vector3.ZERO)
	check(not wall.is_empty() and absf(wall_point.z - plaque.global_position.z + 0.046) < .008, "back edge sits on the real collision wall")
	check(plaque.find_children("*", "CollisionObject3D", true, false).is_empty() and plaque.find_children("*", "MeshInstance3D", true, false).size() == 17, "all authored meshes loaded with no new collisions")
	var reg := room.find_child("CapitalRoomRecord", true, false) as Label3D
	check(reg != null and room.find_child("PosthouseCounterLetterTray", true, false) != null and room.find_child("CapitalRoomHost", true, false) != null, "register, tray and Postkeeper preserved")
	var cam := w.get_viewport().get_camera_3d()
	var left := plaque.global_position + Vector3(-.58, .31, .051)
	var right := plaque.global_position + Vector3(.58, .31, .051)
	check(cam != null and cam.is_position_in_frustum(left) and cam.is_position_in_frustum(right), "whole width of plaque is visible from the aisle camera")
	var clear := false
	if cam != null and reg != null:
		var a := cam.unproject_position(left)
		var b := cam.unproject_position(right)
		var label := cam.unproject_position(reg.global_position)
		var margin := maxf(a.distance_to(b) * .34, 10.0)
		clear = label.x + margin < minf(a.x,b.x) or label.x - margin > maxf(a.x,b.x)
	check(clear, "projected plaque and register title have a buffer")
	var aisle := PhysicsPointQueryParameters3D.new()
	aisle.position = c + Vector3(0.0, 0.5, -1.585)
	aisle.collision_mask = 1
	check(not w.get_world_3d().direct_space_state.intersect_point(aisle).any(func(hit): return hit.collider is StaticBody3D), "no intrusion in the central aisle")
	print("LB06_PLAQUE ", "lite" if LITE.on() else "standard", " ", checks, " checks, ", failures, " failures")
	w.queue_free()
	await process_frame
	quit(0 if checks == 9 and failures == 0 else 1)
