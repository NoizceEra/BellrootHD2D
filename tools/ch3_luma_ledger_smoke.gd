extends SceneTree
## Chapter III ledger leaf (backlog #29, bible III-06): gated on the
## council hearing, Luma presents the missing leaf, Sedge's last survey
## is found mis-shelved (alive, east, trace not ending), Wren's
## explanation letter follows, transactional saves, idempotent reread,
## no reward/objective, legacy loads, no mystery answered.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch3_luma_ledger_smoke.gd
const Main = preload("res://main.tscn")
const Ledger = preload("res://scripts/lebellia_ledger.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH3_LEDGER_FAIL " + label)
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
	g.save_path = folder.path_join("ch3_ledger.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Ledger.objective(g.flags).is_empty(), "no objective")
	check(not Ledger.available(g.flags), "gated before hearing")
	g.dungeon._move(Ledger.AT)
	check(Ledger.prompt(g) == "", "not offered before hearing")
	check(not g.nearby_prompt().contains("ledger"), "no ledger prompt before hearing")
	# Pre-existing unrelated flags must survive untouched.
	g.flags.chests.append("willowmere_kettle_wait")
	g.flags.chests.append(Ledger.HEARING_MANY)
	check(Ledger.available(g.flags), "available after hearing (many)")
	check(g.nearby_prompt().contains("Archivist Luma's ledger"), "ledger prompt after hearing")
	g.interact()
	g.hud.dialog_panel.hide()
	check(Ledger.stage(g.flags) == "leaf", "Luma dialogue writes no state")
	check(g.nearby_prompt().contains("Look where Luma points"), "find-leaf prompt")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(Ledger.stage(g.flags) == "leaf", "leaf rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Ledger.LEAF_READ in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(Ledger.stage(g.flags) == "letter", "leaf read committed")
	check(g.flags.chests.count(Ledger.LEAF_READ) == 1, "no duplicate leaf key")
	check(g.nearby_prompt().contains("A letter from Wren"), "letter prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(Ledger.stage(g.flags) == "done", "letter read committed")
	check(g.flags.chests.count(Ledger.LETTER_READ) == 1, "no duplicate letter key")
	check(g.nearby_prompt().contains("Sedge's ledger leaf"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Ledger.LEAF_READ) == 1 and g.flags.chests.count(Ledger.LETTER_READ) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	check("willowmere_kettle_wait" in g.flags.chests, "unrelated flags preserved")
	# Other hearing side also unlocks; legacy-shaped save round-trips.
	g.flags.chests.erase(Ledger.HEARING_MANY)
	g.flags.chests.append(Ledger.HEARING_ONE)
	check(Ledger.available(g.flags), "available after hearing (one)")
	for key in [Ledger.HEARING_ONE, Ledger.LEAF_READ, Ledger.LETTER_READ, "willowmere_kettle_wait"]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Ledger.LUMA_LINE.contains("archive of disagreements"), "Luma keeps disagreements")
	check(Ledger.LUMA_LINE.contains("mis-shelved"), "missing leaf is hopeful, not lost")
	check(Ledger.LEAF_LINE.contains("last survey"), "leaf is Sedge's last survey")
	check(Ledger.LEAF_LINE.contains("Alive, east"), "Sedge alive and gone east")
	check(Ledger.LEAF_LINE.contains("trace, not an ending"), "leaf is a trace, not a fate")
	check(Ledger.LETTER_LINE.contains("Explanation, as promised"), "Wren explains in writing")
	check(Ledger.LETTER_LINE.contains("inn post"), "inn-mailbox motif")
	check(Ledger.LETTER_LINE.contains("lights it early"), "ends on a light")
	check(Ledger.AGAIN.contains("trace, not ending"), "reread variant line")
	for word in ["Listener", "XII", "Bell maker", "crack", "wall builder", "energy", "Court of Listeners", "died", "dead"]:
		check(not Ledger.LUMA_LINE.contains(word) and not Ledger.LEAF_LINE.contains(word) and not Ledger.LETTER_LINE.contains(word), "no mystery/fate answer: " + word)
	print("ch3 luma ledger smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
