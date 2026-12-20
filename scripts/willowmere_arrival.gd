extends RefCounted
## Chapter II Willowmere arrival bundle (story bible, BEATS_II_V):
## (1) the kettle moment — a sit-and-wait welcome at the Reedgate landing;
## (2) the tide-letter explanation with Bracken — oral and written history
## both honest, and the chain of whispers frogs -> turtles made plain.
## Neither beat gates anything: the ferry, the market record and every road
## work exactly as before, in either order, and walking away mid-wait costs
## nothing (the sit is in-memory only). State lives only in flags.chests
## string keys, so existing saves load unchanged; no reward is granted, so
## there is nothing to duplicate. No open mystery is answered here.
const KETTLE := "willowmere_kettle_wait"
const TIDE := "willowmere_tide_letter"
## Just west of the Reedgate landing (Willowmere.landing() = (-100, 0, -60));
## far enough that the return-ferry prompt zone never overlaps this one.
const KETTLE_AT := Vector3(-103.6, 0, -62.4)
## Bracken's anchor in willowmere.gd build() ("Bracken - Market Memory");
## the bottle rack sits just west of him, clear of the Market Memory read.
const BRACKEN_AT := Vector3(-113.2, 0, -71.8)
const BOTTLE_AT := Vector3(-114.7, 0, -70.6)
const RADIUS := 2.2
const BOTTLE_RADIUS := 1.6
## Reread radius: step right up to revisit a beat; standing back leaves the
## ferry, the market record and ordinary talk exactly as they were.
const AGAIN_RADIUS := 1.1

## In-memory only: sitting by the kettle is a moment, not save state.
static var _sitting := false

const KETTLE_SIT := "The landing kettle is already on, and nobody is in a hurry about it. An old turtle pours water that is not yet boiling into a pot that is not yet warm, and gestures at the reed mat beside her like it has been kept for you specifically. \"Sit, Bellkeeper. The tea will be ready when it is ready. That is the whole recipe.\" Somewhere out in the reeds a Chorling hums one low note and thinks better of it. The kettle ticks. The water considers. You wait, and — strangely — the waiting is not empty."
const KETTLE_DONE := "The kettle sings, finally, in its own good time, and the old turtle pours with both hands and no apology for the wait. \"There,\" she says. \"Now you have arrived properly. Anyone can step off a ferry. Arriving takes a kettle.\" The tea tastes of reed honey and rain that fell somewhere kind. She lights the little landing lantern though the day is bright, \"so the next one knows,\" and Willowmere opens around you at turtle speed, which turns out to be exactly fast enough."
const KETTLE_AGAIN := "The kettle is on again, or still — with turtles it is hard to tell, and rude to ask. The reed mat is where you left it. The landing lantern burns in broad daylight, so the next one knows."
const TIDE_LINE := "Bracken lifts a green bottle from the rack by the market shells, where a dozen more bob in a net, each with a letter curled inside like a sleeping minnow. \"Tide-letters,\" he says. \"We write what the water should carry, and we say aloud what the writing cannot hold. Your frogs told us the rain had come home before any bottle did — frog to turtle, mouth to ear, the old road. The bottle just makes it official, slowly.\" He turns it so the seal catches the light. \"Ask two turtles when the flood came and you will get two years and one flood. Both honest. The spoken one remembers how it felt; the written one remembers where the waterline was. We keep both, Bellkeeper. That is the whole archive.\" He sets the bottle back in the net, unhurried, and the lantern over the rack sways though there is no wind worth naming."
const TIDE_AGAIN := "The tide-letters bob in their net by Bracken's shells, patient as punctuation. One has a new seal since you last looked. The water will decide when; the letter inside already knows where it hopes to go."

static func kettle_done(flags: Dictionary) -> bool:
	return KETTLE in flags.get("chests", [])

static func tide_done(flags: Dictionary) -> bool:
	return TIDE in flags.get("chests", [])

static func stage(flags: Dictionary) -> String:
	if kettle_done(flags) and tide_done(flags):
		return "arrived"
	if kettle_done(flags):
		return "tide"
	if tide_done(flags):
		return "kettle"
	return "landing"

## Objective pointer for quest_info. The caller only surfaces it while the
## player is in Willowmere, so it never hijacks the Chimecross chain.
static func objective(flags: Dictionary) -> Array:
	match stage(flags):
		"landing", "kettle":
			return ["Arriving Properly", "Sit by the landing kettle. The tea will be ready when it is ready.", KETTLE_AT]
		"tide":
			return ["Arriving Properly", "Ask Bracken about the tide-letter bottles by the market shells.", BOTTLE_AT]
	return []

static func _near(game: Node, at: Vector3, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= radius

static func prompt(game: Node) -> String:
	if not kettle_done(game.flags):
		if _near(game, KETTLE_AT, RADIUS):
			return "[E]  Wait for the kettle" if _sitting else "[E]  Sit by the kettle"
	elif _near(game, KETTLE_AT, AGAIN_RADIUS):
		return "[E]  The landing kettle"
	if not tide_done(game.flags):
		if _near(game, BOTTLE_AT, BOTTLE_RADIUS):
			return "[E]  Bracken and the tide-letters"
	elif _near(game, BOTTLE_AT, AGAIN_RADIUS):
		return "[E]  The tide-letter rack"
	return ""

static func _commit(game: Node, key: String, deny: String) -> bool:
	if key in game.flags.chests:
		return true
	game.flags.chests.append(key)
	if game.save_game():
		return true
	game.flags.chests.erase(key)
	game._deny(deny)
	return false

static func interact(game: Node) -> bool:
	if not kettle_done(game.flags) and _near(game, KETTLE_AT, RADIUS):
		if not _sitting:
			_sitting = true
			game.hud.show_dialog("The Landing Kettle", KETTLE_SIT)
			return true
		if _commit(game, KETTLE, "The kettle moment could not be saved. Please try again."):
			_sitting = false
			game.sfx.play("quest")
			game.hud.show_dialog("The Landing Kettle", KETTLE_DONE)
		return true
	if kettle_done(game.flags) and _near(game, KETTLE_AT, AGAIN_RADIUS):
		game.hud.show_dialog("The Landing Kettle", KETTLE_AGAIN)
		return true
	if not tide_done(game.flags) and _near(game, BOTTLE_AT, BOTTLE_RADIUS):
		if _commit(game, TIDE, "The tide-letters could not be saved. Please try again."):
			game.sfx.play("quest")
			game.hud.show_dialog("Bracken, Market Memory", TIDE_LINE)
		return true
	if tide_done(game.flags) and _near(game, BOTTLE_AT, AGAIN_RADIUS):
		game.hud.show_dialog("Bracken, Market Memory", TIDE_AGAIN)
		return true
	return false
