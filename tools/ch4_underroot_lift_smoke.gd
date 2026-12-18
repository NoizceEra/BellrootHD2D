extends SceneTree
## Chapter IV opening lift (backlog #33): gated on the Northwatch
## road opening, tender intro, descent commit, Rook-aware variant,
## transactional save, idempotent re-interact, no reward, legacy
## loads, no mystery answered.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch4_underroot_lift_smoke.gd
const Main = preload("res://main.tscn")
const Lift = preload("res://scripts/lebellia_underroot_lift.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_LIFT_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not Lift.available({}), "empty flags unavailable")
	check(Lift.objective({}).is_empty(), "empty flags no objective")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch4_lift.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Lift.objective(g.flags).is_empty(), "no objective before northwatch")
	check(not Lift.descent_line(g.flags).contains("Rook's hand"), "no rook note without rook")
	g.flags.chests.append(Lift.ROOK)
	check(Lift.descent_line(g.flags).contains("Honest edges"), "rook-aware variant")
	g.dungeon._move(Lift.AT)
	check(Lift.prompt(g) == "", "not offered before northwatch")
	check(not g.nearby_prompt().contains("survey lift"), "no lift prompt before northwatch")
	g.flags.chests.append(Lift.NORTHWATCH)
	check(Lift.objective(g.flags).size() == 3, "objective after northwatch")
	check(g.nearby_prompt().contains("The survey lift"), "lift prompt after northwatch")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Lift.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Ride the lift down"), "ride prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Lift.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Lift.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Lift.done(g.flags), "descent committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Lift.DONE) == 1, "descent recorded once")
	check(Lift.objective(g.flags).is_empty(), "objective clears after descent")
	check(g.nearby_prompt().contains("Tender Sallow"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Lift.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	for key in [Lift.DONE, Lift.NORTHWATCH, Lift.ROOK]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Lift.INTRO.contains("lamps tend themselves"), "lamps nobody lit")
	check(Lift.INTRO.contains("Chorling leans out"), "chorling moment")
	check(Lift.DESCENT.contains("listening before acting"), "listen first")
	check(Lift.DESCENT.contains("keep your hands warm"), "marl foreshadow")
	check(Lift.DESCENT.contains("lanterns along the lower road are still lit"), "ends on a light")
	check(Lift.AGAIN.contains("Lift still honest"), "again variant")
	for word in ["Listener", "XII", "Bell maker", "crack", "wall builder", "energy", "Court of Listeners", "caged", "Hollow Hand"]:
		check(not Lift.INTRO.contains(word) and not Lift.DESCENT.contains(word) and not Lift.AGAIN.contains(word), "no mystery answer: " + word)
	print("ch4 underroot lift smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
