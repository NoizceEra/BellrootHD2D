extends RefCounted
## Chapter III ending image (story bible III-07, backlog #32): after
## the council hearing, the Northwatch lower road opens. Watch-post
## lanterns answer each other down the road, the gate notices are
## written at last, and both calendars are posted side by side —
## Talla's petition welcomed into the road-keeping, whichever way the
## hero spoke. The hearing's cosmetic echo differs (spoke-one vs
## spoke-many); the road opens the same either way and neither is
## judged. Gated on either hearing flag (#28, itself gated on the
## petition #27 — nothing soft-locks). No reward. State only in
## flags.chests. Foundry Northwatch kit props (#86) ship unplaced;
## this prompt stands at the guided lower-road gate spot southwest of
## the Northwatch Observatory door. Opening scene/record only: the
## Underroot route gate is backlog #33 and is not touched here.
const DONE := "lebellia_northwatch_road_open"
const HEARING_ONE := "lebellia_hearing_spoke_one"
const HEARING_MANY := "lebellia_hearing_spoke_many"
## Southwest of the Northwatch Observatory door (393,0,-55.6), clear
## of the door prompt and of the council spots to the southeast.
const AT := Vector3(389, 0, -52)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: standing at the gate as it opens is a moment.
static var _at_gate := false

const INTRO := "The lower-road gate below Northwatch has stood shut so long that the road-keepers have been oiling its hinges out of habit, the way you water a plant you are not sure is yours. This morning there are three of them, and a ladder, and a fresh notice board with nothing on it yet but chalk dust and intention. \"Bellkeeper,\" says the eldest, whose name is Pell and whose sash has more pockets than the charter has clauses. \"Word came down from the council before the ink was dry. Charter stays open, gate notices get written proper, and this road—\" she pats the gate the way you pat a horse you are about to trust \"—this road opens today. Steward Talla wrote the notices herself. Both calendars, side by side, same size letters. She measured.\""
const OPENED := "Pell lifts the bar, and the gate swings out over the lower road with a sound like a book deciding to be read. Then, one by one, the watch-post lanterns down the road answer each other — the near post first, then the bend, then the far rise, each keeper lighting theirs as the light reaches them, until the whole road is a dotted line of small warm answers going down into the morning. %s Nobody cheers, exactly. Pell chalks the first notice onto the board in her best hand — LOWER ROAD OPEN, and under it, in letters just as large, the date written both ways — and somebody down at the second post, who has clearly been waiting all season for an excuse, rings their post bell twice. The road is open. The lanterns stay lit a while longer than they need to, because some mornings deserve it."
const ECHO_ONE := "On the notice board, under the two dates, a clerk has chalked the hearing record in one tidy column — and beside it, without comment, the other calendar's count of the same day, so that whoever travels can check either."
const ECHO_MANY := "On the notice board, under the two dates, a clerk has chalked the hearing record in three untidy columns, one for every calendar that showed up to argue — and the road, Pell points out, does not seem to mind."
const AGAIN := "Pell waves from the gate, chalk still on her fingers. \"Road's open, notices are written, lanterns answer each other at dusk now whether anyone's travelling or not.\" She grins. \"Talla checks the letter sizes every morning. Both calendars. Same size. It's become a point of honour.\" Down the lower road, the watch-post lanterns wait for evening like a sentence waiting for its next word."

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	var raw: Variant = flags.get("chests", [])
	var chests: Array = raw if raw is Array else []
	return HEARING_ONE in chests or HEARING_MANY in chests

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["The Lower Road Opens", "The council has spoken and the road-keepers are at the Northwatch lower-road gate. Be there when it opens.", AT]
	return []

## The hearing's cosmetic echo, honest to how this save spoke. The
## road opens the same either way; neither echo is judged.
static func opened_line(flags: Dictionary) -> String:
	var chests: Array = flags.get("chests", [])
	var echo := ECHO_MANY if HEARING_MANY in chests else ECHO_ONE
	return OPENED % echo

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  Open the lower road" if _at_gate else "[E]  The Northwatch lower-road gate"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Road-keeper Pell"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		var chain: GDScript = load("res://scripts/story_chain.gd")
		if not chain.city_ready(game.flags, "northwatch"):
			game.hud.show_dialog("Road-keeper Pell", chain.city_wait(game.flags))
			return true
		if not _at_gate:
			_at_gate = true
			game.hud.show_dialog("Road-keeper Pell", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_at_gate = false
			game.sfx.play("quest")
			game.hud.show_dialog("Road-keeper Pell", opened_line(game.flags))
		else:
			game.flags.chests.erase(DONE)
			game._deny("The road opening could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Road-keeper Pell", AGAIN)
		return true
	return false
