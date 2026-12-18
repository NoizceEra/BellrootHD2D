extends SceneTree
## Chapter IV chalk hand (backlog #37): gated on the two schools,
## intro writes no state, reveal commit, Hushbell-aware variant,
## transactional save, idempotent re-interact, no reward, legacy
## loads, Hollow Hand named but never explained, no mystery answered.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch4_chalk_hand_smoke.gd
const Main = preload("res://main.tscn")
const Chalk = preload("res://scripts/underroot_chalk_hand.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_CHALK_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not Chalk.available({}), "empty flags unavailable")
	check(Chalk.objective({}).is_empty(), "empty flags no objective")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch4_chalk.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Chalk.objective(g.flags).is_empty(), "no objective before schools")
	check(not Chalk.reveal_line(g.flags).contains("walk home"), "no hushbell note without hushbell")
	g.flags.chests.append(Chalk.HUSHBELL)
	check(Chalk.reveal_line(g.flags).contains("Make of that what you like"), "hushbell-aware variant")
	g.dungeon._move(Chalk.AT)
	check(Chalk.prompt(g) == "", "not offered before schools")
	check(not g.nearby_prompt().contains("dark lamps"), "no lamp prompt before schools")
	g.flags.chests.append(Chalk.SCHOOLS)
	check(Chalk.objective(g.flags).size() == 3, "objective after schools")
	check(g.nearby_prompt().contains("The dark lamps"), "lamp prompt after schools")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Chalk.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("The chalk hand"), "chalk prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Chalk.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Chalk.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Chalk.done(g.flags), "reveal committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Chalk.DONE) == 1, "reveal recorded once")
	check(Chalk.objective(g.flags).is_empty(), "objective clears after reveal")
	check(g.nearby_prompt().contains("Still lit"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Chalk.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	for key in [Chalk.DONE, Chalk.SCHOOLS, Chalk.HUSHBELL]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Chalk.INTRO.contains("going dark") or Chalk.INTRO.contains("gaps in it"), "dark pattern staged")
	check(Chalk.INTRO.contains("small hand, chalked white"), "chalk hand staged")
	check(Chalk.INTRO.contains("Your Chorling goes still"), "chorling stillness")
	check(Chalk.REVEAL.contains("the Hollow Hand"), "hollow hand named")
	check(Chalk.REVEAL.contains("who holds the switch"), "wants the machines")
	check(Chalk.REVEAL.contains("Preserve what you can't yet understand"), "chapter lesson")
	check(Chalk.REVEAL.contains("relight the nearest lamp"), "ends on a light")
	check(Chalk.AGAIN.contains("Still lit"), "again variant")
	for word in ["Listener", "XII", "Court of Listeners", "energy", "Hob", "the rats did", "the owls did", "the salamanders did", "springs are the answer", "machines are the answer"]:
		check(not Chalk.INTRO.contains(word) and not Chalk.REVEAL.contains(word) and not Chalk.AGAIN.contains(word), "no mystery answer: " + word)
	print("ch4 chalk hand smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
