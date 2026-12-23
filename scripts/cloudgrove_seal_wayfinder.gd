extends RefCounted
## Chapter II Cloudgrove bundle (story bible BEATS_II_V, backlog #21/#22):
## (1) the ring-of-ears seal match at the market seal-stamp desk — the mark
## on the sender-less letters finally gets a name, the Court of Listeners,
## and nothing more: who chairs it and what it listens for stay unanswered;
## (2) the young owl wayfinder's ask at the archive roost — she offers to
## walk the roads with you, and the promise is recorded (the mechanical
## recruitment it promised now lives in data.gd COMPANIONS, backlog #51 —
## Quillan the Starwright waits east of the roost once WAYFINDER is set, one
## party-of-two slot, swaps with Orra/Rook/Rowan/Marl).
## Neither beat gates any road; either order works. No mystery is answered,
## nobody is a villain, both beats end on a light. State lives only in
## flags.chests string keys; no reward is granted.
const SEAL := "cloudgrove_ring_of_ears_seal"
const WAYFINDER := "cloudgrove_owl_wayfinder_ask"
## Cloudgrove CENTRE (30,0,-170) + story-kit seal_stamp_desk local (-11,-12),
## stepped south off the north rim so the prompt sits on walkable ground.
const SEAL_AT := Vector3(19, 0, -179.4)
## CENTRE + archive_roost_shelf local (-23,-12), stepped south likewise.
const WAYFINDER_AT := Vector3(7, 0, -179.4)
const SEAL_WAIT := "The desk owl is sorting a week of post. \"Hear the old one at Netters' Rest first,\" she says. \"Then look.\""
const ASK_WAIT := "The young owl is deep in a chart. \"Look at the seal desk first,\" she says. \"Then ask me anything.\""
## The owls' handoff to the rats (story bible, BEATS II-B ending image).
const GO_DOWN := "\n\nShe lights a second lantern beside the first. \"Go down,\" she says. \"They've been waiting for you to ask.\" \"Who?\" \"The rats of Lebellia. Every road through the middle of the Tree is theirs, and every letter that ever went missing in it.\""
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

## In-memory only: having heard the ask is a moment, not save state.
static var _heard_ask := false

const SEAL_LINE := "The seal-stamp desk keeps a tray of yesterday's post, and on top of it, a letter with no sender — sealed with a ring of small ears, every ear tilted the same way, as if listening to the same far-off thing. You have seen that ring before: in Fogwood, on a post nobody admitted to filling. The desk owl follows your eyes. \"You know that mark, then,\" she says, not unkindly. \"Most folk only notice it the second time. It belongs to the Court of Listeners.\" She says the name the way you set down a full cup — carefully, and no further. \"That is all anyone here will tell you, and most of it is more than they told me.\" She turns the market lantern up, so the seal catches the light a moment longer before she files it away."
const SEAL_AGAIN := "The tray of sender-less letters sits where it sat, each sealed with the ring of small ears. The desk owl nods at you over her spectacles. \"Court of Listeners,\" she says, before you ask. \"Still all I know. Still all I'm saying.\" The market lantern burns steady."
const ASK_LINE := "A young owl is perched on the archive roost shelf with a wayfinder's chart tube nearly as long as she is, copying road-names onto a strip of bark in very serious handwriting. \"I know every skyway knot and which clouds lie about the wind,\" she announces, to you and the shelf generally. \"I'm Quillan.\" \"What I don't know is the ground. Nobody my age does. The roads closed before I could learn them.\" She hops down, chart tube and all. \"So — when you walk them, may I walk with you? Not carried. Walking. I want to be able to say I saw the ground roads with my own eyes, and draw them true.\" The roost lantern sways, waiting with her."
const ASK_YES := "\"Then we walk,\" you say, and the young wayfinder does a small, undignified hop that she immediately pretends was a stretch. \"Right. Right! I'll keep the chart. You keep — \" she waves a wing at the whole wide ground \" — all of that, until I learn it.\" She ties a strip of bark to the roost lantern, your names side by side in very serious handwriting, so the light knows who to expect back. \"For when we come home,\" she says. \"So it can see us coming.\""
const ASK_AGAIN := "The young wayfinder waves from the archive roost, chart tube at the ready, the bark strip with your names still tied to the roost lantern. \"Ground roads,\" she says happily. \"Whenever you're ready. I've been practising walking.\""

static func seal_done(flags: Dictionary) -> bool:
	return SEAL in flags.get("chests", [])

static func wayfinder_done(flags: Dictionary) -> bool:
	return WAYFINDER in flags.get("chests", [])

static func stage(flags: Dictionary) -> String:
	if seal_done(flags) and wayfinder_done(flags):
		return "named"
	if seal_done(flags):
		return "wayfinder"
	if wayfinder_done(flags):
		return "seal"
	return "unnamed"

static func objective(flags: Dictionary) -> Array:
	match stage(flags):
		"unnamed", "seal":
			return ["A Ring of Small Ears", "Look at the sender-less post on the Cloudgrove market seal-stamp desk.", SEAL_AT]
		"wayfinder":
			return ["A Ring of Small Ears", "Hear the young owl wayfinder at the archive roost.", WAYFINDER_AT]
	return []

static func _near(game: Node, at: Vector3, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= radius

static func prompt(game: Node) -> String:
	if not seal_done(game.flags):
		if _near(game, SEAL_AT, RADIUS):
			return "[E]  The sender-less letter"
	elif _near(game, SEAL_AT, AGAIN_RADIUS):
		return "[E]  The ring of small ears"
	if not wayfinder_done(game.flags):
		if _near(game, WAYFINDER_AT, RADIUS):
			return "[E]  Answer the young wayfinder" if _heard_ask else "[E]  The young owl wayfinder"
	elif _near(game, WAYFINDER_AT, AGAIN_RADIUS):
		return "[E]  The wayfinder's lantern"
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
	var chain: GDScript = load("res://scripts/story_chain.gd")
	if not seal_done(game.flags) and _near(game, SEAL_AT, RADIUS):
		if not chain.beat_ready(game.flags, "seal"):
			game.hud.show_dialog("A Ring of Small Ears", SEAL_WAIT)
			return true
		if _commit(game, SEAL, "The seal could not be saved. Please try again."):
			game.sfx.play("quest")
			game.hud.show_dialog("A Ring of Small Ears", SEAL_LINE)
		return true
	if seal_done(game.flags) and _near(game, SEAL_AT, AGAIN_RADIUS):
		game.hud.show_dialog("A Ring of Small Ears", SEAL_AGAIN)
		return true
	if not wayfinder_done(game.flags) and _near(game, WAYFINDER_AT, RADIUS):
		if not chain.beat_ready(game.flags, "wayfinder"):
			game.hud.show_dialog("The Young Wayfinder", ASK_WAIT)
			return true
		if not _heard_ask:
			_heard_ask = true
			game.hud.show_dialog("The Young Wayfinder", ASK_LINE)
			return true
		if _commit(game, WAYFINDER, "The wayfinder's ask could not be saved. Please try again."):
			_heard_ask = false
			game.sfx.play("quest")
			game.hud.show_dialog("The Young Wayfinder", ASK_YES + GO_DOWN)
		return true
	if wayfinder_done(game.flags) and _near(game, WAYFINDER_AT, AGAIN_RADIUS):
		game.hud.show_dialog("The Young Wayfinder", ASK_AGAIN + GO_DOWN)
		return true
	return false
