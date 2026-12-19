extends RefCounted
## Crownland ring-resident wiring (wave 15): the twenty named
## residents of lebellia_ring_community.gd PEOPLE (ten pockets
## around Lebellia, two neighbours each) had one line of speech
## and no wire to the talk system. Twelve oral histories already
## existed in Lore.VOICES (ring-* ids, #324) but could not be
## recorded in play; the other eight residents had no voice at
## all (added this wave in lore.gd). converse() is the missing
## wire, mirroring ch3_lebellia_depth: first talk records the
## testimony (existing flags.testimonies), only a later talk
## offers that resident's errand. Twenty errands form two
## circuits of ten around the ring (each pocket's first resident
## carries a kindness to the next pocket's first, and likewise
## the seconds), so kindness completed becomes kindness passed
## on around the whole ring. Errand state lives only in
## flags.chests string keys (ring_ask_/ring_met_/ring_done_):
## no new save fields, no schema change, old saves load
## untouched. Solo play only; the ring-community wrapper refuses
## shared sessions. Cozy errands, Chorlings come and go as they
## please, sender-less things stay sender-less, and nothing here
## settles an old mystery.
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")

## Source key "<region>:<index in PEOPLE[region]>" -> VOICES id.
const VOICE_BY_SOURCE := {
	"crown_north:0": "ring-orrin",
	"crown_north:1": "ring-lark",
	"crown_northeast:0": "ring-rill",
	"crown_northeast:1": "ring-pearl",
	"crown_southeast:0": "ring-barley",
	"crown_southeast:1": "ring-honey",
	"crown_south:0": "ring-slate",
	"crown_south:1": "ring-mica",
	"crown_southwest:0": "ring-clover",
	"crown_southwest:1": "ring-sorrel",
	"crown_west:0": "ring-copper",
	"crown_west:1": "ring-juniper",
	"crown_northwest:0": "ring-fable",
	"crown_northwest:1": "ring-inkwell",
	"lebellia_rootwalk:0": "ring-ash",
	"lebellia_rootwalk:1": "ring-tansy",
	"lebellia_silkterrace:0": "ring-spindle",
	"lebellia_silkterrace:1": "ring-bobbin",
	"lebellia_orchard:0": "ring-crabapple",
	"lebellia_orchard:1": "ring-pollen",
}

## After-gated follow-ups: giver/target are VOICES ids, one errand
## per resident, each carrying a kindness to the next pocket
## around the ring. Rewards are existing materials plus Chimes,
## granted exactly once.
const QUESTS := {
	"orrin_cloudline_for_rill": {
		"giver": "ring-orrin", "target": "ring-rill",
		"name": "A Cloud Line for the Fountains",
		"ask": "Since you listened: carry my morning cloud-line reading around the ring to Rill, who keeps the quiet waters the city fountains begin from, so the cascade gates can be set before the weather turns.",
		"remind": "Rill keeps the waters in the northeast pocket. My cloud-line reading, whenever your road goes around the ring.",
		"target_line": "Orrin's reading? Then the gates get set before the cascade argues. Tell him the fountain lamp will burn warm for his watchfolk tonight.",
		"done": "The reading is chalked by the fountain gate in lamplight, and the water runs even and unhurried all evening.",
		"material": "feather", "count": 3, "coins": 95,
	},
	"rill_first_water_for_barley": {
		"giver": "ring-rill", "target": "ring-barley",
		"name": "First Water for the Seed Trays",
		"ask": "You heard me out, so carry this onward: tell Barley, the seed steward in the southeast pocket, that a cup of first fountain water is set aside for the seed trays, drawn before the crowds stir it.",
		"remind": "Barley stewards the seed store southeast. First water for the trays, whenever you walk the ring that way.",
		"target_line": "Rill's first water for my trays? The strongest seeds deserve the quietest start. Tell Rill the seed-store lamp glows thanks over every tray.",
		"done": "The cup stands by the trays in warm lamplight, and Barley waters the next season one careful row at a time.",
		"material": "mist", "count": 3, "coins": 95,
	},
	"barley_sowing_dates_for_slate": {
		"giver": "ring-barley", "target": "ring-slate",
		"name": "Sowing Dates in the Field Notes",
		"ask": "Since you listened: ask Slate, the survey assistant in the south pocket, whether the field notes could hold our sowing dates in a margin, pencil only, so next year's steward knows what one pair of boots actually planted.",
		"remind": "Slate keeps field notes south, pencil for observations. Our sowing dates in a margin, if the page allows.",
		"target_line": "Barley's sowing dates? Pencil, margin, gladly. The charter keeps the official road; the notes can keep the seeds honest beside it.",
		"done": "The dates sit in the margin under Slate's lantern, pencil beside ink, and neither pretends to be the other.",
		"material": "wickthread", "count": 2, "coins": 100,
	},
	"slate_blank_corner_for_clover": {
		"giver": "ring-slate", "target": "ring-clover",
		"name": "A Blank Corner, On Purpose",
		"ask": "You sat a moment, so carry this around: tell Clover, the habitat keeper in the southwest pocket, that my newest ring survey leaves the quiet grove's moss bank blank on purpose, unlabelled and unvisited, exactly as it should be.",
		"remind": "Clover keeps the quiet grove southwest. A blank corner on the survey, left blank kindly.",
		"target_line": "Slate left my moss bank off the survey? Then the map understands the garden. Tell Slate the grove lamp stays low and grateful tonight.",
		"done": "The blank corner stays blank in the lamplight, and the moss bank goes on being nobody's business, beautifully.",
		"material": "lantern_amber", "count": 2, "coins": 100,
	},
	"clover_moss_pads_for_copper": {
		"giver": "ring-clover", "target": "ring-copper",
		"name": "Moss Pads for the Wheel Rests",
		"ask": "Since you listened: ask Copper, the wheelwright in the west pocket, whether soft moss pads from the grove edge would serve under resting wagon wheels, so the road's tired carts can sit gentle while they wait.",
		"remind": "Copper mends wheels in the west pocket. Moss pads for the wheel rests, if they would serve.",
		"target_line": "Clover's moss under my wheel rests? Every wagon deserves a sound wheel and a soft place to wait. Tell Clover the yard lantern burns warm for the grove.",
		"done": "The moss pads settle under the rests in the evening light, and the waiting carts look, somehow, less tired.",
		"material": "wickthread", "count": 3, "coins": 105,
	},
	"copper_corner_caps_for_fable": {
		"giver": "ring-copper", "target": "ring-fable",
		"name": "Brass Corners for the Manuscript Boxes",
		"ask": "You heard me out, so carry this onward: tell Fable, the manuscript keeper in the northwest pocket, that I have brass corner caps to spare for the manuscript boxes, so copied pages travel the ring without dog-earing their disagreements.",
		"remind": "Fable keeps the manuscripts northwest. Brass corner caps for the boxes, whenever you walk that way.",
		"target_line": "Copper's corner caps? Gladly. A copy and an original may disagree in comfort, but neither should arrive bent. Tell Copper the reading lamp is lit early in thanks.",
		"done": "The caps gleam on the boxes under the reading lamp, and the pages inside rest square and unhurried.",
		"material": "lantern_amber", "count": 2, "coins": 105,
	},
	"fable_vine_page_for_ash": {
		"giver": "ring-fable", "target": "ring-ash",
		"name": "A Copied Page for the Rootwalk",
		"ask": "Since you listened: carry my copy of the old vine-tending page to Ash, the root gardener on the rootwalk, so the rest stop can keep the persuading words by the arch where travellers actually sit.",
		"remind": "Ash guides the vines on the rootwalk. A copied vine-tending page for the arch, if it would help.",
		"target_line": "Fable copied the vine page for my arch? Then travellers can read the persuading words in the shade they made. Tell Fable the rootwalk lamp glows thanks.",
		"done": "The page hangs by the arch in warm light, and somebody has already left a ribbon beside it for the next walker.",
		"material": "feather", "count": 3, "coins": 110,
	},
	"ash_ribbons_for_spindle": {
		"giver": "ring-ash", "target": "ring-spindle",
		"name": "Rootwalk Ribbons, Ready for Dye",
		"ask": "You sat under the arch a moment, so carry this: ask Spindle, the thread dyer on the silkterrace, whether the rootwalk's plain rest ribbons could take a shade or two, so travellers can tell their kind wishes apart at a glance.",
		"remind": "Spindle dyes thread on the silkterrace. A shade or two for the rootwalk ribbons, if the vats allow.",
		"target_line": "Ash's rest ribbons? Every spool a different shade, and every ribbon too. Tell Ash the terrace lamp stays lit until the last colour is home.",
		"done": "The ribbons hang from the arch in evening light, each wish its own shade, none of them hurried.",
		"material": "kite_silk", "count": 2, "coins": 110,
	},
	"spindle_sorting_ribbons_for_crabapple": {
		"giver": "ring-spindle", "target": "ring-crabapple",
		"name": "Sorting Ribbons for the Fruit Baskets",
		"ask": "Since you listened: tell Crabapple, the fruit sorter in the orchard pocket, that dyed sorting ribbons are ready \u2014 kitchen, market, and the neighbour basket each its own colour, so the kind decision shows at a glance.",
		"remind": "Crabapple sorts fruit in the orchard pocket. Sorting ribbons in three shades, whenever you walk around.",
		"target_line": "Spindle's ribbons for my baskets? Then who gets fed first is decided kindly and in the open, colours and all. Tell Spindle the orchard lantern burns warm in thanks.",
		"done": "The ribbons tie the baskets under the orchard lantern, and the neighbour basket wears the brightest shade of all.",
		"material": "kite_silk", "count": 2, "coins": 115,
	},
	"crabapple_windfalls_for_orrin": {
		"giver": "ring-crabapple", "target": "ring-orrin",
		"name": "Windfalls for the Weather Watch",
		"ask": "You heard me out, so close the ring kindly: carry a basket of windfalls north to Orrin, the weather observer, for the watchfolk who read the cloud line hungry and call it dedication.",
		"remind": "Orrin watches the cloud line in the north pocket. Windfalls for the watchfolk, whenever your road comes around.",
		"target_line": "Crabapple's windfalls for the watch? Then the cloud line gets read by fed eyes. Tell Crabapple our lamp burns warm until the last basket is home.",
		"done": "The basket empties by the weather post in lamplight, and the evening reading is entered, for once, after supper.",
		"material": "stew", "count": 1, "coins": 115,
	},
	"lark_trail_reeds_for_pearl": {
		"giver": "ring-lark", "target": "ring-pearl",
		"name": "Trail Reeds for the Basketmaker",
		"ask": "Since you listened: carry this bundle of trail-side reeds around to Pearl, the reed basketmaker in the northeast pocket \u2014 cut where the path needed clearing anyway, so the mending feeds the weaving.",
		"remind": "Pearl weaves baskets in the northeast pocket. Trail reeds from the clearing, whenever you walk the ring.",
		"target_line": "Lark's trail reeds? Woven tight, they'll hold water for exactly one walk to the fountain. Tell Lark the last basket dries in the evening light, grateful.",
		"done": "The reeds join Pearl's stack under the warm lamp, path-clearing turned into baskets by morning.",
		"material": "wickthread", "count": 3, "coins": 95,
	},
	"pearl_basket_for_honey": {
		"giver": "ring-pearl", "target": "ring-honey",
		"name": "A Basket That Holds, Briefly",
		"ask": "You watched the weaving a moment, so carry this onward: tell Honey, the orchard courier in the southeast pocket, that a tight-woven basket waits for the fruit cart, for the bruised windfalls that deserve a gentle ride.",
		"remind": "Honey couriers fruit from the southeast pocket. A tight basket for the windfalls, if the cart has room.",
		"target_line": "Pearl's basket for my cart? Then the windfalls ride soft and the tally still says 'shared on the road.' Tell Pearl the cart lantern swings warm in thanks.",
		"done": "The basket rides the cart in the swinging lantern light, and not one windfall arrives the worse for the journey.",
		"material": "lantern_amber", "count": 2, "coins": 95,
	},
	"honey_fruit_for_mica": {
		"giver": "ring-honey", "target": "ring-mica",
		"name": "Fruit for the Stone Menders",
		"ask": "Since you listened: carry a small basket of orchard fruit south to Mica, the stone conservator, for the menders who work around the roots \u2014 counted twice, and any difference is shared on the road.",
		"remind": "Mica mends the old stone in the south pocket. Fruit for the menders, whenever your road goes around.",
		"target_line": "Honey's fruit for my menders? We mend around the roots and eat beside them. Tell Honey the lantern by the day's last seam glows thanks.",
		"done": "The menders share the fruit by the seam lantern, and the new stone, a shade paler, dries in good company.",
		"material": "stew", "count": 1, "coins": 100,
	},
	"mica_drying_stone_for_sorrel": {
		"giver": "ring-mica", "target": "ring-sorrel",
		"name": "A Flat Stone for Drying Herbs",
		"ask": "You heard me out, so carry this: tell Sorrel, the herbalist in the southwest pocket, that a flat mended stone is spare from the ring repairs, warm by noon and just right for drying herbs without rushing them.",
		"remind": "Sorrel keeps herbs in the southwest pocket. A flat drying stone, if the quiet grove has room.",
		"target_line": "Mica's drying stone? The grove teaches patience, and a warm stone is patience you can sit beside. Tell Mica our lamp burns low and grateful.",
		"done": "The stone warms by the grove lamp's edge, herbs drying at their own pace, exactly as the grove intends.",
		"material": "mist", "count": 3, "coins": 100,
	},
	"sorrel_sachets_for_juniper": {
		"giver": "ring-sorrel", "target": "ring-juniper",
		"name": "Calm Sachets for the Notice Board",
		"ask": "Since you listened: carry these herb sachets west to Juniper, the route clerk, for travellers reading the caravan notices while they wait to hear which road takes them home.",
		"remind": "Juniper sorts the caravan notices in the west pocket. Herb sachets for the waiting, whenever you walk that way.",
		"target_line": "Sorrel's sachets for my board? A traveler looking for home should breathe easy while they read. Tell Sorrel the board lantern stays lit in thanks.",
		"done": "The sachets hang by the notices in lamplight, and the waiting corner smells, faintly, of patience.",
		"material": "feather", "count": 3, "coins": 105,
	},
	"juniper_notices_for_inkwell": {
		"giver": "ring-juniper", "target": "ring-inkwell",
		"name": "Sturdy Paper for the Long Notices",
		"ask": "You sat by the board a moment, so carry this onward: ask Inkwell, the paper maker in the northwest pocket, whether a sturdier sheet could be spared for the longest caravan notices, the ones that must survive weather and rereading.",
		"remind": "Inkwell makes paper in the northwest pocket. A sturdier sheet for the long notices, if a batch allows.",
		"target_line": "Juniper's long notices? Good paper holds a hard sentence without tearing. Tell Juniper the drying racks keep a sheet back, labelled with the weather, for the board.",
		"done": "The sturdy sheet takes the longest notice under the board lantern, and the wind reads it without winning.",
		"material": "feather", "count": 3, "coins": 105,
	},
	"inkwell_guest_sheets_for_tansy": {
		"giver": "ring-inkwell", "target": "ring-tansy",
		"name": "Guest Sheets for the Rest Stop",
		"ask": "Since you listened: carry these weather-labelled guest sheets to Tansy, who keeps the rest stop on the rootwalk, so travellers who sit beneath the roots can leave a line for whoever rests next.",
		"remind": "Tansy keeps the rest stop on the rootwalk. Guest sheets for the bench, whenever your road goes around.",
		"target_line": "Inkwell's guest sheets? Sit beneath the roots and leave a line \u2014 that is the whole rest stop in one sentence. Tell Inkwell our lamp burns warm in thanks.",
		"done": "The first guest line dries by the rest-stop lamp, and the second traveller is already reading it, smiling.",
		"material": "wickthread", "count": 2, "coins": 110,
	},
	"tansy_bench_for_bobbin": {
		"giver": "ring-tansy", "target": "ring-bobbin",
		"name": "A Bench for the First Cloth",
		"ask": "You rested a moment, so carry this: tell Bobbin, the loom apprentice on the silkterrace, that the rest-stop bench is free for showing the first finished cloth, crooked hem and all, where travellers have time to admire learning.",
		"remind": "Bobbin weaves on the silkterrace. A bench for the first cloth, whenever the cloth is ready to travel.",
		"target_line": "Tansy's bench for my cloth? The hem is where the learning shows, and a bench full of rested travellers will see it kindly. Tell Tansy the terrace light proves the stitching true.",
		"done": "The cloth drapes the bench in the evening light, crooked hem first, and every traveller who rests reads it like a story.",
		"material": "kite_silk", "count": 2, "coins": 110,
	},
	"bobbin_shade_cloth_for_pollen": {
		"giver": "ring-bobbin", "target": "ring-pollen",
		"name": "Shade Cloth for the Blossom Trays",
		"ask": "Since you listened: carry this offcut shade cloth to Pollen, the blossom tender in the orchard pocket, for the smallest blossoms on the brightest mornings \u2014 Spindle says offcuts should travel.",
		"remind": "Pollen tends the blossoms in the orchard pocket. Shade cloth for the trays, whenever you walk the ring.",
		"target_line": "Bobbin's shade cloth? The smallest blossoms deserve the gentlest hands, and now the gentlest shade. Tell Bobbin the orchard lamp glows thanks over every tray.",
		"done": "The cloth shades the trays in the warm light, and the smallest blossoms open at their own unhurried pace.",
		"material": "kite_silk", "count": 2, "coins": 115,
	},
	"pollen_petal_markers_for_lark": {
		"giver": "ring-pollen", "target": "ring-lark",
		"name": "Petal Markers for the Trail",
		"ask": "You heard me out, so close the ring kindly: carry these pressed petal markers north to Lark, the trail mender, for the soft spots on the path that need a gentle sign until the stones can be reset.",
		"remind": "Lark mends the trail in the north pocket. Petal markers for the soft spots, whenever your road comes around.",
		"target_line": "Pollen's petal markers? A well-kept trail is a promise, and a petal makes it a kind one. Tell Pollen the trail lantern burns warm until the last traveler is home.",
		"done": "The petals mark the soft spots in the lantern light, bright enough to step around, gentle enough to forgive.",
		"material": "lantern_amber", "count": 2, "coins": 115,
	},
}

static func voice_for(source_id: String) -> String:
	return str(VOICE_BY_SOURCE.get(source_id, ""))

static func ask_key(quest_id: String) -> String:
	return "ring_ask_" + quest_id

static func met_key(quest_id: String) -> String:
	return "ring_met_" + quest_id

static func done_key(quest_id: String) -> String:
	return "ring_done_" + quest_id

## The giver's current errand: their first unfinished one.
static func quest_of_giver(flags: Dictionary, voice_id: String) -> String:
	for quest_id in QUESTS:
		if QUESTS[quest_id].giver == voice_id \
				and state(flags, quest_id) != "complete":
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
	# After-gate: the errand opens only once the giver's oral
	# history has been recorded by an earlier conversation.
	if not QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	return "offer"

## One conversation with a ring resident. Mutates flags in place
## (testimonies / chests / bag / coins only) and returns
## {line, changed, testimony}: line is extra dialogue to append
## to the resident's own speech, changed tells the caller to
## save (and to roll back on save failure), testimony marks a
## fresh oral history.
static func converse(flags: Dictionary, source_id: String) -> Dictionary:
	var result := {"line": "", "changed": false, "testimony": false}
	var voice_id := voice_for(source_id)
	if voice_id == "" or not Lore.VOICES.has(voice_id):
		return result
	if not flags.has("chests") or not flags.has("testimonies"):
		return result
	var lines: Array = []
	var met_any := false
	# Carrying a word: talking to an accepted errand's target
	# resident marks it met, once, and earns their reply line.
	for quest_id in QUESTS:
		if QUESTS[quest_id].target != voice_id:
			continue
		if state(flags, quest_id) == "seeking":
			flags.chests.append(met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(QUESTS[quest_id].target_line))
	# First talk: record the oral history, exactly once. The
	# errand waits for a later conversation (after-gate).
	if not voice_id in flags.testimonies:
		flags.testimonies.append(voice_id)
		result.changed = true
		result.testimony = true
		lines.append("\n\n%s: %s (Oral history recorded in your journal.)" % [str(Lore.voice(voice_id)[0]), str(Lore.voice(voice_id)[1])])
		result.line = " ".join(lines)
		return result
	# Later talks: this resident's own follow-up errand, if any.
	# One thing per conversation: a talk that delivered a carried
	# word does not also press this resident's own errand on the
	# player; it waits for the next talk.
	if met_any:
		result.line = " ".join(lines)
		return result
	var quest_id := quest_of_giver(flags, voice_id)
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
