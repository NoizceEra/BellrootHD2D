extends SceneTree
const Moments := preload("res://scripts/world_moments.gd")
const Weather := preload("res://scripts/weather.gd")

func _initialize() -> void:
    var flags := {"chests": [], "bag": {}, "community_gatherings": {}}
    var id := "amber"
    var trail: Dictionary = Moments.TRAILS[id]
    if trail.zone != "Amber Fields" or not Moments.valid_sites() or trail.steps.size() != 3:
        push_error("AMBER_FAIL: geography or stage count")
        quit(1)
        return
    if not Moments.recollection(id, flags).is_empty():
        push_error("AMBER_FAIL: undiscovered record leaked")
        quit(1)
        return
    if Moments.near_clue(trail.steps[1].at, flags) == [id, 1] or Moments.near_clue(trail.steps[2].at, flags) == [id, 2]:
        push_error("AMBER_FAIL: later clues visible before the first")
        quit(1)
        return
    for i in trail.steps.size():
        var site: Dictionary = trail.steps[i]
        if Weather.zone_at(site.at) != trail.zone:
            push_error("AMBER_FAIL: clue outside the zone")
            quit(1)
            return
        if Moments.take_clue(flags, id, i + 1) != {}:
            push_error("AMBER_FAIL: stage skipping")
            quit(1)
            return
        if Moments.near_clue(site.at, flags) != [id, i]:
            push_error("AMBER_FAIL: correct stage not nearby")
            quit(1)
            return
        if Moments.take_clue(flags, id, i).is_empty() or not Moments.take_clue(flags, id, i).is_empty():
            push_error("AMBER_FAIL: duplicate record or missing reward")
            quit(1)
            return
    var once: Dictionary = flags.duplicate(true)
    var completion: Dictionary = Moments.recollection(id, flags)
    var final_record: String = str(completion.get("record", ""))
    var entries: String = ""
    for site in trail.steps:
        entries += str(site.record)
    if final_record.is_empty() or not entries.contains("Ilex") or not entries.contains("Bram"):
        push_error("AMBER_FAIL: conflicting named accounts missing")
        quit(1)
        return
    var reloaded: Variant = JSON.parse_string(JSON.stringify(flags))
    if Moments.clue_count(reloaded, id) != 3 or once != flags:
        push_error("AMBER_FAIL: save/recollection consistency")
        quit(1)
        return
    print("AMBER_PASS: Amber Fields three-stage evidence, disputed testimony, persistence and one-time claims")
    quit(0)
