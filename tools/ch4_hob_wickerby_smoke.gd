extends SceneTree
## Chapter IV Hob Wickerby (backlog #40): gated on the survey note,
## intro writes no state, heard commit, Hushbell-aware variant,
## transactional save, idempotent re-interact, no reward, legacy
## loads, Hob funny/stubborn/not a villain, no mystery answered.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch4_hob_wickerby_smoke.gd
const Main = preload("res://main.tscn")
const Hob = preload("res://scripts/underroot_hob_wickerby.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_HOB_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not Hob.available({}), "empty flags unavailable")
	check(Hob.objective({}).is_empty(), "empty flags no objective")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch4_hob.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Hob.objective(g.flags).is_empty(), "no objective before survey note")
	check(not Hob.heard_line(g.flags).contains("grateful"), "no hushbell note without hushbell")
	g.flags.chests.append(Hob.HUSHBELL)
	check(Hob.heard_line(g.flags).contains("resents how good it feels"), "hushbell-aware variant")
	g.dungeon._move(Hob.AT)
	check(Hob.prompt(g) == "", "not offered before survey note")
	check(not g.nearby_prompt().contains("Hob Wickerby"), "no Hob prompt before survey note")
	g.flags.chests.append(Hob.GATE)
	check(Hob.objective(g.flags).size() == 3, "objective after survey note")
	check(g.nearby_prompt().contains("Hob Wickerby"), "Hob prompt after survey note")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Hob.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Listen to Hob"), "listen prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Hob.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Hob.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Hob.done(g.flags), "heard committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Hob.DONE) == 1, "heard recorded once")
	check(Hob.objective(g.flags).is_empty(), "objective clears after heard")
	check(g.nearby_prompt().contains("Still right about the wicks"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Hob.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	for key in [Hob.DONE, Hob.GATE, Hob.HUSHBELL]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Hob.INTRO.contains("arguing with a lamp"), "arguing with lamp staged")
	check(Hob.INTRO.contains("Hob Wickerby"), "Hob named")
	check(Hob.INTRO.contains("Your Chorling hums"), "chorling moment")
	check(Hob.HEARD.contains("you listen"), "hero listens first")
	check(Hob.HEARD.contains("don't need owners"), "tender not owner")
	check(Hob.HEARD.contains("Fear's got a good voice"), "fear named, not villain")
	check(Hob.HEARD.contains("The light holds"), "ends on a light")
	check(Hob.AGAIN.contains("Still lit"), "again variant")
	for word in ["Listener", "XII", "Court of Listeners", "energy", "Hob is the Hollow Hand", "Hob chalked", "the rats did", "the owls did", "the salamanders did", "springs are the answer", "machines are the answer"]:
		check(not Hob.INTRO.contains(word) and not Hob.HEARD.contains(word) and not Hob.AGAIN.contains(word), "no mystery answer: " + word)
	print("ch4 hob wickerby smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
