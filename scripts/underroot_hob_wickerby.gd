extends RefCounted
## Chapter IV, Hob Wickerby (backlog #40, beat IV-06): the first
## meeting. Hob is funny, stubborn, and sure he's right — a
## lamp-tender, not a villain (docs/HOLLOW_HAND_KIT.md) — who argues
## the refuge lamps would stay lit if one pair of hands owned the
## tending of them. The hero can argue or listen; the slice models
## listening first, the way every chapter asks. Hob neither confirms
## nor clears himself of the chalk hands: who walks the row signing
## dark lamps, and what the lamps truly run on, stay unanswered, and
## no species is the villain. Gated on Sedge's survey note (#38;
## chain #33 lift, #34 Marl, #36 schools, #37 chalk hand — nothing
## soft-locks). No reward; ends on a lamp lit between them. State
## only in flags.chests. Prompt-only, precedent #27-#39.
const DONE := "underroot_hob_wickerby_met"
const GATE := "underroot_survey_note_seen"
const HUSHBELL := "underroot_hushbell_seen"
## South end of the lamp row past the chalk hand (410,0,-66), clear
## of the argument bench (408,0,-55), Marl's hearth (401,0,-63) and
## the Hushbell shelf (387,0,-63): Hob's workbench where the row
## bends toward the deep road.
const AT := Vector3(414, 0, -73)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: hearing Hob out is a moment, not save state.
static var _shown := false

const INTRO := "At the bend where the lamp row turns toward the deep road, a salamander is arguing with a lamp. Not metaphorically. \"You were lit Tuesday,\" he tells it, wrench in one hand, oil-can in the other, a workbench behind him hung with wicks sorted by length and opinions sorted by volume. \"I lit you Tuesday. Who unlit you Wednesday, that's the question, and don't say the dark, the dark has an alibi.\" He sees you and straightens like a fence-post deciding to be a person. \"Hob Wickerby,\" he says. \"Lamp-tender. Thirty years. And before you ask — no, I don't chalk hands on switch-posts. I chalk ticks on my own ledger, like a civilised person, and if the Hollow Hand wants my row they can come and argue for it properly, in daylight, with soup.\" Your Chorling hums, amused or alarmed; with Hob, it is hard to tell which response is correct."
const HEARD := "You could argue. Half the Underroot apparently does, daily, and Hob keeps a tally of it on the workbench leg. Instead you listen, the way every road so far has asked you to, and Hob — surprised into honesty the way a kettle is surprised into singing — talks. The lamps, he says, don't need owners. They need a tender. One pair of hands that knows which wick sulks, which switch sticks, which post leans a degree further every winter. \"Shared tending is nobody's tending,\" he says, and then, quieter, refilling the lamp he was arguing with: \"That's the fear talking. Fear's got a good voice. Sounds like sense.\" He does not say whose hands he fears, or whether the chalk hand is a threat, a claim, or a joke somebody is playing on the whole row. He strikes the match himself and holds it steady while you shield the flame, and the lamp takes. \"There,\" Hob says, satisfied as a closed ledger. \"Argue with that.\" Nobody does. The light holds."
const HEARD_HUSHBELL_NOTE := "Walking you back up the row, Hob nods southwest, toward the Hushbell shelf. \"Keeper's lantern,\" he says. \"Half-full since before my time, never empties, never fills. I stopped trying to tend it years ago. Some lights you don't own and don't borrow. You just walk past them grateful.\" He says it like a man conceding a point to an opponent who isn't there, and clearly resents how good it feels."
const AGAIN := "Hob is mid-argument with the same lamp, or possibly its cousin. \"Bellkeeper,\" he says, without looking up. \"Still lit. I checked twice. The row holds, the chalk keeps its counsel, and I remain, as ever, right about the wicks.\" He chalks a tick in his ledger — a tick, pointedly, not a hand — and your Chorling hums one warm note over the workbench, where the lamp burns steady and entirely unowned."

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return GATE in flags.get("chests", [])

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["Hob Wickerby", "At the bend of the lamp row, the lamp-tender is arguing with a lamp. Hear him out.", AT]
	return []

static func heard_line(flags: Dictionary) -> String:
	if HUSHBELL in flags.get("chests", []):
		return HEARD + "\n\n" + HEARD_HUSHBELL_NOTE
	return HEARD

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  Listen to Hob" if _shown else "[E]  Hob Wickerby"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Still right about the wicks"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if not _shown:
			_shown = true
			game.hud.show_dialog("Hob Wickerby", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_shown = false
			game.sfx.play("quest")
			game.hud.show_dialog("Lamp-Tender", heard_line(game.flags))
		else:
			game.flags.chests.erase(DONE)
			game._deny("The moment could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Hob Wickerby", AGAIN)
		return true
	return false
