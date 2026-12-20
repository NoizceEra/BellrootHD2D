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
## untouched. Second asks (wave 16, SECOND_QUESTS below) add
## one chain-gated errand per resident on ring_ask2_/ring_met2_/
## ring_done2_ keys, pairings crossed between the two circuits.
## Third asks (wave 17, THIRD_QUESTS below) add one more
## chain-gated errand per resident on ring_ask3_/ring_met3_/
## ring_done3_ keys, pairings skipping one pocket and crossing
## circuits again, no first- or second-round pairing repeated.
## Fourth asks (wave 21, FOURTH_QUESTS below) add one more
## chain-gated errand per resident on ring_ask4_/ring_met4_/
## ring_done4_ keys, pairings two pockets onward around the
## ring, no earlier-round pairing repeated. Fifth (wave 24)
## and sixth (wave 25) asks follow on ring_ask5_/ring_ask6_
## keys; seventh asks (wave 28, SEVENTH_QUESTS below) add one
## more on ring_ask7_ keys, four pockets onward, same circuit;
## eighth asks (EIGHTH_QUESTS below) cross that same four-pocket
## shift between circuits on ring_ask8_ keys. Ninth asks
## (NINTH_QUESTS below) shift seven pockets onward in the same
## circuit on ring_ask9_ keys -- a shift no earlier round used
## (the three-pocket shifts were partly spent by rounds five
## and six), so every pairing is new for its giver. Tenth
## asks (TENTH_QUESTS below) cross that seven-pocket shift
## between circuits on ring_ask10_ keys, audited clean
## against all nine earlier rounds. Eleventh asks
## (ELEVENTH_QUESTS below) shift six pockets onward in the
## same circuit on ring_ask11_ keys, audited clean against
## all ten earlier rounds. Twelfth asks (wave 32,
## TWELFTH_QUESTS below) cross that six-pocket shift between
## circuits on ring_ask12_ keys, audited clean against all
## eleven earlier rounds. Thirteenth asks (wave 33,
## THIRTEENTH_QUESTS below) shift eight pockets onward in
## the same circuit on ring_ask13_ keys, audited clean
## against all twelve earlier rounds. Fourteenth asks
## (wave 34, FOURTEENTH_QUESTS below) cross that eight-pocket
## shift between circuits on ring_ask14_ keys, audited clean
## against all thirteen earlier rounds. Fifteenth asks
## (wave 35, FIFTEENTH_QUESTS below) shift five pockets
## onward in the same circuit on ring_ask15_ keys -- halfway
## round, ten mutual pairs -- audited clean against all
## fourteen earlier rounds. Sixteenth asks (wave 36,
## SIXTEENTH_QUESTS below) cross that five-pocket halfway
## shift between circuits on ring_ask16_ keys, audited clean
## against all fifteen earlier rounds. Seventeenth asks
## (wave 37, SEVENTEENTH_QUESTS below) walk one pocket back
## around the ring on ring_ask17_ keys -- the first homeward
## round -- crossed between circuits except Orrin and Lark,
## audited clean against all sixteen earlier rounds.
## Eighteenth asks (wave 38, EIGHTEENTH_QUESTS below) walk
## homeward a second time on ring_ask18_ keys to a
## still-unvisited door, audited clean against all
## seventeen earlier rounds. Nineteenth asks (wave 39,
## NINETEENTH_QUESTS below) go to each giver's final
## unused door on ring_ask19_ keys, completing all 380
## unique pairings, audited clean against all eighteen
## earlier rounds.
## Solo play only; the ring-community wrapper refuses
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

## Second asks (wave 16): one more errand per resident,
## chain-gated on completing their own first errand ("after"
## names it; testimony already heard before the first offer).
## Pairings cross between the two first-round circuits — each
## pocket's first resident now carries a kindness to the next
## pocket's second, and likewise the seconds to the next firsts
## — so no first-round pairing repeats, every resident gives
## and receives once, and the ring still closes in two circuits
## of ten, kindness passed onward. State lives only in
## flags.chests string keys (ring_ask2_/ring_met2_/ring_done2_):
## still no new save fields, no new voices, lore.gd untouched.
const SECOND_QUESTS := {
	"orrin_dawn_reading_for_pearl": {
		"giver": "ring-orrin", "target": "ring-pearl",
		"after": "orrin_cloudline_for_rill",
		"name": "A Dawn Reading for the Basketmaker",
		"ask": "Rill's gates are set, so pass the kindness on: tell Pearl, the reed basketmaker in the northeast pocket, that tomorrow dawns dry enough to leave the new baskets out, and the watch will chalk a warning if the cloud line changes its mind.",
		"remind": "Pearl weaves baskets in the northeast pocket. A dry dawn for the drying racks, whenever you walk the ring.",
		"target_line": "Orrin's dawn reading? Then the baskets dry under open sky and I sleep without listening for rain. Tell him the basket lamp burns warm for the watch tonight.",
		"done": "The baskets stand out under a clear dawn, and Pearl chalks Orrin's reading beside the drying racks in the morning light.",
		"material": "feather", "count": 3, "coins": 120,
	},
	"rill_quiet_cup_for_honey": {
		"giver": "ring-rill", "target": "ring-honey",
		"after": "rill_first_water_for_barley",
		"name": "A Quiet Cup for the Courier",
		"ask": "Barley's trays are watered, so carry this onward: tell Honey, the orchard courier in the southeast pocket, that a cup of fountain water waits in the shade by the gate for the cart's thirstiest stretch, no queue and no hurry.",
		"remind": "Honey couriers fruit from the southeast pocket. A shaded cup by the fountain gate, whenever the cart comes around.",
		"target_line": "Rill left water for the cart road? Counted twice, shared once, and now watered kindly besides. Tell Rill the cart lantern swings warm in thanks.",
		"done": "The cup waits in the gate's shade, and Honey drinks at the thirstiest stretch with the lantern swinging gentle overhead.",
		"material": "mist", "count": 3, "coins": 120,
	},
	"barley_seed_rows_for_mica": {
		"giver": "ring-barley", "target": "ring-mica",
		"after": "barley_sowing_dates_for_slate",
		"name": "Seed Rows by the Mended Stone",
		"ask": "Slate has our dates in pencil, so pass it on: ask Mica, the stone conservator in the south pocket, whether a seed row may run along the mended wall's sunny foot, where the new stone keeps the soil warm a little longer.",
		"remind": "Mica mends the old stone in the south pocket. A seed row by the sunny wall foot, if the menders allow.",
		"target_line": "Barley's seeds by my mended wall? We mend around the roots; a row of green along the seam is the wall remembering spring. Tell Barley the seam lantern glows thanks.",
		"done": "The seed row runs along the warm wall foot in the evening light, new stone and new green keeping each other company.",
		"material": "wickthread", "count": 3, "coins": 125,
	},
	"slate_quiet_margin_for_sorrel": {
		"giver": "ring-slate", "target": "ring-sorrel",
		"after": "slate_blank_corner_for_clover",
		"name": "A Quiet Margin for the Herbalist",
		"ask": "Clover's moss bank stays blank on my survey, so carry this around: tell Sorrel, the herbalist in the southwest pocket, that the grove paths are left unlabelled in the field notes too, pencil resting, exactly as a quiet place deserves.",
		"remind": "Sorrel keeps herbs in the southwest pocket. Unlabelled grove paths in the notes, left quiet kindly.",
		"target_line": "Slate left our paths out of the notes? Then the grove keeps its own counsel and the herbs keep their shade. Tell Slate our lamp burns low and grateful.",
		"done": "The margin stays blank under Slate's lantern, and the grove paths go on being walked only by those who already know them.",
		"material": "lantern_amber", "count": 2, "coins": 125,
	},
	"clover_shade_sachets_for_juniper": {
		"giver": "ring-clover", "target": "ring-juniper",
		"after": "clover_moss_pads_for_copper",
		"name": "Grove Shade for the Notice Board",
		"ask": "Copper's wheel rests sit soft now, so pass the kindness west: ask Juniper, the route clerk, whether a potted grove fern may shade the notice board's waiting corner, so travellers read their roads out of the glare.",
		"remind": "Juniper sorts the caravan notices in the west pocket. A shade fern for the waiting corner, if the board allows.",
		"target_line": "Clover's fern for my board? A traveler looking for home should not have to squint at hope. Tell Clover the board lantern stays lit in thanks.",
		"done": "The fern shades the waiting corner in the lamplight, and the longest notices are read slowly, in comfort, twice.",
		"material": "wickthread", "count": 3, "coins": 130,
	},
	"copper_hinge_for_inkwell": {
		"giver": "ring-copper", "target": "ring-inkwell",
		"after": "copper_corner_caps_for_fable",
		"name": "A True Hinge for the Paper Press",
		"ask": "Fable's boxes wear their corner caps, so carry this onward: tell Inkwell, the paper maker in the northwest pocket, that I have a trued hinge to spare for the press, so good paper stops arguing with a crooked lid.",
		"remind": "Inkwell makes paper in the northwest pocket. A trued hinge for the press, whenever you walk that way.",
		"target_line": "Copper's hinge for my press? Good paper holds a hard sentence; a true hinge holds the paper. Tell Copper the drying racks keep a sheet back in thanks.",
		"done": "The press lid closes square in the evening light, and the next batch comes out even, edge to edge.",
		"material": "lantern_amber", "count": 2, "coins": 130,
	},
	"fable_rest_page_for_tansy": {
		"giver": "ring-fable", "target": "ring-tansy",
		"after": "fable_vine_page_for_ash",
		"name": "A Rest Page for the Bench",
		"ask": "Ash's arch has its vine page, so pass the copying on: carry this short page of rest-stop readings to Tansy, who keeps the bench on the rootwalk, for travellers who sit a while and want one kind paragraph.",
		"remind": "Tansy keeps the rest stop on the rootwalk. A page of short readings for the bench, if it would help.",
		"target_line": "Fable copied readings for my bench? Sit beneath the roots and read a line — that is the whole rest stop in one page. Tell Fable our lamp burns warm in thanks.",
		"done": "The page rests on the bench in warm light, weighted with a smooth stone, already open at somebody's favourite paragraph.",
		"material": "feather", "count": 3, "coins": 135,
	},
	"ash_vine_ties_for_bobbin": {
		"giver": "ring-ash", "target": "ring-bobbin",
		"after": "ash_ribbons_for_spindle",
		"name": "Vine Ties for the Loom Frame",
		"ask": "Spindle's colours hang on the arch now, so carry this: tell Bobbin, the loom apprentice on the silkterrace, that trimmed vine ties from the rootwalk are spare for bundling warp threads, gentle on yarn and easy to undo.",
		"remind": "Bobbin weaves on the silkterrace. Vine ties for the warp bundles, whenever the cloth work allows.",
		"target_line": "Ash's vine ties for my warp? The hem is where the learning shows, and kind ties keep the learning untangled. Tell Ash the terrace light proves the stitching true.",
		"done": "The warp bundles hang tied in the evening light, each one neat, none of them pulled tighter than they need to be.",
		"material": "kite_silk", "count": 2, "coins": 135,
	},
	"spindle_blossom_thread_for_pollen": {
		"giver": "ring-spindle", "target": "ring-pollen",
		"after": "spindle_sorting_ribbons_for_crabapple",
		"name": "Pale Thread for the Blossom Trays",
		"ask": "Crabapple's baskets wear their ribbons, so pass the colour on: tell Pollen, the blossom tender in the orchard pocket, that a spool of pale thread is ready for tying the blossom trays, soft enough not to bruise a stem.",
		"remind": "Pollen tends the blossoms in the orchard pocket. Pale thread for the trays, whenever you walk the ring.",
		"target_line": "Spindle's thread for my trays? The smallest blossoms deserve the gentlest hands and the softest ties. Tell Spindle the orchard lamp glows thanks over every tray.",
		"done": "The trays are tied in the warm light, pale thread on pale stems, and nothing small is held harder than it must be.",
		"material": "kite_silk", "count": 2, "coins": 140,
	},
	"crabapple_keeper_apples_for_lark": {
		"giver": "ring-crabapple", "target": "ring-lark",
		"after": "crabapple_windfalls_for_orrin",
		"name": "Keeper Apples for the Trail Mender",
		"ask": "Orrin's watchfolk ate well, so close this side of the ring kindly: carry a small sack of keeper apples north to Lark, the trail mender, for the long path days when the work is stones and the lunch is whatever the pocket holds.",
		"remind": "Lark mends the trail in the north pocket. Keeper apples for the path days, whenever your road comes around.",
		"target_line": "Crabapple's keeper apples? A well-kept trail is a promise, and a fed mender keeps it longer. Tell Crabapple the trail lantern burns warm in thanks.",
		"done": "The sack hangs by the trail lantern, and Lark's next long day out starts, for once, with a proper lunch packed.",
		"material": "stew", "count": 1, "coins": 140,
	},
	"lark_cleared_path_for_rill": {
		"giver": "ring-lark", "target": "ring-rill",
		"after": "lark_trail_reeds_for_pearl",
		"name": "A Cleared Path to the Quiet Waters",
		"ask": "Pearl has her trail reeds, so pass the clearing on: tell Rill, who keeps the quiet waters in the northeast pocket, that the fountain path is swept and its soft spots stoned, so the first-water cup travels without spilling.",
		"remind": "Rill keeps the waters in the northeast pocket. A swept path for the first-water cup, whenever you walk the ring.",
		"target_line": "Lark cleared my fountain path? Then the quiet water arrives quiet. Tell Lark the fountain lamp will burn warm for the trail tonight.",
		"done": "The path lies swept in the lamplight, soft spots stoned, and the morning cup will make the walk unspilled.",
		"material": "wickthread", "count": 3, "coins": 120,
	},
	"pearl_seed_basket_for_barley": {
		"giver": "ring-pearl", "target": "ring-barley",
		"after": "pearl_basket_for_honey",
		"name": "A Seed Basket, Woven Tight",
		"ask": "Honey's windfalls ride soft now, so carry this onward: tell Barley, the seed steward in the southeast pocket, that a tight-woven seed basket waits, small-holed enough that not one strong seed slips the weave.",
		"remind": "Barley stewards the seed store southeast. A tight seed basket, whenever you walk the ring that way.",
		"target_line": "Pearl's basket for my seeds? The strongest seeds deserve the quietest start and a basket that keeps them. Tell Pearl the seed-store lamp glows thanks.",
		"done": "The basket stands by the trays in warm lamplight, and Barley pours the next season in without losing a single seed.",
		"material": "lantern_amber", "count": 2, "coins": 120,
	},
	"honey_cart_tally_for_slate": {
		"giver": "ring-honey", "target": "ring-slate",
		"after": "honey_fruit_for_mica",
		"name": "The Cart Tally, For the Margins",
		"ask": "Mica's menders ate beside the roots, so pass it on: ask Slate, the survey assistant in the south pocket, whether the field notes could hold the cart's road tally in a margin — shared on the road, counted twice, pencil only.",
		"remind": "Slate keeps field notes south, pencil for observations. The cart tally in a margin, if the page allows.",
		"target_line": "Honey's tally? Pencil, margin, gladly. The charter keeps the official road; the notes can keep the sharing honest beside it.",
		"done": "The tally sits in the margin under Slate's lantern, every shared basket accounted for and none of them apologised for.",
		"material": "stew", "count": 1, "coins": 125,
	},
	"mica_grove_step_for_clover": {
		"giver": "ring-mica", "target": "ring-clover",
		"after": "mica_drying_stone_for_sorrel",
		"name": "A Mended Step for the Grove Path",
		"ask": "Sorrel's herbs dry unhurried, so carry this: tell Clover, the habitat keeper in the southwest pocket, that a mended flat step is spare for the grove path's muddy dip, laid around the roots, never over them.",
		"remind": "Clover keeps the quiet grove southwest. A mended step for the muddy dip, if the grove allows.",
		"target_line": "Mica's step for my path? Laid around the roots is the only way anything should arrive here. Tell Mica the grove lamp stays low and grateful tonight.",
		"done": "The step settles into the dip in the evening light, and dry feet now reach the moss bank without trampling its edges.",
		"material": "mist", "count": 3, "coins": 125,
	},
	"sorrel_wheel_sachets_for_copper": {
		"giver": "ring-sorrel", "target": "ring-copper",
		"after": "sorrel_sachets_for_juniper",
		"name": "Calm Sachets for the Wheel Yard",
		"ask": "Juniper's waiting corner breathes easy, so pass the calm west: carry these herb sachets to Copper, the wheelwright, for travellers whose carts rest in the yard while the wheels are mended and the road waits.",
		"remind": "Copper mends wheels in the west pocket. Herb sachets for the waiting carts, whenever you walk that way.",
		"target_line": "Sorrel's sachets for my yard? Every wagon deserves a sound wheel and a calm wait beside it. Tell Sorrel the yard lantern burns warm for the grove.",
		"done": "The sachets hang by the wheel rests in the lamplight, and the waiting corner smells, faintly, of patience.",
		"material": "feather", "count": 3, "coins": 130,
	},
	"juniper_road_notes_for_fable": {
		"giver": "ring-juniper", "target": "ring-fable",
		"after": "juniper_notices_for_inkwell",
		"name": "Road Notes for the Manuscript Keeper",
		"ask": "Inkwell's sturdy sheet holds the longest notice, so carry this onward: tell Fable, the manuscript keeper in the northwest pocket, that a season of caravan road notes is bundled for copying, disagreements and all, before the ink fades.",
		"remind": "Fable keeps the manuscripts northwest. A season of road notes for copying, whenever you walk that way.",
		"target_line": "Juniper's road notes? A copy and an original may disagree in comfort, and a road note disagrees with nobody — it just remembers. Tell Juniper the reading lamp is lit early in thanks.",
		"done": "The bundle rests by the reading lamp, and the first road note is already copied, weather and all, for whoever travels next.",
		"material": "feather", "count": 3, "coins": 130,
	},
	"inkwell_arch_sheets_for_ash": {
		"giver": "ring-inkwell", "target": "ring-ash",
		"after": "inkwell_guest_sheets_for_tansy",
		"name": "Weather Sheets for the Arch",
		"ask": "Tansy's guest sheets fill with kind lines, so pass the paper on: carry these weather-labelled sheets to Ash, the root gardener on the rootwalk, for noting which vines drank and which merely listened, season by season.",
		"remind": "Ash guides the vines on the rootwalk. Weather sheets for the arch notes, whenever your road goes around.",
		"target_line": "Inkwell's sheets for my arch? The vines are persuaded, never forced, and now their seasons are written down kindly. Tell Inkwell the rootwalk lamp glows thanks.",
		"done": "The first sheet hangs by the arch in warm light, this season's drinking and listening entered in a careful hand.",
		"material": "wickthread", "count": 2, "coins": 135,
	},
	"tansy_rest_ribbons_for_spindle": {
		"giver": "ring-tansy", "target": "ring-spindle",
		"after": "tansy_bench_for_bobbin",
		"name": "Bench Ribbons, Ready for Dye",
		"ask": "Bobbin's cloth had its bench, so carry this: ask Spindle, the thread dyer on the silkterrace, whether the rest stop's plain bench ribbons could take a shade or two, so rested travellers can mark the seat that held them.",
		"remind": "Spindle dyes thread on the silkterrace. A shade or two for the bench ribbons, if the vats allow.",
		"target_line": "Tansy's bench ribbons? Every spool a different shade, and every seat too. Tell Tansy the terrace lamp stays lit until the last colour is home.",
		"done": "The ribbons tie the bench ends in the evening light, each rested traveller's seat its own shade, none of them hurried.",
		"material": "kite_silk", "count": 2, "coins": 135,
	},
	"bobbin_basket_cloth_for_crabapple": {
		"giver": "ring-bobbin", "target": "ring-crabapple",
		"after": "bobbin_shade_cloth_for_pollen",
		"name": "Basket Cloth for the Fruit Sorter",
		"ask": "Pollen's blossoms rest in shade, so pass the offcuts on: carry this woven basket cloth to Crabapple, the fruit sorter in the orchard pocket, for lining the neighbour basket so the kindest fruit rides softest.",
		"remind": "Crabapple sorts fruit in the orchard pocket. Basket cloth for the neighbour basket, whenever you walk the ring.",
		"target_line": "Bobbin's cloth for my baskets? Who gets fed first is decided kindly and in the open, and now it rides soft too. Tell Bobbin the orchard lantern burns warm in thanks.",
		"done": "The cloth lines the neighbour basket under the orchard lantern, brightest ribbon outside, softest weave inside.",
		"material": "kite_silk", "count": 2, "coins": 140,
	},
	"pollen_watch_petals_for_orrin": {
		"giver": "ring-pollen", "target": "ring-orrin",
		"after": "pollen_petal_markers_for_lark",
		"name": "Petal Charts for the Weather Watch",
		"ask": "Lark's soft spots wear their petals, so close the ring kindly: carry these pressed petal charts north to Orrin, the weather observer, marking which blossoms opened before the last three rains, for the watch's own margins.",
		"remind": "Orrin watches the cloud line in the north pocket. Petal charts for the watch margins, whenever your road comes around.",
		"target_line": "Pollen's petal charts? Then the cloud line gets read beside the blossoms that already knew. Tell Pollen our lamp burns warm until the last basket is home.",
		"done": "The charts pin beside the weather post in lamplight, petals and pencil agreeing about the rain, more or less.",
		"material": "lantern_amber", "count": 2, "coins": 140,
	},
}

## Third asks (wave 17): one more errand per resident,
## chain-gated on completing their own second errand ("after"
## names it; testimony already heard before the first offer).
## Pairings skip one pocket and cross between the two circuits
## again — each pocket's first resident now carries a kindness
## to the second resident two pockets on, and likewise the
## seconds to the firsts two pockets on — so no first- or
## second-round pairing repeats, every resident gives and
## receives once, and the ring still closes in two circuits
## of ten, kindness passed onward. State lives only in
## flags.chests string keys (ring_ask3_/ring_met3_/ring_done3_):
## still no new save fields, no new voices, lore.gd untouched.
const THIRD_QUESTS := {
	"orrin_lamp_oil_for_honey": {
		"giver": "ring-orrin", "target": "ring-honey",
		"after": "orrin_dawn_reading_for_pearl",
		"name": "Lamp Oil for the Fruit Cart",
		"ask": "Pearl's baskets dried under open sky, so pass the kindness on: tell Honey, the orchard courier in the southeast pocket, that the watch has lamp oil to spare for the cart lantern, so the late fruit road home is never read by guesswork.",
		"remind": "Honey couriers fruit from the southeast pocket. Lamp oil for the cart lantern, whenever you walk the ring.",
		"target_line": "Orrin's lamp oil for my cart? Counted twice, shared once, and lit kindly besides. Tell him the cart lantern will swing warm past his watch post tonight.",
		"done": "The lantern takes the oil and burns steady in the dusk, and Honey's last road home is lit all the way around the ring.",
		"material": "feather", "count": 3, "coins": 145,
	},
	"rill_cool_cloths_for_mica": {
		"giver": "ring-rill", "target": "ring-mica",
		"after": "rill_quiet_cup_for_honey",
		"name": "Cool Cloths for the Curing Seams",
		"ask": "Honey drank at the thirstiest stretch, so carry this onward: tell Mica, the stone conservator in the south pocket, that cool fountain cloths are set aside for the curing seams, dampened before the crowds stir the quiet water.",
		"remind": "Mica mends the old stone in the south pocket. Cool cloths for the curing seams, whenever the menders need them.",
		"target_line": "Rill's cool cloths for my seams? We mend around the roots, and a gentle cure is half the mending. Tell Rill the seam lantern glows thanks.",
		"done": "The cloths lie cool over the new seams in the lamplight, and the stone cures at its own unhurried pace.",
		"material": "mist", "count": 3, "coins": 145,
	},
	"barley_herb_labels_for_sorrel": {
		"giver": "ring-barley", "target": "ring-sorrel",
		"after": "barley_seed_rows_for_mica",
		"name": "Row Labels for the Herb Beds",
		"ask": "Mica's wall foot runs green now, so pass it on: tell Sorrel, the herbalist in the southwest pocket, that spare seed-row labels are ready for the herb beds, so next season's hands know what one pair of boots actually planted.",
		"remind": "Sorrel keeps herbs in the southwest pocket. Row labels for the herb beds, if the grove would like them.",
		"target_line": "Barley's labels for my beds? The grove teaches patience, and a named row is patience you can find again. Tell Barley our lamp burns low and grateful.",
		"done": "The labels stand in the herb beds in the evening light, each row named kindly, none of them hurried.",
		"material": "wickthread", "count": 3, "coins": 150,
	},
	"slate_dry_ford_for_juniper": {
		"giver": "ring-slate", "target": "ring-juniper",
		"after": "slate_quiet_margin_for_sorrel",
		"name": "A Dry Ford, Noted in Pencil",
		"ask": "Sorrel's paths stay unlabelled in my notes, so carry this around: tell Juniper, the route clerk in the west pocket, that the field notes mark a dry ford on the caravan road in pencil, for travellers who would rather arrive with dry boots.",
		"remind": "Juniper sorts the caravan notices in the west pocket. A dry ford in pencil, for the next long notice.",
		"target_line": "Slate's dry ford? A traveler looking for home should not have to wade for it. Tell Slate the board lantern stays lit in thanks.",
		"done": "The ford joins the longest notice under the board lantern, pencil beside ink, and the next caravan crosses dry.",
		"material": "lantern_amber", "count": 2, "coins": 150,
	},
	"clover_fern_cuttings_for_inkwell": {
		"giver": "ring-clover", "target": "ring-inkwell",
		"after": "clover_shade_sachets_for_juniper",
		"name": "Fern Cuttings for the Drying Racks",
		"ask": "Juniper's waiting corner rests in shade, so pass the green on: ask Inkwell, the paper maker in the northwest pocket, whether grove fern cuttings may sit by the drying racks, so good paper dries beside something quietly alive.",
		"remind": "Inkwell makes paper in the northwest pocket. Fern cuttings for the racks, if the batch room allows.",
		"target_line": "Clover's ferns by my racks? Good paper holds a hard sentence, and a green corner holds the paper maker. Tell Clover the racks keep a sheet back in thanks.",
		"done": "The cuttings settle by the racks in the evening light, and the next batch dries green-shadowed and even.",
		"material": "wickthread", "count": 3, "coins": 155,
	},
	"copper_lamp_hook_for_tansy": {
		"giver": "ring-copper", "target": "ring-tansy",
		"after": "copper_hinge_for_inkwell",
		"name": "A Forged Hook for the Rest Lamp",
		"ask": "Inkwell's press closes square now, so carry this onward: tell Tansy, who keeps the rest stop on the rootwalk, that I have a forged hook to spare for the rest lamp, so it hangs true over the bench on windy evenings.",
		"remind": "Tansy keeps the rest stop on the rootwalk. A forged hook for the lamp, whenever you walk that way.",
		"target_line": "Copper's hook for my lamp? Sit beneath the roots in steady light — that is the whole rest stop in one hook. Tell Copper our lamp burns warm in thanks.",
		"done": "The lamp hangs true over the bench in the dusk, and the guest sheets below it stop fluttering in the wind.",
		"material": "lantern_amber", "count": 2, "coins": 155,
	},
	"fable_pattern_ribbons_for_bobbin": {
		"giver": "ring-fable", "target": "ring-bobbin",
		"after": "fable_rest_page_for_tansy",
		"name": "Place Ribbons for the Loom Pattern",
		"ask": "Tansy's bench has its readings, so pass the copying on: carry these copied place ribbons to Bobbin, the loom apprentice on the silkterrace, for keeping the pattern's page without bending it, learning and all.",
		"remind": "Bobbin weaves on the silkterrace. Place ribbons for the pattern, whenever the cloth work allows.",
		"target_line": "Fable's ribbons for my pattern? The hem is where the learning shows, and a kind ribbon keeps the learning's place. Tell Fable the terrace light proves the stitching true.",
		"done": "The ribbon rests in the pattern book in the evening light, holding the page exactly where the learning left off.",
		"material": "feather", "count": 3, "coins": 160,
	},
	"ash_shade_vine_for_pollen": {
		"giver": "ring-ash", "target": "ring-pollen",
		"after": "ash_vine_ties_for_bobbin",
		"name": "A Shade Vine for the Blossom Trays",
		"ask": "Bobbin's warp bundles hang untangled, so carry this: tell Pollen, the blossom tender in the orchard pocket, that a rootwalk vine cutting is ready to shade the blossom trays, persuaded onto a small arch, never forced.",
		"remind": "Pollen tends the blossoms in the orchard pocket. A shade vine for the trays, whenever you walk the ring.",
		"target_line": "Ash's vine over my trays? The smallest blossoms deserve the gentlest hands and the softest shade. Tell Ash the orchard lamp glows thanks over every tray.",
		"done": "The cutting takes to its little arch in the warm light, and the smallest blossoms open unhurried beneath it.",
		"material": "kite_silk", "count": 2, "coins": 160,
	},
	"spindle_marker_thread_for_lark": {
		"giver": "ring-spindle", "target": "ring-lark",
		"after": "spindle_blossom_thread_for_pollen",
		"name": "Bright Thread for the Trail Markers",
		"ask": "Pollen's trays are tied soft, so pass the colour north: tell Lark, the trail mender in the north pocket, that a spool of bright marker thread is ready for the soft spots, so the gentle signs show before the stones can be reset.",
		"remind": "Lark mends the trail in the north pocket. Bright thread for the markers, whenever your road comes around.",
		"target_line": "Spindle's thread for my markers? A well-kept trail is a promise, and a bright tie makes it a kind one. Tell Spindle the trail lantern burns warm in thanks.",
		"done": "The bright ties flutter at the soft spots in the lantern light, seen early enough to step around, gentle enough to forgive.",
		"material": "kite_silk", "count": 2, "coins": 165,
	},
	"crabapple_keeper_cider_for_pearl": {
		"giver": "ring-crabapple", "target": "ring-pearl",
		"after": "crabapple_keeper_apples_for_lark",
		"name": "Keeper Cider for the Basketmaker",
		"ask": "Lark's long days start with a proper lunch, so close this side of the ring kindly: carry a jug of keeper cider to Pearl, the reed basketmaker in the northeast pocket, for the evenings when the weaving runs long and supper waits.",
		"remind": "Pearl weaves baskets in the northeast pocket. Keeper cider for the long weaving evenings, whenever you walk around.",
		"target_line": "Crabapple's cider for my evenings? Woven tight, a basket holds water briefly; a good supper holds the weaver longer. Tell Crabapple the basket lamp burns warm in thanks.",
		"done": "The jug stands by the reed stack in the warm light, and Pearl weaves the last basket of the day properly fed.",
		"material": "stew", "count": 1, "coins": 165,
	},
	"lark_doorway_stones_for_barley": {
		"giver": "ring-lark", "target": "ring-barley",
		"after": "lark_cleared_path_for_rill",
		"name": "Flat Stones for the Seed Store Door",
		"ask": "Rill's fountain path lies swept, so pass the clearing on: tell Barley, the seed steward in the southeast pocket, that flat trail stones are spare for the seed store doorway, so the trays cross the mud without spilling.",
		"remind": "Barley stewards the seed store southeast. Flat stones for the doorway, whenever you walk the ring that way.",
		"target_line": "Lark's stones for my door? The strongest seeds deserve the quietest start and a dry step in. Tell Lark the seed-store lamp glows thanks.",
		"done": "The stones settle at the doorway in the lamplight, and the seed trays come and go with clean, unspilled edges.",
		"material": "wickthread", "count": 3, "coins": 145,
	},
	"pearl_stake_basket_for_slate": {
		"giver": "ring-pearl", "target": "ring-slate",
		"after": "pearl_seed_basket_for_barley",
		"name": "A Stake Basket for the Survey",
		"ask": "Barley's seeds pour without loss now, so carry this onward: tell Slate, the survey assistant in the south pocket, that a long woven basket waits for the survey stakes, so the pencil and the stakes travel together.",
		"remind": "Slate keeps field notes south, pencil for observations. A long basket for the stakes, if it would serve.",
		"target_line": "Pearl's basket for my stakes? The charter keeps the official road; the basket can keep the measuring honest beside it. Tell Pearl our lantern glows thanks.",
		"done": "The stakes stand in their basket under Slate's lantern, counted, dry, and ready for the next quiet margin.",
		"material": "lantern_amber", "count": 2, "coins": 145,
	},
	"honey_windfall_jam_for_clover": {
		"giver": "ring-honey", "target": "ring-clover",
		"after": "honey_cart_tally_for_slate",
		"name": "Windfall Jam for the Grove Keeper",
		"ask": "Slate's margin holds the cart tally now, so pass the sharing on: carry a jar of windfall jam to Clover, the habitat keeper in the southwest pocket, for the grove hands who tend the quiet places and rarely get thanked at supper.",
		"remind": "Clover keeps the quiet grove southwest. Windfall jam for the grove hands, whenever your road goes around.",
		"target_line": "Honey's jam for my grove hands? The moss bank stays nobody's business, but supper can still say thanks. Tell Honey the grove lamp stays low and grateful tonight.",
		"done": "The jar empties by the grove lamp's edge, and the quiet work of the grove is thanked, properly, at supper.",
		"material": "stew", "count": 1, "coins": 150,
	},
	"mica_kettle_stone_for_copper": {
		"giver": "ring-mica", "target": "ring-copper",
		"after": "mica_grove_step_for_clover",
		"name": "A Hearth Stone for the Wheel Yard",
		"ask": "Clover's path reaches the moss bank dry-footed, so carry this: tell Copper, the wheelwright in the west pocket, that a flat mended stone is spare for the yard kettle, so waiting travellers get tea while the wheels are mended.",
		"remind": "Copper mends wheels in the west pocket. A hearth stone for the yard kettle, if the yard has room.",
		"target_line": "Mica's stone for my kettle? Every wagon deserves a sound wheel and a warm cup while it waits. Tell Mica the yard lantern burns warm in thanks.",
		"done": "The kettle sits true on the stone in the lamplight, and the waiting corner steams, faintly, of patience.",
		"material": "mist", "count": 3, "coins": 150,
	},
	"sorrel_reading_sachets_for_fable": {
		"giver": "ring-sorrel", "target": "ring-fable",
		"after": "sorrel_wheel_sachets_for_copper",
		"name": "Calm Sachets for the Reading Room",
		"ask": "Copper's waiting corner breathes easy, so pass the calm on: carry these herb sachets to Fable, the manuscript keeper in the northwest pocket, for readers sitting with a hard page until it agrees to be read.",
		"remind": "Fable keeps the manuscripts northwest. Herb sachets for the readers, whenever you walk that way.",
		"target_line": "Sorrel's sachets for my readers? A copy and an original may disagree in comfort, and now the reader can too. Tell Sorrel the reading lamp is lit early in thanks.",
		"done": "The sachets rest by the reading lamp, and the hardest page in the room is finished slowly, in good company.",
		"material": "feather", "count": 3, "coins": 155,
	},
	"juniper_rest_map_for_ash": {
		"giver": "ring-juniper", "target": "ring-ash",
		"after": "juniper_road_notes_for_fable",
		"name": "A Rest Map for the Rootwalk Arch",
		"ask": "Fable has a season of road notes to copy, so carry this onward: tell Ash, the root gardener on the rootwalk, that a copied caravan rest map is bundled for the arch, marking every bench and lamp where a traveller may sit a while.",
		"remind": "Ash guides the vines on the rootwalk. A rest map for the arch, whenever your road goes around.",
		"target_line": "Juniper's rest map for my arch? Travellers can read the persuading words and plan the next rest in the same shade. Tell Juniper the rootwalk lamp glows thanks.",
		"done": "The map hangs by the arch in warm light, benches and lamps marked kindly, and somebody has already traced tomorrow's rests.",
		"material": "feather", "count": 3, "coins": 155,
	},
	"inkwell_shade_sheets_for_spindle": {
		"giver": "ring-inkwell", "target": "ring-spindle",
		"after": "inkwell_arch_sheets_for_ash",
		"name": "Shade Sheets for the Dye Vats",
		"ask": "Ash's arch keeps its seasons written down, so pass the paper on: carry these weather-labelled sheets to Spindle, the thread dyer on the silkterrace, for noting which shade each vat gave and under what sky.",
		"remind": "Spindle dyes thread on the silkterrace. Shade sheets for the vats, whenever your road goes around.",
		"target_line": "Inkwell's sheets for my vats? Every spool a different shade, and now every shade has its weather written beside it. Tell Inkwell the terrace lamp stays lit in thanks.",
		"done": "The first shade sheet dries by the terrace lamp, colour and sky entered in a careful hand, spool by spool.",
		"material": "wickthread", "count": 2, "coins": 160,
	},
	"tansy_guest_thanks_for_crabapple": {
		"giver": "ring-tansy", "target": "ring-crabapple",
		"after": "tansy_rest_ribbons_for_spindle",
		"name": "Guest Thanks for the Fruit Sorter",
		"ask": "Spindle's colours tie the bench ends now, so carry this: tell Crabapple, the fruit sorter in the orchard pocket, that rested travellers left kind lines about the neighbour basket, copied fair for the orchard wall.",
		"remind": "Crabapple sorts fruit in the orchard pocket. Copied guest thanks for the wall, whenever you walk the ring.",
		"target_line": "Tansy's guest lines for my wall? Who gets fed first is decided kindly and in the open, and now the thanks are too. Tell Tansy the orchard lantern burns warm.",
		"done": "The lines pin beside the sorting baskets under the orchard lantern, brightest ribbon framing the kindest sentence.",
		"material": "kite_silk", "count": 2, "coins": 160,
	},
	"bobbin_chart_cloth_for_orrin": {
		"giver": "ring-bobbin", "target": "ring-orrin",
		"after": "bobbin_basket_cloth_for_crabapple",
		"name": "Chart Cloth for the Weather Watch",
		"ask": "Crabapple's neighbour basket rides soft, so pass the offcuts north: carry this woven chart cloth to Orrin, the weather observer in the north pocket, for covering the cloud-line charts on damp mornings — Spindle says offcuts should travel.",
		"remind": "Orrin watches the cloud line in the north pocket. Chart cloth for the damp mornings, whenever your road comes around.",
		"target_line": "Bobbin's cloth for my charts? Then the cloud line gets read dry, by fed eyes, under a kind cover. Tell Bobbin our lamp burns warm until the last basket is home.",
		"done": "The cloth covers the charts by the weather post in lamplight, and the morning reading waits, dry, for the watch.",
		"material": "kite_silk", "count": 2, "coins": 165,
	},
	"pollen_blossom_jar_for_rill": {
		"giver": "ring-pollen", "target": "ring-rill",
		"after": "pollen_watch_petals_for_orrin",
		"name": "A Blossom Jar for the Fountain Keeper",
		"ask": "Orrin's margins hold the petal charts now, so close the ring kindly: carry a small jar from the orchard hives to Rill, who keeps the quiet waters in the northeast pocket, for the first cup of the morning by the fountain gate.",
		"remind": "Rill keeps the waters in the northeast pocket. A blossom jar for the morning cup, whenever you walk the ring.",
		"target_line": "Pollen's jar for my morning cup? Then the quiet water starts the day sweet. Tell Pollen the fountain lamp will burn warm for the blossoms tonight.",
		"done": "The jar stands by the fountain gate in the morning light, and Rill's first cup is taken slowly, watching the cascade wake.",
		"material": "lantern_amber", "count": 2, "coins": 165,
	},
}

## Fourth asks (wave 21): chain-gated on the giver's third ask.
const FOURTH_QUESTS := {
	"orrin_frost_note_for_barley": {
		"giver": "ring-orrin", "target": "ring-barley",
		"after": "orrin_lamp_oil_for_honey",
		"name": "A Frost Note for the Seed Trays",
		"ask": "Honey's lamp oil is delivered, so pass the watch onward: tell Barley the first frost reading is chalked for the seed trays, both readings kept, so the strongest seeds sleep in before the cold argues.",
		"remind": "Barley stewards the seed store southeast. A frost note for the trays, whenever you walk the ring.",
		"target_line": "Orrin's frost note? The trays will be covered before the cold makes its case. Tell Orrin the seed-store lamp glows thanks over every packet.",
		"done": "The trays sleep under covers in the warm store light, frost noted and nobody hurried.",
		"material": "mist", "count": 3, "coins": 170,
	},
	"lark_cart_ramp_for_honey": {
		"giver": "ring-lark", "target": "ring-honey",
		"after": "lark_doorway_stones_for_barley",
		"name": "A Smooth Ramp for the Fruit Cart",
		"ask": "Barley's doorway stones are set, so carry the mending to the cart road: tell Honey the soft stretch by the Hearth Quarter gate is reset stone by stone, so the fruit cart crosses without bruising what the road already shared.",
		"remind": "Honey counts the orchard fruit twice, tree and door. A reset ramp for the cart at the gate.",
		"target_line": "Lark mended my cart stretch? Then 'shared on the road' stays a choice, not a spill. Tell Lark the cart lantern swings warm in thanks.",
		"done": "The cart crossed smooth at dusk, every basket counted twice and home whole.",
		"material": "wickthread", "count": 3, "coins": 165,
	},
	"rill_ford_marks_for_slate": {
		"giver": "ring-rill", "target": "ring-slate",
		"after": "rill_cool_cloths_for_mica",
		"name": "Water Marks for the Field Notes",
		"ask": "Mica's cool cloths are delivered, so pass the water on: tell Slate the cascade gate marks are copied in pencil for the field notes, what one pair of boots and one kettle-ear actually heard, charter untouched.",
		"remind": "Slate keeps field notes south, pencil for observations. Cascade gate marks for the notes.",
		"target_line": "Rill's water marks in pencil? Gladly — the notes keep what was seen, the charter keeps the official road. Tell Rill our lantern glows thanks.",
		"done": "The marks sit in the margin under Slate's lantern, pencil beside ink, water beside road.",
		"material": "mist", "count": 3, "coins": 170,
	},
	"pearl_step_basket_for_mica": {
		"giver": "ring-pearl", "target": "ring-mica",
		"after": "pearl_stake_basket_for_slate",
		"name": "A Basket for the Mended Steps",
		"ask": "Slate's stake basket stands ready, so weave one more kindness: tell Mica a wide shallow basket waits for the pale offcut stones by the mended steps, so the next mender finds the repair readable and the path clear.",
		"remind": "Mica mends the ring stone around the roots. A basket for the pale offcuts by the steps.",
		"target_line": "Pearl's basket for my offcuts? Then the seam stays readable and nobody trips on the evidence. Tell Pearl the lantern by the last seam burns warm in thanks.",
		"done": "The offcuts rest in the basket beside the steps, pale stones in evening light, path clear for home.",
		"material": "wickthread", "count": 3, "coins": 170,
	},
	"barley_quiet_seeds_for_clover": {
		"giver": "ring-barley", "target": "ring-clover",
		"after": "barley_herb_labels_for_sorrel",
		"name": "Seeds for the Unmanaged Corner",
		"ask": "Sorrel's herb labels are tied, so pass a packet to the grove: tell Clover a pinch of strong seed is set aside for the moss bank's edge — only if the grove wants it, and the unvisited corner stays unvisited either way.",
		"remind": "Clover keeps the quiet grove southwest. A seed packet for the bank's edge, only if wanted.",
		"target_line": "Barley's seeds, offered without managing? That is the grove's favourite kind of gift. Tell Barley the grove lamp stays low and grateful tonight.",
		"done": "The packet rests by the grove lamp, unopened until the season suggests, and the moss bank keeps its own counsel.",
		"material": "mist", "count": 3, "coins": 175,
	},
	"honey_cart_herbs_for_sorrel": {
		"giver": "ring-honey", "target": "ring-sorrel",
		"after": "honey_windfall_jam_for_clover",
		"name": "Road Herbs for the Drying Racks",
		"ask": "Clover's grove hands are thanked, so carry the road's share on: tell Sorrel the cart gathered wind-dried herbs along the orchard route, tied by the bed they fell from as best a courier can, for the slow racks.",
		"remind": "Sorrel dries the grove herbs at the grove's pace. Road-gathered bundles for the racks.",
		"target_line": "Honey tied them by bed, from a moving cart? Patience, dried slowly, and now delivered kindly. Tell Honey the low lamp by the racks burns warm in thanks.",
		"done": "The bundles hang in the warm herb smell, drying at the grove's pace, supper and lamplight both unhurried.",
		"material": "stew", "count": 1, "coins": 170,
	},
	"slate_wheel_ruts_for_copper": {
		"giver": "ring-slate", "target": "ring-copper",
		"after": "slate_dry_ford_for_juniper",
		"name": "Rut Marks for the Wheel Yard",
		"ask": "Juniper's dry ford is noted, so carry the survey to the yard: tell Copper the deepest wheel ruts on the west stretch are marked in pencil, so the next wagon's sound wheels are not tested by surprise.",
		"remind": "Copper mends wheels in the west pocket. Pencil marks for the deepest ruts on the west stretch.",
		"target_line": "Slate marked the ruts before they marked my wheels? Every driver deserves that warning. Tell Slate the yard lantern burns warm in thanks.",
		"done": "The ruts are flagged pale by lantern light, and the evening carts rolled home unshaken.",
		"material": "lantern_amber", "count": 2, "coins": 175,
	},
	"mica_board_step_for_juniper": {
		"giver": "ring-mica", "target": "ring-juniper",
		"after": "mica_kettle_stone_for_copper",
		"name": "A True Step for the Notice Board",
		"ask": "Copper's kettle stone sits true, so mend one step more: tell Juniper the notice-board step is reset a shade paler than the old, readable by the next mender, so travellers looking for home do not wobble reading it.",
		"remind": "Juniper sorts caravan notices by destination. A reset step for the notice board.",
		"target_line": "Mica reset my board step? Then the last name home gets read standing steady. Tell Mica the board lantern stays lit in thanks.",
		"done": "The pale step holds firm under the board lantern, notices sorted and every traveller steady.",
		"material": "mist", "count": 3, "coins": 175,
	},
	"clover_moss_page_for_fable": {
		"giver": "ring-clover", "target": "ring-fable",
		"after": "clover_fern_cuttings_for_inkwell",
		"name": "A Moss Page for the Manuscripts",
		"ask": "Inkwell's fern cuttings are potted, so pass the grove to the shelves: ask Fable whether a copied page on leaving one corner unmanaged may shelve with the ring manuscripts, copy and original disagreeing in comfort.",
		"remind": "Fable keeps the manuscripts northwest. A copied page on the unmanaged corner for the shelves.",
		"target_line": "Clover's moss page? Gladly — copied before it fades, and neither version gets to call the other a liar. Tell Clover the reading lamp is lit early in thanks.",
		"done": "The page shelves in warm light, one corner of it left honestly blank, like the grove itself.",
		"material": "feather", "count": 3, "coins": 180,
	},
	"sorrel_fiber_herbs_for_inkwell": {
		"giver": "ring-sorrel", "target": "ring-inkwell",
		"after": "sorrel_reading_sachets_for_fable",
		"name": "Herb Fiber for the Paper Batch",
		"ask": "Fable's readers breathe easy, so pass the calm to the vats: tell Inkwell a bundle of soft herb fiber waits for the next paper batch, for sheets that must hold a kind sentence without showing off.",
		"remind": "Inkwell makes paper from fiber, water and patience. Herb fiber for the next batch.",
		"target_line": "Sorrel's fiber for my batch? One sheet stays uncut, labelled only with the weather. Tell Sorrel the batch book will enter the kindness by lamplight.",
		"done": "The first sheet dried in evening light, herb-soft, holding its sentence kindly all the way home.",
		"material": "wickthread", "count": 3, "coins": 175,
	},
	"copper_arch_brace_for_ash": {
		"giver": "ring-copper", "target": "ring-ash",
		"after": "copper_lamp_hook_for_tansy",
		"name": "A Brace for the Rest Arch",
		"ask": "Tansy's lamp hook is fitted, so carry the ironwork to the vines: tell Ash a spare curved brace waits for the rootwalk arch, to be persuaded into place with soft ties, never pulled, so the shade holds for noon travellers.",
		"remind": "Ash guides the vines on the rootwalk. A curved brace for the arch, fitted gently.",
		"target_line": "Copper's brace, offered the persuading way? The arch will accept it like shade accepts noon. Tell Copper the rootwalk lamp glows thanks.",
		"done": "The brace sits easy under the guided vines, ribbons stirring above the bench in warm light.",
		"material": "lantern_amber", "count": 2, "coins": 180,
	},
	"juniper_bench_notices_for_tansy": {
		"giver": "ring-juniper", "target": "ring-tansy",
		"after": "juniper_rest_map_for_ash",
		"name": "Bench Notices for the Rest Stop",
		"ask": "Ash's rest map hangs at the arch, so sort one bundle more: tell Tansy the notices for travellers bound past the rootwalk are sorted by destination for the rest-stop bench, sender-less ones unedited on their own small board.",
		"remind": "Tansy keeps the rootwalk rest stop. Sorted bench notices, sender-less ones kept unedited.",
		"target_line": "Juniper sorted my bench notices by destination? Nobody here is asked where they are going until they volunteer it — now the board respects that too. Tell Juniper the rest-stop lamp is lit in thanks.",
		"done": "The notices wait by the swept bench under the lamp, and the next tired walker found the seat before the dark.",
		"material": "feather", "count": 3, "coins": 175,
	},
	"fable_dye_page_for_spindle": {
		"giver": "ring-fable", "target": "ring-spindle",
		"after": "fable_pattern_ribbons_for_bobbin",
		"name": "A Copied Page for the Dye Vats",
		"ask": "Bobbin's pattern ribbons are copied, so pass a page to the terrace: tell Spindle a copied page of old shade notes waits for the vats, colours unnamed after places, so every shade stays allowed to travel.",
		"remind": "Spindle dyes thread on the silkterrace. A copied page of shade notes for the vats.",
		"target_line": "Fable copied the shade notes? Every spool a different shade, and now the page travels too. Tell Fable the terrace lamp stays lit in thanks.",
		"done": "The page dries by the terrace lamp, colours waking in order, none of them named for anywhere but home.",
		"material": "kite_silk", "count": 2, "coins": 180,
	},
	"inkwell_pattern_paper_for_bobbin": {
		"giver": "ring-inkwell", "target": "ring-bobbin",
		"after": "inkwell_shade_sheets_for_spindle",
		"name": "Pattern Paper for the First Cloth",
		"ask": "Spindle's shade sheets are labelled, so pass the paper to the loom: tell Bobbin a small stack of weather-labelled sheets waits for sketching the next cloth, crooked hem and all, because the learning shows where it should.",
		"remind": "Bobbin is the loom apprentice on the silkterrace. Pattern paper for the next cloth.",
		"target_line": "Inkwell's paper for my sketches? The hem stays crooked and the learning stays visible. Tell Inkwell the cloth hangs where evening light can prove it true.",
		"done": "The first sketch rests by the loom in warm light, hem drawn honestly crooked, supper waiting at home.",
		"material": "wickthread", "count": 3, "coins": 180,
	},
	"ash_shade_bench_for_crabapple": {
		"giver": "ring-ash", "target": "ring-crabapple",
		"after": "ash_shade_vine_for_pollen",
		"name": "Shade for the Sorting Table",
		"ask": "Pollen's shade vine is guided, so carry the green on: tell Crabapple a young vine in a pot waits for the sorting table's sunny end, to be persuaded along a soft tie so the neighbour basket waits in shade.",
		"remind": "Crabapple sorts fruit in the orchard pocket. A potted vine for shade at the sorting table.",
		"target_line": "Ash sends shade for my table? Then who gets fed first is decided kindly, and now coolly too. Tell Ash the orchard lantern burns warm in thanks.",
		"done": "The vine shades the neighbour basket by evening, brightest ribbon and all, under the orchard lantern.",
		"material": "kite_silk", "count": 2, "coins": 185,
	},
	"tansy_bench_water_for_pollen": {
		"giver": "ring-tansy", "target": "ring-pollen",
		"after": "tansy_guest_thanks_for_crabapple",
		"name": "Bench Water for the Blossom Rows",
		"ask": "Crabapple's guest thanks are pinned, so pass the rest on: tell Pollen a covered cup and a bench-side water jar wait at the rest stop for blossom tenders walking smallest-first, no questions before sitting.",
		"remind": "Pollen tends the orchard blossoms, smallest first. Water and a cup waiting at the rest stop.",
		"target_line": "Tansy keeps water for my rows? The little blooms cannot shout, and now neither must I. Tell Tansy the orchard lamp stays warm in thanks.",
		"done": "The jar stands by the swept bench in lamplight, cup clean, ready for the next quiet promise of a blossom.",
		"material": "lantern_amber", "count": 2, "coins": 180,
	},
	"spindle_weather_ribbons_for_orrin": {
		"giver": "ring-spindle", "target": "ring-orrin",
		"after": "spindle_marker_thread_for_lark",
		"name": "Weather Ribbons for the Post",
		"ask": "Lark's marker thread is dyed, so carry colour north: tell Orrin a set of dyed ribbons waits for the weather post, one shade per reading, so both readings show even when they disagree.",
		"remind": "Orrin watches the cloud line in the north pocket. Dyed ribbons for the weather post readings.",
		"target_line": "Spindle's ribbons for my readings? A forecast is a kindness with a margin, and now the margin has colours. Tell Spindle our lamp burns warm until the last watch is home.",
		"done": "The ribbons stir at the post in evening light, two readings, two shades, neither wished away.",
		"material": "kite_silk", "count": 2, "coins": 185,
	},
	"bobbin_trail_cloth_for_lark": {
		"giver": "ring-bobbin", "target": "ring-lark",
		"after": "bobbin_chart_cloth_for_orrin",
		"name": "Trail Cloth for the Stone Barrow",
		"ask": "Orrin's chart cloth covers the readings, so weave one kindness back to the trail: tell Lark a sturdy offcut cloth waits for lining the stone barrow, crooked hem included, so reset stones ride without chipping.",
		"remind": "Lark mends the ring trail stones. A barrow cloth so the stones ride unchipped.",
		"target_line": "Bobbin's cloth for my barrow? A well-kept trail is a promise, and now the stones travel kept too. Tell Bobbin the trailhead lantern is lit in thanks.",
		"done": "The cloth lines the barrow under the trailhead lamp, stones nested quiet for tomorrow's promise.",
		"material": "kite_silk", "count": 2, "coins": 180,
	},
	"crabapple_fountain_cider_for_rill": {
		"giver": "ring-crabapple", "target": "ring-rill",
		"after": "crabapple_keeper_cider_for_pearl",
		"name": "Keeper Cider for the Fountain Gate",
		"ask": "Pearl's weaving evenings are fed, so close this side kindly: carry a jug of keeper cider to Rill at the fountain gate, for the first cup after the cascade gates are cleared leaf by leaf.",
		"remind": "Rill keeps the quiet waters in the northeast pocket. Keeper cider for after the gate clearing.",
		"target_line": "Crabapple's cider at my gate? The water starts sweet and the morning starts thanked. Tell Crabapple the fountain lamp burns warm in return.",
		"done": "The jug stands by the fountain gate in morning light, and the first cup is taken slowly, watching the cascade wake.",
		"material": "stew", "count": 1, "coins": 185,
	},
	"pollen_blossom_reeds_for_pearl": {
		"giver": "ring-pollen", "target": "ring-pearl",
		"after": "pollen_blossom_jar_for_rill",
		"name": "Blossom Reeds for the Basketmaker",
		"ask": "Rill's morning cup is sweet, so close the ring kindly: tell Pearl a bundle of orchard-edge reeds waits by the trays, cut where the rows needed clearing, so the mending feeds the weaving one more time.",
		"remind": "Pearl weaves baskets in the northeast pocket. Orchard-edge reeds from the clearing.",
		"target_line": "Pollen's reeds from the clearing? Woven tight, they'll hold water for one honest walk. Tell Pollen the last basket dries in evening light, grateful.",
		"done": "The reeds join Pearl's stack under the warm lamp, smallest blossoms remembered in every weave.",
		"material": "wickthread", "count": 3, "coins": 185,
	},
}

## Fifth asks (wave 24): one more chain-gated errand per
## resident on ring_ask5_/ring_met5_/ring_done5_ keys,
## pairings to a neighbour no earlier round used for that
## giver, kindness passed onward around the ring.
const FIFTH_QUESTS := {
	"orrin_onward_lark_fifth": {
		"giver": "ring-orrin", "target": "ring-lark",
		"after": "orrin_frost_note_for_barley",
		"name": "Cloud-Line Reading for Lark, Passed Onward",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Lark at the ring trails: a morning cloud-line reading is theirs, with thanks and no hurry attached.",
		"remind": "Lark keeps the ring trails. A morning cloud-line reading for them, whenever your road passes kindly.",
		"target_line": "Orrin's gift, carried onward? Gladly. Tell Orrin the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "The gift rests at the ring trails in warm lamplight, received like it was always expected. Orrin left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 178,
	},
	"lark_onward_slate_fifth": {
		"giver": "ring-lark", "target": "ring-slate",
		"after": "lark_cart_ramp_for_honey",
		"name": "Trail Stones for Slate, Passed Onward",
		"ask": "One more kindness, to a door I have not sent you to before: ask Slate at the south field notes whether a handful of flat trail stones, sorted smooth would serve, from my hands to theirs by way of yours.",
		"remind": "Slate at the south field notes. Ask whether a handful of flat trail stones, sorted smooth would serve, whenever you pass.",
		"target_line": "From Lark, by your carrying? Then yes, gladly. Tell Lark thanks travels back the same road it came.",
		"done": "It serves, and then some: the south field notes looks kinder for it in the evening light, and Lark chalked the kindness done without keeping score.",
		"material": "feather", "count": 3, "coins": 179,
	},
	"rill_onward_pearl_fifth": {
		"giver": "ring-rill", "target": "ring-pearl",
		"after": "rill_ford_marks_for_slate",
		"name": "First Water for Pearl, Passed Onward",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Pearl, who keeps the reed baskets by the cascade, that a cup of first fountain water waits for them whenever the road is kind.",
		"remind": "Pearl keeps the reed baskets by the cascade. Word that a cup of first fountain water waits, no hurry on it.",
		"target_line": "Rill thought of us? Then the day improves. Tell Rill the thanks here are warm and the bench is dry.",
		"done": "Word delivered and gift received at the reed baskets by the cascade, both readings of the day kept side by side. Rill put the warm kettle on for whoever arrives next.",
		"material": "mist", "count": 2, "coins": 180,
	},
	"pearl_onward_clover_fifth": {
		"giver": "ring-pearl", "target": "ring-clover",
		"after": "pearl_step_basket_for_mica",
		"name": "Reed Basket for Clover, Passed Onward",
		"ask": "Pass this onward for me: a small reed basket, woven tight, for Clover at the quiet moss grove. A kindness received is only finished when it is moving again.",
		"remind": "Clover at the quiet moss grove. A small reed basket, woven tight, passed onward whenever your road bends there.",
		"target_line": "Passed onward from Pearl? That is the best kind. Tell Pearl it landed soft and the lamp here answers theirs.",
		"done": "The kindness landed soft at the quiet moss grove and is already being talked of as something to pass on. Pearl smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 181,
	},
	"barley_onward_honey_fifth": {
		"giver": "ring-barley", "target": "ring-honey",
		"after": "barley_quiet_seeds_for_clover",
		"name": "Seed Packet for Honey, Passed Onward",
		"ask": "A new pairing, then, and a glad one: carry a packet of the strongest seeds to Honey at the orchard fruit cart, and tell them it comes with the whole road's thanks behind it.",
		"remind": "Honey keeps the orchard fruit cart. A packet of the strongest seeds for them, with the road's thanks.",
		"target_line": "For us, from Barley? Gladly, and tell Barley the thanks go back with interest paid in lamplight.",
		"done": "Received with interest at the orchard fruit cart: thanks, lamplight, and a promise to pass the next kindness on. Barley counts that a fair trade.",
		"material": "bark", "count": 2, "coins": 182,
	},
	"honey_onward_copper_fifth": {
		"giver": "ring-honey", "target": "ring-copper",
		"after": "honey_cart_herbs_for_sorrel",
		"name": "Orchard Fruit for Copper, Passed Onward",
		"ask": "Do not let the kindness cool at my threshold. Ask Copper at the west wheel yard to accept a basket of orchard fruit, counted twice, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Copper at the west wheel yard. Neighbour to neighbour: a basket of orchard fruit, counted twice, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Honey? Accepted with both hands. Tell Honey our door answers theirs, always.",
		"done": "Accepted with both hands at the west wheel yard, door answering door down the road. Honey left the threshold lamp lit for the next arrival.",
		"material": "stew", "count": 1, "coins": 183,
	},
	"slate_onward_mica_fifth": {
		"giver": "ring-slate", "target": "ring-mica",
		"after": "slate_wheel_ruts_for_copper",
		"name": "Margin Note for Mica, Passed Onward",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Mica at the old ring stonework: a pencil margin note from the survey is theirs, with thanks and no hurry attached.",
		"remind": "Mica keeps the old ring stonework. A pencil margin note from the survey for them, whenever your road passes kindly.",
		"target_line": "Slate's gift, carried onward? Gladly. Tell Slate the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "The gift rests at the old ring stonework in warm lamplight, received like it was always expected. Slate left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 184,
	},
	"mica_onward_fable_fifth": {
		"giver": "ring-mica", "target": "ring-fable",
		"after": "mica_board_step_for_juniper",
		"name": "Stone Brush for Fable, Passed Onward",
		"ask": "One more kindness, to a door I have not sent you to before: ask Fable at the manuscript shelves whether a soft brush for mending stone gently would serve, from my hands to theirs by way of yours.",
		"remind": "Fable at the manuscript shelves. Ask whether a soft brush for mending stone gently would serve, whenever you pass.",
		"target_line": "From Mica, by your carrying? Then yes, gladly. Tell Mica thanks travels back the same road it came.",
		"done": "It serves, and then some: the manuscript shelves looks kinder for it in the evening light, and Mica chalked the kindness done without keeping score.",
		"material": "feather", "count": 3, "coins": 185,
	},
	"clover_onward_sorrel_fifth": {
		"giver": "ring-clover", "target": "ring-sorrel",
		"after": "clover_moss_page_for_fable",
		"name": "Moss Pad for Sorrel, Passed Onward",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Sorrel, who keeps the quiet grove herbs, that a pad of grove-edge moss waits for them whenever the road is kind.",
		"remind": "Sorrel keeps the quiet grove herbs. Word that a pad of grove-edge moss waits, no hurry on it.",
		"target_line": "Clover thought of us? Then the day improves. Tell Clover the thanks here are warm and the bench is dry.",
		"done": "Word delivered and gift received at the quiet grove herbs, both readings of the day kept side by side. Clover put the warm kettle on for whoever arrives next.",
		"material": "mist", "count": 2, "coins": 186,
	},
	"sorrel_onward_ash_fifth": {
		"giver": "ring-sorrel", "target": "ring-ash",
		"after": "sorrel_fiber_herbs_for_inkwell",
		"name": "Grove Herbs for Ash, Passed Onward",
		"ask": "Pass this onward for me: a bundle of patient grove herbs, for Ash at the rootwalk vines. A kindness received is only finished when it is moving again.",
		"remind": "Ash at the rootwalk vines. A bundle of patient grove herbs, passed onward whenever your road bends there.",
		"target_line": "Passed onward from Sorrel? That is the best kind. Tell Sorrel it landed soft and the lamp here answers theirs.",
		"done": "The kindness landed soft at the rootwalk vines and is already being talked of as something to pass on. Sorrel smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 187,
	},
	"copper_onward_juniper_fifth": {
		"giver": "ring-copper", "target": "ring-juniper",
		"after": "copper_arch_brace_for_ash",
		"name": "Brass Caps for Juniper, Passed Onward",
		"ask": "A new pairing, then, and a glad one: carry a set of brass corner caps to Juniper at the caravan notices, and tell them it comes with the whole road's thanks behind it.",
		"remind": "Juniper keeps the caravan notices. A set of brass corner caps for them, with the road's thanks.",
		"target_line": "For us, from Copper? Gladly, and tell Copper the thanks go back with interest paid in lamplight.",
		"done": "Received with interest at the caravan notices: thanks, lamplight, and a promise to pass the next kindness on. Copper counts that a fair trade.",
		"material": "bark", "count": 2, "coins": 188,
	},
	"juniper_onward_spindle_fifth": {
		"giver": "ring-juniper", "target": "ring-spindle",
		"after": "juniper_bench_notices_for_tansy",
		"name": "Caravan Notices for Spindle, Passed Onward",
		"ask": "Do not let the kindness cool at my threshold. Ask Spindle at the silk-terrace dye spools to accept a sorted bundle of caravan notices, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Spindle at the silk-terrace dye spools. Neighbour to neighbour: a sorted bundle of caravan notices, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Juniper? Accepted with both hands. Tell Juniper our door answers theirs, always.",
		"done": "Accepted with both hands at the silk-terrace dye spools, door answering door down the road. Juniper left the threshold lamp lit for the next arrival.",
		"material": "stew", "count": 1, "coins": 189,
	},
	"fable_onward_inkwell_fifth": {
		"giver": "ring-fable", "target": "ring-inkwell",
		"after": "fable_dye_page_for_spindle",
		"name": "Copied Page for Inkwell, Passed Onward",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Inkwell at the paper-making vats: a copied page, squared and unbent is theirs, with thanks and no hurry attached.",
		"remind": "Inkwell keeps the paper-making vats. A copied page, squared and unbent for them, whenever your road passes kindly.",
		"target_line": "Fable's gift, carried onward? Gladly. Tell Fable the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "The gift rests at the paper-making vats in warm lamplight, received like it was always expected. Fable left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 190,
	},
	"inkwell_onward_crabapple_fifth": {
		"giver": "ring-inkwell", "target": "ring-crabapple",
		"after": "inkwell_pattern_paper_for_bobbin",
		"name": "Fibre Paper for Crabapple, Passed Onward",
		"ask": "One more kindness, to a door I have not sent you to before: ask Crabapple at the orchard sorting table whether a sheet of good fibre paper would serve, from my hands to theirs by way of yours.",
		"remind": "Crabapple at the orchard sorting table. Ask whether a sheet of good fibre paper would serve, whenever you pass.",
		"target_line": "From Inkwell, by your carrying? Then yes, gladly. Tell Inkwell thanks travels back the same road it came.",
		"done": "It serves, and then some: the orchard sorting table looks kinder for it in the evening light, and Inkwell chalked the kindness done without keeping score.",
		"material": "feather", "count": 3, "coins": 191,
	},
	"ash_onward_tansy_fifth": {
		"giver": "ring-ash", "target": "ring-tansy",
		"after": "ash_shade_bench_for_crabapple",
		"name": "Vine Cutting for Tansy, Passed Onward",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Tansy, who keeps the rootwalk rest stop, that a young vine cutting, guided clear of the road waits for them whenever the road is kind.",
		"remind": "Tansy keeps the rootwalk rest stop. Word that a young vine cutting, guided clear of the road waits, no hurry on it.",
		"target_line": "Ash thought of us? Then the day improves. Tell Ash the thanks here are warm and the bench is dry.",
		"done": "Word delivered and gift received at the rootwalk rest stop, both readings of the day kept side by side. Ash put the warm kettle on for whoever arrives next.",
		"material": "mist", "count": 2, "coins": 192,
	},
	"tansy_onward_orrin_fifth": {
		"giver": "ring-tansy", "target": "ring-orrin",
		"after": "tansy_bench_water_for_pollen",
		"name": "Bench Cushion for Orrin, Passed Onward",
		"ask": "Pass this onward for me: a bench cushion for tired travellers, for Orrin at the north weather watch. A kindness received is only finished when it is moving again.",
		"remind": "Orrin at the north weather watch. A bench cushion for tired travellers, passed onward whenever your road bends there.",
		"target_line": "Passed onward from Tansy? That is the best kind. Tell Tansy it landed soft and the lamp here answers theirs.",
		"done": "The kindness landed soft at the north weather watch and is already being talked of as something to pass on. Tansy smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 193,
	},
	"spindle_onward_bobbin_fifth": {
		"giver": "ring-spindle", "target": "ring-bobbin",
		"after": "spindle_weather_ribbons_for_orrin",
		"name": "Dyed Thread for Bobbin, Passed Onward",
		"ask": "A new pairing, then, and a glad one: carry a spool of newly dyed thread to Bobbin at the silk-terrace loom, and tell them it comes with the whole road's thanks behind it.",
		"remind": "Bobbin keeps the silk-terrace loom. A spool of newly dyed thread for them, with the road's thanks.",
		"target_line": "For us, from Spindle? Gladly, and tell Spindle the thanks go back with interest paid in lamplight.",
		"done": "Received with interest at the silk-terrace loom: thanks, lamplight, and a promise to pass the next kindness on. Spindle counts that a fair trade.",
		"material": "bark", "count": 2, "coins": 194,
	},
	"bobbin_onward_rill_fifth": {
		"giver": "ring-bobbin", "target": "ring-rill",
		"after": "bobbin_trail_cloth_for_lark",
		"name": "Finished Cloth for Rill, Passed Onward",
		"ask": "Do not let the kindness cool at my threshold. Ask Rill at the quiet fountain waters to accept a strip of first finished cloth, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Rill at the quiet fountain waters. Neighbour to neighbour: a strip of first finished cloth, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Bobbin? Accepted with both hands. Tell Bobbin our door answers theirs, always.",
		"done": "Accepted with both hands at the quiet fountain waters, door answering door down the road. Bobbin left the threshold lamp lit for the next arrival.",
		"material": "stew", "count": 1, "coins": 195,
	},
	"crabapple_onward_pollen_fifth": {
		"giver": "ring-crabapple", "target": "ring-pollen",
		"after": "crabapple_fountain_cider_for_rill",
		"name": "Crabapples for Pollen, Passed Onward",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Pollen at the orchard blossoms: a bag of kitchen crabapples is theirs, with thanks and no hurry attached.",
		"remind": "Pollen keeps the orchard blossoms. A bag of kitchen crabapples for them, whenever your road passes kindly.",
		"target_line": "Crabapple's gift, carried onward? Gladly. Tell Crabapple the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "The gift rests at the orchard blossoms in warm lamplight, received like it was always expected. Crabapple left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 196,
	},
	"pollen_onward_barley_fifth": {
		"giver": "ring-pollen", "target": "ring-barley",
		"after": "pollen_blossom_reeds_for_pearl",
		"name": "Blossom Sprig for Barley, Passed Onward",
		"ask": "One more kindness, to a door I have not sent you to before: ask Barley at the seed store trays whether a sprig of blossom, handled gently would serve, from my hands to theirs by way of yours.",
		"remind": "Barley at the seed store trays. Ask whether a sprig of blossom, handled gently would serve, whenever you pass.",
		"target_line": "From Pollen, by your carrying? Then yes, gladly. Tell Pollen thanks travels back the same road it came.",
		"done": "It serves, and then some: the seed store trays looks kinder for it in the evening light, and Pollen chalked the kindness done without keeping score.",
		"material": "feather", "count": 3, "coins": 197,
	},
}

## Sixth asks (wave 25): one more chain-gated errand per
## resident on ring_ask6_/ring_met6_/ring_done6_ keys,
## pairings to a neighbour no earlier round used for that
## giver, kindness passed onward around the ring.
const SIXTH_QUESTS := {
	"orrin_onward_slate_sixth": {
		"giver": "ring-orrin", "target": "ring-slate",
		"after": "orrin_onward_lark_fifth",
		"name": "Cloud Line for Slate, Sixth Ask",
		"ask": "Pass this onward for me: a morning cloud-line reading, for Slate at the south field notes. A kindness received is only finished when it is moving again.",
		"remind": "Slate at the south field notes. A morning cloud-line reading, passed onward whenever your road bends there.",
		"target_line": "For us, from Orrin? Gladly, and tell Orrin the thanks go back with interest paid in lamplight.",
		"done": "The kindness landed soft at the south field notes and is already being talked of as something to pass on. Orrin smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 208,
	},
	"rill_onward_orrin_sixth": {
		"giver": "ring-rill", "target": "ring-orrin",
		"after": "rill_onward_pearl_fifth",
		"name": "First Water for Orrin, Sixth Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask Orrin at the north weather watch to accept a cup of first fountain water, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Orrin at the north weather watch. Neighbour to neighbour: a cup of first fountain water, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Rill? Accepted with both hands. Tell Rill our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the north weather watch, door answering door down the road. Rill left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 209,
	},
	"barley_onward_rill_sixth": {
		"giver": "ring-barley", "target": "ring-rill",
		"after": "barley_onward_honey_fifth",
		"name": "Seed Packet for Rill, Sixth Ask",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Rill at the quiet fountain waters: a packet of the strongest seeds is theirs, with thanks and no hurry attached.",
		"remind": "Rill keeps the quiet fountain waters. A packet of the strongest seeds for them, whenever your road passes kindly.",
		"target_line": "Barley's gift, carried onward? Gladly. Tell Barley the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "Received with interest at the quiet fountain waters: thanks, lamplight, and a promise to pass the next kindness on. Barley counts that a fair trade.",
		"material": "stew", "count": 1, "coins": 210,
	},
	"slate_onward_barley_sixth": {
		"giver": "ring-slate", "target": "ring-barley",
		"after": "slate_onward_mica_fifth",
		"name": "Margin Note for Barley, Sixth Ask",
		"ask": "One more kindness, then, and a glad one: carry a pencil margin note from the survey to Barley at the seed store trays, and tell them it comes with thanks and no hurry attached.",
		"remind": "Barley at the seed store trays. A pencil margin note from the survey for them, whenever your road passes kindly.",
		"target_line": "From Slate, by your carrying? Then yes, gladly. Tell Slate thanks travels back the same road it came, and the lamp here is lit for the walk home.",
		"done": "It rests at the seed store trays in warm lamplight, received like it was always expected. Slate left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 211,
	},
	"clover_onward_ash_sixth": {
		"giver": "ring-clover", "target": "ring-ash",
		"after": "clover_onward_sorrel_fifth",
		"name": "Moss Pad for Ash, Sixth Ask",
		"ask": "One more door I have not sent you to: ask Ash at the rootwalk vines whether a pad of grove-edge moss would serve, from my hands to theirs by way of yours.",
		"remind": "Ash at the rootwalk vines. Ask whether a pad of grove-edge moss would serve, whenever you pass.",
		"target_line": "Clover thought of us? Then the day improves. Tell Clover the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the rootwalk vines looks kinder for it in the evening light, and Clover chalked the kindness done without keeping score, under a steady lamp.",
		"material": "feather", "count": 3, "coins": 212,
	},
	"copper_onward_clover_sixth": {
		"giver": "ring-copper", "target": "ring-clover",
		"after": "copper_onward_juniper_fifth",
		"name": "Brass Caps for Clover, Sixth Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Clover, who keeps the quiet moss grove, that a set of brass corner caps waits for them whenever the road is kind.",
		"remind": "Clover keeps the quiet moss grove. Word that a set of brass corner caps waits, no hurry on it.",
		"target_line": "Passed onward from Copper? That is the best kind. Tell Copper it landed soft and the lamp here answers theirs.",
		"done": "Word delivered and gift received at the quiet moss grove, both readings of the day kept side by side. Copper put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "mist", "count": 2, "coins": 213,
	},
	"fable_onward_copper_sixth": {
		"giver": "ring-fable", "target": "ring-copper",
		"after": "fable_onward_inkwell_fifth",
		"name": "Copied Page for Copper, Sixth Ask",
		"ask": "Pass this onward for me: a copied page, squared and unbent, for Copper at the west wheel yard. A kindness received is only finished when it is moving again.",
		"remind": "Copper at the west wheel yard. A copied page, squared and unbent, passed onward whenever your road bends there.",
		"target_line": "For us, from Fable? Gladly, and tell Fable the thanks go back with interest paid in lamplight.",
		"done": "The kindness landed soft at the west wheel yard and is already being talked of as something to pass on. Fable smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 214,
	},
	"ash_onward_fable_sixth": {
		"giver": "ring-ash", "target": "ring-fable",
		"after": "ash_onward_tansy_fifth",
		"name": "Vine Cutting for Fable, Sixth Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask Fable at the manuscript shelves to accept a young vine cutting, guided clear of the road, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Fable at the manuscript shelves. Neighbour to neighbour: a young vine cutting, guided clear of the road, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Ash? Accepted with both hands. Tell Ash our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the manuscript shelves, door answering door down the road. Ash left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 215,
	},
	"spindle_onward_pearl_sixth": {
		"giver": "ring-spindle", "target": "ring-pearl",
		"after": "spindle_onward_bobbin_fifth",
		"name": "Dyed Thread for Pearl, Sixth Ask",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Pearl at the reed baskets by the cascade: a spool of newly dyed thread is theirs, with thanks and no hurry attached.",
		"remind": "Pearl keeps the reed baskets by the cascade. A spool of newly dyed thread for them, whenever your road passes kindly.",
		"target_line": "Spindle's gift, carried onward? Gladly. Tell Spindle the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "Received with interest at the reed baskets by the cascade: thanks, lamplight, and a promise to pass the next kindness on. Spindle counts that a fair trade.",
		"material": "stew", "count": 1, "coins": 216,
	},
	"crabapple_onward_spindle_sixth": {
		"giver": "ring-crabapple", "target": "ring-spindle",
		"after": "crabapple_onward_pollen_fifth",
		"name": "Kitchen Crabapples for Spindle, Sixth Ask",
		"ask": "One more kindness, then, and a glad one: carry a bag of kitchen crabapples to Spindle at the silk-terrace dye spools, and tell them it comes with thanks and no hurry attached.",
		"remind": "Spindle at the silk-terrace dye spools. A bag of kitchen crabapples for them, whenever your road passes kindly.",
		"target_line": "From Crabapple, by your carrying? Then yes, gladly. Tell Crabapple thanks travels back the same road it came, and the lamp here is lit for the walk home.",
		"done": "It rests at the silk-terrace dye spools in warm lamplight, received like it was always expected. Crabapple left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 217,
	},
	"lark_onward_crabapple_sixth": {
		"giver": "ring-lark", "target": "ring-crabapple",
		"after": "lark_onward_slate_fifth",
		"name": "Trail Stones for Crabapple, Sixth Ask",
		"ask": "One more door I have not sent you to: ask Crabapple at the orchard sorting table whether a handful of flat trail stones, sorted smooth would serve, from my hands to theirs by way of yours.",
		"remind": "Crabapple at the orchard sorting table. Ask whether a handful of flat trail stones, sorted smooth would serve, whenever you pass.",
		"target_line": "Lark thought of us? Then the day improves. Tell Lark the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the orchard sorting table looks kinder for it in the evening light, and Lark chalked the kindness done without keeping score, under a steady lamp.",
		"material": "feather", "count": 3, "coins": 218,
	},
	"pearl_onward_lark_sixth": {
		"giver": "ring-pearl", "target": "ring-lark",
		"after": "pearl_onward_clover_fifth",
		"name": "Reed Basket for Lark, Sixth Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Lark, who keeps the ring trails, that a small reed basket, woven tight waits for them whenever the road is kind.",
		"remind": "Lark keeps the ring trails. Word that a small reed basket, woven tight waits, no hurry on it.",
		"target_line": "Passed onward from Pearl? That is the best kind. Tell Pearl it landed soft and the lamp here answers theirs.",
		"done": "Word delivered and gift received at the ring trails, both readings of the day kept side by side. Pearl put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "mist", "count": 2, "coins": 219,
	},
	"honey_onward_juniper_sixth": {
		"giver": "ring-honey", "target": "ring-juniper",
		"after": "honey_onward_copper_fifth",
		"name": "Orchard Fruit for Juniper, Sixth Ask",
		"ask": "Pass this onward for me: a basket of orchard fruit, counted twice, for Juniper at the caravan notices. A kindness received is only finished when it is moving again.",
		"remind": "Juniper at the caravan notices. A basket of orchard fruit, counted twice, passed onward whenever your road bends there.",
		"target_line": "For us, from Honey? Gladly, and tell Honey the thanks go back with interest paid in lamplight.",
		"done": "The kindness landed soft at the caravan notices and is already being talked of as something to pass on. Honey smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 220,
	},
	"mica_onward_honey_sixth": {
		"giver": "ring-mica", "target": "ring-honey",
		"after": "mica_onward_fable_fifth",
		"name": "Stone Brush for Honey, Sixth Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask Honey at the orchard fruit cart to accept a soft brush for mending stone gently, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Honey at the orchard fruit cart. Neighbour to neighbour: a soft brush for mending stone gently, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Mica? Accepted with both hands. Tell Mica our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the orchard fruit cart, door answering door down the road. Mica left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 221,
	},
	"sorrel_onward_mica_sixth": {
		"giver": "ring-sorrel", "target": "ring-mica",
		"after": "sorrel_onward_ash_fifth",
		"name": "Grove Herbs for Mica, Sixth Ask",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Mica at the old ring stonework: a bundle of patient grove herbs is theirs, with thanks and no hurry attached.",
		"remind": "Mica keeps the old ring stonework. A bundle of patient grove herbs for them, whenever your road passes kindly.",
		"target_line": "Sorrel's gift, carried onward? Gladly. Tell Sorrel the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "Received with interest at the old ring stonework: thanks, lamplight, and a promise to pass the next kindness on. Sorrel counts that a fair trade.",
		"material": "stew", "count": 1, "coins": 222,
	},
	"juniper_onward_sorrel_sixth": {
		"giver": "ring-juniper", "target": "ring-sorrel",
		"after": "juniper_onward_spindle_fifth",
		"name": "Caravan Notices for Sorrel, Sixth Ask",
		"ask": "One more kindness, then, and a glad one: carry a sorted bundle of caravan notices to Sorrel at the quiet grove herbs, and tell them it comes with thanks and no hurry attached.",
		"remind": "Sorrel at the quiet grove herbs. A sorted bundle of caravan notices for them, whenever your road passes kindly.",
		"target_line": "From Juniper, by your carrying? Then yes, gladly. Tell Juniper thanks travels back the same road it came, and the lamp here is lit for the walk home.",
		"done": "It rests at the quiet grove herbs in warm lamplight, received like it was always expected. Juniper left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 223,
	},
	"inkwell_onward_pollen_sixth": {
		"giver": "ring-inkwell", "target": "ring-pollen",
		"after": "inkwell_onward_crabapple_fifth",
		"name": "Fibre Paper for Pollen, Sixth Ask",
		"ask": "One more door I have not sent you to: ask Pollen at the orchard blossoms whether a sheet of good fibre paper would serve, from my hands to theirs by way of yours.",
		"remind": "Pollen at the orchard blossoms. Ask whether a sheet of good fibre paper would serve, whenever you pass.",
		"target_line": "Inkwell thought of us? Then the day improves. Tell Inkwell the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the orchard blossoms looks kinder for it in the evening light, and Inkwell chalked the kindness done without keeping score, under a steady lamp.",
		"material": "feather", "count": 3, "coins": 224,
	},
	"tansy_onward_inkwell_sixth": {
		"giver": "ring-tansy", "target": "ring-inkwell",
		"after": "tansy_onward_orrin_fifth",
		"name": "Bench Cushion for Inkwell, Sixth Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Inkwell, who keeps the paper-making vats, that a bench cushion for tired travellers waits for them whenever the road is kind.",
		"remind": "Inkwell keeps the paper-making vats. Word that a bench cushion for tired travellers waits, no hurry on it.",
		"target_line": "Passed onward from Tansy? That is the best kind. Tell Tansy it landed soft and the lamp here answers theirs.",
		"done": "Word delivered and gift received at the paper-making vats, both readings of the day kept side by side. Tansy put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "mist", "count": 2, "coins": 225,
	},
	"bobbin_onward_tansy_sixth": {
		"giver": "ring-bobbin", "target": "ring-tansy",
		"after": "bobbin_onward_rill_fifth",
		"name": "Finished Cloth for Tansy, Sixth Ask",
		"ask": "Pass this onward for me: a strip of first finished cloth, for Tansy at the rootwalk rest stop. A kindness received is only finished when it is moving again.",
		"remind": "Tansy at the rootwalk rest stop. A strip of first finished cloth, passed onward whenever your road bends there.",
		"target_line": "For us, from Bobbin? Gladly, and tell Bobbin the thanks go back with interest paid in lamplight.",
		"done": "The kindness landed soft at the rootwalk rest stop and is already being talked of as something to pass on. Bobbin smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 226,
	},
	"pollen_onward_bobbin_sixth": {
		"giver": "ring-pollen", "target": "ring-bobbin",
		"after": "pollen_onward_barley_fifth",
		"name": "Blossom Sprig for Bobbin, Sixth Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask Bobbin at the silk-terrace loom to accept a sprig of blossom, handled gently, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Bobbin at the silk-terrace loom. Neighbour to neighbour: a sprig of blossom, handled gently, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Pollen? Accepted with both hands. Tell Pollen our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the silk-terrace loom, door answering door down the road. Pollen left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 227,
	},
}

## Seventh asks (wave 28): one more chain-gated errand per
## resident on ring_ask7_/ring_met7_/ring_done7_ keys,
## pairings four pockets onward around the ring in the same
## circuit -- a shift no earlier round used, so every pairing
## is new and each target is visited once.
const SEVENTH_QUESTS := {
	"orrin_onward_clover_seventh": {
		"giver": "ring-orrin", "target": "ring-clover",
		"after": "orrin_onward_slate_sixth",
		"name": "Cloud Line for Clover, Seventh Ask",
		"ask": "Pass this onward for me: a morning cloud-line reading, for Clover at the quiet moss grove. A kindness received is only finished when it is moving again, four pockets around the ring.",
		"remind": "Clover at the quiet moss grove. A morning cloud-line reading, passed onward whenever your road bends four pockets around the ring that way.",
		"target_line": "For us, from Orrin? Gladly, and tell Orrin the thanks go back with interest paid in lamplight, four pockets home.",
		"done": "The kindness landed soft at the quiet moss grove and is already being talked of as something to pass on. Orrin smiled and left the light on.",
		"material": "stew", "count": 1, "coins": 228,
	},
	"rill_onward_copper_seventh": {
		"giver": "ring-rill", "target": "ring-copper",
		"after": "rill_onward_orrin_sixth",
		"name": "First Water for Copper, Seventh Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask Copper at the wheelwright yard to accept a cup of first fountain water, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Copper at the wheelwright yard. Neighbour to neighbour: a cup of first fountain water, whenever you pass their door on the ring road.",
		"target_line": "Neighbour to neighbour, from Rill? Accepted with both hands. Tell Rill our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the wheelwright yard, door answering door down the road. Rill left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 229,
	},
	"barley_onward_fable_seventh": {
		"giver": "ring-barley", "target": "ring-fable",
		"after": "barley_onward_rill_sixth",
		"name": "Seed Packet for Fable, Seventh Ask",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Fable at the manuscript shelves: a packet of the strongest seeds is theirs, with thanks and no hurry attached.",
		"remind": "Fable keeps the manuscript shelves. A packet of the strongest seeds for them, whenever your road passes kindly around the ring.",
		"target_line": "Barley's gift, carried onward? Gladly. Tell Barley the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "Received with interest at the manuscript shelves: thanks, lamplight, and a promise to pass the next kindness on. Barley counts that a fair trade.",
		"material": "feather", "count": 3, "coins": 230,
	},
	"slate_onward_ash_seventh": {
		"giver": "ring-slate", "target": "ring-ash",
		"after": "slate_onward_barley_sixth",
		"name": "Margin Note for Ash, Seventh Ask",
		"ask": "One more kindness, then, and a glad one: carry a pencil margin note from the survey to Ash at the rootwalk vines, and tell them it comes with thanks and no hurry attached.",
		"remind": "Ash at the rootwalk vines. A pencil margin note from the survey for them, whenever your road passes kindly, no hurry on it at all.",
		"target_line": "From Slate, by your carrying? Then yes, gladly. Tell Slate thanks travels back the same road it came, and the lamp here is lit for the walk home.",
		"done": "It rests at the rootwalk vines in warm lamplight, received like it was always expected. Slate left a lamp burning for the road home.",
		"material": "mist", "count": 2, "coins": 231,
	},
	"clover_onward_spindle_seventh": {
		"giver": "ring-clover", "target": "ring-spindle",
		"after": "clover_onward_ash_sixth",
		"name": "Moss Pad for Spindle, Seventh Ask",
		"ask": "One more door I have not sent you to: ask Spindle at the thread-dyeing terrace whether a pad of grove-edge moss would serve, from my hands to theirs by way of yours.",
		"remind": "Spindle at the thread-dyeing terrace. Ask whether a pad of grove-edge moss would serve, whenever you pass their pocket of the ring.",
		"target_line": "Clover thought of us? Then the day improves. Tell Clover the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the thread-dyeing terrace looks kinder for it in the evening light, and Clover chalked the kindness done without keeping score, under a steady lamp.",
		"material": "lantern_amber", "count": 3, "coins": 232,
	},
	"copper_onward_crabapple_seventh": {
		"giver": "ring-copper", "target": "ring-crabapple",
		"after": "copper_onward_clover_sixth",
		"name": "Brass Caps for Crabapple, Seventh Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Crabapple, who keeps the orchard fruit sorting, that a set of brass corner caps waits for them whenever the road is kind.",
		"remind": "Crabapple keeps the orchard fruit sorting. Word that a set of brass corner caps waits, no hurry on it, whenever the ring road is kind.",
		"target_line": "Passed onward from Copper? That is the best kind. Tell Copper it landed soft and the lamp here answers theirs across the ring.",
		"done": "Word delivered and gift received at the orchard fruit sorting, both readings of the day kept side by side. Copper put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "bark", "count": 2, "coins": 233,
	},
	"fable_onward_orrin_seventh": {
		"giver": "ring-fable", "target": "ring-orrin",
		"after": "fable_onward_copper_sixth",
		"name": "Copied Page for Orrin, Seventh Ask",
		"ask": "Pass this onward for me: a copied page of kind weather lore, for Orrin at the north weather watch. A kindness received is only finished when it is moving again, four pockets around the ring.",
		"remind": "Orrin at the north weather watch. A copied page of kind weather lore, passed onward whenever your road bends four pockets around the ring that way.",
		"target_line": "For us, from Fable? Gladly, and tell Fable the thanks go back with interest paid in lamplight, four pockets home.",
		"done": "The kindness landed soft at the north weather watch and is already being talked of as something to pass on. Fable smiled and left the light on.",
		"material": "stew", "count": 1, "coins": 234,
	},
	"ash_onward_rill_seventh": {
		"giver": "ring-ash", "target": "ring-rill",
		"after": "ash_onward_fable_sixth",
		"name": "Vine Ties for Rill, Seventh Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask Rill at the quiet fountain waters to accept a bundle of soft vine ties, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Rill at the quiet fountain waters. Neighbour to neighbour: a bundle of soft vine ties, whenever you pass their door on the ring road.",
		"target_line": "Neighbour to neighbour, from Ash? Accepted with both hands. Tell Ash our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the quiet fountain waters, door answering door down the road. Ash left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 235,
	},
	"spindle_onward_barley_seventh": {
		"giver": "ring-spindle", "target": "ring-barley",
		"after": "spindle_onward_pearl_sixth",
		"name": "Marker Thread for Barley, Seventh Ask",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Barley at the seed store trays: a length of dyed marker thread is theirs, with thanks and no hurry attached.",
		"remind": "Barley keeps the seed store trays. A length of dyed marker thread for them, whenever your road passes kindly around the ring.",
		"target_line": "Spindle's gift, carried onward? Gladly. Tell Spindle the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "Received with interest at the seed store trays: thanks, lamplight, and a promise to pass the next kindness on. Spindle counts that a fair trade.",
		"material": "feather", "count": 3, "coins": 236,
	},
	"crabapple_onward_slate_seventh": {
		"giver": "ring-crabapple", "target": "ring-slate",
		"after": "crabapple_onward_spindle_sixth",
		"name": "Keeper Apples for Slate, Seventh Ask",
		"ask": "One more kindness, then, and a glad one: carry a small crate of keeper apples to Slate at the south field notes, and tell them it comes with thanks and no hurry attached.",
		"remind": "Slate at the south field notes. A small crate of keeper apples for them, whenever your road passes kindly, no hurry on it at all.",
		"target_line": "From Crabapple, by your carrying? Then yes, gladly. Tell Crabapple thanks travels back the same road it came, and the lamp here is lit for the walk home.",
		"done": "It rests at the south field notes in warm lamplight, received like it was always expected. Crabapple left a lamp burning for the road home.",
		"material": "mist", "count": 2, "coins": 237,
	},
	"lark_onward_sorrel_seventh": {
		"giver": "ring-lark", "target": "ring-sorrel",
		"after": "lark_onward_crabapple_sixth",
		"name": "Trail Reeds for Sorrel, Seventh Ask",
		"ask": "One more door I have not sent you to: ask Sorrel at the quiet grove herbs whether a bundle of cleared trail reeds would serve, from my hands to theirs by way of yours.",
		"remind": "Sorrel at the quiet grove herbs. Ask whether a bundle of cleared trail reeds would serve, whenever you pass their pocket of the ring.",
		"target_line": "Lark thought of us? Then the day improves. Tell Lark the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the quiet grove herbs looks kinder for it in the evening light, and Lark chalked the kindness done without keeping score, under a steady lamp.",
		"material": "lantern_amber", "count": 3, "coins": 238,
	},
	"pearl_onward_juniper_seventh": {
		"giver": "ring-pearl", "target": "ring-juniper",
		"after": "pearl_onward_lark_sixth",
		"name": "Reed Basket for Juniper, Seventh Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Juniper, who keeps the route clerk notices, that a woven reed basket waits for them whenever the road is kind.",
		"remind": "Juniper keeps the route clerk notices. Word that a woven reed basket waits, no hurry on it, whenever the ring road is kind.",
		"target_line": "Passed onward from Pearl? That is the best kind. Tell Pearl it landed soft and the lamp here answers theirs across the ring.",
		"done": "Word delivered and gift received at the route clerk notices, both readings of the day kept side by side. Pearl put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "bark", "count": 2, "coins": 239,
	},
	"honey_onward_inkwell_seventh": {
		"giver": "ring-honey", "target": "ring-inkwell",
		"after": "honey_onward_juniper_sixth",
		"name": "Orchard Honey for Inkwell, Seventh Ask",
		"ask": "Pass this onward for me: a jar of orchard honey, for Inkwell at the paper-making vats. A kindness received is only finished when it is moving again, four pockets around the ring.",
		"remind": "Inkwell at the paper-making vats. A jar of orchard honey, passed onward whenever your road bends four pockets around the ring that way.",
		"target_line": "For us, from Honey? Gladly, and tell Honey the thanks go back with interest paid in lamplight, four pockets home.",
		"done": "The kindness landed soft at the paper-making vats and is already being talked of as something to pass on. Honey smiled and left the light on.",
		"material": "stew", "count": 1, "coins": 240,
	},
	"mica_onward_tansy_seventh": {
		"giver": "ring-mica", "target": "ring-tansy",
		"after": "mica_onward_honey_sixth",
		"name": "Drying Stone for Tansy, Seventh Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask Tansy at the rootwalk rest stop to accept a flat drying stone, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Tansy at the rootwalk rest stop. Neighbour to neighbour: a flat drying stone, whenever you pass their door on the ring road.",
		"target_line": "Neighbour to neighbour, from Mica? Accepted with both hands. Tell Mica our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the rootwalk rest stop, door answering door down the road. Mica left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 241,
	},
	"sorrel_onward_bobbin_seventh": {
		"giver": "ring-sorrel", "target": "ring-bobbin",
		"after": "sorrel_onward_mica_sixth",
		"name": "Herb Sachet for Bobbin, Seventh Ask",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Bobbin at the silk-terrace loom: a sachet of grove herbs is theirs, with thanks and no hurry attached.",
		"remind": "Bobbin keeps the silk-terrace loom. A sachet of grove herbs for them, whenever your road passes kindly around the ring.",
		"target_line": "Sorrel's gift, carried onward? Gladly. Tell Sorrel the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "Received with interest at the silk-terrace loom: thanks, lamplight, and a promise to pass the next kindness on. Sorrel counts that a fair trade.",
		"material": "feather", "count": 3, "coins": 242,
	},
	"juniper_onward_pollen_seventh": {
		"giver": "ring-juniper", "target": "ring-pollen",
		"after": "juniper_onward_sorrel_sixth",
		"name": "Caravan Notices for Pollen, Seventh Ask",
		"ask": "One more kindness, then, and a glad one: carry a sorted bundle of caravan notices to Pollen at the orchard blossoms, and tell them it comes with thanks and no hurry attached.",
		"remind": "Pollen at the orchard blossoms. A sorted bundle of caravan notices for them, whenever your road passes kindly, no hurry on it at all.",
		"target_line": "From Juniper, by your carrying? Then yes, gladly. Tell Juniper thanks travels back the same road it came, and the lamp here is lit for the walk home.",
		"done": "It rests at the orchard blossoms in warm lamplight, received like it was always expected. Juniper left a lamp burning for the road home.",
		"material": "mist", "count": 2, "coins": 243,
	},
	"inkwell_onward_lark_seventh": {
		"giver": "ring-inkwell", "target": "ring-lark",
		"after": "inkwell_onward_pollen_sixth",
		"name": "Fibre Paper for Lark, Seventh Ask",
		"ask": "One more door I have not sent you to: ask Lark at the trail mending path whether a sheet of good fibre paper would serve, from my hands to theirs by way of yours.",
		"remind": "Lark at the trail mending path. Ask whether a sheet of good fibre paper would serve, whenever you pass their pocket of the ring.",
		"target_line": "Inkwell thought of us? Then the day improves. Tell Inkwell the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the trail mending path looks kinder for it in the evening light, and Inkwell chalked the kindness done without keeping score, under a steady lamp.",
		"material": "lantern_amber", "count": 3, "coins": 244,
	},
	"tansy_onward_pearl_seventh": {
		"giver": "ring-tansy", "target": "ring-pearl",
		"after": "tansy_onward_inkwell_sixth",
		"name": "Bench Cushion for Pearl, Seventh Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Pearl, who keeps the reed basketmaking, that a bench cushion for tired travellers waits for them whenever the road is kind.",
		"remind": "Pearl keeps the reed basketmaking. Word that a bench cushion for tired travellers waits, no hurry on it, whenever the ring road is kind.",
		"target_line": "Passed onward from Tansy? That is the best kind. Tell Tansy it landed soft and the lamp here answers theirs across the ring.",
		"done": "Word delivered and gift received at the reed basketmaking, both readings of the day kept side by side. Tansy put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "bark", "count": 2, "coins": 245,
	},
	"bobbin_onward_honey_seventh": {
		"giver": "ring-bobbin", "target": "ring-honey",
		"after": "bobbin_onward_tansy_sixth",
		"name": "Finished Cloth for Honey, Seventh Ask",
		"ask": "Pass this onward for me: a strip of first finished cloth, for Honey at the orchard courier route. A kindness received is only finished when it is moving again, four pockets around the ring.",
		"remind": "Honey at the orchard courier route. A strip of first finished cloth, passed onward whenever your road bends four pockets around the ring that way.",
		"target_line": "For us, from Bobbin? Gladly, and tell Bobbin the thanks go back with interest paid in lamplight, four pockets home.",
		"done": "The kindness landed soft at the orchard courier route and is already being talked of as something to pass on. Bobbin smiled and left the light on.",
		"material": "stew", "count": 1, "coins": 246,
	},
	"pollen_onward_mica_seventh": {
		"giver": "ring-pollen", "target": "ring-mica",
		"after": "pollen_onward_bobbin_sixth",
		"name": "Blossom Sprig for Mica, Seventh Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask Mica at the stone conservator bench to accept a sprig of blossom, handled gently, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Mica at the stone conservator bench. Neighbour to neighbour: a sprig of blossom, handled gently, whenever you pass their door on the ring road.",
		"target_line": "Neighbour to neighbour, from Pollen? Accepted with both hands. Tell Pollen our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the stone conservator bench, door answering door down the road. Pollen left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 247,
	},
}

## Eighth asks: one more chain-gated errand per resident on
## ring_ask8_/ring_met8_/ring_done8_ keys, pairings four
## pockets onward around the ring and crossed between the two
## circuits -- the crossed mate of the seventh round's shift,
## so every pairing is new for its giver, each target is
## visited once, and the ring still closes in two circuits
## of ten.
const EIGHTH_QUESTS := {
	"orrin_onward_sorrel_eighth": {
		"giver": "ring-orrin", "target": "ring-sorrel",
		"after": "orrin_onward_clover_seventh",
		"name": "Cloud Line for Sorrel, Eighth Ask",
		"ask": "Pass this onward for me: a morning cloud-line reading, for Sorrel at the quiet grove herbs. Four pockets around the ring and across to the other circuit — a kindness received is only finished when it is moving again.",
		"remind": "Sorrel at the quiet grove herbs. A morning cloud-line reading, passed onward whenever your road bends four pockets around the ring and across that way.",
		"target_line": "For us, from Orrin? Gladly, and tell Orrin the thanks go back with interest paid in lamplight, across the ring home.",
		"done": "The kindness landed soft at the quiet grove herbs and is already being talked of as something to pass on. Orrin smiled and left the light on.",
		"material": "stew", "count": 1, "coins": 248,
	},
	"rill_onward_juniper_eighth": {
		"giver": "ring-rill", "target": "ring-juniper",
		"after": "rill_onward_copper_seventh",
		"name": "First Water for Juniper, Eighth Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask Juniper at the route clerk notices to accept a cup of first fountain water, neighbour to neighbour across the circuits, the way these roads were meant to work.",
		"remind": "Juniper at the route clerk notices. Neighbour to neighbour: a cup of first fountain water, whenever you pass their door on the ring road.",
		"target_line": "Neighbour to neighbour, from Rill? Accepted with both hands. Tell Rill our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the route clerk notices, door answering door down the road. Rill left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 249,
	},
	"barley_onward_inkwell_eighth": {
		"giver": "ring-barley", "target": "ring-inkwell",
		"after": "barley_onward_fable_seventh",
		"name": "Seed Packet for Inkwell, Eighth Ask",
		"ask": "Kindness has been passed to me often enough; now it crosses to the other circuit. Carry word to Inkwell at the paper-making vats: a packet of the strongest seeds is theirs, with thanks and no hurry attached.",
		"remind": "Inkwell keeps the paper-making vats. A packet of the strongest seeds for them, whenever your road passes kindly around the ring.",
		"target_line": "Barley's gift, carried onward? Gladly. Tell Barley the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "Received with interest at the paper-making vats: thanks, lamplight, and a promise to pass the next kindness on. Barley counts that a fair trade.",
		"material": "feather", "count": 3, "coins": 250,
	},
	"slate_onward_tansy_eighth": {
		"giver": "ring-slate", "target": "ring-tansy",
		"after": "slate_onward_ash_seventh",
		"name": "Margin Note for Tansy, Eighth Ask",
		"ask": "One more kindness, then, and a glad one: carry a pencil margin note from the survey to Tansy at the rootwalk rest stop, four pockets on and across, and tell them it comes with thanks and no hurry attached.",
		"remind": "Tansy at the rootwalk rest stop. A pencil margin note from the survey for them, whenever your road passes kindly, no hurry on it at all.",
		"target_line": "From Slate, by your carrying? Then yes, gladly. Tell Slate thanks travels back the same road it came, and the lamp here is lit for the walk home.",
		"done": "It rests at the rootwalk rest stop in warm lamplight, received like it was always expected. Slate left a lamp burning for the road home.",
		"material": "mist", "count": 2, "coins": 251,
	},
	"clover_onward_bobbin_eighth": {
		"giver": "ring-clover", "target": "ring-bobbin",
		"after": "clover_onward_spindle_seventh",
		"name": "Moss Pad for Bobbin, Eighth Ask",
		"ask": "One more door I have not sent you to: ask Bobbin at the silk-terrace loom whether a pad of grove-edge moss would serve, from my hands to theirs by way of yours, across the ring's two circuits.",
		"remind": "Bobbin at the silk-terrace loom. Ask whether a pad of grove-edge moss would serve, whenever you pass their pocket of the ring.",
		"target_line": "Clover thought of us? Then the day improves. Tell Clover the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the silk-terrace loom looks kinder for it in the evening light, and Clover chalked the kindness done without keeping score, under a steady lamp.",
		"material": "lantern_amber", "count": 3, "coins": 252,
	},
	"copper_onward_pollen_eighth": {
		"giver": "ring-copper", "target": "ring-pollen",
		"after": "copper_onward_crabapple_seventh",
		"name": "Brass Caps for Pollen, Eighth Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Pollen, who keeps the orchard blossoms, that a set of brass corner caps waits for them whenever the road is kind.",
		"remind": "Pollen keeps the orchard blossoms. Word that a set of brass corner caps waits, no hurry on it, whenever the ring road is kind.",
		"target_line": "Passed onward from Copper? That is the best kind. Tell Copper it landed soft and the lamp here answers theirs across the ring.",
		"done": "Word delivered and gift received at the orchard blossoms, both readings of the day kept side by side. Copper put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "bark", "count": 2, "coins": 253,
	},
	"fable_onward_lark_eighth": {
		"giver": "ring-fable", "target": "ring-lark",
		"after": "fable_onward_orrin_seventh",
		"name": "Copied Page for Lark, Eighth Ask",
		"ask": "Pass this onward for me: a copied page of kind weather lore, for Lark at the trail mending path. Four pockets around the ring and across to the other circuit — a kindness received is only finished when it is moving again.",
		"remind": "Lark at the trail mending path. A copied page of kind weather lore, passed onward whenever your road bends four pockets around the ring and across that way.",
		"target_line": "For us, from Fable? Gladly, and tell Fable the thanks go back with interest paid in lamplight, across the ring home.",
		"done": "The kindness landed soft at the trail mending path and is already being talked of as something to pass on. Fable smiled and left the light on.",
		"material": "stew", "count": 1, "coins": 254,
	},
	"ash_onward_pearl_eighth": {
		"giver": "ring-ash", "target": "ring-pearl",
		"after": "ash_onward_rill_seventh",
		"name": "Vine Ties for Pearl, Eighth Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask Pearl at the reed basketmaking to accept a bundle of soft vine ties, neighbour to neighbour across the circuits, the way these roads were meant to work.",
		"remind": "Pearl at the reed basketmaking. Neighbour to neighbour: a bundle of soft vine ties, whenever you pass their door on the ring road.",
		"target_line": "Neighbour to neighbour, from Ash? Accepted with both hands. Tell Ash our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the reed basketmaking, door answering door down the road. Ash left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 255,
	},
	"spindle_onward_honey_eighth": {
		"giver": "ring-spindle", "target": "ring-honey",
		"after": "spindle_onward_barley_seventh",
		"name": "Marker Thread for Honey, Eighth Ask",
		"ask": "Kindness has been passed to me often enough; now it crosses to the other circuit. Carry word to Honey at the orchard courier route: a length of dyed marker thread is theirs, with thanks and no hurry attached.",
		"remind": "Honey keeps the orchard courier route. A length of dyed marker thread for them, whenever your road passes kindly around the ring.",
		"target_line": "Spindle's gift, carried onward? Gladly. Tell Spindle the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "Received with interest at the orchard courier route: thanks, lamplight, and a promise to pass the next kindness on. Spindle counts that a fair trade.",
		"material": "feather", "count": 3, "coins": 256,
	},
	"crabapple_onward_mica_eighth": {
		"giver": "ring-crabapple", "target": "ring-mica",
		"after": "crabapple_onward_slate_seventh",
		"name": "Keeper Apples for Mica, Eighth Ask",
		"ask": "One more kindness, then, and a glad one: carry a small crate of keeper apples to Mica at the stone conservator bench, four pockets on and across, and tell them it comes with thanks and no hurry attached.",
		"remind": "Mica at the stone conservator bench. A small crate of keeper apples for them, whenever your road passes kindly, no hurry on it at all.",
		"target_line": "From Crabapple, by your carrying? Then yes, gladly. Tell Crabapple thanks travels back the same road it came, and the lamp here is lit for the walk home.",
		"done": "It rests at the stone conservator bench in warm lamplight, received like it was always expected. Crabapple left a lamp burning for the road home.",
		"material": "mist", "count": 2, "coins": 257,
	},
	"lark_onward_clover_eighth": {
		"giver": "ring-lark", "target": "ring-clover",
		"after": "lark_onward_sorrel_seventh",
		"name": "Trail Reeds for Clover, Eighth Ask",
		"ask": "One more door I have not sent you to: ask Clover at the quiet moss grove whether a bundle of cleared trail reeds would serve, from my hands to theirs by way of yours, across the ring's two circuits.",
		"remind": "Clover at the quiet moss grove. Ask whether a bundle of cleared trail reeds would serve, whenever you pass their pocket of the ring.",
		"target_line": "Lark thought of us? Then the day improves. Tell Lark the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the quiet moss grove looks kinder for it in the evening light, and Lark chalked the kindness done without keeping score, under a steady lamp.",
		"material": "lantern_amber", "count": 3, "coins": 258,
	},
	"pearl_onward_copper_eighth": {
		"giver": "ring-pearl", "target": "ring-copper",
		"after": "pearl_onward_juniper_seventh",
		"name": "Reed Basket for Copper, Eighth Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Copper, who keeps the wheelwright yard, that a woven reed basket waits for them whenever the road is kind.",
		"remind": "Copper keeps the wheelwright yard. Word that a woven reed basket waits, no hurry on it, whenever the ring road is kind.",
		"target_line": "Passed onward from Pearl? That is the best kind. Tell Pearl it landed soft and the lamp here answers theirs across the ring.",
		"done": "Word delivered and gift received at the wheelwright yard, both readings of the day kept side by side. Pearl put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "bark", "count": 2, "coins": 259,
	},
	"honey_onward_fable_eighth": {
		"giver": "ring-honey", "target": "ring-fable",
		"after": "honey_onward_inkwell_seventh",
		"name": "Orchard Honey for Fable, Eighth Ask",
		"ask": "Pass this onward for me: a jar of orchard honey, for Fable at the manuscript shelves. Four pockets around the ring and across to the other circuit — a kindness received is only finished when it is moving again.",
		"remind": "Fable at the manuscript shelves. A jar of orchard honey, passed onward whenever your road bends four pockets around the ring and across that way.",
		"target_line": "For us, from Honey? Gladly, and tell Honey the thanks go back with interest paid in lamplight, across the ring home.",
		"done": "The kindness landed soft at the manuscript shelves and is already being talked of as something to pass on. Honey smiled and left the light on.",
		"material": "stew", "count": 1, "coins": 260,
	},
	"mica_onward_ash_eighth": {
		"giver": "ring-mica", "target": "ring-ash",
		"after": "mica_onward_tansy_seventh",
		"name": "Drying Stone for Ash, Eighth Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask Ash at the rootwalk vines to accept a flat drying stone, neighbour to neighbour across the circuits, the way these roads were meant to work.",
		"remind": "Ash at the rootwalk vines. Neighbour to neighbour: a flat drying stone, whenever you pass their door on the ring road.",
		"target_line": "Neighbour to neighbour, from Mica? Accepted with both hands. Tell Mica our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the rootwalk vines, door answering door down the road. Mica left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 261,
	},
	"sorrel_onward_spindle_eighth": {
		"giver": "ring-sorrel", "target": "ring-spindle",
		"after": "sorrel_onward_bobbin_seventh",
		"name": "Herb Sachet for Spindle, Eighth Ask",
		"ask": "Kindness has been passed to me often enough; now it crosses to the other circuit. Carry word to Spindle at the thread-dyeing terrace: a sachet of grove herbs is theirs, with thanks and no hurry attached.",
		"remind": "Spindle keeps the thread-dyeing terrace. A sachet of grove herbs for them, whenever your road passes kindly around the ring.",
		"target_line": "Sorrel's gift, carried onward? Gladly. Tell Sorrel the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "Received with interest at the thread-dyeing terrace: thanks, lamplight, and a promise to pass the next kindness on. Sorrel counts that a fair trade.",
		"material": "feather", "count": 3, "coins": 262,
	},
	"juniper_onward_crabapple_eighth": {
		"giver": "ring-juniper", "target": "ring-crabapple",
		"after": "juniper_onward_pollen_seventh",
		"name": "Caravan Notices for Crabapple, Eighth Ask",
		"ask": "One more kindness, then, and a glad one: carry a sorted bundle of caravan notices to Crabapple at the orchard fruit sorting, four pockets on and across, and tell them it comes with thanks and no hurry attached.",
		"remind": "Crabapple at the orchard fruit sorting. A sorted bundle of caravan notices for them, whenever your road passes kindly, no hurry on it at all.",
		"target_line": "From Juniper, by your carrying? Then yes, gladly. Tell Juniper thanks travels back the same road it came, and the lamp here is lit for the walk home.",
		"done": "It rests at the orchard fruit sorting in warm lamplight, received like it was always expected. Juniper left a lamp burning for the road home.",
		"material": "mist", "count": 2, "coins": 263,
	},
	"inkwell_onward_orrin_eighth": {
		"giver": "ring-inkwell", "target": "ring-orrin",
		"after": "inkwell_onward_lark_seventh",
		"name": "Fibre Paper for Orrin, Eighth Ask",
		"ask": "One more door I have not sent you to: ask Orrin at the north weather watch whether a sheet of good fibre paper would serve, from my hands to theirs by way of yours, across the ring's two circuits.",
		"remind": "Orrin at the north weather watch. Ask whether a sheet of good fibre paper would serve, whenever you pass their pocket of the ring.",
		"target_line": "Inkwell thought of us? Then the day improves. Tell Inkwell the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the north weather watch looks kinder for it in the evening light, and Inkwell chalked the kindness done without keeping score, under a steady lamp.",
		"material": "lantern_amber", "count": 3, "coins": 264,
	},
	"tansy_onward_rill_eighth": {
		"giver": "ring-tansy", "target": "ring-rill",
		"after": "tansy_onward_pearl_seventh",
		"name": "Bench Cushion for Rill, Eighth Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Rill, who keeps the quiet fountain waters, that a bench cushion for tired travellers waits for them whenever the road is kind.",
		"remind": "Rill keeps the quiet fountain waters. Word that a bench cushion for tired travellers waits, no hurry on it, whenever the ring road is kind.",
		"target_line": "Passed onward from Tansy? That is the best kind. Tell Tansy it landed soft and the lamp here answers theirs across the ring.",
		"done": "Word delivered and gift received at the quiet fountain waters, both readings of the day kept side by side. Tansy put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "bark", "count": 2, "coins": 265,
	},
	"bobbin_onward_barley_eighth": {
		"giver": "ring-bobbin", "target": "ring-barley",
		"after": "bobbin_onward_honey_seventh",
		"name": "Finished Cloth for Barley, Eighth Ask",
		"ask": "Pass this onward for me: a strip of first finished cloth, for Barley at the seed store trays. Four pockets around the ring and across to the other circuit — a kindness received is only finished when it is moving again.",
		"remind": "Barley at the seed store trays. A strip of first finished cloth, passed onward whenever your road bends four pockets around the ring and across that way.",
		"target_line": "For us, from Bobbin? Gladly, and tell Bobbin the thanks go back with interest paid in lamplight, across the ring home.",
		"done": "The kindness landed soft at the seed store trays and is already being talked of as something to pass on. Bobbin smiled and left the light on.",
		"material": "stew", "count": 1, "coins": 266,
	},
	"pollen_onward_slate_eighth": {
		"giver": "ring-pollen", "target": "ring-slate",
		"after": "pollen_onward_mica_seventh",
		"name": "Blossom Sprig for Slate, Eighth Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask Slate at the south field notes to accept a sprig of blossom, handled gently, neighbour to neighbour across the circuits, the way these roads were meant to work.",
		"remind": "Slate at the south field notes. Neighbour to neighbour: a sprig of blossom, handled gently, whenever you pass their door on the ring road.",
		"target_line": "Neighbour to neighbour, from Pollen? Accepted with both hands. Tell Pollen our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the south field notes, door answering door down the road. Pollen left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 267,
	},
}

## Ninth asks: one more chain-gated errand per resident on
## ring_ask9_/ring_met9_/ring_done9_ keys, pairings seven
## pockets onward around the ring in the same circuit. Seven
## is coprime with the ten pockets, so the ring still closes
## in two circuits of ten; no earlier round used this shift
## (rounds used one/two/four-pocket shifts, crossed mates,
## and the irregular fifth/sixth pairings, which spent part
## of the three-pocket shifts), so every giver->target
## pairing is new, each target is visited once, and nobody
## is sent to themselves. The crossed mate of this shift is
## left clean for a future tenth round.
const NINTH_QUESTS := {
	"orrin_onward_ash_ninth": {
		"giver": "ring-orrin", "target": "ring-ash",
		"after": "orrin_onward_sorrel_eighth",
		"name": "Evening Cloud Line for Ash, Ninth Ask",
		"ask": "Seven pockets onward this time, same circuit, and gladly: carry an evening cloud-line reading, pencilled fair to Ash at the rootwalk vines, with thanks and no hurry attached to it at all.",
		"remind": "Ash at the rootwalk vines. An evening cloud-line reading, pencilled fair, seven pockets onward around the ring, whenever your road passes kindly that way.",
		"target_line": "From Orrin, seven pockets round? Then yes, gladly. Tell Orrin the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the rootwalk vines in warm lamplight, received like it was always expected. Orrin left a lamp burning for the road home.",
		"material": "stew", "count": 1, "coins": 268,
	},
	"rill_onward_spindle_ninth": {
		"giver": "ring-rill", "target": "ring-spindle",
		"after": "rill_onward_juniper_eighth",
		"name": "Fountain Cup for Spindle, Ninth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Spindle at the thread-dyeing terrace to accept a cup of first fountain water, still cool, neighbour to neighbour the long way round the ring.",
		"remind": "Spindle keeps the thread-dyeing terrace. A cup of first fountain water, still cool for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Rill? Accepted with both hands. Tell Rill our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the thread-dyeing terrace, door answering door the long way round. Rill left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 269,
	},
	"barley_onward_crabapple_ninth": {
		"giver": "ring-barley", "target": "ring-crabapple",
		"after": "barley_onward_inkwell_eighth",
		"name": "Seed Rows Note for Crabapple, Ninth Ask",
		"ask": "One more door, further around than before: word to Crabapple at the orchard fruit sorting that a note of the strongest seed rows is theirs whenever your road bends seven pockets onward that way.",
		"remind": "Crabapple at the orchard fruit sorting, and a note of the strongest seed rows waiting to travel. The long way round is still a neighbourly way.",
		"target_line": "Barley thought of us, all that way round? Then the day improves. Tell Barley the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the orchard fruit sorting: thanks, lamplight, and a promise to pass the next kindness on. Barley counts that a fair trade, warmly.",
		"material": "feather", "count": 3, "coins": 270,
	},
	"slate_onward_orrin_ninth": {
		"giver": "ring-slate", "target": "ring-orrin",
		"after": "slate_onward_tansy_eighth",
		"name": "Survey Margin for Orrin, Ninth Ask",
		"ask": "Pass this onward for me, please: a pencil margin note from the survey, for Orrin at the north weather watch. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Orrin at the north weather watch. Pass a pencil margin note from the survey onward whenever you pass their pocket; thanks travel with it.",
		"target_line": "Passed onward from Slate? That is the best kind. Tell Slate it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the north weather watch and is already talked of as something to pass on. Slate smiled and left the light on.",
		"material": "mist", "count": 2, "coins": 271,
	},
	"clover_onward_rill_ninth": {
		"giver": "ring-clover", "target": "ring-rill",
		"after": "clover_onward_bobbin_eighth",
		"name": "Moss Pad for Rill, Ninth Ask",
		"ask": "Kindness has reached me often enough; now it travels on. Carry a pad of grove-edge moss, freshly lifted to Rill at the quiet fountain waters, and tell them the thanks come with it, warm and unhurried.",
		"remind": "Rill keeps the quiet fountain waters. A pad of grove-edge moss, freshly lifted, carried onward with thanks, whenever your road bends that way.",
		"target_line": "Neighbour to neighbour, from Clover? Gladly, and tell Clover the thanks go back with interest paid in lamplight, the long way home.",
		"done": "Word delivered and gift received at the quiet fountain waters, both readings of the day kept side by side. Clover put the warm kettle on by lamplight.",
		"material": "lantern_amber", "count": 3, "coins": 272,
	},
	"copper_onward_barley_ninth": {
		"giver": "ring-copper", "target": "ring-barley",
		"after": "copper_onward_pollen_eighth",
		"name": "Brass Corner Caps for Barley, Ninth Ask",
		"ask": "Seven pockets onward this time, same circuit, and gladly: carry a set of brass corner caps, polished bright to Barley at the seed store trays, with thanks and no hurry attached to it at all.",
		"remind": "Barley at the seed store trays. A set of brass corner caps, polished bright, seven pockets onward around the ring, whenever your road passes kindly that way.",
		"target_line": "From Copper, seven pockets round? Then yes, gladly. Tell Copper the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the seed store trays in warm lamplight, received like it was always expected. Copper left a lamp burning for the road home.",
		"material": "bark", "count": 2, "coins": 273,
	},
	"fable_onward_slate_ninth": {
		"giver": "ring-fable", "target": "ring-slate",
		"after": "fable_onward_lark_eighth",
		"name": "Weather Page for Slate, Ninth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Slate at the south field notes to accept a copied page of kind weather lore, neighbour to neighbour the long way round the ring.",
		"remind": "Slate keeps the south field notes. A copied page of kind weather lore for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Fable? Accepted with both hands. Tell Fable our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the south field notes, door answering door the long way round. Fable left the threshold lamp lit for the next arrival.",
		"material": "stew", "count": 1, "coins": 274,
	},
	"ash_onward_clover_ninth": {
		"giver": "ring-ash", "target": "ring-clover",
		"after": "ash_onward_pearl_eighth",
		"name": "Vine Ties for Clover, Ninth Ask",
		"ask": "One more door, further around than before: word to Clover at the quiet moss grove that a bundle of soft vine ties is theirs whenever your road bends seven pockets onward that way.",
		"remind": "Clover at the quiet moss grove, and a bundle of soft vine ties waiting to travel. The long way round is still a neighbourly way.",
		"target_line": "Ash thought of us, all that way round? Then the day improves. Tell Ash the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the quiet moss grove: thanks, lamplight, and a promise to pass the next kindness on. Ash counts that a fair trade, warmly.",
		"material": "wickthread", "count": 2, "coins": 275,
	},
	"spindle_onward_copper_ninth": {
		"giver": "ring-spindle", "target": "ring-copper",
		"after": "spindle_onward_honey_eighth",
		"name": "Marker Thread for Copper, Ninth Ask",
		"ask": "Pass this onward for me, please: a length of dyed marker thread, for Copper at the wheelwright yard. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Copper at the wheelwright yard. Pass a length of dyed marker thread onward whenever you pass their pocket; thanks travel with it.",
		"target_line": "Passed onward from Spindle? That is the best kind. Tell Spindle it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the wheelwright yard and is already talked of as something to pass on. Spindle smiled and left the light on.",
		"material": "feather", "count": 3, "coins": 276,
	},
	"crabapple_onward_fable_ninth": {
		"giver": "ring-crabapple", "target": "ring-fable",
		"after": "crabapple_onward_mica_eighth",
		"name": "Keeper Apples for Fable, Ninth Ask",
		"ask": "Kindness has reached me often enough; now it travels on. Carry a small crate of keeper apples to Fable at the manuscript shelves, and tell them the thanks come with it, warm and unhurried.",
		"remind": "Fable keeps the manuscript shelves. A small crate of keeper apples, carried onward with thanks, whenever your road bends that way.",
		"target_line": "Neighbour to neighbour, from Crabapple? Gladly, and tell Crabapple the thanks go back with interest paid in lamplight, the long way home.",
		"done": "Word delivered and gift received at the manuscript shelves, both readings of the day kept side by side. Crabapple put the warm kettle on by lamplight.",
		"material": "mist", "count": 2, "coins": 277,
	},
	"lark_onward_tansy_ninth": {
		"giver": "ring-lark", "target": "ring-tansy",
		"after": "lark_onward_clover_eighth",
		"name": "Trail Reeds for Tansy, Ninth Ask",
		"ask": "Seven pockets onward this time, same circuit, and gladly: carry a bundle of cleared trail reeds to Tansy at the rootwalk rest stop, with thanks and no hurry attached to it at all.",
		"remind": "Tansy at the rootwalk rest stop. A bundle of cleared trail reeds, seven pockets onward around the ring, whenever your road passes kindly that way.",
		"target_line": "From Lark, seven pockets round? Then yes, gladly. Tell Lark the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the rootwalk rest stop in warm lamplight, received like it was always expected. Lark left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 278,
	},
	"pearl_onward_bobbin_ninth": {
		"giver": "ring-pearl", "target": "ring-bobbin",
		"after": "pearl_onward_copper_eighth",
		"name": "Reed Basket for Bobbin, Ninth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Bobbin at the silk-terrace loom to accept a woven reed basket, snug-handled, neighbour to neighbour the long way round the ring.",
		"remind": "Bobbin keeps the silk-terrace loom. A woven reed basket, snug-handled for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Pearl? Accepted with both hands. Tell Pearl our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the silk-terrace loom, door answering door the long way round. Pearl left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 279,
	},
	"honey_onward_pollen_ninth": {
		"giver": "ring-honey", "target": "ring-pollen",
		"after": "honey_onward_fable_eighth",
		"name": "Orchard Honey for Pollen, Ninth Ask",
		"ask": "One more door, further around than before: word to Pollen at the orchard blossoms that a jar of orchard honey, sealed with wax is theirs whenever your road bends seven pockets onward that way.",
		"remind": "Pollen at the orchard blossoms, and a jar of orchard honey, sealed with wax waiting to travel. The long way round is still a neighbourly way.",
		"target_line": "Honey thought of us, all that way round? Then the day improves. Tell Honey the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the orchard blossoms: thanks, lamplight, and a promise to pass the next kindness on. Honey counts that a fair trade, warmly.",
		"material": "stew", "count": 1, "coins": 280,
	},
	"mica_onward_lark_ninth": {
		"giver": "ring-mica", "target": "ring-lark",
		"after": "mica_onward_ash_eighth",
		"name": "Drying Stone for Lark, Ninth Ask",
		"ask": "Pass this onward for me, please: a flat drying stone, sun-warmed, for Lark at the trail mending path. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Lark at the trail mending path. Pass a flat drying stone, sun-warmed onward whenever you pass their pocket; thanks travel with it.",
		"target_line": "Passed onward from Mica? That is the best kind. Tell Mica it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the trail mending path and is already talked of as something to pass on. Mica smiled and left the light on.",
		"material": "wickthread", "count": 2, "coins": 281,
	},
	"sorrel_onward_pearl_ninth": {
		"giver": "ring-sorrel", "target": "ring-pearl",
		"after": "sorrel_onward_spindle_eighth",
		"name": "Herb Sachet for Pearl, Ninth Ask",
		"ask": "Kindness has reached me often enough; now it travels on. Carry a sachet of grove herbs, tied twice to Pearl at the reed basketmaking, and tell them the thanks come with it, warm and unhurried.",
		"remind": "Pearl keeps the reed basketmaking. A sachet of grove herbs, tied twice, carried onward with thanks, whenever your road bends that way.",
		"target_line": "Neighbour to neighbour, from Sorrel? Gladly, and tell Sorrel the thanks go back with interest paid in lamplight, the long way home.",
		"done": "Word delivered and gift received at the reed basketmaking, both readings of the day kept side by side. Sorrel put the warm kettle on by lamplight.",
		"material": "feather", "count": 3, "coins": 282,
	},
	"juniper_onward_honey_ninth": {
		"giver": "ring-juniper", "target": "ring-honey",
		"after": "juniper_onward_crabapple_eighth",
		"name": "Caravan Notices for Honey, Ninth Ask",
		"ask": "Seven pockets onward this time, same circuit, and gladly: carry a sorted bundle of caravan notices to Honey at the orchard courier route, with thanks and no hurry attached to it at all.",
		"remind": "Honey at the orchard courier route. A sorted bundle of caravan notices, seven pockets onward around the ring, whenever your road passes kindly that way.",
		"target_line": "From Juniper, seven pockets round? Then yes, gladly. Tell Juniper the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the orchard courier route in warm lamplight, received like it was always expected. Juniper left a lamp burning for the road home.",
		"material": "mist", "count": 2, "coins": 283,
	},
	"inkwell_onward_mica_ninth": {
		"giver": "ring-inkwell", "target": "ring-mica",
		"after": "inkwell_onward_orrin_eighth",
		"name": "Fibre Paper for Mica, Ninth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Mica at the stone conservator bench to accept a sheet of good fibre paper, neighbour to neighbour the long way round the ring.",
		"remind": "Mica keeps the stone conservator bench. A sheet of good fibre paper for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Inkwell? Accepted with both hands. Tell Inkwell our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the stone conservator bench, door answering door the long way round. Inkwell left the threshold lamp lit for the next arrival.",
		"material": "lantern_amber", "count": 3, "coins": 284,
	},
	"tansy_onward_sorrel_ninth": {
		"giver": "ring-tansy", "target": "ring-sorrel",
		"after": "tansy_onward_rill_eighth",
		"name": "Bench Cushion for Sorrel, Ninth Ask",
		"ask": "One more door, further around than before: word to Sorrel at the quiet grove herbs that a bench cushion for tired travellers is theirs whenever your road bends seven pockets onward that way.",
		"remind": "Sorrel at the quiet grove herbs, and a bench cushion for tired travellers waiting to travel. The long way round is still a neighbourly way.",
		"target_line": "Tansy thought of us, all that way round? Then the day improves. Tell Tansy the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the quiet grove herbs: thanks, lamplight, and a promise to pass the next kindness on. Tansy counts that a fair trade, warmly.",
		"material": "bark", "count": 2, "coins": 285,
	},
	"bobbin_onward_juniper_ninth": {
		"giver": "ring-bobbin", "target": "ring-juniper",
		"after": "bobbin_onward_barley_eighth",
		"name": "Finished Cloth for Juniper, Ninth Ask",
		"ask": "Pass this onward for me, please: a strip of first finished cloth, for Juniper at the route clerk notices. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Juniper at the route clerk notices. Pass a strip of first finished cloth onward whenever you pass their pocket; thanks travel with it.",
		"target_line": "Passed onward from Bobbin? That is the best kind. Tell Bobbin it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the route clerk notices and is already talked of as something to pass on. Bobbin smiled and left the light on.",
		"material": "stew", "count": 1, "coins": 286,
	},
	"pollen_onward_inkwell_ninth": {
		"giver": "ring-pollen", "target": "ring-inkwell",
		"after": "pollen_onward_slate_eighth",
		"name": "Blossom Sprig for Inkwell, Ninth Ask",
		"ask": "Kindness has reached me often enough; now it travels on. Carry a sprig of blossom, handled gently to Inkwell at the paper-making vats, and tell them the thanks come with it, warm and unhurried.",
		"remind": "Inkwell keeps the paper-making vats. A sprig of blossom, handled gently, carried onward with thanks, whenever your road bends that way.",
		"target_line": "Neighbour to neighbour, from Pollen? Gladly, and tell Pollen the thanks go back with interest paid in lamplight, the long way home.",
		"done": "Word delivered and gift received at the paper-making vats, both readings of the day kept side by side. Pollen put the warm kettle on by lamplight.",
		"material": "wickthread", "count": 2, "coins": 287,
	},
}

## Tenth asks: one more chain-gated errand per resident on
## ring_ask10_/ring_met10_/ring_done10_ keys, pairings seven
## pockets onward around the ring and crossed between the two
## circuits -- the crossed mate of the ninth round's shift,
## left clean for this round by that wave. Audited against
## rounds one to nine (180 pairings): no giver->target pair
## repeats, no two residents are sent to each other within
## this round, each target is visited once, and nobody is
## sent to themselves. Crossing circuits each step weaves
## the two same-circuit loops into two mixed loops of ten,
## so kindness now travels both circuits before home.
const TENTH_QUESTS := {
	"orrin_onward_tansy_tenth": {
		"giver": "ring-orrin", "target": "ring-tansy",
		"after": "orrin_onward_ash_ninth",
		"name": "Dawn Cloud Line for Tansy, Tenth Ask",
		"ask": "Seven pockets onward and across to the other circuit this time, and gladly: carry a dawn cloud-line reading, pencilled fair to Tansy at the rootwalk rest stop, with thanks and no hurry attached to it at all.",
		"remind": "Tansy at the rootwalk rest stop. A dawn cloud-line reading, pencilled fair, seven pockets onward and across the ring, whenever your road passes kindly that way.",
		"target_line": "From Orrin, seven pockets round and across? Then yes, gladly. Tell Orrin the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the rootwalk rest stop in warm lamplight, received like it was always expected. Orrin left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 288,
	},
	"rill_onward_bobbin_tenth": {
		"giver": "ring-rill", "target": "ring-bobbin",
		"after": "rill_onward_spindle_ninth",
		"name": "Fountain Cup for Bobbin, Tenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Bobbin at the silk-terrace loom to accept a cup of first fountain water, still cool, neighbour to neighbour across the ring the long way round.",
		"remind": "Bobbin keeps the silk-terrace loom. A cup of first fountain water, still cool for them, no hurry on it at all, whenever the ring road is kind to your feet.",
		"target_line": "For us, from Rill? Accepted with both hands. Tell Rill our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the silk-terrace loom, door answering door across the circuits. Rill left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 289,
	},
	"barley_onward_pollen_tenth": {
		"giver": "ring-barley", "target": "ring-pollen",
		"after": "barley_onward_crabapple_ninth",
		"name": "Seed Rows Note for Pollen, Tenth Ask",
		"ask": "One more door, further around than before: word to Pollen at the orchard blossoms that a note of the strongest seed rows is theirs whenever your road bends seven pockets onward and across that way.",
		"remind": "Pollen at the orchard blossoms, and a note of the strongest seed rows waiting to travel. The long way round is still a neighbourly way to arrive.",
		"target_line": "Barley thought of us, all that way round? Then the day improves. Tell Barley the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the orchard blossoms: thanks, lamplight, and a promise to pass the next kindness on. Barley counts that a fair trade, warmly.",
		"material": "lantern_amber", "count": 3, "coins": 290,
	},
	"slate_onward_lark_tenth": {
		"giver": "ring-slate", "target": "ring-lark",
		"after": "slate_onward_orrin_ninth",
		"name": "Survey Margin for Lark, Tenth Ask",
		"ask": "Pass this onward for me, please: a pencil margin note from the survey, for Lark at the trail mending path. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Lark at the trail mending path. Pass a pencil margin note from the survey onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Slate? That is the best kind. Tell Slate it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the trail mending path and is already talked of as something to pass on. Slate smiled and left the light on.",
		"material": "bark", "count": 2, "coins": 291,
	},
	"clover_onward_pearl_tenth": {
		"giver": "ring-clover", "target": "ring-pearl",
		"after": "clover_onward_rill_ninth",
		"name": "Moss Pad for Pearl, Tenth Ask",
		"ask": "Kindness has reached me often enough; now it travels on across the circuits. Carry a pad of grove-edge moss, freshly lifted to Pearl at the reed basketmaking, and tell them the thanks come with it, warm and unhurried.",
		"remind": "Pearl keeps the reed basketmaking. A pad of grove-edge moss, freshly lifted, carried onward across the circuits with thanks, whenever your road bends that way.",
		"target_line": "Neighbour to neighbour, from Clover? Gladly, and tell Clover the thanks go back with interest paid in lamplight, the long way home.",
		"done": "Word delivered and gift received at the reed basketmaking, both readings of the day kept side by side. Clover put the warm kettle on by lamplight.",
		"material": "stew", "count": 1, "coins": 292,
	},
	"copper_onward_honey_tenth": {
		"giver": "ring-copper", "target": "ring-honey",
		"after": "copper_onward_barley_ninth",
		"name": "Brass Corner Caps for Honey, Tenth Ask",
		"ask": "Seven pockets onward and across to the other circuit this time, and gladly: carry a set of brass corner caps, polished bright to Honey at the orchard courier route, with thanks and no hurry attached to it at all.",
		"remind": "Honey at the orchard courier route. A set of brass corner caps, polished bright, seven pockets onward and across the ring, whenever your road passes kindly that way.",
		"target_line": "From Copper, seven pockets round and across? Then yes, gladly. Tell Copper the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the orchard courier route in warm lamplight, received like it was always expected. Copper left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 293,
	},
	"fable_onward_mica_tenth": {
		"giver": "ring-fable", "target": "ring-mica",
		"after": "fable_onward_slate_ninth",
		"name": "Weather Page for Mica, Tenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Mica at the stone conservator bench to accept a copied page of kind weather lore, neighbour to neighbour across the ring the long way round.",
		"remind": "Mica keeps the stone conservator bench. A copied page of kind weather lore for them, no hurry on it at all, whenever the ring road is kind to your feet.",
		"target_line": "For us, from Fable? Accepted with both hands. Tell Fable our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the stone conservator bench, door answering door across the circuits. Fable left the threshold lamp lit for the next arrival.",
		"material": "feather", "count": 3, "coins": 294,
	},
	"ash_onward_sorrel_tenth": {
		"giver": "ring-ash", "target": "ring-sorrel",
		"after": "ash_onward_clover_ninth",
		"name": "Vine Ties for Sorrel, Tenth Ask",
		"ask": "One more door, further around than before: word to Sorrel at the quiet grove herbs that a bundle of soft vine ties is theirs whenever your road bends seven pockets onward and across that way.",
		"remind": "Sorrel at the quiet grove herbs, and a bundle of soft vine ties waiting to travel. The long way round is still a neighbourly way to arrive.",
		"target_line": "Ash thought of us, all that way round? Then the day improves. Tell Ash the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the quiet grove herbs: thanks, lamplight, and a promise to pass the next kindness on. Ash counts that a fair trade, warmly.",
		"material": "mist", "count": 2, "coins": 295,
	},
	"spindle_onward_juniper_tenth": {
		"giver": "ring-spindle", "target": "ring-juniper",
		"after": "spindle_onward_copper_ninth",
		"name": "Marker Thread for Juniper, Tenth Ask",
		"ask": "Pass this onward for me, please: a length of dyed marker thread, for Juniper at the route clerk notices. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Juniper at the route clerk notices. Pass a length of dyed marker thread onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Spindle? That is the best kind. Tell Spindle it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the route clerk notices and is already talked of as something to pass on. Spindle smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 296,
	},
	"crabapple_onward_inkwell_tenth": {
		"giver": "ring-crabapple", "target": "ring-inkwell",
		"after": "crabapple_onward_fable_ninth",
		"name": "Keeper Apples for Inkwell, Tenth Ask",
		"ask": "Kindness has reached me often enough; now it travels on across the circuits. Carry a small crate of keeper apples to Inkwell at the paper-making vats, and tell them the thanks come with it, warm and unhurried.",
		"remind": "Inkwell keeps the paper-making vats. A small crate of keeper apples, carried onward across the circuits with thanks, whenever your road bends that way.",
		"target_line": "Neighbour to neighbour, from Crabapple? Gladly, and tell Crabapple the thanks go back with interest paid in lamplight, the long way home.",
		"done": "Word delivered and gift received at the paper-making vats, both readings of the day kept side by side. Crabapple put the warm kettle on by lamplight.",
		"material": "bark", "count": 2, "coins": 297,
	},
	"lark_onward_ash_tenth": {
		"giver": "ring-lark", "target": "ring-ash",
		"after": "lark_onward_tansy_ninth",
		"name": "Trail Reeds for Ash, Tenth Ask",
		"ask": "Seven pockets onward and across to the other circuit this time, and gladly: carry a bundle of cleared trail reeds to Ash at the rootwalk vines, with thanks and no hurry attached to it at all.",
		"remind": "Ash at the rootwalk vines. A bundle of cleared trail reeds, seven pockets onward and across the ring, whenever your road passes kindly that way.",
		"target_line": "From Lark, seven pockets round and across? Then yes, gladly. Tell Lark the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the rootwalk vines in warm lamplight, received like it was always expected. Lark left a lamp burning for the road home.",
		"material": "stew", "count": 1, "coins": 298,
	},
	"pearl_onward_spindle_tenth": {
		"giver": "ring-pearl", "target": "ring-spindle",
		"after": "pearl_onward_bobbin_ninth",
		"name": "Reed Basket for Spindle, Tenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Spindle at the thread-dyeing terrace to accept a woven reed basket, snug-handled, neighbour to neighbour across the ring the long way round.",
		"remind": "Spindle keeps the thread-dyeing terrace. A woven reed basket, snug-handled for them, no hurry on it at all, whenever the ring road is kind to your feet.",
		"target_line": "For us, from Pearl? Accepted with both hands. Tell Pearl our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the thread-dyeing terrace, door answering door across the circuits. Pearl left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 299,
	},
	"honey_onward_crabapple_tenth": {
		"giver": "ring-honey", "target": "ring-crabapple",
		"after": "honey_onward_pollen_ninth",
		"name": "Orchard Honey for Crabapple, Tenth Ask",
		"ask": "One more door, further around than before: word to Crabapple at the orchard fruit sorting that a jar of orchard honey, sealed with wax is theirs whenever your road bends seven pockets onward and across that way.",
		"remind": "Crabapple at the orchard fruit sorting, and a jar of orchard honey, sealed with wax waiting to travel. The long way round is still a neighbourly way to arrive.",
		"target_line": "Honey thought of us, all that way round? Then the day improves. Tell Honey the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the orchard fruit sorting: thanks, lamplight, and a promise to pass the next kindness on. Honey counts that a fair trade, warmly.",
		"material": "feather", "count": 3, "coins": 300,
	},
	"mica_onward_orrin_tenth": {
		"giver": "ring-mica", "target": "ring-orrin",
		"after": "mica_onward_lark_ninth",
		"name": "Drying Stone for Orrin, Tenth Ask",
		"ask": "Pass this onward for me, please: a flat drying stone, sun-warmed, for Orrin at the north weather watch. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Orrin at the north weather watch. Pass a flat drying stone, sun-warmed onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Mica? That is the best kind. Tell Mica it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the north weather watch and is already talked of as something to pass on. Mica smiled and left the light on.",
		"material": "mist", "count": 2, "coins": 301,
	},
	"sorrel_onward_rill_tenth": {
		"giver": "ring-sorrel", "target": "ring-rill",
		"after": "sorrel_onward_pearl_ninth",
		"name": "Herb Sachet for Rill, Tenth Ask",
		"ask": "Kindness has reached me often enough; now it travels on across the circuits. Carry a sachet of grove herbs, tied twice to Rill at the quiet fountain waters, and tell them the thanks come with it, warm and unhurried.",
		"remind": "Rill keeps the quiet fountain waters. A sachet of grove herbs, tied twice, carried onward across the circuits with thanks, whenever your road bends that way.",
		"target_line": "Neighbour to neighbour, from Sorrel? Gladly, and tell Sorrel the thanks go back with interest paid in lamplight, the long way home.",
		"done": "Word delivered and gift received at the quiet fountain waters, both readings of the day kept side by side. Sorrel put the warm kettle on by lamplight.",
		"material": "lantern_amber", "count": 3, "coins": 302,
	},
	"juniper_onward_barley_tenth": {
		"giver": "ring-juniper", "target": "ring-barley",
		"after": "juniper_onward_honey_ninth",
		"name": "Caravan Notices for Barley, Tenth Ask",
		"ask": "Seven pockets onward and across to the other circuit this time, and gladly: carry a sorted bundle of caravan notices to Barley at the seed store trays, with thanks and no hurry attached to it at all.",
		"remind": "Barley at the seed store trays. A sorted bundle of caravan notices, seven pockets onward and across the ring, whenever your road passes kindly that way.",
		"target_line": "From Juniper, seven pockets round and across? Then yes, gladly. Tell Juniper the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the seed store trays in warm lamplight, received like it was always expected. Juniper left a lamp burning for the road home.",
		"material": "bark", "count": 2, "coins": 303,
	},
	"inkwell_onward_slate_tenth": {
		"giver": "ring-inkwell", "target": "ring-slate",
		"after": "inkwell_onward_mica_ninth",
		"name": "Fibre Paper for Slate, Tenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Slate at the south field notes to accept a sheet of good fibre paper, neighbour to neighbour across the ring the long way round.",
		"remind": "Slate keeps the south field notes. A sheet of good fibre paper for them, no hurry on it at all, whenever the ring road is kind to your feet.",
		"target_line": "For us, from Inkwell? Accepted with both hands. Tell Inkwell our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the south field notes, door answering door across the circuits. Inkwell left the threshold lamp lit for the next arrival.",
		"material": "stew", "count": 1, "coins": 304,
	},
	"tansy_onward_clover_tenth": {
		"giver": "ring-tansy", "target": "ring-clover",
		"after": "tansy_onward_sorrel_ninth",
		"name": "Bench Cushion for Clover, Tenth Ask",
		"ask": "One more door, further around than before: word to Clover at the quiet moss grove that a bench cushion for tired travellers is theirs whenever your road bends seven pockets onward and across that way.",
		"remind": "Clover at the quiet moss grove, and a bench cushion for tired travellers waiting to travel. The long way round is still a neighbourly way to arrive.",
		"target_line": "Tansy thought of us, all that way round? Then the day improves. Tell Tansy the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the quiet moss grove: thanks, lamplight, and a promise to pass the next kindness on. Tansy counts that a fair trade, warmly.",
		"material": "wickthread", "count": 2, "coins": 305,
	},
	"bobbin_onward_copper_tenth": {
		"giver": "ring-bobbin", "target": "ring-copper",
		"after": "bobbin_onward_juniper_ninth",
		"name": "Finished Cloth for Copper, Tenth Ask",
		"ask": "Pass this onward for me, please: a strip of first finished cloth, for Copper at the wheelwright yard. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Copper at the wheelwright yard. Pass a strip of first finished cloth onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Bobbin? That is the best kind. Tell Bobbin it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the wheelwright yard and is already talked of as something to pass on. Bobbin smiled and left the light on.",
		"material": "feather", "count": 3, "coins": 306,
	},
	"pollen_onward_fable_tenth": {
		"giver": "ring-pollen", "target": "ring-fable",
		"after": "pollen_onward_inkwell_ninth",
		"name": "Blossom Sprig for Fable, Tenth Ask",
		"ask": "Kindness has reached me often enough; now it travels on across the circuits. Carry a sprig of blossom, handled gently to Fable at the manuscript shelves, and tell them the thanks come with it, warm and unhurried.",
		"remind": "Fable keeps the manuscript shelves. A sprig of blossom, handled gently, carried onward across the circuits with thanks, whenever your road bends that way.",
		"target_line": "Neighbour to neighbour, from Pollen? Gladly, and tell Pollen the thanks go back with interest paid in lamplight, the long way home.",
		"done": "Word delivered and gift received at the manuscript shelves, both readings of the day kept side by side. Pollen put the warm kettle on by lamplight.",
		"material": "mist", "count": 2, "coins": 307,
	},
}

## Eleventh asks: one more chain-gated errand per resident on
## ring_ask11_/ring_met11_/ring_done11_ keys, pairings six
## pockets onward around the ring in the same circuit. Six
## shares a factor with the ten pockets, so each circuit
## closes in two loops of five; audited against rounds one
## to ten (200 pairings): no giver->target pair repeats, no
## two residents are sent to each other within this round,
## each target is visited once, and nobody is sent to
## themselves. The crossed mate of this shift is left clean
## for a future twelfth round.
const ELEVENTH_QUESTS := {
	"orrin_onward_fable_eleventh": {
		"giver": "ring-orrin", "target": "ring-fable",
		"after": "orrin_onward_tansy_tenth",
		"name": "Late Cloud Line for Fable, Eleventh Ask",
		"ask": "Six pockets onward this time, same circuit, and gladly: carry a late cloud-line reading, pencilled fair to Fable at the manuscript shelves, with thanks and no hurry attached to it at all.",
		"remind": "Fable at the manuscript shelves. A late cloud-line reading, pencilled fair, six pockets onward around the ring, whenever your road passes kindly that way.",
		"target_line": "From Orrin, six pockets round? Then yes, gladly. Tell Orrin the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the manuscript shelves in warm lamplight, received like it was always expected. Orrin left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 308,
	},
	"rill_onward_ash_eleventh": {
		"giver": "ring-rill", "target": "ring-ash",
		"after": "rill_onward_bobbin_tenth",
		"name": "Fountain Cup for Ash, Eleventh Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Ash at the rootwalk vines to accept a cup of first fountain water, still cool, neighbour to neighbour the long way round the ring.",
		"remind": "Ash keeps the rootwalk vines. A cup of first fountain water, still cool for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Rill? Accepted with both hands. Tell Rill our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the rootwalk vines, door answering door the long way round. Rill left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 309,
	},
	"barley_onward_spindle_eleventh": {
		"giver": "ring-barley", "target": "ring-spindle",
		"after": "barley_onward_pollen_tenth",
		"name": "Seed Rows Note for Spindle, Eleventh Ask",
		"ask": "One more door, further around than before: word to Spindle at the thread-dyeing terrace that a note of the strongest seed rows is theirs whenever your road bends six pockets onward that way.",
		"remind": "Spindle at the thread-dyeing terrace, and a note of the strongest seed rows waiting to travel. The long way round is still a neighbourly way to arrive.",
		"target_line": "Barley thought of us, all that way round? Then the day improves. Tell Barley the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the thread-dyeing terrace: thanks, lamplight, and a promise to pass the next kindness on. Barley counts that a fair trade, warmly.",
		"material": "stew", "count": 1, "coins": 310,
	},
	"slate_onward_crabapple_eleventh": {
		"giver": "ring-slate", "target": "ring-crabapple",
		"after": "slate_onward_lark_tenth",
		"name": "Survey Margin for Crabapple, Eleventh Ask",
		"ask": "Pass this onward for me, please: a pencil margin note from the survey, for Crabapple at the orchard fruit sorting. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Crabapple at the orchard fruit sorting. Pass a pencil margin note from the survey onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Slate? That is the best kind. Tell Slate it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the orchard fruit sorting and is already talked of as something to pass on. Slate smiled and left the light on.",
		"material": "wickthread", "count": 2, "coins": 311,
	},
	"clover_onward_orrin_eleventh": {
		"giver": "ring-clover", "target": "ring-orrin",
		"after": "clover_onward_pearl_tenth",
		"name": "Moss Pad for Orrin, Eleventh Ask",
		"ask": "Six pockets onward this time, same circuit, and gladly: carry a pad of grove-edge moss, freshly lifted to Orrin at the north weather watch, with thanks and no hurry attached to it at all.",
		"remind": "Orrin at the north weather watch. A pad of grove-edge moss, freshly lifted, six pockets onward around the ring, whenever your road passes kindly that way.",
		"target_line": "From Clover, six pockets round? Then yes, gladly. Tell Clover the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the north weather watch in warm lamplight, received like it was always expected. Clover left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 312,
	},
	"copper_onward_rill_eleventh": {
		"giver": "ring-copper", "target": "ring-rill",
		"after": "copper_onward_honey_tenth",
		"name": "Brass Corner Caps for Rill, Eleventh Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Rill at the quiet fountain waters to accept a set of brass corner caps, polished bright, neighbour to neighbour the long way round the ring.",
		"remind": "Rill keeps the quiet fountain waters. A set of brass corner caps, polished bright for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Copper? Accepted with both hands. Tell Copper our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the quiet fountain waters, door answering door the long way round. Copper left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 313,
	},
	"fable_onward_barley_eleventh": {
		"giver": "ring-fable", "target": "ring-barley",
		"after": "fable_onward_mica_tenth",
		"name": "Weather Page for Barley, Eleventh Ask",
		"ask": "One more door, further around than before: word to Barley at the seed store trays that a copied page of kind weather lore is theirs whenever your road bends six pockets onward that way.",
		"remind": "Barley at the seed store trays, and a copied page of kind weather lore waiting to travel. The long way round is still a neighbourly way to arrive.",
		"target_line": "Fable thought of us, all that way round? Then the day improves. Tell Fable the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the seed store trays: thanks, lamplight, and a promise to pass the next kindness on. Fable counts that a fair trade, warmly.",
		"material": "lantern_amber", "count": 3, "coins": 314,
	},
	"ash_onward_slate_eleventh": {
		"giver": "ring-ash", "target": "ring-slate",
		"after": "ash_onward_sorrel_tenth",
		"name": "Vine Ties for Slate, Eleventh Ask",
		"ask": "Pass this onward for me, please: a bundle of soft vine ties, for Slate at the south field notes. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Slate at the south field notes. Pass a bundle of soft vine ties onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Ash? That is the best kind. Tell Ash it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the south field notes and is already talked of as something to pass on. Ash smiled and left the light on.",
		"material": "bark", "count": 2, "coins": 315,
	},
	"spindle_onward_clover_eleventh": {
		"giver": "ring-spindle", "target": "ring-clover",
		"after": "spindle_onward_juniper_tenth",
		"name": "Marker Thread for Clover, Eleventh Ask",
		"ask": "Six pockets onward this time, same circuit, and gladly: carry a length of dyed marker thread to Clover at the quiet moss grove, with thanks and no hurry attached to it at all.",
		"remind": "Clover at the quiet moss grove. A length of dyed marker thread, six pockets onward around the ring, whenever your road passes kindly that way.",
		"target_line": "From Spindle, six pockets round? Then yes, gladly. Tell Spindle the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the quiet moss grove in warm lamplight, received like it was always expected. Spindle left a lamp burning for the road home.",
		"material": "stew", "count": 1, "coins": 316,
	},
	"crabapple_onward_copper_eleventh": {
		"giver": "ring-crabapple", "target": "ring-copper",
		"after": "crabapple_onward_inkwell_tenth",
		"name": "Keeper Apples for Copper, Eleventh Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Copper at the wheelwright yard to accept a small crate of keeper apples, neighbour to neighbour the long way round the ring.",
		"remind": "Copper keeps the wheelwright yard. A small crate of keeper apples for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Crabapple? Accepted with both hands. Tell Crabapple our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the wheelwright yard, door answering door the long way round. Crabapple left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 317,
	},
	"lark_onward_inkwell_eleventh": {
		"giver": "ring-lark", "target": "ring-inkwell",
		"after": "lark_onward_ash_tenth",
		"name": "Trail Reeds for Inkwell, Eleventh Ask",
		"ask": "One more door, further around than before: word to Inkwell at the paper-making vats that a bundle of cleared trail reeds is theirs whenever your road bends six pockets onward that way.",
		"remind": "Inkwell at the paper-making vats, and a bundle of cleared trail reeds waiting to travel. The long way round is still a neighbourly way to arrive.",
		"target_line": "Lark thought of us, all that way round? Then the day improves. Tell Lark the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the paper-making vats: thanks, lamplight, and a promise to pass the next kindness on. Lark counts that a fair trade, warmly.",
		"material": "feather", "count": 3, "coins": 318,
	},
	"pearl_onward_tansy_eleventh": {
		"giver": "ring-pearl", "target": "ring-tansy",
		"after": "pearl_onward_spindle_tenth",
		"name": "Reed Basket for Tansy, Eleventh Ask",
		"ask": "Pass this onward for me, please: a woven reed basket, snug-handled, for Tansy at the rootwalk rest stop. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Tansy at the rootwalk rest stop. Pass a woven reed basket, snug-handled onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Pearl? That is the best kind. Tell Pearl it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the rootwalk rest stop and is already talked of as something to pass on. Pearl smiled and left the light on.",
		"material": "mist", "count": 2, "coins": 319,
	},
	"honey_onward_bobbin_eleventh": {
		"giver": "ring-honey", "target": "ring-bobbin",
		"after": "honey_onward_crabapple_tenth",
		"name": "Orchard Honey for Bobbin, Eleventh Ask",
		"ask": "Six pockets onward this time, same circuit, and gladly: carry a jar of orchard honey, sealed with wax to Bobbin at the silk-terrace loom, with thanks and no hurry attached to it at all.",
		"remind": "Bobbin at the silk-terrace loom. A jar of orchard honey, sealed with wax, six pockets onward around the ring, whenever your road passes kindly that way.",
		"target_line": "From Honey, six pockets round? Then yes, gladly. Tell Honey the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the silk-terrace loom in warm lamplight, received like it was always expected. Honey left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 320,
	},
	"mica_onward_pollen_eleventh": {
		"giver": "ring-mica", "target": "ring-pollen",
		"after": "mica_onward_orrin_tenth",
		"name": "Drying Stone for Pollen, Eleventh Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Pollen at the orchard blossoms to accept a flat drying stone, sun-warmed, neighbour to neighbour the long way round the ring.",
		"remind": "Pollen keeps the orchard blossoms. A flat drying stone, sun-warmed for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Mica? Accepted with both hands. Tell Mica our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the orchard blossoms, door answering door the long way round. Mica left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 321,
	},
	"sorrel_onward_lark_eleventh": {
		"giver": "ring-sorrel", "target": "ring-lark",
		"after": "sorrel_onward_rill_tenth",
		"name": "Herb Sachet for Lark, Eleventh Ask",
		"ask": "One more door, further around than before: word to Lark at the trail mending path that a sachet of grove herbs, tied twice is theirs whenever your road bends six pockets onward that way.",
		"remind": "Lark at the trail mending path, and a sachet of grove herbs, tied twice waiting to travel. The long way round is still a neighbourly way to arrive.",
		"target_line": "Sorrel thought of us, all that way round? Then the day improves. Tell Sorrel the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the trail mending path: thanks, lamplight, and a promise to pass the next kindness on. Sorrel counts that a fair trade, warmly.",
		"material": "stew", "count": 1, "coins": 322,
	},
	"juniper_onward_pearl_eleventh": {
		"giver": "ring-juniper", "target": "ring-pearl",
		"after": "juniper_onward_barley_tenth",
		"name": "Caravan Notices for Pearl, Eleventh Ask",
		"ask": "Pass this onward for me, please: a sorted bundle of caravan notices, for Pearl at the reed basketmaking. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Pearl at the reed basketmaking. Pass a sorted bundle of caravan notices onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Juniper? That is the best kind. Tell Juniper it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the reed basketmaking and is already talked of as something to pass on. Juniper smiled and left the light on.",
		"material": "wickthread", "count": 2, "coins": 323,
	},
	"inkwell_onward_honey_eleventh": {
		"giver": "ring-inkwell", "target": "ring-honey",
		"after": "inkwell_onward_slate_tenth",
		"name": "Fibre Paper for Honey, Eleventh Ask",
		"ask": "Six pockets onward this time, same circuit, and gladly: carry a sheet of good fibre paper to Honey at the orchard courier route, with thanks and no hurry attached to it at all.",
		"remind": "Honey at the orchard courier route. A sheet of good fibre paper, six pockets onward around the ring, whenever your road passes kindly that way.",
		"target_line": "From Inkwell, six pockets round? Then yes, gladly. Tell Inkwell the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the orchard courier route in warm lamplight, received like it was always expected. Inkwell left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 324,
	},
	"tansy_onward_mica_eleventh": {
		"giver": "ring-tansy", "target": "ring-mica",
		"after": "tansy_onward_clover_tenth",
		"name": "Bench Cushion for Mica, Eleventh Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Mica at the stone conservator bench to accept a bench cushion for tired travellers, neighbour to neighbour the long way round the ring.",
		"remind": "Mica keeps the stone conservator bench. A bench cushion for tired travellers for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Tansy? Accepted with both hands. Tell Tansy our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the stone conservator bench, door answering door the long way round. Tansy left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 325,
	},
	"bobbin_onward_sorrel_eleventh": {
		"giver": "ring-bobbin", "target": "ring-sorrel",
		"after": "bobbin_onward_copper_tenth",
		"name": "Finished Cloth for Sorrel, Eleventh Ask",
		"ask": "One more door, further around than before: word to Sorrel at the quiet grove herbs that a strip of first finished cloth is theirs whenever your road bends six pockets onward that way.",
		"remind": "Sorrel at the quiet grove herbs, and a strip of first finished cloth waiting to travel. The long way round is still a neighbourly way to arrive.",
		"target_line": "Bobbin thought of us, all that way round? Then the day improves. Tell Bobbin the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the quiet grove herbs: thanks, lamplight, and a promise to pass the next kindness on. Bobbin counts that a fair trade, warmly.",
		"material": "lantern_amber", "count": 3, "coins": 326,
	},
	"pollen_onward_juniper_eleventh": {
		"giver": "ring-pollen", "target": "ring-juniper",
		"after": "pollen_onward_fable_tenth",
		"name": "Blossom Sprig for Juniper, Eleventh Ask",
		"ask": "Pass this onward for me, please: a sprig of blossom, handled gently, for Juniper at the route clerk notices. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Juniper at the route clerk notices. Pass a sprig of blossom, handled gently onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Pollen? That is the best kind. Tell Pollen it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the route clerk notices and is already talked of as something to pass on. Pollen smiled and left the light on.",
		"material": "bark", "count": 2, "coins": 327,
	},
}

## Twelfth asks (wave 32): one more chain-gated errand per
## resident on ring_ask12_/ring_met12_/ring_done12_ keys,
## pairings six pockets onward crossed between circuits --
## the crossed mate the eleventh round left clean. Audited
## against rounds one to eleven (220 pairings): no
## giver->target pair repeats, no two residents are sent to
## each other within this round, each target is visited
## once, and nobody is sent to themselves.
const TWELFTH_QUESTS := {
	"orrin_onward_inkwell_twelfth": {
		"giver": "ring-orrin", "target": "ring-inkwell",
		"after": "orrin_onward_fable_eleventh",
		"name": "Dawn Cloud Line for Inkwell, Twelfth Ask",
		"ask": "Six pockets onward and across to the other circuit this time, and gladly: carry a dawn cloud-line reading, inked fair to Inkwell at the paper-making vats, with thanks and no hurry attached to it at all.",
		"remind": "Inkwell at the paper-making vats. A dawn cloud-line reading, inked fair, six pockets onward and across the ring, whenever your road passes kindly that way.",
		"target_line": "From Orrin, across the ring? Then yes, gladly. Tell Orrin the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the paper-making vats in warm lamplight, received like it was always expected. Orrin left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 328,
	},
	"rill_onward_tansy_twelfth": {
		"giver": "ring-rill", "target": "ring-tansy",
		"after": "rill_onward_ash_eleventh",
		"name": "First-Light Fountain Cup for Tansy, Twelfth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Tansy at the rootwalk rest stop to accept a cup of fountain water drawn at first light, neighbour to neighbour across the ring.",
		"remind": "Tansy keeps the rootwalk rest stop. A cup of fountain water drawn at first light for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Rill? Accepted with both hands. Tell Rill our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the rootwalk rest stop, door answering door across the ring. Rill left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 329,
	},
	"barley_onward_bobbin_twelfth": {
		"giver": "ring-barley", "target": "ring-bobbin",
		"after": "barley_onward_spindle_eleventh",
		"name": "Late-Sown Rows Note for Bobbin, Twelfth Ask",
		"ask": "One more door, across the ring this time: word to Bobbin at the silk-terrace loom that a note of the late-sown seed rows is theirs whenever your road bends six pockets onward that way.",
		"remind": "Bobbin at the silk-terrace loom, and a note of the late-sown seed rows waiting to travel. The crossed way round is still a neighbourly way to arrive.",
		"target_line": "Barley thought of us, all that way round? Then the day improves. Tell Barley the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the silk-terrace loom: thanks, lamplight, and a promise to pass the next kindness on. Barley counts that a fair trade, warmly.",
		"material": "stew", "count": 1, "coins": 330,
	},
	"slate_onward_pollen_twelfth": {
		"giver": "ring-slate", "target": "ring-pollen",
		"after": "slate_onward_crabapple_eleventh",
		"name": "Ruled Survey Margin for Pollen, Twelfth Ask",
		"ask": "Pass this onward for me, please: a survey margin note, ruled straight, for Pollen at the orchard blossoms. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Pollen at the orchard blossoms. Pass a survey margin note, ruled straight onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Slate? That is the best kind. Tell Slate it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the orchard blossoms and is already talked of as something to pass on. Slate smiled and left the light on.",
		"material": "wickthread", "count": 2, "coins": 331,
	},
	"clover_onward_lark_twelfth": {
		"giver": "ring-clover", "target": "ring-lark",
		"after": "clover_onward_orrin_eleventh",
		"name": "Grove-Edge Moss Pad for Lark, Twelfth Ask",
		"ask": "Six pockets onward and across to the other circuit this time, and gladly: carry a moss pad from the grove soft edge, freshly lifted to Lark at the trail mending path, with thanks and no hurry attached to it at all.",
		"remind": "Lark at the trail mending path. A moss pad from the grove soft edge, freshly lifted, six pockets onward and across the ring, whenever your road passes kindly that way.",
		"target_line": "From Clover, across the ring? Then yes, gladly. Tell Clover the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the trail mending path in warm lamplight, received like it was always expected. Clover left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 332,
	},
	"copper_onward_pearl_twelfth": {
		"giver": "ring-copper", "target": "ring-pearl",
		"after": "copper_onward_rill_eleventh",
		"name": "Brass Hinge Pins for Pearl, Twelfth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Pearl at the reed basketmaking to accept a set of brass hinge pins, polished bright, neighbour to neighbour across the ring.",
		"remind": "Pearl keeps the reed basketmaking. A set of brass hinge pins, polished bright for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Copper? Accepted with both hands. Tell Copper our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the reed basketmaking, door answering door across the ring. Copper left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 333,
	},
	"fable_onward_honey_twelfth": {
		"giver": "ring-fable", "target": "ring-honey",
		"after": "fable_onward_barley_eleventh",
		"name": "Fair-Weather Page for Honey, Twelfth Ask",
		"ask": "One more door, across the ring this time: word to Honey at the orchard courier route that a copied page of fair-weather lore is theirs whenever your road bends six pockets onward that way.",
		"remind": "Honey at the orchard courier route, and a copied page of fair-weather lore waiting to travel. The crossed way round is still a neighbourly way to arrive.",
		"target_line": "Fable thought of us, all that way round? Then the day improves. Tell Fable the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the orchard courier route: thanks, lamplight, and a promise to pass the next kindness on. Fable counts that a fair trade, warmly.",
		"material": "lantern_amber", "count": 3, "coins": 334,
	},
	"ash_onward_mica_twelfth": {
		"giver": "ring-ash", "target": "ring-mica",
		"after": "ash_onward_slate_eleventh",
		"name": "Supple Vine Ties for Mica, Twelfth Ask",
		"ask": "Pass this onward for me, please: a bundle of vine ties, soaked supple, for Mica at the stone conservator bench. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Mica at the stone conservator bench. Pass a bundle of vine ties, soaked supple onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Ash? That is the best kind. Tell Ash it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the stone conservator bench and is already talked of as something to pass on. Ash smiled and left the light on.",
		"material": "bark", "count": 2, "coins": 335,
	},
	"spindle_onward_sorrel_twelfth": {
		"giver": "ring-spindle", "target": "ring-sorrel",
		"after": "spindle_onward_clover_eleventh",
		"name": "Undyed Marker Thread for Sorrel, Twelfth Ask",
		"ask": "Six pockets onward and across to the other circuit this time, and gladly: carry a length of undyed marker thread to Sorrel at the quiet grove herbs, with thanks and no hurry attached to it at all.",
		"remind": "Sorrel at the quiet grove herbs. A length of undyed marker thread, six pockets onward and across the ring, whenever your road passes kindly that way.",
		"target_line": "From Spindle, across the ring? Then yes, gladly. Tell Spindle the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the quiet grove herbs in warm lamplight, received like it was always expected. Spindle left a lamp burning for the road home.",
		"material": "stew", "count": 1, "coins": 336,
	},
	"crabapple_onward_juniper_twelfth": {
		"giver": "ring-crabapple", "target": "ring-juniper",
		"after": "crabapple_onward_copper_eleventh",
		"name": "Windfall Apples for Juniper, Twelfth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Juniper at the route clerk notices to accept a small crate of windfall apples, neighbour to neighbour across the ring.",
		"remind": "Juniper keeps the route clerk notices. A small crate of windfall apples for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Crabapple? Accepted with both hands. Tell Crabapple our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the route clerk notices, door answering door across the ring. Crabapple left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 337,
	},
	"lark_onward_fable_twelfth": {
		"giver": "ring-lark", "target": "ring-fable",
		"after": "lark_onward_inkwell_eleventh",
		"name": "Clean-Cut Trail Reeds for Fable, Twelfth Ask",
		"ask": "One more door, across the ring this time: word to Fable at the manuscript shelves that a bundle of trail reeds, cut clean is theirs whenever your road bends six pockets onward that way.",
		"remind": "Fable at the manuscript shelves, and a bundle of trail reeds, cut clean waiting to travel. The crossed way round is still a neighbourly way to arrive.",
		"target_line": "Lark thought of us, all that way round? Then the day improves. Tell Lark the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the manuscript shelves: thanks, lamplight, and a promise to pass the next kindness on. Lark counts that a fair trade, warmly.",
		"material": "feather", "count": 3, "coins": 338,
	},
	"pearl_onward_ash_twelfth": {
		"giver": "ring-pearl", "target": "ring-ash",
		"after": "pearl_onward_tansy_eleventh",
		"name": "Woven Reed Tray for Ash, Twelfth Ask",
		"ask": "Pass this onward for me, please: a woven reed tray, snug-handled, for Ash at the rootwalk vines. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Ash at the rootwalk vines. Pass a woven reed tray, snug-handled onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Pearl? That is the best kind. Tell Pearl it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the rootwalk vines and is already talked of as something to pass on. Pearl smiled and left the light on.",
		"material": "mist", "count": 2, "coins": 339,
	},
	"honey_onward_spindle_twelfth": {
		"giver": "ring-honey", "target": "ring-spindle",
		"after": "honey_onward_bobbin_eleventh",
		"name": "Blossom Honey for Spindle, Twelfth Ask",
		"ask": "Six pockets onward and across to the other circuit this time, and gladly: carry a jar of blossom honey, sealed with wax to Spindle at the thread-dyeing terrace, with thanks and no hurry attached to it at all.",
		"remind": "Spindle at the thread-dyeing terrace. A jar of blossom honey, sealed with wax, six pockets onward and across the ring, whenever your road passes kindly that way.",
		"target_line": "From Honey, across the ring? Then yes, gladly. Tell Honey the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the thread-dyeing terrace in warm lamplight, received like it was always expected. Honey left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 340,
	},
	"mica_onward_crabapple_twelfth": {
		"giver": "ring-mica", "target": "ring-crabapple",
		"after": "mica_onward_pollen_eleventh",
		"name": "Sun-Warmed Whetstone for Crabapple, Twelfth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Crabapple at the orchard fruit sorting to accept a flat whetstone, sun-warmed, neighbour to neighbour across the ring.",
		"remind": "Crabapple keeps the orchard fruit sorting. A flat whetstone, sun-warmed for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Mica? Accepted with both hands. Tell Mica our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the orchard fruit sorting, door answering door across the ring. Mica left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 341,
	},
	"sorrel_onward_orrin_twelfth": {
		"giver": "ring-sorrel", "target": "ring-orrin",
		"after": "sorrel_onward_lark_eleventh",
		"name": "Twice-Tied Herb Sachet for Orrin, Twelfth Ask",
		"ask": "One more door, across the ring this time: word to Orrin at the north weather watch that a sachet of grove herbs, tied twice is theirs whenever your road bends six pockets onward that way.",
		"remind": "Orrin at the north weather watch, and a sachet of grove herbs, tied twice waiting to travel. The crossed way round is still a neighbourly way to arrive.",
		"target_line": "Sorrel thought of us, all that way round? Then the day improves. Tell Sorrel the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the north weather watch: thanks, lamplight, and a promise to pass the next kindness on. Sorrel counts that a fair trade, warmly.",
		"material": "stew", "count": 1, "coins": 342,
	},
	"juniper_onward_rill_twelfth": {
		"giver": "ring-juniper", "target": "ring-rill",
		"after": "juniper_onward_pearl_eleventh",
		"name": "Sorted Road Notices for Rill, Twelfth Ask",
		"ask": "Pass this onward for me, please: a sorted bundle of road notices, for Rill at the quiet fountain waters. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Rill at the quiet fountain waters. Pass a sorted bundle of road notices onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Juniper? That is the best kind. Tell Juniper it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the quiet fountain waters and is already talked of as something to pass on. Juniper smiled and left the light on.",
		"material": "wickthread", "count": 2, "coins": 343,
	},
	"inkwell_onward_barley_twelfth": {
		"giver": "ring-inkwell", "target": "ring-barley",
		"after": "inkwell_onward_honey_eleventh",
		"name": "Smooth Fibre Paper for Barley, Twelfth Ask",
		"ask": "Six pockets onward and across to the other circuit this time, and gladly: carry a sheet of smooth fibre paper to Barley at the seed store trays, with thanks and no hurry attached to it at all.",
		"remind": "Barley at the seed store trays. A sheet of smooth fibre paper, six pockets onward and across the ring, whenever your road passes kindly that way.",
		"target_line": "From Inkwell, across the ring? Then yes, gladly. Tell Inkwell the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the seed store trays in warm lamplight, received like it was always expected. Inkwell left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 344,
	},
	"tansy_onward_slate_twelfth": {
		"giver": "ring-tansy", "target": "ring-slate",
		"after": "tansy_onward_mica_eleventh",
		"name": "Folded Travelling Blanket for Slate, Twelfth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Slate at the south field notes to accept a folded travelling blanket for tired walkers, neighbour to neighbour across the ring.",
		"remind": "Slate keeps the south field notes. A folded travelling blanket for tired walkers for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Tansy? Accepted with both hands. Tell Tansy our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the south field notes, door answering door across the ring. Tansy left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 345,
	},
	"bobbin_onward_clover_twelfth": {
		"giver": "ring-bobbin", "target": "ring-clover",
		"after": "bobbin_onward_sorrel_eleventh",
		"name": "Hemmed Finished Cloth for Clover, Twelfth Ask",
		"ask": "One more door, across the ring this time: word to Clover at the quiet moss grove that a strip of finished cloth, hemmed soft is theirs whenever your road bends six pockets onward that way.",
		"remind": "Clover at the quiet moss grove, and a strip of finished cloth, hemmed soft waiting to travel. The crossed way round is still a neighbourly way to arrive.",
		"target_line": "Bobbin thought of us, all that way round? Then the day improves. Tell Bobbin the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the quiet moss grove: thanks, lamplight, and a promise to pass the next kindness on. Bobbin counts that a fair trade, warmly.",
		"material": "lantern_amber", "count": 3, "coins": 346,
	},
	"pollen_onward_copper_twelfth": {
		"giver": "ring-pollen", "target": "ring-copper",
		"after": "pollen_onward_juniper_eleventh",
		"name": "Blossom Sprig in Cloth for Copper, Twelfth Ask",
		"ask": "Pass this onward for me, please: a sprig of blossom kept in damp cloth, for Copper at the wheelwright yard. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Copper at the wheelwright yard. Pass a sprig of blossom kept in damp cloth onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Pollen? That is the best kind. Tell Pollen it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the wheelwright yard and is already talked of as something to pass on. Pollen smiled and left the light on.",
		"material": "bark", "count": 2, "coins": 347,
	},
}

## Thirteenth asks (wave 33): one more chain-gated errand per
## resident on ring_ask13_/ring_met13_/ring_done13_ keys,
## pairings eight pockets onward in the same circuit -- a
## shift no earlier round used, two doors short of a full
## turn, so the road home passes almost every door first.
## Audited against rounds one to twelve (240 pairings): no
## giver->target pair repeats, no two residents are sent to
## each other within this round, each target is visited
## once, and nobody is sent to themselves. Eight shares a
## factor with the ten pockets, so the round closes in four
## loops of five; the crossed mate of this shift is left
## clean for a future fourteenth round.
const THIRTEENTH_QUESTS := {
	"orrin_onward_spindle_thirteenth": {
		"giver": "ring-orrin", "target": "ring-spindle",
		"after": "orrin_onward_inkwell_twelfth",
		"name": "Evening Cloud Line for Spindle, Thirteenth Ask",
		"ask": "Eight pockets onward this time, same circuit, the long way round: carry an evening cloud-line reading, chalked fair to Spindle at the thread-dyeing terrace, with thanks and no hurry attached to it at all.",
		"remind": "Spindle at the thread-dyeing terrace. An evening cloud-line reading, chalked fair, eight pockets onward around the ring, whenever your road passes kindly that way.",
		"target_line": "From Orrin, eight pockets round? Then yes, gladly. Tell Orrin the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the thread-dyeing terrace in warm lamplight, received like it was always expected. Orrin left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 348,
	},
	"rill_onward_crabapple_thirteenth": {
		"giver": "ring-rill", "target": "ring-crabapple",
		"after": "rill_onward_tansy_twelfth",
		"name": "Dusk Fountain Cup for Crabapple, Thirteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Crabapple at the orchard fruit sorting to accept a cup of fountain water drawn at dusk, still cool, neighbour to neighbour the long way round the ring.",
		"remind": "Crabapple keeps the orchard fruit sorting. A cup of fountain water drawn at dusk, still cool for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Rill? Accepted with both hands. Tell Rill our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the orchard fruit sorting, door answering door the long way round. Rill left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 349,
	},
	"barley_onward_orrin_thirteenth": {
		"giver": "ring-barley", "target": "ring-orrin",
		"after": "barley_onward_bobbin_twelfth",
		"name": "Earliest Rows Note for Orrin, Thirteenth Ask",
		"ask": "One more door, further around than before: word to Orrin at the north weather watch that a note of the earliest seed rows is theirs whenever your road bends eight pockets onward that way.",
		"remind": "Orrin at the north weather watch, and a note of the earliest seed rows waiting to travel. The long way round is still a neighbourly way to arrive.",
		"target_line": "Barley thought of us, all that way round? Then the day improves. Tell Barley the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the north weather watch: thanks, lamplight, and a promise to pass the next kindness on. Barley counts that a fair trade, warmly.",
		"material": "stew", "count": 1, "coins": 350,
	},
	"slate_onward_rill_thirteenth": {
		"giver": "ring-slate", "target": "ring-rill",
		"after": "slate_onward_pollen_twelfth",
		"name": "Pencilled Survey Margin for Rill, Thirteenth Ask",
		"ask": "Pass this onward for me, please: a survey margin note, pencilled light, for Rill at the quiet fountain waters. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Rill at the quiet fountain waters. Pass a survey margin note, pencilled light onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Slate? That is the best kind. Tell Slate it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the quiet fountain waters and is already talked of as something to pass on. Slate smiled and left the light on.",
		"material": "wickthread", "count": 2, "coins": 351,
	},
	"clover_onward_barley_thirteenth": {
		"giver": "ring-clover", "target": "ring-barley",
		"after": "clover_onward_lark_twelfth",
		"name": "Dry-Edge Moss Pad for Barley, Thirteenth Ask",
		"ask": "Eight pockets onward this time, same circuit, the long way round: carry a moss pad from the grove dry edge, freshly lifted to Barley at the seed store trays, with thanks and no hurry attached to it at all.",
		"remind": "Barley at the seed store trays. A moss pad from the grove dry edge, freshly lifted, eight pockets onward around the ring, whenever your road passes kindly that way.",
		"target_line": "From Clover, eight pockets round? Then yes, gladly. Tell Clover the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the seed store trays in warm lamplight, received like it was always expected. Clover left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 352,
	},
	"copper_onward_slate_thirteenth": {
		"giver": "ring-copper", "target": "ring-slate",
		"after": "copper_onward_pearl_twelfth",
		"name": "Brass Latch Plates for Slate, Thirteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Slate at the south field notes to accept a set of brass latch plates, polished bright, neighbour to neighbour the long way round the ring.",
		"remind": "Slate keeps the south field notes. A set of brass latch plates, polished bright for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Copper? Accepted with both hands. Tell Copper our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the south field notes, door answering door the long way round. Copper left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 353,
	},
	"fable_onward_clover_thirteenth": {
		"giver": "ring-fable", "target": "ring-clover",
		"after": "fable_onward_honey_twelfth",
		"name": "Still-Air Weather Page for Clover, Thirteenth Ask",
		"ask": "One more door, further around than before: word to Clover at the quiet moss grove that a copied page of still-air weather lore is theirs whenever your road bends eight pockets onward that way.",
		"remind": "Clover at the quiet moss grove, and a copied page of still-air weather lore waiting to travel. The long way round is still a neighbourly way to arrive.",
		"target_line": "Fable thought of us, all that way round? Then the day improves. Tell Fable the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the quiet moss grove: thanks, lamplight, and a promise to pass the next kindness on. Fable counts that a fair trade, warmly.",
		"material": "lantern_amber", "count": 3, "coins": 354,
	},
	"ash_onward_copper_thirteenth": {
		"giver": "ring-ash", "target": "ring-copper",
		"after": "ash_onward_mica_twelfth",
		"name": "Long-Cut Vine Ties for Copper, Thirteenth Ask",
		"ask": "Pass this onward for me, please: a bundle of vine ties, cut long, for Copper at the wheelwright yard. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Copper at the wheelwright yard. Pass a bundle of vine ties, cut long onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Ash? That is the best kind. Tell Ash it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the wheelwright yard and is already talked of as something to pass on. Ash smiled and left the light on.",
		"material": "bark", "count": 2, "coins": 355,
	},
	"spindle_onward_fable_thirteenth": {
		"giver": "ring-spindle", "target": "ring-fable",
		"after": "spindle_onward_sorrel_twelfth",
		"name": "Twice-Dyed Marker Thread for Fable, Thirteenth Ask",
		"ask": "Eight pockets onward this time, same circuit, the long way round: carry a length of twice-dyed marker thread to Fable at the manuscript shelves, with thanks and no hurry attached to it at all.",
		"remind": "Fable at the manuscript shelves. A length of twice-dyed marker thread, eight pockets onward around the ring, whenever your road passes kindly that way.",
		"target_line": "From Spindle, eight pockets round? Then yes, gladly. Tell Spindle the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the manuscript shelves in warm lamplight, received like it was always expected. Spindle left a lamp burning for the road home.",
		"material": "stew", "count": 1, "coins": 356,
	},
	"crabapple_onward_ash_thirteenth": {
		"giver": "ring-crabapple", "target": "ring-ash",
		"after": "crabapple_onward_juniper_twelfth",
		"name": "Late Keeper Apples for Ash, Thirteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Ash at the rootwalk vines to accept a small crate of late keeper apples, neighbour to neighbour the long way round the ring.",
		"remind": "Ash keeps the rootwalk vines. A small crate of late keeper apples for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Crabapple? Accepted with both hands. Tell Crabapple our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the rootwalk vines, door answering door the long way round. Crabapple left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 357,
	},
	"lark_onward_bobbin_thirteenth": {
		"giver": "ring-lark", "target": "ring-bobbin",
		"after": "lark_onward_fable_twelfth",
		"name": "Sorted Trail Reeds for Bobbin, Thirteenth Ask",
		"ask": "One more door, further around than before: word to Bobbin at the silk-terrace loom that a bundle of trail reeds, sorted by length is theirs whenever your road bends eight pockets onward that way.",
		"remind": "Bobbin at the silk-terrace loom, and a bundle of trail reeds, sorted by length waiting to travel. The long way round is still a neighbourly way to arrive.",
		"target_line": "Lark thought of us, all that way round? Then the day improves. Tell Lark the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the silk-terrace loom: thanks, lamplight, and a promise to pass the next kindness on. Lark counts that a fair trade, warmly.",
		"material": "feather", "count": 3, "coins": 358,
	},
	"pearl_onward_pollen_thirteenth": {
		"giver": "ring-pearl", "target": "ring-pollen",
		"after": "pearl_onward_ash_twelfth",
		"name": "Woven Reed Mat for Pollen, Thirteenth Ask",
		"ask": "Pass this onward for me, please: a woven reed mat, snug-handled, for Pollen at the orchard blossoms. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Pollen at the orchard blossoms. Pass a woven reed mat, snug-handled onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Pearl? That is the best kind. Tell Pearl it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the orchard blossoms and is already talked of as something to pass on. Pearl smiled and left the light on.",
		"material": "mist", "count": 2, "coins": 359,
	},
	"honey_onward_lark_thirteenth": {
		"giver": "ring-honey", "target": "ring-lark",
		"after": "honey_onward_spindle_twelfth",
		"name": "Late Orchard Honey for Lark, Thirteenth Ask",
		"ask": "Eight pockets onward this time, same circuit, the long way round: carry a jar of late orchard honey, sealed with wax to Lark at the trail mending path, with thanks and no hurry attached to it at all.",
		"remind": "Lark at the trail mending path. A jar of late orchard honey, sealed with wax, eight pockets onward around the ring, whenever your road passes kindly that way.",
		"target_line": "From Honey, eight pockets round? Then yes, gladly. Tell Honey the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the trail mending path in warm lamplight, received like it was always expected. Honey left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 360,
	},
	"mica_onward_pearl_thirteenth": {
		"giver": "ring-mica", "target": "ring-pearl",
		"after": "mica_onward_crabapple_twelfth",
		"name": "Sun-Warmed Honing Stone for Pearl, Thirteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Pearl at the reed basketmaking to accept a flat honing stone, sun-warmed, neighbour to neighbour the long way round the ring.",
		"remind": "Pearl keeps the reed basketmaking. A flat honing stone, sun-warmed for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Mica? Accepted with both hands. Tell Mica our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the reed basketmaking, door answering door the long way round. Mica left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 361,
	},
	"sorrel_onward_honey_thirteenth": {
		"giver": "ring-sorrel", "target": "ring-honey",
		"after": "sorrel_onward_orrin_twelfth",
		"name": "Soft-Knotted Herb Sachet for Honey, Thirteenth Ask",
		"ask": "One more door, further around than before: word to Honey at the orchard courier route that a sachet of grove herbs, knotted soft is theirs whenever your road bends eight pockets onward that way.",
		"remind": "Honey at the orchard courier route, and a sachet of grove herbs, knotted soft waiting to travel. The long way round is still a neighbourly way to arrive.",
		"target_line": "Sorrel thought of us, all that way round? Then the day improves. Tell Sorrel the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the orchard courier route: thanks, lamplight, and a promise to pass the next kindness on. Sorrel counts that a fair trade, warmly.",
		"material": "stew", "count": 1, "coins": 362,
	},
	"juniper_onward_mica_thirteenth": {
		"giver": "ring-juniper", "target": "ring-mica",
		"after": "juniper_onward_rill_twelfth",
		"name": "Waystation Notices for Mica, Thirteenth Ask",
		"ask": "Pass this onward for me, please: a sorted bundle of waystation notices, for Mica at the stone conservator bench. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Mica at the stone conservator bench. Pass a sorted bundle of waystation notices onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Juniper? That is the best kind. Tell Juniper it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the stone conservator bench and is already talked of as something to pass on. Juniper smiled and left the light on.",
		"material": "wickthread", "count": 2, "coins": 363,
	},
	"inkwell_onward_sorrel_thirteenth": {
		"giver": "ring-inkwell", "target": "ring-sorrel",
		"after": "inkwell_onward_barley_twelfth",
		"name": "Pressed Fibre Paper for Sorrel, Thirteenth Ask",
		"ask": "Eight pockets onward this time, same circuit, the long way round: carry a sheet of pressed fibre paper to Sorrel at the quiet grove herbs, with thanks and no hurry attached to it at all.",
		"remind": "Sorrel at the quiet grove herbs. A sheet of pressed fibre paper, eight pockets onward around the ring, whenever your road passes kindly that way.",
		"target_line": "From Inkwell, eight pockets round? Then yes, gladly. Tell Inkwell the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the quiet grove herbs in warm lamplight, received like it was always expected. Inkwell left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 364,
	},
	"tansy_onward_juniper_thirteenth": {
		"giver": "ring-tansy", "target": "ring-juniper",
		"after": "tansy_onward_slate_twelfth",
		"name": "Quilted Seat Pad for Juniper, Thirteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Juniper at the route clerk notices to accept a quilted seat pad for tired walkers, neighbour to neighbour the long way round the ring.",
		"remind": "Juniper keeps the route clerk notices. A quilted seat pad for tired walkers for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Tansy? Accepted with both hands. Tell Tansy our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the route clerk notices, door answering door the long way round. Tansy left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 365,
	},
	"bobbin_onward_inkwell_thirteenth": {
		"giver": "ring-bobbin", "target": "ring-inkwell",
		"after": "bobbin_onward_clover_twelfth",
		"name": "Fringed Finished Cloth for Inkwell, Thirteenth Ask",
		"ask": "One more door, further around than before: word to Inkwell at the paper-making vats that a strip of finished cloth, fringed soft is theirs whenever your road bends eight pockets onward that way.",
		"remind": "Inkwell at the paper-making vats, and a strip of finished cloth, fringed soft waiting to travel. The long way round is still a neighbourly way to arrive.",
		"target_line": "Bobbin thought of us, all that way round? Then the day improves. Tell Bobbin the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the paper-making vats: thanks, lamplight, and a promise to pass the next kindness on. Bobbin counts that a fair trade, warmly.",
		"material": "lantern_amber", "count": 3, "coins": 366,
	},
	"pollen_onward_tansy_thirteenth": {
		"giver": "ring-pollen", "target": "ring-tansy",
		"after": "pollen_onward_copper_twelfth",
		"name": "Blossom Sprig in a Clay Cup for Tansy, Thirteenth Ask",
		"ask": "Pass this onward for me, please: a sprig of blossom kept in a clay cup, for Tansy at the rootwalk rest stop. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Tansy at the rootwalk rest stop. Pass a sprig of blossom kept in a clay cup onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Pollen? That is the best kind. Tell Pollen it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the rootwalk rest stop and is already talked of as something to pass on. Pollen smiled and left the light on.",
		"material": "bark", "count": 2, "coins": 367,
	},
}

## Fourteenth asks (wave 34): one more chain-gated errand per
## resident on ring_ask14_/ring_met14_/ring_done14_ keys,
## eight pockets onward crossed between circuits -- the
## crossed mate the thirteenth round left clean. Audited
## against rounds one to thirteen (260 pairings): no
## giver->target pair repeats, no two residents are sent to
## each other within this round, each target is visited
## once, nobody is sent to themselves, and the round closes
## in two loops of ten.
const FOURTEENTH_QUESTS := {
	"orrin_onward_bobbin_fourteenth": {
		"giver": "ring-orrin", "target": "ring-bobbin",
		"after": "orrin_onward_spindle_thirteenth",
		"name": "Dawn cloud-line tally for Bobbin, Fourteenth Ask",
		"ask": "Eight pockets onward and across to the other circuit this time, the crossed mate of the last round: carry a dawn cloud-line tally, chalked fair to Bobbin at the silk-terrace loom, with thanks and no hurry attached to it at all.",
		"remind": "Bobbin at the silk-terrace loom. Dawn cloud-line tally, chalked fair, eight pockets onward and crossed between circuits, whenever your road passes kindly that way.",
		"target_line": "From Orrin, crossed all that way round? Then yes, gladly. Tell Orrin the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the silk-terrace loom in warm lamplight, received like it was always expected. Orrin left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 368,
	},
	"rill_onward_pollen_fourteenth": {
		"giver": "ring-rill", "target": "ring-pollen",
		"after": "rill_onward_crabapple_thirteenth",
		"name": "Flask of fountain water drawn before the crowds for Pollen, Fourteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Pollen at the orchard blossoms to accept a flask of fountain water drawn before the crowds, neighbour to neighbour the long crossed way round the ring.",
		"remind": "Pollen keeps the orchard blossoms. Flask of fountain water drawn before the crowds for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Rill? Accepted with both hands. Tell Rill our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the orchard blossoms, door answering door the long way round. Rill left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 369,
	},
	"barley_onward_lark_fourteenth": {
		"giver": "ring-barley", "target": "ring-lark",
		"after": "barley_onward_orrin_thirteenth",
		"name": "Sprouting-row marker for Lark, Fourteenth Ask",
		"ask": "One more door, further around and across than before: word to Lark at the trail mending path that a sprouting-row marker, notched by hand is theirs whenever your road bends eight pockets onward that way.",
		"remind": "Lark at the trail mending path, and a sprouting-row marker, notched by hand waiting to travel. The crossed way round is still a neighbourly way to arrive.",
		"target_line": "Barley thought of us, all that way round and across? Then the day improves. Tell Barley the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the trail mending path: thanks, lamplight, and a promise to pass the next kindness on. Barley counts that a fair trade, warmly.",
		"material": "stew", "count": 1, "coins": 370,
	},
	"slate_onward_pearl_fourteenth": {
		"giver": "ring-slate", "target": "ring-pearl",
		"after": "slate_onward_rill_thirteenth",
		"name": "Margin sketch of the ring road in pencil for Pearl, Fourteenth Ask",
		"ask": "Pass this onward for me, please: a margin sketch of the ring road in pencil, for Pearl at the reed basketmaking. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Pearl at the reed basketmaking. Pass a margin sketch of the ring road in pencil onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Slate? That is the best kind. Tell Slate it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the reed basketmaking and is already talked of as something to pass on. Slate smiled and left the light on.",
		"material": "wickthread", "count": 2, "coins": 371,
	},
	"clover_onward_honey_fourteenth": {
		"giver": "ring-clover", "target": "ring-honey",
		"after": "clover_onward_barley_thirteenth",
		"name": "Damp moss cushion from the grove edge for Honey, Fourteenth Ask",
		"ask": "Eight pockets onward and across to the other circuit this time, the crossed mate of the last round: carry a damp moss cushion from the grove edge to Honey at the orchard courier route, with thanks and no hurry attached to it at all.",
		"remind": "Honey at the orchard courier route. Damp moss cushion from the grove edge, eight pockets onward and crossed between circuits, whenever your road passes kindly that way.",
		"target_line": "From Clover, crossed all that way round? Then yes, gladly. Tell Clover the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the orchard courier route in warm lamplight, received like it was always expected. Clover left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 372,
	},
	"copper_onward_mica_fourteenth": {
		"giver": "ring-copper", "target": "ring-mica",
		"after": "copper_onward_slate_thirteenth",
		"name": "Set of polished hinge pins for Mica, Fourteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Mica at the stone conservator bench to accept a set of polished hinge pins, wrapped in cloth, neighbour to neighbour the long crossed way round the ring.",
		"remind": "Mica keeps the stone conservator bench. Set of polished hinge pins, wrapped in cloth for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Copper? Accepted with both hands. Tell Copper our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the stone conservator bench, door answering door the long way round. Copper left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 373,
	},
	"fable_onward_sorrel_fourteenth": {
		"giver": "ring-fable", "target": "ring-sorrel",
		"after": "fable_onward_clover_thirteenth",
		"name": "Copied page of still-air weather lore for Sorrel, Fourteenth Ask",
		"ask": "One more door, further around and across than before: word to Sorrel at the quiet grove herbs that a copied page of still-air weather lore is theirs whenever your road bends eight pockets onward that way.",
		"remind": "Sorrel at the quiet grove herbs, and a copied page of still-air weather lore waiting to travel. The crossed way round is still a neighbourly way to arrive.",
		"target_line": "Fable thought of us, all that way round and across? Then the day improves. Tell Fable the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the quiet grove herbs: thanks, lamplight, and a promise to pass the next kindness on. Fable counts that a fair trade, warmly.",
		"material": "lantern_amber", "count": 3, "coins": 374,
	},
	"ash_onward_juniper_fourteenth": {
		"giver": "ring-ash", "target": "ring-juniper",
		"after": "ash_onward_copper_thirteenth",
		"name": "Supple vine hoop for Juniper, Fourteenth Ask",
		"ask": "Pass this onward for me, please: a supple vine hoop, bent and tied, for Juniper at the route clerk notices. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Juniper at the route clerk notices. Pass a supple vine hoop, bent and tied onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Ash? That is the best kind. Tell Ash it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the route clerk notices and is already talked of as something to pass on. Ash smiled and left the light on.",
		"material": "bark", "count": 2, "coins": 375,
	},
	"spindle_onward_inkwell_fourteenth": {
		"giver": "ring-spindle", "target": "ring-inkwell",
		"after": "spindle_onward_fable_thirteenth",
		"name": "Skein of indigo marker thread for Inkwell, Fourteenth Ask",
		"ask": "Eight pockets onward and across to the other circuit this time, the crossed mate of the last round: carry a skein of indigo marker thread to Inkwell at the paper-making vats, with thanks and no hurry attached to it at all.",
		"remind": "Inkwell at the paper-making vats. Skein of indigo marker thread, eight pockets onward and crossed between circuits, whenever your road passes kindly that way.",
		"target_line": "From Spindle, crossed all that way round? Then yes, gladly. Tell Spindle the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the paper-making vats in warm lamplight, received like it was always expected. Spindle left a lamp burning for the road home.",
		"material": "stew", "count": 1, "coins": 376,
	},
	"crabapple_onward_tansy_fourteenth": {
		"giver": "ring-crabapple", "target": "ring-tansy",
		"after": "crabapple_onward_ash_thirteenth",
		"name": "Jar of windfall preserves for Tansy, Fourteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Tansy at the rootwalk rest stop to accept a jar of windfall preserves, sealed warm, neighbour to neighbour the long crossed way round the ring.",
		"remind": "Tansy keeps the rootwalk rest stop. Jar of windfall preserves, sealed warm for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Crabapple? Accepted with both hands. Tell Crabapple our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the rootwalk rest stop, door answering door the long way round. Crabapple left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 377,
	},
	"lark_onward_spindle_fourteenth": {
		"giver": "ring-lark", "target": "ring-spindle",
		"after": "lark_onward_bobbin_thirteenth",
		"name": "Bundle of trail reeds sorted by length for Spindle, Fourteenth Ask",
		"ask": "One more door, further around and across than before: word to Spindle at the thread-dyeing terrace that a bundle of trail reeds sorted by length is theirs whenever your road bends eight pockets onward that way.",
		"remind": "Spindle at the thread-dyeing terrace, and a bundle of trail reeds sorted by length waiting to travel. The crossed way round is still a neighbourly way to arrive.",
		"target_line": "Lark thought of us, all that way round and across? Then the day improves. Tell Lark the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the thread-dyeing terrace: thanks, lamplight, and a promise to pass the next kindness on. Lark counts that a fair trade, warmly.",
		"material": "feather", "count": 3, "coins": 378,
	},
	"pearl_onward_crabapple_fourteenth": {
		"giver": "ring-pearl", "target": "ring-crabapple",
		"after": "pearl_onward_pollen_thirteenth",
		"name": "Woven reed cup mat for Crabapple, Fourteenth Ask",
		"ask": "Pass this onward for me, please: a woven reed cup mat, snug-handled, for Crabapple at the orchard fruit sorting. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Crabapple at the orchard fruit sorting. Pass a woven reed cup mat, snug-handled onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Pearl? That is the best kind. Tell Pearl it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the orchard fruit sorting and is already talked of as something to pass on. Pearl smiled and left the light on.",
		"material": "mist", "count": 2, "coins": 379,
	},
	"honey_onward_orrin_fourteenth": {
		"giver": "ring-honey", "target": "ring-orrin",
		"after": "honey_onward_lark_thirteenth",
		"name": "Wax-sealed jar of late orchard honey for Orrin, Fourteenth Ask",
		"ask": "Eight pockets onward and across to the other circuit this time, the crossed mate of the last round: carry a wax-sealed jar of late orchard honey to Orrin at the north weather watch, with thanks and no hurry attached to it at all.",
		"remind": "Orrin at the north weather watch. Wax-sealed jar of late orchard honey, eight pockets onward and crossed between circuits, whenever your road passes kindly that way.",
		"target_line": "From Honey, crossed all that way round? Then yes, gladly. Tell Honey the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the north weather watch in warm lamplight, received like it was always expected. Honey left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 380,
	},
	"mica_onward_rill_fourteenth": {
		"giver": "ring-mica", "target": "ring-rill",
		"after": "mica_onward_pearl_thirteenth",
		"name": "Honed slate edge for Rill, Fourteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Rill at the quiet fountain waters to accept a honed slate edge, wrapped soft, neighbour to neighbour the long crossed way round the ring.",
		"remind": "Rill keeps the quiet fountain waters. Honed slate edge, wrapped soft for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Mica? Accepted with both hands. Tell Mica our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the quiet fountain waters, door answering door the long way round. Mica left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 381,
	},
	"sorrel_onward_barley_fourteenth": {
		"giver": "ring-sorrel", "target": "ring-barley",
		"after": "sorrel_onward_honey_thirteenth",
		"name": "Bundle of dried grove herbs for Barley, Fourteenth Ask",
		"ask": "One more door, further around and across than before: word to Barley at the seed store trays that a bundle of dried grove herbs, knotted soft is theirs whenever your road bends eight pockets onward that way.",
		"remind": "Barley at the seed store trays, and a bundle of dried grove herbs, knotted soft waiting to travel. The crossed way round is still a neighbourly way to arrive.",
		"target_line": "Sorrel thought of us, all that way round and across? Then the day improves. Tell Sorrel the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the seed store trays: thanks, lamplight, and a promise to pass the next kindness on. Sorrel counts that a fair trade, warmly.",
		"material": "stew", "count": 1, "coins": 382,
	},
	"juniper_onward_slate_fourteenth": {
		"giver": "ring-juniper", "target": "ring-slate",
		"after": "juniper_onward_mica_thirteenth",
		"name": "Packet of route notices for Slate, Fourteenth Ask",
		"ask": "Pass this onward for me, please: a packet of route notices, sorted by pocket, for Slate at the south field notes. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Slate at the south field notes. Pass a packet of route notices, sorted by pocket onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Juniper? That is the best kind. Tell Juniper it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the south field notes and is already talked of as something to pass on. Juniper smiled and left the light on.",
		"material": "wickthread", "count": 2, "coins": 383,
	},
	"inkwell_onward_clover_fourteenth": {
		"giver": "ring-inkwell", "target": "ring-clover",
		"after": "inkwell_onward_sorrel_thirteenth",
		"name": "Small stack of pressed fibre paper for Clover, Fourteenth Ask",
		"ask": "Eight pockets onward and across to the other circuit this time, the crossed mate of the last round: carry a small stack of pressed fibre paper to Clover at the quiet moss grove, with thanks and no hurry attached to it at all.",
		"remind": "Clover at the quiet moss grove. Small stack of pressed fibre paper, eight pockets onward and crossed between circuits, whenever your road passes kindly that way.",
		"target_line": "From Inkwell, crossed all that way round? Then yes, gladly. Tell Inkwell the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the quiet moss grove in warm lamplight, received like it was always expected. Inkwell left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 384,
	},
	"tansy_onward_copper_fourteenth": {
		"giver": "ring-tansy", "target": "ring-copper",
		"after": "tansy_onward_juniper_thirteenth",
		"name": "Quilted knee pad for garden work for Copper, Fourteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Copper at the wheelwright yard to accept a quilted knee pad for garden work, neighbour to neighbour the long crossed way round the ring.",
		"remind": "Copper keeps the wheelwright yard. Quilted knee pad for garden work for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Tansy? Accepted with both hands. Tell Tansy our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the wheelwright yard, door answering door the long way round. Tansy left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 385,
	},
	"bobbin_onward_fable_fourteenth": {
		"giver": "ring-bobbin", "target": "ring-fable",
		"after": "bobbin_onward_inkwell_thirteenth",
		"name": "Strip of fringed finished loom cloth for Fable, Fourteenth Ask",
		"ask": "One more door, further around and across than before: word to Fable at the manuscript shelves that a strip of fringed finished loom cloth is theirs whenever your road bends eight pockets onward that way.",
		"remind": "Fable at the manuscript shelves, and a strip of fringed finished loom cloth waiting to travel. The crossed way round is still a neighbourly way to arrive.",
		"target_line": "Bobbin thought of us, all that way round and across? Then the day improves. Tell Bobbin the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the manuscript shelves: thanks, lamplight, and a promise to pass the next kindness on. Bobbin counts that a fair trade, warmly.",
		"material": "lantern_amber", "count": 3, "coins": 386,
	},
	"pollen_onward_ash_fourteenth": {
		"giver": "ring-pollen", "target": "ring-ash",
		"after": "pollen_onward_tansy_thirteenth",
		"name": "Blossom sprig kept in a clay cup for Ash, Fourteenth Ask",
		"ask": "Pass this onward for me, please: a blossom sprig kept in a clay cup, for Ash at the rootwalk vines. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Ash at the rootwalk vines. Pass a blossom sprig kept in a clay cup onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Pollen? That is the best kind. Tell Pollen it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the rootwalk vines and is already talked of as something to pass on. Pollen smiled and left the light on.",
		"material": "bark", "count": 2, "coins": 387,
	},
}

## Fifteenth asks (wave 35): one more chain-gated errand per
## resident on ring_ask15_/ring_met15_/ring_done15_ keys,
## five pockets onward in the same circuit -- halfway round
## the ring, the one shift no earlier round used. Audited
## against rounds one to fourteen (280 pairings): no
## giver->target pair repeats, each target is visited once,
## nobody is sent to themselves, and the round closes in ten
## mutual halfway pairs, neighbours answering each other
## across the ring.
const FIFTEENTH_QUESTS := {
	"orrin_onward_copper_fifteenth": {
		"giver": "ring-orrin", "target": "ring-copper",
		"after": "orrin_onward_bobbin_fourteenth",
		"name": "Cloud-line slate wiped clean for a fresh tally for Copper, Fifteenth Ask",
		"ask": "Halfway round the ring this time, five pockets onward in our own circuit, where the road answers itself: carry a cloud-line slate wiped clean for a fresh tally to Copper at the wheelwright yard, with thanks and no hurry attached to it at all.",
		"remind": "Copper at the wheelwright yard. A cloud-line slate wiped clean for a fresh tally, five pockets onward halfway round, whenever your road passes kindly that way.",
		"target_line": "From Orrin, halfway round to my door? Then yes, gladly. Tell Orrin the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the wheelwright yard in warm lamplight, received like it was always expected. Orrin left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 388,
	},
	"rill_onward_fable_fifteenth": {
		"giver": "ring-rill", "target": "ring-fable",
		"after": "rill_onward_pollen_fourteenth",
		"name": "Cup of fountain water kept cool in the shade for Fable, Fifteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Fable at the manuscript shelves to accept a cup of fountain water kept cool in the shade, neighbour to neighbour the halfway way round the ring.",
		"remind": "Fable keeps the manuscript shelves. A cup of fountain water kept cool in the shade for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Rill? Accepted with both hands. Tell Rill our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the manuscript shelves, door answering door halfway round. Rill left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 389,
	},
	"barley_onward_ash_fifteenth": {
		"giver": "ring-barley", "target": "ring-ash",
		"after": "barley_onward_lark_fourteenth",
		"name": "Paper twist of sprouting seed, labelled by row for Ash, Fifteenth Ask",
		"ask": "One more door, halfway round and facing home: word to Ash at the rootwalk vines that a paper twist of sprouting seed, labelled by row is theirs whenever your road bends five pockets onward that way.",
		"remind": "Ash at the rootwalk vines, and a paper twist of sprouting seed, labelled by row waiting to travel. The halfway way round is still a neighbourly way to arrive.",
		"target_line": "Barley thought of us, halfway round the ring? Then the day improves. Tell Barley the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the rootwalk vines: thanks, lamplight, and a promise to pass the next kindness on. Barley counts that a fair trade, warmly.",
		"material": "stew", "count": 1, "coins": 390,
	},
	"slate_onward_spindle_fifteenth": {
		"giver": "ring-slate", "target": "ring-spindle",
		"after": "slate_onward_pearl_fourteenth",
		"name": "Field-note card with the south path sketched fair for Spindle, Fifteenth Ask",
		"ask": "Pass this onward for me, please: a field-note card with the south path sketched fair, for Spindle at the thread-dyeing terrace. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Spindle at the thread-dyeing terrace. Pass a field-note card with the south path sketched fair onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Slate? That is the best kind. Tell Slate it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the thread-dyeing terrace and is already talked of as something to pass on. Slate smiled and left the light on.",
		"material": "wickthread", "count": 2, "coins": 391,
	},
	"clover_onward_crabapple_fifteenth": {
		"giver": "ring-clover", "target": "ring-crabapple",
		"after": "clover_onward_honey_fourteenth",
		"name": "Moss-green ribbon for marking a resting place for Crabapple, Fifteenth Ask",
		"ask": "Halfway round the ring this time, five pockets onward in our own circuit, where the road answers itself: carry a moss-green ribbon for marking a resting place to Crabapple at the orchard fruit sorting, with thanks and no hurry attached to it at all.",
		"remind": "Crabapple at the orchard fruit sorting. A moss-green ribbon for marking a resting place, five pockets onward halfway round, whenever your road passes kindly that way.",
		"target_line": "From Clover, halfway round to my door? Then yes, gladly. Tell Clover the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the orchard fruit sorting in warm lamplight, received like it was always expected. Clover left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 392,
	},
	"copper_onward_orrin_fifteenth": {
		"giver": "ring-copper", "target": "ring-orrin",
		"after": "copper_onward_mica_fourteenth",
		"name": "Small oiled hinge, wrapped against the dust for Orrin, Fifteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Orrin at the north weather watch to accept a small oiled hinge, wrapped against the dust, neighbour to neighbour the halfway way round the ring.",
		"remind": "Orrin keeps the north weather watch. A small oiled hinge, wrapped against the dust for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Copper? Accepted with both hands. Tell Copper our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the north weather watch, door answering door halfway round. Copper left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 393,
	},
	"fable_onward_rill_fifteenth": {
		"giver": "ring-fable", "target": "ring-rill",
		"after": "fable_onward_sorrel_fourteenth",
		"name": "Copied margin note about still evenings for Rill, Fifteenth Ask",
		"ask": "One more door, halfway round and facing home: word to Rill at the quiet fountain waters that a copied margin note about still evenings is theirs whenever your road bends five pockets onward that way.",
		"remind": "Rill at the quiet fountain waters, and a copied margin note about still evenings waiting to travel. The halfway way round is still a neighbourly way to arrive.",
		"target_line": "Fable thought of us, halfway round the ring? Then the day improves. Tell Fable the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the quiet fountain waters: thanks, lamplight, and a promise to pass the next kindness on. Fable counts that a fair trade, warmly.",
		"material": "lantern_amber", "count": 3, "coins": 394,
	},
	"ash_onward_barley_fifteenth": {
		"giver": "ring-ash", "target": "ring-barley",
		"after": "ash_onward_juniper_fourteenth",
		"name": "Vine tie, supple and ready for a loose stem for Barley, Fifteenth Ask",
		"ask": "Pass this onward for me, please: a vine tie, supple and ready for a loose stem, for Barley at the seed store trays. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Barley at the seed store trays. Pass a vine tie, supple and ready for a loose stem onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Ash? That is the best kind. Tell Ash it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the seed store trays and is already talked of as something to pass on. Ash smiled and left the light on.",
		"material": "bark", "count": 2, "coins": 395,
	},
	"spindle_onward_slate_fifteenth": {
		"giver": "ring-spindle", "target": "ring-slate",
		"after": "spindle_onward_inkwell_fourteenth",
		"name": "Short length of madder-dyed thread for Slate, Fifteenth Ask",
		"ask": "Halfway round the ring this time, five pockets onward in our own circuit, where the road answers itself: carry a short length of madder-dyed thread to Slate at the south field notes, with thanks and no hurry attached to it at all.",
		"remind": "Slate at the south field notes. A short length of madder-dyed thread, five pockets onward halfway round, whenever your road passes kindly that way.",
		"target_line": "From Spindle, halfway round to my door? Then yes, gladly. Tell Spindle the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the south field notes in warm lamplight, received like it was always expected. Spindle left a lamp burning for the road home.",
		"material": "stew", "count": 1, "coins": 396,
	},
	"crabapple_onward_clover_fifteenth": {
		"giver": "ring-crabapple", "target": "ring-clover",
		"after": "crabapple_onward_tansy_fourteenth",
		"name": "Cloth of windfall slices dried sweet for Clover, Fifteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Clover at the quiet moss grove to accept a cloth of windfall slices dried sweet, neighbour to neighbour the halfway way round the ring.",
		"remind": "Clover keeps the quiet moss grove. A cloth of windfall slices dried sweet for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Crabapple? Accepted with both hands. Tell Crabapple our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the quiet moss grove, door answering door halfway round. Crabapple left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 397,
	},
	"lark_onward_juniper_fifteenth": {
		"giver": "ring-lark", "target": "ring-juniper",
		"after": "lark_onward_spindle_fourteenth",
		"name": "Trail marker reed, notched for the kind way for Juniper, Fifteenth Ask",
		"ask": "One more door, halfway round and facing home: word to Juniper at the route clerk notices that a trail marker reed, notched for the kind way is theirs whenever your road bends five pockets onward that way.",
		"remind": "Juniper at the route clerk notices, and a trail marker reed, notched for the kind way waiting to travel. The halfway way round is still a neighbourly way to arrive.",
		"target_line": "Lark thought of us, halfway round the ring? Then the day improves. Tell Lark the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the route clerk notices: thanks, lamplight, and a promise to pass the next kindness on. Lark counts that a fair trade, warmly.",
		"material": "feather", "count": 3, "coins": 398,
	},
	"pearl_onward_inkwell_fifteenth": {
		"giver": "ring-pearl", "target": "ring-inkwell",
		"after": "pearl_onward_crabapple_fourteenth",
		"name": "Woven reed coaster, snug and even for Inkwell, Fifteenth Ask",
		"ask": "Pass this onward for me, please: a woven reed coaster, snug and even, for Inkwell at the paper-making vats. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Inkwell at the paper-making vats. Pass a woven reed coaster, snug and even onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Pearl? That is the best kind. Tell Pearl it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the paper-making vats and is already talked of as something to pass on. Pearl smiled and left the light on.",
		"material": "mist", "count": 2, "coins": 399,
	},
	"honey_onward_tansy_fifteenth": {
		"giver": "ring-honey", "target": "ring-tansy",
		"after": "honey_onward_orrin_fourteenth",
		"name": "Wax-sealed taste of late orchard honey for Tansy, Fifteenth Ask",
		"ask": "Halfway round the ring this time, five pockets onward in our own circuit, where the road answers itself: carry a wax-sealed taste of late orchard honey to Tansy at the rootwalk rest stop, with thanks and no hurry attached to it at all.",
		"remind": "Tansy at the rootwalk rest stop. A wax-sealed taste of late orchard honey, five pockets onward halfway round, whenever your road passes kindly that way.",
		"target_line": "From Honey, halfway round to my door? Then yes, gladly. Tell Honey the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the rootwalk rest stop in warm lamplight, received like it was always expected. Honey left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 400,
	},
	"mica_onward_bobbin_fifteenth": {
		"giver": "ring-mica", "target": "ring-bobbin",
		"after": "mica_onward_rill_fourteenth",
		"name": "Honed stone edge, wrapped soft in cloth for Bobbin, Fifteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Bobbin at the silk-terrace loom to accept a honed stone edge, wrapped soft in cloth, neighbour to neighbour the halfway way round the ring.",
		"remind": "Bobbin keeps the silk-terrace loom. A honed stone edge, wrapped soft in cloth for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Mica? Accepted with both hands. Tell Mica our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the silk-terrace loom, door answering door halfway round. Mica left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 401,
	},
	"sorrel_onward_pollen_fifteenth": {
		"giver": "ring-sorrel", "target": "ring-pollen",
		"after": "sorrel_onward_barley_fourteenth",
		"name": "Knotted bundle of dried grove herbs for Pollen, Fifteenth Ask",
		"ask": "One more door, halfway round and facing home: word to Pollen at the orchard blossoms that a knotted bundle of dried grove herbs is theirs whenever your road bends five pockets onward that way.",
		"remind": "Pollen at the orchard blossoms, and a knotted bundle of dried grove herbs waiting to travel. The halfway way round is still a neighbourly way to arrive.",
		"target_line": "Sorrel thought of us, halfway round the ring? Then the day improves. Tell Sorrel the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the orchard blossoms: thanks, lamplight, and a promise to pass the next kindness on. Sorrel counts that a fair trade, warmly.",
		"material": "stew", "count": 1, "coins": 402,
	},
	"juniper_onward_lark_fifteenth": {
		"giver": "ring-juniper", "target": "ring-lark",
		"after": "juniper_onward_slate_fourteenth",
		"name": "Sorted packet of route notices for Lark, Fifteenth Ask",
		"ask": "Pass this onward for me, please: a sorted packet of route notices, for Lark at the trail mending path. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Lark at the trail mending path. Pass a sorted packet of route notices onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Juniper? That is the best kind. Tell Juniper it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the trail mending path and is already talked of as something to pass on. Juniper smiled and left the light on.",
		"material": "wickthread", "count": 2, "coins": 403,
	},
	"inkwell_onward_pearl_fifteenth": {
		"giver": "ring-inkwell", "target": "ring-pearl",
		"after": "inkwell_onward_clover_fourteenth",
		"name": "Small stack of pressed fibre paper for Pearl, Fifteenth Ask",
		"ask": "Halfway round the ring this time, five pockets onward in our own circuit, where the road answers itself: carry a small stack of pressed fibre paper to Pearl at the reed basketmaking, with thanks and no hurry attached to it at all.",
		"remind": "Pearl at the reed basketmaking. A small stack of pressed fibre paper, five pockets onward halfway round, whenever your road passes kindly that way.",
		"target_line": "From Inkwell, halfway round to my door? Then yes, gladly. Tell Inkwell the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the reed basketmaking in warm lamplight, received like it was always expected. Inkwell left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 404,
	},
	"tansy_onward_honey_fifteenth": {
		"giver": "ring-tansy", "target": "ring-honey",
		"after": "tansy_onward_copper_fourteenth",
		"name": "Quilted pad for kneeling in the garden for Honey, Fifteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Honey at the orchard courier route to accept a quilted pad for kneeling in the garden, neighbour to neighbour the halfway way round the ring.",
		"remind": "Honey keeps the orchard courier route. A quilted pad for kneeling in the garden for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Tansy? Accepted with both hands. Tell Tansy our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the orchard courier route, door answering door halfway round. Tansy left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 405,
	},
	"bobbin_onward_mica_fifteenth": {
		"giver": "ring-bobbin", "target": "ring-mica",
		"after": "bobbin_onward_fable_fourteenth",
		"name": "Fringed strip of finished loom cloth for Mica, Fifteenth Ask",
		"ask": "One more door, halfway round and facing home: word to Mica at the stone conservator bench that a fringed strip of finished loom cloth is theirs whenever your road bends five pockets onward that way.",
		"remind": "Mica at the stone conservator bench, and a fringed strip of finished loom cloth waiting to travel. The halfway way round is still a neighbourly way to arrive.",
		"target_line": "Bobbin thought of us, halfway round the ring? Then the day improves. Tell Bobbin the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the stone conservator bench: thanks, lamplight, and a promise to pass the next kindness on. Bobbin counts that a fair trade, warmly.",
		"material": "lantern_amber", "count": 3, "coins": 406,
	},
	"pollen_onward_sorrel_fifteenth": {
		"giver": "ring-pollen", "target": "ring-sorrel",
		"after": "pollen_onward_ash_fourteenth",
		"name": "Blossom sprig kept fresh in a clay cup for Sorrel, Fifteenth Ask",
		"ask": "Pass this onward for me, please: a blossom sprig kept fresh in a clay cup, for Sorrel at the quiet grove herbs. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Sorrel at the quiet grove herbs. Pass a blossom sprig kept fresh in a clay cup onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Pollen? That is the best kind. Tell Pollen it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the quiet grove herbs and is already talked of as something to pass on. Pollen smiled and left the light on.",
		"material": "bark", "count": 2, "coins": 407,
	},
}

## Sixteenth asks (wave 36): one more chain-gated errand per
## resident on ring_ask16_/ring_met16_/ring_done16_ keys,
## five pockets onward and crossed between the two circuits
## -- the crossed mate of the fifteenth round's halfway
## shift. Audited against rounds one to fifteen (300
## pairings): no giver->target pair repeats, each target is
## visited once, nobody is sent to themselves, and the round
## closes in ten mutual halfway pairs across the circuits.
const SIXTEENTH_QUESTS := {
	"orrin_onward_juniper_sixteenth": {
		"giver": "ring-orrin", "target": "ring-juniper",
		"after": "orrin_onward_copper_fifteenth",
		"name": "Dawn cloud-line reading, copied fair for Juniper, Sixteenth Ask",
		"ask": "Halfway round the ring and across to the other circuit this time, five pockets onward where the road answers itself: carry a dawn cloud-line reading, copied fair to Juniper at the route clerk notices, with thanks and no hurry attached to it at all.",
		"remind": "Juniper at the route clerk notices. A dawn cloud-line reading, copied fair, five pockets onward and across the circuits, whenever your road passes kindly that way.",
		"target_line": "From Orrin, halfway round and across to my door? Then yes, gladly. Tell Orrin the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the route clerk notices in warm lamplight, received like it was always expected. Orrin left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 408,
	},
	"rill_onward_inkwell_sixteenth": {
		"giver": "ring-rill", "target": "ring-inkwell",
		"after": "rill_onward_fable_fifteenth",
		"name": "Flask of fountain water drawn at first light for Inkwell, Sixteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Inkwell at the paper-making vats to accept a flask of fountain water drawn at first light, neighbour to neighbour the halfway way round and across the ring.",
		"remind": "Inkwell keeps the paper-making vats. A flask of fountain water drawn at first light for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Rill? Accepted with both hands. Tell Rill our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the paper-making vats, door answering door halfway round. Rill left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 409,
	},
	"barley_onward_tansy_sixteenth": {
		"giver": "ring-barley", "target": "ring-tansy",
		"after": "barley_onward_ash_fifteenth",
		"name": "Paper twist of the strongest seed, kept back for Tansy, Sixteenth Ask",
		"ask": "One more door, halfway round, across the circuits and facing home: word to Tansy at the rootwalk rest stop that a paper twist of the strongest seed, kept back is theirs whenever your road bends five pockets onward that way.",
		"remind": "Tansy at the rootwalk rest stop, and a paper twist of the strongest seed, kept back waiting to travel. The halfway way round is still a neighbourly way to arrive.",
		"target_line": "Barley thought of us, halfway round the ring? Then the day improves. Tell Barley the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the rootwalk rest stop: thanks, lamplight, and a promise to pass the next kindness on. Barley counts that a fair trade, warmly.",
		"material": "stew", "count": 1, "coins": 410,
	},
	"slate_onward_bobbin_sixteenth": {
		"giver": "ring-slate", "target": "ring-bobbin",
		"after": "slate_onward_spindle_fifteenth",
		"name": "Field-note card with the east path sketched fair for Bobbin, Sixteenth Ask",
		"ask": "Pass this onward for me, please: a field-note card with the east path sketched fair, for Bobbin at the silk-terrace loom. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Bobbin at the silk-terrace loom. Pass a field-note card with the east path sketched fair onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Slate? That is the best kind. Tell Slate it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the silk-terrace loom and is already talked of as something to pass on. Slate smiled and left the light on.",
		"material": "wickthread", "count": 2, "coins": 411,
	},
	"clover_onward_pollen_sixteenth": {
		"giver": "ring-clover", "target": "ring-pollen",
		"after": "clover_onward_crabapple_fifteenth",
		"name": "Sprig of moss wrapped damp in cloth for Pollen, Sixteenth Ask",
		"ask": "Halfway round the ring and across to the other circuit this time, five pockets onward where the road answers itself: carry a sprig of moss wrapped damp in cloth to Pollen at the orchard blossoms, with thanks and no hurry attached to it at all.",
		"remind": "Pollen at the orchard blossoms. A sprig of moss wrapped damp in cloth, five pockets onward and across the circuits, whenever your road passes kindly that way.",
		"target_line": "From Clover, halfway round and across to my door? Then yes, gladly. Tell Clover the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the orchard blossoms in warm lamplight, received like it was always expected. Clover left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 412,
	},
	"copper_onward_lark_sixteenth": {
		"giver": "ring-copper", "target": "ring-lark",
		"after": "copper_onward_orrin_fifteenth",
		"name": "Sound wheel pin, oiled and wrapped against dust for Lark, Sixteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Lark at the trail mending path to accept a sound wheel pin, oiled and wrapped against dust, neighbour to neighbour the halfway way round and across the ring.",
		"remind": "Lark keeps the trail mending path. A sound wheel pin, oiled and wrapped against dust for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Copper? Accepted with both hands. Tell Copper our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the trail mending path, door answering door halfway round. Copper left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 413,
	},
	"fable_onward_pearl_sixteenth": {
		"giver": "ring-fable", "target": "ring-pearl",
		"after": "fable_onward_rill_fifteenth",
		"name": "Copied page about kind roads, margins left wide for Pearl, Sixteenth Ask",
		"ask": "One more door, halfway round, across the circuits and facing home: word to Pearl at the reed basketmaking that a copied page about kind roads, margins left wide is theirs whenever your road bends five pockets onward that way.",
		"remind": "Pearl at the reed basketmaking, and a copied page about kind roads, margins left wide waiting to travel. The halfway way round is still a neighbourly way to arrive.",
		"target_line": "Fable thought of us, halfway round the ring? Then the day improves. Tell Fable the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the reed basketmaking: thanks, lamplight, and a promise to pass the next kindness on. Fable counts that a fair trade, warmly.",
		"material": "lantern_amber", "count": 3, "coins": 414,
	},
	"ash_onward_honey_sixteenth": {
		"giver": "ring-ash", "target": "ring-honey",
		"after": "ash_onward_barley_fifteenth",
		"name": "Supple vine tie, cut long for a loose stem for Honey, Sixteenth Ask",
		"ask": "Pass this onward for me, please: a supple vine tie, cut long for a loose stem, for Honey at the orchard courier route. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Honey at the orchard courier route. Pass a supple vine tie, cut long for a loose stem onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Ash? That is the best kind. Tell Ash it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the orchard courier route and is already talked of as something to pass on. Ash smiled and left the light on.",
		"material": "bark", "count": 2, "coins": 415,
	},
	"spindle_onward_mica_sixteenth": {
		"giver": "ring-spindle", "target": "ring-mica",
		"after": "spindle_onward_slate_fifteenth",
		"name": "Spool of undyed thread, wound even for Mica, Sixteenth Ask",
		"ask": "Halfway round the ring and across to the other circuit this time, five pockets onward where the road answers itself: carry a spool of undyed thread, wound even to Mica at the stone conservator bench, with thanks and no hurry attached to it at all.",
		"remind": "Mica at the stone conservator bench. A spool of undyed thread, wound even, five pockets onward and across the circuits, whenever your road passes kindly that way.",
		"target_line": "From Spindle, halfway round and across to my door? Then yes, gladly. Tell Spindle the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the stone conservator bench in warm lamplight, received like it was always expected. Spindle left a lamp burning for the road home.",
		"material": "stew", "count": 1, "coins": 416,
	},
	"crabapple_onward_sorrel_sixteenth": {
		"giver": "ring-crabapple", "target": "ring-sorrel",
		"after": "crabapple_onward_clover_fifteenth",
		"name": "Small pot of windfall preserves, sealed sweet for Sorrel, Sixteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Sorrel at the quiet grove herbs to accept a small pot of windfall preserves, sealed sweet, neighbour to neighbour the halfway way round and across the ring.",
		"remind": "Sorrel keeps the quiet grove herbs. A small pot of windfall preserves, sealed sweet for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Crabapple? Accepted with both hands. Tell Crabapple our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the quiet grove herbs, door answering door halfway round. Crabapple left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 417,
	},
	"lark_onward_copper_sixteenth": {
		"giver": "ring-lark", "target": "ring-copper",
		"after": "lark_onward_juniper_fifteenth",
		"name": "Trail marker reed, notched for the homeward way for Copper, Sixteenth Ask",
		"ask": "One more door, halfway round, across the circuits and facing home: word to Copper at the wheelwright yard that a trail marker reed, notched for the homeward way is theirs whenever your road bends five pockets onward that way.",
		"remind": "Copper at the wheelwright yard, and a trail marker reed, notched for the homeward way waiting to travel. The halfway way round is still a neighbourly way to arrive.",
		"target_line": "Lark thought of us, halfway round the ring? Then the day improves. Tell Lark the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the wheelwright yard: thanks, lamplight, and a promise to pass the next kindness on. Lark counts that a fair trade, warmly.",
		"material": "feather", "count": 3, "coins": 418,
	},
	"pearl_onward_fable_sixteenth": {
		"giver": "ring-pearl", "target": "ring-fable",
		"after": "pearl_onward_inkwell_fifteenth",
		"name": "Small reed basket, woven tight and even for Fable, Sixteenth Ask",
		"ask": "Pass this onward for me, please: a small reed basket, woven tight and even, for Fable at the manuscript shelves. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Fable at the manuscript shelves. Pass a small reed basket, woven tight and even onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Pearl? That is the best kind. Tell Pearl it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the manuscript shelves and is already talked of as something to pass on. Pearl smiled and left the light on.",
		"material": "mist", "count": 2, "coins": 419,
	},
	"honey_onward_ash_sixteenth": {
		"giver": "ring-honey", "target": "ring-ash",
		"after": "honey_onward_tansy_fifteenth",
		"name": "Wax-sealed taste of spring honey for Ash, Sixteenth Ask",
		"ask": "Halfway round the ring and across to the other circuit this time, five pockets onward where the road answers itself: carry a wax-sealed taste of spring honey to Ash at the rootwalk vines, with thanks and no hurry attached to it at all.",
		"remind": "Ash at the rootwalk vines. A wax-sealed taste of spring honey, five pockets onward and across the circuits, whenever your road passes kindly that way.",
		"target_line": "From Honey, halfway round and across to my door? Then yes, gladly. Tell Honey the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the rootwalk vines in warm lamplight, received like it was always expected. Honey left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 420,
	},
	"mica_onward_spindle_sixteenth": {
		"giver": "ring-mica", "target": "ring-spindle",
		"after": "mica_onward_bobbin_fifteenth",
		"name": "Polished stone offcut with softened edges for Spindle, Sixteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Spindle at the thread-dyeing terrace to accept a polished stone offcut with softened edges, neighbour to neighbour the halfway way round and across the ring.",
		"remind": "Spindle keeps the thread-dyeing terrace. A polished stone offcut with softened edges for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Mica? Accepted with both hands. Tell Mica our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the thread-dyeing terrace, door answering door halfway round. Mica left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 421,
	},
	"sorrel_onward_crabapple_sixteenth": {
		"giver": "ring-sorrel", "target": "ring-crabapple",
		"after": "sorrel_onward_pollen_fifteenth",
		"name": "Knotted bundle of dried herbs for a traveller's tea for Crabapple, Sixteenth Ask",
		"ask": "One more door, halfway round, across the circuits and facing home: word to Crabapple at the orchard fruit sorting that a knotted bundle of dried herbs for a traveller's tea is theirs whenever your road bends five pockets onward that way.",
		"remind": "Crabapple at the orchard fruit sorting, and a knotted bundle of dried herbs for a traveller's tea waiting to travel. The halfway way round is still a neighbourly way to arrive.",
		"target_line": "Sorrel thought of us, halfway round the ring? Then the day improves. Tell Sorrel the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the orchard fruit sorting: thanks, lamplight, and a promise to pass the next kindness on. Sorrel counts that a fair trade, warmly.",
		"material": "stew", "count": 1, "coins": 422,
	},
	"juniper_onward_orrin_sixteenth": {
		"giver": "ring-juniper", "target": "ring-orrin",
		"after": "juniper_onward_lark_fifteenth",
		"name": "Packet of route notices, sorted by destination for Orrin, Sixteenth Ask",
		"ask": "Pass this onward for me, please: a packet of route notices, sorted by destination, for Orrin at the north weather watch. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Orrin at the north weather watch. Pass a packet of route notices, sorted by destination onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Juniper? That is the best kind. Tell Juniper it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the north weather watch and is already talked of as something to pass on. Juniper smiled and left the light on.",
		"material": "wickthread", "count": 2, "coins": 423,
	},
	"inkwell_onward_rill_sixteenth": {
		"giver": "ring-inkwell", "target": "ring-rill",
		"after": "inkwell_onward_pearl_fifteenth",
		"name": "Small stack of pressed paper, smooth side up for Rill, Sixteenth Ask",
		"ask": "Halfway round the ring and across to the other circuit this time, five pockets onward where the road answers itself: carry a small stack of pressed paper, smooth side up to Rill at the quiet fountain waters, with thanks and no hurry attached to it at all.",
		"remind": "Rill at the quiet fountain waters. A small stack of pressed paper, smooth side up, five pockets onward and across the circuits, whenever your road passes kindly that way.",
		"target_line": "From Inkwell, halfway round and across to my door? Then yes, gladly. Tell Inkwell the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the quiet fountain waters in warm lamplight, received like it was always expected. Inkwell left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 424,
	},
	"tansy_onward_barley_sixteenth": {
		"giver": "ring-tansy", "target": "ring-barley",
		"after": "tansy_onward_honey_fifteenth",
		"name": "Quilted cushion for the rest bench for Barley, Sixteenth Ask",
		"ask": "The kindness keeps moving, so it should not cool at my door. Ask Barley at the seed store trays to accept a quilted cushion for the rest bench, neighbour to neighbour the halfway way round and across the ring.",
		"remind": "Barley keeps the seed store trays. A quilted cushion for the rest bench for them, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Tansy? Accepted with both hands. Tell Tansy our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the seed store trays, door answering door halfway round. Tansy left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 425,
	},
	"bobbin_onward_slate_sixteenth": {
		"giver": "ring-bobbin", "target": "ring-slate",
		"after": "bobbin_onward_mica_fifteenth",
		"name": "Strip of first loom cloth, crooked hem and all for Slate, Sixteenth Ask",
		"ask": "One more door, halfway round, across the circuits and facing home: word to Slate at the south field notes that a strip of first loom cloth, crooked hem and all is theirs whenever your road bends five pockets onward that way.",
		"remind": "Slate at the south field notes, and a strip of first loom cloth, crooked hem and all waiting to travel. The halfway way round is still a neighbourly way to arrive.",
		"target_line": "Bobbin thought of us, halfway round the ring? Then the day improves. Tell Bobbin the bench is dry, the kettle is on, and thanks are warm here.",
		"done": "Received with interest at the south field notes: thanks, lamplight, and a promise to pass the next kindness on. Bobbin counts that a fair trade, warmly.",
		"material": "lantern_amber", "count": 3, "coins": 426,
	},
	"pollen_onward_clover_sixteenth": {
		"giver": "ring-pollen", "target": "ring-clover",
		"after": "pollen_onward_sorrel_fifteenth",
		"name": "Pressed blossom card, colours kept true for Clover, Sixteenth Ask",
		"ask": "Pass this onward for me, please: a pressed blossom card, colours kept true, for Clover at the quiet moss grove. A kindness received is only finished when it is moving again, and this one has waited kindly.",
		"remind": "Clover at the quiet moss grove. Pass a pressed blossom card, colours kept true onward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "Passed onward from Pollen? That is the best kind. Tell Pollen it landed soft, and the lamp here answers theirs across the ring tonight.",
		"done": "The kindness landed soft at the quiet moss grove and is already talked of as something to pass on. Pollen smiled and left the light on.",
		"material": "bark", "count": 2, "coins": 427,
	},
}

## Seventeenth asks (wave 37): one more chain-gated errand
## per resident on ring_ask17_/ring_met17_/ring_done17_
## keys, one pocket back around the ring -- the first
## homeward round after sixteen onward ones -- crossed
## between circuits except Orrin and Lark, whose crossed
## back-doors were spent in rounds five and six and who
## step back within their own circuit instead. Audited
## new against rounds 1-16 (340/340 unique pairings,
## targets once, no two-cycles); two unused doors per
## giver remain for later rounds.
const SEVENTEENTH_QUESTS := {
	"orrin_onward_crabapple_seventeenth": {
		"giver": "ring-orrin", "target": "ring-crabapple",
		"after": "orrin_onward_juniper_sixteenth",
		"name": "Evening cloud-line reading, inked plain for Crabapple, Seventeenth Ask",
		"ask": "Sixteen rounds the kindness walked onward, so this time it walks one pocket back: carry an evening cloud-line reading, inked plain to Crabapple at the orchard fruit sorting, with thanks and no hurry attached to it at all.",
		"remind": "Crabapple at the orchard fruit sorting. An evening cloud-line reading, inked plain, one pocket back around the ring, whenever your road passes kindly that way home.",
		"target_line": "From Orrin, one pocket back to my door? Then yes, gladly. Tell Orrin the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the orchard fruit sorting in warm lamplight, received like it was always expected. Orrin left a lamp burning for the road home.",
		"material": "stew", "count": 1, "coins": 428,
	},
	"rill_onward_lark_seventeenth": {
		"giver": "ring-rill", "target": "ring-lark",
		"after": "rill_onward_inkwell_sixteenth",
		"name": "Covered cup of fountain water, drawn cool for Lark, Seventeenth Ask",
		"ask": "The ring turns homeward for once, one pocket back the way it came. Ask Lark at the trail mending path to accept a covered cup of fountain water, drawn cool, neighbour to neighbour, whenever the road is kind.",
		"remind": "Lark keeps the trail mending path. A covered cup of fountain water, drawn cool for them, one pocket back, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Rill? Accepted with both hands. Tell Rill our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the trail mending path, door answering door one pocket back. Rill left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 429,
	},
	"barley_onward_pearl_seventeenth": {
		"giver": "ring-barley", "target": "ring-pearl",
		"after": "barley_onward_tansy_sixteenth",
		"name": "Paper twist of late seed, labelled by row for Pearl, Seventeenth Ask",
		"ask": "Kindness should know the road both ways, so one pocket back this time: take a paper twist of late seed, labelled by row to Pearl at the reed basketmaking, and tell them the thanks travel with it, warm as lamplight.",
		"remind": "Pearl at the reed basketmaking, and a paper twist of late seed, labelled by row waiting to travel one pocket back. The homeward way round is still a neighbourly way to arrive.",
		"target_line": "One pocket back and still neighbourly -- gladly. Tell Barley the kettle is on whenever their road comes this way, and the threshold lamp stays warm.",
		"done": "It sits by the reed basketmaking in the evening glow, thanked twice over. Barley kept a warm light in the window for whoever walks home late.",
		"material": "feather", "count": 3, "coins": 430,
	},
	"slate_onward_honey_seventeenth": {
		"giver": "ring-slate", "target": "ring-honey",
		"after": "slate_onward_bobbin_sixteenth",
		"name": "Field-note card with the west path sketched fair for Honey, Seventeenth Ask",
		"ask": "One pocket back around the ring, the way the lanterns are lit at dusk: carry a field-note card with the west path sketched fair to Honey at the orchard courier route, no hurry on it at all, and come home by the lit road.",
		"remind": "Honey at the orchard courier route. Pass a field-note card with the west path sketched fair one pocket back whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "From Slate? Then the ring knows both directions. Tell Slate thanks, and that our window light answers theirs across the pocket.",
		"done": "Delivered at the orchard courier route as the lanterns came on, the homeward road quiet around it. Slate left the gate lamp warm for travellers.",
		"material": "mist", "count": 2, "coins": 431,
	},
	"clover_onward_mica_seventeenth": {
		"giver": "ring-clover", "target": "ring-mica",
		"after": "clover_onward_pollen_sixteenth",
		"name": "Clover sprig pressed between damp cloth for Mica, Seventeenth Ask",
		"ask": "Sixteen rounds the kindness walked onward, so this time it walks one pocket back: carry a clover sprig pressed between damp cloth to Mica at the stone conservator bench, with thanks and no hurry attached to it at all.",
		"remind": "Mica at the stone conservator bench. A clover sprig pressed between damp cloth, one pocket back around the ring, whenever your road passes kindly that way home.",
		"target_line": "From Clover, one pocket back to my door? Then yes, gladly. Tell Clover the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the stone conservator bench in warm lamplight, received like it was always expected. Clover left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 432,
	},
	"copper_onward_sorrel_seventeenth": {
		"giver": "ring-copper", "target": "ring-sorrel",
		"after": "copper_onward_lark_sixteenth",
		"name": "Spare wheel washer, polished bright for Sorrel, Seventeenth Ask",
		"ask": "The ring turns homeward for once, one pocket back the way it came. Ask Sorrel at the quiet grove herbs to accept a spare wheel washer, polished bright, neighbour to neighbour, whenever the road is kind.",
		"remind": "Sorrel keeps the quiet grove herbs. A spare wheel washer, polished bright for them, one pocket back, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Copper? Accepted with both hands. Tell Copper our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the quiet grove herbs, door answering door one pocket back. Copper left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 433,
	},
	"fable_onward_juniper_seventeenth": {
		"giver": "ring-fable", "target": "ring-juniper",
		"after": "fable_onward_pearl_sixteenth",
		"name": "Copied page about patient roads, margins left wide for Juniper, Seventeenth Ask",
		"ask": "Kindness should know the road both ways, so one pocket back this time: take a copied page about patient roads, margins left wide to Juniper at the route clerk notices, and tell them the thanks travel with it, warm as lamplight.",
		"remind": "Juniper at the route clerk notices, and a copied page about patient roads, margins left wide waiting to travel one pocket back. The homeward way round is still a neighbourly way to arrive.",
		"target_line": "One pocket back and still neighbourly -- gladly. Tell Fable the kettle is on whenever their road comes this way, and the threshold lamp stays warm.",
		"done": "It sits by the route clerk notices in the evening glow, thanked twice over. Fable kept a warm light in the window for whoever walks home late.",
		"material": "stew", "count": 1, "coins": 434,
	},
	"ash_onward_inkwell_seventeenth": {
		"giver": "ring-ash", "target": "ring-inkwell",
		"after": "ash_onward_honey_sixteenth",
		"name": "Green vine hoop, bent round and tied soft for Inkwell, Seventeenth Ask",
		"ask": "One pocket back around the ring, the way the lanterns are lit at dusk: carry a green vine hoop, bent round and tied soft to Inkwell at the paper-making vats, no hurry on it at all, and come home by the lit road.",
		"remind": "Inkwell at the paper-making vats. Pass a green vine hoop, bent round and tied soft one pocket back whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "From Ash? Then the ring knows both directions. Tell Ash thanks, and that our window light answers theirs across the pocket.",
		"done": "Delivered at the paper-making vats as the lanterns came on, the homeward road quiet around it. Ash left the gate lamp warm for travellers.",
		"material": "wickthread", "count": 2, "coins": 435,
	},
	"spindle_onward_tansy_seventeenth": {
		"giver": "ring-spindle", "target": "ring-tansy",
		"after": "spindle_onward_mica_sixteenth",
		"name": "Spool of dyed thread, wound even for Tansy, Seventeenth Ask",
		"ask": "Sixteen rounds the kindness walked onward, so this time it walks one pocket back: carry a spool of dyed thread, wound even to Tansy at the rootwalk rest stop, with thanks and no hurry attached to it at all.",
		"remind": "Tansy at the rootwalk rest stop. A spool of dyed thread, wound even, one pocket back around the ring, whenever your road passes kindly that way home.",
		"target_line": "From Spindle, one pocket back to my door? Then yes, gladly. Tell Spindle the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the rootwalk rest stop in warm lamplight, received like it was always expected. Spindle left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 436,
	},
	"crabapple_onward_bobbin_seventeenth": {
		"giver": "ring-crabapple", "target": "ring-bobbin",
		"after": "crabapple_onward_sorrel_sixteenth",
		"name": "Jar of crabapple jelly, sealed clear for Bobbin, Seventeenth Ask",
		"ask": "The ring turns homeward for once, one pocket back the way it came. Ask Bobbin at the silk-terrace loom to accept a jar of crabapple jelly, sealed clear, neighbour to neighbour, whenever the road is kind.",
		"remind": "Bobbin keeps the silk-terrace loom. A jar of crabapple jelly, sealed clear for them, one pocket back, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Crabapple? Accepted with both hands. Tell Crabapple our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the silk-terrace loom, door answering door one pocket back. Crabapple left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 437,
	},
	"lark_onward_pollen_seventeenth": {
		"giver": "ring-lark", "target": "ring-pollen",
		"after": "lark_onward_copper_sixteenth",
		"name": "Trail marker reed, notched for the return for Pollen, Seventeenth Ask",
		"ask": "Kindness should know the road both ways, so one pocket back this time: take a trail marker reed, notched for the return to Pollen at the orchard blossoms, and tell them the thanks travel with it, warm as lamplight.",
		"remind": "Pollen at the orchard blossoms, and a trail marker reed, notched for the return waiting to travel one pocket back. The homeward way round is still a neighbourly way to arrive.",
		"target_line": "One pocket back and still neighbourly -- gladly. Tell Lark the kettle is on whenever their road comes this way, and the threshold lamp stays warm.",
		"done": "It sits by the orchard blossoms in the evening glow, thanked twice over. Lark kept a warm light in the window for whoever walks home late.",
		"material": "lantern_amber", "count": 3, "coins": 438,
	},
	"pearl_onward_orrin_seventeenth": {
		"giver": "ring-pearl", "target": "ring-orrin",
		"after": "pearl_onward_fable_sixteenth",
		"name": "Reed coaster, woven snug and even for Orrin, Seventeenth Ask",
		"ask": "One pocket back around the ring, the way the lanterns are lit at dusk: carry a reed coaster, woven snug and even to Orrin at the north weather watch, no hurry on it at all, and come home by the lit road.",
		"remind": "Orrin at the north weather watch. Pass a reed coaster, woven snug and even one pocket back whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "From Pearl? Then the ring knows both directions. Tell Pearl thanks, and that our window light answers theirs across the pocket.",
		"done": "Delivered at the north weather watch as the lanterns came on, the homeward road quiet around it. Pearl left the gate lamp warm for travellers.",
		"material": "bark", "count": 2, "coins": 439,
	},
	"honey_onward_rill_seventeenth": {
		"giver": "ring-honey", "target": "ring-rill",
		"after": "honey_onward_ash_sixteenth",
		"name": "Wax-sealed taste of heather honey for Rill, Seventeenth Ask",
		"ask": "Sixteen rounds the kindness walked onward, so this time it walks one pocket back: carry a wax-sealed taste of heather honey to Rill at the quiet fountain waters, with thanks and no hurry attached to it at all.",
		"remind": "Rill at the quiet fountain waters. A wax-sealed taste of heather honey, one pocket back around the ring, whenever your road passes kindly that way home.",
		"target_line": "From Honey, one pocket back to my door? Then yes, gladly. Tell Honey the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the quiet fountain waters in warm lamplight, received like it was always expected. Honey left a lamp burning for the road home.",
		"material": "stew", "count": 1, "coins": 440,
	},
	"mica_onward_barley_seventeenth": {
		"giver": "ring-mica", "target": "ring-barley",
		"after": "mica_onward_spindle_sixteenth",
		"name": "Flat stone marker with softened edges for Barley, Seventeenth Ask",
		"ask": "The ring turns homeward for once, one pocket back the way it came. Ask Barley at the seed store trays to accept a flat stone marker with softened edges, neighbour to neighbour, whenever the road is kind.",
		"remind": "Barley keeps the seed store trays. A flat stone marker with softened edges for them, one pocket back, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Mica? Accepted with both hands. Tell Mica our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the seed store trays, door answering door one pocket back. Mica left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 441,
	},
	"sorrel_onward_slate_seventeenth": {
		"giver": "ring-sorrel", "target": "ring-slate",
		"after": "sorrel_onward_crabapple_sixteenth",
		"name": "Knotted bundle of dried herbs for evening tea for Slate, Seventeenth Ask",
		"ask": "Kindness should know the road both ways, so one pocket back this time: take a knotted bundle of dried herbs for evening tea to Slate at the south field notes, and tell them the thanks travel with it, warm as lamplight.",
		"remind": "Slate at the south field notes, and a knotted bundle of dried herbs for evening tea waiting to travel one pocket back. The homeward way round is still a neighbourly way to arrive.",
		"target_line": "One pocket back and still neighbourly -- gladly. Tell Sorrel the kettle is on whenever their road comes this way, and the threshold lamp stays warm.",
		"done": "It sits by the south field notes in the evening glow, thanked twice over. Sorrel kept a warm light in the window for whoever walks home late.",
		"material": "feather", "count": 3, "coins": 442,
	},
	"juniper_onward_clover_seventeenth": {
		"giver": "ring-juniper", "target": "ring-clover",
		"after": "juniper_onward_orrin_sixteenth",
		"name": "Packet of route notices, sorted by pocket for Clover, Seventeenth Ask",
		"ask": "One pocket back around the ring, the way the lanterns are lit at dusk: carry a packet of route notices, sorted by pocket to Clover at the quiet moss grove, no hurry on it at all, and come home by the lit road.",
		"remind": "Clover at the quiet moss grove. Pass a packet of route notices, sorted by pocket one pocket back whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "From Juniper? Then the ring knows both directions. Tell Juniper thanks, and that our window light answers theirs across the pocket.",
		"done": "Delivered at the quiet moss grove as the lanterns came on, the homeward road quiet around it. Juniper left the gate lamp warm for travellers.",
		"material": "mist", "count": 2, "coins": 443,
	},
	"inkwell_onward_copper_seventeenth": {
		"giver": "ring-inkwell", "target": "ring-copper",
		"after": "inkwell_onward_rill_sixteenth",
		"name": "Small stack of pressed paper, deckle edge kept for Copper, Seventeenth Ask",
		"ask": "Sixteen rounds the kindness walked onward, so this time it walks one pocket back: carry a small stack of pressed paper, deckle edge kept to Copper at the wheelwright yard, with thanks and no hurry attached to it at all.",
		"remind": "Copper at the wheelwright yard. A small stack of pressed paper, deckle edge kept, one pocket back around the ring, whenever your road passes kindly that way home.",
		"target_line": "From Inkwell, one pocket back to my door? Then yes, gladly. Tell Inkwell the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the wheelwright yard in warm lamplight, received like it was always expected. Inkwell left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 444,
	},
	"tansy_onward_fable_seventeenth": {
		"giver": "ring-tansy", "target": "ring-fable",
		"after": "tansy_onward_barley_sixteenth",
		"name": "Quilted pad for the garden bench for Fable, Seventeenth Ask",
		"ask": "The ring turns homeward for once, one pocket back the way it came. Ask Fable at the manuscript shelves to accept a quilted pad for the garden bench, neighbour to neighbour, whenever the road is kind.",
		"remind": "Fable keeps the manuscript shelves. A quilted pad for the garden bench for them, one pocket back, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Tansy? Accepted with both hands. Tell Tansy our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the manuscript shelves, door answering door one pocket back. Tansy left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 445,
	},
	"bobbin_onward_ash_seventeenth": {
		"giver": "ring-bobbin", "target": "ring-ash",
		"after": "bobbin_onward_slate_sixteenth",
		"name": "Strip of loom cloth, hem turned true for Ash, Seventeenth Ask",
		"ask": "Kindness should know the road both ways, so one pocket back this time: take a strip of loom cloth, hem turned true to Ash at the rootwalk vines, and tell them the thanks travel with it, warm as lamplight.",
		"remind": "Ash at the rootwalk vines, and a strip of loom cloth, hem turned true waiting to travel one pocket back. The homeward way round is still a neighbourly way to arrive.",
		"target_line": "One pocket back and still neighbourly -- gladly. Tell Bobbin the kettle is on whenever their road comes this way, and the threshold lamp stays warm.",
		"done": "It sits by the rootwalk vines in the evening glow, thanked twice over. Bobbin kept a warm light in the window for whoever walks home late.",
		"material": "stew", "count": 1, "coins": 446,
	},
	"pollen_onward_spindle_seventeenth": {
		"giver": "ring-pollen", "target": "ring-spindle",
		"after": "pollen_onward_clover_sixteenth",
		"name": "Pressed blossom card, petals kept bright for Spindle, Seventeenth Ask",
		"ask": "One pocket back around the ring, the way the lanterns are lit at dusk: carry a pressed blossom card, petals kept bright to Spindle at the thread-dyeing terrace, no hurry on it at all, and come home by the lit road.",
		"remind": "Spindle at the thread-dyeing terrace. Pass a pressed blossom card, petals kept bright one pocket back whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "From Pollen? Then the ring knows both directions. Tell Pollen thanks, and that our window light answers theirs across the pocket.",
		"done": "Delivered at the thread-dyeing terrace as the lanterns came on, the homeward road quiet around it. Pollen left the gate lamp warm for travellers.",
		"material": "wickthread", "count": 2, "coins": 447,
	},
}

## Eighteenth asks (wave 38): one more chain-gated errand
## per resident on ring_ask18_/ring_met18_/ring_done18_
## keys, the second homeward round, each to one of the
## giver's two still-unvisited doors. Audited new against
## rounds 1-17 (360/360 unique pairings, targets once, no
## two-cycles); one unused door per giver remains.
const EIGHTEENTH_QUESTS := {
	"orrin_onward_mica_eighteenth": {
		"giver": "ring-orrin", "target": "ring-mica",
		"after": "orrin_onward_crabapple_seventeenth",
		"name": "Dawn sky sketch, horizon kept level for Mica, Eighteenth Ask",
		"ask": "One homeward round taught the road both ways, so the kindness walks it again: carry a dawn sky sketch, horizon kept level to Mica at the stone conservator bench, with thanks and no hurry attached to it at all.",
		"remind": "Mica at the stone conservator bench. A dawn sky sketch, horizon kept level, homeward around the ring once more, whenever your road passes kindly that way.",
		"target_line": "From Orrin, homeward to my door again? Then yes, gladly. Tell Orrin the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the stone conservator bench in warm lamplight, received like it was always expected. Orrin left a lamp burning for the road home.",
		"material": "stew", "count": 1, "coins": 448,
	},
	"rill_onward_clover_eighteenth": {
		"giver": "ring-rill", "target": "ring-clover",
		"after": "rill_onward_lark_seventeenth",
		"name": "Cup of fountain water with mint, drawn at first light for Clover, Eighteenth Ask",
		"ask": "The ring turns homeward a second time, neighbour to neighbour. Ask Clover at the quiet moss grove to accept a cup of fountain water with mint, drawn at first light, whenever the road is kind and the light is good.",
		"remind": "Clover keeps the quiet moss grove. A cup of fountain water with mint, drawn at first light for them, homeward once more, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Rill? Accepted with both hands. Tell Rill our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the quiet moss grove, door answering door homeward. Rill left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 449,
	},
	"barley_onward_copper_eighteenth": {
		"giver": "ring-barley", "target": "ring-copper",
		"after": "barley_onward_pearl_seventeenth",
		"name": "Twist of barley flour, sifted fine for Copper, Eighteenth Ask",
		"ask": "Kindness knows the road both ways now, so homeward again: take a twist of barley flour, sifted fine to Copper at the wheelwright yard, and tell them the thanks travel with it, warm as lamplight.",
		"remind": "Copper at the wheelwright yard, and a twist of barley flour, sifted fine waiting to travel homeward. The way back round is still a neighbourly way to arrive.",
		"target_line": "Homeward and still neighbourly -- gladly. Tell Barley the kettle is on whenever their road comes this way, and the threshold lamp stays warm.",
		"done": "It sits by the wheelwright yard in the evening glow, thanked twice over. Barley kept a warm light in the window for whoever walks home late.",
		"material": "feather", "count": 3, "coins": 450,
	},
	"slate_onward_fable_eighteenth": {
		"giver": "ring-slate", "target": "ring-fable",
		"after": "slate_onward_honey_seventeenth",
		"name": "Smooth slate offcut, edges softened for Fable, Eighteenth Ask",
		"ask": "Homeward around the ring, the way the lanterns are lit at dusk: carry a smooth slate offcut, edges softened to Fable at the manuscript shelves, no hurry on it at all, and come home by the lit road.",
		"remind": "Fable at the manuscript shelves. Pass a smooth slate offcut, edges softened homeward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "From Slate? Then the ring knows both directions well. Tell Slate thanks, and that our window light answers theirs across the pocket.",
		"done": "Delivered at the manuscript shelves as the lanterns came on, the homeward road quiet around it. Slate left the gate lamp warm for travellers.",
		"material": "mist", "count": 2, "coins": 451,
	},
	"clover_onward_slate_eighteenth": {
		"giver": "ring-clover", "target": "ring-slate",
		"after": "clover_onward_mica_seventeenth",
		"name": "Pressed clover chain, still green for Slate, Eighteenth Ask",
		"ask": "One homeward round taught the road both ways, so the kindness walks it again: carry a pressed clover chain, still green to Slate at the south field notes, with thanks and no hurry attached to it at all.",
		"remind": "Slate at the south field notes. A pressed clover chain, still green, homeward around the ring once more, whenever your road passes kindly that way.",
		"target_line": "From Clover, homeward to my door again? Then yes, gladly. Tell Clover the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the south field notes in warm lamplight, received like it was always expected. Clover left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 452,
	},
	"copper_onward_spindle_eighteenth": {
		"giver": "ring-copper", "target": "ring-spindle",
		"after": "copper_onward_sorrel_seventeenth",
		"name": "Copper rivet set, sorted by size for Spindle, Eighteenth Ask",
		"ask": "The ring turns homeward a second time, neighbour to neighbour. Ask Spindle at the thread-dyeing terrace to accept a copper rivet set, sorted by size, whenever the road is kind and the light is good.",
		"remind": "Spindle keeps the thread-dyeing terrace. A copper rivet set, sorted by size for them, homeward once more, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Copper? Accepted with both hands. Tell Copper our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the thread-dyeing terrace, door answering door homeward. Copper left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 453,
	},
	"fable_onward_pollen_eighteenth": {
		"giver": "ring-fable", "target": "ring-pollen",
		"after": "fable_onward_juniper_seventeenth",
		"name": "Copied tale of patient roads, ending left hopeful for Pollen, Eighteenth Ask",
		"ask": "Kindness knows the road both ways now, so homeward again: take a copied tale of patient roads, ending left hopeful to Pollen at the orchard blossoms, and tell them the thanks travel with it, warm as lamplight.",
		"remind": "Pollen at the orchard blossoms, and a copied tale of patient roads, ending left hopeful waiting to travel homeward. The way back round is still a neighbourly way to arrive.",
		"target_line": "Homeward and still neighbourly -- gladly. Tell Fable the kettle is on whenever their road comes this way, and the threshold lamp stays warm.",
		"done": "It sits by the orchard blossoms in the evening glow, thanked twice over. Fable kept a warm light in the window for whoever walks home late.",
		"material": "stew", "count": 1, "coins": 454,
	},
	"ash_onward_lark_eighteenth": {
		"giver": "ring-ash", "target": "ring-lark",
		"after": "ash_onward_inkwell_seventeenth",
		"name": "Bundle of ash kindling, tied with vine for Lark, Eighteenth Ask",
		"ask": "Homeward around the ring, the way the lanterns are lit at dusk: carry a bundle of ash kindling, tied with vine to Lark at the trail mending path, no hurry on it at all, and come home by the lit road.",
		"remind": "Lark at the trail mending path. Pass a bundle of ash kindling, tied with vine homeward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "From Ash? Then the ring knows both directions well. Tell Ash thanks, and that our window light answers theirs across the pocket.",
		"done": "Delivered at the trail mending path as the lanterns came on, the homeward road quiet around it. Ash left the gate lamp warm for travellers.",
		"material": "wickthread", "count": 2, "coins": 455,
	},
	"spindle_onward_rill_eighteenth": {
		"giver": "ring-spindle", "target": "ring-rill",
		"after": "spindle_onward_tansy_seventeenth",
		"name": "Bobbin of undyed thread, wound true for Rill, Eighteenth Ask",
		"ask": "One homeward round taught the road both ways, so the kindness walks it again: carry a bobbin of undyed thread, wound true to Rill at the quiet fountain waters, with thanks and no hurry attached to it at all.",
		"remind": "Rill at the quiet fountain waters. A bobbin of undyed thread, wound true, homeward around the ring once more, whenever your road passes kindly that way.",
		"target_line": "From Spindle, homeward to my door again? Then yes, gladly. Tell Spindle the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the quiet fountain waters in warm lamplight, received like it was always expected. Spindle left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 456,
	},
	"crabapple_onward_honey_eighteenth": {
		"giver": "ring-crabapple", "target": "ring-honey",
		"after": "crabapple_onward_bobbin_seventeenth",
		"name": "Jar of crabapple butter, sealed bright for Honey, Eighteenth Ask",
		"ask": "The ring turns homeward a second time, neighbour to neighbour. Ask Honey at the orchard courier route to accept a jar of crabapple butter, sealed bright, whenever the road is kind and the light is good.",
		"remind": "Honey keeps the orchard courier route. A jar of crabapple butter, sealed bright for them, homeward once more, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Crabapple? Accepted with both hands. Tell Crabapple our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the orchard courier route, door answering door homeward. Crabapple left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 457,
	},
	"lark_onward_orrin_eighteenth": {
		"giver": "ring-lark", "target": "ring-orrin",
		"after": "lark_onward_pollen_seventeenth",
		"name": "Feather bookmark, barbs combed straight for Orrin, Eighteenth Ask",
		"ask": "Kindness knows the road both ways now, so homeward again: take a feather bookmark, barbs combed straight to Orrin at the north weather watch, and tell them the thanks travel with it, warm as lamplight.",
		"remind": "Orrin at the north weather watch, and a feather bookmark, barbs combed straight waiting to travel homeward. The way back round is still a neighbourly way to arrive.",
		"target_line": "Homeward and still neighbourly -- gladly. Tell Lark the kettle is on whenever their road comes this way, and the threshold lamp stays warm.",
		"done": "It sits by the north weather watch in the evening glow, thanked twice over. Lark kept a warm light in the window for whoever walks home late.",
		"material": "lantern_amber", "count": 3, "coins": 458,
	},
	"pearl_onward_sorrel_eighteenth": {
		"giver": "ring-pearl", "target": "ring-sorrel",
		"after": "pearl_onward_orrin_seventeenth",
		"name": "String of pearl buttons, counted twice for Sorrel, Eighteenth Ask",
		"ask": "Homeward around the ring, the way the lanterns are lit at dusk: carry a string of pearl buttons, counted twice to Sorrel at the quiet grove herbs, no hurry on it at all, and come home by the lit road.",
		"remind": "Sorrel at the quiet grove herbs. Pass a string of pearl buttons, counted twice homeward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "From Pearl? Then the ring knows both directions well. Tell Pearl thanks, and that our window light answers theirs across the pocket.",
		"done": "Delivered at the quiet grove herbs as the lanterns came on, the homeward road quiet around it. Pearl left the gate lamp warm for travellers.",
		"material": "bark", "count": 2, "coins": 459,
	},
	"honey_onward_barley_eighteenth": {
		"giver": "ring-honey", "target": "ring-barley",
		"after": "honey_onward_rill_seventeenth",
		"name": "Small honeycomb square in wax paper for Barley, Eighteenth Ask",
		"ask": "One homeward round taught the road both ways, so the kindness walks it again: carry a small honeycomb square in wax paper to Barley at the seed store trays, with thanks and no hurry attached to it at all.",
		"remind": "Barley at the seed store trays. A small honeycomb square in wax paper, homeward around the ring once more, whenever your road passes kindly that way.",
		"target_line": "From Honey, homeward to my door again? Then yes, gladly. Tell Honey the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the seed store trays in warm lamplight, received like it was always expected. Honey left a lamp burning for the road home.",
		"material": "stew", "count": 1, "coins": 460,
	},
	"mica_onward_inkwell_eighteenth": {
		"giver": "ring-mica", "target": "ring-inkwell",
		"after": "mica_onward_barley_seventeenth",
		"name": "Mica flake in a paper sleeve, catching light for Inkwell, Eighteenth Ask",
		"ask": "The ring turns homeward a second time, neighbour to neighbour. Ask Inkwell at the paper-making vats to accept a mica flake in a paper sleeve, catching light, whenever the road is kind and the light is good.",
		"remind": "Inkwell keeps the paper-making vats. A mica flake in a paper sleeve, catching light for them, homeward once more, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Mica? Accepted with both hands. Tell Mica our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the paper-making vats, door answering door homeward. Mica left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 461,
	},
	"sorrel_onward_tansy_eighteenth": {
		"giver": "ring-sorrel", "target": "ring-tansy",
		"after": "sorrel_onward_slate_seventeenth",
		"name": "Sorrel leaves pressed flat for soup for Tansy, Eighteenth Ask",
		"ask": "Kindness knows the road both ways now, so homeward again: take a sorrel leaves pressed flat for soup to Tansy at the rootwalk rest stop, and tell them the thanks travel with it, warm as lamplight.",
		"remind": "Tansy at the rootwalk rest stop, and a sorrel leaves pressed flat for soup waiting to travel homeward. The way back round is still a neighbourly way to arrive.",
		"target_line": "Homeward and still neighbourly -- gladly. Tell Sorrel the kettle is on whenever their road comes this way, and the threshold lamp stays warm.",
		"done": "It sits by the rootwalk rest stop in the evening glow, thanked twice over. Sorrel kept a warm light in the window for whoever walks home late.",
		"material": "feather", "count": 3, "coins": 462,
	},
	"juniper_onward_bobbin_eighteenth": {
		"giver": "ring-juniper", "target": "ring-bobbin",
		"after": "juniper_onward_clover_seventeenth",
		"name": "Juniper sprig with berries, wrapped damp for Bobbin, Eighteenth Ask",
		"ask": "Homeward around the ring, the way the lanterns are lit at dusk: carry a juniper sprig with berries, wrapped damp to Bobbin at the silk-terrace loom, no hurry on it at all, and come home by the lit road.",
		"remind": "Bobbin at the silk-terrace loom. Pass a juniper sprig with berries, wrapped damp homeward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "From Juniper? Then the ring knows both directions well. Tell Juniper thanks, and that our window light answers theirs across the pocket.",
		"done": "Delivered at the silk-terrace loom as the lanterns came on, the homeward road quiet around it. Juniper left the gate lamp warm for travellers.",
		"material": "mist", "count": 2, "coins": 463,
	},
	"inkwell_onward_juniper_eighteenth": {
		"giver": "ring-inkwell", "target": "ring-juniper",
		"after": "inkwell_onward_copper_seventeenth",
		"name": "Ink cake wrapped in oiled paper for Juniper, Eighteenth Ask",
		"ask": "One homeward round taught the road both ways, so the kindness walks it again: carry a ink cake wrapped in oiled paper to Juniper at the route clerk notices, with thanks and no hurry attached to it at all.",
		"remind": "Juniper at the route clerk notices. A ink cake wrapped in oiled paper, homeward around the ring once more, whenever your road passes kindly that way.",
		"target_line": "From Inkwell, homeward to my door again? Then yes, gladly. Tell Inkwell the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the route clerk notices in warm lamplight, received like it was always expected. Inkwell left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 464,
	},
	"tansy_onward_ash_eighteenth": {
		"giver": "ring-tansy", "target": "ring-ash",
		"after": "tansy_onward_fable_seventeenth",
		"name": "Tansy posy tied with twine for Ash, Eighteenth Ask",
		"ask": "The ring turns homeward a second time, neighbour to neighbour. Ask Ash at the rootwalk vines to accept a tansy posy tied with twine, whenever the road is kind and the light is good.",
		"remind": "Ash keeps the rootwalk vines. A tansy posy tied with twine for them, homeward once more, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Tansy? Accepted with both hands. Tell Tansy our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the rootwalk vines, door answering door homeward. Tansy left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 465,
	},
	"bobbin_onward_pearl_eighteenth": {
		"giver": "ring-bobbin", "target": "ring-pearl",
		"after": "bobbin_onward_ash_seventeenth",
		"name": "Length of loom braid, pattern kept even for Pearl, Eighteenth Ask",
		"ask": "Kindness knows the road both ways now, so homeward again: take a length of loom braid, pattern kept even to Pearl at the reed basketmaking, and tell them the thanks travel with it, warm as lamplight.",
		"remind": "Pearl at the reed basketmaking, and a length of loom braid, pattern kept even waiting to travel homeward. The way back round is still a neighbourly way to arrive.",
		"target_line": "Homeward and still neighbourly -- gladly. Tell Bobbin the kettle is on whenever their road comes this way, and the threshold lamp stays warm.",
		"done": "It sits by the reed basketmaking in the evening glow, thanked twice over. Bobbin kept a warm light in the window for whoever walks home late.",
		"material": "stew", "count": 1, "coins": 466,
	},
	"pollen_onward_crabapple_eighteenth": {
		"giver": "ring-pollen", "target": "ring-crabapple",
		"after": "pollen_onward_spindle_seventeenth",
		"name": "Pollen-dusted blossom card, colours warm for Crabapple, Eighteenth Ask",
		"ask": "Homeward around the ring, the way the lanterns are lit at dusk: carry a pollen-dusted blossom card, colours warm to Crabapple at the orchard fruit sorting, no hurry on it at all, and come home by the lit road.",
		"remind": "Crabapple at the orchard fruit sorting. Pass a pollen-dusted blossom card, colours warm homeward whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "From Pollen? Then the ring knows both directions well. Tell Pollen thanks, and that our window light answers theirs across the pocket.",
		"done": "Delivered at the orchard fruit sorting as the lanterns came on, the homeward road quiet around it. Pollen left the gate lamp warm for travellers.",
		"material": "wickthread", "count": 2, "coins": 467,
	},
}

## Nineteenth asks (wave 39): one more chain-gated errand
## per resident on ring_ask19_/ring_met19_/ring_done19_
## keys, each to the giver's final unused door -- the one
## resident their kindness had not yet reached. Audited
## new against rounds 1-18, completing all 380 unique
## giver->target pairings (20 residents, every ordered
## pair once), targets once, no two-cycles.
const NINETEENTH_QUESTS := {
	"orrin_onward_pollen_nineteenth": {
		"giver": "ring-orrin", "target": "ring-pollen",
		"after": "orrin_onward_mica_eighteenth",
		"name": "Lamplight weather note, wind arrows pencilled soft for Pollen, Nineteenth Ask",
		"ask": "Every door on the ring but one has had my kindness by now, so this last one is yours to carry: take a lamplight weather note, wind arrows pencilled soft to Pollen at the orchard blossoms, with thanks and no hurry attached to it at all.",
		"remind": "Pollen at the orchard blossoms. Lamplight weather note, wind arrows pencilled soft, the last unvisited door on my ring, whenever your road passes kindly that way home.",
		"target_line": "From Orrin, to the last door they had not knocked on? Then yes, gladly. Tell Orrin the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the orchard blossoms in warm lamplight, and now every door on the ring has been knocked on kindly. Orrin left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 468,
	},
	"rill_onward_sorrel_nineteenth": {
		"giver": "ring-rill", "target": "ring-sorrel",
		"after": "rill_onward_clover_eighteenth",
		"name": "Bottle of fountain water, corked at dusk for Sorrel, Nineteenth Ask",
		"ask": "The ring is nearly whole, neighbour to neighbour. Ask Sorrel at the quiet grove herbs to accept a bottle of fountain water, corked at dusk, the last door my kindness had not reached, whenever the road is kind and the light is good.",
		"remind": "Sorrel at the quiet grove herbs. Bottle of fountain water, corked at dusk for them, the final door on the ring, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Rill? Accepted with both hands. Tell Rill our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the quiet grove herbs, the last door on the ring answered at last. Rill left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 469,
	},
	"barley_onward_juniper_nineteenth": {
		"giver": "ring-barley", "target": "ring-juniper",
		"after": "barley_onward_copper_eighteenth",
		"name": "Seed oats in a stitched pouch, labelled by row for Juniper, Nineteenth Ask",
		"ask": "Kindness has walked to every door but this one, so homeward once more: take seed oats in a stitched pouch, labelled by row to Juniper at the route clerk notices, and tell them the thanks travel with it, warm as lamplight.",
		"remind": "Juniper at the route clerk notices, and seed oats in a stitched pouch, labelled by row waiting to travel to the one door still unvisited. The way round is still a neighbourly way to arrive.",
		"target_line": "The last door, and still neighbourly -- gladly. Tell Barley the kettle is on whenever their road comes this way, and the threshold lamp stays warm.",
		"done": "It sits by the route clerk notices in the evening glow, thanked twice over, the ring of doors complete. Barley kept a warm light in the window for whoever walks home late.",
		"material": "lantern_amber", "count": 3, "coins": 470,
	},
	"slate_onward_inkwell_nineteenth": {
		"giver": "ring-slate", "target": "ring-inkwell",
		"after": "slate_onward_fable_eighteenth",
		"name": "Field-note card, margins ruled kind for Inkwell, Nineteenth Ask",
		"ask": "Homeward around the ring, the way the lanterns are lit at dusk, to the one door still unvisited: carry a field-note card, margins ruled kind to Inkwell at the paper-making vats, no hurry on it at all, and come home by the lit road.",
		"remind": "Inkwell at the paper-making vats. Pass a field-note card, margins ruled kind homeward to the final door whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "From Slate? Then the ring knows every door well. Tell Slate thanks, and that our window light answers theirs across the pocket.",
		"done": "Delivered at the paper-making vats as the lanterns came on, the last unvisited door now lit like all the rest. Slate left the gate lamp warm for travellers.",
		"material": "bark", "count": 2, "coins": 471,
	},
	"clover_onward_tansy_nineteenth": {
		"giver": "ring-clover", "target": "ring-tansy",
		"after": "clover_onward_slate_eighteenth",
		"name": "Clover honey drop in waxed paper, still sweet for Tansy, Nineteenth Ask",
		"ask": "Every door on the ring but one has had my kindness by now, so this last one is yours to carry: take a clover honey drop in waxed paper, still sweet to Tansy at the rootwalk rest stop, with thanks and no hurry attached to it at all.",
		"remind": "Tansy at the rootwalk rest stop. Clover honey drop in waxed paper, still sweet, the last unvisited door on my ring, whenever your road passes kindly that way home.",
		"target_line": "From Clover, to the last door they had not knocked on? Then yes, gladly. Tell Clover the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the rootwalk rest stop in warm lamplight, and now every door on the ring has been knocked on kindly. Clover left a lamp burning for the road home.",
		"material": "stew", "count": 1, "coins": 472,
	},
	"copper_onward_bobbin_nineteenth": {
		"giver": "ring-copper", "target": "ring-bobbin",
		"after": "copper_onward_spindle_eighteenth",
		"name": "Polished copper token, edges smoothed for Bobbin, Nineteenth Ask",
		"ask": "The ring is nearly whole, neighbour to neighbour. Ask Bobbin at the silk-terrace loom to accept a polished copper token, edges smoothed, the last door my kindness had not reached, whenever the road is kind and the light is good.",
		"remind": "Bobbin at the silk-terrace loom. Polished copper token, edges smoothed for them, the final door on the ring, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Copper? Accepted with both hands. Tell Copper our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the silk-terrace loom, the last door on the ring answered at last. Copper left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 473,
	},
	"fable_onward_crabapple_nineteenth": {
		"giver": "ring-fable", "target": "ring-crabapple",
		"after": "fable_onward_pollen_eighteenth",
		"name": "Short tale copied fair, last page left for thanks for Crabapple, Nineteenth Ask",
		"ask": "Kindness has walked to every door but this one, so homeward once more: take a short tale copied fair, last page left for thanks to Crabapple at the orchard fruit sorting, and tell them the thanks travel with it, warm as lamplight.",
		"remind": "Crabapple at the orchard fruit sorting, and a short tale copied fair, last page left for thanks waiting to travel to the one door still unvisited. The way round is still a neighbourly way to arrive.",
		"target_line": "The last door, and still neighbourly -- gladly. Tell Fable the kettle is on whenever their road comes this way, and the threshold lamp stays warm.",
		"done": "It sits by the orchard fruit sorting in the evening glow, thanked twice over, the ring of doors complete. Fable kept a warm light in the window for whoever walks home late.",
		"material": "feather", "count": 3, "coins": 474,
	},
	"ash_onward_orrin_nineteenth": {
		"giver": "ring-ash", "target": "ring-orrin",
		"after": "ash_onward_lark_eighteenth",
		"name": "Ash-wood spoon, sanded smooth for Orrin, Nineteenth Ask",
		"ask": "Homeward around the ring, the way the lanterns are lit at dusk, to the one door still unvisited: carry an ash-wood spoon, sanded smooth to Orrin at the north weather watch, no hurry on it at all, and come home by the lit road.",
		"remind": "Orrin at the north weather watch. Pass an ash-wood spoon, sanded smooth homeward to the final door whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "From Ash? Then the ring knows every door well. Tell Ash thanks, and that our window light answers theirs across the pocket.",
		"done": "Delivered at the north weather watch as the lanterns came on, the last unvisited door now lit like all the rest. Ash left the gate lamp warm for travellers.",
		"material": "mist", "count": 2, "coins": 475,
	},
	"spindle_onward_ash_nineteenth": {
		"giver": "ring-spindle", "target": "ring-ash",
		"after": "spindle_onward_rill_eighteenth",
		"name": "Skein of dyed thread, colour named sunset for Ash, Nineteenth Ask",
		"ask": "Every door on the ring but one has had my kindness by now, so this last one is yours to carry: take a skein of dyed thread, colour named sunset to Ash at the rootwalk vines, with thanks and no hurry attached to it at all.",
		"remind": "Ash at the rootwalk vines. Skein of dyed thread, colour named sunset, the last unvisited door on my ring, whenever your road passes kindly that way home.",
		"target_line": "From Spindle, to the last door they had not knocked on? Then yes, gladly. Tell Spindle the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the rootwalk vines in warm lamplight, and now every door on the ring has been knocked on kindly. Spindle left a lamp burning for the road home.",
		"material": "lantern_amber", "count": 3, "coins": 476,
	},
	"crabapple_onward_barley_nineteenth": {
		"giver": "ring-crabapple", "target": "ring-barley",
		"after": "crabapple_onward_honey_eighteenth",
		"name": "Dried crabapple rings in a paper twist for Barley, Nineteenth Ask",
		"ask": "The ring is nearly whole, neighbour to neighbour. Ask Barley at the seed store trays to accept dried crabapple rings in a paper twist, the last door my kindness had not reached, whenever the road is kind and the light is good.",
		"remind": "Barley at the seed store trays. Dried crabapple rings in a paper twist for them, the final door on the ring, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Crabapple? Accepted with both hands. Tell Crabapple our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the seed store trays, the last door on the ring answered at last. Crabapple left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 477,
	},
	"lark_onward_mica_nineteenth": {
		"giver": "ring-lark", "target": "ring-mica",
		"after": "lark_onward_orrin_eighteenth",
		"name": "Trail-mending twine, waxed and wound neat for Mica, Nineteenth Ask",
		"ask": "Kindness has walked to every door but this one, so homeward once more: take trail-mending twine, waxed and wound neat to Mica at the stone conservator bench, and tell them the thanks travel with it, warm as lamplight.",
		"remind": "Mica at the stone conservator bench, and trail-mending twine, waxed and wound neat waiting to travel to the one door still unvisited. The way round is still a neighbourly way to arrive.",
		"target_line": "The last door, and still neighbourly -- gladly. Tell Lark the kettle is on whenever their road comes this way, and the threshold lamp stays warm.",
		"done": "It sits by the stone conservator bench in the evening glow, thanked twice over, the ring of doors complete. Lark kept a warm light in the window for whoever walks home late.",
		"material": "stew", "count": 1, "coins": 478,
	},
	"pearl_onward_rill_nineteenth": {
		"giver": "ring-pearl", "target": "ring-rill",
		"after": "pearl_onward_sorrel_eighteenth",
		"name": "Reed basket token, weave kept even for Rill, Nineteenth Ask",
		"ask": "Homeward around the ring, the way the lanterns are lit at dusk, to the one door still unvisited: carry a reed basket token, weave kept even to Rill at the quiet fountain waters, no hurry on it at all, and come home by the lit road.",
		"remind": "Rill at the quiet fountain waters. Pass a reed basket token, weave kept even homeward to the final door whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "From Pearl? Then the ring knows every door well. Tell Pearl thanks, and that our window light answers theirs across the pocket.",
		"done": "Delivered at the quiet fountain waters as the lanterns came on, the last unvisited door now lit like all the rest. Pearl left the gate lamp warm for travellers.",
		"material": "wickthread", "count": 2, "coins": 479,
	},
	"honey_onward_pearl_nineteenth": {
		"giver": "ring-honey", "target": "ring-pearl",
		"after": "honey_onward_barley_eighteenth",
		"name": "Jar of honey, comb left golden for Pearl, Nineteenth Ask",
		"ask": "Every door on the ring but one has had my kindness by now, so this last one is yours to carry: take a jar of honey, comb left golden to Pearl at the reed basketmaking, with thanks and no hurry attached to it at all.",
		"remind": "Pearl at the reed basketmaking. Jar of honey, comb left golden, the last unvisited door on my ring, whenever your road passes kindly that way home.",
		"target_line": "From Honey, to the last door they had not knocked on? Then yes, gladly. Tell Honey the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the reed basketmaking in warm lamplight, and now every door on the ring has been knocked on kindly. Honey left a lamp burning for the road home.",
		"material": "feather", "count": 3, "coins": 480,
	},
	"mica_onward_slate_nineteenth": {
		"giver": "ring-mica", "target": "ring-slate",
		"after": "mica_onward_inkwell_eighteenth",
		"name": "Mica window pane, edges taped safe for Slate, Nineteenth Ask",
		"ask": "The ring is nearly whole, neighbour to neighbour. Ask Slate at the south field notes to accept a mica window pane, edges taped safe, the last door my kindness had not reached, whenever the road is kind and the light is good.",
		"remind": "Slate at the south field notes. Mica window pane, edges taped safe for them, the final door on the ring, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Mica? Accepted with both hands. Tell Mica our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the south field notes, the last door on the ring answered at last. Mica left the threshold lamp lit for the next arrival.",
		"material": "mist", "count": 2, "coins": 481,
	},
	"sorrel_onward_clover_nineteenth": {
		"giver": "ring-sorrel", "target": "ring-clover",
		"after": "sorrel_onward_tansy_eighteenth",
		"name": "Sorrel salt in a folded leaf packet for Clover, Nineteenth Ask",
		"ask": "Kindness has walked to every door but this one, so homeward once more: take sorrel salt in a folded leaf packet to Clover at the quiet moss grove, and tell them the thanks travel with it, warm as lamplight.",
		"remind": "Clover at the quiet moss grove, and sorrel salt in a folded leaf packet waiting to travel to the one door still unvisited. The way round is still a neighbourly way to arrive.",
		"target_line": "The last door, and still neighbourly -- gladly. Tell Sorrel the kettle is on whenever their road comes this way, and the threshold lamp stays warm.",
		"done": "It sits by the quiet moss grove in the evening glow, thanked twice over, the ring of doors complete. Sorrel kept a warm light in the window for whoever walks home late.",
		"material": "lantern_amber", "count": 3, "coins": 482,
	},
	"juniper_onward_copper_nineteenth": {
		"giver": "ring-juniper", "target": "ring-copper",
		"after": "juniper_onward_bobbin_eighteenth",
		"name": "Juniper berries strung on linen thread for Copper, Nineteenth Ask",
		"ask": "Homeward around the ring, the way the lanterns are lit at dusk, to the one door still unvisited: carry juniper berries strung on linen thread to Copper at the wheelwright yard, no hurry on it at all, and come home by the lit road.",
		"remind": "Copper at the wheelwright yard. Pass juniper berries strung on linen thread homeward to the final door whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "From Juniper? Then the ring knows every door well. Tell Juniper thanks, and that our window light answers theirs across the pocket.",
		"done": "Delivered at the wheelwright yard as the lanterns came on, the last unvisited door now lit like all the rest. Juniper left the gate lamp warm for travellers.",
		"material": "bark", "count": 2, "coins": 483,
	},
	"inkwell_onward_fable_nineteenth": {
		"giver": "ring-inkwell", "target": "ring-fable",
		"after": "inkwell_onward_juniper_eighteenth",
		"name": "Bottle of walnut ink, cork sealed with wax for Fable, Nineteenth Ask",
		"ask": "Every door on the ring but one has had my kindness by now, so this last one is yours to carry: take a bottle of walnut ink, cork sealed with wax to Fable at the manuscript shelves, with thanks and no hurry attached to it at all.",
		"remind": "Fable at the manuscript shelves. Bottle of walnut ink, cork sealed with wax, the last unvisited door on my ring, whenever your road passes kindly that way home.",
		"target_line": "From Inkwell, to the last door they had not knocked on? Then yes, gladly. Tell Inkwell the thanks travel back the same road, and the lamp here is lit for the walk home.",
		"done": "It rests at the manuscript shelves in warm lamplight, and now every door on the ring has been knocked on kindly. Inkwell left a lamp burning for the road home.",
		"material": "stew", "count": 1, "coins": 484,
	},
	"tansy_onward_lark_nineteenth": {
		"giver": "ring-tansy", "target": "ring-lark",
		"after": "tansy_onward_ash_eighteenth",
		"name": "Dried tansy bundle for the rest-stop shelf for Lark, Nineteenth Ask",
		"ask": "The ring is nearly whole, neighbour to neighbour. Ask Lark at the trail mending path to accept a dried tansy bundle for the rest-stop shelf, the last door my kindness had not reached, whenever the road is kind and the light is good.",
		"remind": "Lark at the trail mending path. Dried tansy bundle for the rest-stop shelf for them, the final door on the ring, no hurry on it at all, whenever the ring road is kind.",
		"target_line": "For us, from Tansy? Accepted with both hands. Tell Tansy our door answers theirs, always, and a lantern hangs beside it for late walkers.",
		"done": "Accepted with both hands at the trail mending path, the last door on the ring answered at last. Tansy left the threshold lamp lit for the next arrival.",
		"material": "wickthread", "count": 2, "coins": 485,
	},
	"bobbin_onward_spindle_nineteenth": {
		"giver": "ring-bobbin", "target": "ring-spindle",
		"after": "bobbin_onward_pearl_eighteenth",
		"name": "Bobbin of silk thread, wound without a snag for Spindle, Nineteenth Ask",
		"ask": "Kindness has walked to every door but this one, so homeward once more: take a bobbin of silk thread, wound without a snag to Spindle at the thread-dyeing terrace, and tell them the thanks travel with it, warm as lamplight.",
		"remind": "Spindle at the thread-dyeing terrace, and a bobbin of silk thread, wound without a snag waiting to travel to the one door still unvisited. The way round is still a neighbourly way to arrive.",
		"target_line": "The last door, and still neighbourly -- gladly. Tell Bobbin the kettle is on whenever their road comes this way, and the threshold lamp stays warm.",
		"done": "It sits by the thread-dyeing terrace in the evening glow, thanked twice over, the ring of doors complete. Bobbin kept a warm light in the window for whoever walks home late.",
		"material": "feather", "count": 3, "coins": 486,
	},
	"pollen_onward_honey_nineteenth": {
		"giver": "ring-pollen", "target": "ring-honey",
		"after": "pollen_onward_crabapple_eighteenth",
		"name": "Pressed orchard blossom, petals kept whole for Honey, Nineteenth Ask",
		"ask": "Homeward around the ring, the way the lanterns are lit at dusk, to the one door still unvisited: carry a pressed orchard blossom, petals kept whole to Honey at the orchard courier route, no hurry on it at all, and come home by the lit road.",
		"remind": "Honey at the orchard courier route. Pass a pressed orchard blossom, petals kept whole homeward to the final door whenever you pass their pocket; thanks travel with it, warm as lamplight.",
		"target_line": "From Pollen? Then the ring knows every door well. Tell Pollen thanks, and that our window light answers theirs across the pocket.",
		"done": "Delivered at the orchard courier route as the lanterns came on, the last unvisited door now lit like all the rest. Pollen left the gate lamp warm for travellers.",
		"material": "mist", "count": 2, "coins": 487,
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

static func second_ask_key(quest_id: String) -> String:
	return "ring_ask2_" + quest_id

static func second_met_key(quest_id: String) -> String:
	return "ring_met2_" + quest_id

static func second_done_key(quest_id: String) -> String:
	return "ring_done2_" + quest_id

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

static func third_ask_key(quest_id: String) -> String:
	return "ring_ask3_" + quest_id

static func third_met_key(quest_id: String) -> String:
	return "ring_met3_" + quest_id

static func third_done_key(quest_id: String) -> String:
	return "ring_done3_" + quest_id

static func third_quest_of_giver(voice_id: String) -> String:
	for quest_id in THIRD_QUESTS:
		if THIRD_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's second errand is
## complete and their testimony has been heard.
static func third_state(flags: Dictionary, quest_id: String) -> String:
	if not THIRD_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if third_done_key(quest_id) in chests:
		return "complete"
	if third_ask_key(quest_id) in chests:
		return "ready" if third_met_key(quest_id) in chests else "seeking"
	if not THIRD_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if second_state(flags, str(THIRD_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func fourth_ask_key(quest_id: String) -> String:
	return "ring_ask4_" + quest_id

static func fourth_met_key(quest_id: String) -> String:
	return "ring_met4_" + quest_id

static func fourth_done_key(quest_id: String) -> String:
	return "ring_done4_" + quest_id

static func fourth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FOURTH_QUESTS:
		if FOURTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's third errand is
## complete and their testimony has been heard.
static func fourth_state(flags: Dictionary, quest_id: String) -> String:
	if not FOURTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if fourth_done_key(quest_id) in chests:
		return "complete"
	if fourth_ask_key(quest_id) in chests:
		return "ready" if fourth_met_key(quest_id) in chests else "seeking"
	if not FOURTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if third_state(flags, str(FOURTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func fifth_ask_key(quest_id: String) -> String:
	return "ring_ask5_" + quest_id

static func fifth_met_key(quest_id: String) -> String:
	return "ring_met5_" + quest_id

static func fifth_done_key(quest_id: String) -> String:
	return "ring_done5_" + quest_id

static func fifth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FIFTH_QUESTS:
		if FIFTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fourth errand is
## complete and their testimony has been heard.
static func fifth_state(flags: Dictionary, quest_id: String) -> String:
	if not FIFTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if fifth_done_key(quest_id) in chests:
		return "complete"
	if fifth_ask_key(quest_id) in chests:
		return "ready" if fifth_met_key(quest_id) in chests else "seeking"
	if not FIFTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if fourth_state(flags, str(FIFTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func sixth_ask_key(quest_id: String) -> String:
	return "ring_ask6_" + quest_id

static func sixth_met_key(quest_id: String) -> String:
	return "ring_met6_" + quest_id

static func sixth_done_key(quest_id: String) -> String:
	return "ring_done6_" + quest_id

static func sixth_quest_of_giver(voice_id: String) -> String:
	for quest_id in SIXTH_QUESTS:
		if SIXTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fifth errand is
## complete and their testimony has been heard.
static func sixth_state(flags: Dictionary, quest_id: String) -> String:
	if not SIXTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if sixth_done_key(quest_id) in chests:
		return "complete"
	if sixth_ask_key(quest_id) in chests:
		return "ready" if sixth_met_key(quest_id) in chests else "seeking"
	if not SIXTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if fifth_state(flags, str(SIXTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func seventh_ask_key(quest_id: String) -> String:
	return "ring_ask7_" + quest_id

static func seventh_met_key(quest_id: String) -> String:
	return "ring_met7_" + quest_id

static func seventh_done_key(quest_id: String) -> String:
	return "ring_done7_" + quest_id

static func seventh_quest_of_giver(voice_id: String) -> String:
	for quest_id in SEVENTH_QUESTS:
		if SEVENTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's sixth errand is
## complete and their testimony has been heard.
static func seventh_state(flags: Dictionary, quest_id: String) -> String:
	if not SEVENTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if seventh_done_key(quest_id) in chests:
		return "complete"
	if seventh_ask_key(quest_id) in chests:
		return "ready" if seventh_met_key(quest_id) in chests else "seeking"
	if not SEVENTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if sixth_state(flags, str(SEVENTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func eighth_ask_key(quest_id: String) -> String:
	return "ring_ask8_" + quest_id

static func eighth_met_key(quest_id: String) -> String:
	return "ring_met8_" + quest_id

static func eighth_done_key(quest_id: String) -> String:
	return "ring_done8_" + quest_id

static func eighth_quest_of_giver(voice_id: String) -> String:
	for quest_id in EIGHTH_QUESTS:
		if EIGHTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's seventh errand is
## complete and their testimony has been heard.
static func eighth_state(flags: Dictionary, quest_id: String) -> String:
	if not EIGHTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if eighth_done_key(quest_id) in chests:
		return "complete"
	if eighth_ask_key(quest_id) in chests:
		return "ready" if eighth_met_key(quest_id) in chests else "seeking"
	if not EIGHTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if seventh_state(flags, str(EIGHTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func ninth_ask_key(quest_id: String) -> String:
	return "ring_ask9_" + quest_id

static func ninth_met_key(quest_id: String) -> String:
	return "ring_met9_" + quest_id

static func ninth_done_key(quest_id: String) -> String:
	return "ring_done9_" + quest_id

static func ninth_quest_of_giver(voice_id: String) -> String:
	for quest_id in NINTH_QUESTS:
		if NINTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's eighth errand is
## complete and their testimony has been heard.
static func ninth_state(flags: Dictionary, quest_id: String) -> String:
	if not NINTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if ninth_done_key(quest_id) in chests:
		return "complete"
	if ninth_ask_key(quest_id) in chests:
		return "ready" if ninth_met_key(quest_id) in chests else "seeking"
	if not NINTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if eighth_state(flags, str(NINTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func tenth_ask_key(quest_id: String) -> String:
	return "ring_ask10_" + quest_id

static func tenth_met_key(quest_id: String) -> String:
	return "ring_met10_" + quest_id

static func tenth_done_key(quest_id: String) -> String:
	return "ring_done10_" + quest_id

static func tenth_quest_of_giver(voice_id: String) -> String:
	for quest_id in TENTH_QUESTS:
		if TENTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's ninth errand is
## complete and their testimony has been heard.
static func tenth_state(flags: Dictionary, quest_id: String) -> String:
	if not TENTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if tenth_done_key(quest_id) in chests:
		return "complete"
	if tenth_ask_key(quest_id) in chests:
		return "ready" if tenth_met_key(quest_id) in chests else "seeking"
	if not TENTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if ninth_state(flags, str(TENTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func eleventh_ask_key(quest_id: String) -> String:
	return "ring_ask11_" + quest_id

static func eleventh_met_key(quest_id: String) -> String:
	return "ring_met11_" + quest_id

static func eleventh_done_key(quest_id: String) -> String:
	return "ring_done11_" + quest_id

static func eleventh_quest_of_giver(voice_id: String) -> String:
	for quest_id in ELEVENTH_QUESTS:
		if ELEVENTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's tenth errand is
## complete and their testimony has been heard.
static func eleventh_state(flags: Dictionary, quest_id: String) -> String:
	if not ELEVENTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if eleventh_done_key(quest_id) in chests:
		return "complete"
	if eleventh_ask_key(quest_id) in chests:
		return "ready" if eleventh_met_key(quest_id) in chests else "seeking"
	if not ELEVENTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if tenth_state(flags, str(ELEVENTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func twelfth_ask_key(quest_id: String) -> String:
	return "ring_ask12_" + quest_id

static func twelfth_met_key(quest_id: String) -> String:
	return "ring_met12_" + quest_id

static func twelfth_done_key(quest_id: String) -> String:
	return "ring_done12_" + quest_id

static func twelfth_quest_of_giver(voice_id: String) -> String:
	for quest_id in TWELFTH_QUESTS:
		if TWELFTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's eleventh errand is
## complete and their testimony has been heard.
static func twelfth_state(flags: Dictionary, quest_id: String) -> String:
	if not TWELFTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if twelfth_done_key(quest_id) in chests:
		return "complete"
	if twelfth_ask_key(quest_id) in chests:
		return "ready" if twelfth_met_key(quest_id) in chests else "seeking"
	if not TWELFTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if eleventh_state(flags, str(TWELFTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"


static func thirteenth_ask_key(quest_id: String) -> String:
	return "ring_ask13_" + quest_id

static func thirteenth_met_key(quest_id: String) -> String:
	return "ring_met13_" + quest_id

static func thirteenth_done_key(quest_id: String) -> String:
	return "ring_done13_" + quest_id

static func thirteenth_quest_of_giver(voice_id: String) -> String:
	for quest_id in THIRTEENTH_QUESTS:
		if THIRTEENTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's twelfth errand is
## complete and their testimony has been heard.
static func thirteenth_state(flags: Dictionary, quest_id: String) -> String:
	if not THIRTEENTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if thirteenth_done_key(quest_id) in chests:
		return "complete"
	if thirteenth_ask_key(quest_id) in chests:
		return "ready" if thirteenth_met_key(quest_id) in chests else "seeking"
	if not THIRTEENTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if twelfth_state(flags, str(THIRTEENTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func fourteenth_ask_key(quest_id: String) -> String:
	return "ring_ask14_" + quest_id

static func fourteenth_met_key(quest_id: String) -> String:
	return "ring_met14_" + quest_id

static func fourteenth_done_key(quest_id: String) -> String:
	return "ring_done14_" + quest_id

static func fourteenth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FOURTEENTH_QUESTS:
		if FOURTEENTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's thirteenth errand is
## complete and their testimony has been heard.
static func fourteenth_state(flags: Dictionary, quest_id: String) -> String:
	if not FOURTEENTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if fourteenth_done_key(quest_id) in chests:
		return "complete"
	if fourteenth_ask_key(quest_id) in chests:
		return "ready" if fourteenth_met_key(quest_id) in chests else "seeking"
	if not FOURTEENTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if thirteenth_state(flags, str(FOURTEENTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func fifteenth_ask_key(quest_id: String) -> String:
	return "ring_ask15_" + quest_id

static func fifteenth_met_key(quest_id: String) -> String:
	return "ring_met15_" + quest_id

static func fifteenth_done_key(quest_id: String) -> String:
	return "ring_done15_" + quest_id

static func fifteenth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FIFTEENTH_QUESTS:
		if FIFTEENTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fourteenth errand is
## complete and their testimony has been heard.
static func fifteenth_state(flags: Dictionary, quest_id: String) -> String:
	if not FIFTEENTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if fifteenth_done_key(quest_id) in chests:
		return "complete"
	if fifteenth_ask_key(quest_id) in chests:
		return "ready" if fifteenth_met_key(quest_id) in chests else "seeking"
	if not FIFTEENTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if fourteenth_state(flags, str(FIFTEENTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func sixteenth_ask_key(quest_id: String) -> String:
	return "ring_ask16_" + quest_id

static func sixteenth_met_key(quest_id: String) -> String:
	return "ring_met16_" + quest_id

static func sixteenth_done_key(quest_id: String) -> String:
	return "ring_done16_" + quest_id

static func sixteenth_quest_of_giver(voice_id: String) -> String:
	for quest_id in SIXTEENTH_QUESTS:
		if SIXTEENTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fifteenth errand is
## complete and their testimony has been heard.
static func sixteenth_state(flags: Dictionary, quest_id: String) -> String:
	if not SIXTEENTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if sixteenth_done_key(quest_id) in chests:
		return "complete"
	if sixteenth_ask_key(quest_id) in chests:
		return "ready" if sixteenth_met_key(quest_id) in chests else "seeking"
	if not SIXTEENTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if fifteenth_state(flags, str(SIXTEENTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func seventeenth_ask_key(quest_id: String) -> String:
	return "ring_ask17_" + quest_id

static func seventeenth_met_key(quest_id: String) -> String:
	return "ring_met17_" + quest_id

static func seventeenth_done_key(quest_id: String) -> String:
	return "ring_done17_" + quest_id

static func seventeenth_quest_of_giver(voice_id: String) -> String:
	for quest_id in SEVENTEENTH_QUESTS:
		if SEVENTEENTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's sixteenth errand is
## complete and their testimony has been heard.
static func seventeenth_state(flags: Dictionary, quest_id: String) -> String:
	if not SEVENTEENTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if seventeenth_done_key(quest_id) in chests:
		return "complete"
	if seventeenth_ask_key(quest_id) in chests:
		return "ready" if seventeenth_met_key(quest_id) in chests else "seeking"
	if not SEVENTEENTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if sixteenth_state(flags, str(SEVENTEENTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func eighteenth_ask_key(quest_id: String) -> String:
	return "ring_ask18_" + quest_id

static func eighteenth_met_key(quest_id: String) -> String:
	return "ring_met18_" + quest_id

static func eighteenth_done_key(quest_id: String) -> String:
	return "ring_done18_" + quest_id

static func eighteenth_quest_of_giver(voice_id: String) -> String:
	for quest_id in EIGHTEENTH_QUESTS:
		if EIGHTEENTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's seventeenth errand is
## complete and their testimony has been heard.
static func eighteenth_state(flags: Dictionary, quest_id: String) -> String:
	if not EIGHTEENTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if eighteenth_done_key(quest_id) in chests:
		return "complete"
	if eighteenth_ask_key(quest_id) in chests:
		return "ready" if eighteenth_met_key(quest_id) in chests else "seeking"
	if not EIGHTEENTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if seventeenth_state(flags, str(EIGHTEENTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func nineteenth_ask_key(quest_id: String) -> String:
	return "ring_ask19_" + quest_id

static func nineteenth_met_key(quest_id: String) -> String:
	return "ring_met19_" + quest_id

static func nineteenth_done_key(quest_id: String) -> String:
	return "ring_done19_" + quest_id

static func nineteenth_quest_of_giver(voice_id: String) -> String:
	for quest_id in NINETEENTH_QUESTS:
		if NINETEENTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's eighteenth errand is
## complete and their testimony has been heard.
static func nineteenth_state(flags: Dictionary, quest_id: String) -> String:
	if not NINETEENTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if nineteenth_done_key(quest_id) in chests:
		return "complete"
	if nineteenth_ask_key(quest_id) in chests:
		return "ready" if nineteenth_met_key(quest_id) in chests else "seeking"
	if not NINETEENTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if eighteenth_state(flags, str(NINETEENTH_QUESTS[quest_id].after)) != "complete":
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
	for quest_id in SECOND_QUESTS:
		if SECOND_QUESTS[quest_id].target != voice_id:
			continue
		if second_state(flags, quest_id) == "seeking":
			flags.chests.append(second_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(SECOND_QUESTS[quest_id].target_line))
	for quest_id in THIRD_QUESTS:
		if THIRD_QUESTS[quest_id].target != voice_id:
			continue
		if third_state(flags, quest_id) == "seeking":
			flags.chests.append(third_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(THIRD_QUESTS[quest_id].target_line))
	for quest_id in FOURTH_QUESTS:
		if FOURTH_QUESTS[quest_id].target != voice_id:
			continue
		if fourth_state(flags, quest_id) == "seeking":
			flags.chests.append(fourth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FOURTH_QUESTS[quest_id].target_line))
	for quest_id in FIFTH_QUESTS:
		if FIFTH_QUESTS[quest_id].target != voice_id:
			continue
		if fifth_state(flags, quest_id) == "seeking":
			flags.chests.append(fifth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FIFTH_QUESTS[quest_id].target_line))
	for quest_id in SIXTH_QUESTS:
		if SIXTH_QUESTS[quest_id].target != voice_id:
			continue
		if sixth_state(flags, quest_id) == "seeking":
			flags.chests.append(sixth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(SIXTH_QUESTS[quest_id].target_line))
	for quest_id in SEVENTH_QUESTS:
		if SEVENTH_QUESTS[quest_id].target != voice_id:
			continue
		if seventh_state(flags, quest_id) == "seeking":
			flags.chests.append(seventh_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(SEVENTH_QUESTS[quest_id].target_line))
	for quest_id in EIGHTH_QUESTS:
		if EIGHTH_QUESTS[quest_id].target != voice_id:
			continue
		if eighth_state(flags, quest_id) == "seeking":
			flags.chests.append(eighth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(EIGHTH_QUESTS[quest_id].target_line))
	for quest_id in NINTH_QUESTS:
		if NINTH_QUESTS[quest_id].target != voice_id:
			continue
		if ninth_state(flags, quest_id) == "seeking":
			flags.chests.append(ninth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(NINTH_QUESTS[quest_id].target_line))
	for quest_id in TENTH_QUESTS:
		if TENTH_QUESTS[quest_id].target != voice_id:
			continue
		if tenth_state(flags, quest_id) == "seeking":
			flags.chests.append(tenth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(TENTH_QUESTS[quest_id].target_line))
	for quest_id in ELEVENTH_QUESTS:
		if ELEVENTH_QUESTS[quest_id].target != voice_id:
			continue
		if eleventh_state(flags, quest_id) == "seeking":
			flags.chests.append(eleventh_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(ELEVENTH_QUESTS[quest_id].target_line))
	for quest_id in TWELFTH_QUESTS:
		if TWELFTH_QUESTS[quest_id].target != voice_id:
			continue
		if twelfth_state(flags, quest_id) == "seeking":
			flags.chests.append(twelfth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(TWELFTH_QUESTS[quest_id].target_line))
	for quest_id in THIRTEENTH_QUESTS:
		if THIRTEENTH_QUESTS[quest_id].target != voice_id:
			continue
		if thirteenth_state(flags, quest_id) == "seeking":
			flags.chests.append(thirteenth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(THIRTEENTH_QUESTS[quest_id].target_line))
	for quest_id in FOURTEENTH_QUESTS:
		if FOURTEENTH_QUESTS[quest_id].target != voice_id:
			continue
		if fourteenth_state(flags, quest_id) == "seeking":
			flags.chests.append(fourteenth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FOURTEENTH_QUESTS[quest_id].target_line))
	for quest_id in FIFTEENTH_QUESTS:
		if FIFTEENTH_QUESTS[quest_id].target != voice_id:
			continue
		if fifteenth_state(flags, quest_id) == "seeking":
			flags.chests.append(fifteenth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FIFTEENTH_QUESTS[quest_id].target_line))
	for quest_id in SIXTEENTH_QUESTS:
		if SIXTEENTH_QUESTS[quest_id].target != voice_id:
			continue
		if sixteenth_state(flags, quest_id) == "seeking":
			flags.chests.append(sixteenth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(SIXTEENTH_QUESTS[quest_id].target_line))
	for quest_id in SEVENTEENTH_QUESTS:
		if SEVENTEENTH_QUESTS[quest_id].target != voice_id:
			continue
		if seventeenth_state(flags, quest_id) == "seeking":
			flags.chests.append(seventeenth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(SEVENTEENTH_QUESTS[quest_id].target_line))
	for quest_id in EIGHTEENTH_QUESTS:
		if EIGHTEENTH_QUESTS[quest_id].target != voice_id:
			continue
		if eighteenth_state(flags, quest_id) == "seeking":
			flags.chests.append(eighteenth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(EIGHTEENTH_QUESTS[quest_id].target_line))
	for quest_id in NINETEENTH_QUESTS:
		if NINETEENTH_QUESTS[quest_id].target != voice_id:
			continue
		if nineteenth_state(flags, quest_id) == "seeking":
			flags.chests.append(nineteenth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(NINETEENTH_QUESTS[quest_id].target_line))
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
	# Second ask opens on a later talk, not the talk that
	# completes the first errand (quest_id is "" only once the
	# first is already complete when the conversation starts).
	# Third ask likewise opens only on a talk after the second
	# was already complete when the conversation started, and
	# the fourth only after the third was already complete.
	if quest_id == "":
		var second_id := second_quest_of_giver(voice_id)
		var third_id := third_quest_of_giver(voice_id)
		var fourth_id := fourth_quest_of_giver(voice_id)
		var fifth_id := fifth_quest_of_giver(voice_id)
		var sixth_id := sixth_quest_of_giver(voice_id)
		var seventh_id := seventh_quest_of_giver(voice_id)
		var eighth_id := eighth_quest_of_giver(voice_id)
		var ninth_id := ninth_quest_of_giver(voice_id)
		var tenth_id := tenth_quest_of_giver(voice_id)
		var eleventh_id := eleventh_quest_of_giver(voice_id)
		var twelfth_id := twelfth_quest_of_giver(voice_id)
		var thirteenth_id := thirteenth_quest_of_giver(voice_id)
		var fourteenth_id := fourteenth_quest_of_giver(voice_id)
		var fifteenth_id := fifteenth_quest_of_giver(voice_id)
		var sixteenth_id := sixteenth_quest_of_giver(voice_id)
		var seventeenth_id := seventeenth_quest_of_giver(voice_id)
		var eighteenth_gate_id := eighteenth_quest_of_giver(voice_id)
		if eighteenth_gate_id != "" and eighteenth_state(flags, eighteenth_gate_id) == "complete":
			# Nineteenth ask opens only on a talk after the eighteenth
			# was already complete when the conversation started.
			var nineteenth_id := nineteenth_quest_of_giver(voice_id)
			if nineteenth_id != "":
				var nineteenth: Dictionary = NINETEENTH_QUESTS[nineteenth_id]
				match nineteenth_state(flags, nineteenth_id):
					"offer":
						flags.chests.append(nineteenth_ask_key(nineteenth_id))
						result.changed = true
						lines.append("%s — %s" % [str(nineteenth.name), str(nineteenth.ask)])
					"seeking":
						lines.append(str(nineteenth.remind))
					"ready":
						flags.chests.append(nineteenth_done_key(nineteenth_id))
						Items.add(flags, str(nineteenth.material), int(nineteenth.count))
						flags.coins = int(flags.get("coins", 0)) + int(nineteenth.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(nineteenth.done),
							int(nineteenth.count), str(Items.ITEMS[nineteenth.material].name),
							int(nineteenth.coins)])
					"complete":
						lines.append(str(nineteenth.done))
					_:
						pass
		elif seventeenth_id != "" and seventeenth_state(flags, seventeenth_id) == "complete":
			# Eighteenth ask opens only on a talk after the seventeenth
			# was already complete when the conversation started.
			var eighteenth_id := eighteenth_quest_of_giver(voice_id)
			if eighteenth_id != "":
				var eighteenth: Dictionary = EIGHTEENTH_QUESTS[eighteenth_id]
				match eighteenth_state(flags, eighteenth_id):
					"offer":
						flags.chests.append(eighteenth_ask_key(eighteenth_id))
						result.changed = true
						lines.append("%s — %s" % [str(eighteenth.name), str(eighteenth.ask)])
					"seeking":
						lines.append(str(eighteenth.remind))
					"ready":
						flags.chests.append(eighteenth_done_key(eighteenth_id))
						Items.add(flags, str(eighteenth.material), int(eighteenth.count))
						flags.coins = int(flags.get("coins", 0)) + int(eighteenth.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(eighteenth.done),
							int(eighteenth.count), str(Items.ITEMS[eighteenth.material].name),
							int(eighteenth.coins)])
					"complete":
						lines.append(str(eighteenth.done))
					_:
						pass
		elif sixteenth_id != "" and sixteenth_state(flags, sixteenth_id) == "complete":
			# Seventeenth ask opens only on a talk after the sixteenth
			# was already complete when the conversation started.
			if seventeenth_id != "":
				var seventeenth: Dictionary = SEVENTEENTH_QUESTS[seventeenth_id]
				match seventeenth_state(flags, seventeenth_id):
					"offer":
						flags.chests.append(seventeenth_ask_key(seventeenth_id))
						result.changed = true
						lines.append("%s — %s" % [str(seventeenth.name), str(seventeenth.ask)])
					"seeking":
						lines.append(str(seventeenth.remind))
					"ready":
						flags.chests.append(seventeenth_done_key(seventeenth_id))
						Items.add(flags, str(seventeenth.material), int(seventeenth.count))
						flags.coins = int(flags.get("coins", 0)) + int(seventeenth.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(seventeenth.done),
							int(seventeenth.count), str(Items.ITEMS[seventeenth.material].name),
							int(seventeenth.coins)])
					"complete":
						lines.append(str(seventeenth.done))
					_:
						pass
		elif fifteenth_id != "" and fifteenth_state(flags, fifteenth_id) == "complete":
			# Sixteenth ask opens only on a talk after the fifteenth was
			# already complete when the conversation started.
			if sixteenth_id != "":
				var sixteenth: Dictionary = SIXTEENTH_QUESTS[sixteenth_id]
				match sixteenth_state(flags, sixteenth_id):
					"offer":
						flags.chests.append(sixteenth_ask_key(sixteenth_id))
						result.changed = true
						lines.append("%s — %s" % [str(sixteenth.name), str(sixteenth.ask)])
					"seeking":
						lines.append(str(sixteenth.remind))
					"ready":
						flags.chests.append(sixteenth_done_key(sixteenth_id))
						Items.add(flags, str(sixteenth.material), int(sixteenth.count))
						flags.coins = int(flags.get("coins", 0)) + int(sixteenth.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(sixteenth.done),
							int(sixteenth.count), str(Items.ITEMS[sixteenth.material].name),
							int(sixteenth.coins)])
					"complete":
						lines.append(str(sixteenth.done))
					_:
						pass
		elif fourteenth_id != "" and fourteenth_state(flags, fourteenth_id) == "complete":
			# Fifteenth ask opens only on a talk after the fourteenth was
			# already complete when the conversation started.
			if fifteenth_id != "":
				var fifteenth: Dictionary = FIFTEENTH_QUESTS[fifteenth_id]
				match fifteenth_state(flags, fifteenth_id):
					"offer":
						flags.chests.append(fifteenth_ask_key(fifteenth_id))
						result.changed = true
						lines.append("%s — %s" % [str(fifteenth.name), str(fifteenth.ask)])
					"seeking":
						lines.append(str(fifteenth.remind))
					"ready":
						flags.chests.append(fifteenth_done_key(fifteenth_id))
						Items.add(flags, str(fifteenth.material), int(fifteenth.count))
						flags.coins = int(flags.get("coins", 0)) + int(fifteenth.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(fifteenth.done),
							int(fifteenth.count), str(Items.ITEMS[fifteenth.material].name),
							int(fifteenth.coins)])
					"complete":
						lines.append(str(fifteenth.done))
					_:
						pass
		elif thirteenth_id != "" and thirteenth_state(flags, thirteenth_id) == "complete":
			# Fourteenth ask opens only on a talk after the thirteenth was
			# already complete when the conversation started.
			if fourteenth_id != "":
				var fourteenth: Dictionary = FOURTEENTH_QUESTS[fourteenth_id]
				match fourteenth_state(flags, fourteenth_id):
					"offer":
						flags.chests.append(fourteenth_ask_key(fourteenth_id))
						result.changed = true
						lines.append("%s — %s" % [str(fourteenth.name), str(fourteenth.ask)])
					"seeking":
						lines.append(str(fourteenth.remind))
					"ready":
						flags.chests.append(fourteenth_done_key(fourteenth_id))
						Items.add(flags, str(fourteenth.material), int(fourteenth.count))
						flags.coins = int(flags.get("coins", 0)) + int(fourteenth.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(fourteenth.done),
							int(fourteenth.count), str(Items.ITEMS[fourteenth.material].name),
							int(fourteenth.coins)])
					"complete":
						lines.append(str(fourteenth.done))
					_:
						pass
		elif twelfth_id != "" and twelfth_state(flags, twelfth_id) == "complete":
			# Thirteenth ask opens only on a talk after the twelfth was
			# already complete when the conversation started.
			if thirteenth_id != "":
				var thirteenth: Dictionary = THIRTEENTH_QUESTS[thirteenth_id]
				match thirteenth_state(flags, thirteenth_id):
					"offer":
						flags.chests.append(thirteenth_ask_key(thirteenth_id))
						result.changed = true
						lines.append("%s — %s" % [str(thirteenth.name), str(thirteenth.ask)])
					"seeking":
						lines.append(str(thirteenth.remind))
					"ready":
						flags.chests.append(thirteenth_done_key(thirteenth_id))
						Items.add(flags, str(thirteenth.material), int(thirteenth.count))
						flags.coins = int(flags.get("coins", 0)) + int(thirteenth.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(thirteenth.done),
							int(thirteenth.count), str(Items.ITEMS[thirteenth.material].name),
							int(thirteenth.coins)])
					"complete":
						lines.append(str(thirteenth.done))
					_:
						pass
		elif eleventh_id != "" and eleventh_state(flags, eleventh_id) == "complete":
			# Twelfth ask opens only on a talk after the eleventh was
			# already complete when the conversation started.
			if twelfth_id != "":
				var twelfth: Dictionary = TWELFTH_QUESTS[twelfth_id]
				match twelfth_state(flags, twelfth_id):
					"offer":
						flags.chests.append(twelfth_ask_key(twelfth_id))
						result.changed = true
						lines.append("%s — %s" % [str(twelfth.name), str(twelfth.ask)])
					"seeking":
						lines.append(str(twelfth.remind))
					"ready":
						flags.chests.append(twelfth_done_key(twelfth_id))
						Items.add(flags, str(twelfth.material), int(twelfth.count))
						flags.coins = int(flags.get("coins", 0)) + int(twelfth.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(twelfth.done),
							int(twelfth.count), str(Items.ITEMS[twelfth.material].name),
							int(twelfth.coins)])
					"complete":
						lines.append(str(twelfth.done))
					_:
						pass
		elif tenth_id != "" and tenth_state(flags, tenth_id) == "complete":
			# Eleventh ask opens only on a talk after the tenth was
			# already complete when the conversation started.
			eleventh_id = eleventh_quest_of_giver(voice_id)
			if eleventh_id != "":
				var eleventh: Dictionary = ELEVENTH_QUESTS[eleventh_id]
				match eleventh_state(flags, eleventh_id):
					"offer":
						flags.chests.append(eleventh_ask_key(eleventh_id))
						result.changed = true
						lines.append("%s — %s" % [str(eleventh.name), str(eleventh.ask)])
					"seeking":
						lines.append(str(eleventh.remind))
					"ready":
						flags.chests.append(eleventh_done_key(eleventh_id))
						Items.add(flags, str(eleventh.material), int(eleventh.count))
						flags.coins = int(flags.get("coins", 0)) + int(eleventh.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(eleventh.done),
							int(eleventh.count), str(Items.ITEMS[eleventh.material].name),
							int(eleventh.coins)])
					"complete":
						lines.append(str(eleventh.done))
					_:
						pass
		elif ninth_id != "" and ninth_state(flags, ninth_id) == "complete":
			# Tenth ask opens only on a talk after the ninth was
			# already complete when the conversation started.
			if tenth_id != "":
				var tenth: Dictionary = TENTH_QUESTS[tenth_id]
				match tenth_state(flags, tenth_id):
					"offer":
						flags.chests.append(tenth_ask_key(tenth_id))
						result.changed = true
						lines.append("%s — %s" % [str(tenth.name), str(tenth.ask)])
					"seeking":
						lines.append(str(tenth.remind))
					"ready":
						flags.chests.append(tenth_done_key(tenth_id))
						Items.add(flags, str(tenth.material), int(tenth.count))
						flags.coins = int(flags.get("coins", 0)) + int(tenth.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(tenth.done),
							int(tenth.count), str(Items.ITEMS[tenth.material].name),
							int(tenth.coins)])
					"complete":
						lines.append(str(tenth.done))
					_:
						pass
		elif eighth_id != "" and eighth_state(flags, eighth_id) == "complete":
			# Ninth ask opens only on a talk after the eighth was
			# already complete when the conversation started.
			if ninth_id != "":
				var ninth: Dictionary = NINTH_QUESTS[ninth_id]
				match ninth_state(flags, ninth_id):
					"offer":
						flags.chests.append(ninth_ask_key(ninth_id))
						result.changed = true
						lines.append("%s — %s" % [str(ninth.name), str(ninth.ask)])
					"seeking":
						lines.append(str(ninth.remind))
					"ready":
						flags.chests.append(ninth_done_key(ninth_id))
						Items.add(flags, str(ninth.material), int(ninth.count))
						flags.coins = int(flags.get("coins", 0)) + int(ninth.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(ninth.done),
							int(ninth.count), str(Items.ITEMS[ninth.material].name),
							int(ninth.coins)])
					"complete":
						lines.append(str(ninth.done))
					_:
						pass
		elif seventh_id != "" and seventh_state(flags, seventh_id) == "complete":
			# Eighth ask opens only on a talk after the seventh was
			# already complete when the conversation started.
			if eighth_id != "":
				var eighth: Dictionary = EIGHTH_QUESTS[eighth_id]
				match eighth_state(flags, eighth_id):
					"offer":
						flags.chests.append(eighth_ask_key(eighth_id))
						result.changed = true
						lines.append("%s — %s" % [str(eighth.name), str(eighth.ask)])
					"seeking":
						lines.append(str(eighth.remind))
					"ready":
						flags.chests.append(eighth_done_key(eighth_id))
						Items.add(flags, str(eighth.material), int(eighth.count))
						flags.coins = int(flags.get("coins", 0)) + int(eighth.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(eighth.done),
							int(eighth.count), str(Items.ITEMS[eighth.material].name),
							int(eighth.coins)])
					"complete":
						lines.append(str(eighth.done))
					_:
						pass
		elif sixth_id != "" and sixth_state(flags, sixth_id) == "complete":
			# Seventh ask opens only on a talk after the sixth was
			# already complete when the conversation started.
			if seventh_id != "":
				var seventh: Dictionary = SEVENTH_QUESTS[seventh_id]
				match seventh_state(flags, seventh_id):
					"offer":
						flags.chests.append(seventh_ask_key(seventh_id))
						result.changed = true
						lines.append("%s — %s" % [str(seventh.name), str(seventh.ask)])
					"seeking":
						lines.append(str(seventh.remind))
					"ready":
						flags.chests.append(seventh_done_key(seventh_id))
						Items.add(flags, str(seventh.material), int(seventh.count))
						flags.coins = int(flags.get("coins", 0)) + int(seventh.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(seventh.done),
							int(seventh.count), str(Items.ITEMS[seventh.material].name),
							int(seventh.coins)])
					"complete":
						lines.append(str(seventh.done))
					_:
						pass
		elif fifth_id != "" and fifth_state(flags, fifth_id) == "complete":
			# Sixth ask opens only on a talk after the fifth was
			# already complete when the conversation started.
			if sixth_id != "":
				var sixth: Dictionary = SIXTH_QUESTS[sixth_id]
				match sixth_state(flags, sixth_id):
					"offer":
						flags.chests.append(sixth_ask_key(sixth_id))
						result.changed = true
						lines.append("%s — %s" % [str(sixth.name), str(sixth.ask)])
					"seeking":
						lines.append(str(sixth.remind))
					"ready":
						flags.chests.append(sixth_done_key(sixth_id))
						Items.add(flags, str(sixth.material), int(sixth.count))
						flags.coins = int(flags.get("coins", 0)) + int(sixth.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(sixth.done),
							int(sixth.count), str(Items.ITEMS[sixth.material].name),
							int(sixth.coins)])
					"complete":
						lines.append(str(sixth.done))
					_:
						pass
		elif fourth_id != "" and fourth_state(flags, fourth_id) == "complete":
			# Fifth ask opens only on a talk after the fourth was
			# already complete when the conversation started.
			if fifth_id != "":
				var fifth: Dictionary = FIFTH_QUESTS[fifth_id]
				match fifth_state(flags, fifth_id):
					"offer":
						flags.chests.append(fifth_ask_key(fifth_id))
						result.changed = true
						lines.append("%s — %s" % [str(fifth.name), str(fifth.ask)])
					"seeking":
						lines.append(str(fifth.remind))
					"ready":
						flags.chests.append(fifth_done_key(fifth_id))
						Items.add(flags, str(fifth.material), int(fifth.count))
						flags.coins = int(flags.get("coins", 0)) + int(fifth.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(fifth.done),
							int(fifth.count), str(Items.ITEMS[fifth.material].name),
							int(fifth.coins)])
					"complete":
						lines.append(str(fifth.done))
					_:
						pass
		elif third_id != "" and third_state(flags, third_id) == "complete":
			if fourth_id != "":
				var fourth: Dictionary = FOURTH_QUESTS[fourth_id]
				match fourth_state(flags, fourth_id):
					"offer":
						flags.chests.append(fourth_ask_key(fourth_id))
						result.changed = true
						lines.append("%s — %s" % [str(fourth.name), str(fourth.ask)])
					"seeking":
						lines.append(str(fourth.remind))
					"ready":
						flags.chests.append(fourth_done_key(fourth_id))
						Items.add(flags, str(fourth.material), int(fourth.count))
						flags.coins = int(flags.get("coins", 0)) + int(fourth.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(fourth.done),
							int(fourth.count), str(Items.ITEMS[fourth.material].name),
							int(fourth.coins)])
					_:
						pass
		elif second_id != "" and second_state(flags, second_id) == "complete":
			if third_id != "":
				var third: Dictionary = THIRD_QUESTS[third_id]
				match third_state(flags, third_id):
					"offer":
						flags.chests.append(third_ask_key(third_id))
						result.changed = true
						lines.append("%s — %s" % [str(third.name), str(third.ask)])
					"seeking":
						lines.append(str(third.remind))
					"ready":
						flags.chests.append(third_done_key(third_id))
						Items.add(flags, str(third.material), int(third.count))
						flags.coins = int(flags.get("coins", 0)) + int(third.coins)
						result.changed = true
						lines.append("%s (+%d %s, +%d Chimes)" % [str(third.done),
							int(third.count), str(Items.ITEMS[third.material].name),
							int(third.coins)])
					_:
						pass
		elif second_id != "":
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
				_:
					pass
	result.line = " ".join(lines)
	return result
