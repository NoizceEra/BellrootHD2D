extends RefCounted
## Chapter II Cloudgrove bundle (story bible BEATS_II_V, backlog #19/#20):
## (1) the stuck skyway, now a playable slice in cloudgrove_post_road.gd
## (this module delegates to it, so game.gd hooks are unchanged);
## (2) the owl confession at the Netters' Rest perch cluster — an old owl
## admits the owls once kept silent when they should have spoken, and the
## forgiveness answer has no wrong version. Neither beat gates the sky
## ferry, the skyway or any road; either order works. No open mystery is
## answered, nobody is a villain, both beats end on a light. State lives
## only in flags.chests string keys; no reward is granted.
const Post := preload("res://scripts/cloudgrove_post_road.gd")
const SKYWAY := "cloudgrove_stuck_skyway"
const OWL := "cloudgrove_owl_confession"
## Cloudgrove CENTRE (30,0,-170) + story-kit skyway_pylon local (55,-9),
## stepped south off the north rim so the prompt sits on walkable ground.
const SKYWAY_AT := Vector3(85, 0, -176.4)
## CENTRE + owl_perch_cluster local (-33,-12), stepped south likewise.
const OWL_AT := Vector3(-3, 0, -179.4)
const OWL_WAIT := "The old owl is watching the post road. \"Bring the marsh's letters home, Bellkeeper, and settle how we hold to the Tree,\" she says. \"Then ask me.\""
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: having listened is a moment, not save state.
static var _listened := false

const OWL_CONFESS := "The oldest owl at Netters' Rest does not look at you when she speaks. \"We protected the frogs, once,\" she says. \"That part is true and I am proud of it. But when the quiet came and the roads closed, some of us were told to keep silent — and we kept silent. Not all. Enough.\" Her talons tighten on the perch. \"I have carried that the way you carry a stone in your shoe. I am not asking you to fix it, Bellkeeper. I am asking whether a thing said out loud, late, still counts as said.\" The perch lanterns sway. There is no wrong answer here; there is only yours."
const OWL_FORGIVE := "\"Then it counts,\" you say, and the old owl lets out a breath she may have been holding for years. \"Late is still a time,\" she says, wonderingly. \"I shall tell the others. Some of them are still carrying stones.\" She turns the nearest perch lantern up a notch, so the light reaches the next perch, and the next. \"For whoever is coming home late,\" she says. \"So they can see the way.\""
const OWL_AGAIN := "The old owl nods to you from the perch, unburdened as an owl gets. The perch lanterns burn a little brighter than they need to, for whoever is coming home late."

static func skyway_done(flags: Dictionary) -> bool:
	return SKYWAY in flags.get("chests", []) or Post.complete(flags)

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
			return Post.objective(flags)
		"owl":
			return ["The Stuck Skyway", "Listen to the old owl at the Netters' Rest perches.", OWL_AT]
	return []

static func _near(game: Node, at: Vector3, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= radius

static func prompt(game: Node) -> String:
	var post: String = Post.prompt(game)
	if post != "":
		return post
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
	if Post.interact(game):
		return true
	if not owl_done(game.flags) and _near(game, OWL_AT, RADIUS):
		if not load("res://scripts/story_chain.gd").beat_ready(game.flags, "owl"):
			game.hud.show_dialog("The Old Owl", OWL_WAIT)
			return true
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
