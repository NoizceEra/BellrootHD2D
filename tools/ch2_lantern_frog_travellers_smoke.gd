extends SceneTree
## Chapter II lantern-frog travellers hook (II-11): gated only on the kettle
## welcome, transactional save, reread, no reward/objective, legacy loads.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch2_lantern_frog_travellers_smoke.gd
const Main = preload("res://main.tscn")
const Frog = preload("res://scripts/lantern_frog_travellers.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH2_FROG_FAIL " + label)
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
	g.save_path = folder.path_join("ch2_frog.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Frog.objective(g.flags).is_empty(), "no objective")
	g.dungeon._move(Frog.AT)
	check(Frog.prompt(g) == "", "not offered before kettle welcome")
	g.flags.chests.append(Frog.KETTLE)
	check(g.nearby_prompt().contains("Two travellers"), "travellers prompt after kettle")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Frog.HEARD in g.flags.chests, "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Frog.HEARD in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Frog.HEARD in g.flags.chests, "committed on retry")
	g.hud.dialog_panel.hide()
	check(g.nearby_prompt().contains("Down, not out"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Frog.AT + Vector3(0, 0, 1.8))
	check(Frog.prompt(g) == "", "no reread prompt standing back")
	check(g.flags.chests.count(Frog.HEARD) == 1, "no duplicate key")
	check(int(g.flags.coins) == coins, "no coin reward")
	g.flags.chests.erase(Frog.HEARD)
	g.flags.chests.erase(Frog.KETTLE)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Frog.LINE.contains("down, not out"), "heading down hook")
	check(Frog.LINE.contains("bench lantern"), "ends on a light")
	check(not Frog.LINE.contains("Sedge"), "frog never named")
	print("ch2 lantern frog travellers smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
