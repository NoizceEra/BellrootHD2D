extends SceneTree
## Chapter IV UNAA-XII wakes (backlog #41): gated on Hob, intro
## writes no state, heard commit, Hushbell-aware variant,
## transactional save, idempotent re-interact, no reward, legacy
## loads, gentle/precise/curious, no mystery answered.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch4_unaa_wakes_smoke.gd
const Main = preload("res://main.tscn")
const Unaa = preload("res://scripts/underroot_unaa_wakes.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_UNAA_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not Unaa.available({}), "empty flags unavailable")
	check(Unaa.objective({}).is_empty(), "empty flags no objective")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch4_unaa.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Unaa.objective(g.flags).is_empty(), "no objective before Hob")
	check(not Unaa.heard_line(g.flags).contains("equal care"), "no hushbell note without hushbell")
	g.flags.chests.append(Unaa.HUSHBELL)
	check(Unaa.heard_line(g.flags).contains("kept by tending"), "hushbell-aware variant")
	g.dungeon._move(Unaa.AT)
	check(Unaa.prompt(g) == "", "not offered before Hob")
	check(not g.nearby_prompt().contains("listening grille"), "no grille prompt before Hob")
	g.flags.chests.append(Unaa.GATE)
	check(Unaa.objective(g.flags).size() == 3, "objective after Hob")
	check(g.nearby_prompt().contains("listening grille"), "grille prompt after Hob")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Unaa.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Listen to the answer"), "listen prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Unaa.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Unaa.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Unaa.done(g.flags), "heard committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Unaa.DONE) == 1, "heard recorded once")
	check(Unaa.objective(g.flags).is_empty(), "objective clears after heard")
	check(g.nearby_prompt().contains("Shall we continue?"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Unaa.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	for key in [Unaa.DONE, Unaa.GATE, Unaa.HUSHBELL]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Unaa.INTRO.contains("listening grille"), "grille staged")
	check(Unaa.INTRO.contains("Your Chorling"), "chorling moment")
	check(Unaa.INTRO.contains("listen before acting"), "hero listens first")
	check(Unaa.HEARD.contains("Observation preserved"), "canon line preserved")
	check(Unaa.HEARD.contains("Interpretation unresolved"), "canon line unresolved")
	check(Unaa.HEARD.contains("Shall we continue?"), "canon line continue")
	check(Unaa.HEARD.contains("Preserve first"), "chapter lesson")
	check(Unaa.HEARD.contains("A light answering a light"), "ends on a light")
	check(Unaa.AGAIN.contains("We continue"), "again variant")
	for word in ["Court of Listeners", "the Hollow Hand is", "Hob chalked", "the rats did", "the owls did", "the salamanders did", "springs are the answer", "machines are the answer", "XII means", "built by the"]:
		check(not Unaa.INTRO.contains(word) and not Unaa.HEARD.contains(word) and not Unaa.AGAIN.contains(word), "no mystery answer: " + word)
	print("ch4 unaa wakes smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
