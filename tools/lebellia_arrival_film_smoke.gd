extends SceneTree
const Main := preload("res://main.tscn")
const City := preload("res://scripts/lebellia.gd")
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, description: String) -> void:
	print("PASS " if ok else "FAIL ", description)
	if not ok:
		failures += 1

func _run() -> void:
	var qa := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or not DirAccess.dir_exists_absolute(qa):
		quit(2)
		return
	var world = Main.instantiate()
	root.add_child(world)
	await process_frame
	var game = world.game
	game.save_path = qa.path_join("arrival.json")
	game.new_game("hammer")
	game.flags.chests.append("lebellia_test_road_open") # Chapter II gates: story_chain_smoke
	game.started = true
	game.hud.close_menus()
	var arrival = world.arrival
	arrival.finish()
	game.player.global_position = City.GATE
	arrival.begin_play(false, game.arrival_enabled())
	# arrival_enabled() mirrors the launch args: web-style args (anything
	# beyond --lite/--low-spec, without --chimecross-arrival) disable village
	# tours; a bare runner invocation leaves them enabled. Assert whichever
	# contract this invocation actually carries.
	var args := OS.get_cmdline_user_args()
	var tours_expected: bool = "--chimecross-arrival" in args or Array(args).all(func(arg): return arg in ["--lite", "--low-spec"])
	check(game.arrival_enabled() == tours_expected, "Web-style arguments disable only village tours")
	check(City.interact(game), "Enter via Chimecross portal")
	await process_frame
	await process_frame
	check(arrival.locked() and arrival.mode == "capital" and game.input_locked(), "Capital film opens and locks input")
	check(arrival.film.stream is VideoStreamTheora and arrival.film.is_playing(), "Godot plays the clean OGV")
	check(not game.hud.visible and not arrival.crest.visible and not arrival.caption.visible, "No HUD, titles, or captions")
	await create_timer(0.45).timeout
	check(arrival.film.stream_position > 0.0, "Playback advances")
	arrival.skip.pressed.emit()
	check(not arrival.locked() and game.hud.visible and world.camera.current, "Skip returns normal view and HUD")
	await process_frame
	await process_frame
	check(not arrival.locked(), "No replay while remaining in Lebellia")
	arrival.begin_play(false, game.arrival_enabled())
	await process_frame
	check(not arrival.locked(), "Loading already in the city does not retrigger")
	game.player.global_position = City.GATE
	await process_frame
	await process_frame
	check(City.interact(game), "Portal reentry succeeds")
	await process_frame
	await process_frame
	check(not arrival.locked(), "Film does not replay on a second visit")
	check(game.load_game() and game.flags.get("lebellia_intro_seen", false), "Seen flag survives the save")
	game.flags.erase("lebellia_intro_seen")
	game.flags.discovered_regions.erase("Lebellia")
	game.player.global_position = Vector3.ZERO
	arrival.begin_play(false, game.arrival_enabled())
	await process_frame
	game.player.global_position = City.GATE
	await process_frame
	check(City.interact(game), "First visit on an unseen save")
	await process_frame
	await process_frame
	check(arrival.mode == "capital", "Unseen save gets the film")
	arrival.film.finished.emit()
	check(not arrival.locked() and not arrival.film.visible, "Completion closes video")
	game.flags.erase("lebellia_intro_seen")
	game.flags.discovered_regions.append("Lebellia")
	game.player.global_position = Vector3.ZERO
	arrival.begin_play(false, game.arrival_enabled())
	check(game.flags.get("lebellia_intro_seen", false), "Earlier visitors are not shown the film again")
	print("Capital arrival failures: ", failures)
	quit(1 if failures else 0)
