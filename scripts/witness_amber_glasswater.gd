extends RefCounted
## Chapter II witness-region speaking scenes (story bible CHAPTERS II-06/07,
## backlog #23): the Amber Fields pair (Ilex + Bram) and the Glasswater
## Shore pair (Neri + Venn) finally speak to each other, not only to you —
## two honest records of the same strange thing, neither settled. The
## witness-region props (foundry kit #71) are not placed yet, so these
## scenes sit at the midpoint of each witness pair's posts and name the
## shrine/pool they keep; placement can move the points later. Optional
## beats: no gate, no reward, either order, both end on a light. State
## lives only in flags.chests string keys.
const AMBER := "witness_amber_fields_spoken"
const GLASS := "witness_glasswater_spoken"
## Midpoint of Ilex (123,0,23) and Bram (151,0,23) in items.gd NPCS.
const AMBER_AT := Vector3(137, 0, 23)
## Midpoint of Neri (183,0,-27) and Venn (213,0,-26) in items.gd NPCS.
const GLASS_AT := Vector3(198, 0, -26.5)
const RADIUS := 2.2
const AGAIN_RADIUS := 1.1

const AMBER_LINE := "Ilex and Bram are standing either side of the seed shrine the way they have clearly stood a hundred times, one with a notebook, one with his sleeves rolled. \"Seed,\" says Bram, \"and I'll tell you why: it warmed in my hand last spring. Stone doesn't do that.\" \"Resin warms,\" says Ilex, without looking up. \"And a likeness in resin is not a living root, as someone in this field keeps telling travellers.\" Bram grins despite himself. \"Write that down, then. Bram said seed, Ilex said not-so-fast, and the thing itself said nothing at all.\" Ilex writes it, word for word, and underlines nothing. \"That,\" she says, \"is the most honest page in the book.\" She lights the shrine lantern early, so whoever passes at dusk can read the page by it and make up their own mind."
const AMBER_AGAIN := "The shrine lantern is lit early again, and Ilex's notebook lies open at the honest page: Bram said seed, Ilex said not-so-fast, and the thing itself said nothing at all. Neither of them has underlined a word of it."
const GLASS_LINE := "Neri has two sketches pinned side by side above the mirror pool, and Venn is holding a third up to the light like a pane of his own glass. \"The reflection showed a knot in the post,\" Neri says. \"The post has no knot. I drew both.\" \"Flawed water,\" says Venn. \"Or flawed glass in my eyes, which amounts to the same confession.\" He turns the sketch so you can see: a star, a crescent and a flower, reflected in a pool under a sky holding none of them. \"I keep records of what somebody saw,\" says Neri. \"Not of what was there. Those are different shelves.\" Venn hangs the harbour lantern where its light doubles in the pool — one flame above the water, one below, neither pretending to be the other."
const GLASS_AGAIN := "Two sketches still hang side by side above the mirror pool, and the harbour lantern still doubles itself in the water — one flame above, one below, neither pretending to be the other. Neri has added a third shelf label: SEEN, NOT SETTLED."

static func amber_done(flags: Dictionary) -> bool:
	return AMBER in flags.get("chests", [])

static func glass_done(flags: Dictionary) -> bool:
	return GLASS in flags.get("chests", [])

static func stage(flags: Dictionary) -> String:
	if amber_done(flags) and glass_done(flags):
		return "both_heard"
	if amber_done(flags):
		return "glasswater"
	if glass_done(flags):
		return "amber"
	return "unheard"

## Optional witness beats carry no quest objective: they never outrank the
## main road. Kept for symmetry with the other story bundles.
static func objective(_flags: Dictionary) -> Array:
	return []

static func _near(game: Node, at: Vector3, radius: float) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(at) <= radius

static func prompt(game: Node) -> String:
	if not amber_done(game.flags):
		if _near(game, AMBER_AT, RADIUS):
			return "[E]  Ilex and Bram at the seed shrine"
	elif _near(game, AMBER_AT, AGAIN_RADIUS):
		return "[E]  The honest page"
	if not glass_done(game.flags):
		if _near(game, GLASS_AT, RADIUS):
			return "[E]  Neri and Venn at the mirror pool"
	elif _near(game, GLASS_AT, AGAIN_RADIUS):
		return "[E]  Seen, not settled"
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
	if not amber_done(game.flags) and _near(game, AMBER_AT, RADIUS):
		if _commit(game, AMBER, "The Amber Fields witness scene could not be saved. Please try again."):
			game.sfx.play("quest")
			game.hud.show_dialog("Amber Fields Witnesses", AMBER_LINE)
		return true
	if amber_done(game.flags) and _near(game, AMBER_AT, AGAIN_RADIUS):
		game.hud.show_dialog("Amber Fields Witnesses", AMBER_AGAIN)
		return true
	if not glass_done(game.flags) and _near(game, GLASS_AT, RADIUS):
		if _commit(game, GLASS, "The Glasswater witness scene could not be saved. Please try again."):
			game.sfx.play("quest")
			game.hud.show_dialog("Glasswater Witnesses", GLASS_LINE)
		return true
	if glass_done(game.flags) and _near(game, GLASS_AT, AGAIN_RADIUS):
		game.hud.show_dialog("Glasswater Witnesses", GLASS_AGAIN)
		return true
	return false
