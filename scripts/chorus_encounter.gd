extends RefCounted
## Offline party-based Resonance Encounters. Three combat waves, no networking.
## Region entry requires completed community works, but solo play remains possible.
const Community := preload("res://scripts/community.gd")
const Heritage := preload("res://scripts/heritage.gd")

const WAVE_NAMES := ["Call of the Discord", "The Broken Answer", "The Unison"]
const WAVE_KINDS := ["imp", "wisp", "golem"]
const MAX_WAVES := 3

static func eligible(flags: Dictionary, id: String) -> bool:
	return Community.ready(flags, id) and Community.tier(flags, id) == Community.MAX_TIER

static func available(flags: Dictionary, id: String) -> bool:
	return eligible(flags, id) and Heritage.SITES.has(id)

static func roles(class_ids: Array) -> Array:
	var names: Array = []
	for id in class_ids:
		var role: String = "support" if id == "bellstaff" else ("guard" if id in ["hammer", "windhook"] else "striker")
		if not role in names:
			names.append(role)
	return names

static func harmony_bonus(class_ids: Array) -> int:
	# Diverse groups gain a moderate completion bonus; solo never gets locked out.
	return 4 * maxi(0, roles(class_ids).size() - 1)

static func wave_count(phase: int, number_of_allies: int) -> int:
	return clampi(1 + phase / 2 + mini(number_of_allies, 2), 1, 4)

static func completion(flags: Dictionary, id: String, class_ids: Array) -> Dictionary:
	if not eligible(flags, id):
		return {}
	var before: int = int(flags.get("chorus_encounters", {}).get(id, 0))
	flags.chorus_encounters[id] = before + 1
	return {"first": before == 0, "xp": 140 if before == 0 else 55,
		"resonance": 14 + harmony_bonus(class_ids), "runs": before + 1}
