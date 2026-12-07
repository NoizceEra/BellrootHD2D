extends SceneTree
## Validate the approved V2 source-to-runtime assignment across all five callings.
const Art := preload("res://scripts/skill_art.gd")
const Skills := preload("res://scripts/skills.gd")
func _initialize() -> void:
    call_deferred("_run")
func _run() -> void:
    var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tools/icon_v2_active_manifest.json"))
    if not data is Dictionary:
        push_error("V2_ICON_FAIL: invalid active manifest")
        quit(1)
        return
    var entries: Array = data.get("icons", [])
    if entries.size() != 50:
        push_error("V2_ICON_FAIL: expected 50 V2 base-skill textures")
        quit(1)
        return
    var seen: Dictionary = {}
    var counts: Dictionary = {}
    for e: Dictionary in entries:
        var cls: String = str(e["calling"])
        var sid: String = str(int(e["skill_id"]))
        var key: String = cls + ":" + sid
        if seen.has(key) or str(Skills.base(cls, sid).get("name", "")) != str(e["ability"]):
            push_error("V2_ICON_FAIL: wrong or duplicate skill mapping " + key)
            quit(1)
            return
        seen[key] = true
        var path: String = Art.path(cls, sid)
        if not ResourceLoader.exists(path, "Texture2D"):
            push_error("V2_ICON_FAIL: missing texture " + path)
            quit(1)
            return
        var tex: Texture2D = load(path)
        if tex == null or tex.get_size() != Vector2(64, 64):
            push_error("V2_ICON_FAIL: incorrect texture geometry " + path)
            quit(1)
            return
        counts[cls] = int(counts.get(cls, 0)) + 1
    for cls in ["bellstaff", "bow", "blades", "hammer", "windhook"]:
        if int(counts.get(cls, 0)) != 10:
            push_error("V2_ICON_FAIL: invalid calling coverage " + cls)
            quit(1)
            return
    print("V2_ICON_PASS: fifty verified in-engine 64x64 V2 textures, 10 per calling, exact stable skill name/ID mapping")
    quit(0)
