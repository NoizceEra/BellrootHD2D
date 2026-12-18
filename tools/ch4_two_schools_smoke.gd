extends SceneTree
## Chapter IV two schools (backlog #36): gated on Marl's ask, intro
## writes no state, heard commit, Hushbell-aware variant,
## transactional save, idempotent re-interact, no reward, legacy
## loads, argument never settled, no mystery answered.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch4_two_schools_smoke.gd
const Main = preload("res://main.tscn")
const Schools = preload("res://scripts/underroot_two_schools.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_SCHOOLS_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not Schools.available({}), "empty flags unavailable")
	check(Schools.objective({}).is_empty(), "empty flags no objective")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch4_schools.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Schools.objective(g.flags).is_empty(), "no objective before marl")
	check(not Schools.heard_line(g.flags).contains("We both trim it"), "no hushbell note without hushbell")
	g.flags.chests.append(Schools.HUSHBELL)
	check(Schools.heard_line(g.flags).contains("She knows."), "hushbell-aware variant")
	g.dungeon._move(Schools.AT)
	check(Schools.prompt(g) == "", "not offered before marl")
	check(not g.nearby_prompt().contains("argument bench"), "no bench prompt before marl")
	g.flags.chests.append(Schools.MARL)
	check(Schools.objective(g.flags).size() == 3, "objective after marl")
	check(g.nearby_prompt().contains("The argument bench"), "bench prompt after marl")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Schools.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Hear both schools"), "hear prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Schools.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Schools.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Schools.done(g.flags), "heard committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Schools.DONE) == 1, "heard recorded once")
	check(Schools.objective(g.flags).is_empty(), "objective clears after heard")
	check(g.nearby_prompt().contains("Springs, machines, soup"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Schools.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	for key in [Schools.DONE, Schools.MARL, Schools.HUSHBELL]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Schools.INTRO.contains("oldest argument in the Underroot"), "two schools staged")
	check(Schools.INTRO.contains("Whichever you pick, the other one feeds you soup"), "marl mediates")
	check(Schools.HEARD.contains("listen first"), "listen first")
	check(Schools.HEARD.contains("Preserve what you can't yet understand"), "chapter lesson")
	check(Schools.HEARD.contains("Your Chorling hums one note"), "chorling holds both")
	check(Schools.HEARD.contains("light it between them"), "ends on a light")
	check(Schools.AGAIN.contains("Court adjourned"), "again variant")
	for word in ["Listener", "XII", "Hollow Hand", "Court of Listeners", "chalk hand", "energy", "Hob", "the springkeeper was right", "the Maker was right"]:
		check(not Schools.INTRO.contains(word) and not Schools.HEARD.contains(word) and not Schools.AGAIN.contains(word), "never settled / no mystery answer: " + word)
	print("ch4 two schools smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
