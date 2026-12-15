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

# Drive normal player physics. Only the initial exterior spawn is positioned.
func walk(g: Node, target: Vector3) -> bool:
	for frame in 160:
		var d: Vector3 = target - g.player.global_position
		if d.length() < 0.25:
			g.player.forced_input = Vector2.ZERO
			await physics_frame
			return true
		g.player.forced_input = Vector2(d.x, d.z).normalized()
		await physics_frame
		if ROOMS.at(g.player.global_position) != ID:
			break
	g.player.forced_input = Vector2.ZERO
	return false

func run() -> void:
	var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(scratch) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2)
		return
	var w := MAIN.instantiate()
	root.add_child(w)
	await process_frame
	var g: Node = w.game
	g.save_path = scratch.path_join("posthouse-walk.json")
	g.new_game("bow")
	g.started = true
	if w.arrival.locked():
		w.arrival.finish()
	w.arrival.story_available = false
	g.hud.close_menus()
	var door: Vector3 = ROOMS.LIST[ID].door
	g.dungeon._move(door + Vector3(0, 0, 0.7))
	await physics_frame
	await physics_frame
	check(ROOMS.action(g) == ["enter", ID], "public door action is available")
	g.interact()
	await physics_frame
	await physics_frame
	check(ROOMS.at(g.player.global_position) == ID and w.room_stream.live.has(ID), "real interaction entered and streamed room")
	var c := ROOMS.centre(ID)
	check(await walk(g, c + Vector3(0, 0, 0.4)), "ordinary movement clears the entry aisle")
	check(await walk(g, c + Vector3(2.0, 0, 0.15)), "ordinary movement reaches service counter approach")
	var room: Node3D = w.room_stream.live.get(ID)
	var tray := room.find_child("PosthouseCounterLetterTray", true, false) as Node3D if room != null else null
	var camera := w.get_viewport().get_camera_3d()
	if "--require-tray" in OS.get_cmdline_user_args():
		check(tray != null and camera != null and camera.is_position_in_frustum(tray.global_position + Vector3.UP * 0.1), "pinned Build tray is in the player camera")
	else:
		check(room != null and room.find_child("CapitalRoomRecord", true, false) != null, "baseline service point is present")
	var plaque := room.find_child("PosthouseDispatchRoutePlaque", true, false) as Node3D if room != null else null
	if "--require-tray" in OS.get_cmdline_user_args():
		check(plaque != null and camera != null and camera.is_position_in_frustum(plaque.global_position + Vector3.UP * 0.31), "pinned Build plaque is visible from the ordinary counter approach")
	else:
		check(plaque == null, "baseline remains free of the optional plaque")
	check(await walk(g, c + Vector3(0, 0, 1.6)), "ordinary movement returns past the counter")
	var host_path := await walk(g, ROOMS.capital_host_spot(ID) + Vector3(0.7, 0, 0))
	check(host_path and ROOMS.action(g) == ["capital_host", ID], "Postkeeper action remains reachable on foot")
	var before: Dictionary = g.hud.lines.back() if not g.hud.lines.is_empty() else {}
	g.interact()
	var after: Dictionary = g.hud.lines.back() if not g.hud.lines.is_empty() else {}
	check(after.get("text", "") == ROOMS.CAPITAL_HOST_LINES[ID] and after.get("age", -1.0) == 0.0 and not is_same(before, after), "Postkeeper posts the fresh exact line to the visible HUD")
	check(await walk(g, ROOMS.entry_spot(ID)), "ordinary movement reaches the inside exit")
	g.interact()
	await physics_frame
	await physics_frame
	check(ROOMS.at(g.player.global_position).is_empty() and g.player.global_position.distance_to(door) < 1.5, "real exit returns outside the same door")
	print("LB06_WALK ", "lite" if LITE.on() else "standard", " ", checks, " checks, ", failures, " failures")
	w.queue_free()
	await process_frame
	quit(0 if checks == 11 and failures == 0 else 1)
