extends SceneTree
const Store := preload("res://scripts/save_store.gd")

func _initialize() -> void:
    var path := ProjectSettings.globalize_path("user://bellroot_m15_save_store_smoke.json")
    for suffix in ["", ".tmp", ".bak", ".bak.tmp"]:
        if FileAccess.file_exists(path + suffix):
            DirAccess.remove_absolute(path + suffix)
    var base := {"class": "bellstaff", "flags": {"coins": 13}, "level": 2, "xp": 0, "pos": [1, 2]}
    if not Store.write(path, base) or not Store.available(path) or int(Store.read(path).level) != 2:
        push_error("SAVE_FAIL first checkpoint")
        quit(1)
        return
    var newer := {"class": "bow", "flags": {"coins": 21}, "level": 3, "xp": 4, "pos": [3, 4]}
    if not Store.write(path, newer) or int(Store.read(path).level) != 3:
        push_error("SAVE_FAIL newer checkpoint")
        quit(1)
        return
    if not FileAccess.file_exists(path + ".bak"):
        push_error("SAVE_FAIL backup never created")
        quit(1)
        return
    var corrupt := FileAccess.open(path, FileAccess.WRITE)
    corrupt.store_string("{ interruption")
    corrupt.close()
    if not Store.available(path) or int(Store.read(path).level) != 2:
        push_error("SAVE_FAIL recovery did not restore prior checkpoint")
        quit(1)
        return
    for invalid in [{"class": "bellstaff", "flags": {}, "level": null, "xp": 0, "pos": [1, 2]}, {"class": "bellstaff", "flags": {}, "level": 2, "xp": {}, "pos": [1, 2]}, {"class": "bellstaff", "flags": {}, "level": 2, "xp": 0, "pos": ["bad", null]}]:
        if Store.valid(invalid) or Store.write(path, invalid):
            push_error("SAVE_FAIL invalid numeric field accepted")
            quit(1)
            return
    if Store.write(path, {"flags": {}}):
        push_error("SAVE_FAIL incomplete save accepted")
        quit(1)
        return
    for suffix in ["", ".tmp", ".bak", ".bak.tmp"]:
        if FileAccess.file_exists(path + suffix):
            DirAccess.remove_absolute(path + suffix)
    print("SAVE_PASS: round trip, backup, interrupted-write fallback, invalid payload refusal")
    quit(0)
