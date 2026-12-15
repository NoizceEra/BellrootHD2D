extends SceneTree
## C04: Reject malformed data without overwriting a valid solo checkpoint.
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)

func _initialize() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2)
		return
	var path := folder.path_join("schema_boundary.json")
	var legacy := {"class": "knight", "level": 1, "xp": 0, "pos": [0, -2], "flags": {}}
	expect(Store.valid(legacy), "legacy calling with no optional fields remains valid")
	var good := {"class": "hammer", "level": 100, "xp": 4, "pos": [2, -3], "flags": {"bag": {"wood": 3}, "bank": {"silver": 2}}, "options": {"reduced_motion": true, "touch_hand": "left", "touch_size": "large", "touch_opacity": "soft"}}
	expect(Store.write(path, good), "level cap and access preferences save")
	var loaded := Store.read(path)
	expect(loaded.get("options", {}).get("touch_hand") == "left" and loaded.get("options", {}).get("reduced_motion") == true and loaded.get("level") == 100, "disk round trip preserves selection and level cap")
	var cases := [
		["unknown calling", "class", "", "invented"],
		["level zero", "level", "", 0],
		["above level cap", "level", "", 101],
		["fractional XP", "xp", "", 0.5],
		["malformed coordinates", "pos", "", [1, "2"]],
		["negative inventory", "flags", "bag", {"wood": -1}],
		["fractional bank quantity", "flags", "bank", {"silver": 1.5}],
		["nonboolean motion preference", "options", "reduced_motion", "true"],
		["unknown touch size", "options", "touch_size", "huge"],
	]
	var prior_hash := FileAccess.get_sha256(path)
	for entry in cases:
		var candidate := good.duplicate(true)
		if entry[2] == "":
			candidate[entry[1]] = entry[3]
		else:
			candidate[entry[1]][entry[2]] = entry[3]
		expect(not Store.write(path, candidate), "reject " + str(entry[0]))
	expect(not prior_hash.is_empty() and FileAccess.get_sha256(path) == prior_hash and Store.read(path).get("flags", {}).get("bag", {}).get("wood") == 3, "invalid writes never replace the good checkpoint")
	print("C04_SAVE_SCHEMA checks=", checks, " failures=", failures)
	quit(0 if failures == 0 else 1)
