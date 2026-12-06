extends RefCounted
## Weapon proficiency: beating foes with a weapon type makes the frog better with that type.

## Total points needed for ranks 1..5.
const NEED := [150, 450, 1000, 2000, 3500]
const POWER := 0.03          # damage per rank
const MASTER_CRIT := 0.05    # extra at the last rank

static func points(flags: Dictionary, type: String) -> int:
	return int(flags.get("mastery", {}).get(type, 0))

static func rank(flags: Dictionary, type: String) -> int:
	var have := points(flags, type)
	return NEED.filter(func(n): return have >= n).size()

## 0..1 towards the next rank.
static func progress(flags: Dictionary, type: String) -> float:
	var r := rank(flags, type)
	if r >= NEED.size():
		return 1.0
	var from: int = 0 if r == 0 else NEED[r - 1]
	return float(points(flags, type) - from) / float(NEED[r] - from)

static func bonus(flags: Dictionary, type: String, key: String) -> float:
	var r := rank(flags, type)
	if key == "power":
		return POWER * r
	return MASTER_CRIT if key == "crit" and r >= NEED.size() else 0.0

## Adds points and returns true on reaching a new rank.
static func gain(flags: Dictionary, type: String, n: int) -> bool:
	if not flags.has("mastery"):
		flags.mastery = {}
	var before := rank(flags, type)
	flags.mastery[type] = points(flags, type) + n
	return rank(flags, type) > before
