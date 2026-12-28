extends RefCounted
## Chapter I extras (owner-approved 16 Dec 2026): the look-through gap in the hedge, the crooked Rain Bell, Wren's drawer.
## State lives in flags.chests as string keys, so no new save flags are needed.
const StoryPages := preload("res://scripts/story_pages.gd")
const StoryChain := preload("res://scripts/story_chain.gd")
const PEEK := Vector3(-14.5, 0.0, -15.3)     ## inside the north wall, west of the Rimeshelf Gate
const TOUCH := 2.0
const DRAWER_KEYS := ["wren_drawer_walk", "wren_drawer_sorry", "wren_drawer_sit"]
const DRAWER_ECHO := [
	"You said you would walk it someday. I will hold you to that, Bellkeeper, gently.",
	"You said you were sorry. It helped more than you know.",
	"Thank you for sitting with me. Few people do."]
const DRAWER_REPLY := "Not yet. Go and see Lebellia first; they keep a charter of open roads, and a good chart. And Bellkeeper... take a friend."

## The gap opens once the rain has returned.
static func peek_ready(flags: Dictionary) -> bool:
	return bool(flags.get("done", false))

static func near_peek(p: Vector3) -> bool:
	return p.distance_to(PEEK) < TOUCH

static func prompt(game) -> String:
	if peek_ready(game.flags) and near_peek(game.player.global_position):
		return "[E]  Look through the gap in the hedge"
	return ""

static func interact(game) -> bool:
	if not (peek_ready(game.flags) and near_peek(game.player.global_position)):
		return false
	StoryPages.mark(game, "ch1_gap")
	game.hud.open_story("ch1_gap")
	return true

## A soft glow and two petal posts where the hedge has thinned. Hidden until the rain returns.
static func build(world: Node) -> void:
	var gap := Node3D.new()
	gap.name = "HedgeGap"
	gap.position = Vector3(PEEK.x, 0.0, PEEK.z - 0.9)
	var glow := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(1.9, 1.7)
	glow.mesh = quad
	glow.position = Vector3(0, 1.05, 0.5)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 0.95, 0.78, 0.55)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	glow.material_override = m
	gap.add_child(glow)
	for side in [-1.0, 1.0]:
		var post := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.07
		pm.bottom_radius = 0.1
		pm.height = 1.9
		post.mesh = pm
		post.position = Vector3(side * 1.05, 0.95, 0.5)
		var pmat := StandardMaterial3D.new()
		pmat.albedo_color = Color("e9a3b2")
		post.material_override = pmat
		gap.add_child(post)
	gap.visible = false
	world.add_child(gap)

static func apply(world: Node, flags: Dictionary) -> void:
	var gap := world.get_node_or_null("HedgeGap")
	if gap != null:
		gap.visible = peek_ready(flags)

# ---- Wren's drawer ----------------------------------------------------------------------------------------------

static func drawer_choice(flags: Dictionary) -> int:
	for i in DRAWER_KEYS.size():
		if DRAWER_KEYS[i] in flags.get("chests", []):
			return i
	return -1

static func drawer_ready(flags: Dictionary) -> bool:
	return bool(flags.get("chorus", false)) and drawer_choice(flags) < 0

## Records the choice (one only). Returns false when it could not be saved.
static func choose_drawer(game, index: int) -> bool:
	if index < 0 or index >= DRAWER_KEYS.size() or drawer_choice(game.flags) >= 0:
		return false
	var chests: Array = game.flags.chests
	chests.append(DRAWER_KEYS[index])
	if not game.save_game():
		chests.erase(DRAWER_KEYS[index])
		game.hud.toast("Your answer could not be saved. Please try again.")
		return false
	return true

static func echo(flags: Dictionary) -> String:
	var c := drawer_choice(flags)
	return "" if c < 0 else DRAWER_ECHO[c]

## The drawer is optional and may be heard long after Chapter I. Its spoken
## handoff follows the existing story gates rather than creating another
## gate or sending a new Bellkeeper to the still-locked capital.
## PROPOSED connective wording uses the established road-home promise and
## existing quest directions; no new story fact or reveal.
static func drawer_reply(flags: Dictionary) -> String:
	if StoryChain.past_lebellia(flags):
		return "Not yet. Lebellia keeps a charter of open roads, and a good chart. Follow the road you have opened. And Bellkeeper... take a friend."
	if StoryChain.lebellia_open(flags):
		return DRAWER_REPLY
	return "Not yet. A bell is no use to a traveller who cannot get home. " + StoryChain.next_line(flags) + " And Bellkeeper... take a friend."

## The whole scene: the drawer pages, the choice, the closing page, then Wren's reply.
static func play_drawer(game) -> void:
	var hud = game.hud
	var reply := func():
		hud.show_dialog("Elder Wren", drawer_reply(game.flags))
	var light := func():
		if drawer_choice(game.flags) < 0:
			choose_drawer(game, 2)      # skipping the book is the same as sitting with her in silence
		StoryPages.mark(game, "ch1_light")
		hud.open_story("ch1_light", reply)
	StoryPages.mark(game, "ch1_drawer")
	hud.open_story("ch1_drawer", light, func(i: int): choose_drawer(game, i))
