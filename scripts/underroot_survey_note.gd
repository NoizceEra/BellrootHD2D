extends RefCounted
## Chapter IV, the lanterns (backlog #38, beat IV-06): after the
## chalk hand (#37), Marl shows the survey note Sedge left pinned
## at the deep-road marker — Sedge surveyed a route OUT, eastward
## toward open sky and the Great Plains, not down into the deeper
## dark. Alive, and chose the road. Why Sedge left, what waits at
## the road's end, and every older mystery stay unanswered; no
## species is the villain and no Chorling is caged or owned. Gated
## on the chalk hand (#37, itself gated on the two schools #36 —
## nothing soft-locks). No reward; ends on a relit marker lantern.
## State only in flags.chests. Prompt-only, precedent #27-#37.
const DONE := "underroot_survey_note_seen"
const CHALK := "underroot_chalk_hand_seen"
const HUSHBELL := "underroot_hushbell_seen"
## Southeast past the chalk-hand switch-post (410,0,-66), further
## along the deep road where it forks — one way down, one way
## east and out — clear of Marl's hearth (401,0,-63), the
## Hushbell shelf (387,0,-63), the lift (395,0,-57) and the
## argument bench (408,0,-55): the survey marker at the fork.
const AT := Vector3(414, 0, -69)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: reading the note's first line is a moment, not
## save state.
static var _shown := false

const INTRO := "Past the last relit lamp, the deep road forks at a survey marker — one way sloping down into the warm dark, the other climbing east, thin and pale, toward open sky. Pinned to the marker under a flat stone, out of the damp, is a folded note in a careful hand, the corners weighted with pebbles so the road-wind can't take it. Your Chorling sniffs the paper once, gently, the way it might greet an old friend's coat, and settles beside the marker to wait. The first line, in pencil gone soft with age, reads: \"Route surveyed. Not down. Out.\""
const REVEAL := "Marl arrives with the kettle, as Marl does, and doesn't pretend she hasn't read it a hundred times. \"Sedge's hand,\" she says. \"Everyone down here assumed the deep took Sedge — down's the only direction folks imagine, once you live under roots. But Sedge surveyed out. East, up the pale road, toward the Great Plains and weather with a sky on it.\" She unfolds the note the rest of the way: bearings, water stops, a sketch of the fork with the downward road crossed out once — not angrily, just decidedly — and, at the bottom, underlined twice: \"A route is a promise. Walk it kindly.\" Marl folds it back along its old creases. \"Alive when the pencil was, anyway. Chose the road with both eyes open. That's not a disappearance, love. That's a departure — and departures can be followed, when we're ready.\" Then she trims the marker lantern, which the dark lamps had left unlit, and sets it burning at the fork: one light for the way down, and one, now, for the way out."
const REVEAL_HUSHBELL_NOTE := "On the walk back, Marl glances southwest, toward the Hushbell shelf. \"Keeper still trims Sedge's lantern,\" she says. \"Used to think it was mourning. Now I think it's housekeeping — you keep a light for somebody who's out, not gone. There's a difference, and it matters which one you're keeping.\""
const AGAIN := "The survey note is still pinned at the fork under its flat stone, corners weighted with pebbles, and the marker lantern still burns beside it. Marl, passing with the kettle, taps the eastward bearing with one knuckle. \"Out, not down,\" she says. \"Still true. Still a promise.\" Your Chorling hums one steady note toward the pale road, and the lantern holds its light at the fork."

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return CHALK in flags.get("chests", [])

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["Out, Not Down", "Past the chalk hand, the deep road forks at a survey marker. Something is pinned there.", AT]
	return []

static func reveal_line(flags: Dictionary) -> String:
	if HUSHBELL in flags.get("chests", []):
		return REVEAL + "\n\n" + REVEAL_HUSHBELL_NOTE
	return REVEAL

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  Sedge's survey note" if _shown else "[E]  The survey marker"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Out, not down"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if not _shown:
			_shown = true
			game.hud.show_dialog("The Survey Marker", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_shown = false
			game.sfx.play("quest")
			game.hud.show_dialog("Out, Not Down", reveal_line(game.flags))
		else:
			game.flags.chests.erase(DONE)
			game._deny("The moment could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("The Survey Note", AGAIN)
		return true
	return false
