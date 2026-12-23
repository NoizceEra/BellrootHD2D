extends RefCounted
## Chapter I story beats I-04 + I-06 (story bible SCRIPT_PROLOGUE_CH1):
## Tansy forges the Rain Bell her own way at her forge, and when the rain
## returns the village gathers to hear it ring crooked and wonderful.
## The treehouse workbench craft stays exactly as before: forging with
## Tansy is an alternative, never a hard gate, and a bell crafted elsewhere
## still gets its moment when she first hears it. State lives only in
## flags.chests string keys, so existing saves load unchanged. The forge
## craft is transactional: materials, the bell, and the story key commit
## together or roll back together. No open mystery is answered: why the
## old song changed, and what the hedge hides, are left unsaid. Both beats
## end on a light.
const FORGED := "tansy_crooked_rain_bell"
const GATHERED := "rain_return_gathering"
## Tansy's forge prop (items.gd NPCS "tansy" prop_at); she stands beside it.
const FORGE_AT := Vector3(-5.9, 0, 8.0)
## Village green between the notice board and Mina's lamps, where the
## whole of Chimecross can stand in the rain at once.
const GATHERING_AT := Vector3(0.5, 0, 5.5)
const RADIUS := 2.3
## The repeat line stays close to its spot so it never covers the Lebellia gate.
const AGAIN_RADIUS := 1.1
## Mirrors Data.RAIN_BELL; kept local so this beat stays self-contained.
const WOOD_COST := 3
const SILVER_COST := 2

const FORGE_LINE := "Tansy turns the Resonant Wood over once, twice, and sets her grandmother's pattern aside like a letter she has already read. \"My grandmother's pattern would make a bell that rings exactly like every bell before it. I want to try something different. Hold the tongs? Careful. It's going to sing a little crooked.\" The Cloudsilver takes the light and keeps some. The first note comes out bent, bright, and entirely itself, and Tansy laughs until she cries. \"It sounds like us.\" She hangs the forge lantern where the bell can see it. \"Go on, then. Take our crooked song to the tower.\""
const HEARD_LINE := "You lift the Rain Bell, and Tansy goes still at the first bent, bright note. \"You forged it crooked,\" she says, delighted. \"Good. My grandmother's pattern would have made it ring exactly like every bell before it, and I have stopped believing every bell before it was right.\" She laughs until she cries, just a little, and hangs the forge lantern where the bell can see it. \"It sounds like us. Take our crooked song to the tower.\""
const GATHERING_LINE := "The rain comes back the way a friend comes home: all at once, and pretending it was never gone. Children splash through the green in their good shoes. Barley lifts his face to the sky and just stands there, saying nothing, which for Barley is a speech. Mina, soaked to the ears and grinning: \"It's been so long since I got wet.\" Bramble, watching his awning drip onto his stock, muttering, delighted: \"My stock will get soggy. Wonderful.\" Then Tansy rings the Rain Bell, and it sounds crooked and wonderful, and nobody in Chimecross would trade it for a straighter song. Through the wet hedge, for the first time anyone can remember, you can almost see a gap. Mina lights the green's lantern anyway, the way she does every night, rain or no rain. \"For whoever is still out in it,\" she says."
const GATHERING_AGAIN := "The green still smells of rain. Somebody has left a row of small wet footprints all the way to the hedge and back, and the lantern Mina lit that night is lit again tonight, for whoever is still out in it. Now and then, from the forge, a crooked note drifts over the village, and everybody pauses, just for a breath, to listen."

static func forge_stage(flags: Dictionary) -> String:
	if FORGED in flags.get("chests", []):
		return "after"
	if bool(flags.get("rain_bell", false)):
		return "heard"
	if int(flags.get("wood", 0)) >= WOOD_COST and int(flags.get("silver", 0)) >= SILVER_COST:
		return "ready"
	return "waiting"

static func gathering_stage(flags: Dictionary) -> String:
	if GATHERED in flags.get("chests", []):
		return "again"
	if bool(flags.get("warden", false)):
		return "gathering"
	return "before"

static func _near(game: Node, at: Vector3, radius := RADIUS) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= radius

static func prompt(game: Node) -> String:
	# One-time story moments only: before/after, Tansy's shop and the
	# village NPCs keep their prompts untouched.
	match forge_stage(game.flags):
		"ready":
			if _near(game, FORGE_AT):
				return "[E]  Forge the Rain Bell with Tansy"
		"heard":
			if _near(game, FORGE_AT):
				return "[E]  Show Tansy the Rain Bell"
	if gathering_stage(game.flags) == "gathering" and _near(game, GATHERING_AT):
		return "[E]  Stand in the rain with everyone"
	if gathering_stage(game.flags) == "again" and _near(game, GATHERING_AT, AGAIN_RADIUS):
		return "[E]  The village green"
	return ""

static func _commit_key(game: Node, key: String) -> bool:
	if key in game.flags.chests:
		return true
	game.flags.chests.append(key)
	if game.save_game():
		return true
	game.flags.chests.erase(key)
	game._deny("That small moment could not be saved. Please try again.")
	return false

## Transactional forge craft: materials, bell, and story key land together
## or not at all, mirroring game.craft_rain_bell's rollback.
static func _forge(game: Node) -> bool:
	game.flags.wood -= WOOD_COST
	game.flags.silver -= SILVER_COST
	game.flags.rain_bell = true
	game.flags.chests.append(FORGED)
	if game.save_game():
		return true
	game.flags.wood += WOOD_COST
	game.flags.silver += SILVER_COST
	game.flags.rain_bell = false
	game.flags.chests.erase(FORGED)
	game._deny("The Rain Bell could not be saved. Materials retained.")
	return false

static func interact(game: Node) -> bool:
	match forge_stage(game.flags):
		"ready":
			if _near(game, FORGE_AT):
				if _forge(game):
					game.sfx.play("bell")
					game.hud.banner("Rain Bell crafted", "It sounds like us")
					game.update_world()
					game.hud.show_dialog("Tansy, Bellsmith", FORGE_LINE)
				return true
		"heard":
			if _near(game, FORGE_AT):
				if _commit_key(game, FORGED):
					game.sfx.play("bell")
					game.hud.show_dialog("Tansy, Bellsmith", HEARD_LINE)
				return true
	match gathering_stage(game.flags):
		"gathering":
			if _near(game, GATHERING_AT):
				if _commit_key(game, GATHERED):
					game.sfx.play("quest")
					game.hud.show_dialog("The Rain Returns", GATHERING_LINE)
				return true
		"again":
			if _near(game, GATHERING_AT, AGAIN_RADIUS):
				game.hud.show_dialog("The Village Green", GATHERING_AGAIN)
				return true
	return false
