extends RefCounted
## Chapter IV, the Refuge (backlog #34): below the survey lift, the
## salamanders keep a hearth in the warm dark, and Marl — springkeeper,
## refuge-keeper, and cheerful Makers engineer all at once (owner
## rounds 9-16) — says the line Sallow promised: "Welcome. Keep your
## hands warm." She means it as more than weather: down here, keeping
## a thing warm and keeping it understood are different jobs, and only
## one of them is finished. The two schools' argument is foreshadowed
## (her springkeeper's apron over a Makers tool-roll) but not staged —
## that is the next beat, and the game never settles it. What the lamps
## are, what hums, and who built any of it stay unanswered. Gated on
## the lift descent (#33, itself gated on Northwatch #32 — nothing
## soft-locks). No reward; ends on a light. State only in flags.chests.
## Prompt-only scene, precedent #27-#33.
const DONE := "lebellia_underroot_refuge_welcomed"
const LIFT := "lebellia_underroot_lift_descended"
const ROOK := "lebellia_rook_met"
## Southeast of the lift platform spot (395,0,-57), clear of its
## prompt and of the Northwatch gate spot (389,0,-52).
const AT := Vector3(401, 0, -61)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: being welcomed is a moment, not save state.
static var _shown := false

const INTRO := "Sallow sends the cage down a second time, slower, the way you carry soup. At the bottom the lamplit dark opens into a hearth-room built against the root: low benches, a kettle with opinions, shelves of labelled jars, and salamanders moving through the warm gloom like it is simply weather they happen to like. One of them looks up from a workbench — springkeeper's apron over a tool-roll, a wrench in one hand and a soup ladle in the other, neither put down for the other. \"Marl,\" she says. \"Springkeeper when the water's asking, Makers when the machines are, refuge-keeper when somebody's cold. Which is you, just now.\" She presses a warmed stone into your hands before you can think of a polite refusal. \"Welcome. Keep your hands warm.\""
const WELCOME := "The stone is warm all the way through, and Marl watches you notice, pleased the way engineers are pleased by a hinge. \"Everything down here is like that,\" she says. \"Warm first, explained later, if ever. My grandmother kept this hearth and swore the springs did it. My other grandmother kept the tool-roll and swore the old machines did.\" She stirs the kettle with the wrench, entirely unbothered. \"I keep both grandmothers. Down here we preserve what we can't yet understand — that's the whole job, Bellkeeper. Anybody who tells you they've finished understanding it is selling something.\" Your Chorling settles by the hearth and hums, soft and content, and the lamps around the room seem — only seem — to lean their light a little closer. Marl ladles you soup you did not ask for and would not trade. \"Eat. Then we'll argue properly, all of us, the way family does. The hearth stays lit either way.\""
const WELCOME_ROOK_NOTE := "Marl nods at the pencilled map under your arm. \"Rook's edges,\" she says. \"He came down once, years back, and drew the hearth-room from memory — got the kettle wrong, got the welcome right. Tell him the stone trick still works on Bellkeepers.\""
const AGAIN := "Marl is elbow-deep in something brass that ticks when it shouldn't, kettle steaming beside her. \"Hands warm?\" she asks, without looking up. \"Good. Then you're qualified for everything down here except certainty.\" Your Chorling hums by the hearth, and the nearest lamp burns steady over the bench, warm as ever, explained as never."

static func done(flags: Dictionary) -> bool:
	return DONE in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return LIFT in flags.get("chests", [])

static func objective(flags: Dictionary) -> Array:
	if available(flags) and not done(flags):
		return ["The Refuge Below", "Below the survey lift, Marl keeps the salamanders' hearth. Go down and be welcomed properly.", AT]
	return []

static func welcome_line(flags: Dictionary) -> String:
	if ROOK in flags.get("chests", []):
		return WELCOME + "\n\n" + WELCOME_ROOK_NOTE
	return WELCOME

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not done(game.flags):
		if _near(game, RADIUS):
			return "[E]  Go down to the Refuge" if _shown else "[E]  The Refuge below"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Marl, refuge-keeper"
	return ""

static func interact(game: Node) -> bool:
	if not available(game.flags):
		return false
	if not done(game.flags) and _near(game, RADIUS):
		if not _shown:
			_shown = true
			game.hud.show_dialog("Marl", INTRO)
			return true
		game.flags.chests.append(DONE)
		if game.save_game():
			_shown = false
			game.sfx.play("quest")
			game.hud.show_dialog("Marl", welcome_line(game.flags))
		else:
			game.flags.chests.erase(DONE)
			game._deny("The welcome could not be saved. Please try again.")
		return true
	if done(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Marl", AGAIN)
		return true
	return false
