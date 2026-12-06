extends SceneTree
const Moments := preload("res://scripts/world_moments.gd")
const Weather := preload("res://scripts/weather.gd")
const Items := preload("res://scripts/items.gd")

func _initialize() -> void:
	var flags := {"chests": [], "bag": {"feather": 4, "kite_silk": 4}, "community_gatherings": {}}
	for npc in ["wick", "morel", "barley"]:
		if Moments.witness_response(flags, npc) != "":
			push_error("MOMENTS_FAIL: an unseen clue spoiled by " + npc)
			quit(1)
			return
	for region in Moments.TRAILS:
		var early_response := ""
		var trail: Dictionary = Moments.TRAILS[region]
		var ending: Vector3 = trail.steps[-1].at
		if Moments.near_recollection(ending, flags) != "" or not Moments.recollection(region, flags).is_empty():
			push_error("MOMENTS_FAIL: incomplete recollection revealed in " + region)
			quit(1)
			return
		for i in trail.steps.size():
			var step: Dictionary = trail.steps[i]
			if Weather.zone_at(step.at) != trail.zone:
				push_error("MOMENTS_FAIL: wrong zone for " + str(step.name) + ": " + Weather.zone_at(step.at))
				quit(1)
				return
			if Moments.near_clue(step.at, flags) != [region, i]:
				push_error("MOMENTS_FAIL: clue not visible in order " + str(step.name))
				quit(1)
				return
			if Moments.take_clue(flags, region, i).is_empty() or not Moments.take_clue(flags, region, i).is_empty():
				push_error("MOMENTS_FAIL: duplicate clue reward " + str(step.name))
				quit(1)
				return
			var witness: String = {"fogwood": "wick", "roots": "morel"}.get(region, "")
			if i == 0 and witness != "":
				early_response = Moments.witness_response(flags, witness)
			if i == 2 and witness != "" and Moments.witness_response(flags, witness) == early_response:
				push_error("MOMENTS_FAIL: final witness reaction did not evolve for " + region)
				quit(1)
				return
			if (witness != "" and Moments.witness_response(flags, witness) == "") or Moments.witness_response(flags, "barley") != "":
				push_error("MOMENTS_FAIL: witness reaction missing or leaked for " + region)
				quit(1)
				return
		if Moments.near_recollection(ending, flags) != region or Moments.recollection(region, flags).get("title", "") != trail.title:
			push_error("MOMENTS_FAIL: completed recollection not available for " + region)
			quit(1)
			return
		var before_revisit: Dictionary = flags.duplicate(true)
		for repeat in 2:
			if Moments.recollection(region, flags).get("record", "") == "":
				push_error("MOMENTS_FAIL: saved trail can't be reread for " + region)
				quit(1)
				return
		if flags != before_revisit:
			push_error("MOMENTS_FAIL: rereading a trail mutated player save for " + region)
			quit(1)
			return
		if Moments.near_recollection(ending + Vector3(10, 0, 0), flags) != "" or not Moments.recollection("unknown", flags).is_empty():
			push_error("MOMENTS_FAIL: recollection reaches beyond its location or unknown region")
			quit(1)
			return
		print("MOMENTS_PASS: sequential clues, regional witnesses and safe recollection for " + trail.title)
	for id in Moments.EVENTS:
		var event: Dictionary = Moments.EVENTS[id]
		if Weather.zone_at(event.at) != event.zone:
			push_error("MOMENTS_FAIL: event not in " + event.zone)
			quit(1)
			return
		for i in 2:
			if not Moments.event_available(flags, id) or Moments.hold_event(flags, id).is_empty():
				push_error("MOMENTS_FAIL: funded gathering cannot start " + id)
				quit(1)
				return
		if Moments.event_count(flags, id) != 2 or not Moments.hold_event(flags, id).is_empty():
			push_error("MOMENTS_FAIL: gathering resource exhaustion " + id)
			quit(1)
			return
		print("MOMENTS_PASS: paid, repeatable gathering " + event.name)
	print("MOMENTS_PASS: regional lore trails and two gatherings validated")
	quit(0)
