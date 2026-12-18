extends RefCounted
## Chapter IV, the two schools (backlog #36, beat IV-04): Springkeepers
## and Makers argue about the warm dark below Lebellia — springs or
## old machines — and the hero hears both. The game never settles it
## (story bible, BEATS_II_V): both are partly right, neither is a
## villain, and Marl, who belongs to both schools, keeps the argument
## the way she keeps the hearth. What actually keeps the lamps warm
## stays unanswered; no Hollow Hand, no XII, no source named. Gated
## on Marl's ask (#34, itself gated on the lift #33 — nothing
## soft-locks). No reward; ends on a light both schools light
## together. State only in flags.chests. Prompt-only, precedent
## #27-#35.
const DONE := "underroot_two_schools_heard"
const MARL := "rootside_marl_ask_promised"
const HUSHBELL := "underroot_hushbell_seen"
## East of the lift platform (395,0,-57), clear of Marl's hearth
## (401,0,-63), the Hushbell shelf (387,0,-63) and Northwatch
## gate (389,0,-52): the argument bench by the warm pipes.
const AT := Vector3(408, 0, -55)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: hearing both sides is a moment, not save state.
static var _shown := false

const INTRO := "East of the lift, two salamanders are having the oldest argument in the Underroot, at a bench worn smooth by it. \"Springs,\" says the one in the reed-green sash, a springkeeper, with the calm of deep water. \"The Tree breathes warm through the roots. The lamps borrow it. My school has kept the spring-houses nine generations and the water has never once lied to us.\" \"Machines,\" says the one with the tool-roll, a Maker, cheerful as a struck bell. \"Old ones, kind ones, ticking away under the stone since before the charter. My school oils what we can reach and thanks what we can't.\" They both look at you, Bellkeeper, the way debaters look at a fresh witness. Marl, passing with the kettle, does not slow down. \"Careful,\" she says. \"Whichever you pick, the other one feeds you soup.\""
const HEARD := "So you listen first, the way every road so far has asked you to. The springkeeper takes you to the pipe where the condensation beads warmest and lets you feel the slow pulse in the stone. \"A heartbeat,\" she says. \"Machines don't keep time like that.\" The Maker takes you three steps further, to where the same pipe ticks, faint and regular, under your palm. \"A heartbeat,\" he agrees, grinning, \"that somebody built.\" Your Chorling hums one note at the springkeeper's pipe and a second, a half-step apart, at the Maker's — and holds both, untroubled, the way it holds everything. Neither salamander claims the Chorling. That, Marl says later, is how you know they're both honest. \"Preserve what you can't yet understand,\" she says, refilling cups on both sides of the bench. \"Argue about it warmly. That's the whole school, both of them.\" When the bench lamp gutters, springkeeper and Maker reach for it together, one with the oil, one with the trimmer, and light it between them without discussing whose it is."
const HEARD_HUSHBELL_NOTE := "On your way back, the Maker nods southwest, toward the Hushbell shelf. \"Keeper trims Sedge's lantern and won't say why it never empties past half. Springkeeper says the roots keep it. I say something older does.\" He shrugs, fond. \"We both trim it when she's busy. Don't tell her. She knows.\""
const AGAIN := "The bench argument is in its afternoon session: springs, machines, soup. \"Bellkeeper,\" the springkeeper says, \"tell him about the pulse.\" \"Tell her about the ticking,\" says the Maker. Marl sets a cup in front of you before you can answer either. \"Hands warm, opinions warm, lamp lit,\" she says. \"Court adjourned.\" Your Chorling hums both notes at once, and the bench lamp burns steady over all three of you."

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return MARL in flags.get("chests", [])

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["The Two Schools", "East of the lift, Springkeepers and Makers are having the Underroot's oldest argument. Hear both.", AT]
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
			return "[E]  Hear both schools" if _shown else "[E]  The argument bench"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Springs, machines, soup"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if not _shown:
			_shown = true
			game.hud.show_dialog("The Two Schools", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_shown = false
			game.sfx.play("quest")
			game.hud.show_dialog("The Two Schools", heard_line(game.flags))
		else:
			game.flags.chests.erase(DONE)
			game._deny("The argument could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("The Two Schools", AGAIN)
		return true
	return false
