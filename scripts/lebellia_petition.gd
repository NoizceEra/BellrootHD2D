extends RefCounted
## Chapter III petition (story bible III-04, backlog #27): Steward Talla
## asks the council for one calendar for every branch, and tells why — a
## mixed-up calendar once stranded a caravan on a closed road. The
## saddest, most reasonable argument in the game: Talla is sincere, the
## Unison is not wicked, and the calendar quarrel stays a human argument,
## never a cabal's. Witnessing records that you heard her, not that you
## agree; the hearing itself is backlog #28. Optional beat, no gate, no
## reward, no objective, ends on a light. State only in flags.chests.
## Charter kit props (#83) placed in lebellia_charter_props.gd; this
## prompt stands west of the petition desk, at the head of the queue ropes.
const HEARD := "lebellia_talla_petition_heard"
## Southeast of Steward Talla's council spot (420,0,-33), clear of her
## ordinary talk prompt (Lebellia nearby radius 2.5) and of the crown
## ward pocket at (414,0,-37).
const AT := Vector3(424.5, 0, -29.5)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: having heard the story is a moment, not save state.
static var _heard_story := false

const PETITION_LINE := "Steward Talla is feeding petitions into the drop-slot box one at a time, squaring each page against the desk edge before it falls, the way you would tuck in something sleeping. \"One calendar,\" she says, without looking up. \"For every branch. That is the whole of my petition, and I have written it forty-one times.\" She sets the forty-second down. \"Years ago a caravan read the closing of the lower road in Willowmere's count, and the road-keepers had shut it in Lebellia's. Both counts were honest. Both were kept faithfully, by good people, in good ink. The caravan waited nine days at a gate that had already closed, in the rain, with a baby coming and the medicine on the other side. Nobody was wicked, Bellkeeper. That is the worst of it. Nobody was wicked, and it still happened.\" She looks at the queue ropes, the waiting bench, the whole patient machinery of asking. \"I do not want one song. I do not want one anything, except this: that when we tell each other a road is open, we are counting the same days.\""
const WITNESS_LINE := "You sign the witness line — not for the petition, not against it, just: heard, in full, by a Bellkeeper who walked the Inner Roads to get here. Talla reads the signature twice. \"Heard is not nothing,\" she says quietly. \"Most petitions die of nobody hearing them all the way to the end.\" She stamps the page, squares it against the desk edge, and feeds it into the box. Then she lights the queue-rope lantern though the council steps are bright, \"for whoever is still deciding whether to come and ask.\""
const AGAIN := "The petition desk is squared and ready, forty-third blank page on top. The queue-rope lantern burns in broad daylight for whoever is still deciding whether to come and ask. Talla's handwriting on the witness line is small and exact: heard, in full."

static func heard(flags: Dictionary) -> bool:
	return HEARD in flags.get("chests", [])

static func objective(_flags: Dictionary) -> Array:
	return []

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not heard(game.flags):
		if _near(game, RADIUS):
			return "[E]  Witness Talla's petition" if _heard_story else "[E]  Steward Talla's petition desk"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  The petition desk"
	return ""

static func interact(game: Node) -> bool:
	if not heard(game.flags) and _near(game, RADIUS):
		var chain: GDScript = load("res://scripts/story_chain.gd")
		if not chain.city_ready(game.flags, "petition"):
			game.hud.show_dialog("Steward Talla", chain.city_wait(game.flags))
			return true
		if not _heard_story:
			_heard_story = true
			game.hud.show_dialog("Steward Talla", PETITION_LINE)
			return true
		game.flags.chests.append(HEARD)
		if game.save_game():
			_heard_story = false
			game.sfx.play("quest")
			game.hud.show_dialog("Steward Talla", WITNESS_LINE)
		else:
			game.flags.chests.erase(HEARD)
			game._deny("The witness line could not be saved. Please try again.")
		return true
	if heard(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("Steward Talla", AGAIN)
		return true
	return false
