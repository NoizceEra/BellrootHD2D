extends SceneTree
## Run in an isolated QA save root. Use --arrival-movie for a rendered preview.
const Grove := preload("res://scripts/cloudgrove.gd")
const Items := preload("res://scripts/items.gd")
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, why: String) -> void:
	if not ok:
		push_error("CLOUDGROVE_ARRIVAL_FAIL: " + why)
		failures += 1

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(dir):
		quit(1)
		return
	var touch := "--arrival-touch" in args
	root.size = Vector2i(926, 428) if touch else Vector2i(1280, 720)
	var w: Node = load("res://main.tscn").instantiate()
	root.add_child(w)
	var g: Node = w.game
	var a: Node = w.arrival
	g.save_path = dir.path_join("cloudgrove_arrival_smoke.json")
	g.new_game("bellstaff")
	g.flags.chests.append("cloudgrove_test_road_open") # story gates have their own smoke (story_chain_smoke)
	a._process(0.01)
	a.finish()
	g.player.level = Grove.LEVEL
	g.flags.coins = Grove.FEE + 20
	g.player.global_position = Items.NPCS.hopper.at
	a._process(2.5)
	_check(g.sky_ferry(true), "real Sky Ferry reaches the landing")
	a._process(0.02)
	_check(a.locked() and a.active_town == Grove.NAME and g.input_locked(), "first visit opens the tour")
	_check(a.crest.texture == a.SKY_CREST and not g.hud.visible, "Cloudgrove art and modal HUD")
	if "--arrival-movie" in args:
		await create_timer(7.2).timeout
		quit(1 if failures else 0)
		return
	if "--arrival-capture" in args and a.locked():
		a._process(0.73)
		await _capture(dir, "Cloudgrove_Intro")
		for i in a.SKY_SHOTS.size():
			a.elapsed = a.TITLE_BEAT + a.SHOT_BEAT * (i + 0.55)
			a._process(0.01)
			await _capture(dir, "Cloudgrove_Shot_%d" % [i + 1])
	# Ferry save was written before the tour; reloading it must still allow the first visit.
	# Directly read it, because an ordinary load first ends the active overlay.
	var save_store := preload("res://scripts/save_store.gd")
	var payload: Dictionary = save_store.read(g.save_path)
	_check(payload.flags.get("cloudgrove_intro_seen") == false, "ferry checkpoint tracks an unfinished tour")
	var landing: Vector3 = g.player.global_position
	a.skip.pressed.emit()
	_check(not a.locked() and g.hud.visible and root.get_camera_3d() == w.camera, "skip restores controls")
	_check(g.player.global_position.is_equal_approx(landing), "no character movement")
	_check(g.load_game() and g.flags.cloudgrove_intro_seen, "skip persists through load")
	a._process(0.05)
	_check(a.mode == "", "continuing after the tour does not replay it")
	g.player.global_position = Vector3(18, 0, 3)
	a._process(3.0)
	g.player.global_position = landing
	a._process(0.01)
	_check(a.mode == "return" and a.active_town == Grove.NAME and not g.input_locked(), "second visit shows only a return crest")
	a._process(2.2)
	_check(a.mode == "", "return crest clears")
	g.flags.erase("cloudgrove_intro_seen")
	g.flags.discovered_regions = ["Chimecross", Grove.NAME]
	g.save_game()
	_check(g.load_game() and g.flags.cloudgrove_intro_seen, "veteran saves are grandfathered")
	a._process(0.15)
	_check(a.mode == "", "legacy save never forces the tour")
	print("Cloudgrove arrival failures: ", failures)
	quit(1 if failures else 0)

func _capture(dir: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	_check(not img.is_empty() and img.save_png(dir.path_join(name + ".png")) == OK, "capture " + name)
