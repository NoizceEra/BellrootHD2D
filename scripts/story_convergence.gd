extends RefCounted
## M24 groundwork: read-only convergence of the player's actual discoveries.
## Never changes the save, selects a canon interpretation, or awards rewards.
const WorldMoments := preload("res://scripts/world_moments.gd")
const REGIONS := ["amber", "glasswater", "emberdeep", "starfall", "silent_root"]

static func notes(flags: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for region_id in REGIONS:
		var seen: int = WorldMoments.clue_count(flags, region_id)
		if seen <= 0:
			continue
		var trail: Dictionary = WorldMoments.TRAILS[region_id]
		var entry: Dictionary = {
			"region": region_id,
			"title": trail.title,
			"found": seen,
			"total": trail.steps.size(),
			"observations": []
		}
		for index in seen:
			var clue: Dictionary = trail.steps[index]
			entry.observations.append({"name": clue.name, "record": clue.record})
		result.append(entry)
	return result

static func introduction() -> String:
	return "Different witnesses kept different accounts. These are observations you recovered, not a settled chronology. No missing records are shown and no account is declared correct."
