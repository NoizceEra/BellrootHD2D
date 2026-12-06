extends RefCounted
## Safe JSON save transaction. A valid previous save remains recoverable if a
## browser tab is closed between replacing the primary file and final rename.
## No network, multiplayer or account storage: user:// and IndexedDB only.

static func valid(data: Variant) -> bool:
    if not data is Dictionary:
        return false
    for key in ["class", "flags", "level", "xp", "pos"]:
        if not data.has(key):
            return false
    if not data["class"] is String or str(data["class"]).is_empty() or not data["flags"] is Dictionary:
        return false
    if not data["level"] is int and not data["level"] is float:
        return false
    if not data["xp"] is int and not data["xp"] is float:
        return false
    if int(data["level"]) < 1 or int(data["xp"]) < 0:
        return false
    if not data["pos"] is Array or (data["pos"] as Array).size() != 2:
        return false
    for coord in data["pos"]:
        if not coord is int and not coord is float:
            return false
        if not is_finite(float(coord)):
            return false
    return true

static func _parse(path: String) -> Variant:
    if not FileAccess.file_exists(path):
        return null
    var parser := JSON.new()
    if parser.parse(FileAccess.get_file_as_string(path)) != OK:
        return null
    return parser.get_data()

static func available(path: String) -> bool:
    return not read(path).is_empty()

static func read(path: String) -> Dictionary:
    for candidate in [path, path + ".bak"]:
        if not FileAccess.file_exists(candidate):
            continue
        var parsed: Variant = _parse(candidate)
        if valid(parsed):
            return parsed
    return {}

static func write(path: String, data: Dictionary) -> bool:
    if not valid(data):
        return false
    var json: String = JSON.stringify(data)
    var tmp: String = path + ".tmp"
    var backup: String = path + ".bak"
    var next: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
    if next == null:
        return false
    next.store_string(json)
    next.flush()
    next.close()
    var parsed: Variant = _parse(tmp)
    if not valid(parsed):
        DirAccess.remove_absolute(tmp)
        return false

    # Save a known-good primary before touching it. Never replace backup with
    # an already-corrupted primary file.
    if FileAccess.file_exists(path):
        var current: Variant = _parse(path)
        if valid(current):
            var previous: FileAccess = FileAccess.open(backup + ".tmp", FileAccess.WRITE)
            if previous == null:
                DirAccess.remove_absolute(tmp)
                return false
            previous.store_string(FileAccess.get_file_as_string(path))
            previous.flush()
            previous.close()
            if FileAccess.file_exists(backup) and DirAccess.remove_absolute(backup) != OK:
                DirAccess.remove_absolute(tmp)
                return false
            if DirAccess.rename_absolute(backup + ".tmp", backup) != OK:
                DirAccess.remove_absolute(tmp)
                return false
        if DirAccess.remove_absolute(path) != OK:
            DirAccess.remove_absolute(tmp)
            return false
    if DirAccess.rename_absolute(tmp, path) != OK:
        # The backup survives this failure and is read by available/read.
        return false
    return true
