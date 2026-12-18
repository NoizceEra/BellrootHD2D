extends RefCounted
## Chapter I -> II bridge: Pebble the lost turtle hatchling comes home.
## Owner beat (story bible, BEATS_II_V): the hatchling's return opens the
## garden wall; Orra is Pebble's grandparent. Unlocks after the rain returns
## (flags.done) so it can never disturb the opening. State lives only in
## flags.chests string keys, so existing saves load unchanged and no travel
## is hard-gated: Willowmere stays reachable exactly as before, this beat is
## the narrative unlock and the pointer. No open mystery is answered here:
## the wall is shown as kind, and why it was built is left unsaid.
const FOUND := "pebble_found"
const RETURNED := "pebble_returned"
## North edge of the Chimecross mill pond (scenery pond at (-11, 18)).
const HATCHLING_AT := Vector3(-11.0, 0, 14.2)
## Just inside the garden wall gate prop placed by the Chimecross story kit
## (scenery.gd _chimecross_story, gate at (-19.5, -15), collider radius 1.6).
const GATE_AT := Vector3(-17.2, 0, -15.0)
const RADIUS := 2.3

const FIND_LINE := "Wet grass, a shell no bigger than a teacup, and two very serious eyes. \"Pebble,\" the hatchling says, as if that explains everything. \"Pebble went through the little gap. Pebble could not find the little gap back.\" The rain has made the whole garden smell like home, and still the small feet point west, toward the wall. \"Walk with Pebble? Pebble walks slow. That is the correct speed.\""
const FIND_AGAIN := "Pebble waits in the wet grass, patient as a stone that has decided to be a friend. \"Gate is west,\" Pebble says. \"Grandmother is west of the gate. Pebble counted.\""
const GATE_HINT := "The garden wall gate stands open, and the lantern beside it is lit though nobody in Chimecross remembers lighting it. From the other side, an old turtle voice, tired and hopeful: \"If a small shell comes this way, frog, tell it the kettle is on. Tell it Grandmother Orra has not stopped listening.\""
const RETURN_LINE := "Orra comes through the gate at a speed no turtle admits to, and stops, and breathes, and rests her great head gently against the little shell. \"There you are. There you are.\" Pebble says, \"The frogs kept the rain off.\" Orra looks at you then, and at the wall, and something old and kind passes between the three of you. \"This wall kept everyone safe,\" she says. \"It was never meant to keep anyone lonely.\" She lights the gate lantern with her own hands. \"When you are ready, Bellkeeper, come down to Willowmere. The ferry knows your name now. We will put the kettle on.\""
const RETURN_AGAIN := "The gate lantern burns steady. Turtles pass through now with parcels and news, and every one of them nods to you like family. Down the road, Willowmere waits with its kettle on."

static func stage(flags: Dictionary) -> String:
	if not bool(flags.get("done", false)):
		return "locked"
	var chests: Array = flags.get("chests", [])
	if RETURNED in chests:
		return "returned"
	if FOUND in chests:
		return "return"
	return "find"

## Objective pointer for quest_info. Empty while locked; after the return it
## points onward to Willowmere (the caller decides when to surface it, so it
## never replaces the main chain for good).
static func objective(flags: Dictionary) -> Array:
	match stage(flags):
		"find":
			return ["A Light at the Garden Wall", "Something small is calling in the wet grass by the mill pond.", HATCHLING_AT]
		"return":
			return ["A Light at the Garden Wall", "Walk Pebble home to the garden wall gate, west of the village.", GATE_AT]
		"returned":
			return ["The Road to Willowmere", "Orra's ferry waits at Willowmere. The kettle is on.", GATE_AT]
	return []

static func _near(game: Node, at: Vector3) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= RADIUS

static func prompt(game: Node) -> String:
	match stage(game.flags):
		"locked":
			return ""
		"find":
			if _near(game, HATCHLING_AT):
				return "[E]  Look in the wet grass"
			if _near(game, GATE_AT):
				return "[E]  Listen at the garden wall"
		"return":
			if _near(game, GATE_AT):
				return "[E]  Bring Pebble to the gate"
			if _near(game, HATCHLING_AT):
				return "[E]  Pebble"
		"returned":
			if _near(game, GATE_AT):
				return "[E]  The garden wall gate"
	return ""

static func _commit(game: Node, key: String) -> bool:
	if key in game.flags.chests:
		return true
	game.flags.chests.append(key)
	if game.save_game():
		return true
	game.flags.chests.erase(key)
	game._deny("Pebble's story could not be saved. Please try again.")
	return false

static func interact(game: Node) -> bool:
	match stage(game.flags):
		"locked":
			return false
		"find":
			if _near(game, HATCHLING_AT):
				if _commit(game, FOUND):
					game.hud.show_dialog("Pebble", FIND_LINE)
				return true
			if _near(game, GATE_AT):
				game.hud.show_dialog("Orra, beyond the wall", GATE_HINT)
				return true
		"return":
			if _near(game, GATE_AT):
				if _commit(game, RETURNED):
					game.sfx.play("quest")
					game.hud.show_dialog("Orra", RETURN_LINE)
				return true
			if _near(game, HATCHLING_AT):
				game.hud.show_dialog("Pebble", FIND_AGAIN)
				return true
		"returned":
			if _near(game, GATE_AT):
				game.hud.show_dialog("The Garden Wall", RETURN_AGAIN)
				return true
	return false
