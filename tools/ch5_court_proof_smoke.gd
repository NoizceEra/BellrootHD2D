extends SceneTree
## Chapter V Court proof (backlog #42): gated on waystation
## lantern, intro writes no state, proof commit transactional,
## idempotent, no reward, legacy loads, seal matches earlier
## clues, Listener never shown/defined, ends on light.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch5_court_proof_smoke.gd
const Main = preload("res://main.tscn")
const Court = preload("res://scripts/plains_court_proof.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_COURT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not Court.available({}), "empty flags unavailable")
	check(Court.objective({}).is_empty(), "empty flags no objective")
	check(Court.available({"chests": [Court.GATE]}), "waystation gate available")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch5_court.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	g.dungeon._move(Court.AT)
	check(Court.prompt(g) == "", "not offered before gate")
	g.flags.chests.append(Court.GATE)
	check(Court.objective(g.flags).size() == 3, "objective after gate")
	check(g.nearby_prompt().contains("Rowan's letter"), "rowan prompt after gate")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Court.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Hear Rowan out"), "hear prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Court.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Court.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Court.done(g.flags), "proof committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Court.DONE) == 1, "recorded once")
	check(Court.objective(g.flags).is_empty(), "objective clears")
	check(g.nearby_prompt().contains("Road's quiet"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Court.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	for key in [Court.DONE, Court.GATE]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Court.INTRO.contains("ring of small ears"), "seal staged")
	check(Court.INTRO.contains("sender"), "sender-less letter")
	check(Court.PROOF.contains("Court of Listeners"), "court named")
	check(Court.PROOF.contains("Sealed. Unopened."), "rowan carries unopened")
	check(Court.PROOF.contains("never only yours"), "court road beyond tree")
	check(Court.PROOF.contains("For the fox who rang twice"), "answered letter addressed to rowan")
	check(Court.PROOF.contains("a bell rang back"), "bell rang back after dark")
	check(Court.PROOF.contains("proof somebody heard me"), "proof of listening")
	check(Court.PROOF.contains("not proof of anything else"), "not proof of identity")
	check(Court.PROOF.contains("one chair"), "unnamed empty chair mentioned")
	check(Court.PROOF.contains("Sedge taught me"), "rowan is sedge apprentice voice")
	check(Court.PROOF.contains("lights the watch lantern"), "ends on a light")
	check(Court.AGAIN.contains("whoever is listening"), "again variant")
	for word in ["the Listener is", "Listener's name", "XII made", "energy source", "caged", "Bell maker", "wall builder", "Rowan sent", "the foxes did", "the owls did"]:
		check(not Court.INTRO.contains(word) and not Court.PROOF.contains(word) and not Court.AGAIN.contains(word), "no mystery answer: " + word)
	print("ch5 court proof smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
