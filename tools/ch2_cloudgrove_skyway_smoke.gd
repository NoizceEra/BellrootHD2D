extends SceneTree
## Chapter II Cloudgrove bundle: stuck-skyway stakes scene (two crews
## blaming each other) + owl confession/forgiveness (no wrong answer,
## two-step listen-then-answer, walk-away-safe). Either order,
## transactional saves, rereads, no reward, legacy save loads.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch2_cloudgrove_skyway_smoke.gd
const Main = preload("res://main.tscn")
const Skyway = preload("res://scripts/cloudgrove_skyway.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH2_CLOUDGROVE_SKYWAY_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch2_cloudgrove_skyway.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Skyway.stage(g.flags) == "stuck", "stuck stage fresh")
	check(Skyway.objective(g.flags)[2] == Skyway.SKYWAY_AT, "objective points at skyway")

	g.dungeon._move(Skyway.SKYWAY_AT)
	check(g.nearby_prompt().contains("stuck skyway"), "skyway prompt at pylon")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Skyway.SKYWAY in g.flags.chests, "skyway rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Skyway.SKYWAY in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Skyway.SKYWAY in g.flags.chests, "skyway committed on retry")
	g.hud.dialog_panel.hide()
	check(Skyway.stage(g.flags) == "owl", "owl stage after skyway")
	check(Skyway.objective(g.flags)[2] == Skyway.OWL_AT, "objective points at owl")

	# Confession: listen (no key), walk away, return and answer.
	g.dungeon._move(Skyway.OWL_AT)
	check(g.nearby_prompt().contains("old owl"), "owl prompt at perches")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Skyway.OWL in g.flags.chests, "listening writes no save key")
	check(g.nearby_prompt().contains("Answer"), "answer prompt after listening")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject owl save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Skyway.OWL in g.flags.chests, "owl rolled back on save fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove owl save fault")
	g.interact()
	check(Skyway.OWL in g.flags.chests, "owl committed on retry")
	g.hud.dialog_panel.hide()
	check(Skyway.stage(g.flags) == "heard", "heard stage after both")
	check(Skyway.objective(g.flags).is_empty(), "no objective after both")

	check(g.nearby_prompt().contains("lanterns"), "owl reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Skyway.SKYWAY_AT)
	check(g.nearby_prompt().contains("skyway car"), "skyway reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Skyway.SKYWAY_AT + Vector3(0, 0, 1.8))
	check(Skyway.prompt(g) == "", "no reread prompt standing back")
	check(g.flags.chests.count(Skyway.SKYWAY) == 1, "no duplicate skyway key")
	check(g.flags.chests.count(Skyway.OWL) == 1, "no duplicate owl key")
	check(int(g.flags.coins) == coins, "no coin reward")

	# Either order + legacy-shaped save.
	g.flags.chests.erase(Skyway.SKYWAY)
	g.flags.chests.erase(Skyway.OWL)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	g.dungeon._move(Skyway.OWL_AT)
	g.interact()
	g.hud.dialog_panel.hide()
	g.interact()
	g.hud.dialog_panel.hide()
	check(Skyway.OWL in g.flags.chests and not Skyway.SKYWAY in g.flags.chests, "owl-first order commits")
	check(Skyway.stage(g.flags) == "skyway", "skyway still offered after owl-first")
	check(Skyway.SKYWAY_LINE.contains("Their knot") and Skyway.SKYWAY_LINE.contains("Their winch"), "two crews blame each other")
	check(Skyway.OWL_CONFESS.contains("no wrong answer"), "forgiveness no wrong answer")
	check(Skyway.OWL_CONFESS.contains("protected the frogs"), "owls protected frogs")
	check(Skyway.OWL_FORGIVE.contains("coming home late"), "ends on a light")

	print("ch2 cloudgrove skyway smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
