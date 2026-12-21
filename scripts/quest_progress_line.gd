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
