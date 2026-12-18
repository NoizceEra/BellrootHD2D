extends RefCounted
## Prologue P-01 / Chapter I ambient (backlog #5): Chimecross villagers
## greet the Bellkeeper with a perfect-morning line on the first visit
## and a gentler, noticing variant on the second — the morning is
## almost too perfect, and somebody small has half-noticed ("a perfect
## garden can be a gentle cage" undertone; warm, never grim, no
## mystery answered). State lives only in flags.chests string keys
## ("morning_<npc>" / "morning_again_<npc>"), so existing saves load
## unchanged and no save-format change is needed. No reward, no gate.
## After the second visit the villager's ordinary line stands alone.
##
## visit() is called once per conversation from windows.talk() (not
## from _talk(), which redraws when the window stamp changes), picks
## the line for this visit, and commits the seen-key transactionally:
## if the save fails the key is rolled back and the line still shows,
## so the next conversation simply offers it again. _talk() renders
## pending() under the villager's usual line; quest/shop/travel blocks
## below are untouched.

const LINES := {
	"street-gardener": {
		"first": "Morning, Bellkeeper. Look at that — every bellflower open at once, not one petal out of place. Chimecross wakes up tidy, doesn't it?",
		"again": "You know, I counted this morning. Same flowers, same order, same three bees. It's a lovely morning. It is very nearly the same lovely morning. Mind the roots on your way out — those, at least, wander.",
	},
	"market-runner": {
		"first": "Perfect morning for running, Bellkeeper! Bread's warm, square's swept, nobody's shouting yet. Bramble says a morning like this could sell itself.",
		"again": "Funny thing — I ran the square twice and the pigeons scattered the exact same way both times. Same pigeon first. Maybe they're practising. Anyway — bread's warm, and so am I. Off I go!",
	},
	"barley": {
		"first": "See the light on the boughs, Bellkeeper? Every apple blushing at the same moment. A morning to make an orchard keeper believe in mornings.",
		"again": "I marked one apple with a thread yesterday, just to watch it ripen. This morning the thread was there and the apple was exactly as ripe as yesterday. Orchards keep their own counsel, I suppose. Help yourself to a windfall — those change, at least.",
	},
	"puddle": {
		"first": "Ahh, smell that? Dew, woodsmoke, and my kettle just thinking about boiling. Finest morning in Chimecross, Bellkeeper, and I've seen a few.",
		"again": "Between us — my kettle whistled the same little tune at the same moment three mornings running, and I hadn't lit the fire yet on the third. Steam with good manners. Never mind; tea's tea, and yours is poured.",
	},
	"hopper": {
		"first": "What a morning to hop, Bellkeeper! Sky washed clean, waystones humming, not a cloud with anywhere to be. Where to?",
		"again": "I've hopped this square at dawn more times than I can count, and the light always lands on the same three rooftops first. Pretty, though. A body could get used to pretty. Where to, then?",
	},
	"ledger": {
		"first": "Good morning, Bellkeeper. Accounts balanced, square swept, sun punctual. Chimecross keeps excellent books, and the morning keeps excellent time.",
		"again": "A small entry I cannot reconcile: the square's shadow reached the same stone at the same bell yesterday, and the day before, to the width of a coin. I have filed it under 'pleasant'. Your chest, as ever, is exactly where you left it.",
	},
}

static var _pending_npc := ""
static var _pending_line := ""

static func first_key(npc: String) -> String:
	return "morning_" + npc

static func again_key(npc: String) -> String:
	return "morning_again_" + npc

## Which visit this is for npc: "first", "again", or "" (settled).
static func stage(flags: Dictionary, npc: String) -> String:
	if not LINES.has(npc):
		return ""
	var chests: Array = flags.get("chests", [])
	if again_key(npc) in chests:
		return ""
	if first_key(npc) in chests:
		return "again"
	return "first"

## Line _talk() should render for the conversation in progress.
static func pending(npc: String) -> String:
	return _pending_line if npc == _pending_npc else ""

static func _commit(game: Node, key: String) -> bool:
	if key in game.flags.chests:
		return true
	game.flags.chests.append(key)
	if game.save_game():
		return true
	game.flags.chests.erase(key)
	return false

## Start-of-conversation hook (windows.talk): choose + record the line.
static func visit(game: Node, npc: String) -> String:
	_pending_npc = npc
	_pending_line = ""
	var which := stage(game.flags, npc)
	if which == "":
		return ""
	_pending_line = LINES[npc][which]
	_commit(game, first_key(npc) if which == "first" else again_key(npc))
	return _pending_line
