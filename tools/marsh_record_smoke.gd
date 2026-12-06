extends SceneTree
const Moments := preload("res://scripts/world_moments.gd")
const Weather := preload("res://scripts/weather.gd")

func _initialize() -> void:
	var flags: Dictionary = {"chests": [], "bag": {}, "community_gatherings": {}}
	var record: Dictionary = Moments.MARSH_RECORD
	if Weather.zone_at(record.at) != "Reedmarsh" or not Moments.valid_sites():
		push_error("MARSH_FAIL: Reedmark site outside Reedmarsh")
		quit(1)
		return
	if Moments.marsh_record_claimed(flags) or not Moments.near_marsh_record(record.at, flags):
		push_error("MARSH_FAIL: fresh record missing")
		quit(1)
		return
	if Moments.near_marsh_record(record.at + Vector3(9, 0, 0), flags):
		push_error("MARSH_FAIL: discovery reach too long")
		quit(1)
		return
	if Moments.claim_marsh_record(flags).get("name", "") != record.name:
		push_error("MARSH_FAIL: one-time discovery")
		quit(1)
		return
	if not Moments.marsh_record_claimed(flags) or Moments.near_marsh_record(record.at, flags) or not Moments.claim_marsh_record(flags).is_empty():
		push_error("MARSH_FAIL: duplicate discovery")
		quit(1)
		return
	var loaded: Variant = JSON.parse_string(JSON.stringify(flags))
	if not loaded is Dictionary or not Moments.marsh_record_claimed(loaded) or not Moments.claim_marsh_record(loaded).is_empty():
		push_error("MARSH_FAIL: save round trip")
		quit(1)
		return
	print("MARSH_PASS: Reedmark discovery, local geography, single claim and save restoration")
	quit(0)
