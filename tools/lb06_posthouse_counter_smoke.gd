extends SceneTree
const MAIN = preload("res://main.tscn")
const ROOMS = preload("res://scripts/interiors.gd")
const LITE = preload("res://scripts/lite.gd")
const ID := "lebellia_posthouse"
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
	g.save_path = scratch.path_join("posthouse-counter.json")
	g.new_game("bow")
	g.started = true
	if w.arrival.locked():
		w.arrival.finish()
	w.arrival.story_available = false
	g.hud.close_menus()
	# Use the actual streamed room and player camera, with controlled approach positions.
	g.dungeon._move(ROOMS.entry_spot(ID))
	await physics_frame
	await physics_frame
	var room: Node3D = w.room_stream.live.get(ID)
	check(room != null, "posthouse streamed at its entry")
	if room == null:
		quit(3)
		return
	var tray := room.find_child("PosthouseCounterLetterTray", true, false) as Node3D
	check(tray != null and room.find_children("PosthouseCounterLetterTray", "Node3D", true, false).size() == 1, "exactly one fitted tray in the room")
	if tray == null:
		quit(4)
		return
	var centre := ROOMS.centre(ID)
	check(tray.global_position.distance_to(centre + Vector3(3.7, 0.85, -1.585)) < 0.005, "tray rests on the service counter")
	check(tray.scale.is_equal_approx(Vector3(1.0, 1.0, 0.55)) and tray.find_children("*", "MeshInstance3D", true, false).size() == 13, "fitted art and scale preserved")
	check(tray.find_children("*", "CollisionObject3D", true, false).is_empty(), "no new colliders")
	check(room.find_child("CapitalRoomHost", true, false) != null and room.find_child("CapitalRoomRecord", true, false) != null, "host and register still present")
	g.dungeon._move(centre + Vector3(1.75, 0.0, 0.2))
	await physics_frame
	await physics_frame
	var cam := w.get_viewport().get_camera_3d()
	check(cam != null and cam.is_position_in_frustum(tray.global_position + Vector3.UP * 0.1), "tray in the player camera from a counter approach")
	var aisle := PhysicsPointQueryParameters3D.new()
	aisle.position = centre + Vector3(0.0, 0.5, -1.585)
	aisle.collision_mask = 1
	check(not w.get_world_3d().direct_space_state.intersect_point(aisle).any(func(hit): return hit.collider is StaticBody3D), "central aisle remains clear")
	print("LB06_POSTHOUSE ", "lite" if LITE.on() else "standard", " ", checks, " checks, ", failures, " failures")
	w.queue_free()
	await process_frame
	quit(0 if checks == 8 and failures == 0 else 1)
