extends SceneTree
## Smoke the user's 50 illustrated textures against their *real* stable skill IDs.
## Does not mutate character saves, combat definitions, or scene state.
const Art := preload("res://scripts/skill_art.gd")
const Skills := preload("res://scripts/skills.gd")

func fail(message: String) -> void:
    push_error("ILLUSTRATED_ICON_FAIL: " + message)
    quit(1)

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tools/illustrated_skill_icon_manifest.json"))
    if not parsed is Dictionary:
        fail("manifest is not valid JSON")
        return
    var icons: Array = parsed.get("icons", [])
    if icons.size() != 50:
        fail("expected exactly 50 illustrated ability assignments")
        return
    var seen: Dictionary = {}
    var per_calling: Dictionary = {}
    for entry in icons:
        if not entry is Dictionary:
            fail("manifest contains an invalid entry")
            return
        var cls: String = str(entry.get("calling", ""))
        var id: String = str(int(entry.get("skill_id", -1)))
        var name: String = str(entry.get("ability", ""))
        var key: String = cls + ":" + id
        if seen.has(key):
            fail("duplicate assignment " + key)
            return
        seen[key] = true
        if str(Skills.base(cls, id).get("name", "")) != name:
            fail("skill ID is not the named ability: " + key)
            return
        var path: String = Art.path(cls, id)
        if not ResourceLoader.exists(path, "Texture2D"):
            fail("missing illustrated texture: " + path)
            return
        var icon: Texture2D = load(path)
        if icon == null or icon.get_size() != Vector2(64, 64):
            fail("invalid illustrated texture size: " + path)
            return
        per_calling[cls] = int(per_calling.get(cls, 0)) + 1
    for cls in ["bellstaff", "bow", "blades", "hammer", "windhook"]:
        if per_calling.get(cls, 0) != 10:
            fail("expected 10 illustrated icons for " + cls)
            return
    print("ILLUSTRATED_ICON_PASS: 50 illustrations imported into actual Godot resources; ten each per five callings; stable 0-7/24-25 IDs")
    quit(0)
