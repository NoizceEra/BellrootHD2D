extends RefCounted
## Chapter V, the eastern waystation (backlog #40, beat V-04):
## Sedge's lantern still lit at the waystation shrine, his note
## pinned beside it, Chorlings circling as small lights. Sedge is
## alive and gone east; the note proves a route, not an ending.
## Gated on the survey note (#38) and the Windgrass courier + owl
## records, so the shrine is read on the way to confirming the
## waystation record, never instead of it. No mystery answered,
## no Chorling caged or owned. Own state only in flags.chests.
## Prompt-only, precedent #27-#39; shrine prop already placed by
## story_kit_props (waystation_lantern_shrine, local 21,11).
const DONE := "plains_waystation_lantern_seen"
const SURVEY := "underroot_survey_note_seen"
## Windgrass CENTER (1450,0,400) + shrine local (21,0,11), clear
## of the waystation automaton site (1478,0,405) and supply cache.
const AT := Vector3(1471, 0, 411)
const RADIUS := 2.2
# The shrine has a physical footprint; the same reachable ring must also
# admit the settled reread (no extra interaction or reward).
const AGAIN_RADIUS := RADIUS

## In-memory only: reading the note is a moment, not save state.
static var _shown := false

const INTRO := "The eastern waystation is mostly wind: canvas, crates, a bench shelter, grass running east in long green weather. And at the shrine beside the road, a lantern is burning in full daylight, trimmed and tended, with oil flasks set ready in a row. You know that flame the way you know a handwriting. Half-full, amber and patient. Sedge's lantern, still lit, all the way out here under the open sky. Pinned beside it, under a stone against the wind, is a note in a surveyor's square hand. Your Chorling rises and circles the shrine once, slowly, and somewhere in the grass other small lights answer — road-friends, the foxes call them — circling too, unowned and unbothered. One drops a dewberry at the shrine, takes another from the grass, and is gone east; a second carries one west, toward Rowan's post — a relay, frog to frog by small bright courier, carrying the road's mood with the fruit. Whoever walks this road, the Chorlings already know, and the news travels kindly."
const NOTE := "The note is short, because Sedge writes the way he walks. \"Route surveyed. Out, not down. Lantern lit for whoever follows; oil half-full, as it should be. If you are reading this, the road held. Keep walking it kindly. — S.\" No farewell, no mystery, no instructions for the end of anything. Just a working note from a frog who went east and expected, reasonably, that somebody kind would come after. You add a drop of oil — no more; half-full is how he likes it — and trim the wick the way Marl taught the row, and the flame stands up in the wind and does not go out. Behind you the waystation waits to record the route. Ahead, the grass keeps going, and every lantern on it is somebody's promise kept in public."
const AGAIN := "Sedge's lantern still burns at the waystation shrine, half-full and tended, the note still pinned under its stone against the wind. The road-friends circle in the grass at dusk, small lights going about their own business. Out, not down. The road held."

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func records(flags: Dictionary) -> int:
	var state: Variant = flags.get("underroot_windgrass", {})
	if state is Dictionary:
		var rec: Variant = state.get("records", [])
		if rec is Array:
			return rec.size()
	return 0

static func available(flags: Dictionary) -> bool:
	return SURVEY in flags.get("chests", []) and records(flags) >= 2

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["Sedge's Lantern", "At the eastern waystation shrine, a familiar lantern is still lit.", AT]
	return []

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  Read Sedge's note" if _shown else "[E]  Sedge's lantern"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Still lit"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if not _shown:
			_shown = true
			game.hud.show_dialog("The Eastern Waystation", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_shown = false
			game.sfx.play("quest")
			game.hud.show_dialog("Out, Not Down", NOTE)
		else:
			game.flags.chests.erase(DONE)
			game._deny("The moment could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Sedge's Lantern", AGAIN)
		return true
	return false
