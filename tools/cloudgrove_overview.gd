extends SceneTree
## Far-zoom looks at the whole of Cloudgrove: pulls the camera far back over each stretch (regions stream in around the party).
## --dir=<out> [--height=120] [--pitch=-58]
const CLOUD := Vector3(30, 0, -170)
const VIEWS := {"west": Vector3(-20, 0, -30), "middle": Vector3(60, 0, 0), "east": Vector3(150, 0, 20), "far_east": Vector3(240, 0, 24), "top_all": Vector3(100, 0, -10)}
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var dir := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	var height := 120.0
	var pitch := -58.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="): dir = a.substr(6)
		if a.begins_with("--height="): height = float(a.substr(9))
		if a.begins_with("--pitch="): pitch = float(a.substr(8))
	root.size = Vector2i(1600, 900)
	var w: Node = load("res://main.tscn").instantiate()
	root.add_child(w)
	var g: Node = w.game
	g.save_path = dir.path_join("overview.json")
	g.new_game("bellstaff")
	if w.arrival != null:
		w.arrival.elapsed = 999.0
		w.arrival._process(0.01)
	g.hud.visible = false
	await create_timer(1.0).timeout
	for k in VIEWS:
		var focus: Vector3 = CLOUD + VIEWS[k]
		w.set_process(true)
		g.player.global_position = focus
		g.player.velocity = Vector3.ZERO
		await create_timer(3.0).timeout
		w.set_process(false)
		var h := height * (2.2 if k == "top_all" else 1.0)
		var p := pitch if k != "top_all" else -82.0
		var cam: Camera3D = w.camera
		cam.fov = 55.0
		cam.attributes = null
		var back := Vector3(0, 0, h / tan(deg_to_rad(-p)))
		cam.global_position = focus + Vector3(0, h, 0) + back
		cam.rotation_degrees = Vector3(p, 0, 0)
		await process_frame
		await process_frame
		root.get_texture().get_image().save_png(dir.path_join("ov_%s.png" % k))
	print("OVERVIEW done")
	quit()
