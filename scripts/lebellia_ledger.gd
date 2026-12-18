extends RefCounted
## Chapter III ledger leaf (story bible III-06, backlog #29): Archivist
## Luma keeps the Rootsong Reading Hall, the archive of disagreements,
## where conflicting accounts are shelved side by side and neither is
## underlined. One leaf is missing from its ledger — Sedge's last
## survey, route notes from the road east, mis-shelved among the
## disagreements where it honestly belongs. Sedge is alive and gone
## east; the leaf is a trace, not a fate, and answers no mystery.
## Wren's explanation letter follows by the inn-mailbox motif: she
## explains what she sent and why, in her own hand. Gated on the
## council hearing (#28) so III-05 -> III-06 stays sequential; the
## chain behind it (petition, then hearing) is always completable, so
## nothing soft-locks. No reward, no objective, ends on a light.
## State only in flags.chests. Archive kit props (#87) ship unplaced;
## this spot stands where Luma's reading desk + ledger shelf are
## guided to go, clear of the Reading Hall door at (372,0,-40.1).
const HEARING_ONE := "lebellia_hearing_spoke_one"
const HEARING_MANY := "lebellia_hearing_spoke_many"
const LEAF_READ := "lebellia_ledger_leaf_read"
const LETTER_READ := "lebellia_ledger_wren_letter_read"
const AT := Vector3(378, 0, -35)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: Luma having shown you the gap is a moment.
static var _shown_gap := false

const LUMA_LINE := "Archivist Luma keeps the Rootsong Reading Hall the way other people keep gardens: everything labelled, nothing weeded out for disagreeing. \"This is the archive of disagreements,\" she says, walking you past shelves where two honest accounts of the same road stand spine to spine. \"We do not settle them here. We keep them where they can be found.\" She stops at a ledger with one leaf gone — a clean, pale gap in the binding, like a tooth the book is still expecting back. \"Sedge's last survey. Route notes, east road, the final page he filed before he went east himself. It is not lost, Bellkeeper. Nothing in this hall is lost. It is mis-shelved, which is a different and much more hopeful thing. Somebody filed it where they thought it belonged. Help me think like somebody.\""
const LEAF_LINE := "You find it between two accounts of the east road that agree on nothing except the weather: a single leaf in Sedge's square, patient hand. \"East road, last survey. Ford stones sound. Orchard wall leaning, propped, somebody's good work — not mine. Bell at the milestone rings flat in the morning and true by noon; have reported this twice; nobody believes me; it remains true.\" Below, smaller: \"If this page is filed among the disagreements, that is where it belongs. The road east is not finished being argued about. I am going to walk it anyway. Kettle's on wherever I land. — S.\" Luma reads it over your shoulder and makes a small, satisfied sound. \"Alive, east, and still arguing with a milestone bell,\" she says. \"That is a trace, not an ending. We shelve traces where the light can find them.\""
const LETTER_LINE := "Luma stops you at the ward pigeonholes on your way out. \"One more thing, and this one is addressed, not shelved. It came by inn post and was forwarded twice, which for Wren counts as staying in one place.\" The envelope is in handwriting you know better than your own. \"Bellkeeper. Explanation, as promised, in writing, so you cannot misremember me kindly. I sent you east-road questions because Sedge trusted roads more than answers, and so do I. If you found his leaf, you already know the whole of it: he went east walking, not vanishing. Do not let anyone file him under endings. When you write back — and you will, the mailbox lantern rule applies to letters too — tell me about the milestone bell. Flat in the morning, true by noon. Somebody should finally believe him. — Wren\" Luma shelves the leaf under the reading lamp and lights it early, though the hall is bright, \"for whoever comes in next, looking for somebody.\""
const AGAIN := "Sedge's leaf rests under the reading lamp, filed between the two east-road accounts that agree on nothing except the weather. Luma has added a third label beneath it, in her smallest hand: trace, not ending. The lamp burns early for whoever comes in next, looking for somebody."

static func available(flags: Dictionary) -> bool:
	var chests: Array = flags.get("chests", [])
	return HEARING_ONE in chests or HEARING_MANY in chests

static func stage(flags: Dictionary) -> String:
	var chests: Array = flags.get("chests", [])
	if LETTER_READ in chests:
		return "done"
	if LEAF_READ in chests:
		return "letter"
	return "leaf"

static func objective(_flags: Dictionary) -> Array:
	return []

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	match stage(game.flags):
		"leaf":
			if _near(game, RADIUS):
				return "[E]  Look where Luma points" if _shown_gap else "[E]  Archivist Luma's ledger"
		"letter":
			if _near(game, RADIUS):
				return "[E]  A letter from Wren"
		"done":
			if _near(game, AGAIN_RADIUS):
				return "[E]  Sedge's ledger leaf"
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
	if not available(game.flags):
		return false
	match stage(game.flags):
		"leaf":
			if not _near(game, RADIUS):
				return false
			if not _shown_gap:
				_shown_gap = true
				game.hud.show_dialog("Archivist Luma", LUMA_LINE)
				return true
			if _commit(game, LEAF_READ, "The ledger leaf could not be saved. Please try again."):
				_shown_gap = false
				game.sfx.play("quest")
				game.hud.show_dialog("Sedge's Last Survey", LEAF_LINE)
			return true
		"letter":
			if not _near(game, RADIUS):
				return false
			if _commit(game, LETTER_READ, "Wren's letter could not be saved. Please try again."):
				game.sfx.play("quest")
				game.hud.show_dialog("A Letter from Wren", LETTER_LINE)
			return true
		"done":
			if _near(game, AGAIN_RADIUS):
				game.hud.show_dialog("The Archive of Disagreements", AGAIN)
				return true
	return false
