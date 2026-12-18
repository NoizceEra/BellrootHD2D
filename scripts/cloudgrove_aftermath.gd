extends RefCounted
## Chapter II aftermath (story bible II-03, backlog #26): the world reacts
## to the tie/free choice beyond the NPC after_lines — a landing notice and
## ribbon post near the Cloudgrove skyway, where the choice becomes visible
## in daily life. Available only once flags.sky is "tie" or "free"; each
## branch has its own first-read scene and its own flags.chests key, so a
## save only ever sees its own aftermath. Neither choice is judged wrong,
## grumblers are included kindly, both scenes end on a lantern. No gate,
## no reward, no objective, no mystery answered. State only in flags.chests.
const TIE := "cloudgrove_aftermath_tie"
const FREE := "cloudgrove_aftermath_free"
## West-southwest of the skyway pylon prompt (85,0,-176.4), ~8.8 units
## clear of it and far from the owl (-3,0,-179.4), seal (19,0,-179.4) and
## wayfinder (7,0,-179.4) prompts, so no prompt zones overlap.
const AT := Vector3(78, 0, -171)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

const TIE_LINE := "Somebody has turned the landing notice board into a ribbon post, and the ribbons are all gold. Out past the skyway, the new tethers hum — a low, contented note you feel in your teeth — and bark-soil carts are coming up the winch road two at a time, their drivers calling the turns to each other like a song. A grandmother is holding her grandchild up to touch the lowest tether where the bark has already taken. \"There,\" she says. \"Now you've met.\" The skyguard on duty is asleep in the sun with his hat over his eyes, and nobody wakes him; the tethers are holding the watch now. Old Fenwick, who voted the other way and says so daily, is nevertheless the one who hung a lantern on the lowest tether this morning. \"So the tree can find us in the dark,\" he grumbles, and then, quieter, \"It seemed only polite.\""
const TIE_AGAIN := "The golden ribbons stir in the updraft and the tethers hum their low note. Fenwick's lantern still hangs on the lowest one, so the tree can find Cloudgrove in the dark."
const FREE_LINE := "Somebody has turned the landing notice board into a ribbon post, and the ribbons are all sky-blue and new. The sail loft has its doors thrown wide: fresh canvas is going up in bright patches, patrol kites are rising in a loose, cheerful string, and down at the net-menders' benches the nets are being re-knotted bigger — \"Bigger sky, bigger nets,\" says the mender, not looking up. \"That's just arithmetic.\" Old Fenwick, who voted the other way and says so daily, is nevertheless the one who hung a lantern on the post this morning, facing outward over the cloud sea. \"So friends can find us,\" he grumbles, and then, quieter, \"Whoever they turn out to be.\""
const FREE_AGAIN := "The sky-blue ribbons stir in the updraft and the patrol kites hold their loose string. Fenwick's lantern still faces outward over the cloud sea, so friends can find Cloudgrove."

static func branch(flags: Dictionary) -> String:
	var sky := str(flags.get("sky", ""))
	return sky if sky in ["tie", "free"] else ""

static func key_for(sky: String) -> String:
	return TIE if sky == "tie" else FREE

static func seen(flags: Dictionary) -> bool:
	var sky := branch(flags)
	return sky != "" and key_for(sky) in flags.get("chests", [])

static func available(flags: Dictionary) -> bool:
	return branch(flags) != ""

static func objective(_flags: Dictionary) -> Array:
	return []

static func _near(game: Node, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(AT) <= radius

static func prompt(game: Node) -> String:
	if not available(game.flags):
		return ""
	if not seen(game.flags):
		if _near(game, RADIUS):
			return "[E]  The landing ribbon post"
	elif _near(game, AGAIN_RADIUS):
		return "[E]  Fenwick's lantern"
	return ""

static func interact(game: Node) -> bool:
	var sky := branch(game.flags)
	if sky == "":
		return false
	if not seen(game.flags) and _near(game, RADIUS):
		var key := key_for(sky)
		game.flags.chests.append(key)
		if game.save_game():
			game.sfx.play("quest")
			game.hud.show_dialog("The Landing Ribbon Post", TIE_LINE if sky == "tie" else FREE_LINE)
		else:
			game.flags.chests.erase(key)
			game._deny("The ribbon post could not be saved. Please try again.")
		return true
	if seen(game.flags) and _near(game, AGAIN_RADIUS):
		game.hud.show_dialog("The Landing Ribbon Post", TIE_AGAIN if sky == "tie" else FREE_AGAIN)
		return true
	return false
