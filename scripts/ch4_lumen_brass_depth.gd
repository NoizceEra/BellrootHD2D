extends RefCounted
## Chapter IV playable depth: Lumenwater Trail and Brass Archive
## residents. These two Underroot regions had props, field notes and
## encounters but nobody living in them; eight neighbours now keep
## the spring, the silt shelves, the reed beds and the waterwheel at
## Lumenwater, and the plate stacks, index desk and brass benches of
## the Archive. converse() mirrors ch3_lebellia_depth: first talk
## records the oral history (existing flags.testimonies), only a
## later talk offers that resident's errand, and every errand carries
## a kindness across to the other region, so the ring walks the road
## between water and brass. Errand state lives only in flags.chests
## string keys (ch4lb_ask_/ch4lb_met_/ch4lb_done_): no new save
## fields, no schema change, old saves load untouched. Solo play
## only; the game.gd wrapper refuses shared sessions. Cozy errands,
## Chorlings come and go as they please, the silt marks and the
## dormant navigator stay unexplained, and nothing here settles an
## old mystery.
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
const Props = preload("res://scripts/underroot/props.gd")

## Source key -> resident. Positions are region-local, clear of the
## roads, the spring, the navigator and the placed story props.
const RESIDENTS := {
	"lumen_spring": {"region": "underroot_lumenwater", "name": "Sella Springwatch", "role": "Spring tender", "at": Vector3(-3.4, 0, -6.8), "tint": "#5c8262", "speech": "Drink if you are thirsty. The spring does not keep a ledger, and neither do I."},
	"lumen_silt": {"region": "underroot_lumenwater", "name": "Corin Siltreader", "role": "Silt sampler", "at": Vector3(11.0, 0, -7.6), "tint": "#6d8a7a", "speech": "I jar the silt by depth and label what I saw, not what I hoped. The jars disagree politely."},
	"lumen_reeds": {"region": "underroot_lumenwater", "name": "Mab Reedbinder", "role": "Reed binder", "at": Vector3(-8.0, 0, 8.6), "tint": "#7a9a5c", "speech": "Cut reeds high and the bed forgives you by spring. Cut low and you are only borrowing trouble."},
	"lumen_wheel": {"region": "underroot_lumenwater", "name": "Tobin Wheelwright", "role": "Waterwheel tender", "at": Vector3(12.4, 0, 7.8), "tint": "#5f7d8c", "speech": "The wheel turns at the water's pace, not mine. I oil, I listen, I do not hurry either of us."},
	"brass_plates": {"region": "underroot_archive", "name": "Odette Brasskey", "role": "Plate archivist", "at": Vector3(-9.0, 0, -4.4), "tint": "#a28762", "speech": "Every plate is shelved by the question it asks. Answers, when they exist, keep their own shelf."},
	"brass_bench": {"region": "underroot_archive", "name": "Ansel Cogwright", "role": "Brass mender", "at": Vector3(10.6, 0, 3.4), "tint": "#96805e", "speech": "A bent tooth is not a broken wheel. I mend what is worn and leave what is merely old."},
	"brass_index": {"region": "underroot_archive", "name": "Willa Indexhand", "role": "Index keeper", "at": Vector3(-13.0, 0, 4.6), "tint": "#8a7a9a", "speech": "The index says where things were last seen. Where they have wandered since is their business."},
	"brass_stacks": {"region": "underroot_archive", "name": "Hollis Platekeeper", "role": "Stack keeper", "at": Vector3(13.0, 0, -4.4), "tint": "#7d7466", "speech": "Dust the stacks, mind the ladders, and never shelve a warm plate. That is the whole of my law."},
}

const VOICE_BY_SOURCE := {
	"lumen_spring": "lumenwater-sella",
	"lumen_silt": "lumenwater-corin",
	"lumen_reeds": "lumenwater-mab",
	"lumen_wheel": "lumenwater-tobin",
	"brass_plates": "brass-odette",
	"brass_bench": "brass-ansel",
	"brass_index": "brass-willa",
	"brass_stacks": "brass-hollis",
}

## After-gated follow-ups: giver/target are VOICES ids, one errand
## per resident, each crossing between Lumenwater and the Archive.
## Rewards are existing materials plus Chimes, granted exactly once.
const QUESTS := {
	"sella_jar_for_plates": {
		"giver": "lumenwater-sella", "target": "brass-odette",
		"name": "Spring Water for the Plates",
		"ask": "Since you listened: tell Odette at the Brass Archive that the spring ran clear this morning, so the plate-washing jar can be filled without settling. Clear water, no ledger, as always.",
		"remind": "Odette shelves the archive plates by the question they ask. Word that the spring ran clear, whenever your road crosses east.",
		"target_line": "Sella's spring ran clear? Then the plates get washed today, and the questions will shine. Tell her the archive lamp thanks the water.",
		"done": "Odette washed a whole stack by lamplight and sent back a polished brass cup for the spring shelf, for whoever arrives thirsty after dark.",
		"material": "mist", "count": 3, "coins": 100,
	},
	"odette_label_for_silt": {
		"giver": "brass-odette", "target": "lumenwater-corin",
		"name": "Labels That Admit Doubt",
		"ask": "Since you heard me out: ask Corin at the silt shelves whether archive labels with a wide margin would serve the sample jars, so a reading and its doubt can share one label.",
		"remind": "Corin jars the Lumenwater silt by depth. Wide-margin labels for the jars, if they would serve.",
		"target_line": "Odette's wide margins? Gladly. Half my jars disagree with the other half, and now the labels can say so in good light.",
		"done": "The jars wear their new labels, readings and doubts side by side, and Corin left a lamp burning over the shelves for late readers of silt.",
		"material": "wickthread", "count": 2, "coins": 100,
	},
	"corin_coil_for_bench": {
		"giver": "lumenwater-corin", "target": "brass-ansel",
		"name": "A Coil from the Channel",
		"ask": "You sat with the jars a moment, so carry this: tell Ansel at the brass bench that a spring coil washed into the channel silt, bright and unbent, and it is his if he wants it for mending.",
		"remind": "Ansel mends brass in the Archive. A bright coil from the channel silt, whenever you cross east.",
		"target_line": "Corin found a coil in the silt? Then some traveller's lamp gets its spring back. Tell Corin the bench owes the channel a kindness.",
		"done": "Ansel fitted the coil into a waiting lantern and set it by the bench, burning steady for whoever mends late.",
		"material": "lantern_amber", "count": 2, "coins": 105,
	},
	"ansel_clasp_for_reeds": {
		"giver": "brass-ansel", "target": "lumenwater-mab",
		"name": "A Clasp for the Reed Bundles",
		"ask": "Since you listened: ask Mab at the reed beds whether a brass clasp would serve her bundles better than twine, and which size her hands prefer. Mended, not new; old is not broken.",
		"remind": "Mab binds reeds at Lumenwater. A brass clasp for the bundles, and the size her hands prefer.",
		"target_line": "Ansel offers a clasp? The wide one, tell him, for bundles cut high. And tell him the reed bed sends its thanks with the evening light on the water.",
		"done": "The wide clasp holds Mab's bundles neat by the path, catching the lantern glow, and no reed was cut low for it.",
		"material": "feather", "count": 3, "coins": 105,
	},
	"mab_mat_for_index": {
		"giver": "lumenwater-mab", "target": "brass-willa",
		"name": "A Reed Mat for the Index Desk",
		"ask": "Since you rested by the beds: ask Willa at the index desk whether a woven reed mat would keep the index cards from sliding, cut high and bound kind.",
		"remind": "Willa keeps the Archive index. A reed mat for the desk, if the cards would rest easier on it.",
		"target_line": "Mab's mat for my cards? Gladly. Things wander less on a warm mat, and what wanders is still their business. Tell her the desk lamp approves.",
		"done": "The mat lies under the index cards, smelling faintly of reeds, and Willa reads by warm light with nothing sliding away.",
		"material": "wickthread", "count": 2, "coins": 110,
	},
	"willa_card_for_wheel": {
		"giver": "brass-willa", "target": "lumenwater-tobin",
		"name": "An Index Card for the Wheel",
		"ask": "You heard me out, so carry this: tell Tobin at the waterwheel that the index now holds a card for the wheel, last seen turning, so nobody need worry where it has wandered.",
		"remind": "Tobin tends the Lumenwater wheel. Word that the index keeps its card, last seen turning.",
		"target_line": "Willa indexed the wheel? Then it is officially somewhere, which is more than most of us can claim. Tell her it turns on, at the water's pace, in good light.",
		"done": "Willa stamped the card with the evening's date and left the whereabouts line kindly blank, the desk lamp warm over the drawer.",
		"material": "mist", "count": 3, "coins": 110,
	},
	"tobin_oil_for_stacks": {
		"giver": "lumenwater-tobin", "target": "brass-hollis",
		"name": "Wheel Oil for the Ladders",
		"ask": "Since you listened to the wheel awhile: ask Hollis among the stacks whether a flask of wheel oil would serve the archive ladders, so they climb quiet and nobody is startled on a high shelf.",
		"remind": "Hollis keeps the Archive stacks and ladders. Wheel oil for quiet climbing, if it would serve.",
		"target_line": "Tobin's oil for my ladders? Gladly. Quiet ladders, dusted stacks, no warm plates shelved. Tell him the stack lantern will burn the steadier for it.",
		"done": "The ladders climb without a creak now, and Hollis left the stack lantern lit a little later for the last reader down.",
		"material": "lantern_amber", "count": 2, "coins": 115,
	},
	"hollis_cup_for_spring": {
		"giver": "brass-hollis", "target": "lumenwater-sella",
		"name": "A Second Cup for the Spring",
		"ask": "Since you heard the whole of my law: tell Sella at the spring that the stacks have a second brass cup to spare, polished and cool, for the shelf by the water. Never shelve a warm plate; a cool cup is another matter.",
		"remind": "Sella tends the Lumenwater spring. A second cool brass cup for the shelf, whenever you cross west.",
		"target_line": "Hollis sends a second cup? Then two travellers can drink at once and neither keeps a ledger. Tell him the spring shelf glows warm at dusk now, brass and water together.",
		"done": "Two cups wait on the spring shelf, catching the last light, and the water runs clear for whoever arrives next.",
		"material": "stew", "count": 1, "coins": 115,
	},
}

static func voice_for(source_id: String) -> String:
	return str(VOICE_BY_SOURCE.get(source_id, ""))

static func ask_key(quest_id: String) -> String:
	return "ch4lb_ask_" + quest_id

static func met_key(quest_id: String) -> String:
	return "ch4lb_met_" + quest_id

static func done_key(quest_id: String) -> String:
	return "ch4lb_done_" + quest_id

static func quest_of_giver(voice_id: String) -> String:
	for quest_id in QUESTS:
		if QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

static func state(flags: Dictionary, quest_id: String) -> String:
	if not QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if done_key(quest_id) in chests:
		return "complete"
	if ask_key(quest_id) in chests:
		return "ready" if met_key(quest_id) in chests else "seeking"
	if not QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	return "offer"

## Nearest resident of a region within talking distance, or "".
static func nearby(region_id: String, local: Vector3) -> String:
	if not local.is_finite() or absf(local.y) > 1.6:
		return ""
	var nearest := ""
	var best := 2.0
	for source_id in RESIDENTS:
		if RESIDENTS[source_id].region != region_id:
			continue
		var at: Vector3 = RESIDENTS[source_id].at
		var distance := Vector2(local.x - at.x, local.z - at.z).length()
		if distance <= best:
			best = distance
			nearest = source_id
	return nearest

## Place this region's residents: simple code-built figures with a
## range-culled nameplate, matching the refuge fallback figures.
static func decorate(parent: Node3D, region_id: String) -> void:
	var group := Node3D.new()
	group.name = "LumenBrassResidents"
	parent.add_child(group)
	for source_id in RESIDENTS:
		var resident: Dictionary = RESIDENTS[source_id]
		if resident.region != region_id:
			continue
		var node := Node3D.new()
		node.name = "Resident_" + source_id
		node.position = resident.at
		group.add_child(node)
		Props.cylinder(node, Vector3(0, .43, 0), .32, .45, .68,
			Props.material(Color(str(resident.tint))), 8)
		var head := SphereMesh.new()
		head.radius = .33
		head.height = .53
		Props.mesh(node, head, Vector3(0, .97, 0),
			Props.material(Color("#c9b18c")))
		var label := Label3D.new()
		label.text = str(resident.name)
		label.font_size = 32
		label.pixel_size = .009
		label.position = Vector3(0, 1.65, 0)
		label.visibility_range_end = 12.0
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		node.add_child(label)

## One conversation with a resident. Mutates flags in place
## (testimonies / chests / bag / coins only) and returns
## {line, changed, testimony}, mirroring ch3_lebellia_depth.
static func converse(flags: Dictionary, source_id: String) -> Dictionary:
	var result := {"line": "", "changed": false, "testimony": false}
	var voice_id := voice_for(source_id)
	if voice_id == "" or not Lore.VOICES.has(voice_id):
		return result
	if not flags.has("chests") or not flags.has("testimonies"):
		return result
	var lines: Array = []
	var met_any := false
	for quest_id in QUESTS:
		if QUESTS[quest_id].target != voice_id:
			continue
		if state(flags, quest_id) == "seeking":
			flags.chests.append(met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(QUESTS[quest_id].target_line))
	if not voice_id in flags.testimonies:
		flags.testimonies.append(voice_id)
		result.changed = true
		result.testimony = true
		lines.append("\n\n%s: %s (Oral history recorded in your journal.)" % [str(Lore.voice(voice_id)[0]), str(Lore.voice(voice_id)[1])])
		result.line = " ".join(lines)
		return result
	if met_any:
		result.line = " ".join(lines)
		return result
	var quest_id := quest_of_giver(voice_id)
	if quest_id != "":
		var quest: Dictionary = QUESTS[quest_id]
		match state(flags, quest_id):
			"offer":
				flags.chests.append(ask_key(quest_id))
				result.changed = true
				lines.append("%s — %s" % [str(quest.name), str(quest.ask)])
			"seeking":
				lines.append(str(quest.remind))
			"ready":
				flags.chests.append(done_key(quest_id))
				Items.add(flags, str(quest.material), int(quest.count))
				flags.coins = int(flags.get("coins", 0)) + int(quest.coins)
				result.changed = true
				lines.append("%s (+%d %s, +%d Chimes)" % [str(quest.done),
					int(quest.count), str(Items.ITEMS[quest.material].name),
					int(quest.coins)])
			_:
				pass
	result.line = " ".join(lines)
	return result
