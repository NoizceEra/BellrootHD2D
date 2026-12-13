extends SceneTree
## Cold-process resource-load timing only; does not instantiate the game.
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var begin := Time.get_ticks_msec()
	print("MAIN_LOAD_BEGIN ", begin)
	var scene := load("res://main.tscn") as PackedScene
	var elapsed := Time.get_ticks_msec() - begin
	if scene == null or not scene.can_instantiate():
		push_error("main scene cannot instantiate")
		quit(1)
		return
	print("MAIN_LOAD_PASS elapsed_ms=", elapsed, " tests_cached=", ResourceLoader.has_cached("res://scripts/tests.gd"), " chime_cached=", ResourceLoader.has_cached("res://art/arrivals/chimecross_painted.png"), " sky_cached=", ResourceLoader.has_cached("res://art/arrivals/cloudgrove_painted.png"))
	if "--qa-load-test-harness" in OS.get_cmdline_user_args():
		var qa = load("res://scripts/tests.gd")
		if qa == null or not qa.can_instantiate():
			push_error("deferred QA script could not instantiate")
			quit(1)
			return
		var harness: RefCounted = qa.new()
		if not harness.has_method("run") or not harness.has_method("field_wardrobe_checks"):
			push_error("deferred QA entrypoints missing")
			quit(1)
			return
		print("QA_DEFERRED_PASS")
	quit(0)
