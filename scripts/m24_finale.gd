extends RefCounted
## M24: a finite, solo-friendly Chimecross ending after the original chorus.
## Never resolves the Great Bell's origin or changes Cloudgrove's saved choice.
const FIRST := "m24_watch"
const LAST := "m24_lantern"

static func unlocked(flags: Dictionary) -> bool:
	return bool(flags.get("done", false)) and bool(flags.get("chorus", false))

static func complete(flags: Dictionary) -> bool:
	return bool(flags.get("quests", {}).get(LAST, {}).get("done", false))

static func stage(flags: Dictionary) -> String:
	if not unlocked(flags):
		return "locked"
	if complete(flags):
		return "complete"
	var quests: Dictionary = flags.get("quests", {})
	if bool(quests.get(FIRST, {}).get("done", false)):
		return "lantern"
	return "watch"

static func sky_acknowledgement(flags: Dictionary) -> String:
	match str(flags.get("sky", "")):
		"tie":
			return "Cloudgrove's record notes that its tethers hold. The Chimecross crossing is safer; neither decision erases the other."
		"free":
			return "Cloudgrove's record notes that its sails remain free. The Chimecross crossing is safer; neither decision erases the other."
		_:
			return "Cloudgrove's future remains its own decision. This Chimecross repair does not make that choice for anyone."

static func ending(flags: Dictionary) -> String:
	if not complete(flags):
		return ""
	return "Chimecross's lantern crossing is secure. The watch held back the Discords, and the Rootbark braces keep the route steady. People can travel again. A road home is a promise worth keeping. " + sky_acknowledgement(flags) + " An old resonance mark on the bell frame does not match the local ledger. Nobody claims to know who made it. Your journey continues."
