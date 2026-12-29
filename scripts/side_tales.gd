extends RefCounted
## Optional side quests for each chapter and witness region (owner, corrective
## session: rewards are story, gear and supplies, looks, and town changes).
## Never required, never a fail state, and no account of the Silence or the
## Bell is settled. State is flags.chests string keys only:
## side_<id>_<n> per step. Names and lines approved by the owner 2026-12-23.
const Items := preload("res://scripts/items.gd")
const Hero := preload("res://scripts/hero.gd")
const Unit := preload("res://scripts/unit.gd")
const RADIUS := 1.5
const PREFIX := "side_"

const QUESTS := [
	{"id": "sluice_song", "figures": {"Old Nettle, sluice-keeper": "gatherer"}, "title": "The Sluice-keeper's Song", "region": "Chimecross",
		"needs": [], "after": "m24_lantern",
		"reward": {"budbell_tea": 3, "wickthread": 2}, "change": "Song boards by the water",
		"recipe": "keepers_pitchpipe", "built": [[Vector3(-2.3, 0.5, 0), Vector3(0.1, 1.0, 0.1), "5a4028", false], [Vector3(-1.5, 0.5, 0), Vector3(0.1, 1.0, 0.1), "5a4028", false], [Vector3(-1.9, 1.1, 0), Vector3(1.1, 0.65, 0.08), "7a5a38", false], [Vector3(-1.9, 1.18, 0.06), Vector3(0.85, 0.1, 0.02), "e8ddb8", false], [Vector3(-1.9, 0.98, 0.06), Vector3(0.7, 0.08, 0.02), "e8ddb8", false], [Vector3(-3.8, 0.5, 0.4), Vector3(0.1, 1.0, 0.1), "5a4028", false], [Vector3(-3.0, 0.5, 0.4), Vector3(0.1, 1.0, 0.1), "5a4028", false], [Vector3(-3.4, 1.1, 0.4), Vector3(1.1, 0.65, 0.08), "7a5a38", false], [Vector3(-3.4, 1.18, 0.46), Vector3(0.85, 0.1, 0.02), "e8ddb8", false], [Vector3(-3.4, 0.98, 0.46), Vector3(0.7, 0.08, 0.02), "e8ddb8", false]],
		"steps": [
			[Vector3(-20, 0, 30), "A keeper's slate", "Old Nettle, sluice-keeper", "\"We used to sing the gates open. Not magic. You just pull together if you are singing together.\" Nettle taps a slate with half a verse on it. \"The other half went round the pond with my sister's family.\""],
			[Vector3(22, 0, 24), "A chalked verse", "A chalked verse", "On a mooring post, in a child's letters: the second half, or something like it. Two words are different. You copy it exactly as it is."],
			[Vector3(-20, 0, 30), "Sing it with Nettle", "Old Nettle, sluice-keeper", "Nettle reads both halves, frowns at the two new words, and then sings them anyway. \"Songs that are used get changed,\" Nettle says. \"Songs that are kept perfect get forgotten.\""],
		]},
	{"id": "ferry_cushion", "figures": {"Pebble's aunt": "turtle_hesh_festival"}, "title": "A Seat for the Ferry", "region": "Willowmere",
		"needs": ["willowmere_tide_crossing"], "after": "",
		"reward": {"millfelt_wrap": 2, "budbell_tea": 2}, "change": "Cushioned ferry bench",
		"built": [[Vector3(-1.9, 0.32, 0), Vector3(1.5, 0.14, 0.55), "7a5a38", false], [Vector3(-2.5, 0.14, 0), Vector3(0.14, 0.28, 0.5), "5a4028", false], [Vector3(-1.2999999999999998, 0.14, 0), Vector3(0.14, 0.28, 0.5), "5a4028", false], [Vector3(-1.9, 0.45, 0), Vector3(1.3, 0.12, 0.45), "b8694a", false], [Vector3(-3.7, 0.32, 0.3), Vector3(1.5, 0.14, 0.55), "7a5a38", false], [Vector3(-4.3, 0.14, 0.3), Vector3(0.14, 0.28, 0.5), "5a4028", false], [Vector3(-3.1, 0.14, 0.3), Vector3(0.14, 0.28, 0.5), "5a4028", false], [Vector3(-3.7, 0.45, 0.3), Vector3(1.3, 0.12, 0.45), "5a8a7a", false]],
		"steps": [
			[Vector3(-120, 0, -75.5), "An aunt with a bad knee", "Pebble's aunt", "\"Every skiff bench in this town is wet. I have sat on wet since before you were spawn.\" She hands you a soggy cushion as evidence."],
			[Vector3(-76, 0, -76), "Dry reed stuffing", "Orra's drying rack", "A rack of last season's reed fluff, labelled FOR ANYONE WHO ASKS NICELY. You ask the rack nicely, to be safe."],
			[Vector3(-120, 0, -75.5), "Deliver the cushion", "Pebble's aunt", "She sits, waits, and sits a little longer. \"Dry,\" she announces, to the whole quay. By evening someone has sewn three more."],
		]},
	{"id": "ribbon_name", "figures": {"Owl postmistress": "owl_archivist", "Lamplighter owl": "owl_wayfinder_rain"}, "title": "The Ribbon Without a Name", "region": "Cloudgrove",
		"needs": ["cloudgrove_ring_of_ears_seal"], "after": "",
		"reward": {"star_silk": 2, "gale_thread": 1}, "change": "The finders' ribbon line",
		"built": [[Vector3(-2.6, 0.8, 0), Vector3(0.1, 1.6, 0.1), "5a4028", false], [Vector3(-1.0, 0.8, 0), Vector3(0.1, 1.6, 0.1), "5a4028", false], [Vector3(-1.8, 1.55, 0), Vector3(1.6, 0.03, 0.03), "d8c8a0", false], [Vector3(-2.2, 1.25, 0), Vector3(0.09, 0.55, 0.02), "7ab8d8", false], [Vector3(-1.8, 1.3, 0), Vector3(0.09, 0.45, 0.02), "c86a7a", false], [Vector3(-1.4, 1.2, 0), Vector3(0.09, 0.65, 0.02), "f4d35e", false]],
		"steps": [
			[Vector3(19, 0, -168), "A ribbon with no name", "Owl postmistress", "\"A ribbon came in with no name and one knot. In Cloudgrove that means: I am all right, stop asking. Somebody should still hear it.\""],
			[Vector3(43, 0, -167), "Compare the knots", "The knot wall", "Forty knots on forty pegs. One peg has a twin to yours, tied left-handed, under a card: NIGHT SHIFT, LAMPS."],
			[Vector3(30, 0, -192), "The night lamplighter", "Lamplighter owl", "\"I did not want a fuss.\" The lamplighter reads the ribbon twice. \"My mother worries. Tie it where she walks, would you? Not at my door. Where she walks.\""],
		]},
	{"id": "warm_stone", "figures": {"Salamander nurse": "npc_underroot_vale"}, "title": "The Warm Stone", "region": "Underroot",
		"needs": ["lebellia_underroot_lift_descended"], "after": "",
		"reward": {"kilnwake": 2, "ember_resin": 2}, "change": "A warming shelf in Lumenwater",
		"recipe": "nursery_warm_ring", "built": [[Vector3(-1.9, 0.4, 0), Vector3(1.2, 0.12, 0.6), "7a5a38", false], [Vector3(-2.4, 0.2, 0), Vector3(0.12, 0.4, 0.5), "5a4028", false], [Vector3(-1.4, 0.2, 0), Vector3(0.12, 0.4, 0.5), "5a4028", false], [Vector3(-1.9, 0.6, 0), Vector3(0.4, 0.28, 0.35), "ff9a5c", true]],
		"steps": [
			[Vector3(742, 0, 404), "A cold nursery shelf", "Salamander nurse", "\"The eggs like it warm and even. The old warm stone cracked, and everyone has an opinion about where another one is.\""],
			[Vector3(760, 0, 395), "A stone in the shallows", "A warm stone", "It steams a little in the cold water. It is exactly the size of the shelf, which is either luck or somebody's old spare."],
			[Vector3(742, 0, 404), "Set the stone", "Salamander nurse", "The nurse sets it down, holds one hand over it, and counts to sixty. \"Even,\" the nurse says, and writes your name on the underside of the shelf where only nurses look."],
		]},
	{"id": "kite_line", "figures": {"Watch cook": "species:fox.courier.cap.none"}, "title": "The Kite Line", "region": "Great Plains",
		"needs": ["plains_bridge_held"], "after": "",
		"reward": {"kite_silk": 3, "lantern_broth": 2}, "change": "Signal kite over the Outer Watch",
		"recipe": "kite_knot_charm", "built": [[Vector3(-2.0, 2.0, 0), Vector3(0.02, 4.0, 0.02), "d8c8a0", false], [Vector3(-2.0, 4.3, 0), Vector3(0.9, 0.9, 0.06), "b8403a", true], [Vector3(-2.0, 3.6, 0), Vector3(0.2, 0.08, 0.04), "f4d35e", false], [Vector3(-2.0, 3.2, 0), Vector3(0.2, 0.08, 0.04), "f4d35e", false]],
		"steps": [
			[Vector3(1286, 0, 394), "A tangled signal kite", "Watch cook", "\"Before the automaton, we told the far posts supper was on with a red kite. I would like to be told off for it again.\""],
			[Vector3(1312, 0, 408), "A spool in the grass", "A kite spool", "The line is sound. Someone wound it carefully before leaving it, and tied the end down so it would not wander."],
			[Vector3(1286, 0, 394), "Fly it at supper", "Watch cook", "The kite goes up red. A long while later, very far off, something small and yellow goes up too. The cook does not say anything for a bit, and then ladles you a second bowl."],
		]},
	{"id": "second_seedbed", "site": Vector3(130.5, 0, 29), "title": "The Second Seedbed", "region": "Amber Fields",
		"needs": ["witness_amber_fields_spoken"], "after": "",
		"reward": {"sky_dew": 3, "pith": 2}, "change": "Two labelled seedbeds",
		"built": [[Vector3(-1.8, 0.15, 0), Vector3(1.3, 0.3, 0.9), "6a4a2a", false], [Vector3(-3.4, 0.15, 0), Vector3(1.3, 0.3, 0.9), "6a4a2a", false], [Vector3(-1.8, 0.45, 0), Vector3(0.12, 0.3, 0.12), "85d39a", true], [Vector3(-3.4, 0.38, 0), Vector3(0.1, 0.16, 0.1), "85d39a", false], [Vector3(-1.8, 0.45, 0.55), Vector3(0.55, 0.35, 0.05), "e8ddb8", false], [Vector3(-3.4, 0.45, 0.55), Vector3(0.55, 0.35, 0.05), "e8ddb8", false]],
		"steps": [
			[Vector3(151, 0, 25.6), "Bram's plan", "Bram", "\"Plant a sliver and see. If it grows, I was right.\" He is already digging."],
			[Vector3(123, 0, 25.6), "Ilex's plan", "Ilex", "\"Plant a sliver of resin beside it, the same way. If only his grows, then we talk.\" She hands you the second trowel."],
			[Vector3(137.5, 0, 28), "Label both beds", "The two beds", "SEED, SAYS BRAM. NOT SO FAST, SAYS ILEX. Both beds get water. Neither has done anything yet, and neither of them minds waiting."],
		]},
	{"id": "third_shelf", "site": Vector3(190, 0, -21), "title": "The Third Shelf", "region": "Glasswater Shore",
		"needs": ["witness_glasswater_spoken"], "after": "",
		"reward": {"driftglass": 3, "mist": 3}, "change": "A shelf of seen things",
		"built": [[Vector3(-2.2, 0.7, 0), Vector3(0.1, 1.4, 0.3), "5a4028", false], [Vector3(-1.0, 0.7, 0), Vector3(0.1, 1.4, 0.3), "5a4028", false], [Vector3(-1.6, 0.6, 0), Vector3(1.3, 0.08, 0.35), "9a8a6a", false], [Vector3(-1.6, 1.15, 0), Vector3(1.3, 0.08, 0.35), "9a8a6a", false], [Vector3(-1.95, 0.75, 0), Vector3(0.2, 0.2, 0.2), "a8cfff", true], [Vector3(-1.5, 1.28, 0), Vector3(0.16, 0.16, 0.16), "e8ddb8", false]],
		"steps": [
			[Vector3(183, 0, -29.6), "Neri's crate", "Neri", "\"People keep bringing me what they saw. I have run out of shelf.\""],
			[Vector3(206, 0, -32), "Driftwood for a shelf", "The shore", "A plank as long as your arm, smoothed by water that may or may not have shown it something."],
			[Vector3(183, 0, -29.6), "Put up the shelf", "Neri", "Venn holds it level, by eye, wrong. Neri fixes it and leaves the first space empty. \"For yours,\" Neri says, \"when you see something you cannot explain.\""],
		]},
	{"id": "kiln_names", "figures": {"Night-shift potter": "tinker"}, "site": Vector3(182, 0, 22), "title": "Names for the Kiln Book", "region": "Emberdeep",
		"needs": ["witness_emberdeep_spoken"], "after": "",
		"reward": {"ember_resin": 3, "bark": 4}, "change": "A name board at the forge",
		"built": [[Vector3(-2.3, 0.5, 0), Vector3(0.1, 1.0, 0.1), "5a4028", false], [Vector3(-1.5, 0.5, 0), Vector3(0.1, 1.0, 0.1), "5a4028", false], [Vector3(-1.9, 1.1, 0), Vector3(1.1, 0.65, 0.08), "7a5a38", false], [Vector3(-1.9, 1.18, 0.06), Vector3(0.85, 0.1, 0.02), "f4f0e0", false], [Vector3(-1.9, 0.98, 0.06), Vector3(0.7, 0.08, 0.02), "f4f0e0", false], [Vector3(-1.2, 0.75, 0.08), Vector3(0.05, 0.3, 0.05), "f4f0e0", false]],
		"steps": [
			[Vector3(216, 0, 26.6), "A blank page", "Ashen", "\"We cannot fill the old blanks. We can stop making new ones. Ask who fired the last three.\""],
			[Vector3(197, 0, 11), "The night shift", "Night-shift potter", "\"Me, Dunnock, and Dunnock's cat, which mostly supervised.\" You write all three."],
			[Vector3(184, 0, 29.6), "Hang the board", "Cinder", "Cinder hangs a slate by the door with the names on it and a stick of chalk on a string. By morning the list is longer."],
		]},
	{"id": "wide_margin", "figures": {"Goat keeper": "gatherer"}, "site": Vector3(240, 0, -13), "title": "A Wide Margin", "region": "Starfall Heights",
		"needs": ["witness_starfall_spoken"], "after": "",
		"reward": {"kite_membrane": 2, "rime_quill": 2}, "change": "A public chart board",
		"built": [[Vector3(-2.3, 0.5, 0), Vector3(0.1, 1.0, 0.1), "5a4028", false], [Vector3(-1.5, 0.5, 0), Vector3(0.1, 1.0, 0.1), "5a4028", false], [Vector3(-1.9, 1.1, 0), Vector3(1.1, 0.65, 0.08), "7a5a38", false], [Vector3(-1.9, 1.18, 0.06), Vector3(0.85, 0.1, 0.02), "e8ddb8", false], [Vector3(-1.9, 0.98, 0.06), Vector3(0.7, 0.08, 0.02), "e8ddb8", false], [Vector3(-1.9, 1.5, 0), Vector3(1.3, 0.1, 0.5), "486b65", false]],
		"steps": [
			[Vector3(274, 0, -21.4), "A spare chart", "Fen", "\"Other people look up too. Take this to someone who has not been asked.\""],
			[Vector3(256, 0, -28), "The goat path watcher", "Goat keeper", "\"Low light, east side, the night the kid was born.\" The keeper draws it with great care and labels the kid."],
			[Vector3(243, 0, -22.4), "Pin it up", "Lyra", "Lyra pins the goat keeper's page beside her own, the same size. \"Seen from there,\" she writes. \"Maker not seen. Kid doing well.\""],
		]},
	{"id": "path_home", "site": Vector3(243.5, 0, 21), "title": "The Path Home", "region": "Silent Root",
		"needs": ["witness_silent_root_spoken"], "after": "",
		"reward": {"lantern_amber": 2, "hush_pollen": 3}, "change": "Lanterns along the root path",
		"built": [[Vector3(-1.8, 0.45, 0), Vector3(0.09, 0.9, 0.09), "5a4028", false], [Vector3(-1.8, 1.0, 0), Vector3(0.24, 0.24, 0.24), "ffc875", true], [Vector3(-3.6, 0.45, 1.2), Vector3(0.09, 0.9, 0.09), "5a4028", false], [Vector3(-3.6, 1.0, 1.2), Vector3(0.24, 0.24, 0.24), "ffc875", true], [Vector3(-5.4, 0.45, 2.4), Vector3(0.09, 0.9, 0.09), "5a4028", false], [Vector3(-5.4, 1.0, 2.4), Vector3(0.24, 0.24, 0.24), "ffc875", true]],
		"steps": [
			[Vector3(269, 0, 24.4), "A dark stretch", "Kell", "\"Nima lights the bench. Nobody lights the way to it. I trip on the same root nightly, for science.\""],
			[Vector3(256, 0, 9), "Lantern posts", "A woodpile", "Three short posts, cut and never set. Someone had the same idea and was called to supper."],
			[Vector3(243, 0, 29.6), "Set the lanterns", "Nima", "You set them with their glass turned down to the ground. \"Good,\" says Nima with closed eyes, hearing the mallet. \"Now he will have to find something else to measure.\""],
		]},
]

static func _chests(flags: Dictionary) -> Array:
	var chests: Variant = flags.get("chests", [])
	return chests if chests is Array else []

static func step_key(quest: Dictionary, i: int) -> String:
	return "%s%s_%d" % [PREFIX, quest.id, i + 1]

static func stage(flags: Dictionary, quest: Dictionary) -> int:
	var chests := _chests(flags)
	var i := 0
	while i < quest.steps.size() and step_key(quest, i) in chests:
		i += 1
	return i

static func done(flags: Dictionary, quest: Dictionary) -> bool:
	return stage(flags, quest) >= quest.steps.size()

static func unlocked(flags: Dictionary, quest: Dictionary) -> bool:
	for key in quest.needs:
		if not key in _chests(flags):
			return false
	if quest.after != "" and not flags.get("quests", {}).get(quest.after, {}).get("done", false):
		return false
	return true

static func done_count(flags: Dictionary) -> int:
	var total := 0
	for quest in QUESTS:
		if done(flags, quest):
			total += 1
	return total

static func journal_lines(flags: Dictionary) -> Array:
	var out := []
	for quest in QUESTS:
		if not unlocked(flags, quest):
			continue
		var at := stage(flags, quest)
		if at >= quest.steps.size():
			out.append("%s (%s) - Finished. %s." % [quest.title, quest.region, quest.change])
		else:
			out.append("%s (%s) - %s." % [quest.title, quest.region, quest.steps[at][1]])
	return out

## Each cell holds only the quests with an authored step within one
## neighbouring cell. Since RADIUS < CELL_SIZE, the 3x3 cover is a
## conservative superset, even at negative cell edges. Never cache flags,
## current steps or eligibility: retain quest insertion order and the exact
## inclusive 3D distance/flag checks for the candidates that could match.
const PROMPT_CELL_SIZE := 4.0
static var _prompt_quests: Dictionary = {}

static func _prompt_cell(point: Vector3) -> Vector2i:
	return Vector2i(floori(point.x / PROMPT_CELL_SIZE), floori(point.z / PROMPT_CELL_SIZE))

static func _build_prompt_index() -> void:
	for quest in QUESTS:
		for step in quest.steps:
			var cell := _prompt_cell(step[0])
			for dx in range(-1, 2):
				for dz in range(-1, 2):
					var key := cell + Vector2i(dx, dz)
					if not _prompt_quests.has(key):
						_prompt_quests[key] = []
					var rows: Array = _prompt_quests[key]
					# Outer iteration is in authored quest order.
					if rows.is_empty() or rows.back() != quest:
						rows.append(quest)

static func _find(game: Node) -> Array:
	if not is_instance_valid(game.player):
		return []
	var point: Vector3 = game.player.global_position
	if not point.is_finite():
		return []
	# Avoid integer key conversion for extreme finite coordinates.
	# Fall back to the unfiltered authored scan instead of changing semantics.
	var candidates: Array = QUESTS
	if absf(point.x) <= 1000000.0 and absf(point.z) <= 1000000.0:
		if _prompt_quests.is_empty():
			_build_prompt_index()
		candidates = _prompt_quests.get(_prompt_cell(point), [])
	for quest in candidates:
		if not unlocked(game.flags, quest):
			continue
		var at := stage(game.flags, quest)
		if at < quest.steps.size() and point.distance_to(quest.steps[at][0]) <= RADIUS:
			return [quest, at]
	return []

static func prompt(game: Node) -> String:
	var found := _find(game)
	return "" if found.is_empty() else "[E]  Side quest: " + str(found[0].steps[found[1]][1])

static func interact(game: Node) -> bool:
	var found := _find(game)
	if found.is_empty():
		return false
	var quest: Dictionary = found[0]
	var at: int = found[1]
	var step: Array = quest.steps[at]
	var bag: Dictionary = game.flags.bag.duplicate(true)
	var key := step_key(quest, at)
	game.flags.chests.append(key)
	var last: bool = at == quest.steps.size() - 1
	if last:
		for item in quest.reward:
			game.flags.bag[item] = int(game.flags.bag.get(item, 0)) + int(quest.reward[item])
	if not game.save_game():
		game.flags.chests.erase(key)
		game.flags.bag = bag
		game._deny("The moment could not be saved. Please try again.")
		return true
	var line: String = step[3]
	if last:
		var gifts := PackedStringArray()
		for item in quest.reward:
			gifts.append("%s x%d" % [Items.ITEMS[item].name, quest.reward[item]])
		line += "  Received: %s." % ", ".join(gifts)
		if quest.has("recipe"):
			line += " The forge can now make: %s." % Items.ITEMS[quest.recipe].name
		game.sfx.play("quest")
	game.hud.show_dialog(step[2], line)
	refresh(game)
	return true

## Small posts mark the next step; a finished quest leaves its change behind.
## No collision, so nothing here can block a road.
static func refresh(game: Node) -> void:
	if not is_instance_valid(game.world):
		return
	var states := PackedStringArray()
	for quest in QUESTS:
		states.append(str(stage(game.flags, quest) if unlocked(game.flags, quest) else -1))
	var signature := ",".join(states)
	var old: Node = game.world.get_node_or_null("SideTales")
	if old != null:
		if old.get_meta("signature") == signature:
			return
		game.world.remove_child(old)
		old.queue_free()
	var root := Node3D.new()
	root.name = "SideTales"
	root.set_meta("signature", signature)
	game.world.add_child(root)
	for quest in QUESTS:
		if not unlocked(game.flags, quest):
			continue
		var at := stage(game.flags, quest)
		_figures(root, quest)
		if at < quest.steps.size():
			_marker(root, quest.steps[at][0], Color("a8d8a0"), 1.5, "", true)
		else:
			_marker(root, quest.get("site", quest.steps[0][0]) + Vector3(1.8, 0, 0), Color("f4d35e"), 1.6, quest.change)
			_build(root, quest)

## The town change itself: a few plain shapes beside the post, no collision.
static func _build(root: Node3D, quest: Dictionary) -> void:
	var made := Node3D.new()
	made.name = "Built_" + str(quest.id)
	made.position = quest.get("site", quest.steps[0][0])
	root.add_child(made)
	for piece in quest.built:
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(str(piece[2]))
		if piece[3]:
			material.emission_enabled = true
			material.emission = material.albedo_color
			material.emission_energy_multiplier = 0.6
		var mesh := BoxMesh.new()
		mesh.size = piece[1]
		mesh.material = material
		var part := MeshInstance3D.new()
		part.mesh = mesh
		part.position = piece[0]
		made.add_child(part)

## Whoever speaks and has no town figure stands beside the post. No collision.
static func _figures(root: Node3D, quest: Dictionary) -> void:
	var placed := []
	for step in quest.steps:
		var who: String = step[2]
		if who in placed or not quest.get("figures", {}).has(who):
			continue
		placed.append(who)
		var sprite := Sprite3D.new()
		sprite.name = "Figure_" + who.validate_node_name()
		Unit.setup_sprite(sprite, Hero.sheet_frame(quest.figures[who], 0, 0))
		sprite.pixel_size = Hero.PIXEL
		sprite.offset = Vector2(0, Hero.CELL / 2.0 - Hero.FEET)
		sprite.position = step[0] + Vector3(-0.9, 0, -0.5)
		root.add_child(sprite)

## An open step's mark is a tall post with the silver-green diamond the map uses,
## so it can be picked out of a crowded street.
static func _marker(root: Node3D, at: Vector3, color: Color, height: float, text: String, diamond := false) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("6a5030")
	var post := MeshInstance3D.new()
	var shaft := BoxMesh.new()
	shaft.size = Vector3(0.12, height, 0.12)
	shaft.material = material
	post.mesh = shaft
	post.position = at + Vector3(0, height * 0.5, 0)
	root.add_child(post)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = color
	glow.emission_enabled = true
	glow.emission = color
	glow.emission_energy_multiplier = 0.6
	var lamp := MeshInstance3D.new()
	if diamond:
		var gem := SphereMesh.new()
		gem.radius = 0.22
		gem.height = 0.6
		gem.radial_segments = 4
		gem.rings = 1
		glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		# Drawn over foliage and stalls, so a crowded spot cannot hide it.
		glow.no_depth_test = true
		glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glow.render_priority = 2
		gem.material = glow
		lamp.mesh = gem
		lamp.position = at + Vector3(0, height + 0.34, 0)
	else:
		var ball := SphereMesh.new()
		ball.radius = 0.16
		ball.height = 0.32
		ball.material = glow
		lamp.mesh = ball
		lamp.position = at + Vector3(0, height + 0.16, 0)
	root.add_child(lamp)
	if text != "":
		var label := Label3D.new()
		label.text = text
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 32
		label.pixel_size = 0.006
		label.outline_size = 8
		label.position = at + Vector3(0, height + 0.6, 0)
		root.add_child(label)
