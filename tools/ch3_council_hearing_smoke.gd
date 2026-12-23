extends SceneTree
## Chapter III council hearing (backlog #28, bible III-05): gated on
## Talla's petition, evidence names only what the save did, speak either
## side with the same decision + cosmetic echo, transactional save,
## reread, no reward/objective, legacy loads, no mystery answered.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch3_council_hearing_smoke.gd
const Main = preload("res://main.tscn")
const Hearing = preload("res://scripts/lebellia_hearing.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH3_HEARING_FAIL " + label)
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
	g.save_path = folder.path_join("ch3_hearing.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Hearing.objective(g.flags).is_empty(), "no objective")
	check(Hearing.evidence(g.flags).is_empty(), "empty evidence on fresh save")
	check(Hearing.evidence_line(g.flags).contains("Listening first"), "honest empty evidence")
	g.dungeon._move(Hearing.ONE_AT)
	check(Hearing.prompt(g) == "", "not offered before petition")
	check(not g.nearby_prompt().contains("council hearing"), "no hearing prompt before petition")
	g.flags.chests.append(Hearing.PETITION)
	g.flags.chests.append("lebellia_road_counts") # main-quest legwork before the hearing
	g.flags.testimonies = ["lebellia_charter", "lebellia_council", "lebellia_records"]
	g.flags.chests.append("willowmere_kettle_wait")
	g.flags.chests.append("cloudgrove_stuck_skyway")
	g.flags.chests.append("witness_amber_fields_spoken")
	g.flags.chests.append("witness_glasswater_spoken")
	g.flags.chorus = true
	g.flags.sky = "tie"
	var ev := Hearing.evidence(g.flags)
	check(ev.size() == 5, "five evidence lines from this save: %d" % ev.size())
	check(Hearing.evidence_line(g.flags).contains("counting different days"), "evidence framing")
	check(g.nearby_prompt().contains("The council hearing"), "hearing prompt after petition")
	g.interact()
	g.hud.dialog_panel.hide()
	check(Hearing.spoke(g.flags) == "", "calling to order writes no state")
	check(g.nearby_prompt().contains("Speak for one calendar"), "one-calendar lectern prompt")
	g.dungeon._move(Hearing.MANY_AT)
	check(g.nearby_prompt().contains("Speak for many calendars"), "many-calendars lectern prompt")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(Hearing.spoke(g.flags) == "", "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Hearing.SPOKE_MANY in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Hearing.spoke(g.flags) == "many", "spoke for many committed")
	g.hud.dialog_panel.hide()
	check(g.nearby_prompt().contains("The hearing record"), "reread prompt at spoken lectern")
	g.interact()
	g.hud.dialog_panel.hide()
	g.dungeon._move(Hearing.ONE_AT)
	check(Hearing.prompt(g) == "", "no second speech at other lectern")
	check(int(g.flags.coins) == coins, "no coin reward")
	# Other side, same decision: reset and speak for one calendar.
	g.flags.chests.erase(Hearing.SPOKE_MANY)
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.nearby_prompt().contains("Speak for one calendar"), "one lectern after reset")
	g.interact()
	check(Hearing.spoke(g.flags) == "one", "spoke for one committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Hearing.SPOKE_ONE) == 1, "no duplicate key")
	for key in [Hearing.PETITION, Hearing.SPOKE_ONE, "willowmere_kettle_wait", "cloudgrove_stuck_skyway", "witness_amber_fields_spoken", "witness_glasswater_spoken"]:
		g.flags.chests.erase(key)
	g.flags.chorus = false
	g.flags.sky = ""
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Hearing.OPEN_LINE.contains("deserves a good answer, not a loud one"), "petition respected")
	check(Hearing.DECISION.contains("The charter stays open"), "Bellin decides charter open")
	check(Hearing.DECISION.contains("Cooperation is a promise, not a rule"), "chapter lesson")
	check(Hearing.DECISION.contains("better gate notices"), "Talla answered with road-keeping")
	check(Hearing.DECISION.contains("hearing-room lanterns"), "ends on a light")
	check(Hearing.ECHO_ONE.contains("single peg"), "one-side cosmetic echo")
	check(Hearing.ECHO_MANY.contains("three different calendars"), "many-side cosmetic echo")
	for word in ["Listener", "XII", "Bell maker", "crack", "wall builder", "energy", "Court of Listeners"]:
		check(not Hearing.OPEN_LINE.contains(word) and not Hearing.DECISION.contains(word), "no mystery/cabal answer: " + word)
	print("ch3 council hearing smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
