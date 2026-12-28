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
##  3. Phase 2 (2026-12-21): instantiate + 3 frames to the title screen.
##     Arrival plates/film, tests.gd, aurora, the largest GLB and
##     frontier_polish must STILL be uncached (they load on gameplay /
##     arrival triggers, never at title); title music, the weather
##     script set and god-rays ARE eager by then (anti-vacuous).
##     Never call new_game/load_game here: begin_play() opens the
##     arrival tour and loads the plates this lock keeps deferred.
## Run:
##   godot --headless --path . --script res://tools/main_startup_load_smoke.gd
##   ... -- --qa-load-test-harness   (also prove deferred tests.gd loads)
const DEFERRED := [
	"res://scripts/prologue_book.gd",
	"res://scripts/underroot/companion_view.gd",
	"res://scripts/underroot/campaign_finale_art.gd",
	"res://art/chapter1/wheel_sheet.jpg",
	"res://art/narration/drawer1.ogg",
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
## Phase-2 deferred: DEFERRED minus the two that title boot loads by
## design (chimecross_home.ogg title music via sfx._ready;
## lebellia_ring.gd via Weather.zone_at on the first _process).
const PHASE2_DEFERRED := [
	"res://scripts/prologue_book.gd",
	"res://scripts/underroot/companion_view.gd",
	"res://scripts/underroot/campaign_finale_art.gd",
	"res://art/chapter1/wheel_sheet.jpg",
	"res://art/narration/drawer1.ogg",
	"res://scripts/tests.gd",
	"res://art/arrivals/chimecross_painted.png",
	"res://art/arrivals/cloudgrove_painted.png",
	"res://art/arrivals/lebellia_arrival.ogv",
	"res://art/vfx/weather/aurora/aurora.png",
	"res://art/capital_species_3d/roam_armor_owl_aegis.glb",
	"res://scripts/underroot/frontier_polish.gd",
]
const PHASE2_EAGER := [
	"res://scripts/settlement_ecosystem.gd",
	"res://art/ambience/chimecross_home.ogg",
	"res://scripts/lebellia_ring.gd",
	"res://art/vfx/weather/god-rays/god-rays.png",
]
const MAX_CLOSURE := 370 # actual 362 (2026-12-22 lazy room-kit load)
const MAX_CLOSURE_GD := 331 # actual 323
const MAX_CLOSURE_GLB := 24
const MAX_CLOSURE_PNG := 3
const MAX_CLOSURE_TTF := 5
const MAX_CLOSURE_BYTES := 9699328 # 9.25 MiB: #825 story activity text in chapter_legwork.gd took it to 9,447,338 (2026-12-23)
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
	await _phase2(scene)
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

## Instantiate to title and prove the deferred set survives boot.
## Save-independent asserts only: has_save() reads the real user://
## save at title, so Continue-button state is not gated here.
func _phase2(scene: PackedScene) -> void:
	if scene == null:
		check(false, "phase2 needs the main scene")
		return
	var begin := Time.get_ticks_msec()
	var main: Node = scene.instantiate()
	root.add_child(main)
	for i in 3:
		await process_frame
	var elapsed := Time.get_ticks_msec() - begin
	check(main.game != null and not main.game.started,
		"phase2 title state: game not started")
	check(main.game.hud.title_screen.visible,
		"phase2 title screen visible")
	check(not main.game.hud.select_panel.visible,
		"phase2 character select hidden")
	check(not main.arrival.locked() and main.arrival.mode == "",
		"phase2 arrival layer idle at title")
	for path in PHASE2_DEFERRED:
		check(not ResourceLoader.has_cached(path),
			"phase2 deferred stays uncached: " + path)
	for path in PHASE2_EAGER:
		check(ResourceLoader.has_cached(path),
			"phase2 eager boot loaded: " + path)
	print("BOOT_PHASE2_PASS elapsed_ms=", elapsed)
	main.queue_free()
	await process_frame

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
