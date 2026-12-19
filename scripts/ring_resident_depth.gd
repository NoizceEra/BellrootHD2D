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
	# was already complete when the conversation started.
	if quest_id == "":
		var second_id := second_quest_of_giver(voice_id)
		if second_id != "" and second_state(flags, second_id) == "complete":
			var third_id := third_quest_of_giver(voice_id)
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
