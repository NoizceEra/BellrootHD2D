extends SceneTree
## Chapter II tie/free aftermath (II-03, backlog #26): not offered before
## the choice, tie scene commits + rolls back on save fault, free scene in
## a fresh state, reread at smaller radius, no reward/objective, legacy
## save loads. Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless
## --path . --script res://tools/ch2_tie_free_aftermath_smoke.gd
const Main = preload("res://main.tscn")
const After = preload("res://scripts/cloudgrove_aftermath.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH2_AFTERMATH_FAIL " + label)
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
	g.save_path = folder.path_join("ch2_aftermath.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(After.objective(g.flags).is_empty(), "no objective")
	g.dungeon._move(After.AT)
	check(str(g.flags.sky) == "", "fresh save has no sky choice")
	check(After.prompt(g) == "", "not offered when sky is empty")
	check(not g.nearby_prompt().contains("ribbon post"), "no ribbon prompt before choice")
	# Tie branch: save fault rolls back, retry commits.
	g.flags.sky = "tie"
	check(g.nearby_prompt().contains("ribbon post"), "tie prompt offered")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not After.TIE in g.flags.chests, "tie rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not After.TIE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(After.TIE in g.flags.chests, "tie committed on retry")
	check(not After.FREE in g.flags.chests, "free key untouched by tie")
	g.hud.dialog_panel.hide()
	check(g.nearby_prompt().contains("Fenwick's lantern"), "tie reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(After.AT + Vector3(0, 0, 1.8))
	check(After.prompt(g) == "", "no reread prompt standing back")
	check(g.flags.chests.count(After.TIE) == 1, "no duplicate tie key")
	# Free branch in a fresh state: reset choice, erase tie key.
	g.flags.sky = "free"
	g.flags.chests.erase(After.TIE)
	g.dungeon._move(After.AT)
	check(g.nearby_prompt().contains("ribbon post"), "free prompt offered fresh")
	g.interact()
	check(After.FREE in g.flags.chests, "free committed")
	check(not After.TIE in g.flags.chests, "tie key untouched by free")
	g.hud.dialog_panel.hide()
	check(g.nearby_prompt().contains("Fenwick's lantern"), "free reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(int(g.flags.coins) == coins, "no coin reward")
	# Legacy-shaped save: no aftermath keys, no choice.
	g.flags.sky = ""
	g.flags.chests.erase(After.FREE)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(After.TIE_LINE.contains("So the tree can find us in the dark"), "tie ends on a light")
	check(After.FREE_LINE.contains("So friends can find us"), "free ends on a light")
	check(After.TIE_LINE.contains("Fenwick") and After.FREE_LINE.contains("Fenwick"), "grumbler kindly included both ways")
	print("ch2 tie/free aftermath smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
