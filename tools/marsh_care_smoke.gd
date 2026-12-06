extends SceneTree
const Moments := preload("res://scripts/world_moments.gd")
const Weather := preload("res://scripts/weather.gd")

func _initialize() -> void:
    var f := {"chests": [], "bag": {"bark": 3, "mist": 3}, "community_gatherings": {}}
    var site: Dictionary = Moments.MARSH_CARE
    if Weather.zone_at(site.at) != site.zone or Moments.near_marsh_care(site.at, f):
        push_error("CARE_FAIL: visible early or misplaced")
        quit(1)
        return
    if Moments.marsh_care_available(f) or not Moments.contribute_marsh_care(f).is_empty():
        push_error("CARE_FAIL: repairs available before crossing")
        quit(1)
        return
    Moments.claim_marsh_record(f)
    Moments.claim_marsh_reply(f)
    Moments.check_crossing(f)
    if not Moments.near_marsh_care(site.at, f) or Moments.near_marsh_care(site.at + Vector3(9,0,0), f):
        push_error("CARE_FAIL: crossing unlock or interaction distance")
        quit(1)
        return
    for i in range(3):
        if not Moments.marsh_care_available(f) or Moments.contribute_marsh_care(f).is_empty():
            push_error("CARE_FAIL: contribution denied at stage " + str(i))
            quit(1)
            return
    if Moments.marsh_care_count(f) != 3 or not f.bag.is_empty():
        push_error("CARE_FAIL: count or materials")
        quit(1)
        return
    var saved: Variant = JSON.parse_string(JSON.stringify(f))
    if not saved is Dictionary or Moments.marsh_care_count(saved) != 3:
        push_error("CARE_FAIL: JSON save persistence")
        quit(1)
        return
    var old: Dictionary = f.duplicate(true)
    if Moments.marsh_care_available(f) or not Moments.contribute_marsh_care(f).is_empty() or old != f:
        push_error("CARE_FAIL: extra rewards after completion")
        quit(1)
        return
    print("CARE_PASS: staged Reedmarsh restoration, finite payments and saved decorations")
    quit(0)
