extends RefCounted
## Chapter II companion ask (story bible, backlog #18): Orra, Pebble's
## grandmother and Reedwarden of the Reedmarsh ferry, asks to walk the
## Inner Roads with you when the road calls. The ask/promise scene only,
## like the owl wayfinder's: the party slot / Reedwarden kit landed
## in backlog #46 (she waits by the ferry post once promised). Optional beat
## after the kettle welcome: no gate, no reward, no objective, ends on
## a light. State only in flags.chests.
const PROMISED := "orra_ask_promised"
const KETTLE := "willowmere_kettle_wait"
## Northwest of Orra's NPC spot (136,0,-37.5) by the ferry post, far
## enough out that this prompt never shadows her ordinary talk prompt
## (town REACH 2.1; this radius stops short of it).
const AT := Vector3(132.5, 0, -34.5)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: having heard the ask is a moment, not save state.
static var _heard_ask := false

const ASK_LINE := "Orra is braiding a reed lantern frame at the ferry post, checking the ferry rope between knots the way other folk check the weather. \"Pebble is home, and safe, and telling the whole marsh about the frogs,\" she says, fond as anything. \"A grandchild is not a thing you keep, Bellkeeper. You just keep the kettle on and the door unlatched.\" She ties off a knot and looks down the road a long while. \"I am a Reedwarden. I read water by what the reeds are doing, and I have read this crossing forty years. The Inner Roads are opening, and I would like to read them too — walking, at my own pace. Slow is not late. Slow is how you notice things.\" She sets the frame down gently. \"When the road calls, may I walk it with you? There is no wrong answer. Either way I keep the ferry, and the kettle, until you call.\""
const ASK_YES := "\"Then we walk,\" you say, \"when the road calls.\" Orra nods once, the way she nods at good water, and finishes the last braid without hurrying it. She lights the reed-frame lantern and hangs it on the ferry post, where it sways over the crossing. \"There,\" she says. \"So the road knows we're thinking of it.\""
const AGAIN := "Orra is practising walking the length of the landing and back, unhurried, a small bag packed beside the ferry post — packed, she would want you to know, with enormous patience. The reed-frame lantern still hangs where the road can see it."

static func promised(flags: Dictionary) -> bool:
	return PROMISED in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return KETTLE in flags.get("chests", [])

static func objective(_flags: Dictionary) -> Array:
	return []

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not promised(game.flags):
		if _near(game, RADIUS):
			return "[E]  Answer Orra" if _heard_ask else "[E]  Orra at the ferry post"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Orra's lantern"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not promised(game.flags) and _near(game, RADIUS):
		if not _heard_ask:
			_heard_ask = true
			game.hud.show_dialog("Orra", ASK_LINE)
			return true
		game.flags.chests.append(PROMISED)
		if game.save_game():
			_heard_ask = false
			game.sfx.play("quest")
			game.hud.show_dialog("Orra", ASK_YES)
		else:
			game.flags.chests.erase(PROMISED)
			game._deny("Orra's promise could not be saved. Please try again.")
		return true
	if promised(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Orra", AGAIN)
		return true
	return false
