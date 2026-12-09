extends SceneTree
const Jobs := preload("res://scripts/professions.gd")
const Items := preload("res://scripts/items.gd")
func _initialize() -> void:
    var ok := true
    for id in Jobs.SPECIALTIES:
        var a: Dictionary = Jobs.action_for(id)
        var f: Dictionary = {"bag": {}, "professions": {a.parent: 4}}
        for material in a.cost:
            Items.add(f, material, a.cost[material])
        var before := f.duplicate(true)
        ok = ok and not Jobs.perform(f, a.zone, id) and f == before
        f.professions[a.parent] = 5
        ok = ok and Jobs.rank(f, a.parent) == "Journeyman"
        ok = ok and id in Jobs.for_region(a.zone)
        before = f.duplicate(true)
        ok = ok and not Jobs.perform(f, "Chimecross", id) and f == before
        ok = ok and Jobs.perform(f, a.zone, id)
        ok = ok and Items.count(f, a.output) == a.count
        for material in a.cost:
            ok = ok and Items.count(f, material) == 0
        before = f.duplicate(true)
        ok = ok and not Jobs.perform(f, a.zone, id) and f == before
        var saved: Variant = JSON.parse_string(JSON.stringify(f))
        ok = ok and Jobs.count(saved, id) == 1 and Jobs.unlocked(saved, id)
        f.professions[a.parent] = 15
        ok = ok and Jobs.rank(f, a.parent) == "Master"
    ok = ok and Jobs.count({"professions": "old"}, "angling") == 0
    ok = ok and Jobs.count({"professions": {"angling": -1}}, "angling") == 0
    ok = ok and not Jobs.perform({"bag": {}}, "Reedmarsh", "unknown")
    print("REN02_PROFESSIONS_PASS" if ok else "REN02_PROFESSIONS_FAIL")
    quit(0 if ok else 1)
