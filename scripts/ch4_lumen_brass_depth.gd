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
##
## Wave 10 (Ch IV second asks): every Lumenwater/Brass Archive
## resident now gives a second errand too, chain-gated ("after")
## on completing their own first errand and carrying the kindness
## to a new cross-region pairing. Still flags.chests keys only;
## no new voices, so lore.gd is untouched.
##
## Wave 13 (Ch IV third asks): every Lumenwater/Brass Archive
## resident now gives a third errand too, chain-gated ("after") on
## completing their own second errand and carrying the kindness to
## another new cross-region pairing. Still flags.chests keys only.
##
## Wave 20 (Ch IV fourth asks): a fourth errand per resident,
## chain-gated on their own third, completing the cross-region
## rotation -- every resident has now carried a kindness to
## every neighbour across the water/brass divide. Still
## flags.chests keys only; no new voices.
##
## Wave 24 (Ch IV fifth asks): a fifth errand per resident,
## chain-gated on their own fourth. Four rounds completed the
## cross-region rotation, so the fifth round passes kindness
## onward home-side, to a same-shore neighbour no earlier round
## used. Still flags.chests keys only; no new voices.
## Wave 25 (sixth asks): every resident gives a sixth errand,
## chain-gated on their own fifth, to a pairing no earlier
## round used for that giver. Still flags.chests keys only;
## no mystery answered.

## Seventh asks (2026-12-19): every Lumenwater/Brass Archive
## resident gives a seventh errand, chain-gated on their own
## sixth. Six rounds left each giver exactly one neighbour
## never sent to, so the seventh pairing is forced by the
## audit: the last door on each shore. Still flags.chests
## keys only; no mystery answered.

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

## After-gated follow-ups: giver/target are VOICES ids, four
## errands per resident (first ring, second, third, fourth asks), each crossing
## between Lumenwater and the Archive to a new pairing.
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
	# Second asks (wave 10): chain-gated on the giver's own first
	# errand, each carrying a kindness to a new cross-region pairing.
	"sella_spring_stone_for_bench": {
		"giver": "lumenwater-sella", "target": "brass-ansel",
		"after": "sella_jar_for_plates",
		"name": "A Spring Stone for the Bench",
		"ask": "Odette's plates were washed in clear spring water, so pass the kindness on: ask Ansel at the brass bench whether a smooth spring stone would serve as a steady weight for small mending work.",
		"remind": "Ansel mends brass in the Archive. A smooth spring stone as a bench weight, whenever your road crosses east in the lamplight.",
		"target_line": "Sella sends a spring stone? Gladly. A steady weight, a bent tooth coaxed true, and nothing hurried. Tell her the bench lamp thanks the spring.",
		"done": "The spring stone rests on Ansel's bench under warm lamplight, holding small work steady while the mending goes gently on.",
		"material": "mist", "count": 3, "coins": 120,
	},
	"odette_margin_cards_for_reeds": {
		"giver": "brass-odette", "target": "lumenwater-mab",
		"after": "odette_label_for_silt",
		"name": "Wide-Margin Cards for the Reed Beds",
		"ask": "Corin's jars wear their doubts proudly now, so one more kindness: ask Mab at the reed beds whether wide-margin cards would serve for noting which beds were cut high and when.",
		"remind": "Mab binds reeds at Lumenwater. Wide-margin cards for the cutting notes, if her bundles would welcome them by lantern light.",
		"target_line": "Odette's cards for my reed beds? Gladly. Cut high, note it plainly, and leave a margin for what the bed decides by spring. Tell her thanks.",
		"done": "The cards hang by the reed bundles in the warm evening glow, each bed's story written kindly and nothing cut low for it.",
		"material": "wickthread", "count": 2, "coins": 120,
	},
	"corin_silt_reading_for_index": {
		"giver": "lumenwater-corin", "target": "brass-willa",
		"after": "corin_coil_for_bench",
		"name": "A Silt Reading for the Index",
		"ask": "Ansel's lantern burns steady on its found coil, so carry this onward: ask Willa at the index desk whether one silt reading, doubts and all, may keep a card among the archive questions.",
		"remind": "Willa keeps the Archive index. A card for one honest silt reading, doubts included, whenever you cross east toward the desk lamp.",
		"target_line": "Corin's reading in my index? Gladly. Where it was last seen, what it claimed, and a wide margin for where it wanders next. Tell him yes.",
		"done": "The reading card rests in the index drawer under warm lamplight, its doubts written as carefully as its depths, and nothing hurried.",
		"material": "lantern_amber", "count": 2, "coins": 125,
	},
	"ansel_hinge_for_wheel": {
		"giver": "brass-ansel", "target": "lumenwater-tobin",
		"after": "ansel_clasp_for_reeds",
		"name": "A Quiet Hinge for the Wheel Shed",
		"ask": "Mab's wide clasp holds her bundles neat, so here is the next kindness: ask Tobin at the waterwheel whether a mended hinge would quiet the wheel-shed door on windy evenings.",
		"remind": "Tobin tends the Lumenwater wheel. A mended hinge for the shed door, made slowly and fitted kindly, whenever you cross west.",
		"target_line": "Ansel offers a hinge? The door has been announcing itself all season. Fit it quiet, tell him, and the wheel can keep its own counsel.",
		"done": "The shed door swings without a squeak now, and Tobin's lantern glows warm through the evening while the wheel turns at the water's pace.",
		"material": "feather", "count": 3, "coins": 125,
	},
	"mab_reed_shade_for_stacks": {
		"giver": "lumenwater-mab", "target": "brass-hollis",
		"after": "mab_mat_for_index",
		"name": "A Reed Shade for the Stack Lantern",
		"ask": "Willa's cards rest easy on their reed mat, so pass the kindness on: ask Hollis among the stacks whether a woven reed shade would soften the stack lantern for late readers.",
		"remind": "Hollis keeps the Archive stacks and ladders. A woven reed shade for the stack lantern, cut high and bound kind, if it would serve.",
		"target_line": "Mab's shade for my lantern? Gladly. Dust the stacks, mind the ladders, and let the light fall soft. Tell her the last reader thanks her.",
		"done": "The reed shade softens the stack lantern's glow, and Hollis leaves it lit a little later, warm over the quiet shelves and ladders.",
		"material": "wickthread", "count": 2, "coins": 130,
	},
	"willa_card_for_spring_shelf": {
		"giver": "brass-willa", "target": "lumenwater-sella",
		"after": "willa_card_for_wheel",
		"name": "An Index Card for the Spring Shelf",
		"ask": "The wheel keeps its index card, last seen turning, so one more: tell Sella at the spring that the index now holds a card for the spring shelf too, cups and all, last seen waiting kindly.",
		"remind": "Sella tends the Lumenwater spring. Word that the index keeps a card for the spring shelf, cups included, whenever you cross west.",
		"target_line": "Willa indexed my shelf? Then two cups, clear water, and no ledger anywhere. Tell her the shelf glows warm at dusk, brass and water together.",
		"done": "Willa stamped the shelf card with the evening's date, and the spring shelf catches the last warm light for whoever arrives thirsty.",
		"material": "mist", "count": 3, "coins": 130,
	},
	"tobin_wheel_pegs_for_plates": {
		"giver": "lumenwater-tobin", "target": "brass-odette",
		"after": "tobin_oil_for_stacks",
		"name": "Wheel Pegs for the Plate Shelves",
		"ask": "Hollis climbs his ladders quiet now, so carry this onward: ask Odette at the Brass Archive whether spare wheel pegs, smooth and true, would serve as dividers between the plate stacks.",
		"remind": "Odette shelves the archive plates by the question they ask. Smooth wheel pegs as dividers, if the shelves would welcome them.",
		"target_line": "Tobin's pegs between my plates? Gladly. Every question keeps its own place, and nothing leans on its neighbour. Tell him the archive lamp approves.",
		"done": "The pegs stand between the plate stacks in warm lamplight, each question shelved kindly apart, and the wheel turns on across the road.",
		"material": "lantern_amber", "count": 2, "coins": 135,
	},
	"hollis_rung_for_silt_shelves": {
		"giver": "brass-hollis", "target": "lumenwater-corin",
		"after": "hollis_cup_for_spring",
		"name": "A Ladder Rung for the Silt Shelves",
		"ask": "Two cups wait on Sella's spring shelf now, so close the ring kindly: ask Corin at the silt shelves whether a spare ladder rung would serve as a riser, so the deep jars catch the light too.",
		"remind": "Corin jars the Lumenwater silt by depth. A spare ladder rung as a shelf riser, so every jar is seen, whenever you cross west.",
		"target_line": "Hollis sends a rung? Then the deepest jars rise into the lamplight and disagree where everyone can read them. Tell him the shelves glow thanks.",
		"done": "The deep jars stand raised in the warm shelf light now, readings and doubts side by side, and Corin reads late without stooping.",
		"material": "stew", "count": 1, "coins": 135,
	},
	# Third asks (wave 13): chain-gated on the giver's own second
	# errand, each carrying a kindness to a new cross-region pairing.
	"sella_shelf_card_for_index": {
		"giver": "lumenwater-sella", "target": "brass-willa",
		"after": "sella_spring_stone_for_bench",
		"name": "A Card for the Spring Shelf, Answered",
		"ask": "Ansel's bench stone holds small work steady under lamplight, so pass the kindness on: tell Willa at the index desk that the spring shelf card may note two cups, clear water, and room for a third whenever needed.",
		"remind": "Willa keeps the Archive index. Word that the spring shelf holds two cups and room for a third, whenever you cross east toward the desk lamp.",
		"target_line": "Sella answers her own index card? Gladly. Last seen waiting kindly, now last seen making room. Tell her the index glows warm for shelves that welcome strangers.",
		"done": "Willa amended the shelf card in her careful hand, and the spring shelf catches the last warm light for whoever arrives thirsty, third cup ready.",
		"material": "mist", "count": 3, "coins": 140,
	},
	"odette_card_for_wheel_shed": {
		"giver": "brass-odette", "target": "lumenwater-tobin",
		"after": "odette_margin_cards_for_reeds",
		"name": "A Card for the Wheel Shed",
		"ask": "Mab's reed beds wear their wide-margin cards proudly, so one more kindness: ask Tobin at the waterwheel whether a shelved-by-question card would serve the wheel shed, for tools that wander and return.",
		"remind": "Tobin tends the Lumenwater wheel. A wide-margin card for the wheel shed's wandering tools, if the shed would welcome it by lantern light.",
		"target_line": "Odette's card for my shed? Gladly. The wheel turns at the water's pace, and the tools may wander at theirs, so long as the card remembers where they were last seen.",
		"done": "The card hangs in the quiet-hinged shed, tools noted kindly and nothing hurried. Tobin's lantern glows warm through the evening while the wheel keeps its own counsel.",
		"material": "wickthread", "count": 2, "coins": 140,
	},
	"corin_reading_for_stacks": {
		"giver": "lumenwater-corin", "target": "brass-hollis",
		"after": "corin_silt_reading_for_index",
		"name": "A Reading for the Stacks",
		"ask": "My silt reading rests in Willa's index, doubts and all, so carry this onward: ask Hollis among the stacks whether one deep jar may winter on a low shelf, where late readers can meet it in the softened light.",
		"remind": "Hollis keeps the Archive stacks and ladders. A low shelf for one deep silt jar, if the stacks would welcome a jar among the plates.",
		"target_line": "Corin's jar in my stacks? Gladly. Dust the stacks, mind the ladders, and let the deep reading sit where the reed shade softens the lantern. Tell him yes.",
		"done": "The deep jar winters on a low stack shelf under warm lamplight, label honest and doubts included, and late readers pause there a moment longer in the warm glow.",
		"material": "lantern_amber", "count": 2, "coins": 145,
	},
	"ansel_cup_hook_for_spring": {
		"giver": "brass-ansel", "target": "lumenwater-sella",
		"after": "ansel_hinge_for_wheel",
		"name": "A Hook for the Third Cup",
		"ask": "Tobin's shed door swings without a squeak now, so here is the next mending: ask Sella at the spring whether a small brass hook would serve the spring shelf, ready for the third cup whenever a stranger arrives.",
		"remind": "Sella tends the Lumenwater spring. A small brass hook for the spring shelf's third cup, made slowly and fitted kindly, whenever you cross west.",
		"target_line": "Ansel offers a hook for the third cup? Gladly. Two cups, clear water, no ledger, and now a hook waiting for whoever the road brings next. Tell him the shelf glows thanks.",
		"done": "The brass hook waits on the spring shelf, third cup hanging ready in the warm dusk light, and the water runs clear for whoever arrives next.",
		"material": "feather", "count": 3, "coins": 145,
	},
	"mab_reed_mat_for_plates": {
		"giver": "lumenwater-mab", "target": "brass-odette",
		"after": "mab_reed_shade_for_stacks",
		"name": "A Reed Mat for the Plate Shelves",
		"ask": "Hollis reads late under the softened stack lantern now, so pass the kindness on: ask Odette at the Brass Archive whether a woven reed mat would serve under the plate stacks, cushioning questions against the shelf.",
		"remind": "Odette shelves the archive plates by the question they ask. A woven reed mat under the stacks, cut high and bound kind, if the shelves would welcome it.",
		"target_line": "Mab's mat for my plates? Gladly. Every question keeps its own place, and now rests softer for it. Tell her the archive lamp approves, pegs, mat and all.",
		"done": "The reed mat rests under the plate stacks in warm lamplight, each question shelved kindly apart, and nothing leans on its neighbour.",
		"material": "wickthread", "count": 2, "coins": 150,
	},
	"willa_card_for_silt_shelves": {
		"giver": "brass-willa", "target": "lumenwater-corin",
		"after": "willa_card_for_spring_shelf",
		"name": "A Card for the Silt Shelves",
		"ask": "The spring shelf card is stamped and waiting kindly, so one more: tell Corin at the silt shelves that the index now holds a card for the raised deep jars too, last seen disagreeing politely in the light.",
		"remind": "Corin jars the Lumenwater silt by depth. Word that the index keeps a card for the raised deep jars, doubts included, whenever you cross west.",
		"target_line": "Willa indexed my deep jars? Then let them disagree where everyone can read them, in the index as on the shelf. Tell her the shelves glow thanks, warm and honest.",
		"done": "Willa filed the deep-jar card beside the silt reading, and Corin's shelves catch the warm shelf light late, readings and doubts side by side.",
		"material": "mist", "count": 3, "coins": 150,
	},
	"tobin_pegs_for_bench": {
		"giver": "lumenwater-tobin", "target": "brass-ansel",
		"after": "tobin_wheel_pegs_for_plates",
		"name": "Wheel Pegs for the Brass Bench",
		"ask": "Odette's plates stand divided and kindly apart now, so carry this onward: ask Ansel at the brass bench whether spare wheel pegs would serve as rests for small work, beside Sella's spring stone.",
		"remind": "Ansel mends brass in the Archive. Smooth wheel pegs as rests for small work, beside the spring stone, whenever you cross east in the lamplight.",
		"target_line": "Tobin's pegs for my bench? Gladly. A steady stone, true pegs, and a bent tooth coaxed gentle. Tell him the bench lamp thanks the wheel, as it thanked the spring.",
		"done": "The pegs rest on Ansel's bench under warm lamplight, holding small work steady while the mending goes gently on and nothing is hurried.",
		"material": "lantern_amber", "count": 2, "coins": 155,
	},
	"hollis_rung_for_reed_beds": {
		"giver": "brass-hollis", "target": "lumenwater-mab",
		"after": "hollis_rung_for_silt_shelves",
		"name": "A Ladder Rung for the Reed Beds",
		"ask": "Corin's deep jars rise into the lamplight now, so close the ring kindly: ask Mab at the reed beds whether a spare ladder rung would serve as a step over the wettest bed, for careful feet at dusk.",
		"remind": "Mab binds reeds at Lumenwater. A spare ladder rung as a step over the wettest bed, if her bundles would welcome it by lantern light.",
		"target_line": "Hollis sends a rung for the beds? Gladly. Cut high, step careful, and leave the bed its margin to forgive us by spring. Tell him the reed shade glows thanks.",
		"done": "The rung steps over the wettest bed, catching warm evening light, and careful feet cross without borrowing trouble from the reeds.",
		"material": "stew", "count": 1, "coins": 155,
	},
	"sella_clear_cup_for_stacks": {
		"giver": "lumenwater-sella", "target": "brass-hollis",
		"after": "sella_shelf_card_for_index",
		"name": "Clear Water for the Stacks",
		"ask": "Willa's shelf card is filed, so one kindness across: tell Hollis the spring ran clear again, so the stack-dusting cloths can be rinsed without settling. Clear water, no ledger.",
		"remind": "Hollis keeps the plate stacks and minds the ladders. Word that the spring ran clear for rinsing the dusting cloths.",
		"target_line": "Sella's spring ran clear? Then the cloths rinse today and no warm plate gets shelved damp. Tell her the stack lamp thanks the water.",
		"done": "Hollis rinsed every dusting cloth and sent back a cup for the spring shelf. Sella filled it for whoever arrives thirsty after dark, under the spring lamp.",
		"material": "mist", "count": 3, "coins": 171,
	},
	"corin_doubt_label_for_plates": {
		"giver": "lumenwater-corin", "target": "brass-odette",
		"after": "corin_reading_for_stacks",
		"name": "A Doubt Label for the Plates",
		"ask": "The stacks have my reading, so carry one label back: ask Odette whether a silt label that admits doubt may shelve with the plates, reading and uncertainty in the same careful hand.",
		"remind": "Odette shelves the archive plates by the question they ask. A doubt-admitting silt label for the plate shelves.",
		"target_line": "Corin's label admits doubt? Then it shelves with the questions, where it belongs. Tell him the archive lamp thanks the silt shelves.",
		"done": "The doubt label shelves among the plates, neither tidied away. Corin jarred the day's silt by lamplight and labelled what he saw, not what he hoped.",
		"material": "mist", "count": 2, "coins": 165,
	},
	"mab_reed_for_the_bench": {
		"giver": "lumenwater-mab", "target": "brass-ansel",
		"after": "mab_reed_mat_for_plates",
		"name": "A Reed Mat for the Brass Bench",
		"ask": "The plates rest on reed now, so one mat more: ask Ansel whether a reed mat under the brass bench would catch the filings kindly, cut high so the bed forgives us.",
		"remind": "Ansel mends brass at the archive bench. A reed mat to catch the filings, if it would serve.",
		"target_line": "Mab's reed under my bench? Gladly — filings caught, floor forgiven, and a bent tooth still not a broken wheel. Tell her the bench lamp thanks the reed beds.",
		"done": "The reed mat lies under Ansel's bench, filings and all. Mab cut the next reeds high, and the bed glowed green in the evening light.",
		"material": "wickthread", "count": 3, "coins": 166,
	},
	"tobin_pegs_for_the_index": {
		"giver": "lumenwater-tobin", "target": "brass-willa",
		"after": "tobin_pegs_for_bench",
		"name": "Wheel Pegs for the Index Desk",
		"ask": "Ansel's bench has its pegs, so carry a set onward: ask Willa whether wheel pegs would serve as index markers, each peg where a card was last seen and free to wander.",
		"remind": "Willa keeps the archive index. Wheel pegs for index markers, if they would serve.",
		"target_line": "Tobin's pegs as markers? Gladly — the index says where things were last seen, and pegs are honest about standing still. Tell him the desk lamp thanks the wheel.",
		"done": "The pegs mark Willa's index rows in neat, unhurried order. Tobin oiled the wheel at dusk and listened to it turn at the water's pace, lamplit.",
		"material": "wickthread", "count": 2, "coins": 164,
	},
	"odette_cup_for_the_spring": {
		"giver": "brass-odette", "target": "lumenwater-sella",
		"after": "odette_card_for_wheel_shed",
		"name": "A Polished Cup for the Spring",
		"ask": "Tobin's shed has its card, so one kindness back to the water: tell Sella a polished plate-cup waits for the spring shelf, shelved by the question it asks — who is thirsty?",
		"remind": "Sella tends the Lumenwater spring. Word of a polished cup for the spring shelf.",
		"target_line": "Odette sends a cup that asks who is thirsty? Then it lives on the spring shelf, filled for the next arrival. Tell her the spring does not keep a ledger, and neither do I.",
		"done": "The polished cup sits on the spring shelf, catching lamplight. Sella filled it at dusk for whoever comes down the trail thirsty and tired.",
		"material": "mist", "count": 3, "coins": 169,
	},
	"ansel_clasp_for_silt_jars": {
		"giver": "brass-ansel", "target": "lumenwater-corin",
		"after": "ansel_cup_hook_for_spring",
		"name": "A Clasp for the Silt Jars",
		"ask": "Sella's cup hook is set, so one mending more: ask Corin whether brass clasps would hold the silt jar lids kindly, mended where worn and left where merely old.",
		"remind": "Corin jars the Lumenwater silt by depth. Brass clasps for the jar lids, if they would serve.",
		"target_line": "Ansel's clasps for my jars? Gladly — the jars disagree politely, and now their lids stay on while they do it. Tell him the silt-shelf lamp thanks the bench.",
		"done": "The clasps hold every jar lid snug, readings and doubts together. Ansel banked the bench lamp warm and left what was merely old exactly as it was.",
		"material": "lantern_amber", "count": 2, "coins": 167,
	},
	"willa_card_for_reed_beds": {
		"giver": "brass-willa", "target": "lumenwater-mab",
		"after": "willa_card_for_silt_shelves",
		"name": "An Index Card for the Reed Beds",
		"ask": "The silt shelves have their card, so one card more: ask Mab whether an index card for the reed beds would help, marking where each cutting was last seen and where the bed forgave it.",
		"remind": "Mab binds reeds at the Lumenwater beds. An index card for the cuttings, if it would serve.",
		"target_line": "Willa indexes my reed beds? Gladly — cut high, forgiven by spring, and now written down kindly. Tell her the reed-bed lantern thanks the index desk.",
		"done": "The card marks each cutting row in Willa's careful hand. Mab hung it by the beds where the evening light catches it, for the next binder.",
		"material": "wickthread", "count": 3, "coins": 165,
	},
	"hollis_rung_for_wheel_ladder": {
		"giver": "brass-hollis", "target": "lumenwater-tobin",
		"after": "hollis_rung_for_reed_beds",
		"name": "A Rung for the Wheel Ladder",
		"ask": "The reed beds have their rung, so one rung more: ask Tobin whether a stack-ladder rung would mend the wheel ladder, dusted first and never shelved warm.",
		"remind": "Tobin tends the Lumenwater waterwheel. A sound rung for the wheel ladder, if it would serve.",
		"target_line": "Hollis sends a rung? Gladly — the wheel turns at the water's pace, and now I climb to oil it just as unhurriedly. Tell him the wheel lamp thanks the stacks.",
		"done": "The rung sits sound in the wheel ladder. Hollis dusted the stacks by lamplight, minded the ladders, and shelved nothing warm.",
		"material": "lantern_amber", "count": 2, "coins": 168,
	},
	"sella_onward_corin_fifth": {
		"giver": "lumenwater-sella", "target": "lumenwater-corin",
		"after": "sella_clear_cup_for_stacks",
		"name": "Spring Water for Corin, Passed Onward",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Corin at the silt shelves: a cup of spring water, no ledger kept is theirs, with thanks and no hurry attached.",
		"remind": "Corin keeps the silt shelves. A cup of spring water, no ledger kept for them, whenever your road passes kindly.",
		"target_line": "Sella's gift, carried onward? Gladly. Tell Sella the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "The gift rests at the silt shelves in warm lamplight, received like it was always expected. Sella left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 172,
	},
	"corin_onward_mab_fifth": {
		"giver": "lumenwater-corin", "target": "lumenwater-mab",
		"after": "corin_doubt_label_for_plates",
		"name": "Silt Jar for Mab, Passed Onward",
		"ask": "One more kindness, to a door I have not sent you to before: ask Mab at the reed beds whether a jar of silt, labelled by what was seen would serve, from my hands to theirs by way of yours.",
		"remind": "Mab at the reed beds. Ask whether a jar of silt, labelled by what was seen would serve, whenever you pass.",
		"target_line": "From Corin, by your carrying? Then yes, gladly. Tell Corin thanks travels back the same road it came.",
		"done": "It serves, and then some: the reed beds looks kinder for it in the evening light, and Corin chalked the kindness done without keeping score.",
		"material": "feather", "count": 3, "coins": 173,
	},
	"mab_onward_tobin_fifth": {
		"giver": "lumenwater-mab", "target": "lumenwater-tobin",
		"after": "mab_reed_for_the_bench",
		"name": "Reed Bundle for Tobin, Passed Onward",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Tobin, who keeps the waterwheel, that a bundle of reeds cut high waits for them whenever the road is kind.",
		"remind": "Tobin keeps the waterwheel. Word that a bundle of reeds cut high waits, no hurry on it.",
		"target_line": "Mab thought of us? Then the day improves. Tell Mab the thanks here are warm and the bench is dry.",
		"done": "Word delivered and gift received at the waterwheel, both readings of the day kept side by side. Mab put the warm kettle on for whoever arrives next.",
		"material": "mist", "count": 2, "coins": 174,
	},
	"tobin_onward_sella_fifth": {
		"giver": "lumenwater-tobin", "target": "lumenwater-sella",
		"after": "tobin_pegs_for_the_index",
		"name": "Wheel Oil for Sella, Passed Onward",
		"ask": "Pass this onward for me: a twist of wheel oil, patiently warmed, for Sella at the Lumenwater spring. A kindness received is only finished when it is moving again.",
		"remind": "Sella at the Lumenwater spring. A twist of wheel oil, patiently warmed, passed onward whenever your road bends there.",
		"target_line": "Passed onward from Tobin? That is the best kind. Tell Tobin it landed soft and the lamp here answers theirs.",
		"done": "The kindness landed soft at the Lumenwater spring and is already being talked of as something to pass on. Tobin smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 175,
	},
	"odette_onward_ansel_fifth": {
		"giver": "brass-odette", "target": "brass-ansel",
		"after": "odette_cup_for_the_spring",
		"name": "Shelved Plate for Ansel, Passed Onward",
		"ask": "A new pairing, then, and a glad one: carry a shelved plate, filed by its question to Ansel at the brass mending bench, and tell them it comes with the whole road's thanks behind it.",
		"remind": "Ansel keeps the brass mending bench. A shelved plate, filed by its question for them, with the road's thanks.",
		"target_line": "For us, from Odette? Gladly, and tell Odette the thanks go back with interest paid in lamplight.",
		"done": "Received with interest at the brass mending bench: thanks, lamplight, and a promise to pass the next kindness on. Odette counts that a fair trade.",
		"material": "bark", "count": 2, "coins": 176,
	},
	"ansel_onward_willa_fifth": {
		"giver": "brass-ansel", "target": "brass-willa",
		"after": "ansel_clasp_for_silt_jars",
		"name": "Mended Cog for Willa, Passed Onward",
		"ask": "Do not let the kindness cool at my threshold. Ask Willa at the archive index desk to accept a mended cog tooth, worn made sound, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Willa at the archive index desk. Neighbour to neighbour: a mended cog tooth, worn made sound, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Ansel? Accepted with both hands. Tell Ansel our door answers theirs, always.",
		"done": "Accepted with both hands at the archive index desk, door answering door down the road. Ansel left the threshold lamp lit for the next arrival.",
		"material": "stew", "count": 1, "coins": 177,
	},
	"willa_onward_hollis_fifth": {
		"giver": "brass-willa", "target": "brass-hollis",
		"after": "willa_card_for_reed_beds",
		"name": "Index Card for Hollis, Passed Onward",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Hollis at the plate stacks: an index card for where things were last seen is theirs, with thanks and no hurry attached.",
		"remind": "Hollis keeps the plate stacks. An index card for where things were last seen for them, whenever your road passes kindly.",
		"target_line": "Willa's gift, carried onward? Gladly. Tell Willa the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "The gift rests at the plate stacks in warm lamplight, received like it was always expected. Willa left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 178,
	},
	"hollis_onward_odette_fifth": {
		"giver": "brass-hollis", "target": "brass-odette",
		"after": "hollis_rung_for_wheel_ladder",
		"name": "Stack Cloth for Odette, Passed Onward",
		"ask": "One more kindness, to a door I have not sent you to before: ask Odette at the plate archive shelves whether a dust cloth for the stack ladders would serve, from my hands to theirs by way of yours.",
		"remind": "Odette at the plate archive shelves. Ask whether a dust cloth for the stack ladders would serve, whenever you pass.",
		"target_line": "From Hollis, by your carrying? Then yes, gladly. Tell Hollis thanks travels back the same road it came.",
		"done": "It serves, and then some: the plate archive shelves looks kinder for it in the evening light, and Hollis chalked the kindness done without keeping score.",
		"material": "feather", "count": 3, "coins": 179,
	},
	"sella_onward_mab_sixth": {
		"giver": "lumenwater-sella", "target": "lumenwater-mab",
		"after": "sella_onward_corin_fifth",
		"name": "Spring Cup for Mab, Sixth Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Mab, who keeps the reed beds, that a cup from the spring, carried level waits for them whenever the road is kind.",
		"remind": "Mab keeps the reed beds. Word that a cup from the spring, carried level waits, no hurry on it.",
		"target_line": "Passed onward from Sella? That is the best kind. Tell Sella it landed soft and the lamp here answers theirs.",
		"done": "Word delivered and gift received at the reed beds, both readings of the day kept side by side. Sella put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "mist", "count": 2, "coins": 196,
	},
	"odette_onward_willa_sixth": {
		"giver": "brass-odette", "target": "brass-willa",
		"after": "odette_onward_ansel_fifth",
		"name": "Index Card for Willa, Sixth Ask",
		"ask": "Pass this onward for me: an index card, squared and unbent, for Willa at the archive index desk. A kindness received is only finished when it is moving again.",
		"remind": "Willa at the archive index desk. An index card, squared and unbent, passed onward whenever your road bends there.",
		"target_line": "For us, from Odette? Gladly, and tell Odette the thanks go back with interest paid in lamplight.",
		"done": "The kindness landed soft at the archive index desk and is already being talked of as something to pass on. Odette smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 197,
	},
	"corin_onward_tobin_sixth": {
		"giver": "lumenwater-corin", "target": "lumenwater-tobin",
		"after": "corin_onward_mab_fifth",
		"name": "Reed Tie for Tobin, Sixth Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask Tobin at the waterwheel to accept a reed tie, high-water strong, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Tobin at the waterwheel. Neighbour to neighbour: a reed tie, high-water strong, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Corin? Accepted with both hands. Tell Corin our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the waterwheel, door answering door down the road. Corin left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 198,
	},
	"ansel_onward_hollis_sixth": {
		"giver": "brass-ansel", "target": "brass-hollis",
		"after": "ansel_onward_willa_fifth",
		"name": "Brass Bench for Hollis, Sixth Ask",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Hollis at the plate stacks: a polishing cloth for the brass benches is theirs, with thanks and no hurry attached.",
		"remind": "Hollis keeps the plate stacks. A polishing cloth for the brass benches for them, whenever your road passes kindly.",
		"target_line": "Ansel's gift, carried onward? Gladly. Tell Ansel the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "Received with interest at the plate stacks: thanks, lamplight, and a promise to pass the next kindness on. Ansel counts that a fair trade.",
		"material": "stew", "count": 1, "coins": 199,
	},
	"mab_onward_sella_sixth": {
		"giver": "lumenwater-mab", "target": "lumenwater-sella",
		"after": "mab_onward_tobin_fifth",
		"name": "Silt Shelf for Sella, Sixth Ask",
		"ask": "One more kindness, then, and a glad one: carry a silt-shelf label in a careful hand to Sella at the Lumenwater spring, and tell them it comes with thanks and no hurry attached.",
		"remind": "Sella at the Lumenwater spring. A silt-shelf label in a careful hand for them, whenever your road passes kindly.",
		"target_line": "From Mab, by your carrying? Then yes, gladly. Tell Mab thanks travels back the same road it came, and the lamp here is lit for the walk home.",
		"done": "It rests at the Lumenwater spring in warm lamplight, received like it was always expected. Mab left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 200,
	},
	"willa_onward_odette_sixth": {
		"giver": "brass-willa", "target": "brass-odette",
		"after": "willa_onward_hollis_fifth",
		"name": "Plate Stack for Odette, Sixth Ask",
		"ask": "One more door I have not sent you to: ask Odette at the plate archive shelves whether a ribbon for the plate stacks would serve, from my hands to theirs by way of yours.",
		"remind": "Odette at the plate archive shelves. Ask whether a ribbon for the plate stacks would serve, whenever you pass.",
		"target_line": "Willa thought of us? Then the day improves. Tell Willa the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the plate archive shelves looks kinder for it in the evening light, and Willa chalked the kindness done without keeping score, under a steady lamp.",
		"material": "feather", "count": 3, "coins": 201,
	},
	"tobin_onward_corin_sixth": {
		"giver": "lumenwater-tobin", "target": "lumenwater-corin",
		"after": "tobin_onward_sella_fifth",
		"name": "Waterwheel for Corin, Sixth Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Corin, who keeps the silt shelves, that a spare pin for the waterwheel waits for them whenever the road is kind.",
		"remind": "Corin keeps the silt shelves. Word that a spare pin for the waterwheel waits, no hurry on it.",
		"target_line": "Passed onward from Tobin? That is the best kind. Tell Tobin it landed soft and the lamp here answers theirs.",
		"done": "Word delivered and gift received at the silt shelves, both readings of the day kept side by side. Tobin put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "mist", "count": 2, "coins": 202,
	},
	"hollis_onward_ansel_sixth": {
		"giver": "brass-hollis", "target": "brass-ansel",
		"after": "hollis_onward_odette_fifth",
		"name": "Index Desk for Ansel, Sixth Ask",
		"ask": "Pass this onward for me: a pencil worn to a kind point, for Ansel at the brass mending bench. A kindness received is only finished when it is moving again.",
		"remind": "Ansel at the brass mending bench. A pencil worn to a kind point, passed onward whenever your road bends there.",
		"target_line": "For us, from Hollis? Gladly, and tell Hollis the thanks go back with interest paid in lamplight.",
		"done": "The kindness landed soft at the brass mending bench and is already being talked of as something to pass on. Hollis smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 203,
	},
	"sella_onward_tobin_seventh": {
		"giver": "lumenwater-sella", "target": "lumenwater-tobin",
		"after": "sella_onward_mab_sixth",
		"name": "Spring Water for Tobin, Seventh Ask",
		"ask": "The last door on my shore I have not sent you to: tell Tobin the spring runs clear enough this week to rinse the waterwheel bearings, no grit, no ledger. The wheel turns at the water's pace; let it turn clean.",
		"remind": "Tobin tends the waterwheel at Lumenwater. Clear spring water for the bearings, whenever you pass the wheel.",
		"target_line": "Sella's clear water for my bearings? Gladly — the wheel will hum instead of grind. Tell Sella the wheelhouse lamp thanks the spring.",
		"done": "The bearings rinsed clean and the wheel turns smooth in the evening light, water over stone, lamp over both, neither hurried.",
		"material": "mist", "count": 3, "coins": 216,
	},
	"odette_onward_hollis_seventh": {
		"giver": "brass-odette", "target": "brass-hollis",
		"after": "odette_onward_willa_sixth",
		"name": "A Question Shelf for Hollis, Seventh Ask",
		"ask": "One neighbour across my own stacks remains: ask Hollis whether a low shelf near the ladders could hold the plates whose questions are still being asked, so nobody climbs for a maybe. Answers keep their shelf; maybes deserve one too.",
		"remind": "Hollis keeps the Archive stacks and minds the ladders. A low shelf for plates still asking, whenever you pass.",
		"target_line": "Odette wants a maybe-shelf by the ladders? Sensible and kind. Tell Odette no warm plate will ever rest there, and the stack lamp approves.",
		"done": "The low shelf holds the still-asking plates at ladder height, questions catching the warm lamplight, and nobody climbs for a maybe anymore.",
		"material": "lantern_amber", "count": 3, "coins": 217,
	},
	"corin_onward_sella_seventh": {
		"giver": "lumenwater-corin", "target": "lumenwater-sella",
		"after": "corin_onward_tobin_sixth",
		"name": "A Silt Reading for Sella, Seventh Ask",
		"ask": "The last shore neighbour on my list: tell Sella the silt below the spring shelf read fine and even this week, both jars agreeing for once. What that means, the jars decline to say; that it is good news, they allow.",
		"remind": "Sella tends the spring at Lumenwater. A fine, even silt reading below the shelf, whenever you pass.",
		"target_line": "Corin's jars agree, and below my shelf? Then drinkers and silt are both content. Tell Corin the spring lamp will shine on the jars tonight.",
		"done": "The reading is pinned by the spring shelf where thirsty travellers can see it, jars and spring in warm agreement under the lamp.",
		"material": "bark", "count": 3, "coins": 218,
	},
	"ansel_onward_odette_seventh": {
		"giver": "brass-ansel", "target": "brass-odette",
		"after": "ansel_onward_hollis_sixth",
		"name": "A Mended Hinge for Odette, Seventh Ask",
		"ask": "One door in my own Archive remains: tell Odette the plate-room door hinge is mended and oiled, so it opens without announcing itself. Old, not broken; quiet, now, besides.",
		"remind": "Odette shelves the Archive plates by the question they ask. A mended, quiet hinge for the plate-room door, whenever you pass.",
		"target_line": "Ansel mended my hinge? Then questions can be visited in peace. Tell Ansel the archive lamp thanks the bench, as always.",
		"done": "The plate-room door swings silent on its mended hinge, lamplight spilling soft across the shelves, and every question rests undisturbed.",
		"material": "stew", "count": 2, "coins": 219,
	},
	"mab_onward_corin_seventh": {
		"giver": "lumenwater-mab", "target": "lumenwater-corin",
		"after": "mab_onward_sella_sixth",
		"name": "A Reed Shade for Corin, Seventh Ask",
		"ask": "The last neighbour on my shore: ask Corin whether a woven reed shade over the silt shelves would keep the jar labels from fading, cut high and bound kind. Doubts should stay legible.",
		"remind": "Corin jars the Lumenwater silt by depth. A reed shade for the shelves, whenever your road bends there.",
		"target_line": "Mab's shade for my labels? Gladly — readings and doubts both keep their ink. Tell Mab the shelf lamp will glow under the reeds.",
		"done": "The reed shade rests over the silt shelves, labels legible in the softened light, and the lamp beneath it burns warm for late readers.",
		"material": "wickthread", "count": 3, "coins": 220,
	},
	"willa_onward_ansel_seventh": {
		"giver": "brass-willa", "target": "brass-ansel",
		"after": "willa_onward_odette_sixth",
		"name": "An Index Card for Ansel, Seventh Ask",
		"ask": "One bench in my own Archive remains: tell Ansel the index now carries a card for the mending bench itself, so whoever seeks a repair finds the way without wandering. Where things were last seen includes kindnesses.",
		"remind": "Ansel mends brass at the Archive bench. An index card for the bench itself, whenever you pass.",
		"target_line": "Willa indexed my bench? Then the worn things will find me faster. Tell Willa the bench lamp is lit for every seeker the card sends.",
		"done": "The bench card sits in the index where seekers look first, and the bench lamp glows steady for whoever follows it there.",
		"material": "feather", "count": 3, "coins": 221,
	},
	"tobin_onward_mab_seventh": {
		"giver": "lumenwater-tobin", "target": "lumenwater-mab",
		"after": "tobin_onward_corin_sixth",
		"name": "A Slow Turn for Mab, Seventh Ask",
		"ask": "The last neighbour on my shore: tell Mab the wheel will turn slow and even while the reed bundles dry on the rack nearby, no splashing, no hurry. The water sets the pace; this week it is a kind one.",
		"remind": "Mab binds reeds at Lumenwater, cut high. A slow, splash-free wheel while the bundles dry, whenever you pass the beds.",
		"target_line": "Tobin slows the wheel for my drying bundles? Then the reeds dry even and unspotted. Tell Tobin the reed-bed lamp answers the wheelhouse.",
		"done": "The bundles dried even beside the slow wheel, catching the last warm light over the water, and not one reed was splashed.",
		"material": "mist", "count": 3, "coins": 222,
	},
	"hollis_onward_willa_seventh": {
		"giver": "brass-hollis", "target": "brass-willa",
		"after": "hollis_onward_ansel_sixth",
		"name": "A Dust-Free Shelf for Willa, Seventh Ask",
		"ask": "One desk in my own stacks remains: tell Willa the shelf above the index desk is dusted and kept clear, so nothing drifts down onto the cards. Dust the stacks, mind the ladders, shelter the index.",
		"remind": "Willa keeps the Archive index desk. A dusted, clear shelf above it, whenever your road bends there.",
		"target_line": "Hollis cleared the shelf above my desk? Then the cards rest clean. Tell Hollis the desk lamp approves, and so does the index.",
		"done": "The shelf above the index desk stays clear and dust-free, cards neat below in the warm lamplight, and nothing wanders down uninvited.",
		"material": "lantern_amber", "count": 3, "coins": 223,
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

## The giver's current errand: their first unfinished one, so a
## completed first ask gives way to the chain-gated second ask.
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
	if not QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	# Chain-gate (second asks): the giver's own first errand must be
	# complete before their second ask opens.
	var after := str(QUESTS[quest_id].get("after", ""))
	if after != "" and not done_key(after) in chests:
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
		node.set_meta("no_join", true)  # figures stay whole; prim join skips meta holders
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
