extends RefCounted
## Prologue beat (story bible, Prologue · The Garden Wall): the parcel
## with the little bell under an owl seal, left by the stopped
## waterwheel on the perfect morning. Later beats (Fogwood letter,
## Cloudgrove seal desk, Lebellia rat post) all say "you have seen
## that ring before" -- this is the first seeing, finally playable.
## Two stages: find the parcel at the wheel, carry it to Elder Wren.
## State lives only in flags.chests string keys, so existing saves
## load unchanged; the beat never hard-gates the opening (Wren's
## talk, the boughs and the Rain Bell chain work in any order, and
## a save already past the rain can still play it as a keepsake).
## No open mystery is answered: who sent it, and why the seal is a
## ring of small ears, are left exactly as unsaid as Wren leaves them.
const FOUND := "prologue_parcel_found"
const DELIVERED := "prologue_parcel_delivered"
## West bank beside the stopped waterwheel (main.gd wheel at
## (7.3, 1.55, -5.4)); clear of Wren's talk radius and of the
## mended-crossing letter spot (7.0, 0, -3.5, late-game gated).
const PARCEL_AT := Vector3(5.4, 0, -5.4)
## Elder Wren (game.gd villager at (2.8, 0, -1.4)). The delivery
## prompt only appears while carrying the parcel, so her ordinary
## talk is never shadowed before or after the beat.
const WREN_AT := Vector3(2.8, 0, -1.4)
const RADIUS := 2.0
const AGAIN_RADIUS := 1.1

const FIND_LINE := "The wheel stands still, and the stream below it is doing all the work alone, and on the flat stone where the miller leaves his lunch there is a parcel that was not there at breakfast. Brown paper. String tied twice, the way travellers tie things they do not want opened by weather. And pressed into pale wax, where a name should be: a ring of small ears, every ear tilted the same way, as if listening to the same far-off thing. Inside, something shifts when you lift it -- small, round, patient. A bell, by the weight of it. A little one. It does not ring. It is waiting to be carried somewhere first, the way all good post waits. Elder Wren will know what to do with a thing like this. Elder Wren always knows, and only sometimes says."
const FIND_AGAIN := "The flat stone by the stopped wheel, empty now except for a ring of pale wax crumbs where the parcel sat. The stream goes on doing the work alone, unbothered, and the wheel lantern burns though the morning is bright."
const DELIVER_LINE := "Wren takes the parcel in both hands and does not open it, which tells you more than opening it would. She turns it once, seal up, and her thumb rests -- just rests -- beside the ring of small ears. \"Ah,\" she says. \"That mark.\" A pause the exact length of a held breath. \"It came by the turtle ferry, most like. Or by a road we don't keep a name for. The little bell inside is yours, Bellkeeper -- parcels like this are always for the one who finds them, that is the whole of the law I am willing to quote.\" She unties the string herself and sets the bell in your palm: no bigger than a thimble, warm as a held coin. It rings once, very softly, all on its own -- one note, like a spoon against a cup, like somebody far away answering a question you have not asked yet. Wren lights the crossing lantern though the sun is up. \"There,\" she says. \"Now the morning knows where we live. Carry it kindly. And if you ever see that ring again -- \" she looks west, toward the garden wall, \" -- be polite to it.\""
const DELIVER_AGAIN := "The little bell rides in your pocket, warm as a held coin, and now and then -- never when you are listening for it -- rings once, very softly, like a spoon against a cup. Wren checks the crossing lantern every morning, though the sun is up. \"Be polite to it,\" she says, if you ask. She does not say to what."

static func stage(flags: Dictionary) -> String:
	var chests: Array = flags.get("chests", [])
	if DELIVERED in chests:
		return "delivered"
	if FOUND in chests:
		return "deliver"
	return "find"

## Objective pointer for quest_info. Only surfaces once the parcel
## is in hand, so it never hijacks the opening chain for a player
## who has not found it yet; discovery is by the wheel-side prompt.
static func objective(flags: Dictionary) -> Array:
	if stage(flags) == "deliver":
		return ["The Parcel by the Wheel", "Carry the sealed parcel to Elder Wren. The little bell inside has not rung yet.", WREN_AT]
	return []

static func _near(game: Node, at: Vector3, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= radius

static func prompt(game: Node) -> String:
	match stage(game.flags):
		"find":
			if _near(game, PARCEL_AT, RADIUS):
				return "[E]  A parcel by the stopped wheel"
		"deliver":
			if _near(game, WREN_AT, RADIUS):
				return "[E]  Show Wren the parcel"
			if _near(game, PARCEL_AT, AGAIN_RADIUS):
				return "[E]  The flat stone"
		"delivered":
			if _near(game, PARCEL_AT, AGAIN_RADIUS):
				return "[E]  The little bell"
	return ""

static func _commit(game: Node, key: String) -> bool:
	if key in game.flags.chests:
		return true
	game.flags.chests.append(key)
	if game.save_game():
		return true
	game.flags.chests.erase(key)
	game._deny("The parcel's story could not be saved. Please try again.")
	return false

static func interact(game: Node) -> bool:
	match stage(game.flags):
		"find":
			if _near(game, PARCEL_AT, RADIUS):
				if _commit(game, FOUND):
					game.hud.show_dialog("The Parcel by the Wheel", FIND_LINE)
				return true
		"deliver":
			if _near(game, WREN_AT, RADIUS):
				if _commit(game, DELIVERED):
					game.sfx.play("quest")
					game.hud.show_dialog("Elder Wren", DELIVER_LINE)
				return true
			if _near(game, PARCEL_AT, AGAIN_RADIUS):
				game.hud.show_dialog("The Parcel by the Wheel", FIND_AGAIN)
				return true
		"delivered":
			if _near(game, PARCEL_AT, AGAIN_RADIUS):
				game.hud.show_dialog("The Little Bell", DELIVER_AGAIN)
				return true
	return false
