extends RefCounted
## Quest progress wording (Wave 47): defeating foes for a side quest
## incremented the counter silently, and the default HUD collapses side
## quests to "+N side quests", so a new player never saw 2/5 — or that
## the quest was done and it was time to go back. Pure/static so the
## wording is smoke-testable; town.on_kill says the line each tick and
## toasts only on the ready transition. Display only: no save-format,
## economy, balance, or protocol change.

## Empty when there is nothing new to tell: no progress yet, or kills
## past the count (over-killing a finished quest must not spam).
static func line(quest_name: String, n: int, count: int, giver_name: String) -> String:
	if n <= 0 or count <= 0 or n > count:
		return ""
	if n == count:
		var where := giver_name if giver_name != "" else "the notice board"
		return "Quest ready: %s  %d/%d — return to %s" % [quest_name, n, count, where]
	return "Quest: %s  %d/%d" % [quest_name, n, count]

## Bring quests (Wave 48) derive progress from the bag, so the tick is a
## before/after transition, not a counter increment: announce only a real
## increase, cap at the count (a x2 elder drop can jump 4 -> 6 of 5 and
## must land on the ready line once), and stay silent once already ready
## (further pickups must not re-toast). A drop (sold/crafted away) is
## silent here; the caller re-baselines so re-gaining ticks again.
static func tick(quest_name: String, before: int, after: int, count: int, giver_name: String) -> String:
	if count <= 0 or mini(after, count) <= mini(before, count):
		return ""
	return line(quest_name, mini(after, count), count, giver_name)
