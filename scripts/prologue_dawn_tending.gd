extends RefCounted
## Prologue depth beat (story bible, Prologue · The Garden Wall):
## the morning after the ferry bell was answered (#345), Fern's
## wall-herb sprig has taken root along the north garden wall --
## and somebody on the far side has been tending their half of it.
## Gated strictly after prologue_ferry_answered so the sequence
## holds; two stages (notice the sprig, tell Fern) plus a keepsake
## repeat. State lives only in flags.chests string keys, so saves
## load unchanged; no reward, no objective until the sprig is
## noticed, and the opening chain is never hijacked. The sprig bed
## sits along the wall segment well clear of the ferry emblem and
## Pebble's gate, so no prompt shadows another. No open mystery is
## answered: who built the wall, and why, stay unsaid; the far side
## is only ever a neighbour with a watering can.
const Ferry = preload("res://scripts/prologue_ferry_bell.gd")
const NOTICED := "prologue_dawn_sprig_noticed"
const TENDED := "prologue_dawn_tending_done"
## North garden-wall segment (scenery.gd segments at z=-20.5);
## clear of the ferry emblem (-15.5, 0, -12) and Pebble's gate
## (-17.2, 0, -15).
const SPRIG_AT := Vector3(-11.5, 0, -19.2)
const RADIUS := 1.9
const FERN_ID := "street-gardener"
const FERN_RADIUS := 2.1

const NOTICE_LINE := "Fern's sprig has taken. Overnight, the way wall-herb does when it has decided a place is home: roots through the stones, leaves up on both sides of the wall, and one pale flower opened at first light -- turned, all of it, toward the far side, though the sun comes up on yours. The earth on your side is damp. You did not water it. Fern did not water it; Fern waters at dusk, and says so often. Which means somebody beyond the hedge reached through in the grey before morning with a can, and watered a frog's herb, and left the soil neat. As you stand there the little ferry bell rings twice, fond as a door-knock, and the old voice comes through, pleased and unsurprised: \"Morning, garden. She's taken. We gave her a drink. Neighbours do.\" A pause. \"Tell Fern her roots hold our bank and her flower faces our ferry. We are keeping both.\""
const NOTICE_DRIZZLET := " Beside you, Drizzlet -- who came and went as Chorlings do, owing nobody the staying -- hums one low rain-note at the wet earth, approves of the whole arrangement, and goes back to inspecting a dewdrop like it owes him money."
const NOTICE_AGAIN := "The sprig's flower faces the far side, the earth is damp on both sides of the stone, and the news is still yours to carry to Fern."
const TELL_LINE := "Fern hears it standing very still, trowel down, which for Fern is a kind of singing. \"Watered it. In the grey. Through my wall.\" She says *my wall* the way other frogs say *my house*, and then, softer: \"Our wall, then. If they're tending their half, it's ours.\" She fetches the small blue cup from her mending basket -- the one with the chip she will not throw away -- fills it at the pump, and presses it into your hands. \"Set it by the sprig, Bellkeeper. Full, every morning you pass. If a road ever opens, the kettle's on; until then, the cup is. That's how neighbours start.\" And as you turn back toward the wall the first true light comes over the hedge and finds the pale flower and the gate lantern together, and for a moment the garden and whatever lies beyond it are lit by exactly the same morning."
const TELL_AGAIN := "Fern is mending around a root with unusual ceremony. \"Cup by the sprig,\" she says. \"Full. Every morning you pass. Neighbours, Bellkeeper.\""
const DONE_AGAIN := "The sprig grows through the wall stones, flower to the ferry side, and the small blue cup by its roots is full. Some mornings it is fuller than you left it. Somebody on the far side always knocks back."

static func stage(flags: Dictionary) -> String:
	var chests: Array = flags.get("chests", [])
	if TENDED in chests:
		return "tended"
	if NOTICED in chests:
		return "tell"
	if Ferry.ANSWERED in chests:
		return "notice"
	return "locked"

## Objective pointer for quest_info. Empty until the sprig is
## noticed, so discovery is by the wall-side prompt and the
## opening chain is never hijacked.
static func objective(flags: Dictionary) -> Array:
	if stage(flags) == "tell":
		return ["Dawn Tending", "Tell Fern the far side has been watering her sprig.", Vector3(-8.5, 0, 2.8)]
	return []

static func _near(game: Node, at: Vector3, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= radius

static func _near_fern(game: Node) -> bool:
	return is_instance_valid(game.player) and is_instance_valid(game.town) \
		and game.player.global_position.distance_to(game.town.npc_position(FERN_ID)) <= FERN_RADIUS

static func prompt(game: Node) -> String:
	match stage(game.flags):
		"notice":
			if _near(game, SPRIG_AT, RADIUS):
				return "[E]  Fern's sprig, at first light"
		"tell":
			if _near_fern(game):
				return "[E]  Tell Fern about the sprig"
			if _near(game, SPRIG_AT, RADIUS):
				return "[E]  The sprig at the wall"
		"tended":
			if _near(game, SPRIG_AT, RADIUS):
				return "[E]  The sprig and the blue cup"
	return ""

## Commit one stage key transactionally: a failed save rolls it
## back whole, so the beat can simply be played again.
static func _commit(game: Node, key: String) -> bool:
	if key in game.flags.chests:
		return true
	game.flags.chests.append(key)
	if game.save_game():
		return true
	game.flags.chests.erase(key)
	game._deny("The dawn tending could not be saved. Please try again.")
	return false

static func interact(game: Node) -> bool:
	match stage(game.flags):
		"notice":
			if _near(game, SPRIG_AT, RADIUS):
				if _commit(game, NOTICED):
					var line := NOTICE_LINE
					if str(game.flags.get("companion", "")) == "drizzlet":
						line += NOTICE_DRIZZLET
					game.hud.show_dialog("Dawn Tending", line)
				return true
		"tell":
			if _near_fern(game):
				if _commit(game, TENDED):
					game.sfx.play("quest")
					game.hud.show_dialog("Fern", TELL_LINE)
				return true
			if _near(game, SPRIG_AT, RADIUS):
				game.hud.show_dialog("Dawn Tending", NOTICE_AGAIN)
				return true
		"tended":
			if _near(game, SPRIG_AT, RADIUS):
				game.hud.show_dialog("Dawn Tending", DONE_AGAIN)
				return true
	return false
