extends RefCounted
## Prologue depth beat (story bible, Prologue · The Garden Wall):
## the morning after Fern's blue cup was set by the sprig
## (prologue_dawn_tending), the far side has answered it -- a
## second cup, theirs, set beside hers through the hedge, both
## full. Gated strictly after prologue_dawn_tending_done so the
## sequence holds; two stages (notice the second cup, tell Fern)
## plus a keepsake repeat. State lives only in flags.chests
## string keys, so saves load unchanged; no reward, no objective
## until the cup is noticed, and the opening chain is never
## hijacked. Wired before dawn tending in game.gd so this beat
## takes the sprig prompt once it unlocks; the ferry emblem and
## Pebble's gate keep their own prompts. No open mystery is
## answered: who built the wall, and why, stay unsaid; the far
## side is only ever a neighbour keeping a morning promise back.
const Dawn = preload("res://scripts/prologue_dawn_tending.gd")
const NOTICED := "prologue_second_cup_noticed"
const DONE := "prologue_second_cup_done"
## Same sprig bed as dawn tending (north garden wall); the cup
## ritual lives there, so the answer does too.
const SPRIG_AT := Dawn.SPRIG_AT
const RADIUS := 1.9
const FERN_ID := "street-gardener"
const FERN_RADIUS := 2.1

const NOTICE_LINE := "Fern's blue cup stands by the sprig where you left it, full to the chip. Beside it -- on your side of the stones, though you would swear the hedge never stirred -- stands a second cup. Green-glazed, older than Fern's, with a ferry knot painted round its belly in white. It is full too, and still warm, and underneath it, weighted against the morning breeze, a leaf folded once, the way travellers fold a note they do not want opened by weather. Inside, in a hand like slow water: \\\"One for the sprig. One for whoever carries. Kettle's on our side too, when there's a road for it.\\\" As you read, the little ferry bell rings twice through the hedge, fond as a door-knock, and does not explain itself further. Neighbours rarely do, before breakfast."
const NOTICE_DRIZZLET := " Drizzlet inspects both cups with grave professional interest, drinks from neither -- some courtesies even Chorlings keep -- and hums the rain-note he saves for things that are exactly as they should be."
const NOTICE_AGAIN := "Two cups by the sprig, blue and green, both full. The folded leaf is in your pocket, and the news is still yours to carry to Fern."
const TELL_LINE := "Fern reads the leaf twice, then a third time, slower, the way she reads seed packets in spring. \\\"One for whoever carries,\\\" she says. \\\"They've been watching the cup. Watching me watch the wall. All these years of mending around roots, and it turns out the wall had a neighbour on it the whole time, keeping accounts in kindness.\\\" She takes the green cup from your hands -- you do not remember deciding to bring it, but of course you brought it -- rinses it at the pump, fills it, and gives it back. \\\"Set it beside mine again, Bellkeeper. Both full, every morning you pass. If they can keep a promise through a hedge, so can Chimecross.\\\" Then, quieter, to the wall more than to you: \\\"Morning, neighbour. Kettle's on.\\\""
const TELL_AGAIN := "Fern is mending around a root with unusual ceremony. \\\"Both cups,\\\" she says. \\\"Full. Every morning you pass. We keep accounts in kindness on this street.\\\""
const DONE_AGAIN := "Two cups stand by the sprig, blue and green, flower to the ferry side. Some mornings both are fuller than you left them. Somebody on the far side always knocks back, and now, most mornings, so does the garden."

static func stage(flags: Dictionary) -> String:
	var chests: Array = flags.get("chests", [])
	if DONE in chests:
		return "done"
	if NOTICED in chests:
		return "tell"
	if Dawn.TENDED in chests:
		return "notice"
	return "locked"

## Objective pointer for quest_info. Empty until the second cup
## is noticed, so discovery is by the wall-side prompt and the
## opening chain is never hijacked.
static func objective(flags: Dictionary) -> Array:
	if stage(flags) == "tell":
		return ["The Second Cup", "Tell Fern the far side has answered her blue cup.", Vector3(-8.5, 0, 2.8)]
	return []

static func _near(game: Node, at: Vector3, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= radius

static func _near_fern(game: Node) -> bool:
	return is_instance_valid(game.player) and is_instance_valid(game.town) \
		and game.player.global_position.distance_to(game.town.npc_position(FERN_ID)) <= FERN_RADIUS

static func prompt(game: Node) -> String:
	match stage(game.flags):
		"notice":
			if _near(game, SPRIG_AT, RADIUS):
				return "[E]  A second cup by the blue cup"
		"tell":
			if _near_fern(game):
				return "[E]  Tell Fern about the second cup"
			if _near(game, SPRIG_AT, RADIUS):
				return "[E]  Two cups by the sprig"
		"done":
			if _near(game, SPRIG_AT, RADIUS):
				return "[E]  The blue cup and the green"
	return ""

## Commit one stage key transactionally: a failed save rolls it
## back whole, so the beat can simply be played again.
static func _commit(game: Node, key: String) -> bool:
	if key in game.flags.chests:
		return true
	game.flags.chests.append(key)
	if game.save_game():
		return true
	game.flags.chests.erase(key)
	game._deny("The second cup could not be saved. Please try again.")
	return false

static func interact(game: Node) -> bool:
	match stage(game.flags):
		"notice":
			if _near(game, SPRIG_AT, RADIUS):
				if _commit(game, NOTICED):
					var line := NOTICE_LINE
					if str(game.flags.get("companion", "")) == "drizzlet":
						line += NOTICE_DRIZZLET
					game.hud.show_dialog("The Second Cup", line)
				return true
		"tell":
			if _near_fern(game):
				if _commit(game, DONE):
					game.sfx.play("quest")
					game.hud.show_dialog("Fern", TELL_LINE)
				return true
			if _near(game, SPRIG_AT, RADIUS):
				game.hud.show_dialog("The Second Cup", NOTICE_AGAIN)
				return true
		"done":
			if _near(game, SPRIG_AT, RADIUS):
				game.hud.show_dialog("The Second Cup", DONE_AGAIN)
				return true
	return false
