extends SceneTree
## Chapter III Rook companion intro (backlog #31): gated on the ledger
## leaf (III-06), thief going straight putting a borrowed record right,
## Luma's trust, companion ask/promise only (party slot #46 deferred),
## transactional save, idempotent re-interact, no reward, legacy loads,
## no mystery answered.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch3_rook_smoke.gd
const Main = preload("res://main.tscn")
const Rook = preload("res://scripts/lebellia_rook.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH3_ROOK_FAIL " + label)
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
	g.save_path = folder.path_join("ch3_rook.json")
	g.new_game("bellstaff")
	g.flags.chests.append("underroot_test_road_open") # beat order: story_chain_smoke
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(not Rook.available(g.flags), "gated before ledger leaf")
	check(Rook.objective(g.flags).is_empty(), "no objective before ledger leaf")
	g.dungeon._move(Rook.AT)
	check(Rook.prompt(g) == "", "not offered before ledger leaf")
	check(not g.nearby_prompt().contains("Rook"), "no rook prompt before ledger leaf")
	check(not Rook.interact(g), "interact refused before ledger leaf")
	# Pre-existing unrelated flags must survive untouched.
	g.flags.chests.append("willowmere_kettle_wait")
	g.flags.chests.append(Rook.LEAF_READ)
	check(Rook.available(g.flags), "available after ledger leaf")
	check(Rook.objective(g.flags).size() == 3, "objective after ledger leaf")
	check(g.nearby_prompt().contains("Rook, apprentice archivist"), "rook prompt after ledger leaf")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Rook.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("The leaf Rook is putting back"), "return prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Rook.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Rook.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(Rook.done(g.flags), "meeting committed")
	check(g.flags.chests.count(Rook.DONE) == 1, "meeting recorded once")
	check(Rook.objective(g.flags).is_empty(), "objective clears after meeting")
	check(g.nearby_prompt().contains("Rook, apprentice archivist"), "again prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Rook.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	check("willowmere_kettle_wait" in g.flags.chests, "unrelated flags preserved")
	for key in [Rook.DONE, Rook.LEAF_READ, "willowmere_kettle_wait"]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Rook.INTRO.contains("going straight"), "thief going straight")
	check(Rook.INTRO.contains("putting it back"), "returning what he took")
	check(Rook.INTRO.contains("Luma knew the whole time"), "Luma knows and trusts")
	check(Rook.PROMISE.contains("archive of disagreements") or Rook.PROMISE.contains("trusts me with the disagreements"), "trusted with disagreements")
	check(Rook.PROMISE.contains("walk the roads"), "companion ask to walk roads")
	check(Rook.PROMISE.contains("lights it early"), "ends on a light")
	check(Rook.AGAIN.contains("day-book"), "again variant")
	for word in ["Listener", "XII", "Bell maker", "crack", "wall builder", "energy", "Court of Listeners", "caged"]:
		check(not Rook.INTRO.contains(word) and not Rook.PROMISE.contains(word) and not Rook.AGAIN.contains(word), "no mystery/cabal answer: " + word)
	print("ch3 rook smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
