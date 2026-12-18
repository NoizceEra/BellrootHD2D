extends RefCounted
## Chapter IV opening (backlog #33): past the Northwatch gate, the
## lower road ends at a survey lift going down — and below, warm
## lamps are burning that nobody up here lit. The bridge beat from
## Lebellia's charter to the Underroot: descend once, listen first,
## come back up with the road still open behind you. What keeps the
## lamps lit, and what hums below Lebellia, stay unanswered. Gated
## on the Northwatch road opening (#32, itself gated on the hearing
## #28 — neither can soft-lock). No reward; ends on a light. State
## only in flags.chests. Prompt-only scene, precedent #27-#32.
const DONE := "lebellia_underroot_lift_descended"
const NORTHWATCH := "lebellia_northwatch_road_open"
const ROOK := "lebellia_rook_met"
## Southeast of the Northwatch gate spot (389,0,-52), clear of it.
const AT := Vector3(395, 0, -57)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: being shown the lift is a moment, not save state.
static var _shown := false

const INTRO := "The lower road does not end so much as hand you over: to a survey platform, a brass-railed lift cage, and a drop that goes down past root and stone into a warm, lamplit dark. A salamander in a lift-tender's apron is oiling the counterweight chain, unhurried as geology. \"Mind the rail, Bellkeeper. Tender Sallow, lower survey.\" She nods at the lamps below, row on row of them, steady and amber. \"First thing everybody asks is who lights those. Second thing is why they're warm.\" She shrugs, fond and unbothered. \"We tend the lift. The lamps tend themselves. Been that way since before my grandmother's grandmother kept this chain.\" Your Chorling leans out over the rail, listening, and hums one soft note down into the dark — and far below, very faintly, something hums it back."
const DESCENT := "The lift goes down the way a held breath lets go: slowly, then all at once, past root-walls beaded with condensation and old survey marks in three different hands. The lamps are closer now, and warmer, and not one of them has a keeper's stool, a wick-trimmer, or a soot mark beside it. Sallow rides with one hand on the brake and the other open, feeling the air. \"Refuge is below, when you're ready to walk it properly,\" she says. \"Marl keeps the hearth there. She'll tell you to keep your hands warm, and she'll mean it as more than weather.\" The cage settles. For a moment you just stand in the lamplit quiet, listening before acting, the way every road so far has asked you to. Then Sallow cranks you back up toward the morning, and the watch-post lanterns along the lower road are still lit behind you, answering each other all the way home."
const DESCENT_ROOK_NOTE := "On the ride up, Sallow glances at your map — the pencilled road below Lebellia, drawn and redrawn. \"Rook's hand,\" she says, approving. \"He pencils what he hasn't walked. Honest edges, that one. Tell him the humming's still there. He'll want it in pencil.\""
const AGAIN := "Sallow waves her oil can without looking up from the chain. \"Lamps still lit. Lift still honest. Refuge still below when you're ready.\" Your Chorling hums down into the warm dark, and far below, faint as ever, something hums back. The nearest lamp burns steady over the platform rail."

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return NORTHWATCH in flags.get("chests", [])

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["The Lift Going Down", "Past the Northwatch gate, a survey lift descends toward warm lamps nobody lit.", AT]
	return []

static func descent_line(flags: Dictionary) -> String:
	if ROOK in flags.get("chests", []):
		return DESCENT + "\n\n" + DESCENT_ROOK_NOTE
	return DESCENT

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  Ride the lift down" if _shown else "[E]  The survey lift"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Tender Sallow"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if not _shown:
			_shown = true
			game.hud.show_dialog("Tender Sallow", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_shown = false
			game.sfx.play("quest")
			game.hud.show_dialog("Tender Sallow", descent_line(game.flags))
		else:
			game.flags.chests.erase(DONE)
			game._deny("The descent could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Tender Sallow", AGAIN)
		return true
	return false
