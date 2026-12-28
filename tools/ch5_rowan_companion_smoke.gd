extends SceneTree
## Chapter V companion beat (backlog #43): gated on Court proof,
## intro writes no state, commit transactional, idempotent, no
## reward, legacy loads, goodbye AND hello, Rowan person-first
## with his own reason, Chorling present, ends on a light, no
## mystery answered, prompt clear of Court/fox_scout sites.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/ch5_rowan_companion_smoke.gd
const Main = preload("res://main.tscn")
const Rowan = preload("res://scripts/plains_rowan_companion.gd")
const Court = preload("res://scripts/plains_court_proof.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("CH5_ROWAN_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	check(not Rowan.available({}), "empty flags unavailable")
	check(Rowan.objective({}).is_empty(), "empty flags no objective")
	check(not Rowan.available({"chests": ["plains_waystation_lantern_seen"]}), "waystation alone not enough")
	check(Rowan.available({"chests": [Rowan.GATE]}), "court proof gate available")
	check(Rowan.AT.distance_to(Court.AT) > Rowan.RADIUS + Court.RADIUS, "clear of court prompt radius")
	check(Rowan.AT.distance_to(Court.AT) > Rowan.AGAIN_RADIUS + Court.AGAIN_RADIUS, "clear of court again radius")
	check(Rowan.AT.distance_to(Vector3(1286, 0, 406)) > Rowan.RADIUS + 1.8, "clear of fox_scout radius")
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	var g = main.game
	g.save_path = folder.path_join("ch5_rowan.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")
	var coins: int = int(g.flags.coins)
	g.dungeon._move(Rowan.AT)
	check(Rowan.prompt(g) == "", "not offered before gate")
	check(not Rowan.interact(g), "interact refused before gate")
	g.flags.chests.append(Court.GATE)
	g.flags.chests.append(Rowan.GATE)
	check(Rowan.objective(g.flags).size() == 3, "objective after gate")
	check(Rowan.objective(g.flags)[0] == "Goodbye and Hello", "objective title")
	check(g.nearby_prompt().contains("Rowan's pack is on"), "rowan prompt after gate")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Rowan.done(g.flags), "intro writes no state")
	check(g.nearby_prompt().contains("Hear Rowan out"), "hear prompt after intro")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Rowan.done(g.flags), "rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Rowan.DONE in saved.flags.chests, "prior save intact")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Rowan.done(g.flags), "beat committed")
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Rowan.DONE) == 1, "recorded once")
	check(Rowan.objective(g.flags).is_empty(), "objective clears")
	check(g.nearby_prompt().contains("East, then"), "reread prompt")
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Rowan.DONE) == 1, "idempotent re-interact")
	check(int(g.flags.coins) == coins, "no coin reward")
	# Court again-prompt still reachable at its own site, unshadowed.
	g.dungeon._move(Court.AT)
	check(g.nearby_prompt().contains("Road's quiet"), "court again prompt unshadowed")
	for key in [Rowan.DONE, Rowan.GATE, Court.GATE]:
		g.flags.chests.erase(key)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Rowan.INTRO.contains("pack already on"), "goodbye staged")
	check(Rowan.INTRO.contains("Chorling"), "chorling in intro")
	check(Rowan.MAIN.contains("Goodbye first"), "goodbye said")
	check(Rowan.MAIN.contains("Goodbye, post"), "goodbye to the post")
	check(Rowan.MAIN.contains("next one honest"), "bell handed to next watcher")
	check(Rowan.MAIN.contains("stay") and Rowan.MAIN.contains("watch lantern, that stays lit"), "lantern left lit")
	check(Rowan.MAIN.contains("\"Hello,\" he says"), "hello said")
	check(Rowan.MAIN.contains("it's mine, not the Court's"), "own reason, person first")
	check(Rowan.MAIN.contains("a road is a promise"), "sedge teaching")
	check(Rowan.MAIN.contains("walk one promise to its end"), "his own want")
	check(Rowan.MAIN.contains("guard your road eastward"), "guards hero eastward")
	check(Rowan.MAIN.contains("toward Sedge"), "toward sedge")
	check(Rowan.MAIN.contains("though he'd box my ears") and Rowan.MAIN.contains("His goes east.") and Rowan.MAIN.contains("when we find him I intend to ask him why he"), "Sedge pronouns match Wren and lantern note")
	check(not Rowan.MAIN.contains("though she'd") and not Rowan.MAIN.contains("Hers goes east") and not Rowan.MAIN.contains("find her"), "no conflicting pronouns")
	check(Rowan.main_text(g.flags) == Rowan.MAIN and Rowan.again_text(g.flags) == Rowan.AGAIN, "pre-finale companion unchanged apart from pronouns")
	check(Rowan.MAIN.contains("Party of two"), "party of two")
	check(Rowan.MAIN.contains("Plus management"), "plus chorling")
	check(Rowan.MAIN.contains("bows to the Chorling first"), "chorling moment")
	check(Rowan.MAIN.contains("lights it"), "ends on a light")
	check(Rowan.MAIN.contains("For being seen by"), "light motif")
	check(Rowan.AGAIN.contains("whoever's listening"), "again variant, mystery open")
	for word in ["the Listener is", "Listener's name", "XII made", "energy source", "caged", "Bell maker", "wall builder", "the foxes did", "the owls did", "joins your party", "recruited"]:
		check(not Rowan.INTRO.contains(word) and not Rowan.MAIN.contains(word) and not Rowan.AGAIN.contains(word), "no mystery answer: " + word)
	print("ch5 rowan companion smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
