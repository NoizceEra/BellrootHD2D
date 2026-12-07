extends SceneTree
## godot --path . --script tools/chimecross_arrival_smoke.gd -- --chimecross-arrival
## Opt in to native previews with --arrival-capture, or movie capture with --arrival-movie.
## Set BELLROOT_QA_SAVE_ROOT to an existing scratch directory.
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, why: String) -> void:
	if not ok:
		push_error("CHIMECROSS_ARRIVAL_FAIL: " + why)
		failures += 1

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(dir):
		quit(1)
		return
	var short_view := "--arrival-touch" in args
	root.size = Vector2i(926, 428) if short_view else Vector2i(1280, 720)
	var w: Node = load("res://main.tscn").instantiate()
	root.add_child(w)
	var g: Node = w.game
	var a: Node = w.arrival
	g.save_path = dir.path_join("chimecross_arrival_smoke.json")
	if "--arrival-movie" in args:
		g.new_game("bellstaff")
		await create_timer(7.2).timeout
		quit()
		return
	g.new_game("bellstaff")
	a._process(0.02)
	_check(a.locked() and g.input_locked() and not g.hud.visible, "story blocks gameplay and hides HUD")
	var from: Vector3 = g.player.global_position
	if "--arrival-capture" in args:
		a._process(0.75)
		await _capture(dir, "Chimecross_" + ("Touch" if short_view else "Title"))
		for i in 3:
			a.elapsed = a.TITLE_BEAT + a.SHOT_BEAT * (i + 0.55)
			a._process(0.01)
			await _capture(dir, "Chimecross_Shot_%d%s" % [i + 1, "_Touch" if short_view else ""])
	a.elapsed = a.TITLE_BEAT + 0.4
	a._process(0.01)
	_check(root.get_camera_3d() == a.scenic and a.caption.text == "The Village Bell", "uses the town camera and named landmark")
	var esc := InputEventKey.new()
	esc.physical_keycode = KEY_ESCAPE
	esc.pressed = true
	a._input(esc)
	_check(not a.locked() and g.hud.visible and root.get_camera_3d() == w.camera, "skip restores camera, input and HUD")
	_check(g.player.global_position.is_equal_approx(from), "intro does not move the player")
	_check(g.flags.get("chimecross_intro_seen", false), "skip records viewed")
	g.save_game()
	_check(g.load_game() and g.flags.get("chimecross_intro_seen", false), "seen survives save")
	a._process(0.01)
	_check(a.mode == "", "loading into town does not interrupt")
	g.player.global_position = Vector3(16, 0, 1)
	a._process(1.0)
	g.player.global_position = from
	a._process(0.01)
	_check(a.mode == "", "brief edge crossing does not spam the title")
	g.player.global_position = Vector3(16, 0, 1)
	a._process(2.5)
	g.player.global_position = from
	a._process(0.01)
	_check(a.mode == "return" and not g.input_locked() and g.hud.visible, "reentry shows a nonblocking crest")
	a._process(2.2)
	_check(a.mode == "", "reentry crest clears itself")
	g.new_game("bellstaff")
	a._process(0.01)
	_check(a.locked(), "a fresh character sees the tour")
	a.skip.pressed.emit()
	_check(not a.locked() and g.flags.get("chimecross_intro_seen", false), "skip button works")
	g.new_game("bellstaff")
	a._process(0.01)
	a.elapsed = 9.0
	a._process(0.01)
	_check(not a.locked() and g.flags.get("chimecross_intro_seen", false) and root.get_camera_3d() == w.camera, "tour completes on its own")
	print("Chimecross arrival failures: ", failures)
	quit(1 if failures else 0)

func _capture(dir: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	_check(not img.is_empty() and img.save_png(dir.path_join(name + ".png")) == OK, "capture " + name)
