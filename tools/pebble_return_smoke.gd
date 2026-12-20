extends SceneTree
## Pebble hatchling return (Ch I -> II bridge): locked before rain, find at
## the mill pond, return at the garden wall gate, transactional saves, no
## duplicate keys, legacy save without the keys still loads.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . --script res://tools/pebble_return_smoke.gd
const Main = preload("res://main.tscn")
const Pebble = preload("res://scripts/pebble_return.gd")
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PEBBLE_FAIL " + label)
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
	g.save_path = folder.path_join("pebble.json")
	g.new_game("bellstaff")
	g.started = true
	check(g.save_game(), "initial save")

	# Locked before the rain returns.
	check(Pebble.stage(g.flags) == "locked", "locked before rain")
	check(Pebble.objective(g.flags).is_empty(), "no objective before rain")
	g.dungeon._move(Pebble.HATCHLING_AT)
	check(g.nearby_prompt() == "" or not g.nearby_prompt().contains("wet grass"), "no hatchling prompt before rain")
	check(not Pebble.interact(g), "interact refused before rain")
	check(not Pebble.FOUND in g.flags.chests, "no found key before rain")

	# Rain returned: the beat unlocks at the pond.
	g.flags.done = true
	check(Pebble.stage(g.flags) == "find", "find stage after rain")
	check(Pebble.objective(g.flags)[2] == Pebble.HATCHLING_AT, "objective points to pond")
	check(g.nearby_prompt().contains("wet grass"), "hatchling prompt after rain")

	# Save fault rolls the find back; retry commits it durably.
	check(g.save_game(), "pre-find checkpoint")
	check(DirAccess.make_dir_absolute(g.save_path + ".tmp") == OK, "inject save fault")
	g.interact()
	g.hud.dialog_panel.hide()
	check(not Pebble.FOUND in g.flags.chests, "find rolled back on save fault")
	var saved = Store.read(g.save_path)
	check(saved is Dictionary and not Pebble.FOUND in saved.flags.chests, "prior save intact after fault")
	check(DirAccess.remove_absolute(g.save_path + ".tmp") == OK, "remove save fault")
	g.interact()
	check(Pebble.FOUND in g.flags.chests, "found committed on retry")
	check(g.hud.dialog_panel.visible, "find dialogue shown")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Pebble.FOUND in saved.flags.chests, "found durable in save")
	check(Pebble.stage(g.flags) == "return", "return stage after find")
	check(Pebble.objective(g.flags)[2] == Pebble.GATE_AT, "objective points to gate")

	# Again-line at the pond, no duplicate key.
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Pebble.FOUND) == 1, "no duplicate found key")

	# Return at the garden wall gate.
	g.dungeon._move(Pebble.GATE_AT)
	check(g.nearby_prompt().contains("Bring Pebble"), "gate prompt")
	g.interact()
	check(Pebble.RETURNED in g.flags.chests, "returned committed")
	check(Pebble.stage(g.flags) == "returned", "returned stage")
	g.hud.dialog_panel.hide()
	saved = Store.read(g.save_path)
	check(saved is Dictionary and Pebble.RETURNED in saved.flags.chests, "returned durable in save")
	var onward: Array = Pebble.objective(g.flags)
	check(onward.size() == 3 and str(onward[0]).contains("Willowmere"), "objective switches to Willowmere pointer")

	# Repeat visit: again-line only, no duplicates, no rewards.
	var coins: int = int(g.flags.coins)
	g.interact()
	g.hud.dialog_panel.hide()
	check(g.flags.chests.count(Pebble.RETURNED) == 1, "no duplicate returned key")
	check(int(g.flags.coins) == coins, "no coin reward")

	# quest_info surfaces Pebble after the lantern crossing, then releases.
	g.flags.chests.erase(Pebble.FOUND)
	g.flags.chests.erase(Pebble.RETURNED)
	g.flags.chorus = true
	g.flags.bells_restored = ["fogwarden", "rimewarden", "stormwarden"]
	g.flags.quests["m24_lantern"] = {"n": 0, "done": true}
	check(str(g.quest_info()[0]).contains("Garden Wall"), "quest_info points to Pebble after M24")
	g.flags.chests.append(Pebble.FOUND)
	g.flags.chests.append(Pebble.RETURNED)
	check(not str(g.quest_info()[0]).contains("Garden Wall"), "quest_info releases after return")

	# Legacy save without the keys loads and validates.
	g.flags.chests.erase(Pebble.FOUND)
	g.flags.chests.erase(Pebble.RETURNED)
	check(g.save_game(), "legacy-shaped save writes")
	check(g.load_game(), "legacy-shaped save loads")
	check(Pebble.stage(g.flags) == "find", "beat available on legacy save after rain")

	print("pebble return smoke: %d checks, failures: %d" % [checks, failures])
	main.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
