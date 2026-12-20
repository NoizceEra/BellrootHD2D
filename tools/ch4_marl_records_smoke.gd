extends SceneTree
## Chapter IV Marl/Rook records disagreement + Marl companion ask
## (backlog #34, IV-02): gated on the lift descent, disagreement
## intro with Rook-met and Rook-unmet variants, both-pages promise
## commit, transactional save, idempotent re-interact, no reward,
## legacy loads, no mystery answered, no winner picked.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch4_marl_records_smoke.gd
const Main = preload("res://main.tscn")
const Marl = preload("res://scripts/rootside_marl_records.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_MARL_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not Marl.available({}), "empty flags unavailable")
	check(Marl.objective({}).is_empty(), "empty flags no objective")
	check(Marl.intro_line({}).contains("haven't met him"), "rook-unmet variant")
	check(Marl.intro_line({"chests": [Marl.ROOK]}).contains("put the leaf back"), "rook-met variant")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch4_marl.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Marl.objective(g.flags).is_empty(), "no objective before lift")
	g.dungeon._move(Marl.AT)
	check(Marl.prompt(g) == "", "not offered before lift")
	check(not g.nearby_prompt().contains("refuge hearth"), "no marl prompt before lift")
	g.flags.chests.append(Marl.LIFT)
	check(Marl.objective(g.flags).size() == 3, "objective after lift")
	check(g.nearby_prompt().contains("Marl at the refuge hearth"), "marl prompt after lift")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Marl.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Carry both pages"), "carry prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Marl.done(g.flags), "rolled back on save fault")
	check(not Marl.HEARD in g.flags.chests, "heard rolled back too")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Marl.PROMISED in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Marl.done(g.flags), "promise committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Marl.HEARD) == 1, "heard recorded once")
	check(g.flags.chests.count(Marl.PROMISED) == 1, "promise recorded once")
	check(Marl.objective(g.flags).is_empty(), "objective clears after promise")
	check(g.nearby_prompt().contains("Marl's hearth lamp"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Marl.PROMISED) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	for key in [Marl.HEARD, Marl.PROMISED, Marl.LIFT]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Marl.INTRO.contains("Kept by hand"), "kept-by-hand ledger")
	check(Marl.INTRO.contains("soup"), "soup counts")
	check(Marl.INTRO.contains("We're both right"), "both partly right")
	check(Marl.PROMISE.contains("Not to settle it"), "no winner picked")
	check(Marl.PROMISE.contains("both pages arriving"), "carry a page each way")
	check(Marl.PROMISE.contains("may I walk a stretch with you"), "companion ask")
	check(Marl.PROMISE.contains("Chorling settles by the hearth"), "chorling moment")
	check(Marl.PROMISE.contains("hearth lamp up a notch"), "ends on a light")
	check(Marl.AGAIN.contains("walking boots by the door"), "again variant")
	for word in ["Listener", "XII", "Bell maker", "crack", "wall builder", "energy", "Court of Listeners", "caged", "Hollow Hand", "who lights"]:
		check(not Marl.INTRO.contains(word) and not Marl.PROMISE.contains(word) and not Marl.AGAIN.contains(word), "no mystery answer: " + word)
	print("ch4 marl records smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
