extends SceneTree
## Cold-process startup budget, deterministic proxies only (no wall-clock
## asserts: elapsed is printed for humans, never gated). Two locks:
##  1. Runtime: after load("res://main.tscn") in a fresh process, heavy
##     deferred resources must NOT be in the ResourceLoader cache, and
##     known eager ones MUST be (anti-vacuous: proves the graph loaded).
##     GDScript preload resolves at parse time even inside branches, so
##     a stray preload of tests/plates/film/audio fails here.
##  2. Static: BFS the preload("res://...") literal graph from
##     scripts/main.gd and ratchet closure size. Ceilings sit just above
##     the 2026-12-21 actuals (377 resources / 338 gd / 24 glb / 3 png /
##     5 ttf / 8,725,868 B; main.gd 51 unique preloads). Raising a
##     ceiling needs a justification in the PR, not a silent bump.
## Does not instantiate the game. Run:
##   godot --headless --path . --script res://tools/main_startup_load_smoke.gd
##   ... -- --qa-load-test-harness   (also prove deferred tests.gd loads)
const DEFERRED := [
	"res://scripts/tests.gd",
	"res://art/arrivals/chimecross_painted.png",
	"res://art/arrivals/cloudgrove_painted.png",
	"res://art/arrivals/lebellia_arrival.ogv",
	"res://art/vfx/weather/aurora/aurora.png",
	"res://art/ambience/chimecross_home.ogg",
	"res://art/capital_species_3d/roam_armor_owl_aegis.glb",
	"res://scripts/lebellia_ring.gd",
	"res://scripts/underroot/frontier_polish.gd",
]
const EAGER := [
	"res://scripts/game.gd",
	"res://scripts/hud.gd",
	"res://scripts/balance.gd",
	"res://scripts/warmup.gd",
	"res://art/title.png",
	"res://art/models/bell_tower.glb",
	"res://art/fonts/BellrootBriarhand.ttf",
]
const MAX_CLOSURE := 385
const MAX_CLOSURE_GD := 345
const MAX_CLOSURE_GLB := 24
const MAX_CLOSURE_PNG := 3
const MAX_CLOSURE_TTF := 5
const MAX_CLOSURE_BYTES := 9437184 # 9 MiB source bytes
const MAX_MAIN_PRELOADS := 51
var passed := 0
var failed := 0

func check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("STARTUP_BUDGET_FAIL " + message)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var begin := Time.get_ticks_msec()
	var scene := load("res://main.tscn") as PackedScene
	var elapsed := Time.get_ticks_msec() - begin
	check(scene != null and scene.can_instantiate(), "main scene instantiable")
	for path in DEFERRED:
		check(not ResourceLoader.has_cached(path), "deferred stays uncached: " + path)
	for path in EAGER:
		check(ResourceLoader.has_cached(path), "eager graph loaded: " + path)
	_static_closure()
	print("MAIN_LOAD_PASS elapsed_ms=", elapsed,
		" tests_cached=", ResourceLoader.has_cached("res://scripts/tests.gd"),
		" chime_cached=", ResourceLoader.has_cached("res://art/arrivals/chimecross_painted.png"),
		" sky_cached=", ResourceLoader.has_cached("res://art/arrivals/cloudgrove_painted.png"))
	if "--qa-load-test-harness" in OS.get_cmdline_user_args():
		var qa = load("res://scripts/tests.gd")
		check(qa != null and qa.can_instantiate(), "deferred QA script instantiable")
		if qa != null and qa.can_instantiate():
			var harness: RefCounted = qa.new()
			check(harness.has_method("run") and harness.has_method("field_wardrobe_checks"),
				"deferred QA entrypoints present")
			print("QA_DEFERRED_PASS")
	print("STARTUP_BUDGET ", passed, " passed; ", failed, " failures")
	quit(1 if failed > 0 else 0)

## BFS over preload literals. Source bytes are a proxy for parse/import
## weight, not VRAM; dynamic string-path load()s are covered by the
## runtime has_cached asserts above, not here.
func _static_closure() -> void:
	var regex := RegEx.new()
	regex.compile("preload\\(\"(res://[^\"]+)\"\\)")
	var seen := {}
	var queue: Array[String] = ["res://scripts/main.gd"]
	var main_preloads := {}
	while not queue.is_empty():
		var path: String = queue.pop_back()
		if seen.has(path):
			continue
		seen[path] = true
		if not path.ends_with(".gd"):
			continue
		var source := FileAccess.get_file_as_string(path)
		check(not source.is_empty(), "closure script readable: " + path)
		for hit in regex.search_all(source):
			var target := hit.get_string(1)
			if path == "res://scripts/main.gd":
				main_preloads[target] = true
			if not seen.has(target):
				queue.append(target)
	var gd := 0
	var glb := 0
	var png := 0
	var ttf := 0
	var bytes := 0
	for path in seen:
		if path.ends_with(".gd"):
			gd += 1
		elif path.ends_with(".glb"):
			glb += 1
		elif path.ends_with(".png"):
			png += 1
		elif path.ends_with(".ttf"):
			ttf += 1
		var file := FileAccess.open(path, FileAccess.READ)
		check(file != null, "closure resource exists: " + path)
		if file != null:
			bytes += file.get_length()
	print("STARTUP_CLOSURE resources=", seen.size(), " gd=", gd, " glb=", glb,
		" png=", png, " ttf=", ttf, " bytes=", bytes,
		" main_preloads=", main_preloads.size())
	check(seen.size() <= MAX_CLOSURE, "closure resources %d <= %d" % [seen.size(), MAX_CLOSURE])
	check(gd <= MAX_CLOSURE_GD, "closure gd %d <= %d" % [gd, MAX_CLOSURE_GD])
	check(glb <= MAX_CLOSURE_GLB, "closure glb %d <= %d" % [glb, MAX_CLOSURE_GLB])
	check(png <= MAX_CLOSURE_PNG, "closure png %d <= %d" % [png, MAX_CLOSURE_PNG])
	check(ttf <= MAX_CLOSURE_TTF, "closure ttf %d <= %d" % [ttf, MAX_CLOSURE_TTF])
	check(bytes <= MAX_CLOSURE_BYTES, "closure bytes %d <= %d" % [bytes, MAX_CLOSURE_BYTES])
	check(main_preloads.size() <= MAX_MAIN_PRELOADS,
		"main.gd preloads %d <= %d" % [main_preloads.size(), MAX_MAIN_PRELOADS])
	for path in DEFERRED:
		check(not seen.has(path), "deferred outside preload closure: " + path)
