extends SceneTree
## Chapter III Northwatch lower-road opening (backlog #32): gated on
## the council hearing (either spoke variant), gate notices + both
## calendars posted, lanterns answering down the road, transactional
## save, idempotent re-interact, no reward, legacy loads, no mystery
## answered, Underroot route gate untouched.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch3_northwatch_smoke.gd
const Main = preload("res://main.tscn")
const Northwatch = preload("res://scripts/lebellia_northwatch.gd")
const NorthwatchProps = preload("res://scripts/lebellia_northwatch_props.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH3_NORTHWATCH_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	# Empty-flags safety before any game exists.
	check(not Northwatch.available({}), "empty flags unavailable")
	check(not Northwatch.done({}), "empty flags not done")
	check(Northwatch.objective({}).is_empty(), "empty flags no objective")
	check(Northwatch.opened_line({}).contains("lanterns down the road answer"), "empty flags opened line safe")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch3_northwatch.json")
	g.new_game("bellstaff")
	g.flags.chests.append("underroot_test_road_open") # beat order: story_chain_smoke
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	check(Northwatch.objective(g.flags).is_empty(), "no objective before hearing")
	g.dungeon._move(Northwatch.AT)
	check(Northwatch.prompt(g) == "", "not offered before hearing")
	check(not g.nearby_prompt().contains("lower-road"), "no gate prompt before hearing")
	check(not Northwatch.interact(g), "interact refused before hearing")
	# Spoke-many variant drives the full two-step opening.
	g.flags.chests.append(Northwatch.HEARING_MANY)
	check(Northwatch.objective(g.flags).size() == 3, "objective after hearing (many)")
	check(g.nearby_prompt().contains("The Northwatch lower-road gate"), "gate prompt after hearing")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Northwatch.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Open the lower road"), "opening prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Northwatch.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Northwatch.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Northwatch.done(g.flags), "road opening committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Northwatch.DONE) == 1, "opening recorded once")
	check(Northwatch.objective(g.flags).is_empty(), "objective clears after opening")
	check(g.nearby_prompt().contains("Road-keeper Pell"), "again prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Northwatch.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	# Spoke-one variant: same road, cosmetic echo only.
	check(Northwatch.opened_line({"chests": [Northwatch.HEARING_ONE]}).contains("one tidy column"), "spoke-one echo")
	check(Northwatch.opened_line({"chests": [Northwatch.HEARING_MANY]}).contains("three untidy columns"), "spoke-many echo")
	check(Northwatch.available({"chests": [Northwatch.HEARING_ONE]}), "spoke-one available")
	check(Northwatch.objective({"chests": [Northwatch.HEARING_ONE]}).size() == 3, "spoke-one objective")
	for key in [Northwatch.DONE, Northwatch.HEARING_MANY]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Northwatch.INTRO.contains("Both calendars, side by side"), "gate notices both calendars")
	check(Northwatch.INTRO.contains("Talla wrote the notices herself"), "petition welcome callback")
	check(Northwatch.opened_line(g.flags).contains("lanterns down the road answer each other"), "lanterns answering")
	check(Northwatch.opened_line(g.flags).contains("The road is open"), "chapter ending image")
	check(Northwatch.opened_line(g.flags).contains("deserve it"), "ends on a light")
	check(Northwatch.AGAIN.contains("Same size"), "again variant")
	for word in ["Listener", "XII", "Bell maker", "crack", "wall builder", "energy", "Court of Listeners", "caged", "underroot_route"]:
		check(not Northwatch.INTRO.contains(word) and not Northwatch.opened_line(g.flags).contains(word) and not Northwatch.AGAIN.contains(word), "no mystery/cabal answer: " + word)
	# Foundry kit placement: all 12 props planned, kinds match the
	# manifest, prompt/door points and ring-road centre kept clear.
	var man: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/models/northwatch/MANIFEST.json"))
	var kinds: Array = []
	for row in NorthwatchProps.PLAN:
		kinds.append(row[0])
		var at := Vector2(row[1], row[2])
		check(at.distance_to(Vector2(-31, -52)) > 2.2, "prop clear of gate prompt: " + row[0])
		check(at.distance_to(Vector2(-27, -55.6)) > 2.2, "prop clear of observatory door: " + row[0])
		check(absf(at.y + 52.0) > 2.0, "prop off ring-road centre: " + row[0])
	check(kinds.size() == 12, "northwatch plan places 12 props")
	for prop in man.get("props", []):
		check(prop.id in kinds, "manifest prop placed: " + prop.id)
	print("ch3 northwatch smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
