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

## After-gated follow-ups: giver/target are VOICES ids, three
## errands per ward resident (first ring to the next ward, second
## asks two wards onward, third asks three wards onward), each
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
	# Chain-gate (second/third asks): the giver's own previous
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
