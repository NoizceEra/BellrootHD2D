extends SceneTree
const Moments := preload("res://scripts/world_moments.gd")
const Weather := preload("res://scripts/weather.gd")

func _initialize() -> void:
	var flags := {"chests": [], "bag": {"feather": 4, "bark": 4}, "community_gatherings": {}}
	for region in Moments.FIELDWORK:
		var site: Dictionary = Moments.FIELDWORK[region]
		if Weather.zone_at(site.at) != site.zone or Moments.near_fieldwork(site.at, flags) != "":
			push_error("FIELD_FAIL: early site or wrong region " + region)
			quit(1)
			return
		if Moments.fieldwork_available(flags, region) or not Moments.contribute_fieldwork(flags, region).is_empty():
			push_error("FIELD_FAIL: payment before discovery " + region)
			quit(1)
			return
		for i in Moments.TRAILS[region].steps.size():
			Moments.take_clue(flags, region, i)
		if Moments.near_fieldwork(site.at, flags) != region or Moments.near_fieldwork(site.at + Vector3(8, 0, 0), flags) != "":
			push_error("FIELD_FAIL: unlocked interaction location " + region)
			quit(1)
			return
		for i in 2:
			if not Moments.fieldwork_available(flags, region) or Moments.contribute_fieldwork(flags, region).is_empty():
				push_error("FIELD_FAIL: funded contribution " + region)
				quit(1)
				return
		if Moments.fieldwork_count(flags, region) != 2 or Moments.fieldwork_available(flags, region) or not Moments.contribute_fieldwork(flags, region).is_empty():
			push_error("FIELD_FAIL: count or resource exhaustion " + region)
			quit(1)
			return
		var restored: Variant = JSON.parse_string(JSON.stringify(flags))
		if not restored is Dictionary or Moments.fieldwork_count(restored, region) != 2 or not Moments.fieldwork_unlocked(restored, region):
			push_error("FIELD_FAIL: save serialization lost contributions for " + region)
			quit(1)
			return
		print("FIELD_PASS: completed-history stewardship, save round-trip and material conservation for " + region)
	if Moments.fieldwork_count(flags, "invalid") != 0 or Moments.fieldwork_unlocked(flags, "invalid") or not Moments.contribute_fieldwork(flags, "invalid").is_empty():
		push_error("FIELD_FAIL: unknown region")
		quit(1)
		return
	print("FIELD_PASS: region-locked stewardship, repeatable funding and saved progress")
	quit(0)
