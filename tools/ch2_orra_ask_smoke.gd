extends SceneTree
## Chapter II Orra companion ask (backlog #18): ask/promise scene only —
## gated on the kettle welcome, transactional save, reread, no reward,
## no objective, no party/companion change (backlog #46), legacy loads.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch2_orra_ask_smoke.gd
const Main = preload("res://main.tscn")
const Orra = preload("res://scripts/orra_ask.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH2_ORRA_FAIL " + label)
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
	g.save_path = folder.path_join("ch2_orra.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(str(g.flags.companion) == "", "companion starts empty")
	check(Orra.objective(g.flags).is_empty(), "no objective")
	g.dungeon._move(Orra.AT)
	check(Orra.prompt(g) == "", "not offered before kettle welcome")
	check(not g.nearby_prompt().contains("ferry post"), "no ferry-post prompt before kettle")
	g.flags.chests.append(Orra.KETTLE)
	check(g.nearby_prompt().contains("Orra at the ferry post"), "ask prompt after kettle")
	g.flags.chests.append("marsh_two_hands_map")
	g.dungeon._move(Vector3(136, 0, -37.5))
	check(g.nearby_prompt().contains("Talk to Orra"), "NPC talk prompt not shadowed: " + g.nearby_prompt())
	g.dungeon._move(Orra.AT)
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Orra.PROMISED in g.flags.chests, "hearing the ask writes no state")
	check(g.nearby_prompt().contains("Answer Orra"), "answer prompt after ask")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Orra.PROMISED in g.flags.chests, "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Orra.PROMISED in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Orra.PROMISED in g.flags.chests, "committed on retry")
	g.hud.dialog_panel.hide()
	check(g.nearby_prompt().contains("Orra's lantern"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Orra.AT + Vector3(0, 0, 1.8))
	check(Orra.prompt(g) == "", "no reread prompt standing back")
	check(g.flags.chests.count(Orra.PROMISED) == 1, "no duplicate key")
	check(int(g.flags.coins) == coins, "no coin reward")
	check(str(g.flags.companion) == "", "companion unchanged")
	g.flags.chests.erase(Orra.PROMISED)
	g.flags.chests.erase(Orra.KETTLE)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Orra.ASK_LINE.contains("Pebble is home, and safe"), "Pebble safe at home")
	check(Orra.ASK_LINE.contains("Slow is not late"), "Reedwarden pace")
	check(Orra.ASK_LINE.contains("no wrong answer"), "no wrong answer framing")
	check(Orra.ASK_YES.contains("reed-frame lantern"), "ends on a light")
	check(Orra.ASK_YES.contains("road knows we're thinking of it"), "lantern on the ferry post")
	check(Orra.AGAIN.contains("enormous patience"), "reread patience")
	for word in ["Listener", "XII", "Bell maker", "crack", "wall builder", "energy"]:
		check(not Orra.ASK_LINE.contains(word) and not Orra.ASK_YES.contains(word), "no mystery answer: " + word)
	print("ch2 orra ask smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
