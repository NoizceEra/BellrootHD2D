extends SceneTree
## Wave 57: CPU frame-cost calibration at the starting village.
## start_perf/cloudgrove_perf print draw counts but run nowhere in CI and
## never measure frame time, so stutter was invisible. This smoke boots
## the real main scene headless, warms up, then samples wall time per
## process frame. Headless rendering is a dummy driver: this measures
## script/scene CPU cost, NOT GPU or device frame time. Asserts are
## ratchet ceilings (Wave 59: avg 50ms / p95 100ms vs sample avg 7.44 /
## p95 20.69, run 50972260523) so CPU regressions trip it while CI
## noise cannot; tighten further as samples accumulate.
const Main = preload("res://main.tscn")
const WARMUP_FRAMES := 30
const SAMPLE_FRAMES := 120
const AVG_CEILING_MS := 50.0
const P95_CEILING_MS := 100.0
var checks := 0
var failures := 0
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FRAME_COST_FAIL: " + message)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var main := Main.instantiate()
	root.add_child(main)
	await process_frame
	var g: Node = main.game
	g.save_path = folder.path_join("frame-cost.json")
	g.new_game("bellstaff")
	g.started = true
	if g.world.arrival.locked():
		g.world.arrival.finish()
	g.world.arrival.story_available = false
	g.hud.close_menus()
	for i in WARMUP_FRAMES:
		await process_frame
	var samples: Array[float] = []
	var start_frame := Engine.get_process_frames()
	for i in SAMPLE_FRAMES:
		var t0 := Time.get_ticks_usec()
		await process_frame
		samples.append(float(Time.get_ticks_usec() - t0) / 1000.0)
	_check(Engine.get_process_frames() - start_frame >= SAMPLE_FRAMES, "process frames advance during sampling")
	_check(samples.size() == SAMPLE_FRAMES, "all frame samples collected")
	samples.sort()
	var total := 0.0
	for s in samples:
		total += s
	var avg := total / float(samples.size())
	var p95: float = samples[int(float(samples.size()) * 0.95) - 1]
	var worst: float = samples[samples.size() - 1]
	_check(avg > 0.0, "average frame cost is measurable")
	_check(avg < AVG_CEILING_MS, "average CPU frame cost under ratchet ceiling (got %.2f ms)" % avg)
	_check(p95 < P95_CEILING_MS, "p95 CPU frame cost under ratchet ceiling (got %.2f ms)" % p95)
	print("FRAME_COST: avg_ms=%.2f p95_ms=%.2f max_ms=%.2f frames=%d nodes=%d draw_calls=%d prims=%d (headless CPU only, not GPU/device)" % [
		avg, p95, worst, SAMPLE_FRAMES,
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))])
	print("FRAME_COST_SMOKE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
