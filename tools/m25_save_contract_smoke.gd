extends SceneTree
## M25 release: actual Godot save contract, migration, corruption recovery,
## and synthetic fixture snapshots for independent offline verification.
const Store := preload("res://scripts/save_store.gd")
const Finale := preload("res://scripts/m24_finale.gd")

var save_path: String = ProjectSettings.globalize_path("user://m25_release_qa_live.json")
var fixtures_path: String = ProjectSettings.globalize_path("user://m25_release_qa_fixtures")

func fail(reason: String) -> void:
	push_error("M25_FAIL: " + reason)
	quit(1)

func _initialize() -> void:
	call_deferred("_run")

func snapshot(name: String, data: Dictionary) -> bool:
	if DirAccess.make_dir_recursive_absolute(fixtures_path) != OK:
		return false
	var path: String = fixtures_path + "/" + name + ".json"
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data, "  "))
	file.close()
	return true

func _run() -> void:
	var base: Dictionary = {"class": "bellstaff", "flags": {"coins": 13, "quests": {}},
		"level": 2, "xp": 4, "pos": [1.0, 2.0]}
	if not Store.valid(base):
		fail("minimal required-fields fixture")
		return
	var old: Dictionary = base.duplicate(true)
	old["class"] = "priest"
	old["flags"].erase("quests")
	if not Store.valid(old):
		fail("older supported class + absent optional flags")
		return
	for bad in [
		{"flags": {}}, {"class": "staff", "flags": {}, "level": 1, "xp": 0, "pos": [0, 1]},
		{"class": "bellstaff", "flags": {}, "level": INF, "xp": 0, "pos": [0, 1]},
		{"class": "bellstaff", "flags": {}, "level": 1.5, "xp": 0, "pos": [0, 1]},
	]:
		if Store.valid(bad):
			fail("malformed root accepted")
			return
	for patch in [
		{"quests": []}, {"quests": {"m24_lantern": {"n": -2, "done": false}}},
		{"bag": {"bark": -1}}, {"murmurs": ["bad"]}, {"roster": [null]},
		{"done": 4}, {"coins": NAN},
	]:
		var corrupt: Dictionary = base.duplicate(true)
		corrupt["flags"].merge(patch, true)
		if Store.valid(corrupt):
			fail("malformed nested state accepted: " + str(patch.keys()))
			return
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		if FileAccess.file_exists(save_path + suffix):
			DirAccess.remove_absolute(save_path + suffix)
	if not Store.write(save_path, base):
		fail("first save transaction")
		return
	var newer: Dictionary = base.duplicate(true)
	newer["level"] = 3
	newer["flags"]["coins"] = 21
	if not Store.write(save_path, newer) or int(Store.read(save_path).level) != 3:
		fail("second save transaction")
		return
	var invalid_primary: FileAccess = FileAccess.open(save_path, FileAccess.WRITE)
	invalid_primary.store_string(JSON.stringify({"class": "bellstaff", "level": 3,
		"xp": 4, "pos": [2, 3], "flags": {"quests": []}}))
	invalid_primary.close()
	if not Store.available(save_path) or int(Store.read(save_path).level) != 2:
		fail("nested-corruption fallback did not find backup")
		return
	if Store.write(save_path, {"class": "bellstaff", "flags": {"quests": []},
		"level": 1, "xp": 0, "pos": [1, 2]}):
		fail("invalid write incorrectly accepted")
		return
	if int(Store.read(save_path).level) != 2:
		fail("rejected write displaced recovery checkpoint")
		return
	# Simulate interruption after copying a valid primary to backup staging.
	# A corrupt primary and missing backup must still recover the previous checkpoint.
	if DirAccess.rename_absolute(save_path + ".bak", save_path + ".bak.tmp") != OK:
		fail("backup staging setup")
		return
	if not Store.available(save_path) or int(Store.read(save_path).level) != 2:
		fail("interrupted backup rotation not recovered")
		return
	var pending: FileAccess = FileAccess.open(save_path + ".tmp", FileAccess.WRITE)
	pending.store_string(JSON.stringify(newer))
	pending.close()
	if int(Store.read(save_path).level) != 2:
		fail("uncommitted new save superseded known-good backup")
		return
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game: Node = main.game
	game.save_path = save_path
	game.new_game("bellstaff")
	# Exercise actual pause-menu callbacks against an impossible destination.
	var hud: Node = game.hud
	var original_path: String = game.save_path
	game.save_path = save_path + ".missing-dir/checkpoint.json"
	var buttons: Array[Node] = hud.pause_menu.find_children("*", "Button", true, false)
	var save_button: Button
	var quit_button: Button
	for button in buttons:
		if button.text == "Save game":
			save_button = button
		elif button.text == "Save and quit":
			quit_button = button
	if save_button == null or quit_button == null:
		fail("manual save controls missing")
		return
	hud.set_paused(true)
	save_button.pressed.emit()
	if not hud.toast_label.text.begins_with("Save failed"):
		fail("manual save falsely reported success")
		return
	hud.set_paused(true)
	quit_button.pressed.emit()
	if not hud.toast_label.text.begins_with("Save failed"):
		fail("failed save and quit did not preserve journey")
		return
	game.save_path = original_path
	game.flags.look["field_wardrobe"] = {"head": "mistcap", "staff": "foxfire-staff"}
	game.flags.roster.append(game.record())
	game.save_game()
	var current: Dictionary = Store.read(save_path)
	if not Store.valid(current) or not current.flags.look.has("field_wardrobe") or not snapshot("current", current):
		fail("real current-save fixture failed")
		return
	# Older real save format: class migration, absent builds/party/options and
	# newer optional flags. The latest game should supply defaults.
	var legacy: Dictionary = current.duplicate(true)
	legacy["class"] = "priest"
	for id in ["party", "builds", "options"]:
		legacy.erase(id)
	for id in ["look", "dungeons", "community_tiers", "community_gatherings",
			"chorus_encounters", "regional_resonance", "quests"]:
		legacy["flags"].erase(id)
	if not Store.valid(legacy) or not snapshot("legacy", legacy):
		fail("representative legacy fixture rejected")
		return
	if not Store.write(save_path, legacy) or not game.load_game() or game.player.class_id != "bellstaff":
		fail("legacy player-class migration/load")
		return
	game.flags["done"] = true
	game.flags["chorus"] = true
	game.flags["sky"] = "tie"
	game.flags["quests"][Finale.FIRST] = {"n": 3, "done": true}
	game.flags["quests"][Finale.LAST] = {"n": 0, "done": true}
	game.save_game()
	var finale: Dictionary = Store.read(save_path)
	if not Store.valid(finale) or not Finale.complete(finale["flags"]) or not snapshot("m24_finale", finale):
		fail("M24 real save fixture")
		return
	if not game.load_game() or not Finale.complete(game.flags) or game.flags.sky != "tie":
		fail("M24 finale state/Cloudgrove choice lost after real load")
		return
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		if FileAccess.file_exists(save_path + suffix):
			DirAccess.remove_absolute(save_path + suffix)
	print("M25_SAVE_PASS: nested invalid inputs rejected, backup recovered, legacy migration, current/M24 real save/reload, three synthetic JSON fixtures")
	quit(0)
