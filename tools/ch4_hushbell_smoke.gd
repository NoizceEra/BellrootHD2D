extends SceneTree
## Chapter IV Hushbell reveal (backlog #35, IV-03): gated only on
## the lift descent, keeper intro, Sedge's-lantern reveal commit,
## transactional save, idempotent re-interact, no reward, legacy
## loads, Sedge-alive wording, no mystery answered.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch4_hushbell_smoke.gd
const Main = preload("res://main.tscn")
const Hush = preload("res://scripts/underroot_hushbell.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_HUSHBELL_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not Hush.available({}), "empty flags unavailable")
	check(Hush.objective({}).is_empty(), "empty flags no objective")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch4_hushbell.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Hush.objective(g.flags).is_empty(), "no objective before lift")
	g.dungeon._move(Hush.AT)
	check(Hush.prompt(g) == "", "not offered before lift")
	check(not g.nearby_prompt().contains("row of lanterns"), "no hushbell prompt before lift")
	g.flags.chests.append(Hush.LIFT)
	check(Hush.objective(g.flags).size() == 3, "objective after lift")
	check(g.nearby_prompt().contains("The row of lanterns"), "lantern prompt after lift")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Hush.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Listen to the Hushbell"), "listen prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Hush.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Hush.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Hush.done(g.flags), "reveal committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Hush.DONE) == 1, "reveal recorded once")
	check(Hush.objective(g.flags).is_empty(), "objective clears after reveal")
	check(g.nearby_prompt().contains("The Lantern Keeper"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Hush.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	for key in [Hush.DONE, Hush.LIFT]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Hush.INTRO.contains("Rings the other way"), "hushbell stillness")
	check(Hush.INTRO.contains("Cantor Lull"), "quiet chorus thread")
	check(Hush.INTRO.contains("Hushcap goes still"), "hushcap stillness")
	check(Hush.REVEAL.contains("half-full"), "half-full oil")
	check(Hush.REVEAL.contains("Alive, east"), "sedge alive and east")
	check(Hush.REVEAL.contains("expected for supper, not somebody gone"), "return expected not mourned")
	check(Hush.REVEAL.contains("Your Chorling has gone very still"), "chorling moment")
	check(Hush.REVEAL.contains("lights Sedge's lantern early"), "ends on a light")
	check(Hush.AGAIN.contains("expected, not mourned"), "again variant")
	for word in ["Listener", "XII", "Bell maker", "crack", "wall builder", "energy", "Court of Listeners", "caged", "Hollow Hand", "dead", "died", "memorial", "in memory", "never coming back", "gone for good"]:
		check(not Hush.INTRO.contains(word) and not Hush.REVEAL.contains(word) and not Hush.AGAIN.contains(word), "no mystery answer / no death implication: " + word)
	print("ch4 hushbell smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
