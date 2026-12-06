extends SceneTree
const Jobs := preload("res://scripts/professions.gd")
const Items := preload("res://scripts/items.gd")
func _initialize() -> void:
    var flags: Dictionary = {"bag": {}, "coins": 3}
    for id in Jobs.ACTIONS:
        var action: Dictionary = Jobs.ACTIONS[id]
        var zone: String = action.zone
        if Jobs.can_do(flags, zone, id) or Jobs.perform(flags, zone, id):
            push_error("PROF_FAIL: empty inventory accepted " + id)
            quit(1)
            return
        for material in action.cost:
            Items.add(flags, material, int(action.cost[material]))
        var before: Dictionary = flags.duplicate(true)
        if Jobs.perform(flags, "Chimecross", id):
            push_error("PROF_FAIL: wrong zone " + id)
            quit(1)
            return
        if flags != before or not Jobs.can_do(flags, zone, id):
            push_error("PROF_FAIL: incorrect availability")
            quit(1)
            return
        if not Jobs.perform(flags, zone, id) or Jobs.perform(flags, zone, id):
            push_error("PROF_FAIL: free duplicate " + id)
            quit(1)
            return
        if Jobs.count(flags,id) != 1:
            push_error("PROF_FAIL: count not recorded")
            quit(1)
            return
        for item in action.cost:
            if Items.count(flags,item) != 0:
                push_error("PROF_FAIL: cost not consumed " + id)
                quit(1)
                return
        var saved: Variant = JSON.parse_string(JSON.stringify(flags))
        if Jobs.count(saved,id) != 1:
            push_error("PROF_FAIL: save roundtrip " + id)
            quit(1)
            return
        print("PROF_PASS: " + id)
    if Items.count(flags,"stew") != 1 or Items.count(flags,"tonic") != 1 or Items.count(flags,"ember_resin") != 1 or flags.coins != 23:
        push_error("PROF_FAIL: outputs inaccurate")
        quit(1)
        return
    print("PROFESSIONS_PASS: four region-locked field actions, real costs, no free repeat, JSON persistence")
    quit(0)
