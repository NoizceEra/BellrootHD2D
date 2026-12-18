extends SceneTree
## Chapter V waystation lantern (backlog #40, V-04): gated on
## survey note + Windgrass courier/owl records, intro writes no
## state, note commit transactional, idempotent, no reward,
## legacy loads, Sedge alive east, ends on light, no mystery.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch5_waystation_lantern_smoke.gd
const Main = preload("res://main.tscn")
const Way = preload("res://scripts/plains_waystation_lantern.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_WAYSTATION_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not Way.available({}), "empty flags unavailable")
	check(Way.objective({}).is_empty(), "empty flags no objective")
	check(not Way.available({"chests": [Way.SURVEY]}), "survey alone unavailable")
	check(not Way.available({"chests": [Way.SURVEY], "underroot_windgrass": {"schema": 1, "records": ["courier"]}}), "one record unavailable")
	check(Way.available({"chests": [Way.SURVEY], "underroot_windgrass": {"schema": 1, "records": ["courier", "owl_watch"]}}), "courier+owl available")
	check(Way.records({"underroot_windgrass": "bogus"}) == 0, "bogus records safe")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch5_waystation.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	g.dungeon._move(Way.AT)
	check(Way.prompt(g) == "", "not offered before gate")
	g.flags.chests.append(Way.SURVEY)
	g.flags["underroot_windgrass"] = {"schema": 1, "records": ["courier", "owl_watch"]}
	check(Way.objective(g.flags).size() == 3, "objective after gate")
	check(g.nearby_prompt().contains("Sedge's lantern"), "shrine prompt after gate")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Way.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Read Sedge's note"), "note prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Way.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Way.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Way.done(g.flags), "note committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Way.DONE) == 1, "recorded once")
	check(Way.objective(g.flags).is_empty(), "objective clears")
	check(g.nearby_prompt().contains("Still lit"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Way.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	for key in [Way.DONE, Way.SURVEY]:
		g.flags.chests.erase(key)
	g.flags.erase("underroot_windgrass")
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Way.INTRO.contains("still lit"), "lantern still lit")
	check(Way.INTRO.contains("road-friends"), "chorlings circle")
	check(Way.NOTE.contains("Out, not down"), "sedge out not down")
	check(Way.NOTE.contains("half-full is how he likes it"), "half-full oil")
	check(Way.NOTE.contains("does not go out"), "ends on a light")
	check(Way.AGAIN.contains("The road held"), "again variant")
	for word in ["Listener", "XII", "Court of Listeners", "energy source", "caged", "Bell maker", "wall builder", "Sedge is dead", "farewell forever"]:
		check(not Way.INTRO.contains(word) and not Way.NOTE.contains(word) and not Way.AGAIN.contains(word), "no mystery answer: " + word)
	print("ch5 waystation lantern smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
