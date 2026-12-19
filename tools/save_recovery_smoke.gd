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
    # Checksum depth: legacy (no _checksum) loads, write stamps + read strips,
    # floats round-trip, a tampered-but-shape-valid primary recovers the
    # backup, and that tampered primary never poisons the backup on rotation.
    var cpath := ProjectSettings.globalize_path("user://bellroot_save_checksum_smoke.json")
    for suffix in ["", ".tmp", ".bak", ".bak.tmp"]:
        if FileAccess.file_exists(cpath + suffix):
            DirAccess.remove_absolute(cpath + suffix)
    var legacy := FileAccess.open(cpath, FileAccess.WRITE)
    legacy.store_string(JSON.stringify(base))
    legacy.close()
    if int(Store.read(cpath).level) != 2 or Store.read(cpath).has("_checksum"):
        push_error("SAVE_FAIL legacy save without checksum did not load")
        quit(1)
        return
    var floaty := {"class": "bow", "flags": {"coins": 21.0}, "level": 3, "xp": 4, "pos": [1.23456789, -2.5], "options": {"volume": 0.1234567}}
    if not Store.write(cpath, floaty) or floaty.has("_checksum"):
        push_error("SAVE_FAIL float checkpoint write or caller mutation")
        quit(1)
        return
    var loaded := Store.read(cpath)
    if not FileAccess.get_file_as_string(cpath).contains("_checksum") or loaded.has("_checksum") or int(loaded.level) != 3 or absf(float(loaded.pos[0]) - 1.23456789) > 0.000001 or absf(float(loaded.options.volume) - 0.1234567) > 0.000001:
        push_error("SAVE_FAIL checksum stamp/strip or float round-trip")
        quit(1)
        return
    var newest := {"class": "hammer", "flags": {"coins": 30}, "level": 4, "xp": 9, "pos": [5, 6]}
    if not Store.write(cpath, newest):
        push_error("SAVE_FAIL newest checkpoint")
        quit(1)
        return
    var tampered: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(cpath))
    tampered.flags.coins = 999
    var tamper_file := FileAccess.open(cpath, FileAccess.WRITE)
    tamper_file.store_string(JSON.stringify(tampered))
    tamper_file.close()
    if not Store.available(cpath) or int(Store.read(cpath).level) != 3 or int(Store.read(cpath).flags.coins) != 21:
        push_error("SAVE_FAIL tampered primary did not recover backup")
        quit(1)
        return
    var after := {"class": "hammer", "flags": {"coins": 40}, "level": 5, "xp": 12, "pos": [7, 8]}
    if not Store.write(cpath, after) or int(Store.read(cpath).level) != 5:
        push_error("SAVE_FAIL write over tampered primary")
        quit(1)
        return
    var backup: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(cpath + ".bak"))
    if int(backup.level) != 3 or int(backup.flags.coins) != 21:
        push_error("SAVE_FAIL tampered primary poisoned backup")
        quit(1)
        return
    var corrupt2 := FileAccess.open(cpath, FileAccess.WRITE)
    corrupt2.store_string("{ interruption")
    corrupt2.close()
    if int(Store.read(cpath).level) != 3:
        push_error("SAVE_FAIL backup lost after tamper rotation")
        quit(1)
        return
    for suffix in ["", ".tmp", ".bak", ".bak.tmp"]:
        if FileAccess.file_exists(cpath + suffix):
            DirAccess.remove_absolute(cpath + suffix)
    for suffix in ["", ".tmp", ".bak", ".bak.tmp"]:
        if FileAccess.file_exists(path + suffix):
            DirAccess.remove_absolute(path + suffix)
    print("SAVE_PASS: round trip, backup, interrupted-write fallback, invalid payload refusal, legacy load, checksum tamper recovery, no backup poisoning, float round-trip")
    quit(0)
