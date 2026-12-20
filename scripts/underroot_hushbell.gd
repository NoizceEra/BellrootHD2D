extends RefCounted
## Chapter IV (backlog #35, beat IV-03): southwest of the survey
## lift, a row of tended lanterns and the Hushbell — a bell heard
## as stillness, in the Quiet Chorus thread (Cantor Lull's
## moss-wrapped clappers, Hushcap going still: listen first). The
## Lantern Keeper shows you one lantern kept apart: Sedge's, still
## half-full of oil. Sedge is alive and gone east (ledger leaf,
## Wren's letter); the lantern is trimmed for a return that is
## expected, never mourned. Emotional reveal, not explanatory:
## who lights the Underroot lamps stays unanswered, as do all the
## open mysteries. Gated only on the lift descent (#33) so slices
## stay independent. No reward; ends on a light. State only in
## flags.chests. Prompt-only scene, precedent #27-#33.
const DONE := "underroot_hushbell_seen"
const LIFT := "lebellia_underroot_lift_descended"
## Southwest of the lift spot (395,0,-57), clear of it, of the
## Northwatch gate (389,0,-52), of the observatory door
## (393,0,-55.6), and of the refuge hearth southeast of the lift.
const AT := Vector3(387, 0, -63)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: being shown the row is a moment, not save state.
static var _shown := false

const INTRO := "Southwest of the lift, where the lower road bends out of the wind, somebody keeps a row of lanterns on a low stone shelf — a dozen of them, each trimmed, each labelled in pencil, not with names but with tea: 'two sugars, no fuss.' 'Weak, and don't apologise for it.' Above the shelf hangs a bell with no rope, and when the road-wind moves through it, it does not ring. It hushes. The whole bend of road goes still the way Hushcap goes still, the way Cantor Lull's choir was almost not a sound at all, and in the stillness you can hear your own listening. The Lantern Keeper, polishing a chimney glass with the corner of a very clean apron, nods at you without breaking the quiet. \"Hushbell,\" she says, at last, softly. \"Rings the other way. Most folks walk straight through it talking. You stopped. That's the whole trick, and it's not a trick.\""
const REVEAL := "She sets the chimney glass down and takes one lantern from the end of the shelf — kept apart from the row, on its own little bracket, with no tea label at all. \"This one's not for the road,\" she says. \"It's Sedge's.\" The oil in it stands exactly half-full, amber and patient. \"He left it with me the morning he went east. Said, keep it trimmed, I'll want it for the walk back, and don't let anybody make a speech over it. So I trim it. Every week, whether it needs it or not — mostly it doesn't; he keeps a tidy wick, that one.\" She says it the way you talk about somebody expected for supper, not somebody gone. \"Alive, east, and particular about his oil level. Half-full is how he likes it. Says a full lantern is a lantern that isn't planning to go anywhere.\" Your Chorling has gone very still beside the bracket, and hums one low note; the Hushbell hushes around it, and the note settles into the stillness like a stone into a pond that was waiting for it. The Keeper strikes a match, trims the wick a hair shorter, and lights Sedge's lantern early, though the road is bright enough. \"For the walk back,\" she says. \"Whenever he gets to it.\""
const AGAIN := "The Lantern Keeper is relabelling a lantern — 'one sugar, now, apparently' — and Sedge's lantern burns on its bracket at the end of the shelf, oil still standing half-full, trimmed for a walk back that is expected, not mourned. The Hushbell hushes as the road-wind moves through it, and for a moment the whole bend of road is listening first."

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return LIFT in flags.get("chests", [])

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["The Hushbell", "Southwest of the survey lift, a row of tended lanterns — and a bell you hear as stillness.", AT]
	return []

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  Listen to the Hushbell" if _shown else "[E]  The row of lanterns"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  The Lantern Keeper"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if not _shown:
			_shown = true
			game.hud.show_dialog("The Lantern Keeper", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_shown = false
			game.sfx.play("quest")
			game.hud.show_dialog("The Lantern Keeper", REVEAL)
		else:
			game.flags.chests.erase(DONE)
			game._deny("The moment could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("The Lantern Keeper", AGAIN)
		return true
	return false
