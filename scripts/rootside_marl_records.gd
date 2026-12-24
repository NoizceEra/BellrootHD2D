extends RefCounted
## Chapter IV (backlog #34, IV-02): at the Rootside Refuge hearth,
## Marl — salamander refuge-keeper and Makers engineer — keeps her
## ledger by hand: who came down, who went back up, soup counts,
## lamp oil. Rook pencils what he hasn't walked and trusts copies
## to survive when roads don't. They disagree, fondly, and both are
## partly right; the player witnesses and carries a page each way
## rather than picking a winner. Ends with Marl's ask-to-walk
## promise (Orra #81 / Rook #95 pattern): the mechanical
## recruitment it promised now lives in data.gd COMPANIONS
## (backlog #50 — Marl waits east of the hearth once PROMISED is
## set, one party-of-two slot, swaps with Orra/Rook/Rowan).
## Gated on the lift descent (#33);
## works whether or not Rook was met in Chapter III, so nothing
## soft-locks. No reward, ends on a light, no mystery answered —
## who lights the lamps stays unasked-and-unanswered. State only in
## flags.chests. Prompt-only scene, precedent #27-#33.
const HEARD := "rootside_marl_records_heard"
const PROMISED := "rootside_marl_ask_promised"
const LIFT := "lebellia_underroot_lift_descended"
const ROOK := "lebellia_rook_met"
## Rootside Refuge hearth (owner round 21: the scene lives in the Underroot, not in
## Lebellia). World position; see scripts/underroot/routes.gd CENTERS.
const AT := Vector3(744, 0, 301.6)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: hearing the disagreement is a moment, not save state.
static var _heard := false

const INTRO := "Below the lift, where the root-walls curve into something almost like a room, a hearth is burning in a stone ring and a salamander in a hearth apron is writing in a ledger the size of a doorstop, tongue-tip out in concentration. \"Marl,\" she says, without looking up. \"Refuge-keeper. Engineer, when the pipes agree. Keep your hands warm, Bellkeeper — I mean it as more than weather.\" She turns the ledger so you can see: columns in a round, unhurried hand. Who came down. Who went back up. Soup, ladles, counted twice. Lamp oil, to the spoonful. \"Kept by hand, every night, by whoever's warm enough to hold the pen. A record you can argue with over soup.\" She taps a pencilled page tucked in the back, all honest edges and question marks. \"Rook sends these down. Copies of copies. He pencils roads he hasn't walked and trusts the pencil to survive what the road doesn't.\" She snorts, fond as anything. \"We disagree about records, him and me. He says a copy in three places can't be lost. I say a page nobody's hands remember is already half lost. We're both right, which is the annoying part.\""
const INTRO_ROOK_NOTE := "Marl looks you over, approving. \"You smell of reading halls,\" she says. \"You've met him, then. Did he put the leaf back? He writes me that he put the leaf back. In pencil. As if I wouldn't keep it in ink.\""
const INTRO_UNMET_NOTE := "\"You haven't met him,\" Marl says, reading it off you somehow. \"Young rat, apprentice archivist up in Lebellia, going straight at a heroic pace. If you do meet him, tell him the soup count disagrees with his copy, and mine has the ladles to prove it.\""
const PROMISE := "\"Carry something for the disagreement, then,\" Marl says, and gives you two pages: Rook's pencilled copy, to come back down with you next descent, and one of her kept pages, ink still tacky, to go up. \"Not to settle it. Settling's not the job. The job is both pages arriving.\" She closes the ledger with the care of someone tucking in a child. \"I've kept this hearth eleven years, Bellkeeper. I know every pipe by its complaining. But there's roads below I've only ever read in other folks' handwriting — his pencil, mostly. When you walk them properly, may I walk a stretch with you? Not to leave the refuge. To come back to it knowing more than the ledger does.\" \"Then we walk,\" you say, \"when the road calls.\" Marl nods once, satisfied, and turns the hearth lamp up a notch, so its light reaches the lift platform and the first root-wall beyond. \"There,\" she says. \"So both pages can find their way.\" Your Chorling settles by the hearth stones, humming low, and Marl — without looking up from her columns — hums along, a half-note under, the way you harmonise with someone you intend to keep."
const AGAIN := "Marl is counting ladles against the ledger, soup steam curling past her gills. \"Copies up, kept pages down, hands warm,\" she says. \"Rook still disagrees. So do I. The hearth lamp's lit for both of us. When the road calls, Bellkeeper, I keep my walking boots by the door.\""

static func done(flags: Dictionary) -> bool:
	return PROMISED in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return LIFT in flags.get("chests", [])

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["Kept by Hand", "Marl keeps the Rootside Refuge hearth — and its ledger.", AT]
	return []

static func intro_line(flags: Dictionary) -> String:
	if ROOK in flags.get("chests", []):
		return INTRO + "\n\n" + INTRO_ROOK_NOTE
	return INTRO + "\n\n" + INTRO_UNMET_NOTE

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  Carry both pages" if _heard else "[E]  Marl at the refuge hearth"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Marl's hearth lamp"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if not _heard:
			_heard = true
			game.hud.show_dialog("Marl, Refuge-Keeper", intro_line(game.flags))
			return true
		game.flags.chests.append(HEARD)
		game.flags.chests.append(PROMISED)
		if game.save_game():
			_heard = false
			game.sfx.play("quest")
			game.hud.show_dialog("Marl, Refuge-Keeper", PROMISE)
		else:
			game.flags.chests.erase(HEARD)
			game.flags.chests.erase(PROMISED)
			game._deny("Marl's promise could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Marl, Refuge-Keeper", AGAIN)
		return true
	return false
