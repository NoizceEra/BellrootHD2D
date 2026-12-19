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
##
## Wave 9 (Ch III second asks): every ward resident now gives a
## second errand too, chain-gated ("after") on completing their own
## first errand and carrying the kindness two wards onward, so the
## ring gains new pairings instead of repeating the first circuit.
## Kindness completed becomes kindness passed on, still
## flags.chests keys only; no new voices, so lore.gd is untouched.
##
## Wave 13 (Ch III third asks): every ward resident now gives a
## third errand too, chain-gated ("after") on completing their own
## second errand and carrying the kindness three wards onward, so
## the ring gains new pairings instead of repeating earlier circuits.
## Still flags.chests keys only; lore.gd untouched.
##
## Wave 18 (Ch III fourth asks): every ward resident gives a fourth
## errand, chain-gated ("after") on completing their own third and
## carrying the kindness four wards onward — a pairing none of the
## earlier circuits used. Same flags.chests keys (ch3_ask_/met_/
## done_ + quest id); no new voices, lore.gd untouched.
##
## Wave 22 (Ch III fifth asks): every ward resident gives a fifth
## errand, chain-gated ("after") on completing their own fourth and
## carrying the kindness five wards onward — a pairing none of the
## earlier circuits used. Same flags.chests keys; no new voices,
## lore.gd untouched.
##
## Wave 23 (Ch III sixth asks): every ward resident gives a sixth
## errand, chain-gated ("after") on completing their own fifth and
## carrying the kindness six wards onward, across the ring to the
## opposite ward — a pairing none of the earlier circuits used.
## Same flags.chests keys; no new voices, lore.gd untouched.
##
## Story wave 2026-12-19 (Ch III seventh asks): every ward resident
## gives a seventh errand, chain-gated ("after") on completing
## their own sixth and carrying the kindness seven wards onward —
## a pairing none of the earlier circuits used (rounds one to six
## carried one to six wards onward). Same flags.chests keys; no
## new voices, lore.gd untouched.
##
## Story wave 2026-12-19 09:30 (Ch III eighth asks): eighth
## errand each, chain-gated on their own seventh, kindness eight
## wards onward — still an unused pairing offset. Same keys.
##
## Wave 27 (Ch III ninth asks): every ward resident gives a ninth
## errand, chain-gated ("after") on completing their own eighth
## and carrying the kindness nine wards onward — a pairing none
## of the earlier circuits used. Same flags.chests keys; no new
## voices, lore.gd untouched.
##
## Wave 28 (Ch III tenth asks): tenth errand each, chain-gated
## on their own ninth, kindness ten wards onward — still an
## unused pairing offset (only the eleventh, one ward back
## around the ring, remains after this). Same keys.
##
## Story wave 2026-12-19 10:30 (Ch III eleventh asks): eleventh
## errand each, chain-gated on their own tenth, kindness eleven
## wards onward — one ward back around the ring, the final
## offset: every resident has now carried a kindness to every
## other ward exactly once. Same flags.chests keys; no new
## voices, lore.gd untouched.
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

## After-gated follow-ups: giver/target are VOICES ids, eleven
## errands per ward resident (first ring to the next ward, second
## asks two wards onward, third three, fourth four, fifth five,
## sixth six across the ring, seventh seven, eighth eight, ninth
## nine, tenth ten, eleventh eleven — one ward back, closing the
## ring), each
## carrying a kindness between wards.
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
	# Second asks (wave 9): chain-gated on the giver's own first
	# errand, each carrying a kindness two wards onward.
	"ilex_titles_read_aloud": {
		"giver": "lebellia-ilex", "target": "lebellia-tern",
		"after": "ilex_petition_margin",
		"name": "Petition Titles Read Aloud",
		"ask": "Sapphira's gold lamp helped a petitioner find their words, so here is a second kindness: ask Tern whether the Apprentice Assembly would read petition titles aloud one evening a week, for neighbours who hear better than they read.",
		"remind": "Tern keeps the apprentice bench in the guild ward. Petition titles read aloud one evening a week, if the assembly is willing.",
		"target_line": "Ilex asks for reading aloud? Gladly. One small thing before supper, and hearing your own question spoken kindly is no small thing at all.",
		"done": "The assembly read the week's petition titles aloud by the bench, and two neighbours stayed to ask their questions in person. The dispatch lantern burned warm for both.",
		"material": "wickthread", "count": 2, "coins": 125,
	},
	"sapphira_seed_packet_labels": {
		"giver": "lebellia-sapphira", "target": "lebellia-anise",
		"after": "sapphira_apprentice_page",
		"name": "Labels for the Seed Packets",
		"ask": "The apprentices filled their wide margins beautifully, so carry this onward: ask Anise whether the seed packets would like wide-margin labels too, with room to note the weather each seed seems to prefer.",
		"remind": "Anise keeps the Spice and Seed Stall in the market ward. Wide-margin labels for the seed packets, if her baskets would use them.",
		"target_line": "Sapphira offers labels with room for weather notes? Perfect. Sort seeds by what they need to grow, and leave a margin for what they teach you.",
		"done": "Every seed packet at the stall now carries a wide-margin label, already filling with weather notes in three hands. The stall lamp glows warm over the trays at dusk.",
		"material": "feather", "count": 3, "coins": 125,
	},
	"tern_bench_pane": {
		"giver": "lebellia-tern", "target": "lebellia-flint",
		"after": "tern_seed_lesson",
		"name": "A Pane for the Lesson Bench",
		"ask": "Anise's easy seeds have sprouted along the bench, so one more ask: ask Flint whether a mended pane could warm the lesson-bench window, so seedlings and apprentices share a steadier light.",
		"remind": "Flint mends glass in the artisan ward. A mended pane for the lesson-bench window, made slowly with a steady flame.",
		"target_line": "Tern's bench window? A mended pane makes the warmest light for learning. Tell the apprentices the flame will be steady and the seedlings patient.",
		"done": "The mended pane sits over the lesson bench, and seedlings and apprentices lean toward the same warm light. Chorlings nap in the soil trays, free to wander off whenever they please.",
		"material": "lantern_amber", "count": 2, "coins": 130,
	},
	"anise_fern_corner_seedlings": {
		"giver": "lebellia-anise", "target": "lebellia-roselle",
		"after": "anise_lantern_pane",
		"name": "Seedlings for the Fern Corner",
		"ask": "My stall lamp burns steady now, so pass the kindness on: ask Roselle whether the conservatory fern corner has room for a tray of herb seedlings, for visitors who need a green breath before hard news.",
		"remind": "Roselle keeps the Orchid Conservatory in the garden ward. A tray of herb seedlings for the fern corner, if there is room among the orchids.",
		"target_line": "Anise's seedlings by the ferns? Gladly. A garden for every branch, and a green corner for every visitor who arrives carrying something heavy.",
		"done": "The herb tray rests in the fern corner, and more than one visitor breathed easier beside it. The conservatory glass glows soft warm gold long after the ward bells.",
		"material": "mist", "count": 3, "coins": 130,
	},
	"flint_counter_bell": {
		"giver": "lebellia-flint", "target": "lebellia-swift",
		"after": "flint_conservatory_glass",
		"name": "A Bell for the Post Counter",
		"ask": "The conservatory pane is set and glowing, so carry this: ask Swift whether a small counter bell would help letter-writers summon a hand without calling across the post yard.",
		"remind": "Swift weighs parcels at the Wayfarer Post in the transit ward. A small counter bell for the letter-writers, if it would help.",
		"target_line": "Flint offers a counter bell? One soft ring beside Roselle's orchid, and nobody has to shout their hard letter across the yard. Tell him yes, and thank you.",
		"done": "The little bell sits by the orchid on the post counter, rung gently and answered kindly. Swift keeps the counter lantern lit until the last name is home.",
		"material": "kite_silk", "count": 2, "coins": 135,
	},
	"roselle_terrace_fern": {
		"giver": "lebellia-roselle", "target": "lebellia-myrtle",
		"after": "roselle_post_orchid",
		"name": "A Fern for the Tea Terrace",
		"ask": "The orchid settled happily at the post counter, so one more green kindness: ask Myrtle whether the tea terrace has a quiet corner that wants a fern, for guests who need shade before conversation.",
		"remind": "Myrtle keeps the Guest Tea Terrace in the lodge ward. A fern for the quiet corner, if the terrace would welcome it.",
		"target_line": "Roselle's fern for my quiet corner? Then the extra cup waits beside it, and nobody has to explain why they need the shade. There is always another cup.",
		"done": "The fern shades the terrace's quiet table, and the extra cup beside it is rarely empty for long. The terrace lanterns stay warm until every guest has landed.",
		"material": "stew", "count": 1, "coins": 135,
	},
	"swift_pavilion_parcel_shelf": {
		"giver": "lebellia-swift", "target": "lebellia-yarrow",
		"after": "swift_tea_for_couriers",
		"name": "A Shelf on the Pavilion Steps",
		"ask": "Myrtle's tea rested the late couriers, so carry this onward: ask Yarrow whether the Charter Pavilion steps could hold a small parcel shelf, for envoys who arrive after dark with their hands full.",
		"remind": "Yarrow learns greetings at the Charter Pavilion in the embassy ward. A parcel shelf on the steps, for envoys arriving after dark.",
		"target_line": "Swift suggests a parcel shelf? Every kingdom has its own greeting, and 'set your burden down, you are expected' may be the kindest of them all.",
		"done": "The parcel shelf stands on the pavilion steps beside the greeting cup, and no envoy juggles luggage in the dark. The pavilion lanterns answered the terrace light all evening.",
		"material": "wickthread", "count": 2, "coins": 140,
	},
	"myrtle_freight_tea": {
		"giver": "lebellia-myrtle", "target": "lebellia-cask",
		"after": "myrtle_greeting_cup",
		"name": "Tea for the Freight Yard",
		"ask": "The greeting cup is ready by the terrace door, so here is the next kindness: ask Cask whether the caravan drivers would take a flask of tea at the gate, after the crate-tap greeting and before the counting.",
		"remind": "Cask counts crates in the exchange ward. A flask of tea for the drivers at the gate, if the yard would welcome it.",
		"target_line": "Myrtle sends tea for the drivers? A tap on the crate, your name said plainly, then a warm cup before the counting. Count the crates twice, greet the hands once, warmly.",
		"done": "The tea flask waits at the freight gate now, and the counting goes slower and kinder for it. The ledger-room lamp burned warm until the last cart was home.",
		"material": "stew", "count": 1, "coins": 140,
	},
	"yarrow_scout_greeting": {
		"giver": "lebellia-yarrow", "target": "lebellia-rime",
		"after": "yarrow_freight_greeting",
		"name": "A Greeting for Returning Scouts",
		"ask": "The drivers are greeted by name at the gate now, so teach us one more: ask Rime what greeting the scouts use when they come back from the chart's empty spots, so the pavilion can learn it properly.",
		"remind": "Rime keeps the Frontier Chart Desk in the watch ward. Ask how returning scouts are greeted, empty spots and all.",
		"target_line": "Yarrow wants the scouts' greeting? We say 'the road kept you' and mean it, whether the blank filled in or stayed an honest question. Teach that one gently.",
		"done": "The pavilion learned to say 'the road kept you', and the next scout home was met with it at the steps. The chart-desk lamp glowed warm over every road drawn true.",
		"material": "feather", "count": 3, "coins": 145,
	},
	"cask_story_circle_crates": {
		"giver": "lebellia-cask", "target": "lebellia-bramblette",
		"after": "cask_chart_weight",
		"name": "Crates for the Story Circle",
		"ask": "The chart weight serves Rime well, so my yard can spare more: ask Bramblette whether the Public Story Circle would like low crates as seats for late tellers, set under the chart with the honest blanks.",
		"remind": "Bramblette hosts the story circle in the commons ward. Low crates for late tellers' seats, if the circle would use them.",
		"target_line": "Cask offers seats for late tellers? Perfect. Tell a tale from home and the city becomes a little larger, and nobody should have to stand to hear it grow.",
		"done": "The crates ring the story circle, and late tellers settle in without breaking the tale. No story was corrected, only thanked, and the circle lanterns stayed lit to the end.",
		"material": "kite_silk", "count": 2, "coins": 145,
	},
	"rime_dispatch_blanks": {
		"giver": "lebellia-rime", "target": "lebellia-ilex",
		"after": "rime_story_chart",
		"name": "Honest Blanks at Dispatch",
		"ask": "The story circle keeps its blanks honestly, so carry this: ask Ilex whether the dispatch table would like a small chart with the empty spots left empty, beside petitions from roads nobody has walked yet.",
		"remind": "Ilex gives petitions a place on the council table in the crown ward. A small chart with honest blanks, beside the petitions, if the table allows.",
		"target_line": "Rime's chart beside the petitions? Gladly. A petition is a neighbour asking to be heard, and an empty spot is a question asking the same. Both get a place.",
		"done": "The small chart rests beside the petitions, blanks and all, and no question on the table was hurried. The dispatch lantern stayed lit for whoever was still deciding.",
		"material": "mist", "count": 3, "coins": 150,
	},
	"bramblette_margin_lamp": {
		"giver": "lebellia-bramblette", "target": "lebellia-sapphira",
		"after": "bramblette_petition_tale",
		"name": "A Lamp in the Tale's Margin",
		"ask": "The petition found its place on the table, so close the ring kindly: ask Sapphira whether she will paint a small gold lamp beside tonight's tale title in the story circle's book, so late tellers can find where the story left off.",
		"remind": "Sapphira illuminates margins in the archive ward. A small gold lamp beside tonight's tale title, if her brush can spare it.",
		"target_line": "Bramblette asks for a margin lamp? I never paint over a disagreement, only around it, and a tale deserves the same courtesy. The lamp goes beside the title, bright and small.",
		"done": "The gold lamp glows in the tale book's margin, and the next teller found the thread at once. The story circle lanterns stayed warm until the last listener wandered home.",
		"material": "lantern_amber", "count": 2, "coins": 150,
	},
	# Third asks (wave 13): chain-gated on the giver's own second
	# errand, each carrying a kindness three wards onward.
	"ilex_seed_stall_petitions": {
		"giver": "lebellia-ilex", "target": "lebellia-anise",
		"after": "ilex_titles_read_aloud",
		"name": "Petitions at the Seed Stall",
		"ask": "The assembly reads petition titles aloud now, and neighbours come, so carry the kindness three wards on: ask Anise whether the seed stall would keep a small petition box beside the baskets, for gardeners who think of their question among the seeds.",
		"remind": "Anise keeps the Spice and Seed Stall in the market ward. A small petition box beside the baskets, if the stall has room for gardeners' questions.",
		"target_line": "Ilex asks for a petition box at my stall? Gladly. Sort seeds by what they need to grow, and sort questions by who can answer them kindly. The box goes by the round seeds.",
		"done": "The petition box sits beside the seed baskets, already holding two gardeners' questions in careful hands. The stall lamp glows warm over it until the market ward sleeps.",
		"material": "wickthread", "count": 2, "coins": 155,
	},
	"sapphira_bench_window_lamp": {
		"giver": "lebellia-sapphira", "target": "lebellia-flint",
		"after": "sapphira_seed_packet_labels",
		"name": "A Lamp for the Glass Bench",
		"ask": "Anise's seed labels fill with weather notes in three hands, so one more margin to brighten: ask Flint whether the Brass and Glass Bench would like a small painted lamp sign, so late menders can find the bench after the ward bells.",
		"remind": "Flint mends glass in the artisan ward. A small painted lamp sign for the bench, if he would welcome it above the steady flame.",
		"target_line": "Sapphira paints me a lamp sign? Gladly. A mended pane makes the warmest window, and a painted lamp beside it will guide late hands home to the bench.",
		"done": "The little painted lamp hangs above the glass bench, gold against the dusk, and two late menders found their way by it the first evening. The bench flame burned steady and warm.",
		"material": "feather", "count": 3, "coins": 155,
	},
	"tern_conservatory_lesson": {
		"giver": "lebellia-tern", "target": "lebellia-roselle",
		"after": "tern_bench_pane",
		"name": "A Lesson Among the Orchids",
		"ask": "Seedlings and apprentices share the bench light now, so pass the lesson onward: ask Roselle whether the Orchid Conservatory would host one apprentice lesson among the ferns, learning patience from things that grow at their own pace.",
		"remind": "Roselle keeps the Orchid Conservatory in the garden ward. One apprentice lesson among the ferns, if the orchids would welcome the company.",
		"target_line": "Tern's apprentices among my orchids? Gladly. A garden for every branch, and a fern corner for every learner. The Chorlings may supervise, or nap; both are honoured here.",
		"done": "The lesson was held among the ferns, margins filling with leaf shapes and one careful bell-tone. The conservatory glass glowed soft warm gold long after the ward bells.",
		"material": "lantern_amber", "count": 2, "coins": 160,
	},
	"anise_parcel_seed_twist": {
		"giver": "lebellia-anise", "target": "lebellia-swift",
		"after": "anise_fern_corner_seedlings",
		"name": "A Twist of Seeds for Parcels",
		"ask": "The herb tray rests in Roselle's fern corner and visitors breathe easier, so carry this to the post: ask Swift whether a twist of easy seeds may ride in parcels bound for new gardens, a small green welcome in every box.",
		"remind": "Swift weighs parcels at the Wayfarer Post in the transit ward. A twist of easy seeds in parcels for new gardens, if the post would allow it.",
		"target_line": "Anise sends seeds with the parcels? Gladly. Letters travel farther than their writers sometimes can, and now a garden travels with them. The counter orchid approves, I am sure.",
		"done": "Parcels for new gardens now carry a twist of round, forgiving seeds beside the counter orchid. Swift keeps the counter lantern lit until the last name is home.",
		"material": "mist", "count": 3, "coins": 160,
	},
	"flint_terrace_glass": {
		"giver": "lebellia-flint", "target": "lebellia-myrtle",
		"after": "flint_counter_bell",
		"name": "Glass for the Tea Terrace",
		"ask": "The post counter bell rings soft and is answered kindly, so one more mending: ask Myrtle whether the Guest Tea Terrace wants a mended pane for its windward side, so the extra cup stays warm on breezy evenings.",
		"remind": "Myrtle keeps the Guest Tea Terrace in the lodge ward. A mended pane for the windward side, made slowly with a steady flame, if she would like it.",
		"target_line": "Flint offers terrace glass? Then the kettle stays just shy of singing and the extra cup keeps its warmth. There is always another cup, and now less wind to cool it.",
		"done": "The mended pane shelters the terrace's quiet table and Roselle's fern alike, and the tea stays warm through the evening breeze. The terrace lanterns glow until every guest has landed.",
		"material": "kite_silk", "count": 2, "coins": 165,
	},
	"roselle_pavilion_orchid": {
		"giver": "lebellia-roselle", "target": "lebellia-yarrow",
		"after": "roselle_terrace_fern",
		"name": "An Orchid for the Pavilion Steps",
		"ask": "The fern shades Myrtle's quiet table kindly, so one more green greeting: ask Yarrow whether a small orchid may sit on the Charter Pavilion steps beside the parcel shelf, for envoys who arrive carrying hard news.",
		"remind": "Yarrow learns greetings at the Charter Pavilion in the embassy ward. A small orchid for the steps, beside the parcel shelf, if there is room.",
		"target_line": "Roselle's orchid on our steps? Every kingdom has its own greeting, and a flower that asks nothing may be the gentlest. Set it where tired envoys can breathe first.",
		"done": "The orchid sits on the pavilion steps beside the greeting cup, and more than one envoy paused there before speaking. The pavilion lanterns answered the terrace light all evening.",
		"material": "stew", "count": 1, "coins": 165,
	},
	"swift_freight_waybills": {
		"giver": "lebellia-swift", "target": "lebellia-cask",
		"after": "swift_pavilion_parcel_shelf",
		"name": "Waybills for the Freight Yard",
		"ask": "Envoys set their burdens down on the pavilion shelf now, so carry this to the yard: ask Cask whether the freight waybills would like a wide margin for the drivers' own notes, in their own words, beside the counting.",
		"remind": "Cask counts crates in the exchange ward. A wide margin on the waybills for the drivers' own notes, if the ledger would welcome it.",
		"target_line": "Swift suggests margins for the drivers? A tap on the crate, your name said plainly, and now your words kept too. Count the crates twice, and keep the hands' notes once, warmly.",
		"done": "The waybills carry drivers' notes now, road weather and kind warnings in three hands. The ledger-room lamp burned warm until the last cart was home.",
		"material": "wickthread", "count": 2, "coins": 170,
	},
	"myrtle_scout_tea": {
		"giver": "lebellia-myrtle", "target": "lebellia-rime",
		"after": "myrtle_freight_tea",
		"name": "Tea for the Returning Scouts",
		"ask": "The tea flask waits at the freight gate and the counting goes kinder, so here is the next cup: ask Rime whether returning scouts would take tea at the chart desk before reporting, while the road is still on their boots.",
		"remind": "Rime keeps the Frontier Chart Desk in the watch ward. Tea for returning scouts before they report, if the desk would welcome a kettle corner.",
		"target_line": "Myrtle sends tea for my scouts? We say 'the road kept you' and mean it; a warm cup says it twice. The charts can wait until hands stop shaking from the cold.",
		"done": "A kettle corner waits at the chart desk now, and scouts report warmer, blanks and all. Rime re-checked the scale by lantern light, so every road home is drawn true.",
		"material": "stew", "count": 1, "coins": 170,
	},
	"yarrow_story_greetings": {
		"giver": "lebellia-yarrow", "target": "lebellia-bramblette",
		"after": "yarrow_scout_greeting",
		"name": "Greetings for the Story Circle",
		"ask": "The pavilion says 'the road kept you' now, and scouts are met with it kindly, so teach one more circle: ask Bramblette whether the Public Story Circle would like to open each tale with the teller's home greeting, learned properly.",
		"remind": "Bramblette hosts the story circle in the commons ward. Each tale opened with the teller's home greeting, if the circle would welcome the custom.",
		"target_line": "Yarrow offers greetings for the circle? Perfect. Tell a tale from home and the city becomes a little larger; begin in home's own words and it grows kinder still.",
		"done": "The circle opens with home greetings now, crate-taps and cup-greetings and 'the road kept you' among them. No story was corrected, only thanked, and the lanterns stayed lit to the end.",
		"material": "feather", "count": 3, "coins": 175,
	},
	"cask_dispatch_crate": {
		"giver": "lebellia-cask", "target": "lebellia-ilex",
		"after": "cask_story_circle_crates",
		"name": "A Crate Beside the Dispatch Table",
		"ask": "Late tellers settle on the story-circle crates now, so my yard can spare one more: ask Ilex whether a low crate beside the dispatch table would serve petitioners who wait standing, under Rime's honest chart.",
		"remind": "Ilex gives petitions a place on the council table in the crown ward. A low crate for waiting petitioners, if the table's corner allows it.",
		"target_line": "Cask sends a seat for the waiting? Gladly. A petition is a neighbour asking to be heard, and nobody should have to stand the whole while they ask. The crate goes by the chart.",
		"done": "The crate waits beside the dispatch table, and waiting petitioners rest while their questions keep their place. The dispatch lantern stayed lit for whoever was still deciding.",
		"material": "kite_silk", "count": 2, "coins": 175,
	},
	"rime_margin_chart": {
		"giver": "lebellia-rime", "target": "lebellia-sapphira",
		"after": "rime_dispatch_blanks",
		"name": "A Chart in the Margin",
		"ask": "The dispatch chart keeps its blanks honestly beside the petitions, so carry this to the illuminators: ask Sapphira whether she will paint a tiny chart, empty spots and all, in the margin of the scouts' return book.",
		"remind": "Sapphira illuminates margins in the archive ward. A tiny chart with honest blanks in the scouts' return book, if her brush can spare it.",
		"target_line": "Rime asks for a margin chart? I never paint over a disagreement, only around it, and an empty spot is a question that deserves its lamp. The blanks stay blank, edged in gold.",
		"done": "The tiny chart glows in the return book's margin, blanks and all, and no scout's honest question was hurried. The archive lamp burned warm for the next road drawn true.",
		"material": "mist", "count": 3, "coins": 180,
	},
	"bramblette_bench_tale": {
		"giver": "lebellia-bramblette", "target": "lebellia-tern",
		"after": "bramblette_margin_lamp",
		"name": "A Tale for the Lesson Bench",
		"ask": "The gold lamp glows in the tale book's margin and tellers find the thread, so close the ring kindly: ask Tern whether the Apprentice Assembly would like one short tale read at the bench each week, between the seedlings and the supper bell.",
		"remind": "Tern keeps the apprentice bench in the guild ward. One short tale a week at the bench, if the assembly would welcome a story with its lesson.",
		"target_line": "Bramblette offers tales for the bench? Gladly. One small thing before supper, and a tale told kindly is no small thing. The seedlings can listen too; they are patient students.",
		"done": "A short tale is read at the lesson bench each week now, under the mended pane's warm light. Chorlings nap in the soil trays, free to wander off whenever they please.",
		"material": "lantern_amber", "count": 2, "coins": 180,
	},
	"ilex_reading_pane": {
		"giver": "lebellia-ilex", "target": "lebellia-flint",
		"after": "ilex_seed_stall_petitions",
		"name": "A Reading Pane for the Dispatch Table",
		"ask": "Petitions rest easy at the seed stall now, so carry the next kindness onward: ask Flint in the artisan ward whether an offcut pane would serve over the dispatch table, so evening petitions can be read under glass and lamplight together.",
		"remind": "Flint works glass in the artisan ward. An offcut reading pane for the dispatch table, if the bench can spare one.",
		"target_line": "Ilex wants glass over the petitions? Gladly. A neighbour's own words read best where the light cannot hurry them, and an offcut pane was only waiting for a table that listens.",
		"done": "The pane rests over the dispatch table, and the evening petitions read clear and unhurried in the warm lantern light.",
		"material": "lantern_amber", "count": 2, "coins": 185,
	},
	"sapphira_plant_labels": {
		"giver": "lebellia-sapphira", "target": "lebellia-roselle",
		"after": "sapphira_bench_window_lamp",
		"name": "Illuminated Labels for the Conservatory",
		"ask": "Flint's bench has its lamp, so pass the light along: ask Roselle in the garden ward whether she would like small illuminated labels for the conservatory rows, each plant named kindly enough to be greeted by name.",
		"remind": "Roselle tends the conservatory in the garden ward. Illuminated labels for the rows, if she would like them greeted by name.",
		"target_line": "Sapphira's labels for my rows? Gladly. A plant greeted by name grows like it was expected, and the orchids have been introducing themselves to nobody for years.",
		"done": "The labels glow soft gold along the conservatory rows, and visitors greet the orchids by name in the warm evening light.",
		"material": "wickthread", "count": 2, "coins": 190,
	},
	"tern_knot_lesson_post": {
		"giver": "lebellia-tern", "target": "lebellia-swift",
		"after": "tern_conservatory_lesson",
		"name": "A Knot Lesson for the Post Yard",
		"ask": "The apprentices learned patience among the orchids, so carry the lesson onward: ask Swift in the transit ward whether the post yard would host one knot-tying lesson, so parcels and apprentices both learn to hold fast and let go kind.",
		"remind": "Swift keeps the post yard in the transit ward. One knot lesson for parcels and apprentices, if the yard has a quiet hour.",
		"target_line": "Tern's apprentices at my post yard? Gladly. A parcel knot and a lesson knot are the same knot, and the couriers will pretend they knew it all along.",
		"done": "The knot lesson ties up neatly at the post yard, parcels snug and apprentices proud, under the yard lantern's warm light.",
		"material": "feather", "count": 3, "coins": 195,
	},
	"anise_terrace_herbs": {
		"giver": "lebellia-anise", "target": "lebellia-myrtle",
		"after": "anise_parcel_seed_twist",
		"name": "Terrace Herbs for the Tea Lodge",
		"ask": "Swift's parcels carry their seed twists now, so one more kindness onward: ask Myrtle at the tea lodge whether a pot of terrace herbs would serve, so the evening tea can be picked fresh within arm's reach of the bench.",
		"remind": "Myrtle keeps the tea lodge in the lodge ward. A pot of terrace herbs for the evening tea, if the bench has room.",
		"target_line": "Anise sends herbs for my terrace? Gladly. Tea picked beside the bench tastes of the whole garden, and the late couriers will linger a little longer over it.",
		"done": "The herb pot greens the lodge terrace, and the evening tea is picked fresh in the warm glow of the lodge lantern.",
		"material": "mist", "count": 3, "coins": 200,
	},
	"flint_pavilion_pane": {
		"giver": "lebellia-flint", "target": "lebellia-yarrow",
		"after": "flint_terrace_glass",
		"name": "A Greeting Pane for the Pavilion",
		"ask": "Myrtle's terrace has its glass, so carry the next pane onward: ask Yarrow at the embassy pavilion whether a small greeting pane would serve by the steps, so arriving neighbours see a warm window before they see a door.",
		"remind": "Yarrow greets neighbours at the embassy pavilion. A small greeting pane by the steps, if it would welcome kindly.",
		"target_line": "Flint sends a pane for the pavilion? Gladly. A greeting should begin before the first word, and a lit window says it in every language we have.",
		"done": "The greeting pane glows beside the pavilion steps, and arriving neighbours find the warm light before they find the door.",
		"material": "lantern_amber", "count": 2, "coins": 205,
	},
	"roselle_freight_fern": {
		"giver": "lebellia-roselle", "target": "lebellia-cask",
		"after": "roselle_pavilion_orchid",
		"name": "A Fern for the Freight Charts",
		"ask": "Yarrow's steps bloom with their orchid, so pass the green onward: ask Cask in the exchange ward whether a fern would serve beside the freight charts, so the yard's numbers rest next to something patient and alive.",
		"remind": "Cask keeps the freight charts in the exchange ward. A fern beside the charts, if the yard has a shady corner.",
		"target_line": "Roselle's fern for my charts? Gladly. Freight is only neighbours' belongings travelling, and a fern reminds the numbers whose they are.",
		"done": "The fern unfurls beside the freight charts, green over the careful columns, in the exchange lantern's warm light.",
		"material": "mist", "count": 3, "coins": 210,
	},
	"swift_watch_weather_notes": {
		"giver": "lebellia-swift", "target": "lebellia-rime",
		"after": "swift_freight_waybills",
		"name": "Courier Weather Notes for the Watch",
		"ask": "Cask's freight has its waybills, so carry the road's news onward: tell Rime at the watch whether the couriers' weather notes would serve the scout charts, each road's mood written by the feet that walked it.",
		"remind": "Rime keeps the scout charts in the watch ward. Courier weather notes for the charts, if the watch would use them.",
		"target_line": "Swift sends the couriers' weather? Gladly. A chart drawn from a window is a guess, but a note from the road itself is a neighbour telling the truth.",
		"done": "The weather notes pin beside the scout charts under the watch lamp, road and sky agreeing where they agree, in warm light.",
		"material": "feather", "count": 3, "coins": 215,
	},
	"myrtle_story_circle_tea": {
		"giver": "lebellia-myrtle", "target": "lebellia-bramblette",
		"after": "myrtle_scout_tea",
		"name": "Lodge Tea for the Story Circle",
		"ask": "The returning scouts have their tea, so carry the kettle onward: tell Bramblette in the commons ward that a pot of lodge tea is the story circle's, so tales are told warm and nobody's cup goes empty mid-ending.",
		"remind": "Bramblette tells tales in the commons ward. A pot of lodge tea for the story circle, whenever the circle gathers.",
		"target_line": "Myrtle sends tea for the circle? Gladly. A tale told warm is remembered warm, and the smallest listener always asks for the ending twice.",
		"done": "The lodge tea steams around the story circle, cups refilled before every ending, in the commons lantern's warm light.",
		"material": "stew", "count": 1, "coins": 220,
	},
	"yarrow_petitioner_greetings": {
		"giver": "lebellia-yarrow", "target": "lebellia-ilex",
		"after": "yarrow_story_greetings",
		"name": "Greeting Cards for the Petitioners",
		"ask": "The story circle has its greetings, so carry the welcome onward: ask Ilex at the dispatch table whether small greeting cards may wait beside the petitions, so every petitioner is welcomed before they are heard.",
		"remind": "Ilex keeps the dispatch table in the crown ward. Greeting cards beside the petitions, if the table has room for welcome.",
		"target_line": "Yarrow's greetings for my petitioners? Gladly. A neighbour welcomed first speaks plainer, and the plainest petition deserves the warmest welcome.",
		"done": "The greeting cards wait beside the petitions under the dispatch lantern, and every petitioner is welcomed in warm light before they speak.",
		"material": "wickthread", "count": 2, "coins": 225,
	},
	"cask_margin_paper": {
		"giver": "lebellia-cask", "target": "lebellia-sapphira",
		"after": "cask_dispatch_crate",
		"name": "Margin Paper for the Illuminators",
		"ask": "Ilex's table has its crate, so carry the next load onward: tell Sapphira at the Illuminators' Desk that a crate of wide-margin paper is hers, freighted gently, so no neighbour's words ever crowd the edge of the page.",
		"remind": "Sapphira illuminates margins in the archive ward. A crate of wide-margin paper, freighted gently, whenever she is ready.",
		"target_line": "Cask sends margin paper? Gladly. A wide margin is a promise that the next neighbour's words will fit, and the freight yard keeps its promises soft-side up.",
		"done": "The wide-margin paper stacks beside the Illuminators' Desk, edges glowing gold in the archive lamp's warm light.",
		"material": "kite_silk", "count": 2, "coins": 230,
	},
	"rime_chart_lesson": {
		"giver": "lebellia-rime", "target": "lebellia-tern",
		"after": "rime_margin_chart",
		"name": "A Scout Chart for the Lesson Bench",
		"ask": "Sapphira's margin holds its chart, so carry the next one onward: ask Tern whether the Apprentice Assembly would like a scout chart for the lesson bench, so apprentices learn the wards by the roads between them.",
		"remind": "Tern keeps the apprentice bench in the guild ward. A scout chart for the bench, if the assembly would learn the roads kindly.",
		"target_line": "Rime's chart for my bench? Gladly. An apprentice who knows the roads between the wards already knows half of every trade in them.",
		"done": "The scout chart hangs over the lesson bench, wards and roads alike, under the assembly lamp's warm light.",
		"material": "feather", "count": 3, "coins": 235,
	},
	"bramblette_seed_stall_tale": {
		"giver": "lebellia-bramblette", "target": "lebellia-anise",
		"after": "bramblette_bench_tale",
		"name": "A Tale for the Seed Stall",
		"ask": "Tern's bench has its weekly tale, so carry the story onward: ask Anise at the Spice and Seed Stall whether one short tale may be told beside the baskets each market evening, between the last customer and the lamp-lighting.",
		"remind": "Anise keeps the Spice and Seed Stall in the market ward. One short tale beside the baskets, if market evenings would welcome it.",
		"target_line": "Bramblette offers a tale for my stall? Gladly. Seeds are only stories that have not happened yet, and the baskets will listen as patiently as the seedlings.",
		"done": "A short tale is told beside the seed baskets each market evening now, ending always in the stall lamp's warm light. Chorlings come and go through the story as they please.",
		"material": "lantern_amber", "count": 2, "coins": 240,
	},
	# Fifth asks (wave 22): chain-gated on the giver's own fourth
	# errand, each carrying a kindness five wards onward.
	"ilex_conservatory_petition_bench": {
		"giver": "lebellia-ilex", "target": "lebellia-roselle",
		"after": "ilex_reading_pane",
		"name": "A Petition Bench Among the Orchids",
		"ask": "The reading pane keeps evening petitions unhurried, so carry the kindness five wards on: ask Roselle whether the Orchid Conservatory would host one quiet bench hour a week, where petitioners may draft their words among the ferns before the table ever sees them.",
		"remind": "Roselle keeps the Orchid Conservatory in the garden ward. One quiet bench hour a week for drafting petitions among the ferns, if the orchids would welcome it.",
		"target_line": "Ilex sends petitioners to draft among my ferns? Gladly. A garden for every branch, and a green hush for every neighbour finding the words for a hard ask. The Chorlings may supervise, or nap.",
		"done": "The bench hour is kept among the orchids now, and two petitions arrived at the table already breathing easier. The conservatory glass glows soft warm gold long after the ward bells.",
		"material": "lantern_amber", "count": 2, "coins": 245,
	},
	"sapphira_parcel_margin_notes": {
		"giver": "lebellia-sapphira", "target": "lebellia-swift",
		"after": "sapphira_plant_labels",
		"name": "Margin Notes for the Parcels",
		"ask": "The conservatory rows are greeted by name now, so pass the light along: ask Swift at the Wayfarer Post whether parcel labels would like a wide margin too, with room for one kind sentence to ride beside the address.",
		"remind": "Swift weighs parcels at the Wayfarer Post in the transit ward. Wide-margin parcel labels for one kind sentence, if the post would welcome them.",
		"target_line": "Sapphira offers margins for my parcel labels? Gladly. Letters travel farther than their writers sometimes can, and a kind sentence in the margin travels lightest of all.",
		"done": "Parcel labels carry one kind sentence now, beside Roselle's orchid and Flint's little bell. Swift keeps the counter lantern lit until the last name is home.",
		"material": "wickthread", "count": 2, "coins": 250,
	},
	"tern_terrace_mending_bench": {
		"giver": "lebellia-tern", "target": "lebellia-myrtle",
		"after": "tern_knot_lesson_post",
		"name": "A Mending Bench at the Tea Lodge",
		"ask": "The knot lesson tied up neatly at the post yard, so carry the lesson onward: ask Myrtle whether the Guest Tea Terrace would host one mending bench hour, where apprentices stitch travellers' torn hems while the kettle stays just shy of singing.",
		"remind": "Myrtle keeps the Guest Tea Terrace in the lodge ward. One mending bench hour for travellers' hems, if the terrace has a corner for it.",
		"target_line": "Tern's apprentices mending on my terrace? Gladly. There is always another cup, and now a warm corner where a torn hem and a tired traveller both get mended kindly.",
		"done": "The mending bench hour is kept beside Roselle's fern, hems stitched and tea poured in the same warm light. The terrace lanterns stay lit until every guest has landed.",
		"material": "feather", "count": 3, "coins": 255,
	},
	"anise_pavilion_seed_greeting": {
		"giver": "lebellia-anise", "target": "lebellia-yarrow",
		"after": "anise_terrace_herbs",
		"name": "A Seed Greeting for the Pavilion",
		"ask": "Myrtle's terrace herbs are picked fresh beside the bench now, so one more kindness onward: ask Yarrow whether the Charter Pavilion would keep a small bowl of easy seeds by the steps, so arriving neighbours may take a green greeting home in a pocket.",
		"remind": "Yarrow learns greetings at the Charter Pavilion in the embassy ward. A bowl of easy seeds by the steps, for a green greeting to carry home.",
		"target_line": "Anise sends seeds for our steps? Every kingdom has its own greeting, and 'take this, it grows' may be the kindest of them all. The bowl goes beside Roselle's orchid.",
		"done": "The seed bowl rests on the pavilion steps beside the greeting cup, and more than one envoy left with a pocketful of beginnings. The pavilion lanterns answered the terrace light all evening.",
		"material": "mist", "count": 3, "coins": 260,
	},
	"flint_freight_lantern_glass": {
		"giver": "lebellia-flint", "target": "lebellia-cask",
		"after": "flint_pavilion_pane",
		"name": "Lantern Glass for the Freight Gate",
		"ask": "Yarrow's steps glow with their greeting pane, so carry the next glass onward: ask Cask whether the freight gate lantern wants a mended pane, so drivers arriving after dark are met by steady light before the counting begins.",
		"remind": "Cask counts crates in the exchange ward. A mended pane for the freight gate lantern, made slowly with a steady flame, if the yard would like it.",
		"target_line": "Flint sends glass for my gate lantern? Gladly. A tap on the crate, your name said plainly, and a steady light to be greeted by. Count the crates twice, greet the hands once, warmly.",
		"done": "The gate lantern burns behind mended glass now, steady over the tea flask and the waybills alike. The ledger-room lamp burned warm until the last cart was home.",
		"material": "lantern_amber", "count": 2, "coins": 265,
	},
	"roselle_chart_desk_fern": {
		"giver": "lebellia-roselle", "target": "lebellia-rime",
		"after": "roselle_freight_fern",
		"name": "A Fern for the Chart Desk",
		"ask": "Cask's freight charts rest beside their fern now, so pass the green onward: ask Rime whether the Frontier Chart Desk has a shady corner for a small fern, so the honest empty spots keep company with something patient and alive.",
		"remind": "Rime keeps the Frontier Chart Desk in the watch ward. A small fern for the desk's shady corner, if the charts would welcome the company.",
		"target_line": "Roselle's fern for my desk? Gladly, and the Chorlings will move it when they please, as is their right. An empty spot is a question, and it can wait beside something green.",
		"done": "The fern unfurls beside the charts and the scouts' kettle corner, blanks edged in pale blue pencil. Rime re-checked the scale by lantern light, so every road home is drawn true.",
		"material": "mist", "count": 3, "coins": 270,
	},
	"swift_story_circle_waybills": {
		"giver": "lebellia-swift", "target": "lebellia-bramblette",
		"after": "swift_watch_weather_notes",
		"name": "Waybills for the Story Circle",
		"ask": "The couriers' weather notes pin beside Rime's charts now, so carry the road's words onward: ask Bramblette whether the Public Story Circle would like a bundle of old waybills, drivers' notes and all, for tales of roads that were walked kindly.",
		"remind": "Bramblette hosts the story circle in the commons ward. A bundle of old waybills with the drivers' own notes, for walked-road tales, if the circle would use them.",
		"target_line": "Swift sends waybills for the circle? Perfect. Tell a tale from home and the city becomes a little larger, and a tale from the road, in the driver's own margin, makes it larger still.",
		"done": "The waybills rest beside Rime's chart at the story circle, road weather read aloud between tales. No story was corrected, only thanked, and the circle lanterns stayed lit to the end.",
		"material": "feather", "count": 3, "coins": 275,
	},
	"myrtle_dispatch_tea_flask": {
		"giver": "lebellia-myrtle", "target": "lebellia-ilex",
		"after": "myrtle_story_circle_tea",
		"name": "A Tea Flask for the Dispatch Table",
		"ask": "The story circle tells its tales warm now, so carry the kettle onward: ask Ilex whether a flask of lodge tea may wait beside the dispatch table, for petitioners who arrive after dark and wait their turn standing, or resting on Cask's crate.",
		"remind": "Ilex gives petitions a place on the council table in the crown ward. A flask of lodge tea beside the table, for petitioners waiting after dark, if the corner allows.",
		"target_line": "Myrtle sends tea for my waiting petitioners? Gladly. A petition is a neighbour asking to be heard, and a warm cup while they wait says the hearing has already begun, kindly.",
		"done": "The tea flask waits beside the dispatch table under Flint's reading pane, and waiting petitioners rest warmer for it. The dispatch lantern stayed lit for whoever was still deciding.",
		"material": "stew", "count": 1, "coins": 280,
	},
	"yarrow_greeting_margin_cards": {
		"giver": "lebellia-yarrow", "target": "lebellia-sapphira",
		"after": "yarrow_petitioner_greetings",
		"name": "Margin Cards for the Greetings",
		"ask": "Petitioners are welcomed before they are heard now, so carry the welcome onward: ask Sapphira whether she will paint small margin cards for the pavilion's greeting book, one gold lamp beside each greeting, so new learners find their place kindly.",
		"remind": "Sapphira illuminates margins in the archive ward. Small margin cards with a gold lamp beside each greeting, if her brush can spare them.",
		"target_line": "Yarrow asks for margin cards? I never paint over a disagreement, only around it, and a greeting learned slowly deserves the same courtesy. Each card gets its small bright lamp.",
		"done": "The greeting book carries a gold lamp beside every greeting now, and new learners find their place at once. The archive lamp burned warm for the next neighbour learning to say hello.",
		"material": "wickthread", "count": 2, "coins": 285,
	},
	"cask_lesson_bench_crates": {
		"giver": "lebellia-cask", "target": "lebellia-tern",
		"after": "cask_margin_paper",
		"name": "Crates for the Lesson Bench",
		"ask": "Sapphira's margin paper stacks beside her desk now, so my yard can spare one more load: ask Tern whether the Apprentice Assembly would like low crates under the lesson bench, for seedlings, seed packets and one careful bell-tone's worth of tools.",
		"remind": "Tern keeps the apprentice bench in the guild ward. Low crates for under the bench, if the assembly would use them for seedlings and tools.",
		"target_line": "Cask offers crates for the bench? Gladly. One small thing before supper, and a tidy place for seedlings is no small thing. The Chorlings may claim one for napping; that is honoured here.",
		"done": "The crates tuck under the lesson bench, seedlings and tools alike kept tidy under the mended pane. The assembly lamp burned warm for the last apprentice home.",
		"material": "kite_silk", "count": 2, "coins": 290,
	},
	"rime_seed_stall_road_notes": {
		"giver": "lebellia-rime", "target": "lebellia-anise",
		"after": "rime_chart_lesson",
		"name": "Road Notes for the Seed Stall",
		"ask": "Tern's bench has its scout chart now, so carry the next road onward: ask Anise whether the seed stall would keep a small road-notes board beside the petition box, where gardeners bound for new plots may read which roads the couriers found kind.",
		"remind": "Anise keeps the Spice and Seed Stall in the market ward. A small road-notes board beside the petition box, if the stall has room for gardeners' journeys.",
		"target_line": "Rime sends road notes for my stall? Gladly. Sort seeds by what they need to grow, and sort roads by how kindly they treat the feet that walk them. The board goes by the round seeds.",
		"done": "The road-notes board stands beside the petition box, courier weather and kind warnings in three hands. The stall lamp glows warm over the trays until the market ward sleeps.",
		"material": "feather", "count": 3, "coins": 295,
	},
	"bramblette_bench_tale_lamp": {
		"giver": "lebellia-bramblette", "target": "lebellia-flint",
		"after": "bramblette_seed_stall_tale",
		"name": "A Tale Lamp for the Glass Bench",
		"ask": "Anise's stall has its market-evening tale now, so close the ring kindly: ask Flint whether the Brass and Glass Bench would like one short tale told beside the steady flame each week, between the last mending and the lamp-lighting.",
		"remind": "Flint mends glass in the artisan ward. One short tale a week beside the bench flame, if late menders would welcome a story with their light.",
		"target_line": "Bramblette offers tales for my bench? Gladly. A mended pane makes the warmest window, and a tale told beside it makes the warmth last. Sapphira's painted lamp can listen too.",
		"done": "A short tale is told at the glass bench each week now, ending always in the bench flame's warm light. Chorlings come and go through the story as they please.",
		"material": "lantern_amber", "count": 2, "coins": 300,
	},
	# Sixth asks (wave 23): chain-gated on the giver's own fifth
	# errand, each carrying a kindness six wards onward, across the
	# ring to the opposite ward.
	"ilex_post_petition_shelf": {
		"giver": "lebellia-ilex", "target": "lebellia-swift",
		"after": "ilex_conservatory_petition_bench",
		"name": "A Petition Shelf at the Post",
		"ask": "Petitioners draft easier among Roselle's ferns now, so carry the kindness across the ring: ask Swift at the Wayfarer Post whether a small shelf beside the counter may hold blank petition paper, for neighbours whose question arrives while they are posting a letter.",
		"remind": "Swift weighs parcels at the Wayfarer Post in the transit ward. A small shelf of blank petition paper beside the counter, if there is room by the orchid.",
		"target_line": "Ilex sends petition paper to my counter? Gladly. Letters travel farther than their writers sometimes can, and a question that finds its paper early travels kindly too. The shelf goes beside the little bell.",
		"done": "The petition shelf rests beside the post counter, blank pages waiting without hurry. Swift keeps the counter lantern lit until the last name, and the last question, is home.",
		"material": "lantern_amber", "count": 2, "coins": 305,
	},
	"sapphira_terrace_margin_book": {
		"giver": "lebellia-sapphira", "target": "lebellia-myrtle",
		"after": "sapphira_parcel_margin_notes",
		"name": "A Margin Book for the Terrace",
		"ask": "Parcel labels carry one kind sentence now, so pass the light across the ring: ask Myrtle whether the Guest Tea Terrace would keep a wide-margin book by the extra cup, where guests may leave one kind sentence for the next tired traveller.",
		"remind": "Myrtle keeps the Guest Tea Terrace in the lodge ward. A wide-margin book by the extra cup, for one kind sentence left for the next traveller.",
		"target_line": "Sapphira offers a margin book for my terrace? Gladly. There is always another cup, and now a kind sentence waiting beside it, written by somebody who was tired here once too.",
		"done": "The margin book rests beside the extra cup and Roselle's fern, its wide margins already filling in three hands. The terrace lanterns stay warm until every guest has landed.",
		"material": "wickthread", "count": 2, "coins": 310,
	},
	"tern_pavilion_lesson_greeting": {
		"giver": "lebellia-tern", "target": "lebellia-yarrow",
		"after": "tern_terrace_mending_bench",
		"name": "A Greeting Lesson for the Bench",
		"ask": "The mending bench hour keeps hems and tea in the same warm light, so carry the lesson across the ring: ask Yarrow whether the Charter Pavilion would teach the apprentices one greeting each season, learned properly and at greeting pace.",
		"remind": "Yarrow learns greetings at the Charter Pavilion in the embassy ward. One greeting a season for the apprentices, if the pavilion would teach it kindly.",
		"target_line": "Tern's apprentices learning greetings? Gladly. Every kingdom has its own greeting, and an apprentice who greets a neighbour well has learned half of every trade. We start beside the seed bowl.",
		"done": "The first greeting lesson was held on the pavilion steps, parcel shelf and greeting cup close at hand. The pavilion lanterns answered the terrace light all evening.",
		"material": "feather", "count": 3, "coins": 315,
	},
	"anise_freight_seed_crate": {
		"giver": "lebellia-anise", "target": "lebellia-cask",
		"after": "anise_pavilion_seed_greeting",
		"name": "A Seed Crate for the Freight Yard",
		"ask": "Envoys leave the pavilion with pocketfuls of beginnings now, so one more kindness across the ring: ask Cask whether the freight yard would keep a small seed crate by the gate, so drivers bound for new gardens may take a twist of easy seeds with their tea.",
		"remind": "Cask counts crates in the exchange ward. A small seed crate by the freight gate, beside the tea flask, if the yard would welcome it.",
		"target_line": "Anise sends seeds for my drivers? Gladly. A tap on the crate, your name said plainly, a warm cup, and now a garden to carry home. Count the crates twice, greet the hands once, warmly.",
		"done": "The seed crate rests by the freight gate under Flint's steady lantern glass, twists of round seeds ready for new gardens. The ledger-room lamp burned warm until the last cart was home.",
		"material": "mist", "count": 3, "coins": 320,
	},
	"flint_chart_glass_cover": {
		"giver": "lebellia-flint", "target": "lebellia-rime",
		"after": "flint_freight_lantern_glass",
		"name": "Glass for the Scout Charts",
		"ask": "The freight gate lantern burns steady now, so carry the next glass across the ring: ask Rime whether a clear pane over the Frontier Chart Desk would keep the scout charts flat and readable, honest empty spots and all, through the damp evenings.",
		"remind": "Rime keeps the Frontier Chart Desk in the watch ward. A clear pane over the charts, made slowly with a steady flame, if it would serve the empty spots kindly.",
		"target_line": "Flint offers glass for my charts? Gladly, and the Chorlings will walk across it when they please, as is their right. An empty spot under clear glass is still a question, only a drier one.",
		"done": "The pane rests over the charts beside Roselle's fern and the kettle corner, blanks edged in pale blue pencil. Rime re-checked the scale by lantern light, so every road home is drawn true.",
		"material": "lantern_amber", "count": 2, "coins": 325,
	},
	"roselle_story_circle_orchid": {
		"giver": "lebellia-roselle", "target": "lebellia-bramblette",
		"after": "roselle_chart_desk_fern",
		"name": "An Orchid for the Story Circle",
		"ask": "Rime's chart desk keeps company with its fern now, so pass the green across the ring: ask Bramblette whether a small orchid may sit beside the Public Story Circle, for tellers who need a breath before the hard part of the tale.",
		"remind": "Bramblette hosts the story circle in the commons ward. A small orchid beside the circle, for a breath before the hard part, if there is room among the crates.",
		"target_line": "Roselle's orchid for the circle? Perfect. Tell a tale from home and the city becomes a little larger, and a flower that asks nothing helps the hard parts be told gently.",
		"done": "The orchid sits beside the story circle, near Rime's chart and Swift's waybills, and no story told under it was corrected, only thanked. The circle lanterns stayed lit until the last teller was done.",
		"material": "mist", "count": 3, "coins": 330,
	},
	"swift_dispatch_parcel_shelf": {
		"giver": "lebellia-swift", "target": "lebellia-ilex",
		"after": "swift_story_circle_waybills",
		"name": "A Parcel Shelf at Dispatch",
		"ask": "The waybills rest at the story circle and road weather is read aloud there now, so carry this across the ring: ask Ilex whether a small parcel shelf beside the dispatch table would serve petitioners who arrive with their hands full and their question ready.",
		"remind": "Ilex gives petitions a place on the council table in the crown ward. A small parcel shelf beside the table, for petitioners arriving with full hands, if the corner allows.",
		"target_line": "Swift suggests a shelf for my petitioners? Gladly. A petition is a neighbour asking to be heard, and nobody should have to juggle a parcel while they ask. The shelf goes by Cask's crate.",
		"done": "The parcel shelf stands beside the dispatch table, under Flint's reading pane and beside Myrtle's tea flask. The dispatch lantern stayed lit for whoever was still deciding.",
		"material": "kite_silk", "count": 2, "coins": 335,
	},
	"myrtle_archive_tea_book": {
		"giver": "lebellia-myrtle", "target": "lebellia-sapphira",
		"after": "myrtle_dispatch_tea_flask",
		"name": "Tea for the Illuminators",
		"ask": "Waiting petitioners rest warmer beside the dispatch table now, so carry the kettle across the ring: ask Sapphira whether a flask of lodge tea may wait at the Illuminators' Desk, for the evenings when a margin needs one more small gold lamp.",
		"remind": "Sapphira illuminates margins in the archive ward. A flask of lodge tea at her desk, for late margin work, if the archive would welcome it.",
		"target_line": "Myrtle sends tea for the illuminators? Gladly. I never paint over a disagreement, only around it, and a warm cup makes the around-it part steadier. The flask goes beside Cask's paper.",
		"done": "The tea flask waits at the Illuminators' Desk, and the evening margins glow gold in good company. The archive lamp burned warm for the next neighbour finding their place.",
		"material": "stew", "count": 1, "coins": 340,
	},
	"yarrow_bench_greeting_cards": {
		"giver": "lebellia-yarrow", "target": "lebellia-tern",
		"after": "yarrow_greeting_margin_cards",
		"name": "Greeting Cards for the Lesson Bench",
		"ask": "Every greeting in the pavilion book has its gold lamp now, so carry the welcome across the ring: ask Tern whether the Apprentice Assembly would like greeting cards for the lesson bench, so new apprentices are welcomed by name before their first small thing.",
		"remind": "Tern keeps the apprentice bench in the guild ward. Greeting cards for new apprentices, welcomed by name, if the assembly would use them.",
		"target_line": "Yarrow sends greetings for my bench? Gladly. One small thing before supper, and being welcomed by name is no small thing. The cards go beside Rime's chart, where the seedlings can see them.",
		"done": "The greeting cards wait at the lesson bench under the mended pane, and the newest apprentice was welcomed by name. The assembly lamp burned warm for the last apprentice home.",
		"material": "wickthread", "count": 2, "coins": 345,
	},
	"cask_seed_stall_crate_lid": {
		"giver": "lebellia-cask", "target": "lebellia-anise",
		"after": "cask_lesson_bench_crates",
		"name": "A Crate Lid for the Seed Stall",
		"ask": "The lesson bench crates keep seedlings and tools tidy now, so my yard can spare one more kindness across the ring: ask Anise whether a smooth crate lid would serve as a sorting board at the seed stall, beside the petition box and the road-notes board.",
		"remind": "Anise keeps the Spice and Seed Stall in the market ward. A smooth crate lid for a sorting board, if her baskets would use a steady surface.",
		"target_line": "Cask sends a sorting board? Gladly. Sort seeds by what they need to grow, and a steady board makes the sorting kinder. It goes beside the round seeds, under the steady lamp.",
		"done": "The crate lid serves as a sorting board at the seed stall, packets and labels alike kept tidy. The stall lamp glows warm over the trays until the market ward sleeps.",
		"material": "kite_silk", "count": 2, "coins": 350,
	},
	"rime_glass_bench_road_chart": {
		"giver": "lebellia-rime", "target": "lebellia-flint",
		"after": "rime_seed_stall_road_notes",
		"name": "A Road Chart for the Glass Bench",
		"ask": "Gardeners read kind roads beside Anise's seed baskets now, so carry the next chart across the ring: ask Flint whether the Brass and Glass Bench would like a small road chart, so late menders can see which roads home the couriers found kind.",
		"remind": "Flint mends glass in the artisan ward. A small road chart for the bench, honest blanks and all, if late menders would use it.",
		"target_line": "Rime sends a chart for my bench? Gladly. A mended pane makes the warmest window, and a kind road home drawn beside it makes the warmth travel. Sapphira's painted lamp can light the way.",
		"done": "The road chart hangs at the glass bench beside the painted lamp, blanks and all, and no late mender's honest question was hurried. The bench flame burned steady and warm.",
		"material": "feather", "count": 3, "coins": 355,
	},
	"bramblette_conservatory_tale": {
		"giver": "lebellia-bramblette", "target": "lebellia-roselle",
		"after": "bramblette_bench_tale_lamp",
		"name": "A Tale Among the Orchids",
		"ask": "Flint's bench has its weekly tale now, so close the ring kindly across the wards: ask Roselle whether one short tale may be told among the Orchid Conservatory ferns each week, for visitors who arrived carrying something heavy and could use a story set down gently.",
		"remind": "Roselle keeps the Orchid Conservatory in the garden ward. One short tale a week among the ferns, if the orchids would welcome a story with their hush.",
		"target_line": "Bramblette offers tales for my conservatory? Gladly. A garden for every branch, and a tale for every visitor who needs one. The Chorlings may listen, or nap; both are honoured here.",
		"done": "A short tale is told among the ferns each week now, ending always in the conservatory's soft warm gold light. Chorlings come and go through the story as they please.",
		"material": "lantern_amber", "count": 2, "coins": 360,
	},
	# Seventh asks (story wave 2026-12-19): chain-gated on the
	# giver's own sixth errand, each carrying a kindness seven
	# wards onward.
	"ilex_terrace_dispatch_cup": {
		"giver": "lebellia-ilex", "target": "lebellia-myrtle",
		"after": "ilex_post_petition_shelf",
		"name": "A Dispatch Cup at the Tea Terrace",
		"ask": "Blank petition paper waits kindly at Swift's counter now, so carry the kindness seven wards on: ask Myrtle whether the Guest Tea Terrace would keep one cup ready after dark for petitioners coming straight from the dispatch table, too wrung out for questions.",
		"remind": "Myrtle keeps the Guest Tea Terrace in the lodge ward. One cup ready after dark for petitioners from the dispatch table, if the terrace would welcome them.",
		"target_line": "Ilex sends her petitioners to my terrace? Gladly. There is always another cup, and beside Sapphira's margin book it can wait without asking anybody to explain their evening.",
		"done": "The dispatch cup waits beside the margin book and Roselle's fern, and more than one petitioner rested there before the walk home. The terrace lanterns stay warm until every guest has landed.",
		"material": "lantern_amber", "count": 2, "coins": 365,
	},
	"sapphira_greeting_index_lamps": {
		"giver": "lebellia-sapphira", "target": "lebellia-yarrow",
		"after": "sapphira_terrace_margin_book",
		"name": "Lamps for the Greeting Index",
		"ask": "The terrace margin book fills with kind sentences now, so pass the light seven wards on: ask Yarrow whether the pavilion greeting book's index would like small illuminated initials, so a learner in a hurry can still find hello kindly.",
		"remind": "Yarrow learns greetings at the Charter Pavilion in the embassy ward. Illuminated initials for the greeting index, if the book would welcome them.",
		"target_line": "Sapphira paints lamps in our index too? Gladly. Every kingdom has its own greeting, and each one deserves to be found without fumbling. The margin cards already glow; now the way to them will.",
		"done": "The greeting index carries a small gold initial beside every greeting now, and new learners find their hello at once. The pavilion lanterns answered the terrace light all evening.",
		"material": "wickthread", "count": 2, "coins": 370,
	},
	"tern_freight_stencil_lesson": {
		"giver": "lebellia-tern", "target": "lebellia-cask",
		"after": "tern_pavilion_lesson_greeting",
		"name": "Stencil Lessons for the Freight Yard",
		"ask": "The apprentices learned their first greeting on the pavilion steps, so carry the lesson seven wards on: ask Cask whether the freight yard would host one stencil lesson, apprentices lettering drivers' names on crate lids, plainly and warmly.",
		"remind": "Cask counts crates in the exchange ward. One stencil lesson for crate lids, drivers' names lettered plainly, if the yard has a quiet hour.",
		"target_line": "Tern's apprentices lettering my crate lids? Gladly. A tap on the crate, your name said plainly, and now your name written plainly too. Count the crates twice, greet the hands once, warmly.",
		"done": "The stencil lesson lettered a row of crate lids with drivers' names, steady under Flint's gate lantern glass. The ledger-room lamp burned warm until the last cart was home.",
		"material": "feather", "count": 3, "coins": 375,
	},
	"anise_scout_waypoint_seeds": {
		"giver": "lebellia-anise", "target": "lebellia-rime",
		"after": "anise_freight_seed_crate",
		"name": "Seeds for the Scout Waypoints",
		"ask": "Drivers take a twist of easy seeds with their tea now, so one more kindness seven wards on: ask Rime whether returning scouts would carry a twist of round seeds for the waypoint stones, so the kind roads grow a little greener each season.",
		"remind": "Rime keeps the Frontier Chart Desk in the watch ward. A twist of easy seeds for the waypoint stones, if the scouts would carry them gladly.",
		"target_line": "Anise sends seeds out with my scouts? Gladly. We say 'the road kept you' and mean it; a green waypoint says the road was kept, too. The twists ride beside the weather notes.",
		"done": "Seed twists wait at the chart desk beside Roselle's fern and the kettle corner, ready for the next kind road. Rime re-checked the scale by lantern light, so every road home is drawn true.",
		"material": "mist", "count": 3, "coins": 380,
	},
	"flint_story_circle_lamp_shade": {
		"giver": "lebellia-flint", "target": "lebellia-bramblette",
		"after": "flint_chart_glass_cover",
		"name": "A Glass Shade for the Circle Lantern",
		"ask": "Rime's charts rest dry under clear glass now, so carry the next mending seven wards on: ask Bramblette whether the Public Story Circle lantern would like a mended glass shade, so the light stays steady through the hard part of every tale.",
		"remind": "Bramblette hosts the story circle in the commons ward. A mended glass shade for the circle lantern, made slowly with a steady flame, if the circle would like it.",
		"target_line": "Flint shades our circle lantern? Perfect. Tell a tale from home and the city becomes a little larger, and a steady light helps the hard parts be told gently. Roselle's orchid will approve.",
		"done": "The mended shade steadies the circle lantern beside the orchid and the waybills, and no story told under it was corrected, only thanked. The circle lanterns stayed lit until the last teller was done.",
		"material": "lantern_amber", "count": 2, "coins": 385,
	},
	"roselle_dispatch_table_orchid": {
		"giver": "lebellia-roselle", "target": "lebellia-ilex",
		"after": "roselle_story_circle_orchid",
		"name": "An Orchid for the Dispatch Table",
		"ask": "The story circle orchid helps hard tales be told gently now, so pass the green seven wards on: ask Ilex whether a small orchid may sit beside the dispatch table, near Swift's parcel shelf, for petitioners who need a breath before they speak.",
		"remind": "Ilex gives petitions a place on the council table in the crown ward. A small orchid beside the table, for a breath before speaking, if the corner allows.",
		"target_line": "Roselle's orchid beside my table? Gladly. A petition is a neighbour asking to be heard, and a flower that asks nothing lets them gather their words first. It goes by the greeting cards.",
		"done": "The orchid sits beside the dispatch table under Flint's reading pane, and more than one petitioner breathed easier there. The dispatch lantern stayed lit for whoever was still deciding.",
		"material": "mist", "count": 3, "coins": 390,
	},
	"swift_illuminators_parcel_shelf": {
		"giver": "lebellia-swift", "target": "lebellia-sapphira",
		"after": "swift_dispatch_parcel_shelf",
		"name": "A Parcel Shelf for the Illuminators",
		"ask": "Petitioners set their burdens down at dispatch now, so carry this seven wards on: ask Sapphira whether a small parcel shelf beside the Illuminators' Desk would serve, so deliveries of margin paper land gently instead of crowding the gold lamps.",
		"remind": "Sapphira illuminates margins in the archive ward. A small parcel shelf beside her desk, for paper deliveries, if the archive has room.",
		"target_line": "Swift suggests a shelf for my paper? Gladly. I never paint over a disagreement, only around it, and a clear desk makes the around-it part steadier. The shelf goes beside Myrtle's tea flask.",
		"done": "The parcel shelf stands beside the Illuminators' Desk, wide-margin paper stacked clear of the evening work. The archive lamp burned warm for the next neighbour finding their place.",
		"material": "kite_silk", "count": 2, "coins": 395,
	},
	"myrtle_lesson_bench_tea_flask": {
		"giver": "lebellia-myrtle", "target": "lebellia-tern",
		"after": "myrtle_archive_tea_book",
		"name": "A Tea Flask for the Lesson Bench",
		"ask": "The illuminators paint steadier with a warm cup nearby now, so carry the kettle seven wards on: ask Tern whether a flask of lodge tea may wait at the lesson bench on tale evenings, so apprentices and seedlings alike finish the story warm.",
		"remind": "Tern keeps the apprentice bench in the guild ward. A flask of lodge tea for tale evenings, if the assembly would welcome it beside the greeting cards.",
		"target_line": "Myrtle sends tea for my bench? Gladly. One small thing before supper, and a warm cup with the weekly tale is no small thing. The Chorlings may supervise from the crates, or nap.",
		"done": "The tea flask waits at the lesson bench under the mended pane, poured before every tale's ending. The assembly lamp burned warm for the last apprentice home.",
		"material": "stew", "count": 1, "coins": 400,
	},
	"yarrow_seed_stall_greeting_cards": {
		"giver": "lebellia-yarrow", "target": "lebellia-anise",
		"after": "yarrow_bench_greeting_cards",
		"name": "Greeting Cards for the Seed Stall",
		"ask": "New apprentices are welcomed by name at the bench now, so carry the welcome seven wards on: ask Anise whether the seed stall would keep greeting cards for gardeners from all three kingdoms, learned properly, beside the petition box.",
		"remind": "Anise keeps the Spice and Seed Stall in the market ward. Greeting cards for gardeners of three kingdoms, if the stall would welcome them by the baskets.",
		"target_line": "Yarrow sends greetings for my stall? Gladly. Three kingdoms in one basket, and now a kind hello for each of them. The cards go beside the sorting board, under the steady lamp.",
		"done": "The greeting cards wait at the seed stall beside the road-notes board, and market evenings begin warmer for them. The stall lamp glows warm over the trays until the market ward sleeps.",
		"material": "wickthread", "count": 2, "coins": 405,
	},
	"cask_glass_bench_offcut_crates": {
		"giver": "lebellia-cask", "target": "lebellia-flint",
		"after": "cask_seed_stall_crate_lid",
		"name": "Offcut Crates for the Glass Bench",
		"ask": "Anise sorts her packets steady on the crate lid now, so my yard can spare one more kindness seven wards on: ask Flint whether low crates would serve at the Brass and Glass Bench, so glass offcuts wait tidy for their next mending instead of underfoot.",
		"remind": "Flint mends glass in the artisan ward. Low crates for glass offcuts at the bench, if late menders would use a tidy corner.",
		"target_line": "Cask offers crates for my offcuts? Gladly. A mended pane makes the warmest window, and an offcut kept kindly is only a window that has not been asked yet. Rime's chart can watch over them.",
		"done": "The crates tuck beside the glass bench under Sapphira's painted lamp, offcuts kept tidy for the next mending. The bench flame burned steady and warm, and Chorlings come and go as they please.",
		"material": "kite_silk", "count": 2, "coins": 410,
	},
	"rime_conservatory_road_chart": {
		"giver": "lebellia-rime", "target": "lebellia-roselle",
		"after": "rime_glass_bench_road_chart",
		"name": "A Road Chart for the Conservatory",
		"ask": "Late menders read kind roads home beside Flint's bench now, so carry the next chart seven wards on: ask Roselle whether the Orchid Conservatory would hang a small road chart by the fern corner, so visitors carrying something heavy can see the kind ways home.",
		"remind": "Roselle keeps the Orchid Conservatory in the garden ward. A small road chart by the fern corner, honest blanks and all, if the orchids would welcome it.",
		"target_line": "Rime sends a chart for my conservatory? Gladly. A garden for every branch, and a kind road home drawn beside the ferns for every visitor who needs one. The blanks stay blank, and gentle.",
		"done": "The road chart hangs by the fern corner beside Sapphira's glowing labels, blanks and all, and no visitor's honest question was hurried. The conservatory glass glows soft warm gold long after the ward bells.",
		"material": "feather", "count": 3, "coins": 415,
	},
	"bramblette_post_counter_tale": {
		"giver": "lebellia-bramblette", "target": "lebellia-swift",
		"after": "bramblette_conservatory_tale",
		"name": "A Tale at the Post Counter",
		"ask": "The conservatory ferns have their weekly tale now, so close the ring kindly seven wards on: ask Swift whether one short tale may be told beside the Wayfarer Post counter each week, between the last parcel and the lamp-lighting, for letter-writers sealing the hard ones.",
		"remind": "Swift weighs parcels at the Wayfarer Post in the transit ward. One short tale a week beside the counter, if letter-writers would welcome a story with their sealing.",
		"target_line": "Bramblette offers tales for my counter? Gladly. Letters travel farther than their writers sometimes can, and a tale told kindly helps the hard ones seal easier. Roselle's orchid can listen too.",
		"done": "A short tale is told at the post counter each week now, ending always in the counter lantern's warm light. Swift keeps it lit until the last name, and the last tale, is home.",
		"material": "lantern_amber", "count": 2, "coins": 420,
	},
	# Eighth asks (story wave 2026-12-19 09:30): chain-gated on the
	# giver's own seventh errand, each carrying a kindness eight
	# wards onward.
	"ilex_pavilion_petition_greeting": {
		"giver": "lebellia-ilex", "target": "lebellia-yarrow",
		"after": "ilex_terrace_dispatch_cup",
		"name": "A Greeting for Petitioners at the Pavilion",
		"ask": "Myrtle's dispatch cup rests petitioners after dark now, so carry the kindness eight wards on: ask Yarrow whether the Charter Pavilion would teach one gentle greeting for petitioners, so a neighbour is welcomed in their own words before the table hears a single one.",
		"remind": "Yarrow learns greetings at the Charter Pavilion in the embassy ward. One gentle greeting for petitioners, learned properly, if the pavilion would teach it.",
		"target_line": "Ilex wants a greeting for her petitioners? Gladly. Every kingdom has its own greeting, and 'you are expected, take your time' may be the kindest of them all. Sapphira's index lamps will help us find it.",
		"done": "The petitioner greeting is learned at the pavilion now, beside the greeting cup and Roselle's orchid. The pavilion lanterns answered the terrace light all evening.",
		"material": "lantern_amber", "count": 2, "coins": 425,
	},
	"sapphira_freight_name_plates": {
		"giver": "lebellia-sapphira", "target": "lebellia-cask",
		"after": "sapphira_greeting_index_lamps",
		"name": "Illuminated Name Plates for the Freight Yard",
		"ask": "Every greeting in the index has its small gold initial now, so pass the light eight wards on: ask Cask whether the freight yard would like illuminated name plates for the drivers' gate hooks, so a name stencilled plainly also glows kindly after dark.",
		"remind": "Cask counts crates in the exchange ward. Illuminated name plates for the gate hooks, if the yard would welcome a little gold beside the stencil work.",
		"target_line": "Sapphira paints lamps beside my drivers' names? Gladly. A tap on the crate, your name said plainly, and now your name lit plainly too. Count the crates twice, greet the hands once, warmly.",
		"done": "The name plates glow soft gold along the freight gate under Flint's steady lantern glass. The ledger-room lamp burned warm until the last cart was home.",
		"material": "wickthread", "count": 2, "coins": 430,
	},
	"tern_scout_bench_chart": {
		"giver": "lebellia-tern", "target": "lebellia-rime",
		"after": "tern_freight_stencil_lesson",
		"name": "A Bench Chart for Returning Scouts",
		"ask": "The apprentices lettered drivers' names on crate lids, steady and plain, so carry the lesson eight wards on: ask Rime whether returning scouts would like one bench by the chart desk kept for sitting before reporting, road still on their boots and all.",
		"remind": "Rime keeps the Frontier Chart Desk in the watch ward. One sitting bench for scouts before they report, if the desk has a corner for it.",
		"target_line": "Tern sends a bench for my scouts? Gladly. We say 'the road kept you' and mean it, and a seat before the reporting says it twice. The bench goes beside the kettle corner.",
		"done": "The bench waits at the chart desk beside Roselle's fern, and scouts report rested, blanks and all. Rime re-checked the scale by lantern light, so every road home is drawn true.",
		"material": "feather", "count": 3, "coins": 435,
	},
	"anise_story_circle_seed_bowl": {
		"giver": "lebellia-anise", "target": "lebellia-bramblette",
		"after": "anise_scout_waypoint_seeds",
		"name": "A Seed Bowl for the Story Circle",
		"ask": "Seed twists ride out with the scouts for the waypoint stones now, so one more kindness eight wards on: ask Bramblette whether the Public Story Circle would keep a small seed bowl beside the crates, so listeners may plant the tale's ending in a garden of their own.",
		"remind": "Bramblette hosts the story circle in the commons ward. A small seed bowl beside the crates, for listeners to plant a tale's ending, if the circle would like it.",
		"target_line": "Anise sends seeds for my listeners? Perfect. Tell a tale from home and the city becomes a little larger, and now the ending can grow in somebody's garden too. The bowl goes by Roselle's orchid.",
		"done": "The seed bowl rests beside the story circle under Flint's steady lantern shade, and no story told over it was corrected, only thanked. The circle lanterns stayed lit until the last teller was done.",
		"material": "mist", "count": 3, "coins": 440,
	},
	"flint_dispatch_lamp_shade": {
		"giver": "lebellia-flint", "target": "lebellia-ilex",
		"after": "flint_story_circle_lamp_shade",
		"name": "A Glass Shade for the Dispatch Lantern",
		"ask": "The circle lantern burns steady through the hard parts now, so carry the next mending eight wards on: ask Ilex whether the dispatch lantern would like a mended glass shade, so evening petitions are read in light that never flickers over a neighbour's own words.",
		"remind": "Ilex gives petitions a place on the council table in the crown ward. A mended glass shade for the dispatch lantern, made slowly with a steady flame, if the table would like it.",
		"target_line": "Flint shades my dispatch lantern? Gladly. A petition is a neighbour asking to be heard, and steady light is part of listening. It goes above the reading pane, beside Roselle's orchid.",
		"done": "The mended shade steadies the dispatch lantern over the petitions and greeting cards alike. The dispatch lantern stayed lit, warm and even, for whoever was still deciding.",
		"material": "lantern_amber", "count": 2, "coins": 445,
	},
	"roselle_archive_fern": {
		"giver": "lebellia-roselle", "target": "lebellia-sapphira",
		"after": "roselle_dispatch_table_orchid",
		"name": "A Fern for the Illuminators' Desk",
		"ask": "Petitioners breathe easier beside the dispatch orchid now, so pass the green eight wards on: ask Sapphira whether a small fern may sit at the Illuminators' Desk, near Swift's parcel shelf, for evenings when a margin needs a green hush before its gold lamp.",
		"remind": "Sapphira illuminates margins in the archive ward. A small fern for her desk, for a green hush before the gold lamp, if the archive has room.",
		"target_line": "Roselle sends a fern for my desk? Gladly. I never paint over a disagreement, only around it, and a fern makes the around-it part gentler. It goes beside Myrtle's tea flask.",
		"done": "The fern greens the Illuminators' Desk beside the stacked margin paper, and the evening margins glow gold in good company. The archive lamp burned warm for the next neighbour finding their place.",
		"material": "mist", "count": 3, "coins": 450,
	},
	"swift_lesson_bench_parcel_shelf": {
		"giver": "lebellia-swift", "target": "lebellia-tern",
		"after": "swift_illuminators_parcel_shelf",
		"name": "A Parcel Shelf at the Lesson Bench",
		"ask": "Margin paper lands gently beside Sapphira's desk now, so carry this eight wards on: ask Tern whether a small parcel shelf at the lesson bench would serve, so apprentices arriving with full hands can set their burdens down before their first small thing.",
		"remind": "Tern keeps the apprentice bench in the guild ward. A small parcel shelf for full hands, if the bench has a corner beside the greeting cards.",
		"target_line": "Swift suggests a shelf for my apprentices? Gladly. One small thing before supper, and setting your burden down kindly is the first of them. The shelf goes beside Myrtle's tea flask.",
		"done": "The parcel shelf stands at the lesson bench under the mended pane, and no apprentice juggles luggage in the doorway. The assembly lamp burned warm for the last apprentice home.",
		"material": "kite_silk", "count": 2, "coins": 455,
	},
	"myrtle_seed_stall_tea_flask": {
		"giver": "lebellia-myrtle", "target": "lebellia-anise",
		"after": "myrtle_lesson_bench_tea_flask",
		"name": "A Tea Flask for the Seed Stall",
		"ask": "Tale evenings at the lesson bench finish warm now, so carry the kettle eight wards on: ask Anise whether a flask of lodge tea may wait at the seed stall on market evenings, for gardeners who arrive carrying hard news among the baskets.",
		"remind": "Anise keeps the Spice and Seed Stall in the market ward. A flask of lodge tea for market evenings, if the stall would welcome it beside the greeting cards.",
		"target_line": "Myrtle sends tea for my stall? Gladly. Sort seeds by what they need to grow, and sort evenings by who needs a warm cup. The flask goes beside the sorting board, under the steady lamp.",
		"done": "The tea flask waits at the seed stall beside the road-notes board, poured for more than one hard evening. The stall lamp glows warm over the trays until the market ward sleeps.",
		"material": "stew", "count": 1, "coins": 460,
	},
	"yarrow_glass_bench_greeting_cards": {
		"giver": "lebellia-yarrow", "target": "lebellia-flint",
		"after": "yarrow_seed_stall_greeting_cards",
		"name": "Greeting Cards for the Glass Bench",
		"ask": "Gardeners of three kingdoms are greeted kindly at the seed stall now, so carry the welcome eight wards on: ask Flint whether the Brass and Glass Bench would keep greeting cards for late menders, learned properly, beside Rime's road chart.",
		"remind": "Flint mends glass in the artisan ward. Greeting cards for late menders, if the bench would welcome them under Sapphira's painted lamp.",
		"target_line": "Yarrow sends greetings for my bench? Gladly. A mended pane makes the warmest window, and a kind hello at the door makes the warmth start earlier. The cards go beside Cask's offcut crates.",
		"done": "The greeting cards wait at the glass bench beside the road chart, and late menders are welcomed before they set their glass down. The bench flame burned steady and warm.",
		"material": "wickthread", "count": 2, "coins": 465,
	},
	"cask_conservatory_crate_bench": {
		"giver": "lebellia-cask", "target": "lebellia-roselle",
		"after": "cask_glass_bench_offcut_crates",
		"name": "A Crate Bench for the Conservatory",
		"ask": "Flint's offcuts wait tidy for their next mending now, so my yard can spare one more kindness eight wards on: ask Roselle whether a low crate bench by the fern corner would serve visitors who need to sit a while among the orchids before the walk home.",
		"remind": "Roselle keeps the Orchid Conservatory in the garden ward. A low crate bench by the fern corner, if visitors would use a seat among the orchids.",
		"target_line": "Cask sends a bench for my visitors? Gladly. A garden for every branch, and a seat for every visitor who arrived carrying something heavy. It goes beside Rime's road chart.",
		"done": "The crate bench rests by the fern corner beside Sapphira's glowing labels, and visitors sit a while before the walk home. The conservatory glass glows soft warm gold long after the ward bells.",
		"material": "kite_silk", "count": 2, "coins": 470,
	},
	"rime_post_counter_chart": {
		"giver": "lebellia-rime", "target": "lebellia-swift",
		"after": "rime_conservatory_road_chart",
		"name": "A Road Chart for the Post Counter",
		"ask": "Visitors read kind roads home beside Roselle's ferns now, so carry the next chart eight wards on: ask Swift whether the Wayfarer Post counter would hang a small road chart, so letter-writers can see the kind ways their words will travel.",
		"remind": "Swift weighs parcels at the Wayfarer Post in the transit ward. A small road chart for the counter, honest blanks and all, if letter-writers would use it.",
		"target_line": "Rime sends a chart for my counter? Gladly. Letters travel farther than their writers sometimes can, and now the writers can see the kind roads too. It goes beside Roselle's orchid.",
		"done": "The road chart hangs at the post counter beside the little bell, blanks and all, and no letter-writer's honest question was hurried. Swift keeps the counter lantern lit until the last name is home.",
		"material": "feather", "count": 3, "coins": 475,
	},
	"bramblette_terrace_tale": {
		"giver": "lebellia-bramblette", "target": "lebellia-myrtle",
		"after": "bramblette_post_counter_tale",
		"name": "A Tale at the Tea Terrace",
		"ask": "The post counter has its weekly tale now, so close the ring kindly eight wards on: ask Myrtle whether one short tale may be told at the Guest Tea Terrace each week, between the last guest and the lamp-lighting, for travellers who land too tired for questions.",
		"remind": "Myrtle keeps the Guest Tea Terrace in the lodge ward. One short tale a week on the terrace, if travellers would welcome a story with their cup.",
		"target_line": "Bramblette offers tales for my terrace? Gladly. There is always another cup, and a tale told kindly helps it land warm. Roselle's fern and Sapphira's margin book can listen too.",
		"done": "A short tale is told on the tea terrace each week now, ending always in the terrace lanterns' warm light. Every guest had a warm place to land, and a story to carry home.",
		"material": "lantern_amber", "count": 2, "coins": 480,
	},
	# Ninth asks (wave 27): chain-gated on the giver's own eighth
	# errand, each carrying a kindness nine wards onward.
	"ilex_freight_petition_box": {
		"giver": "lebellia-ilex", "target": "lebellia-cask",
		"after": "ilex_pavilion_petition_greeting",
		"name": "A Petition Box at the Freight Gate",
		"ask": "Petitioners draft easier at Yarrow's pavilion now, so carry the kindness nine wards on: ask Cask whether a small petition box may wait at the freight gate beside the seed crate, for drivers whose question arrives with their cargo and their tea.",
		"remind": "Cask counts crates in the exchange ward. A small petition box at the freight gate, beside the seed crate and tea flask, if the yard would welcome drivers' questions.",
		"target_line": "Ilex sends a petition box to my gate? Gladly. A tap on the crate, your name said plainly, and now your question kept plainly too. Count the crates twice, greet the hands once, warmly.",
		"done": "The petition box rests at the freight gate under Flint's steady lantern glass, already holding two drivers' questions in careful hands. The ledger-room lamp burned warm until the last cart was home.",
		"material": "lantern_amber", "count": 2, "coins": 485,
	},
	"sapphira_chart_margin_lamps": {
		"giver": "lebellia-sapphira", "target": "lebellia-rime",
		"after": "sapphira_freight_name_plates",
		"name": "Lamps for the Chart Margins",
		"ask": "Drivers' names shine plainly on the freight plates now, so pass the light nine wards on: ask Rime whether the Frontier Chart Desk would like small illuminated initials in the chart margins, so a scout in a hurry can still find the kind roads kindly.",
		"remind": "Rime keeps the Frontier Chart Desk in the watch ward. Illuminated initials in the chart margins, if the charts would welcome them beside the fern and kettle corner.",
		"target_line": "Sapphira paints lamps in my margins too? Gladly, and the Chorlings will walk across them when they please, as is their right. An empty spot edged in gold is still a question, only a better-lit one.",
		"done": "The chart margins carry small gold initials now, blanks edged in pale blue pencil under Flint's clear glass. Rime re-checked the scale by lantern light, so every road home is drawn true.",
		"material": "wickthread", "count": 2, "coins": 490,
	},
	"tern_story_bench_tale": {
		"giver": "lebellia-tern", "target": "lebellia-bramblette",
		"after": "tern_scout_bench_chart",
		"name": "A Tale Traded at the Bench",
		"ask": "The scout chart hangs over the lesson bench now, so carry the lesson nine wards on: ask Bramblette whether the Public Story Circle would trade one short tale a month with the Apprentice Assembly, bench tales for circle tales, each told kindly.",
		"remind": "Bramblette hosts the story circle in the commons ward. A tale traded monthly with the lesson bench, if the circle would welcome apprentice tellers among the crates.",
		"target_line": "Tern's apprentices trading tales with the circle? Perfect. Tell a tale from home and the city becomes a little larger, and a tale carried bench to circle makes it larger twice. Roselle's orchid can listen to both.",
		"done": "The first traded tale was told at the story circle under Flint's steady lantern shade, and no story was corrected, only thanked. The circle lanterns stayed lit until the last teller was done.",
		"material": "feather", "count": 3, "coins": 495,
	},
	"anise_dispatch_seed_bowl": {
		"giver": "lebellia-anise", "target": "lebellia-ilex",
		"after": "anise_story_circle_seed_bowl",
		"name": "A Seed Bowl at Dispatch",
		"ask": "Neighbours take green beginnings home from the story circle now, so one more kindness nine wards on: ask Ilex whether a small bowl of easy seeds may sit beside the dispatch table orchid, so petitioners may take a beginning home with their answer.",
		"remind": "Ilex gives petitions a place on the council table in the crown ward. A small seed bowl beside the orchid, for petitioners to carry a beginning home, if the corner allows.",
		"target_line": "Anise sends seeds for my petitioners? Gladly. A petition is a neighbour asking to be heard, and a seed in the pocket says the hearing planted something. The bowl goes beside the greeting cards.",
		"done": "The seed bowl rests beside the dispatch orchid under Flint's reading pane, and more than one petitioner left with a pocketful of beginnings. The dispatch lantern stayed lit for whoever was still deciding.",
		"material": "mist", "count": 3, "coins": 500,
	},
	"flint_archive_lamp_shade": {
		"giver": "lebellia-flint", "target": "lebellia-sapphira",
		"after": "flint_dispatch_lamp_shade",
		"name": "A Glass Shade for the Archive Lamp",
		"ask": "The dispatch lamp burns steady under its mended shade now, so carry the next glass nine wards on: ask Sapphira whether the archive lamp would like a mended glass shade, so the evening margins glow gold without a flicker over the gold lamps.",
		"remind": "Sapphira illuminates margins in the archive ward. A mended glass shade for the archive lamp, made slowly with a steady flame, if the desk would welcome it beside the fern.",
		"target_line": "Flint shades our archive lamp? Gladly. I never paint over a disagreement, only around it, and a steady light makes the around-it part kinder. Roselle's fern will approve of the glow.",
		"done": "The mended shade steadies the archive lamp beside the wide-margin paper, and the evening margins glow gold in good company. The archive lamp burned warm for the next neighbour finding their place.",
		"material": "lantern_amber", "count": 2, "coins": 505,
	},
	"roselle_bench_fern": {
		"giver": "lebellia-roselle", "target": "lebellia-tern",
		"after": "roselle_archive_fern",
		"name": "A Fern for the Lesson Bench",
		"ask": "The illuminators paint steadier beside their fern now, so pass the green nine wards on: ask Tern whether the lesson bench has a shady corner for a small fern, so apprentices and seedlings alike keep company with something patient and alive.",
		"remind": "Tern keeps the apprentice bench in the guild ward. A small fern for the bench's shady corner, if the assembly would welcome it beside the greeting cards and tea flask.",
		"target_line": "Roselle's fern for my bench? Gladly. One small thing before supper, and a green corner for every learner is no small thing. The Chorlings may supervise from the crates, or nap; both are honoured here.",
		"done": "The fern unfurls beside the lesson bench under the mended pane, seedlings and apprentices leaning toward the same warm light. The assembly lamp burned warm for the last apprentice home.",
		"material": "mist", "count": 3, "coins": 510,
	},
	"swift_seed_stall_parcel_shelf": {
		"giver": "lebellia-swift", "target": "lebellia-anise",
		"after": "swift_lesson_bench_parcel_shelf",
		"name": "A Parcel Shelf at the Seed Stall",
		"ask": "Apprentices fold kind sentences into parcels at the bench now, so carry this nine wards on: ask Anise whether a small parcel shelf beside the seed stall would serve, so gardeners bound for new plots can set their burdens down while they choose.",
		"remind": "Anise keeps the Spice and Seed Stall in the market ward. A small parcel shelf beside the baskets, for gardeners choosing seeds, if the stall has room by the tea flask.",
		"target_line": "Swift suggests a shelf for my gardeners? Gladly. Three kingdoms in one basket, and nobody should have to juggle a parcel while they choose among them. The shelf goes beside the sorting board, under the steady lamp.",
		"done": "The parcel shelf stands beside the seed stall near the road-notes board, and market evenings go easier for it. The stall lamp glows warm over the trays until the market ward sleeps.",
		"material": "kite_silk", "count": 2, "coins": 515,
	},
	"myrtle_glass_bench_tea": {
		"giver": "lebellia-myrtle", "target": "lebellia-flint",
		"after": "myrtle_seed_stall_tea_flask",
		"name": "Tea for the Glass Bench",
		"ask": "Gardeners choose seeds warmer at the stall now, so carry the kettle nine wards on: ask Flint whether a flask of lodge tea may wait at the Brass and Glass Bench on tale evenings, so late menders finish the story warm beside the steady flame.",
		"remind": "Flint mends glass in the artisan ward. A flask of lodge tea for tale evenings at the bench, if late menders would welcome it beside the greeting cards.",
		"target_line": "Myrtle sends tea for my bench? Gladly. A mended pane makes the warmest window, and a warm cup beside it makes the warmth last. Sapphira's painted lamp can keep the flask company.",
		"done": "The tea flask waits at the glass bench under the painted lamp, poured before every tale's ending. The bench flame burned steady and warm, and Chorlings come and go as they please.",
		"material": "stew", "count": 1, "coins": 520,
	},
	"yarrow_conservatory_greeting_cards": {
		"giver": "lebellia-yarrow", "target": "lebellia-roselle",
		"after": "yarrow_glass_bench_greeting_cards",
		"name": "Greeting Cards for the Conservatory",
		"ask": "Late menders are welcomed by name at the glass bench now, so carry the welcome nine wards on: ask Roselle whether the Orchid Conservatory would keep greeting cards for visitors from all three kingdoms, learned properly, beside the fern corner road chart.",
		"remind": "Roselle keeps the Orchid Conservatory in the garden ward. Greeting cards for visitors of three kingdoms, if the conservatory would welcome them beside Sapphira's glowing labels.",
		"target_line": "Yarrow sends greetings for my conservatory? Gladly. A garden for every branch, and a kind hello in home's own words for every visitor who arrives carrying something heavy. The cards go beside the crate benches.",
		"done": "The greeting cards wait among the ferns beside the road chart, and visitors are welcomed kindly before they speak. The conservatory glass glows soft warm gold long after the ward bells.",
		"material": "wickthread", "count": 2, "coins": 525,
	},
	"cask_post_counter_crates": {
		"giver": "lebellia-cask", "target": "lebellia-swift",
		"after": "cask_conservatory_crate_bench",
		"name": "Crates for the Post Counter",
		"ask": "Petitioners draft easier on the conservatory crate benches now, so my yard can spare one more kindness nine wards on: ask Swift whether low crates beside the Wayfarer Post counter would serve, so letter-writers can rest their parcels while they seal the hard ones.",
		"remind": "Swift weighs parcels at the Wayfarer Post in the transit ward. Low crates beside the counter, for letter-writers' parcels, if the post would welcome them near the road-notes board.",
		"target_line": "Cask offers crates for my counter? Gladly. Letters travel farther than their writers sometimes can, and nobody should have to hold a parcel while sealing a hard one. Roselle's orchid can watch over them.",
		"done": "The crates tuck beside the post counter near the little bell, parcels resting easy while hard letters seal. Swift keeps the counter lantern lit until the last name, and the last tale, is home.",
		"material": "kite_silk", "count": 2, "coins": 530,
	},
	"rime_terrace_road_chart": {
		"giver": "lebellia-rime", "target": "lebellia-myrtle",
		"after": "rime_post_counter_chart",
		"name": "A Road Chart for the Tea Terrace",
		"ask": "Letter-writers read kind roads at the post counter now, so carry the next chart nine wards on: ask Myrtle whether the Guest Tea Terrace would hang a small road chart beside the margin book, so guests too wrung out for questions can see the kind ways home.",
		"remind": "Myrtle keeps the Guest Tea Terrace in the lodge ward. A small road chart beside the margin book, honest blanks and all, if the terrace would welcome it near the extra cup.",
		"target_line": "Rime sends a chart for my terrace? Gladly. There is always another cup, and a kind road home drawn beside it asks nothing of anybody. Sapphira's margin book can keep it company, and so can Roselle's fern.",
		"done": "The road chart hangs beside the margin book and the extra cup, blanks and all, and no guest's honest question was hurried. The terrace lanterns stay warm until every guest has landed.",
		"material": "feather", "count": 3, "coins": 535,
	},
	"bramblette_pavilion_tale": {
		"giver": "lebellia-bramblette", "target": "lebellia-yarrow",
		"after": "bramblette_terrace_tale",
		"name": "A Tale on the Pavilion Steps",
		"ask": "Guests rest easier after the terrace tale now, so close the ring kindly nine wards on: ask Yarrow whether one short tale may be told on the Charter Pavilion steps each week, beside the seed bowl, for envoys who arrived carrying hard news.",
		"remind": "Yarrow learns greetings at the Charter Pavilion in the embassy ward. One short tale a week on the steps, beside the seed bowl, if the pavilion would welcome a story with its greetings.",
		"target_line": "Bramblette offers tales for our steps? Gladly. Every kingdom has its own greeting, and a tale told kindly may be the gentlest of them all. Roselle's orchid and the greeting cup can listen too.",
		"done": "A short tale is told on the pavilion steps each week now, ending always in the pavilion lanterns' warm light. The lanterns answered the terrace light all evening.",
		"material": "lantern_amber", "count": 2, "coins": 540,
	},
	"ilex_scout_petition_margin": {
		"giver": "lebellia-ilex", "target": "lebellia-rime",
		"after": "ilex_freight_petition_box",
		"name": "A Margin for the Scout Chart",
		"ask": "Cask has the freight box, so carry this ten wards onward: ask Rime at the watch whether tonight's scout chart may carry a small petition margin, where a tired scout can write what the road actually asked of them.",
		"remind": "Rime keeps the scout charts in the watch ward. A petition margin on tonight's chart, for what the road asked, whenever you pass.",
		"target_line": "Ilex sends a margin for my chart? Gladly. A scout's own words belong beside the route, and nobody reads a road truer than the feet that walked it home.",
		"done": "The margin sits wide and kind beside the route, already holding one honest line about a gate left open for a neighbour. The watch lamp burns warm over the chart table tonight.",
		"material": "wickthread", "count": 2, "coins": 545,
	},
	"sapphira_story_circle_margin": {
		"giver": "lebellia-sapphira", "target": "lebellia-bramblette",
		"after": "sapphira_chart_margin_lamps",
		"name": "A Painted Margin for the Story Circle",
		"ask": "Rime has her margin lamps, so one page homeward round the ring: ask Bramblette at the commons story circle whether a painted margin would serve the tale book, so listeners can doodle the parts they loved best.",
		"remind": "Bramblette keeps the story circle in the commons ward. A painted margin for the tale book, for listeners' doodles, whenever you pass.",
		"target_line": "Sapphira paints for my tale book? Gladly. A story grows kinder every time a listener adds their own small lamp in the margin beside it.",
		"done": "The margin blooms with tiny lamps and one brave doodled orchid, and the circle read slower tonight to admire both. The commons lanterns glowed warm until the last tale went home.",
		"material": "feather", "count": 3, "coins": 550,
	},
	"tern_dispatch_lesson_page": {
		"giver": "lebellia-tern", "target": "lebellia-ilex",
		"after": "tern_story_bench_tale",
		"name": "A Lesson Page for the Dispatch Table",
		"ask": "Bramblette has her bench tale, so carry the lesson onward: ask Ilex at the dispatch table whether the apprentices may pin one practice page beside the petitions, learning clear handwriting from real neighbours' words.",
		"remind": "Ilex keeps the dispatch table in the crown ward. One apprentice practice page beside the petitions, if the table can spare the corner.",
		"target_line": "Tern's apprentices at my table? Gladly. Clear writing is a kindness anyone can learn, and petitions deserve readers who practise being careful with words.",
		"done": "The practice page hangs by the dispatch lantern, margins filling with steady copies of kind sentences. Ilex left the lamp lit until the last apprentice's handwriting came home straight.",
		"material": "mist", "count": 3, "coins": 555,
	},
	"anise_illuminators_seed_labels": {
		"giver": "lebellia-anise", "target": "lebellia-sapphira",
		"after": "anise_dispatch_seed_bowl",
		"name": "Seed Labels from the Illuminators' Desk",
		"ask": "Ilex has his seed bowl, so ask the other desk kindly: whether Sapphira at the Illuminators' Desk would paint three seed labels for the stall, so late gardeners can tell the patient seeds from the eager ones by lamplight.",
		"remind": "Sapphira illuminates margins in the archive ward. Three painted seed labels for the stall, patient seeds marked kindly, whenever you pass.",
		"target_line": "Anise wants labels? Gladly. A seed packet is a small book about waiting, and every book deserves a beautiful first page for its reader.",
		"done": "The labels glow soft gold over the seed trays, patient and eager sorted at a glance. Anise kept the stall lamp warm for late gardeners reading their way home.",
		"material": "lantern_amber", "count": 2, "coins": 560,
	},
	"flint_apprentice_bench_bell": {
		"giver": "lebellia-flint", "target": "lebellia-tern",
		"after": "flint_archive_lamp_shade",
		"name": "A Small Bell for the Apprentice Bench",
		"ask": "Sapphira has her lamp shade, so carry this to the guild ward: ask Tern whether a small bench bell would serve the apprentices, rung once when a lesson lands and once when somebody needs a hand, both kindly.",
		"remind": "Tern keeps the apprentice bench in the guild ward. A small bench bell for lessons landed and hands needed, whenever your road passes.",
		"target_line": "Flint sends a bench bell? Gladly. Asking for a hand should sound as welcome as finishing, and now both will ring the same warm note here.",
		"done": "The little bell hangs by the bench in the lamplight, rung twice before supper and answered kindly both times. Tern left the assembly lamp burning warm for the last apprentice home.",
		"material": "kite_silk", "count": 2, "coins": 565,
	},
	"roselle_seed_stall_orchid": {
		"giver": "lebellia-roselle", "target": "lebellia-anise",
		"after": "roselle_bench_fern",
		"name": "An Orchid for the Seed Stall",
		"ask": "Tern has his bench fern, so one bloom to the market: ask Anise whether the seed stall would like a small orchid by the trays, so customers choosing patient seeds have something patient already blooming to learn from.",
		"remind": "Anise keeps the Spice and Seed Stall in the market ward. A small orchid by the seed trays, blooming patiently, whenever you pass the stall.",
		"target_line": "Roselle's orchid for my stall? Gladly. Seeds and orchids agree about waiting, and the stall lamp will keep them both company through the cold evenings.",
		"done": "The orchid sits among the trays in the warm stall light, blooming at exactly its own pace. Anise watered it last, and the market ward glowed a little kinder home.",
		"material": "stew", "count": 1, "coins": 570,
	},
	"swift_glass_bench_parcel_shelf": {
		"giver": "lebellia-swift", "target": "lebellia-flint",
		"after": "swift_seed_stall_parcel_shelf",
		"name": "A Parcel Shelf for the Glass Bench",
		"ask": "Anise has her parcel shelf, so one more shelf kindly: ask Flint at the Brass and Glass Bench whether a courier parcel shelf would serve by the door, so deliveries wait clear of the glass and nobody's parcel learns about gravity.",
		"remind": "Flint mends glass in the artisan ward. A parcel shelf by the bench door, clear of the glass, whenever your road passes the bench.",
		"target_line": "Swift thinks of my door? Gladly. Parcels and panes both travel better unhurried, and a shelf of their own keeps every delivery safe and warm.",
		"done": "The shelf stands by the bench door in the evening light, parcels resting clear of every pane. Swift chalked the courier hours beside it and left the post lantern lit home.",
		"material": "wickthread", "count": 2, "coins": 575,
	},
	"myrtle_conservatory_tea_tray": {
		"giver": "lebellia-myrtle", "target": "lebellia-roselle",
		"after": "myrtle_glass_bench_tea",
		"name": "A Tea Tray for the Conservatory",
		"ask": "Flint has his tea, so carry the tray to the garden ward: ask Roselle whether the Orchid Conservatory would like a lodge tea tray for cold evenings, so whoever waters the ferns late can warm their hands between rows.",
		"remind": "Roselle keeps the Orchid Conservatory in the garden ward. A tea tray for cold-evening watering, warm hands between rows, whenever you pass.",
		"target_line": "Myrtle's tray for my ferns? Gladly. The Chorlings nap in the warm shade and the waterers deserve the same kindness, one cup at a time.",
		"done": "The tray rests by the fern corner in the conservatory glow, cups steaming gently among the orchids. Myrtle left the lodge terrace lamp warm for whoever comes home late.",
		"material": "kite_silk", "count": 2, "coins": 580,
	},
	"yarrow_post_yard_greetings": {
		"giver": "lebellia-yarrow", "target": "lebellia-swift",
		"after": "yarrow_conservatory_greeting_cards",
		"name": "Greeting Cards for the Post Yard",
		"ask": "Roselle has her greeting cards, so carry the greetings onward: ask Swift at the post yard whether a small bundle of embassy greeting cards would serve the couriers, for parcels that arrive needing one kind sentence to go with them.",
		"remind": "Swift keeps the post yard in the transit ward. Embassy greeting cards for couriers' parcels, one kind sentence each, whenever you pass.",
		"target_line": "Yarrow's cards for my couriers? Gladly. A parcel with a kind sentence travels twice as warm, and every road home deserves a greeting on it.",
		"done": "The cards sit by the parcel shelf under the post lantern, already three sentences kinder than this morning. Swift left the yard lamp lit for the last courier home.",
		"material": "feather", "count": 3, "coins": 585,
	},
	"cask_lodge_terrace_crates": {
		"giver": "lebellia-cask", "target": "lebellia-myrtle",
		"after": "cask_post_counter_crates",
		"name": "Terrace Crates for the Lodge",
		"ask": "Swift has his counter crates, so one stack to the lodge ward: ask Myrtle whether two sound freight crates would serve as terrace planters, so lodge guests can sit among herbs while their tea cools to drinking warmth.",
		"remind": "Myrtle keeps the lodge terrace in the lodge ward. Two freight crates as herb planters by the tea tables, whenever your road passes.",
		"target_line": "Cask sends planters? Gladly. Herbs by the tea tables and guests among the green — the terrace will smell like somebody thought of us kindly.",
		"done": "The crates hold herbs along the terrace rail in the warm evening light, tea steam curling through the leaves. Cask chalked the lodge's name on both and left a lantern by the gate.",
		"material": "lantern_amber", "count": 2, "coins": 590,
	},
	"rime_pavilion_road_chart": {
		"giver": "lebellia-rime", "target": "lebellia-yarrow",
		"after": "rime_terrace_road_chart",
		"name": "A Road Chart for the Pavilion",
		"ask": "Myrtle has her terrace chart, so carry the road onward: ask Yarrow at the embassy pavilion whether a scout road chart would serve the greeting desk, so arriving guests can see which roads were kind this week before they choose one.",
		"remind": "Yarrow keeps the embassy pavilion greetings. A scout road chart for the greeting desk, kind roads marked, whenever your road passes.",
		"target_line": "Rime's chart for my desk? Gladly. A guest greeted with an honest road is halfway home already, and the pavilion lamp will light the choosing.",
		"done": "The chart hangs by the greeting desk in warm lamplight, kind roads pencilled a little darker than the rest. Rime left the watch lamp steady for every scout still out.",
		"material": "mist", "count": 3, "coins": 595,
	},
	"bramblette_freight_tale_crate": {
		"giver": "lebellia-bramblette", "target": "lebellia-cask",
		"after": "bramblette_pavilion_tale",
		"name": "A Tale Crate for the Freight Yard",
		"ask": "Yarrow has her pavilion tale, so carry one story to the exchange: ask Cask whether a small tale crate would serve the freight yard, holding one short story for every loader's break, so heavy work gets a light page beside it.",
		"remind": "Cask keeps the freight yard in the exchange ward. A tale crate for loaders' breaks, one short story each, whenever your road passes.",
		"target_line": "Bramblette's stories for my loaders? Gladly. A crate that carries tales weighs nothing and rests everybody, and the yard lamp will guard the reading.",
		"done": "The tale crate sits by the loading bench in the lantern glow, first story already dog-eared with love. Bramblette left the story circle lamp warm for whoever tells the next one home.",
		"material": "stew", "count": 1, "coins": 600,
	},
	# Eleventh asks (story wave 2026-12-19 10:30): chain-gated on
	# the giver's own tenth errand, each carrying a kindness eleven
	# wards onward — one ward back around the ring, the final
	# offset, so every resident has now reached every other ward.
	"ilex_story_circle_petition_tale": {
		"giver": "lebellia-ilex", "target": "lebellia-bramblette",
		"after": "ilex_scout_petition_margin",
		"name": "A Petition Tale for the Story Circle",
		"ask": "Rime has her petition margin, so carry this one ward back to close the ring: ask Bramblette whether the story circle would hear one petition read as a tale each week, so the city learns its neighbours' asks by lamplight and kindness.",
		"remind": "Bramblette hosts the story circle in the commons ward. One petition read as a tale each week, heard kindly, whenever your road passes the circle.",
		"target_line": "Ilex sends a petition to be told as a tale? Gladly. A neighbour asking to be heard is already a story, and this circle thanks every teller before it ever answers.",
		"done": "The first petition-tale was heard all the way to its hopeful ending, and nobody corrected a word of it. The circle lanterns stayed warm until the last listener wandered home.",
		"material": "lantern_amber", "count": 2, "coins": 605,
	},
	"sapphira_dispatch_margin_lamp": {
		"giver": "lebellia-sapphira", "target": "lebellia-ilex",
		"after": "sapphira_story_circle_margin",
		"name": "A Margin Lamp for the Dispatch Book",
		"ask": "Bramblette's tale book has its painted margin, so one page back around the ring: ask Ilex whether a small gold lamp may be painted in the dispatch book's margin, so whoever opens it late finds the kindest petitions first.",
		"remind": "Ilex keeps the dispatch table in the crown ward. A small gold lamp in the dispatch book's margin, for late readers, whenever you pass the table.",
		"target_line": "Sapphira paints for my dispatch book? Gladly. The plainest petition deserves the brightest margin, and a lamp beside the kind ones will light the whole page home.",
		"done": "The little lamp glows in the dispatch margin, and the evening petitions were read in its warm light, kindest first and every one of them heard before the bells.",
		"material": "wickthread", "count": 2, "coins": 610,
	},
	"tern_illuminators_bench_page": {
		"giver": "lebellia-tern", "target": "lebellia-sapphira",
		"after": "tern_dispatch_lesson_page",
		"name": "A Bench Page for the Illuminators",
		"ask": "Ilex has his lesson page, so carry the apprentices' thanks one ward back: ask Sapphira whether the Illuminators' Desk would accept a practice page from the bench, wide margins and all, painted round with everything the apprentices learned this season.",
		"remind": "Sapphira illuminates margins in the archive ward. A bench practice page for the desk, margins full of learning, whenever your road passes.",
		"target_line": "Tern's apprentices send me a page? Gladly. I never paint over a disagreement, only around it, and a page full of small lessons deserves the warmest lamp in the margin.",
		"done": "The practice page hangs by the Illuminators' Desk in the archive lamp's warm light, knots and stitches and one careful bell-tone glowing gold at the edges.",
		"material": "feather", "count": 3, "coins": 615,
	},
	"anise_bench_seed_lesson": {
		"giver": "lebellia-anise", "target": "lebellia-tern",
		"after": "anise_illuminators_seed_labels",
		"name": "Seed Packets for the Lesson Bench",
		"ask": "Sapphira's labels sort my patient seeds kindly, so carry a basket one ward back: ask Tern whether the lesson bench would like labelled seed packets for every apprentice, so each of them keeps one patient thing growing beside their work.",
		"remind": "Tern keeps the apprentice bench in the guild ward. Labelled seed packets for every apprentice, patient seeds marked kindly, whenever you pass the bench.",
		"target_line": "Anise sends seeds for my apprentices? Gladly. One small thing before supper, and a seed growing beside the work teaches patience better than any lecture I own.",
		"done": "Every apprentice keeps a labelled packet by their tools now, seedlings leaning toward the bench lamp's warm light. Chorlings nap in the soil trays and wander off whenever they please.",
		"material": "mist", "count": 3, "coins": 620,
	},
	"flint_stall_counter_bell": {
		"giver": "lebellia-flint", "target": "lebellia-anise",
		"after": "flint_apprentice_bench_bell",
		"name": "A Counter Bell for the Seed Stall",
		"ask": "Tern's bench bell rings kindly both ways, so carry its twin one ward back: ask Anise whether a small counter bell would serve the seed stall, so gardeners with full baskets can summon a hand without setting anything down.",
		"remind": "Anise keeps the Spice and Seed Stall in the market ward. A small counter bell for full-basket gardeners, rung gently, whenever your road passes the stall.",
		"target_line": "Flint sends a bell for my stall? Gladly. Sort seeds by what they need to grow, and sort neighbours by what they need to carry — this bell asks for help without dropping either.",
		"done": "The little bell sits by the seed trays in the stall lamp's warm light, rung twice before dusk and answered kindly both times, baskets never set down.",
		"material": "kite_silk", "count": 2, "coins": 625,
	},
	"roselle_glass_bench_orchid": {
		"giver": "lebellia-roselle", "target": "lebellia-flint",
		"after": "roselle_seed_stall_orchid",
		"name": "An Orchid for the Glass Bench",
		"ask": "Anise's stall orchid blooms at its own pace, so carry one bloom back around the ring: ask Flint whether the Brass and Glass Bench would like a small orchid by the window, so steady flames and patient flowers can keep each other company.",
		"remind": "Flint mends glass in the artisan ward. A small orchid for the bench window, blooming patiently beside the flame, whenever your road passes the bench.",
		"target_line": "Roselle's orchid for my bench? Gladly. Glass mends slowly and orchids bloom slowly, and a warm window is the kindest place in the ward for both of them.",
		"done": "The orchid sits in the bench window, petals lit warm gold by the steady flame. Flint waters it last each evening and leaves the bench lamp glowing for late menders.",
		"material": "stew", "count": 1, "coins": 630,
	},
	"swift_conservatory_parcel_shelf": {
		"giver": "lebellia-swift", "target": "lebellia-roselle",
		"after": "swift_glass_bench_parcel_shelf",
		"name": "A Parcel Shelf for the Conservatory Door",
		"ask": "Flint has his parcel shelf clear of the glass, so one more shelf back around the ring: ask Roselle whether a courier shelf would serve by the conservatory door, so seed parcels wait in the shade and never among the orchids.",
		"remind": "Roselle keeps the Orchid Conservatory in the garden ward. A courier parcel shelf by the door, shaded and clear of the orchids, whenever you pass.",
		"target_line": "Swift thinks of my doorway? Gladly. Parcels and orchids both travel better unhurried, and a shelf in the warm shade keeps every delivery and every petal safe.",
		"done": "The shelf stands by the conservatory door in the soft evening light, parcels resting clear of every fern. Swift chalked the courier hours beside it and left a lantern by the path home.",
		"material": "wickthread", "count": 2, "coins": 635,
	},
	"myrtle_post_counter_tea": {
		"giver": "lebellia-myrtle", "target": "lebellia-swift",
		"after": "myrtle_conservatory_tea_tray",
		"name": "Tea for the Post Counter",
		"ask": "Roselle has her tea tray among the ferns, so carry the kettle one ward back: ask Swift whether the post counter would like a small flask of lodge tea each evening, for letter-writers sealing the hard ones beside the orchid.",
		"remind": "Swift weighs parcels at the Wayfarer Post in the transit ward. A flask of lodge tea for the counter each evening, warm for hard letters, whenever you pass.",
		"target_line": "Myrtle sends tea for my counter? Gladly. Letters travel farther than their writers sometimes can, and a warm cup helps the sealing hand stay steady and kind.",
		"done": "The tea flask waits by the counter orchid under the post lantern's warm light, and more than one hard letter was sealed easier beside it tonight.",
		"material": "kite_silk", "count": 2, "coins": 640,
	},
	"yarrow_terrace_greeting_cup": {
		"giver": "lebellia-yarrow", "target": "lebellia-myrtle",
		"after": "yarrow_post_yard_greetings",
		"name": "A Greeting Cup for the Terrace Door",
		"ask": "Swift's couriers carry their greeting cards kindly, so bring one greeting back around the ring: ask Myrtle whether the tea terrace would keep an embassy greeting cup by its door, so arriving guests are welcomed in their own words before the tea.",
		"remind": "Myrtle keeps the Guest Tea Terrace in the lodge ward. An embassy greeting cup by the terrace door, welcome in their own words, whenever you pass.",
		"target_line": "Yarrow's greeting cup for my door? Gladly. There is always another cup, and one that says welcome properly makes the whole terrace warmer for whoever lands here.",
		"done": "The greeting cup waits by the terrace door in the lanterns' warm light, and tonight's guest was welcomed in their own words before the kettle even sang.",
		"material": "feather", "count": 3, "coins": 645,
	},
	"cask_pavilion_freight_greeting": {
		"giver": "lebellia-cask", "target": "lebellia-yarrow",
		"after": "cask_lodge_terrace_crates",
		"name": "A Freight Greeting for the Pavilion",
		"ask": "Myrtle's terrace crates hold their herbs kindly, so carry one greeting back around the ring: ask Yarrow whether the pavilion would learn the freight yard's crate-tap greeting properly, for drivers who arrive at the embassy steps with their hands full.",
		"remind": "Yarrow learns greetings at the Charter Pavilion in the embassy ward. The crate-tap greeting, learned properly for full-handed drivers, whenever you pass.",
		"target_line": "Cask teaches us the crate-tap? Gladly. Every kingdom has its own greeting, and one that honours full hands may be the most honest of them all.",
		"done": "The pavilion greets drivers with a crate-tap and their name said plainly now, under the pavilion lanterns' warm light, and no load is juggled in the dark.",
		"material": "lantern_amber", "count": 2, "coins": 650,
	},
	"rime_freight_road_chart": {
		"giver": "lebellia-rime", "target": "lebellia-cask",
		"after": "rime_pavilion_road_chart",
		"name": "A Road Chart for the Freight Yard",
		"ask": "Yarrow's greeting desk has its road chart, so carry one chart back around the ring: ask Cask whether the freight yard would like a scout road chart by the gate, so drivers can see which roads were kind this week before they load.",
		"remind": "Cask counts crates in the exchange ward. A scout road chart by the freight gate, kind roads marked plainly, whenever your road passes the yard.",
		"target_line": "Rime's chart for my gate? Gladly. Count the crates twice and choose the road once, kindly — my drivers will read the warm pencil marks before they load a single box.",
		"done": "The chart hangs by the freight gate in the yard lamp's warm light, kind roads pencilled darker than the rest, and the first cart chose the gentle way home.",
		"material": "mist", "count": 3, "coins": 655,
	},
	"bramblette_watch_tale_chart": {
		"giver": "lebellia-bramblette", "target": "lebellia-rime",
		"after": "bramblette_freight_tale_crate",
		"name": "A Tale for the Watch Chart Table",
		"ask": "Cask's loaders have their tale crate, so close the ring one ward back: ask Rime whether one short tale may be told at the chart table each week, beside the honest empty spots, for scouts home from roads nobody has walked yet.",
		"remind": "Rime keeps the Frontier Chart Desk in the watch ward. One short tale a week at the chart table, blanks and all, whenever your road passes the desk.",
		"target_line": "Bramblette offers tales for my chart table? Gladly. An empty spot is a question, and a tale told beside it keeps the question warm until the road answers in its own time.",
		"done": "A short tale is told at the chart table each week now, ending always in the watch lamp's warm light, and no scout's honest blank was ever hurried or corrected.",
		"material": "stew", "count": 1, "coins": 660,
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

## The giver's current errand: their first unfinished one, so a
## completed ask gives way to the next chain-gated ask.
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
	# After-gate: the errand opens only once the giver's oral history
	# has been recorded by an earlier conversation.
	if not QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	# Chain-gate (second through eleventh asks): the giver's own previous
	# errand must be complete before their next ask opens.
	var after := str(QUESTS[quest_id].get("after", ""))
	if after != "" and not done_key(after) in chests:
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
