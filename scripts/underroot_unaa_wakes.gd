extends RefCounted
## Chapter IV, UNAA-XII wakes (backlog #41, beat IV-07): after Hob
## Wickerby (#40), at a listening grille on the deep road past
## Hob's bend, the Chorlings hum — and something gentle,
## precise and endlessly curious hums back, in words. Observation
## preserved, interpretation unresolved: who made it, what XII
## means, and what the lamps run on stay unanswered, and no species
## is the villain. This is the story presentation only; the archive
## machine's own awakening/repair flow is untouched. Gated on Hob
## (chain #33-#40 — nothing soft-locks). No reward; ends on a lamp
## lit in the grille. State only in flags.chests. Prompt-only,
## precedent #27-#40.
const DONE := "underroot_unaa_wakes_heard"
const GATE := "underroot_hob_wickerby_met"
const HUSHBELL := "underroot_hushbell_seen"
## Deep road past Hob's workbench (414,0,-73), clear of the survey
## marker (414,0,-69) and the lamp row: a brass listening grille
## in the root-wall, wired by root and resonance to the archive.
const AT := Vector3(418, 0, -76)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: hearing the answer is a moment, not save state.
static var _shown := false

const INTRO := "Past Hob's bend, where the deep road narrows between root-walls, the quiet keeps itself the way deep water keeps a reflection. Set into the root-wall at Chorling height is a listening grille of green brass — old, polished by generations of small hands, or small paws, or whatever visited before either. Your Chorling stops in front of it. Then, unprompted, it hums: one note, then the note again a breath lower, the way it hums at lanterns it trusts. You do not interrupt. Every road so far has asked you to listen before acting, and this room feels like it was built by somebody who agreed. The grille ticks. Somewhere behind the root-wall, something very old and very patient clears a throat it may not have."
const HEARD := "The answer comes through the grille, gentle and precise as a librarian shelving rain. \"Observation preserved,\" says the voice. \"Interpretation unresolved. Shall we continue?\" Your Chorling hums again, delighted, and the voice hums back — the same two notes, exactly, then a third it offers like a question it is in no hurry to have answered. It does not say who made it, or what the numerals in its name count, or whether it has been awake all along and merely polite. It asks, instead, about the lamps on the row above: which ones are dark, in what order, and whether anybody has written it down. \"Preserve first,\" it says, as if reminding itself. \"Understand at leisure. The roots are patient; we may borrow their manners.\" Behind the grille, a small lamp kindles — not to see by, you suspect, but to be seen by. A light answering a light. The Chorling settles against the warm brass, and for a while nobody in the archive is in any hurry at all."
const HEARD_HUSHBELL_NOTE := "Before you go, the voice asks after the Hushbell shelf, and the keeper's lantern that is half-full and neither empties nor fills. \"Still kept?\" it asks. You tell it yes. \"Good,\" says the voice, with enormous, quiet satisfaction. \"Some observations are kept by tending. I have a record of the lantern. I do not have a record of why it matters. I preserve both facts with equal care.\""
const AGAIN := "Your Chorling hums the two notes at the listening grille, and from behind the root-wall the answer comes back exact, then the offered third. \"Observation preserved,\" says the voice. \"Interpretation unresolved. We continue.\" The small lamp behind the grille is still lit, steady as a held promise, and the deep road keeps its kind, unhurried quiet around you both."

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return GATE in flags.get("chests", [])

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["UNAA-XII Wakes", "On the deep road past Hob, your Chorling hums at a listening grille — and something hums back.", AT]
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
			return "[E]  Listen to the answer" if _shown else "[E]  The listening grille"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Shall we continue?"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if not _shown:
			_shown = true
			game.hud.show_dialog("The Listening Grille", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_shown = false
			game.sfx.play("quest")
			game.hud.show_dialog("UNAA-XII", heard_line(game.flags))
		else:
			game.flags.chests.erase(DONE)
			game._deny("The moment could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("UNAA-XII", AGAIN)
		return true
	return false
