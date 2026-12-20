extends RefCounted
## Chapter II Cloudgrove bundle (story bible BEATS_II_V, backlog #19/#20):
## (1) the stuck-skyway stakes scene at the Cloudbell Overlook pylon — two
## crews blaming each other for a road the Silence closed; (2) the owl
## confession at the Netters' Rest perch cluster — an old owl admits the
## owls once kept silent when they should have spoken, and the forgiveness
## answer has no wrong version. Neither beat gates the sky ferry, the
## skyway or any road; either order works. No open mystery is answered,
## nobody is a villain, both beats end on a light. State lives only in
## flags.chests string keys; no reward is granted.
const SKYWAY := "cloudgrove_stuck_skyway"
const OWL := "cloudgrove_owl_confession"
## Cloudgrove CENTRE (30,0,-170) + story-kit skyway_pylon local (55,-9),
## stepped south off the north rim so the prompt sits on walkable ground.
const SKYWAY_AT := Vector3(85, 0, -176.4)
## CENTRE + owl_perch_cluster local (-33,-12), stepped south likewise.
const OWL_AT := Vector3(-3, 0, -179.4)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: having listened is a moment, not save state.
static var _listened := false

const SKYWAY_LINE := "The skyway car hangs halfway out over the cloud sea, swaying very slightly, with a week's worth of parcels aboard and nobody willing to be the one who brings it in. \"Their knot,\" says the Netters' crew, pointing at the riggers. \"Their winch,\" say the riggers, pointing back, with the ease of a dance both sides have practised. An old owl on the pylon watches you watch them. \"It stuck the day the quiet came up the road,\" she says. \"Everybody would rather blame a knot than a silence. A knot you can shout at.\" Below, the parcels sway; somewhere in them, somebody's birthday is getting later. The pylon lantern, lit at noon out of pure stubbornness, burns on for whoever finally unties this. Then your Chorling hops onto the nearest cable, listens with its whole body, and walks the one that sings true — out over the cloud sea and back, unhurried — and both crews go quiet watching the safe line shown by the smallest ears here. Nobody unties anything yet. But now everybody knows which cable to trust, and the pointing, for a moment, stops."
const SKYWAY_AGAIN := "The skyway car still hangs over the cloud sea, parcels and all, and the two crews are still pointing — though somebody has chalked a small, hopeful arrow on the pylon, pointing at the knot AND the winch. The noon lantern burns on."
const OWL_CONFESS := "The oldest owl at Netters' Rest does not look at you when she speaks. \"We protected the frogs, once,\" she says. \"That part is true and I am proud of it. But when the quiet came and the roads closed, some of us were told to keep silent — and we kept silent. Not all. Enough.\" Her talons tighten on the perch. \"I have carried that the way you carry a stone in your shoe. I am not asking you to fix it, Bellkeeper. I am asking whether a thing said out loud, late, still counts as said.\" The perch lanterns sway. There is no wrong answer here; there is only yours."
const OWL_FORGIVE := "\"Then it counts,\" you say, and the old owl lets out a breath she may have been holding for years. \"Late is still a time,\" she says, wonderingly. \"I shall tell the others. Some of them are still carrying stones.\" She turns the nearest perch lantern up a notch, so the light reaches the next perch, and the next. \"For whoever is coming home late,\" she says. \"So they can see the way.\""
const OWL_AGAIN := "The old owl nods to you from the perch, unburdened as an owl gets. The perch lanterns burn a little brighter than they need to, for whoever is coming home late."

static func skyway_done(flags: Dictionary) -> bool:
	return SKYWAY in flags.get("chests", [])

static func owl_done(flags: Dictionary) -> bool:
	return OWL in flags.get("chests", [])

static func stage(flags: Dictionary) -> String:
	if skyway_done(flags) and owl_done(flags):
		return "heard"
	if skyway_done(flags):
		return "owl"
	if owl_done(flags):
		return "skyway"
	return "stuck"

static func objective(flags: Dictionary) -> Array:
	match stage(flags):
		"stuck", "skyway":
			return ["The Stuck Skyway", "See the stuck skyway car at the Cloudbell Overlook pylon.", SKYWAY_AT]
		"owl":
			return ["The Stuck Skyway", "Listen to the old owl at the Netters' Rest perches.", OWL_AT]
	return []

static func _near(game: Node, at: Vector3, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= radius

static func prompt(game: Node) -> String:
	if not skyway_done(game.flags):
		if _near(game, SKYWAY_AT, RADIUS):
			return "[E]  The stuck skyway"
	elif _near(game, SKYWAY_AT, AGAIN_RADIUS):
		return "[E]  The skyway car"
	if not owl_done(game.flags):
		if _near(game, OWL_AT, RADIUS):
			return "[E]  Answer the old owl" if _listened else "[E]  The old owl at the perches"
	elif _near(game, OWL_AT, AGAIN_RADIUS):
		return "[E]  The old owl's lanterns"
	return ""

static func _commit(game: Node, key: String, deny: String) -> bool:
	if key in game.flags.chests:
		return true
	game.flags.chests.append(key)
	if game.save_game():
		return true
	game.flags.chests.erase(key)
	game._deny(deny)
	return false

static func interact(game: Node) -> bool:
	if not skyway_done(game.flags) and _near(game, SKYWAY_AT, RADIUS):
		if _commit(game, SKYWAY, "The stuck skyway could not be saved. Please try again."):
			game.sfx.play("quest")
			game.hud.show_dialog("The Stuck Skyway", SKYWAY_LINE)
		return true
	if skyway_done(game.flags) and _near(game, SKYWAY_AT, AGAIN_RADIUS):
		game.hud.show_dialog("The Stuck Skyway", SKYWAY_AGAIN)
		return true
	if not owl_done(game.flags) and _near(game, OWL_AT, RADIUS):
		if not _listened:
			_listened = true
			game.hud.show_dialog("The Old Owl", OWL_CONFESS)
			return true
		if _commit(game, OWL, "The owl's confession could not be saved. Please try again."):
			_listened = false
			game.sfx.play("quest")
			game.hud.show_dialog("The Old Owl", OWL_FORGIVE)
		return true
	if owl_done(game.flags) and _near(game, OWL_AT, AGAIN_RADIUS):
		game.hud.show_dialog("The Old Owl", OWL_AGAIN)
		return true
	return false
