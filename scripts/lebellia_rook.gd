extends RefCounted
## Chapter III Rook companion intro (backlog #31): Rook, young rat
## apprentice archivist in the Rootsong Reading Hall, is a thief going
## straight — caught quietly putting right a record he once took.
## Archivist Luma knows, and trusts him with the archive of
## disagreements anyway. This is his earlier introduction, consistent
## with the "Rook, Rat Surveyor" met later in the Underroot: same rat,
## same records-and-survey bent, earlier on the road to it. He asks to
## walk roads someday; since backlog #48 he can — the Tunneller
## companion waits south of the hall door once this beat is done
## (gate lebellia_rook_met, home (370,0,-48) on the street).
## Gated on the
## ledger leaf (III-06, #29) so the Reading Hall beats stay sequential;
## that chain is always completable, so nothing soft-locks. Warm,
## never grim, no species-coded villainy, no mystery answered, no
## reward, ends on a light. State only in flags.chests. Archive kit
## props (#87) ship unplaced; this spot stands clear of Luma's ledger
## (378,0,-35) and the Reading Hall door (372,0,-40.1).
const LEAF_READ := "lebellia_ledger_leaf_read"
const DONE := "lebellia_rook_met"
const AT := Vector3(374, 0, -31)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: catching Rook mid-return is a moment, not save state.
static var _caught := false

const INTRO := "A young rat is standing on a stool by the disagreement shelves, sliding a leaf back into a ledger with the care of someone defusing a compliment. He freezes, one paw still on the page. \\\"This is not what it looks like,\\\" he says. \\\"Well. It is exactly what it looks like, only backwards. I'm putting it back.\\\" He hops down, ears flat with embarrassment, and offers a paw. \\\"Rook. Apprentice archivist, third shelf, going straight. I borrowed that leaf a year ago — borrowed the way I used to borrow things, which is to say without the asking part. A survey of the south road, tolls and ford stones. I told myself I'd bring it back when I'd memorised it. Luma knew the whole time. She left the gap labelled. With my name on the label.\\\""
const PROMISE := "Rook shelves the leaf properly, checks it twice, and writes the return into the day-book in small, earnest letters: one leaf, returned late, sorry. \\\"She trusts me with the disagreements,\\\" he says, half proud, half bewildered. \\\"Two accounts of the same road, neither underlined, and I'm the one who keeps them both findable. A year ago I'd have taken the one that paid better. Now I survey the shelf instead — every record where it says it is, every gap with a name on it.\\\" He looks toward the door, where the road noise comes in. \\\"Someday I want to walk the roads I keep filing. Measure them myself. Ford stones, tolls, where the bell rings flat and where it rings true. When that day comes, Bellkeeper — if you're walking one, ask me. I'll bring the day-book.\\\" Luma, passing with the reading lamp, sets it down beside him and lights it early, though the hall is bright. \\\"For the apprentice,\\\" she says, \\\"so he can see the shelf he's mending.\\\""
const AGAIN := "Rook is re-shelving with enormous concentration, day-book open, reading lamp lit early beside him. \\\"Every gap with a name on it,\\\" he says, without looking up. \\\"And every name learning to come back. The roads, though — ask me properly and I'll walk one. I'll bring the day-book.\\\""

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return LEAF_READ in flags.get("chests", [])

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["The Apprentice Archivist", "Meet Rook by the disagreement shelves in the Rootsong Reading Hall.", AT]
	return []

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  The leaf Rook is putting back" if _caught else "[E]  Rook, apprentice archivist"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Rook, apprentice archivist"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		var chain: GDScript = load("res://scripts/story_chain.gd")
		if not chain.city_ready(game.flags, "rook"):
			game.hud.show_dialog("Rook, Apprentice Archivist", chain.city_wait(game.flags))
			return true
		if not _caught:
			_caught = true
			game.hud.show_dialog("Rook, Apprentice Archivist", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_caught = false
			game.sfx.play("quest")
			game.hud.show_dialog("Rook, Apprentice Archivist", PROMISE)
		else:
			game.flags.chests.erase(DONE)
			game._deny("Meeting Rook could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Rook, Apprentice Archivist", AGAIN)
		return true
	return false
