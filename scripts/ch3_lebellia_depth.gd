extends RefCounted
## Chapter III playable depth (wave 4): Lebellia's twelve ward
## residents (lebellia_ward_life WARDS) converse -> testimony wiring
## plus after-gated follow-up errands between the wards.
##
## The ward residents each had one line of speech and no wire to the
## talk system: six oral histories existed in Lore.VOICES but could
## not be recorded in play, and six residents had no voice at all
## (added this wave). converse() is the missing wire, mirroring
## ch4_ch5_depth: first talk records the testimony (existing
## flags.testimonies), only a later talk offers that resident's
## errand. Errand state lives only in flags.chests string keys
## (ch3_ask_/ch3_met_/ch3_done_): no new save fields, no schema
## change, old saves load untouched. Solo play only; the ward-life
## wrapper refuses shared sessions. Cozy errands between wards,
## Chorlings come and go as they please, the calendar quarrel stays
## a human argument, and nothing here settles an old mystery.
const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")

## Ward key (lebellia_ward_life WARDS row[0]) -> Lore.VOICES id.
const VOICE_BY_SOURCE := {
	"crown": "lebellia-ilex",
	"archive": "lebellia-sapphira",
	"guild": "lebellia-tern",
	"market": "lebellia-anise",
	"artisan": "lebellia-flint",
	"garden": "lebellia-roselle",
	"transit": "lebellia-swift",
	"lodge": "lebellia-myrtle",
	"embassy": "lebellia-yarrow",
	"exchange": "lebellia-cask",
	"watch": "lebellia-rime",
	"commons": "lebellia-bramblette",
}

## After-gated follow-ups: giver/target are VOICES ids, one errand
## per ward resident, each carrying a kindness to the next ward.
## Rewards are existing materials plus Chimes, granted exactly once.
const QUESTS := {
	"ilex_petition_margin": {
		"giver": "lebellia-ilex", "target": "lebellia-sapphira",
		"name": "A Margin for the Petition",
		"ask": "Since you listened: ask Sapphira at the Illuminators' Desk whether she will paint a small gold lamp in the margin of tonight's plainest petition, so the petitioner can find their own words again by reading light.",
		"remind": "Sapphira illuminates margins in the archive ward. A small gold lamp for tonight's plainest petition, if her brush can spare it.",
		"target_line": "Ilex sent you? Then the plainest petition gets the brightest margin. I never paint over a disagreement, only around it, and a neighbour's own words deserve a lamp beside them.",
		"done": "The petition went back to the table with a gold lamp in its margin, and the petitioner found their place at once. The dispatch lantern stayed lit until the last question was heard.",
		"material": "lantern_amber", "count": 2, "coins": 95,
	},
	"sapphira_apprentice_page": {
		"giver": "lebellia-sapphira", "target": "lebellia-tern",
		"name": "A Page for the Apprentices",
		"ask": "Since you heard me out: ask Tern whether the Apprentice Assembly would like a practice page with wide margins, for learning one small thing before supper without crowding the lesson.",
		"remind": "Tern keeps the apprentice bench in the guild ward. A wide-margin practice page, if the assembly would use it.",
		"target_line": "Sapphira's practice page? Gladly. A guild begins with a neighbour willing to teach, and a wide margin is where the next neighbour writes what they learned.",
		"done": "The practice page hangs by the assembly bench, margins already filling with knots, stitches and one careful bell-tone. The assembly lamp burned warm for the last apprentice home.",
		"material": "wickthread", "count": 2, "coins": 95,
	},
	"tern_seed_lesson": {
		"giver": "lebellia-tern", "target": "lebellia-anise",
		"name": "Seeds for the Lesson Bench",
		"ask": "You sat a moment, so carry this: ask Anise for a pinch of easy seeds for the lesson bench, so apprentices can learn patience from something that grows at its own pace.",
		"remind": "Anise keeps the Spice and Seed Stall in the market ward. Easy seeds for the apprentice bench, sorted by what they need to grow.",
		"target_line": "Tern's apprentices? Take the round seeds from the top of the basket; they forgive beginners. Three kingdoms in one basket, and every one of them patient.",
		"done": "The seeds are potted along the lesson bench, each labelled with the weather it seems to like. Chorlings nap in the warm soil, and the stall lamp glows over the trays at dusk.",
		"material": "stew", "count": 1, "coins": 100,
	},
	"anise_lantern_pane": {
		"giver": "lebellia-anise", "target": "lebellia-flint",
		"name": "A Pane for the Stall Lamp",
		"ask": "Since you listened kindly: ask Flint at the Brass and Glass Bench whether a cracked pane can be mended into a window for my stall lamp, so late gardeners can read the seed labels in a steadier light.",
		"remind": "Flint mends glass in the artisan ward. A cracked pane for the stall lamp, made slowly with a steady flame.",
		"target_line": "Anise's stall lamp? A cracked pane mends into the warmest window. Tell her the flame will be steady and the light kinder for it.",
		"done": "The stall lamp burns behind mended glass now, steady over the seed trays. Late gardeners read their labels easily, and the market ward glows a little warmer.",
		"material": "lantern_amber", "count": 2, "coins": 100,
	},
	"flint_conservatory_glass": {
		"giver": "lebellia-flint", "target": "lebellia-roselle",
		"name": "Glass for the Conservatory",
		"ask": "You heard the bench story, so carry this: ask Roselle whether the Orchid Conservatory needs a mended pane before the cold evenings, and which corner the orchids would choose for it.",
		"remind": "Roselle keeps the Orchid Conservatory in the garden ward. Ask which corner wants the mended pane.",
		"target_line": "Flint offers glass? The fern corner, please, where the Chorlings sleep in the warm shade. A garden for every branch, and every corner kept gentle.",
		"done": "The mended pane sits over the fern corner, and the conservatory glass glows soft gold after the ward bells. The orchids, and the Chorlings, rest in warm light.",
		"material": "mist", "count": 3, "coins": 105,
	},
	"roselle_post_orchid": {
		"giver": "lebellia-roselle", "target": "lebellia-swift",
		"name": "An Orchid for the Post Yard",
		"ask": "Since you rested among the ferns a moment: ask Swift at the Wayfarer Post whether a small orchid may sit by the counter, for letter-writers who need a breath before they seal the hard ones.",
		"remind": "Swift weighs parcels at the Wayfarer Post in the transit ward. A counter orchid for the hard letters, if there is room.",
		"target_line": "Roselle's orchid by my counter? Gladly. Letters travel farther than their writers sometimes can, and the writers deserve a garden while they write.",
		"done": "The orchid sits by the post counter, and more than one hard letter was sealed beside it. Swift keeps the counter lantern lit until the last name is home.",
		"material": "feather", "count": 3, "coins": 105,
	},
	"swift_tea_for_couriers": {
		"giver": "lebellia-swift", "target": "lebellia-myrtle",
		"name": "Tea for the Late Couriers",
		"ask": "You carry words kindly, so carry this: tell Myrtle at the Guest Tea Terrace that two couriers will come in after the last bell, too tired for questions, and ask whether the extra cup can be two tonight.",
		"remind": "Myrtle keeps the Guest Tea Terrace in the lodge ward. Two extra cups tonight, for couriers after the last bell.",
		"target_line": "Swift's couriers? Then the kettle stays just shy of singing and two cups wait beside the usual one. There is always another cup for someone on the road.",
		"done": "The couriers found warm tea and a terrace lantern still lit, and asked no questions at all. Every guest had a warm place to land.",
		"material": "stew", "count": 1, "coins": 110,
	},
	"myrtle_greeting_cup": {
		"giver": "lebellia-myrtle", "target": "lebellia-yarrow",
		"name": "A Cup for the Greeting",
		"ask": "Since you listened over tea: ask Yarrow at the Charter Pavilion which greeting asks for a shared cup, so the terrace can be ready before the envoys arrive after dark.",
		"remind": "Yarrow learns greetings at the Charter Pavilion in the embassy ward. Ask which greeting is a shared cup.",
		"target_line": "Myrtle asks about the cup greeting? The one where words run short, and gladly. Every kingdom has its own greeting, and that one is my favourite to teach.",
		"done": "The terrace keeps a greeting cup ready by the door now, and the pavilion lanterns answered the terrace light all evening, expected or not.",
		"material": "wickthread", "count": 2, "coins": 110,
	},
	"yarrow_freight_greeting": {
		"giver": "lebellia-yarrow", "target": "lebellia-cask",
		"name": "Greetings for the Freight Yard",
		"ask": "You heard me out, so carry this: ask Cask at the Freight Ledger how the caravan drivers prefer to be greeted at the gate, so the pavilion can learn it properly before the next arrival.",
		"remind": "Cask counts crates in the exchange ward. Ask how the drivers like to be greeted at the gate.",
		"target_line": "Yarrow wants the drivers' greeting? A tap on the crate and your name said plainly. Count the crates twice, and greet the hands that carried them once, warmly.",
		"done": "The pavilion learned the crate-tap greeting, and the next caravan was met by name at the gate. The ledger-room lamp burned warm until the last cart was home.",
		"material": "kite_silk", "count": 2, "coins": 115,
	},
	"cask_chart_weight": {
		"giver": "lebellia-cask", "target": "lebellia-rime",
		"name": "A Weight for the Charts",
		"ask": "Since you listened: ask Rime at the Frontier Chart Desk whether a spare freight weight would serve as a chart weight, so the honest empty spots stay flat while the next scout reads them.",
		"remind": "Rime keeps the Frontier Chart Desk in the watch ward. A spare freight weight for the charts, if it would serve.",
		"target_line": "Cask offers a chart weight? Gladly, and the Chorlings will move it when they please, as is their right. An empty spot is a question, and it deserves to lie flat and be read.",
		"done": "The freight weight holds the charts steady, empty spots edged in pale blue pencil. Rime re-checked the scale by lantern light, so every road home is drawn true.",
		"material": "mist", "count": 3, "coins": 115,
	},
	"rime_story_chart": {
		"giver": "lebellia-rime", "target": "lebellia-bramblette",
		"name": "A Chart for the Story Circle",
		"ask": "You did not ask the blank to confess, so carry this: ask Bramblette whether the Public Story Circle would like a chart with the empty spots left empty, for tales from roads nobody has walked yet.",
		"remind": "Bramblette hosts the story circle in the commons ward. A chart with honest blanks, for unwalked-road tales.",
		"target_line": "Rime's chart for the circle? Perfect. Tell a tale from home and the city becomes a little larger, and a tale from an empty spot makes it larger still.",
		"done": "The chart hangs by the story circle, blanks and all, and no story told under it was corrected, only thanked. The circle lanterns stayed lit until the last teller was done.",
		"material": "feather", "count": 3, "coins": 120,
	},
	"bramblette_petition_tale": {
		"giver": "lebellia-bramblette", "target": "lebellia-ilex",
		"name": "A Tale for the Dispatch Table",
		"ask": "Since you stayed to the end of a tale: tell Ilex at Council Dispatch that the story circle heard a petitioner's tale tonight, and ask whether a place can be kept on the table for the written one tomorrow.",
		"remind": "Ilex gives petitions a place on the council table in the crown ward. A place kept for tomorrow's written petition, if the table allows.",
		"target_line": "Bramblette's circle heard them first? Then the table keeps their place, seed packet or fair copy. A petition is a neighbour asking to be heard, and this one already has been.",
		"done": "A place was kept on the council table, and the written petition arrived to find it waiting. The dispatch lantern stayed lit, and the city was a little larger for it.",
		"material": "lantern_amber", "count": 2, "coins": 120,
	},
}

static func voice_for(source_id: String) -> String:
	return str(VOICE_BY_SOURCE.get(source_id, ""))

static func ask_key(quest_id: String) -> String:
	return "ch3_ask_" + quest_id

static func met_key(quest_id: String) -> String:
	return "ch3_met_" + quest_id

static func done_key(quest_id: String) -> String:
	return "ch3_done_" + quest_id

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
	# After-gate: the errand opens only once the giver's oral history
	# has been recorded by an earlier conversation.
	if not QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	return "offer"

## One conversation with a module neighbour. Mutates flags in place
## (testimonies / chests / bag / coins only) and returns
## {line, changed, testimony}: line is extra dialogue to append to the
## neighbour's own speech, changed tells the caller to save (and to
## roll back on save failure), testimony marks a fresh oral history.
static func converse(flags: Dictionary, source_id: String) -> Dictionary:
	var result := {"line": "", "changed": false, "testimony": false}
	var voice_id := voice_for(source_id)
	if voice_id == "" or not Lore.VOICES.has(voice_id):
		return result
	if not flags.has("chests") or not flags.has("testimonies"):
		return result
	var lines: Array = []
	var met_any := false
	# Carrying a word: talking to an accepted errand's target neighbour
	# marks it met, once, and earns their reply line.
	for quest_id in QUESTS:
		if QUESTS[quest_id].target != voice_id:
			continue
		if state(flags, quest_id) == "seeking":
			flags.chests.append(met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(QUESTS[quest_id].target_line))
	# First talk: record the oral history, exactly once. The errand
	# waits for a later conversation (after-gate).
	if not voice_id in flags.testimonies:
		flags.testimonies.append(voice_id)
		result.changed = true
		result.testimony = true
		lines.append("\n\n%s: %s (Oral history recorded in your journal.)" % [str(Lore.voice(voice_id)[0]), str(Lore.voice(voice_id)[1])])
		result.line = " ".join(lines)
		return result
	# Later talks: this neighbour's own follow-up errand, if any.
	# One thing per conversation: a talk that delivered a carried
	# word does not also press this resident's own errand on the
	# player; it waits for the next talk.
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
