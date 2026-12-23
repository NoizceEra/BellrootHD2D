extends RefCounted
## The travelling treehouse (owner: build as a side quest). Optional. The parts
## come from other side quests: a frame from Cloudgrove, a hearth from the
## Underroot and shelves from any two witness regions. Once raised it gives a
## free rest and can be asked to travel between three clearings. State is
## flags.chests string keys only. Names and lines approved by the owner 2026-12-23.
const Tales := preload("res://scripts/side_tales.gd")
const RAISED := "side_treehouse_raised"
const SITE_PREFIX := "side_treehouse_site_"
const RADIUS := 2.0
const SITES := [
	{"name": "the Chimecross meadow", "at": Vector3(-20, 0, 22)},
	{"name": "the Cloudgrove landing", "at": Vector3(20, 0, -175.5)},
	{"name": "the Willowmere reeds", "at": Vector3(-74, 0, -62)},
]
const WITNESS := ["second_seedbed", "third_shelf", "kiln_names", "wide_margin", "path_home"]

const PLAN := "Under a stone by the meadow: a drawing of a small house on a branch that has been asked, politely, to walk. It lists what it needs. "
const RAISE := "Frame lashed, hearth set, shelves up. You wait. The house considers the matter, stands on its roots, and shakes off a little bark. It seems pleased to be asked."
const TIE := " The skyway crews send a tether, tied their way."
const FREE := " The skyway crews send a sail, cut loose on purpose."
const REST := "The kettle is already warm. You did not warm it. You rest until the leaves stop whispering about you."

static func _chests(flags: Dictionary) -> Array:
	var chests: Variant = flags.get("chests", [])
	return chests if chests is Array else []

static func raised(flags: Dictionary) -> bool:
	return RAISED in _chests(flags)

static func _tale(flags: Dictionary, id: String) -> bool:
	for quest in Tales.QUESTS:
		if quest.id == id:
			return Tales.done(flags, quest)
	return false

static func witness_count(flags: Dictionary) -> int:
	var total := 0
	for id in WITNESS:
		if _tale(flags, id):
			total += 1
	return total

static func missing(flags: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	if not _tale(flags, "ribbon_name"):
		out.append("a frame (help with the ribbon in Cloudgrove)")
	if not _tale(flags, "warm_stone"):
		out.append("a hearth (help the nurse in the Underroot)")
	if witness_count(flags) < 2:
		out.append("shelves (finish two witness side quests, %d of 2)" % witness_count(flags))
	return out

## Offered once Chapter I is over, so it can be planned from early on.
static func offered(flags: Dictionary) -> bool:
	return flags.get("quests", {}).get("m24_lantern", {}).get("done", false)

static func site(flags: Dictionary) -> int:
	for i in range(1, SITES.size()):
		if SITE_PREFIX + str(i) in _chests(flags):
			return i
	return 0

static func at(flags: Dictionary) -> Vector3:
	return SITES[site(flags)].at

static func journal_line(flags: Dictionary) -> String:
	if raised(flags):
		return "The Travelling Treehouse - standing in %s." % SITES[site(flags)].name
	if not offered(flags):
		return ""
	var need := missing(flags)
	if need.is_empty():
		return "The Travelling Treehouse - everything is gathered. Raise it in the Chimecross meadow."
	return "The Travelling Treehouse - still needs %s." % ", ".join(need)

static func _near(game: Node, point: Vector3) -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(point) <= RADIUS

## The door rests; the signpost beside it asks the house to travel.
static func _post(flags: Dictionary) -> Vector3:
	return at(flags) + Vector3(4, 0, 0)

static func prompt(game: Node) -> String:
	if not offered(game.flags):
		return ""
	if not raised(game.flags):
		if _near(game, SITES[0].at):
			return "[E]  Side quest: The Travelling Treehouse"
		return ""
	if _near(game, at(game.flags)):
		return "[E]  Rest in the treehouse"
	if _near(game, _post(game.flags)):
		return "[E]  Ask the treehouse to travel to " + str(SITES[(site(game.flags) + 1) % SITES.size()].name)
	return ""

static func interact(game: Node) -> bool:
	if not offered(game.flags):
		return false
	if not raised(game.flags):
		if not _near(game, SITES[0].at):
			return false
		var need := missing(game.flags)
		if not need.is_empty():
			game.hud.show_dialog("A Folded Plan", PLAN + "Still missing: %s." % ", ".join(need))
			return true
		game.flags.chests.append(RAISED)
		if not game.save_game():
			game.flags.chests.erase(RAISED)
			game._deny("The moment could not be saved. Please try again.")
			return true
		var line := RAISE
		if "cloudgrove_aftermath_tie" in game.flags.chests:
			line += TIE
		elif "cloudgrove_aftermath_free" in game.flags.chests:
			line += FREE
		game.sfx.play("quest")
		game.hud.show_dialog("The Travelling Treehouse", line)
		refresh(game)
		return true
	if _near(game, at(game.flags)):
		if game.in_combat():
			game._deny("Not mid-fight.")
			return true
		game.player.hp = game.player.max_hp
		game.player.mana = game.player.max_mana
		game.hud.show_dialog("The Travelling Treehouse", REST)
		return true
	if _near(game, _post(game.flags)):
		var before: Array = game.flags.chests.duplicate()
		var next := (site(game.flags) + 1) % SITES.size()
		for i in range(1, SITES.size()):
			game.flags.chests.erase(SITE_PREFIX + str(i))
		if next > 0:
			game.flags.chests.append(SITE_PREFIX + str(next))
		if not game.save_game():
			game.flags.chests = before
			game._deny("The moment could not be saved. Please try again.")
			return true
		game.hud.show_dialog("The Travelling Treehouse", "Creak, creak, rustle. Somewhere in %s, a small house is settling its roots and looking innocent." % SITES[next].name)
		refresh(game)
		return true
	return false

## A trunk, a room and a leaf crown, plus its signpost. No collision.
static func refresh(game: Node) -> void:
	if not is_instance_valid(game.world):
		return
	var signature := str(site(game.flags)) if raised(game.flags) else "-"
	var old: Node = game.world.get_node_or_null("Treehouse")
	if old != null:
		if old.get_meta("signature") == signature:
			return
		game.world.remove_child(old)
		old.queue_free()
	var root := Node3D.new()
	root.name = "Treehouse"
	root.set_meta("signature", signature)
	game.world.add_child(root)
	if not raised(game.flags):
		return
	var base := at(game.flags)
	_box(root, base + Vector3(0, 0.9, -1.4), Vector3(0.5, 1.8, 0.5), Color("6a4a2c"))
	_box(root, base + Vector3(0, 2.4, -1.4), Vector3(2.0, 1.3, 1.6), Color("b98a54"))
	_box(root, base + Vector3(0, 3.4, -1.4), Vector3(2.6, 0.8, 2.2), Color("5f9a58"))
	_box(root, base + Vector3(0, 2.3, -0.58), Vector3(0.45, 0.6, 0.05), Color("ffd27a"))
	_box(root, base + Vector3(4, 0.5, 0), Vector3(0.12, 1.0, 0.12), Color("6a5030"))
	_box(root, base + Vector3(4, 1.0, 0), Vector3(0.7, 0.35, 0.08), Color("f0e2bc"))

static func _box(root: Node3D, position: Vector3, size: Vector3, color: Color) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = position
	root.add_child(node)
