extends RefCounted
## Chapter IV, the lanterns (backlog #39, beat IV-07): the Lantern
## Vault Preserve/Share presentation. Past Sedge's survey marker,
## the deep road ends at a vault door kept by two lantern rows —
## one row kept exactly as found, one row copied lamp for lamp so
## travellers can carry the pattern onward. Marl frames both
## keepings honestly; neither is the villain and the choice itself
## belongs to the existing Vault act (scripts/underroot/next_act.gd,
## flags.underroot_act) — this polish only READS that state to echo
## a choice already made, and never writes it. No mystery is
## answered (not the energy, not any maker or listener), no
## Chorling is caged or owned. Gated on the survey note (#38).
## Own state only in flags.chests. Prompt-only, precedent #27-#38.
const DONE := "underroot_lantern_vault_seen"
const SURVEY := "underroot_survey_note_seen"
## Southeast past the survey fork (414,0,-69), where the downward
## road levels at the vault door — clear of the chalk-hand post
## (410,0,-66), Marl's hearth (401,0,-63) and the argument bench
## (408,0,-55).
const AT := Vector3(420, 0, -74)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: seeing the two rows is a moment, not save state.
static var _shown := false

const INTRO := "Past the survey fork, the downward road levels out at a door of root and brass, and somebody — generations of somebodies, by the wear on the stone — has kept two rows of lanterns before it. The left row burns exactly as it was found: old glass, old oil, wicks trimmed to the length the first keeper left them, not one lamp moved. The right row is the same row copied, lamp for lamp, in newer brass, and a traveller's tag hangs from each copy: 'take the pattern, leave the light.' Your Chorling walks the gap between the rows twice, once each way, and hums the same note to both. Then it stops at the one lamp in the dark gap between the rows — unlit, but its glass wiped clean, its wick trimmed, tended by somebody who kept coming back — and sits beside it, humming, until you kneel and relight it, and the row stands whole again."
const REVEAL := "Marl sets the kettle down between the rows, in the exact middle, the way she sets it between the two schools. \"The Lantern Vault,\" she says. \"Everything the deep road remembers is transcribed in there — routes, mostly. Promises with bearings. And every keeper who reaches this door gets asked the same question, sooner or later: do you preserve the transcription exactly as it stands, sealed and untouched — or do you share it, copy it out lamp for lamp so other roads can read by it?\" She pours three cups: one for you, one for her, one for the door, which is either courtesy or habit. \"Preserve, and nothing is lost and nobody new learns. Share, and everybody learns and something always smudges in the copying. Both rows are lit, love. Both keepers were right. That's why the door asks instead of telling.\" Above the lintel, worn smooth by hands, the old carving reads: \"A route is not a place. A route is a promise.\" Marl trims the nearest lamp of each row — one wick left exactly as found, one copied fresh — and both flames stand up together in the still air."
const REVEAL_PRESERVE := "Marl nods toward the left row, the one kept exactly as found. \"You chose preserve, when the door asked you,\" she says. \"Then we'll keep it the way you chose: sealed, exact, and lit. A promise kept in one place is still kept — and when the road needs it, it'll be here, unsmudged, the way you left it.\""
const REVEAL_SHARE := "Marl nods toward the right row, the copied one, tags stirring in the road-wind. \"You chose share, when the door asked you,\" she says. \"Then the pattern travels. Somewhere up the pale road there's a traveller reading by a lamp that started here — smudges and all, it's lit. A promise carried is still a promise.\""
const AGAIN := "The two rows still burn before the vault door, the found row exact and the copied row tagged for travellers, and the carving over the lintel still reads that a route is a promise. Marl, passing with the kettle, trims one lamp from each row without choosing between them. Your Chorling hums the same note to both, and both rows hold their light."
const AGAIN_PRESERVE := "The left row, kept exactly as found, burns a shade steadier tonight — or you imagine it does. Either way, it is kept, and the door remembers how you answered."
const AGAIN_SHARE := "A fresh traveller's tag hangs from the copied row, in handwriting you don't know, from a road you haven't walked. The pattern is travelling, and the door remembers how you answered."

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return SURVEY in flags.get("chests", [])

## Read-only echo of the existing Vault act choice. Returns
## "preserve", "share", or "" — never writes flags.underroot_act.
static func vault_choice(flags: Dictionary) -> String:
	var act: Variant = flags.get("underroot_act", {})
	if act is Dictionary and int(act.get("stage", 0)) == 4:
		var choice := String(act.get("choice", ""))
		if choice in ["preserve", "share"]:
			return choice
	return ""

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["The Lantern Vault", "Past the survey fork, two rows of lanterns burn before a door of root and brass.", AT]
	return []

static func reveal_line(flags: Dictionary) -> String:
	match vault_choice(flags):
		"preserve":
			return REVEAL + "\n\n" + REVEAL_PRESERVE
		"share":
			return REVEAL + "\n\n" + REVEAL_SHARE
	return REVEAL

static func again_line(flags: Dictionary) -> String:
	match vault_choice(flags):
		"preserve":
			return AGAIN + "\n\n" + AGAIN_PRESERVE
		"share":
			return AGAIN + "\n\n" + AGAIN_SHARE
	return AGAIN

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  Preserve, or share" if _shown else "[E]  The Lantern Vault"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Two rows of lanterns"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if not _shown:
			_shown = true
			game.hud.show_dialog("The Lantern Vault", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_shown = false
			game.sfx.play("quest")
			game.hud.show_dialog("Preserve, or Share", reveal_line(game.flags))
		else:
			game.flags.chests.erase(DONE)
			game._deny("The moment could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("The Lantern Vault", again_line(game.flags))
		return true
	return false
