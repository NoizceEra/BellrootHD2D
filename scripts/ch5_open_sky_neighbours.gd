extends RefCounted
## Chapter V playable depth: Great Plains / Windgrass Reach
## neighbours. The Outer Watch had its four story contacts and
## three settlement neighbours, Windgrass its three contacts and
## three settlement neighbours, but the fox camp, the owl
## lookout, the lantern-road milestone, the Open Sky bridgehead,
## the courier station, the signal tower and the Eastern
## Waystation camp (kettle, note board, streamer poles) had props
## and nobody simply living by them; nine neighbours now keep
## those places. converse() mirrors ch4_annex_vault_accord_depth:
## first talk records the oral history (existing
## flags.testimonies), only a later talk offers that resident's
## errand, and every errand carries a kindness across between
## the Great Plains frontier and Windgrass Reach, so the ring
## walks the open-sky road both ways. Errand state lives only in
## flags.chests string keys (ch5os_ask_/ch5os_met_/ch5os_done_):
## no new save fields, no schema change, old saves load
## untouched. Solo play only; the game.gd wrapper refuses shared
## sessions. Cozy errands, Chorlings come and go as they please,
## Sedge is alive and gone east and his lantern stays half-full,
## and nothing here settles an old mystery.
##
## Second asks (wave 12): every neighbour now gives one more
## errand, chain-gated on completing their own first errand (and
## their testimony, already heard before the first offer), each
## carrying a kindness to a new cross-region pairing instead of
## repeating the first ring. State lives only in flags.chests
## string keys (ch5os_ask2_/ch5os_met2_/ch5os_done2_): still no
## new save fields, no new voices, lore.gd untouched.
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
const Props = preload("res://scripts/underroot/props.gd")

## Source key -> resident. Positions are region-local, clear of
## the roads, arrivals/exits, story sites, settlement people and
## rooms, roadwork benches, the waystation-lantern shrine, the
## bridge-defence prompt and the court-proof bend, so no resident
## shadows a story interaction.
const RESIDENTS := {
	"camp_cook": {"region": "great_plains_frontier", "name": "Poppy Ashkettle", "role": "Fox camp cook", "at": Vector3(-20, 0, 19), "tint": "#a86a4a", "speech": "Soup first, questions after. Nobody ever made a good decision about a long road on an empty stomach."},
	"lookout_tender": {"region": "great_plains_frontier", "name": "Hollis Vane", "role": "Owl lookout tender", "at": Vector3(6, 0, -18), "tint": "#6a7a8a", "speech": "I keep the lookout ladder sound and the weather slate honest. What the owls see from up there is theirs to tell."},
	"milestone_mender": {"region": "great_plains_frontier", "name": "Marlowe Quinn", "role": "Lantern-road milestone mender", "at": Vector3(33, 0, 6), "tint": "#8a7a52", "speech": "A milestone should tell you how far kindness has already carried you, not just how far is left."},
	"bridgehead_keeper": {"region": "great_plains_frontier", "name": "Willa Bannerkeep", "role": "Open Sky bridgehead keeper", "at": Vector3(24, 0, -19), "tint": "#7a6a8a", "speech": "I mend the ally standards and sweep the bridgehead stones. A quiet bridge is a bridge doing its job."},
	"courier_saddler": {"region": "great_plains_windgrass", "name": "Otto Saddlestrong", "role": "Courier station saddler", "at": Vector3(-30, 0, 16), "tint": "#8a5e42", "speech": "Every strap checked twice, every buckle oiled once. A courier's whole day hangs on small leather kindnesses."},
	"tower_ropekeeper": {"region": "great_plains_windgrass", "name": "Nessa Cordage", "role": "Signal tower ropekeeper", "at": Vector3(-3, 0, -19), "tint": "#5e7a6a", "speech": "Rope, pulley, patience. The tower light goes up steady because somebody down here minds the knots."},
	"note_board_keeper": {"region": "great_plains_windgrass", "name": "Ivo Blanknote", "role": "Waystation note-board keeper", "at": Vector3(13, 0, 19), "tint": "#7d7466", "speech": "I pin the notes travellers leave and keep one corner of the board empty, for whoever has not arrived yet."},
	"waystation_kettle": {"region": "great_plains_windgrass", "name": "Mabel Kettlebright", "role": "Eastern Waystation kettle keeper", "at": Vector3(36, 0, 20), "tint": "#a28762", "speech": "Kettle's on, bench is dry, trough is full. The waystation asks little and offers it warmly."},
	"horizon_streamer": {"region": "great_plains_windgrass", "name": "Sorrel Windribbon", "role": "Horizon streamer tender", "at": Vector3(42, 0, 10), "tint": "#6d8a5c", "speech": "The streamers tell the wind's mood before the grass does. I just keep their ribbons from tangling."},
}

const VOICE_BY_SOURCE := {
	"camp_cook": "plains-poppy",
	"lookout_tender": "plains-hollis",
	"milestone_mender": "plains-marlowe",
	"bridgehead_keeper": "plains-willa",
	"courier_saddler": "windgrass-otto",
	"tower_ropekeeper": "windgrass-nessa",
	"note_board_keeper": "windgrass-ivo",
	"waystation_kettle": "windgrass-mabel",
	"horizon_streamer": "windgrass-sorrel",
}

## After-gated follow-ups: giver/target are VOICES ids, one errand
## per resident, each crossing between the frontier and Windgrass.
## Rewards are existing materials plus Chimes, granted exactly once.
const QUESTS := {
	"poppy_recipe_for_kettle": {
		"giver": "plains-poppy", "target": "windgrass-mabel",
		"name": "A Recipe Card for the Kettle",
		"ask": "Since you listened: carry my soup recipe card east to Mabel at the Eastern Waystation kettle, so travellers who reach her bench get the same warm bowl they would get at this camp.",
		"remind": "Mabel keeps the waystation kettle in Windgrass. My recipe card, whenever your road crosses east.",
		"target_line": "Poppy's recipe card? Then the kettle gets camp soup and the bench gets campers who linger. Tell her the waystation lamp burns warm for her pot.",
		"done": "The recipe card is pinned by the kettle in lamplight, already splashed once, which Poppy says is how a recipe knows it is loved.",
		"material": "stew", "count": 1, "coins": 110,
	},
	"mabel_tea_for_milestone": {
		"giver": "windgrass-mabel", "target": "plains-marlowe",
		"name": "Kettle Tea for the Milestone",
		"ask": "You sat by my kettle a moment, so carry this west: tell Marlowe at the lantern-road milestone that a flask of kettle tea is his, for whoever stops to read the stone and needs warming first.",
		"remind": "Marlowe mends the milestone on the Great Plains. Kettle tea for stone-readers, whenever you cross west.",
		"target_line": "Mabel's tea for my milestone? Then the next tired reader warms their hands before they count the miles. Tell her the milestone lantern glows thanks.",
		"done": "The flask hangs by the milestone in the lantern glow, and Marlowe has chalked a small cup beside the miles, which everyone understands.",
		"material": "lantern_amber", "count": 2, "coins": 110,
	},
	"marlowe_chalk_for_board": {
		"giver": "plains-marlowe", "target": "windgrass-ivo",
		"name": "Milestone Chalk for the Note Board",
		"ask": "Since you heard me out: ask Ivo at the Eastern Waystation note board whether a stick of milestone chalk would serve, so travellers can leave a kind word even when their pencil is lost to the grass.",
		"remind": "Ivo keeps the waystation note board. Milestone chalk for lost pencils, if it would serve.",
		"target_line": "Marlowe's chalk for my board? Gladly. A kind word should never wait on a found pencil. Tell him the board lamp glows over a fresh corner tonight.",
		"done": "The chalk rests in a tin under the board's warm lamp, and the empty corner already holds one small chalk sun, unsigned and welcome.",
		"material": "mist", "count": 3, "coins": 115,
	},
	"ivo_note_for_bridgehead": {
		"giver": "windgrass-ivo", "target": "plains-willa",
		"name": "A Blank Note for the Bridgehead",
		"ask": "Since you listened: ask Willa at the Open Sky bridgehead whether she would keep one blank note from my board by the standards, for the traveller who arrives with something to say and nothing to say it on.",
		"remind": "Willa keeps the bridgehead standards on the Great Plains. One blank note for the standards, whenever you cross west.",
		"target_line": "Ivo's blank note for my bridgehead? Gladly. A quiet bridge should still leave room for a traveller's words. Tell him the bridgehead lantern keeps it dry and lit.",
		"done": "The blank note waits in a dry tin by the standards under warm lantern light, ready for words nobody has needed yet.",
		"material": "feather", "count": 3, "coins": 115,
	},
	"willa_ribbon_for_streamers": {
		"giver": "plains-willa", "target": "windgrass-sorrel",
		"name": "Standard Ribbon for the Streamers",
		"ask": "You heard me out, so carry this east: tell Sorrel at the horizon streamer poles that the standards have ribbon offcuts to spare, bright enough to read the wind by and too good to throw to the grass.",
		"remind": "Sorrel tends the streamer poles at the Windgrass horizon. Standard ribbon offcuts, whenever your road crosses east.",
		"target_line": "Willa's ribbon for my streamers? Then the wind gets read in ally colours and the horizon dresses for company. Tell her the streamer lanterns glow thanks at dusk.",
		"done": "The offcuts fly from the poles in the evening light, bright against the grass, and Sorrel reads tomorrow's weather in ribbons.",
		"material": "wickthread", "count": 2, "coins": 120,
	},
	"sorrel_reading_for_lookout": {
		"giver": "windgrass-sorrel", "target": "plains-hollis",
		"name": "A Wind Reading for the Lookout",
		"ask": "Since you watched the ribbons with me: carry my morning wind reading west to Hollis at the owl lookout, so the weather slate can hold the grass's opinion beside the sky's.",
		"remind": "Hollis tends the owl lookout on the Great Plains. My wind reading for the slate, whenever you cross west.",
		"target_line": "Sorrel's reading for my slate? Then the slate holds grass and sky side by side, agreeing where they agree. Tell her the lookout lantern burns steady for her ribbons.",
		"done": "The reading is chalked under the slate's warm lamp, grass first and sky second, and Hollis says the owls have not objected once.",
		"material": "feather", "count": 3, "coins": 120,
	},
	"hollis_strap_for_saddler": {
		"giver": "plains-hollis", "target": "windgrass-otto",
		"name": "A Lookout Strap for the Saddler",
		"ask": "Since you listened below the lookout: ask Otto at the Windgrass courier station whether a spare lookout strap would serve his saddles, worn soft by weather and still strong where it counts.",
		"remind": "Otto saddles the couriers in Windgrass. A weather-soft lookout strap, if it would serve.",
		"target_line": "Hollis sends a strap? Gladly. Leather that has held a lookout will hold a courier's whole day. Tell him the station lantern glows over the bench tonight.",
		"done": "The strap hangs oiled by the saddle bench in lamplight, waiting for the courier whose day it will quietly hold together.",
		"material": "mist", "count": 3, "coins": 125,
	},
	"otto_leather_for_pot": {
		"giver": "windgrass-otto", "target": "plains-poppy",
		"name": "Saddle Leather for the Camp Pot",
		"ask": "Since you heard the buckles out: ask Poppy at the fox camp on the Great Plains whether a saddle-leather strap would serve her soup pot's bail, so a full pot lifts steady and nobody's supper swings.",
		"remind": "Poppy cooks at the fox camp on the Great Plains. A leather strap for the pot bail, whenever you cross west.",
		"target_line": "Otto's leather for my pot? Then supper lifts steady and the camp eats unspilled. Tell him the camp lantern glows warm for the saddle bench.",
		"done": "The strap hangs oiled by the fire in the lantern glow, and the pot comes off the coals smooth as a courier's best day.",
		"material": "wickthread", "count": 2, "coins": 125,
	},
	"nessa_rope_for_camp": {
		"giver": "windgrass-nessa", "target": "plains-poppy",
		"name": "Tower Rope for the Camp Tents",
		"ask": "Since you minded the knots with me: tell Poppy at the fox camp on the Great Plains that the tower has sound rope to spare for her tent lines, so the next storm finds the camp snug and the soup unspilled.",
		"remind": "Poppy cooks at the fox camp on the Great Plains. Sound tower rope for the tent lines, whenever you cross west.",
		"target_line": "Nessa's rope for my tents? Then the camp rides out the next storm snug, and the soup stays in the pot where it belongs. Tell her the camp lantern burns warm for the tower.",
		"done": "The tent lines are re-tied in the campfire glow, each knot checked twice, and Poppy has hung a small lantern from the strongest one.",
		"material": "lantern_amber", "count": 2, "coins": 130,
	},
}

## Second asks: giver/target are VOICES ids, one per resident,
## each crossing between the frontier and Windgrass to a different
## recipient than that resident's first errand ("after" names the
## first errand that must be complete). Nessa, never visited in
## the first ring, is visited here; Willa receives twice because
## five Windgrass givers cross to four frontier neighbours.
const SECOND_QUESTS := {
	"poppy_herbs_for_board": {
		"giver": "plains-poppy", "target": "windgrass-ivo",
		"after": "poppy_recipe_for_kettle",
		"name": "Camp Herbs for the Note Board",
		"ask": "Mabel's kettle has my soup now, so pass the warmth on: ask Ivo at the Eastern Waystation note board whether a bundle of camp herbs may hang by the notes, so travellers read them smelling supper and hope.",
		"remind": "Ivo keeps the waystation note board. Camp herbs by the notes, whenever your road crosses east.",
		"target_line": "Poppy's herbs for my board? Gladly. Notes read better with supper in the air. Tell her the board lamp glows green and warm tonight.",
		"done": "The herbs hang beside the notes in the board's warm lamplight, and the empty corner smells faintly of soup, which everyone agrees is an invitation.",
		"material": "stew", "count": 1, "coins": 130,
	},
	"hollis_feather_for_streamers": {
		"giver": "plains-hollis", "target": "windgrass-sorrel",
		"after": "hollis_strap_for_saddler",
		"name": "A Shed Feather for the Streamers",
		"ask": "Otto's bench has my strap, so one more kindness east: tell Sorrel at the horizon streamer poles that an owl shed a feather below the lookout, free as it fell, and it may ride the ribbons if she likes.",
		"remind": "Sorrel tends the streamer poles at the Windgrass horizon. One shed feather for the ribbons, whenever you cross east.",
		"target_line": "Hollis sends a shed feather? Gladly. The ribbons will carry a little lookout sky with them. Tell him the streamer lanterns glow thanks at dusk.",
		"done": "The feather rides the lowest streamer in the evening light, turning slow circles, and Sorrel reads the wind in ribbon and feather together.",
		"material": "feather", "count": 3, "coins": 132,
	},
	"marlowe_chalk_for_tower": {
		"giver": "plains-marlowe", "target": "windgrass-nessa",
		"after": "marlowe_chalk_for_board",
		"name": "Milestone Chalk for the Tower Rope",
		"ask": "Ivo's board has its chalk, so carry the next stick east: ask Nessa at the signal tower whether milestone chalk would serve to mark her rope lengths, so the light goes up measured and steady.",
		"remind": "Nessa keeps the signal tower ropes in Windgrass. Milestone chalk for the rope marks, whenever you cross east.",
		"target_line": "Marlowe's chalk for my ropes? Gladly. A marked rope is a promise the light keeps. Tell him the tower lantern burns steady thanks.",
		"done": "Chalk marks ring the tower ropes in the lamplight, each length known kindly, and the tower light rises without a single guess.",
		"material": "mist", "count": 3, "coins": 134,
	},
	"willa_patch_for_kettle": {
		"giver": "plains-willa", "target": "windgrass-mabel",
		"after": "willa_ribbon_for_streamers",
		"name": "A Standard Patch for the Kettle Mitt",
		"ask": "Sorrel's poles fly my ribbon, so pass the offcuts on: ask Mabel at the Eastern Waystation kettle whether a standard-cloth patch would mend her kettle mitt, bright enough to find in the steam.",
		"remind": "Mabel keeps the waystation kettle in Windgrass. A bright patch for the kettle mitt, whenever you cross east.",
		"target_line": "Willa's patch for my mitt? Gladly. No more scorched thumbs at the waystation bench. Tell her the kettle lamp glows warm thanks.",
		"done": "The patch sits bright on the mitt by the kettle's warm glow, ally colours and all, and Mabel lifts the pot like a small standard.",
		"material": "wickthread", "count": 2, "coins": 136,
	},
	"otto_loop_for_milestone": {
		"giver": "windgrass-otto", "target": "plains-marlowe",
		"after": "otto_leather_for_pot",
		"name": "A Leather Loop for the Milestone Lantern",
		"ask": "Poppy's pot lifts steady now, so carry this west: tell Marlowe at the lantern-road milestone that a saddle-leather loop is his for the milestone lantern, so it hangs true in any wind off the grass.",
		"remind": "Marlowe mends the milestone on the Great Plains. A leather loop for its lantern, whenever you cross west.",
		"target_line": "Otto's loop for my lantern? Then the light hangs true and tired readers find the stone kindly. Tell him the milestone lantern glows thanks.",
		"done": "The lantern hangs true in its leather loop, warm over the chalked miles, and Marlowe has oiled the loop twice for luck.",
		"material": "lantern_amber", "count": 2, "coins": 138,
	},
	"nessa_line_for_standards": {
		"giver": "windgrass-nessa", "target": "plains-willa",
		"after": "nessa_rope_for_camp",
		"name": "A Tower Line for the Ally Standards",
		"ask": "Poppy's tents stand snug, so one more length west: ask Willa at the Open Sky bridgehead whether a sound tower line would serve to hoist the ally standards, steady as the tower light itself.",
		"remind": "Willa keeps the bridgehead standards on the Great Plains. A tower line for the hoist, whenever you cross west.",
		"target_line": "Nessa's line for my standards? Gladly. They will rise steady and rest quiet. Tell her the bridgehead lantern keeps the knots lit.",
		"done": "The standards rise on the tower line in the bridgehead lantern glow, smooth as a signal, and Willa checks each knot twice.",
		"material": "wickthread", "count": 3, "coins": 140,
	},
	"ivo_note_for_slate": {
		"giver": "windgrass-ivo", "target": "plains-hollis",
		"after": "ivo_note_for_bridgehead",
		"name": "A Traveller's Note for the Weather Slate",
		"ask": "Willa's bridgehead keeps its blank note, so carry a filled one west: tell Hollis at the owl lookout that a traveller left a kind weather note on my board, and it may pin beside the slate if it pleases him.",
		"remind": "Hollis tends the owl lookout on the Great Plains. A traveller's weather note for the slate, whenever you cross west.",
		"target_line": "Ivo sends a traveller's note for my slate? Gladly. Grass, sky, and now a stranger's kind eye. Tell him the lookout lantern burns warm thanks.",
		"done": "The note pins beside the slate under the lookout's warm lamp, three weathers agreeing where they agree, and the owls have not objected.",
		"material": "feather", "count": 3, "coins": 142,
	},
	"mabel_tea_for_camp": {
		"giver": "windgrass-mabel", "target": "plains-poppy",
		"after": "mabel_tea_for_milestone",
		"name": "Kettle Tea Leaves for the Camp Pot",
		"ask": "Marlowe's milestone has its flask, so carry the leaves west: tell Poppy at the fox camp that a twist of kettle tea leaves is hers, for the quiet hour after supper when the camp tells its stories.",
		"remind": "Poppy cooks at the fox camp on the Great Plains. Kettle tea leaves for the story hour, whenever you cross west.",
		"target_line": "Mabel's tea leaves for my camp? Then supper ends warm and the stories run long. Tell her the camp lantern glows for the waystation bench.",
		"done": "The tea steeps by the campfire in the lantern glow, and Poppy has saved the last cup for whoever arrives latest, as always.",
		"material": "stew", "count": 1, "coins": 144,
	},
	"sorrel_knot_for_standards": {
		"giver": "windgrass-sorrel", "target": "plains-willa",
		"after": "sorrel_reading_for_lookout",
		"name": "A Ribbon Knot for the Standards",
		"ask": "Hollis has my wind reading, so carry its knot west: tell Willa at the Open Sky bridgehead that the streamer knot holds in any grass wind yet still unties kind, and her standards are welcome to it.",
		"remind": "Willa keeps the bridgehead standards on the Great Plains. A streamer knot that unties kind, whenever you cross west.",
		"target_line": "Sorrel's knot for my standards? Gladly. Held fast, let go kindly — that is the whole bridge in one knot. Tell her the bridgehead lantern glows thanks.",
		"done": "The streamer knot ties the standards in the warm lantern light, holding through the evening wind and untying kind at dusk.",
		"material": "lantern_amber", "count": 2, "coins": 146,
	},
}

static func voice_for(source_id: String) -> String:
	return str(VOICE_BY_SOURCE.get(source_id, ""))

static func ask_key(quest_id: String) -> String:
	return "ch5os_ask_" + quest_id

static func met_key(quest_id: String) -> String:
	return "ch5os_met_" + quest_id

static func done_key(quest_id: String) -> String:
	return "ch5os_done_" + quest_id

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

static func second_ask_key(quest_id: String) -> String:
	return "ch5os_ask2_" + quest_id

static func second_met_key(quest_id: String) -> String:
	return "ch5os_met2_" + quest_id

static func second_done_key(quest_id: String) -> String:
	return "ch5os_done2_" + quest_id

static func second_quest_of_giver(voice_id: String) -> String:
	for quest_id in SECOND_QUESTS:
		if SECOND_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's first errand is complete
## and their testimony has been heard.
static func second_state(flags: Dictionary, quest_id: String) -> String:
	if not SECOND_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if second_done_key(quest_id) in chests:
		return "complete"
	if second_ask_key(quest_id) in chests:
		return "ready" if second_met_key(quest_id) in chests else "seeking"
	if not SECOND_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if state(flags, str(SECOND_QUESTS[quest_id].after)) != "complete":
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
## range-culled nameplate, matching the deep-region fallback figures.
static func decorate(parent: Node3D, region_id: String) -> void:
	var group := Node3D.new()
	group.name = "OpenSkyNeighbours"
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
## {line, changed, testimony}, mirroring the Ch IV depth modules.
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
	for quest_id in SECOND_QUESTS:
		if SECOND_QUESTS[quest_id].target != voice_id:
			continue
		if second_state(flags, quest_id) == "seeking":
			flags.chests.append(second_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(SECOND_QUESTS[quest_id].target_line))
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
		var first_was_complete := state(flags, quest_id) == "complete"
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
		# Second ask opens on a later talk, not the completing one.
		if first_was_complete:
			var second_id := second_quest_of_giver(voice_id)
			if second_id != "":
				var second: Dictionary = SECOND_QUESTS[second_id]
				match second_state(flags, second_id):
					"offer":
						flags.chests.append(second_ask_key(second_id))
						result.changed = true
						lines.append("%s — %s" % [str(second.name), str(second.ask)])
					"seeking":
						lines.append(str(second.remind))
					"ready":
						flags.chests.append(second_done_key(second_id))
						Items.add(flags, str(second.material), int(second.count))
						flags.coins = int(flags.get("coins", 0)) + int(second.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(second.done),
							int(second.count), str(Items.ITEMS[second.material].name),
							int(second.coins)])
					"complete":
						lines.append(str(second.done))
					_:
						pass
	result.line = " ".join(lines)
	return result
