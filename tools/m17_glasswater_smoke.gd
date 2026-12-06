extends SceneTree
const Moments := preload("res://scripts/world_moments.gd")
const Weather := preload("res://scripts/weather.gd")
func _initialize() -> void:
    var id := "glasswater"
    var flags := {"chests": [], "bag": {}, "community_gatherings": {}}
    var trail: Dictionary = Moments.TRAILS[id]
    if not Moments.valid_sites() or trail.steps.size() != 3:
        push_error("GLASS_FAIL: geography/stage count")
        quit(1)
        return
    if Moments.clue_count(flags,id) != 0 or not Moments.recollection(id,flags).is_empty():
        push_error("GLASS_FAIL: unknown story already visible")
        quit(1)
        return
    for i in trail.steps.size():
        var spot: Dictionary = trail.steps[i]
        if Weather.zone_at(spot.at) != "Glasswater Shore":
            push_error("GLASS_FAIL: clue outside Glasswater")
            quit(1)
            return
        if Moments.take_clue(flags,id,i+1) != {}:
            push_error("GLASS_FAIL: stage skip")
            quit(1)
            return
        if Moments.near_clue(spot.at,flags) != [id,i] or Moments.near_clue(spot.at + Vector3(5,0,0),flags) == [id,i]:
            push_error("GLASS_FAIL: interaction reach/order")
            quit(1)
            return
        if Moments.take_clue(flags,id,i).is_empty() or not Moments.take_clue(flags,id,i).is_empty():
            push_error("GLASS_FAIL: double claim")
            quit(1)
            return
        var restored: Variant = JSON.parse_string(JSON.stringify(flags))
        if Moments.clue_count(restored,id) != i+1:
            push_error("GLASS_FAIL: interrupted stage reload")
            quit(1)
            return
    var recovered: Dictionary = Moments.recollection(id,flags)
    var before: Dictionary = flags.duplicate(true)
    var notes: String = ""
    for step in trail.steps:
        notes += step.record
    if recovered.get("title","") != trail.title or not notes.contains("Neri") or not notes.contains("Venn"):
        push_error("GLASS_FAIL: opposed witnesses omitted")
        quit(1)
        return
    Moments.recollection(id,flags)
    if flags != before:
        push_error("GLASS_FAIL: recollection mutated save")
        quit(1)
        return
    print("GLASS_PASS: three evidence sites, sequential/reachable clues, opposed records, persistent one-time claims")
    quit(0)
