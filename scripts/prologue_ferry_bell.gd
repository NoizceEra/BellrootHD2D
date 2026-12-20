extends RefCounted
## Prologue beat (story bible, Prologue · The Garden Wall): the
## turtle ferry's morning bell, heard through the garden wall on
## the perfect morning. Audit (wave 8): the parcel (#321), the
## Drizzlet join, the villager morning lines and Pebble's return
## (post-rain bridge) are built, but the bible's turtle ferry --
## the frogs' one talking-neighbour through the wall -- had no
## playable moment before the rain. This is that first hearing:
## listen at the wall, carry the ferry's greeting to Fern (who
## mends the street walls around the roots), then answer the bell
## at the gate. State lives only in flags.chests string keys plus
## one existing flags.testimonies entry, so saves load unchanged;
## the beat never gates the opening (no objective until the
## greeting is in hand, Wren's talk and the Rain Bell chain work
## in any order, and a save past the rain -- even past Pebble's
## return -- can still play it as a keepsake). Pebble's gate
## prompt is checked first in game.gd, so this never shadows it.
## No open mystery is answered: who built the wall, and why, are
## left exactly as unsaid as the ferry leaves them.
const Lore = preload("res://scripts/lore.gd")
const VOICE_ID := "garden-wall-ferry"
const HEARD := "prologue_ferry_heard"
const GREETED := "prologue_ferry_greeted"
const ANSWERED := "prologue_ferry_answered"
## Garden-wall gate emblem (scenery.gd at (-15.5, 0, -12)), clear
## of Pebble's gate spot (-17.2, 0, -15) so the two beats keep
## separate prompts even after the wall opens.
const WALL_AT := Vector3(-15.5, 0, -12.0)
const RADIUS := 1.9
## Fern the street gardener walks a short loop; her live position
## comes from town.npc_position, never a baked copy.
const FERN_ID := "street-gardener"
const FERN_RADIUS := 2.1

const HEAR_LINE := "The garden wall is all hedge and warm stone here, and the morning on this side of it is perfect, and then -- from the other side, where no Chimecross road goes -- a bell rings. Not a tower bell. A small, round, travelling bell, rung twice, the way you knock on a door you are fond of. A voice follows it through the hedge, old and slow and entirely unsurprised to find a frog listening: \\\"Morning, garden. Ferry's in. Water's kind, road's where we left it.\\\" A pause. \\\"You'd be the Bellkeeper, by the listening. Tell Fern who mends your walls: the roots that come through the stones are welcome on our side. They hold our bank up. We never did thank her.\\\" The bell rings once more, softer, and the far side goes back to being only birdsong and water you cannot see."
const HEAR_AGAIN := "Through the hedge: water, birdsong, and now and then the small round bell of a ferry that keeps its own hours. The greeting for Fern is still yours to carry."
const GREET_LINE := "Fern listens with her trowel stopped mid-air, which for Fern is a kind of shouting. \\\"The ferry said that? About my roots?\\\" She looks at the wall stones, at the green threads working through every gap she has ever mended around instead of against. \\\"All these years I thought I was just being soft about them.\\\" She presses a sprig of the wall-herb into your hand, roots and all, wrapped in a damp leaf. \\\"Then take this back to the gate for me. Plant it where their side can reach it. Tell them the garden says morning back -- and the kettle, when there's a road for it, is on.\\\""
const GREET_AGAIN := "Fern is mending around a root with unusual ceremony. \\\"Plant it where their side can reach it,\\\" she says. \\\"And Bellkeeper -- knock twice. Manners travel.\\\""
const ANSWER_LINE := "You plant Fern's sprig in the soft earth at the foot of the wall, where the roots go through, and knock twice on the warm stone. For a moment: only the perfect morning, doing its perfect best. Then the little ferry bell answers -- twice, fond as a door-knock -- and the voice comes through the hedge, pleased as anything: \\\"There she is. Tell Fern the bank holds, the water's kind, and the ferry will keep ringing the garden awake until the garden rings back.\\\" Somewhere beyond the wall a lantern is lit, though the sun is up, and its light finds the gap in the hedge and stays there, like a held hand. The wall is still a wall. It feels, this morning, a little more like a fence between neighbours."
const ANSWER_AGAIN := "Fern's sprig has taken at the foot of the wall, green on both sides of the stone. Now and then, from the far side, a small round bell rings twice -- and the gate lantern, lit though the sun is up, answers in its own way."
const DONE_AGAIN := "The sprig Fern sent grows through the wall stones, and the ferry bell rings the garden awake most mornings. Somebody on the far side always knocks back."

static func stage(flags: Dictionary) -> String:
	var chests: Array = flags.get("chests", [])
	if ANSWERED in chests:
		return "answered"
	if GREETED in chests:
		return "answer"
	if HEARD in chests:
		return "greet"
	return "listen"

## Objective pointer for quest_info. Empty until the greeting is
## in hand, so discovery is by the wall-side prompt and the
## opening chain is never hijacked.
static func objective(flags: Dictionary) -> Array:
	match stage(flags):
		"greet":
			return ["The Ferry Bell", "Carry the turtle ferry's greeting to Fern, who mends the street walls.", Vector3(-8.5, 0, 2.8)]
		"answer":
			return ["The Ferry Bell", "Plant Fern's sprig at the garden wall and knock twice.", WALL_AT]
	return []

static func _near(game: Node, at: Vector3, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= radius

static func _near_fern(game: Node) -> bool:
	return is_instance_valid(game.player) and is_instance_valid(game.town) \
		and game.player.global_position.distance_to(game.town.npc_position(FERN_ID)) <= FERN_RADIUS

static func prompt(game: Node) -> String:
	match stage(game.flags):
		"listen":
			if _near(game, WALL_AT, RADIUS):
				return "[E]  Listen at the garden wall"
		"greet":
			if _near_fern(game):
				return "[E]  Tell Fern the ferry's greeting"
			if _near(game, WALL_AT, RADIUS):
				return "[E]  The ferry bell"
		"answer":
			if _near(game, WALL_AT, RADIUS):
				return "[E]  Plant the sprig and knock twice"
			if _near_fern(game):
				return "[E]  Fern and the wall roots"
		"answered":
			if _near(game, WALL_AT, RADIUS):
				return "[E]  The ferry bell"
	return ""

## Commit one stage key (and, on first hearing, the testimony)
## transactionally: a failed save rolls both back whole.
static func _commit(game: Node, key: String, testimony: bool = false) -> bool:
	var added_key := false
	var added_voice := false
	if not key in game.flags.chests:
		game.flags.chests.append(key)
		added_key = true
	if testimony and Lore.VOICES.has(VOICE_ID) and not VOICE_ID in game.flags.testimonies:
		game.flags.testimonies.append(VOICE_ID)
		added_voice = true
	if game.save_game():
		if added_voice:
			game.sfx.play("quest")
			game.hud.toast("An oral history was recorded in your journal")
		return true
	if added_key:
		game.flags.chests.erase(key)
	if added_voice:
		game.flags.testimonies.erase(VOICE_ID)
	game._deny("The ferry bell's story could not be saved. Please try again.")
	return false

static func interact(game: Node) -> bool:
	match stage(game.flags):
		"listen":
			if _near(game, WALL_AT, RADIUS):
				if _commit(game, HEARD, true):
					game.hud.show_dialog("A Voice Through the Wall", HEAR_LINE)
				return true
		"greet":
			if _near_fern(game):
				if _commit(game, GREETED):
					game.hud.show_dialog("Fern", GREET_LINE)
				return true
			if _near(game, WALL_AT, RADIUS):
				game.hud.show_dialog("The Ferry Bell", HEAR_AGAIN)
				return true
		"answer":
			if _near(game, WALL_AT, RADIUS):
				if _commit(game, ANSWERED):
					game.sfx.play("quest")
					game.hud.show_dialog("The Ferry Bell", ANSWER_LINE)
				return true
			if _near_fern(game):
				game.hud.show_dialog("Fern", GREET_AGAIN)
				return true
		"answered":
			if _near(game, WALL_AT, RADIUS):
				game.hud.show_dialog("The Ferry Bell", DONE_AGAIN if "pebble_returned" in game.flags.chests else ANSWER_AGAIN)
				return true
	return false
