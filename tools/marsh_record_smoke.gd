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
	if Moments.marsh_record_claimed(flags) or not Moments.near_marsh_record(record.at, flags) or Moments.near_marsh_reply(Moments.MARSH_REPLY.at, flags) or not Moments.claim_marsh_reply(flags).is_empty() or Moments.near_crossing(Moments.MARSH_CROSSING.at, flags) or not Moments.check_crossing(flags).is_empty():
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
	var reply: Dictionary = Moments.MARSH_REPLY
	if Weather.zone_at(reply.at) != "Reedmarsh" or not Moments.near_marsh_reply(reply.at, flags):
		push_error("MARSH_FAIL: Orra/Hesh reply not unlocked in Reedmarsh")
		quit(1)
		return
	if Moments.near_marsh_reply(reply.at + Vector3(10, 0, 0), flags) or Moments.claim_marsh_reply(flags).get("name", "") != reply.name:
		push_error("MARSH_FAIL: reply reach or claim")
		quit(1)
		return
	if not Moments.marsh_reply_claimed(flags) or Moments.near_marsh_reply(reply.at, flags) or not Moments.claim_marsh_reply(flags).is_empty():
		push_error("MARSH_FAIL: duplicate reply")
		quit(1)
		return
	var reply_loaded: Variant = JSON.parse_string(JSON.stringify(flags))
	if not reply_loaded is Dictionary or not Moments.marsh_reply_claimed(reply_loaded) or not Moments.claim_marsh_reply(reply_loaded).is_empty():
		push_error("MARSH_FAIL: correspondence save round trip")
		quit(1)
		return
	var crossing: Dictionary = Moments.MARSH_CROSSING
	if Weather.zone_at(crossing.at) != "Reedmarsh" or not Moments.near_crossing(crossing.at, flags):
		push_error("MARSH_FAIL: crossing did not unlock after chart")
		quit(1)
		return
	if Moments.near_crossing(crossing.at + Vector3(9, 0, 0), flags) or Moments.check_crossing(flags).get("name", "") != crossing.name:
		push_error("MARSH_FAIL: crossing location or inspection")
		quit(1)
		return
	if not Moments.crossing_checked(flags) or Moments.near_crossing(crossing.at, flags) or not Moments.check_crossing(flags).is_empty():
		push_error("MARSH_FAIL: duplicate crossing inspection")
		quit(1)
		return
	var inspection_save: Variant = JSON.parse_string(JSON.stringify(flags))
	if not inspection_save is Dictionary or not Moments.crossing_checked(inspection_save):
		push_error("MARSH_FAIL: crossing inspection not saved")
		quit(1)
		return
	print("MARSH_PASS: three-stage first-contact trail, crossing inspection and save restoration")
	quit(0)
