extends SceneTree
## Chapter IV survey note (backlog #38): gated on the chalk hand,
## intro writes no state, reveal commit, Hushbell-aware variant,
## transactional save, idempotent re-interact, no reward, legacy
## loads, Sedge went out not down, no mystery answered.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch4_survey_note_smoke.gd
const Main = preload("res://main.tscn")
const Note = preload("res://scripts/underroot_survey_note.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH4_SURVEY_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not Note.available({}), "empty flags unavailable")
	check(Note.objective({}).is_empty(), "empty flags no objective")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch4_survey.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Note.objective(g.flags).is_empty(), "no objective before chalk hand")
	check(not Note.reveal_line(g.flags).contains("housekeeping"), "no hushbell note without hushbell")
	g.flags.chests.append(Note.HUSHBELL)
	check(Note.reveal_line(g.flags).contains("out, not gone"), "hushbell-aware variant")
	g.dungeon._move(Note.AT)
	check(Note.prompt(g) == "", "not offered before chalk hand")
	check(not g.nearby_prompt().contains("survey marker"), "no marker prompt before chalk hand")
	g.flags.chests.append(Note.CHALK)
	check(Note.objective(g.flags).size() == 3, "objective after chalk hand")
	check(g.nearby_prompt().contains("The survey marker"), "marker prompt after chalk hand")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Note.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Sedge's survey note"), "note prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Note.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Note.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Note.done(g.flags), "reveal committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Note.DONE) == 1, "reveal recorded once")
	check(Note.objective(g.flags).is_empty(), "objective clears after reveal")
	check(g.nearby_prompt().contains("Out, not down"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Note.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	for key in [Note.DONE, Note.CHALK, Note.HUSHBELL]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Note.INTRO.contains("Not down. Out."), "note staged")
	check(Note.INTRO.contains("Your Chorling sniffs the paper"), "chorling moment")
	check(Note.REVEAL.contains("Sedge surveyed out"), "sedge went out")
	check(Note.REVEAL.contains("Great Plains"), "eastward toward plains")
	check(Note.REVEAL.contains("A route is a promise"), "route promise foreshadow")
	check(Note.REVEAL.contains("Chose the road"), "alive and chose")
	check(Note.REVEAL.contains("marker lantern"), "ends on a light")
	check(Note.AGAIN.contains("Out, not down"), "again variant")
	for word in ["Listener", "XII", "Court of Listeners", "energy", "Hollow Hand made", "the rats did", "the owls did", "the salamanders did", "caged", "Bell maker", "wall builder"]:
		check(not Note.INTRO.contains(word) and not Note.REVEAL.contains(word) and not Note.AGAIN.contains(word), "no mystery answer: " + word)
	print("ch4 survey note smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
