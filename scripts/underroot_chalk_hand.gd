extends RefCounted
## Chapter IV, the lanterns (backlog #37, beat IV-05): past the
## argument bench, the refuge lamps have been going dark in a
## pattern — every third, then every second — and each dark switch
## carries a small chalk hand. Marl names the Hollow Hand: folk who
## want the old machines (and the warm dark they may or may not
## keep) for themselves, and would rather own a mystery than share
## a lamp. Who they are, what the lamps truly run on, and why the
## pattern counts down stay unanswered; no species is the villain,
## and the mark is a hand anyone could chalk. Gated on hearing both
## schools (#36, itself gated on Marl's ask #34 and the lift #33 —
## nothing soft-locks). No reward; ends on relighting one lamp
## together. State only in flags.chests. Prompt-only, precedent
## #27-#36.
const DONE := "underroot_chalk_hand_seen"
const SCHOOLS := "underroot_two_schools_heard"
const HUSHBELL := "underroot_hushbell_seen"
## Southeast past the argument bench (408,0,-55), clear of Marl's
## hearth (401,0,-63), the Hushbell shelf (387,0,-63), the lift
## (395,0,-57) and Northwatch gate (389,0,-52): the first dark
## switch-post where the refuge lamps run toward the deep road.
const AT := Vector3(410, 0, -66)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: noticing the pattern is a moment, not save state.
static var _shown := false

const INTRO := "Southeast past the argument bench, the refuge lamps run in a row toward the deep road — and tonight the row has gaps in it. Not broken lamps. Dark ones, trimmed and full and simply not lit, every third post at first, and then, further on, every second. Your Chorling goes still beside the nearest dark switch the way it went still at the Hushbell, and in the stillness you see it: a small hand, chalked white on the switch-post, fingers spread, neat as a signature. There is one on the next dark post too. And the next. Somebody has been walking this road putting the lights out in order, and signing it."
const REVEAL := "Marl comes down the row with her kettle and a lamplighter's pole, and stops when she sees you looking at the chalk. \"Ah,\" she says. \"You've met the Hollow Hand.\" She says it the way you name weather you don't like. \"Folk — that's all anyone honest can tell you, folk — who reckon whatever keeps this place warm ought to belong to somebody. To them, ideally. Springs or machines, they don't much care which school is right; they care who holds the switch.\" She chalks nothing over the little hand. She doesn't scrub it off either. \"Leave it,\" she says. \"A mark you can see is a mark you can watch. It's the ones nobody signs that worry me.\" Then she hands you the pole, and together you relight the nearest lamp — her oil, your reach, the Chorling humming one steady note until the flame takes. One lamp is not the whole row. Marl looks down the dark gaps the way she looks at everything, warmly and without flinching. \"Preserve what you can't yet understand,\" she says. \"And light what you can. In that order, mostly. Sometimes the other.\""
const REVEAL_HUSHBELL_NOTE := "On the walk back, Marl nods southwest, toward the Hushbell shelf. \"Keeper's row stays lit, you'll notice. Even they don't put out a light that's kept for somebody's walk home.\" She shrugs. \"Or they haven't yet. Either way, she trims Sedge's lantern and the dark keeps its distance. Make of that what you like — I do, some nights.\""
const AGAIN := "The chalk hand is still on the switch-post, white and neat, and the lamp you relit together still burns beside it. Marl, passing with the kettle, taps the post with one knuckle. \"Still watching it,\" she says. \"Still lit. That's the whole report, and some days that's enough of one.\" Your Chorling hums its one steady note, and the row of lamps holds its light against the gaps."

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return SCHOOLS in flags.get("chests", [])

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["The Chalk Hand", "Southeast past the argument bench, the refuge lamps are going dark in a pattern. Look closer.", AT]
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
			return "[E]  The chalk hand" if _shown else "[E]  The dark lamps"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Still lit"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if not _shown:
			_shown = true
			game.hud.show_dialog("The Dark Lamps", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_shown = false
			game.sfx.play("quest")
			game.hud.show_dialog("The Hollow Hand", reveal_line(game.flags))
		else:
			game.flags.chests.erase(DONE)
			game._deny("The moment could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("The Chalk Hand", AGAIN)
		return true
	return false
