extends SceneTree
const Store = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)
func raw(path: String, value: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(value)
	file.close()
func _initialize() -> void:
	var folder := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder) or not OS.get_environment("BELLROOT_WORLD_URL").is_empty():
		quit(2)
		return
	var path := folder.path_join("rotation.json")
	var old := {"class":"hammer","flags":{"coins":13},"level":2,"xp":4,"pos":[1,2]}
	var newer := {"class":"bow","flags":{"coins":21},"level":3,"xp":8,"pos":[3,4]}
	raw(path + ".tmp", JSON.stringify(newer))
	check(Store.read(path).is_empty(), "uncommitted temp is never loaded")
	raw(path + ".bak.tmp", JSON.stringify(old))
	check(Store.read(path).get("level") == 2, "recover interrupted backup rotation")
	raw(path + ".bak", JSON.stringify(newer))
	check(Store.read(path).get("level") == 3, "valid backup precedes staging backup")
	raw(path, "{broken")
	check(Store.read(path).get("level") == 3, "corrupt primary preserves backup")
	var invalid := newer.duplicate(true)
	invalid.flags.coins = -1
	check(not Store.write(path, invalid), "reject invalid replacement")
	check(Store.read(path).get("level") == 3, "invalid replacement preserves progress")
	check(Store.write(path, old), "legacy optional fields accepted")
	check(Store.read(path).get("flags", {}).get("coins") == 13, "legacy progress retained")
	check(Store.write(path, newer), "next checkpoint commits")
	check(Store.read(path).get("level") == 3, "primary takes precedence")
	raw(path + ".tmp", JSON.stringify(old))
	check(Store.read(path).get("level") == 3, "stale temporary write cannot mask valid primary")
	raw(path, "{broken again")
	check(Store.read(path).get("level") == 2, "rotation preserves last valid primary")
	print("C04_SAVE_ROTATION checks=", checks, " failures=", failures)
	quit(0 if failures == 0 else 1)