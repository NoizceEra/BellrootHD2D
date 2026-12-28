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
##
## Third asks (wave 13): one more errand per neighbour,
## chain-gated on completing their own second errand (testimony
## already heard), each to a recipient different from both their
## first and second errands. State lives only in flags.chests
## string keys (ch5os_ask3_/ch5os_met3_/ch5os_done3_).
##
## Fourth asks (wave 20) and fifth asks (wave 22) follow the
## same chain: each gated on the giver's own previous errand,
## state in ch5os_ask4_/ask5_ key families. The fifth round
## keeps every errand crossing between frontier and Windgrass;
## after four rounds the five Windgrass givers have visited all
## four frontier doors, so Otto, Ivo, Mabel and Sorrel return
## full-circle to their first-round neighbours (the wave-20
## Nessa precedent), and Poppy and Marlowe, who each have only
## Otto's door left unvisited, share it. Nessa's fifth, to
## Hollis, is her last unvisited door.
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

## Third asks: giver/target are VOICES ids, one per resident,
## each crossing between the frontier and Windgrass to a recipient
## different from that resident's first and second errands
## ("after" names the second errand that must be complete).
## Marlowe receives twice because five Windgrass givers cross to
## four frontier neighbours; Ivo, visited in both earlier rings,
## rests this one.
const THIRD_QUESTS := {
	"poppy_soup_for_tower": {
		"giver": "plains-poppy", "target": "windgrass-nessa",
		"after": "poppy_herbs_for_board",
		"name": "A Warm Flask for the Tower Keeper",
		"ask": "Ivo's board smells of supper now, so carry a flask east: tell Nessa at the signal tower that camp soup is hers for the cold hour below the light, when the ropes are done and the hands want warming.",
		"remind": "Nessa keeps the signal tower ropes in Windgrass. A warm flask for the cold hour, whenever your road crosses east.",
		"target_line": "Poppy's soup for the tower? Gladly. Cold hands mind knots poorly, and hers fixes that. Tell her the tower lantern burns warm thanks.",
		"done": "The flask stands by the rope bench in the tower lamplight, already half shared with whoever climbed down last, which Poppy says is soup working as intended.",
		"material": "stew", "count": 1, "coins": 148,
	},
	"hollis_slate_for_kettle": {
		"giver": "plains-hollis", "target": "windgrass-mabel",
		"after": "hollis_feather_for_streamers",
		"name": "A Weather Slate Copy for the Kettle Bench",
		"ask": "Sorrel's ribbons carry the feather, so one more kindness east: ask Mabel at the Eastern Waystation kettle whether a copy of the weather slate may hang by her bench, so travellers plan the road over something warm.",
		"remind": "Mabel keeps the waystation kettle in Windgrass. A slate copy for the bench, whenever you cross east.",
		"target_line": "Hollis sends the weather for my bench? Gladly. A road planned warm is a road walked kindly. Tell him the kettle lamp glows thanks.",
		"done": "The slate copy hangs by the bench in the kettle's warm glow, grass and sky agreeing, and Mabel chalks the soup of the day beneath it.",
		"material": "feather", "count": 3, "coins": 150,
	},
	"marlowe_miles_for_streamers": {
		"giver": "plains-marlowe", "target": "windgrass-sorrel",
		"after": "marlowe_chalk_for_tower",
		"name": "Chalked Miles for the Streamer Poles",
		"ask": "Nessa's ropes wear their chalk marks, so carry the next kindness east: tell Sorrel at the horizon streamer poles that I have chalked how far the wind has carried her ribbons this season, for whoever wonders at the horizon.",
		"remind": "Sorrel tends the streamer poles at the Windgrass horizon. Chalked miles for the ribbons, whenever you cross east.",
		"target_line": "Marlowe counted my ribbons' miles? Then the horizon keeps honest books and the wind gets its credit. Tell him the streamer lanterns glow thanks at dusk.",
		"done": "The chalked miles ring the lowest pole in the evening light, and Sorrel adds a ribbon for every hundred, bright against the grass.",
		"material": "mist", "count": 3, "coins": 152,
	},
	"willa_standard_for_saddler": {
		"giver": "plains-willa", "target": "windgrass-otto",
		"after": "willa_patch_for_kettle",
		"name": "A Small Standard for the Saddle Bench",
		"ask": "Mabel's mitt wears its patch, so pass the cloth on: ask Otto at the Windgrass courier station whether a small ally standard may hang over his saddle bench, so tired couriers see a welcome before they see the work.",
		"remind": "Otto saddles the couriers in Windgrass. A small standard over the bench, whenever you cross east.",
		"target_line": "Willa's standard for my bench? Gladly. A welcome seen early rests a courier sooner. Tell her the station lantern glows warm thanks.",
		"done": "The small standard hangs over the saddle bench in lamplight, ally colours soft in the glow, and Otto oils the buckles beneath it twice.",
		"material": "wickthread", "count": 2, "coins": 154,
	},
	"otto_strap_for_bridgehead": {
		"giver": "windgrass-otto", "target": "plains-willa",
		"after": "otto_loop_for_milestone",
		"name": "A Saddle Strap for the Bridgehead Gate",
		"ask": "Marlowe's lantern hangs true, so carry this west: tell Willa at the Open Sky bridgehead that a saddle strap is hers for the gate latch, worn soft and strong, so the gate opens kind for every traveller.",
		"remind": "Willa keeps the bridgehead standards on the Great Plains. A soft strap for the gate latch, whenever you cross west.",
		"target_line": "Otto's strap for my gate? Then it opens kind and closes quiet, which is all a bridge ever asks. Tell him the bridgehead lantern glows thanks.",
		"done": "The strap hangs oiled by the gate in the warm lantern light, and Willa works the latch twice each dusk to hear how quietly it thanks her.",
		"material": "lantern_amber", "count": 2, "coins": 156,
	},
	"nessa_knot_for_milestone": {
		"giver": "windgrass-nessa", "target": "plains-marlowe",
		"after": "nessa_line_for_standards",
		"name": "A Tower Knot for the Milestone Lantern",
		"ask": "Willa's standards rise on my line, so one more knot west: tell Marlowe at the lantern-road milestone that the tower knot will hold his lantern through any grass storm yet still untie kind for trimming.",
		"remind": "Marlowe mends the milestone on the Great Plains. A tower knot for its lantern, whenever you cross west.",
		"target_line": "Nessa's knot for my lantern? Gladly. Held through storms, let go kindly — the milestone approves. Tell her the lantern glows warm thanks.",
		"done": "The tower knot ties the lantern in the warm glow over the chalked miles, holding through the evening wind and untying kind at dawn.",
		"material": "wickthread", "count": 3, "coins": 158,
	},
	"ivo_note_for_camp": {
		"giver": "windgrass-ivo", "target": "plains-poppy",
		"after": "ivo_note_for_slate",
		"name": "A Traveller's Thanks for the Fox Camp",
		"ask": "Hollis keeps the traveller's note by his slate, so carry the next one west: tell Poppy at the fox camp that a traveller left thanks on my board for a warm bowl months ago, and it belongs by her fire.",
		"remind": "Poppy cooks at the fox camp on the Great Plains. A traveller's thanks for the fire, whenever you cross west.",
		"target_line": "Ivo sends a traveller's thanks? Then the fire remembers everyone it ever warmed. Tell him the camp lantern glows for the note board.",
		"done": "The note pins by the fire in the lantern glow, read aloud once at supper, and Poppy saves the last bowl for whoever arrives latest, as always.",
		"material": "stew", "count": 1, "coins": 160,
	},
	"mabel_tea_for_lookout": {
		"giver": "windgrass-mabel", "target": "plains-hollis",
		"after": "mabel_tea_for_camp",
		"name": "Kettle Tea for the Lookout Ladder",
		"ask": "Poppy's camp steeps my tea leaves, so carry a flask west: tell Hollis at the owl lookout that kettle tea is his for the ladder's cold rungs, for whoever climbs to read the slate and needs warming first.",
		"remind": "Hollis tends the owl lookout on the Great Plains. Kettle tea for the cold rungs, whenever you cross west.",
		"target_line": "Mabel's tea for my ladder? Then climbers warm their hands before they read the sky. Tell her the lookout lantern burns warm thanks.",
		"done": "The flask hangs by the ladder in the lookout's warm lamp glow, and Hollis has chalked a small cup beside the weather, which everyone understands.",
		"material": "feather", "count": 3, "coins": 162,
	},
	"sorrel_ribbon_for_milestone": {
		"giver": "windgrass-sorrel", "target": "plains-marlowe",
		"after": "sorrel_knot_for_standards",
		"name": "A Horizon Ribbon for the Milestone",
		"ask": "Willa's standards hold my knot, so carry its ribbon west: tell Marlowe at the lantern-road milestone that a horizon ribbon is his to tie by the stone, so tired readers see the wind coming kindly.",
		"remind": "Marlowe mends the milestone on the Great Plains. A horizon ribbon by the stone, whenever you cross west.",
		"target_line": "Sorrel's ribbon for my milestone? Gladly. The stone will show the wind before the grass does. Tell her the milestone lantern glows thanks.",
		"done": "The ribbon flies by the stone in the warm lantern light, bright against the dusk, and Marlowe reads tomorrow's road in it before supper.",
		"material": "lantern_amber", "count": 2, "coins": 164,
	},
}

## Fourth asks (wave 20): one more errand per neighbour,
## chain-gated on completing their own third errand (testimony
## already heard), each crossing between frontier and Windgrass
## to a recipient no earlier round used -- except Nessa, whose
## five Windgrass neighbours share four frontier doors, so her
## fourth ask returns to Poppy's camp, kindness come full
## circle. State lives only in flags.chests string keys
## (ch5os_ask4_/ch5os_met4_/ch5os_done4_).
const FOURTH_QUESTS := {
	"poppy_supper_for_streamers": {
		"giver": "plains-poppy", "target": "windgrass-sorrel",
		"after": "poppy_soup_for_tower",
		"name": "Supper for the Streamer Tender",
		"ask": "Nessa's flask is warm, so one supper more east: tell Sorrel a camp supper waits whenever the ribbons are untangled, soup first and questions after.",
		"remind": "Sorrel tends the horizon streamers in Windgrass. Word of a camp supper waiting, whenever you cross east.",
		"target_line": "Poppy's supper after untangling? Gladly — the streamers tell the wind's mood, and soup tells mine. Tell her the streamer lantern glows thanks.",
		"done": "Sorrel ate supper under the ribbons as they settled for the night, wind calm and kettle warm, and tied the last ribbon by lantern light.",
		"material": "stew", "count": 1, "coins": 172,
	},
	"hollis_slate_for_note_board": {
		"giver": "plains-hollis", "target": "windgrass-ivo",
		"after": "hollis_slate_for_kettle",
		"name": "A Weather Slate for the Note Board",
		"ask": "Mabel's bench has the slate copy, so one slate more: ask Ivo whether a weather slate may pin beside the travellers' notes, one corner still kept empty for whoever has not arrived.",
		"remind": "Ivo keeps the waystation note board in Windgrass. A weather slate beside the notes, if it would serve.",
		"target_line": "Hollis sends weather for my board? Gladly — notes, weather, and one empty corner, all honest. Tell him the board lamp glows thanks.",
		"done": "The slate pins beside the notes in warm board-lamplight, empty corner kept. Hollis chalked tomorrow fair, and the owls kept their own counsel above.",
		"material": "feather", "count": 3, "coins": 174,
	},
	"marlowe_miles_for_kettle_bench": {
		"giver": "plains-marlowe", "target": "windgrass-mabel",
		"after": "marlowe_miles_for_streamers",
		"name": "Kind Miles for the Kettle Bench",
		"ask": "Sorrel's streamers have their miles, so carry the count east: tell Mabel the milestone now reckons the waystation bench among the kind miles, kettle on and bench dry.",
		"remind": "Mabel keeps the Eastern Waystation kettle. Word that the milestone counts her bench among the kind miles.",
		"target_line": "Marlowe counts my bench a kind mile? Then the kettle stays on for every mile after. Tell him the waystation lamp glows thanks.",
		"done": "Mabel chalked the kind miles under the soup of the day, bench dry and trough full, and left the kettle warm for the next arrival home.",
		"material": "lantern_amber", "count": 2, "coins": 170,
	},
	"willa_standard_for_tower": {
		"giver": "plains-willa", "target": "windgrass-nessa",
		"after": "willa_standard_for_saddler",
		"name": "A Small Standard for the Signal Tower",
		"ask": "Otto's station has its standard, so one banner more: ask Nessa whether a small mended standard may fly below the tower light, rope and pulley and patience holding it kind.",
		"remind": "Nessa keeps the signal tower ropes in Windgrass. A small standard below the tower light, if it would fly kindly.",
		"target_line": "Willa's standard under my light? Gladly — the tower light goes up steady, and now something friendly flies beneath it. Tell her the rope bench glows thanks.",
		"done": "The little standard flies below the tower light, steady in the evening wind. Willa swept the bridgehead stones and left its lantern lit, a quiet bridge doing its job.",
		"material": "wickthread", "count": 3, "coins": 171,
	},
	"otto_strap_for_lookout": {
		"giver": "windgrass-otto", "target": "plains-hollis",
		"after": "otto_strap_for_bridgehead",
		"name": "A Ladder Strap for the Lookout",
		"ask": "Willa's bridgehead has its strap, so one leather kindness west: ask Hollis whether a checked-twice strap would mend the lookout ladder, every buckle oiled once.",
		"remind": "Hollis tends the owl lookout on the Great Plains. A strap for the lookout ladder, if it would serve.",
		"target_line": "Otto's strap for my ladder? Gladly — ladder sound, slate honest, and the owls' seeing still theirs to tell. Tell him the lookout lamp glows thanks.",
		"done": "The strap holds the ladder rung firm in the lookout's lamplight. Otto checked every strap twice at the station and left its lamp warm for late couriers.",
		"material": "feather", "count": 2, "coins": 173,
	},
	"nessa_rope_for_camp_kettle": {
		"giver": "windgrass-nessa", "target": "plains-poppy",
		"after": "nessa_knot_for_milestone",
		"name": "A Kettle Rope for the Fox Camp",
		"ask": "Marlowe's milestone has its knot, so one rope west: ask Poppy whether a tower rope would serve to hang the camp kettle kindly, knots minded by warm hands.",
		"remind": "Poppy cooks at the fox camp on the Great Plains. A rope for hanging the camp kettle, if it would serve.",
		"target_line": "Nessa's rope for my kettle? Gladly — soup first, and now it hangs steady over the fire. Tell her the camp lantern glows thanks.",
		"done": "The kettle hangs steady on Nessa's rope, soup warm for whoever arrives hungry. Nessa minded the tower knots by lantern light and left the light steady.",
		"material": "stew", "count": 1, "coins": 169,
	},
	"ivo_note_for_milestone": {
		"giver": "windgrass-ivo", "target": "plains-marlowe",
		"after": "ivo_note_for_camp",
		"name": "A Traveller's Note for the Milestone",
		"ask": "Poppy's camp has its note, so one note west: tell Marlowe a traveller left thanks for the milestone, pinned where tired readers find it, kind miles and all.",
		"remind": "Marlowe mends the lantern-road milestone. A traveller's thank-you note for the stone.",
		"target_line": "Ivo brings thanks for my stone? Then it pins by the ribbon, where tired readers see the wind and the kindness together. Tell him the milestone lantern glows thanks.",
		"done": "The note pins by the milestone ribbon in warm lantern light. Ivo kept one corner of his board empty still, for whoever has not arrived yet, lamp lit.",
		"material": "feather", "count": 3, "coins": 175,
	},
	"mabel_tea_for_bridgehead": {
		"giver": "windgrass-mabel", "target": "plains-willa",
		"after": "mabel_tea_for_lookout",
		"name": "Kettle Tea for the Bridgehead Keeper",
		"ask": "Hollis's lookout has its tea, so one flask west: tell Willa waystation tea is hers for the quiet bridge hours, bench dry and standards mended.",
		"remind": "Willa keeps the Open Sky bridgehead. A flask of waystation tea for the quiet hours.",
		"target_line": "Mabel's tea for the bridgehead? Gladly — a quiet bridge, a warm flask, and the stones swept. Tell her the bridgehead lantern glows thanks.",
		"done": "Willa drank the tea as the bridge lamps came on one by one. Mabel put the kettle back on at the waystation, warm for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 168,
	},
	"sorrel_ribbon_for_camp": {
		"giver": "windgrass-sorrel", "target": "plains-poppy",
		"after": "sorrel_ribbon_for_milestone",
		"name": "A Wind Ribbon for the Fox Camp",
		"ask": "Marlowe's stone has its ribbon, so one ribbon west: tell Poppy a horizon ribbon is hers to tie by the camp kettle, so the cook sees the wind coming kindly.",
		"remind": "Poppy cooks at the fox camp. A wind ribbon by the camp kettle.",
		"target_line": "Sorrel's ribbon by my kettle? Gladly — soup first, and now the wind announces itself before supper. Tell her the camp lantern glows thanks.",
		"done": "The ribbon stirs above the camp kettle in the warm dusk, telling the wind's mood before the grass does. Sorrel untangled the last streamer by lantern light.",
		"material": "wickthread", "count": 3, "coins": 176,
	},
}

## Fifth asks (wave 22): one more errand per neighbour,
## chain-gated on completing their own fourth errand (testimony
## already heard), each still crossing between the frontier and
## Windgrass. After four rounds the five Windgrass givers have
## visited all four frontier doors, so Otto, Ivo, Mabel and
## Sorrel return full-circle to their first-round neighbours
## (the wave-20 Nessa precedent); Nessa reaches Hollis, her
## last unvisited door. Poppy and Marlowe each have only Otto's
## door left unvisited, so they share it. State lives only in
## flags.chests string keys (ch5os_ask5_/ch5os_met5_/ch5os_done5_).
const FIFTH_QUESTS := {
	"poppy_flask_for_saddler": {
		"giver": "plains-poppy", "target": "windgrass-otto",
		"after": "poppy_supper_for_streamers",
		"name": "A Soup Flask for the Saddle Bench",
		"ask": "Sorrel ate under the ribbons, so one flask more east: tell Otto at the courier station that camp soup is his for the bench's cold hour, when every strap is checked twice and the hands want warming.",
		"remind": "Otto saddles the couriers in Windgrass. A soup flask for the saddle bench, whenever your road crosses east.",
		"target_line": "Poppy's soup for my bench? Gladly. A courier's whole day hangs on small leather kindnesses, and a warm saddler checks them kinder. Tell her the station lantern glows thanks.",
		"done": "The flask stands by the saddle bench in the station lamplight, half shared with the last courier in, which Poppy says is soup working as intended. The camp lantern burned warm for the road home.",
		"material": "stew", "count": 1, "coins": 182,
	},
	"hollis_reading_for_tower": {
		"giver": "plains-hollis", "target": "windgrass-nessa",
		"after": "hollis_slate_for_note_board",
		"name": "A Slate Reading for the Tower Ropes",
		"ask": "Ivo's board has its weather slate, so one reading more east: tell Nessa at the signal tower that tonight's slate says calm, so the light can go up unhurried, rope and pulley and patience.",
		"remind": "Nessa keeps the signal tower ropes in Windgrass. Tonight's calm reading for the tower, whenever you cross east.",
		"target_line": "Hollis sends a calm slate? Gladly. The tower light goes up steady because somebody minds the knots, and calm news minds them gentler. Tell him the tower lantern burns thanks.",
		"done": "The tower light rose unhurried into the calm dusk, steady over the grass. Hollis chalked the slate by the lookout's warm lamp, and the owls kept their own counsel above.",
		"material": "feather", "count": 3, "coins": 184,
	},
	"marlowe_rubbing_for_station": {
		"giver": "plains-marlowe", "target": "windgrass-otto",
		"after": "marlowe_miles_for_kettle_bench",
		"name": "A Milestone Rubbing for the Station Wall",
		"ask": "Mabel's bench counts among the kind miles, so carry the stone's likeness east: ask Otto at the courier station whether a chalk rubbing of the milestone may hang by his bench, so couriers see how far kindness has already carried them.",
		"remind": "Otto saddles the couriers in Windgrass. A milestone rubbing for the station wall, whenever you cross east.",
		"target_line": "Marlowe's rubbing for my wall? Gladly. Tired couriers can count the kind miles while I oil the buckles. Tell him the station lantern glows warm thanks.",
		"done": "The rubbing hangs by the saddle bench in lamplight, chalk miles soft in the glow. Marlowe chalked a small cup beside the stone's miles again, and the milestone lantern burned kind for readers.",
		"material": "mist", "count": 3, "coins": 180,
	},
	"willa_awning_for_board": {
		"giver": "plains-willa", "target": "windgrass-ivo",
		"after": "willa_standard_for_tower",
		"name": "Standard Cloth for the Note-Board Awning",
		"ask": "Nessa's tower flies its little standard, so one cloth more east: ask Ivo at the waystation note board whether mended standard cloth would serve as an awning, so travellers' notes stay dry and one corner stays empty for whoever has not arrived.",
		"remind": "Ivo keeps the waystation note board in Windgrass. Standard cloth for a dry awning, whenever you cross east.",
		"target_line": "Willa's cloth over my board? Gladly. Notes, weather, and one empty corner, all kept dry. Tell her the board lamp glows thanks under its new awning.",
		"done": "The awning sheds the evening dew off the notes, ally colours soft in the board's warm lamplight. Willa swept the bridgehead stones and left its lantern lit, a quiet bridge doing its job.",
		"material": "wickthread", "count": 3, "coins": 181,
	},
	"otto_strap_for_camp_gate": {
		"giver": "windgrass-otto", "target": "plains-poppy",
		"after": "otto_strap_for_lookout",
		"name": "A Gate Strap, Full Circle to the Camp",
		"ask": "Hollis's ladder holds firm, so one strap west, back where my kindnesses started: ask Poppy at the fox camp whether a checked-twice strap would serve her camp gate, so it opens kind for every hungry arrival.",
		"remind": "Poppy cooks at the fox camp on the Great Plains. A strap for the camp gate, whenever you cross west.",
		"target_line": "Otto's strap for my gate? Gladly. Soup first, and now the gate swings kind for whoever smells it. Tell him the camp lantern glows thanks.",
		"done": "The gate strap hangs oiled in the campfire glow, opening kind all evening. Otto checked every strap twice at the station and left its lamp warm for late couriers home.",
		"material": "wickthread", "count": 2, "coins": 183,
	},
	"nessa_rope_for_lookout": {
		"giver": "windgrass-nessa", "target": "plains-hollis",
		"after": "nessa_rope_for_camp_kettle",
		"name": "A Tower Rope for the Lookout Ladder",
		"ask": "Poppy's kettle hangs steady, so one rope west to the last door I have not visited: ask Hollis at the owl lookout whether a sound tower rope would serve as a ladder hand-line, knots minded by warm hands.",
		"remind": "Hollis tends the owl lookout on the Great Plains. A hand-line rope for the ladder, whenever you cross west.",
		"target_line": "Nessa's rope for my ladder? Gladly. Ladder sound, slate honest, and climbers held kindly. Tell her the lookout lamp glows thanks.",
		"done": "The hand-line runs true up the ladder in the lookout's lamplight, each knot checked twice. Nessa minded the tower knots by lantern light and left the light steady for the road home.",
		"material": "feather", "count": 3, "coins": 179,
	},
	"ivo_thanks_for_bridgehead": {
		"giver": "windgrass-ivo", "target": "plains-willa",
		"after": "ivo_note_for_milestone",
		"name": "A Traveller's Thanks, Full Circle to the Bridge",
		"ask": "Marlowe's stone has its note, so one thanks west, back where my notes started: tell Willa at the bridgehead that a traveller left gratitude on my board for a quiet crossing, and it belongs by her standards.",
		"remind": "Willa keeps the Open Sky bridgehead on the Great Plains. A traveller's thanks for the standards, whenever you cross west.",
		"target_line": "Ivo brings thanks for my bridge? Then it pins by the blank note, where words waited and words arrived. Tell him the bridgehead lantern glows thanks.",
		"done": "The thanks pins by the standards in warm lantern light, beside the still-blank note. Ivo kept one corner of his board empty still, lamp lit for whoever has not arrived yet.",
		"material": "feather", "count": 3, "coins": 185,
	},
	"mabel_cushion_for_milestone": {
		"giver": "windgrass-mabel", "target": "plains-marlowe",
		"after": "mabel_tea_for_bridgehead",
		"name": "A Bench Cushion, Full Circle to the Milestone",
		"ask": "Willa's bridge hours have their tea, so one kindness west, back where my flasks started: tell Marlowe a waystation bench cushion is his for the milestone's reading stone, so tired travellers sit soft while they count the kind miles.",
		"remind": "Marlowe mends the milestone on the Great Plains. A cushion for the reading stone, whenever you cross west.",
		"target_line": "Mabel's cushion for my stone? Gladly. Readers will warm their hands on her tea and rest while they reckon. Tell her the milestone lantern glows thanks.",
		"done": "The cushion rests on the reading stone in the lantern glow, already sat in twice, which Mabel says is a cushion working as intended. The kettle stayed on at the waystation, warm for whoever crosses next.",
		"material": "lantern_amber", "count": 2, "coins": 178,
	},
	"sorrel_ribbon_for_lookout": {
		"giver": "windgrass-sorrel", "target": "plains-hollis",
		"after": "sorrel_ribbon_for_camp",
		"name": "A Wind Ribbon, Full Circle to the Lookout",
		"ask": "Poppy's kettle has its ribbon, so one ribbon west, back where my readings started: tell Hollis a horizon ribbon is his to tie by the lookout rail, so the slate and the grass can agree at a glance.",
		"remind": "Hollis tends the owl lookout on the Great Plains. A wind ribbon by the rail, whenever you cross west.",
		"target_line": "Sorrel's ribbon by my rail? Gladly. Grass, sky, and ribbon, all saying the same weather kindly. Tell her the lookout lantern glows thanks.",
		"done": "The ribbon stirs by the lookout rail in the warm dusk, telling the wind's mood before the grass does. Sorrel untangled the last streamer by lantern light and left the poles glowing.",
		"material": "wickthread", "count": 3, "coins": 186,
	},
}

## Sixth asks (wave 24): one more errand per neighbour,
## chain-gated on completing their own fifth errand. Five rounds
## exhausted every frontier<->Windgrass pairing, so the sixth
## round passes kindness onward home-side, to a same-side
## neighbour no earlier round used -- every pairing still new.
## State lives only in flags.chests string keys
## (ch5os_ask6_/ch5os_met6_/ch5os_done6_).
const SIXTH_QUESTS := {
	"poppy_onward_hollis_sixth": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_flask_for_saddler",
		"name": "Camp Soup for Hollis, Passed Onward",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Hollis at the owl lookout: a covered bowl of camp soup, still warm is theirs, with thanks and no hurry attached.",
		"remind": "Hollis keeps the owl lookout. A covered bowl of camp soup, still warm for them, whenever your road passes kindly.",
		"target_line": "Poppy's gift, carried onward? Gladly. Tell Poppy the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "The gift rests at the owl lookout in warm lamplight, received like it was always expected. Poppy left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 190,
	},
	"hollis_onward_marlowe_sixth": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_reading_for_tower",
		"name": "Weather Slate for Marlowe, Passed Onward",
		"ask": "One more kindness, to a door I have not sent you to before: ask Marlowe at the lantern-road milestone whether a fresh weather slate, chalked fair would serve, from my hands to theirs by way of yours.",
		"remind": "Marlowe at the lantern-road milestone. Ask whether a fresh weather slate, chalked fair would serve, whenever you pass.",
		"target_line": "From Hollis, by your carrying? Then yes, gladly. Tell Hollis thanks travels back the same road it came.",
		"done": "It serves, and then some: the lantern-road milestone looks kinder for it in the evening light, and Hollis chalked the kindness done without keeping score.",
		"material": "feather", "count": 3, "coins": 191,
	},
	"marlowe_onward_willa_sixth": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_rubbing_for_station",
		"name": "Kind-Miles Rubbing for Willa, Passed Onward",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Willa, who keeps the Open Sky bridgehead, that a chalk rubbing of the kind miles waits for them whenever the road is kind.",
		"remind": "Willa keeps the Open Sky bridgehead. Word that a chalk rubbing of the kind miles waits, no hurry on it.",
		"target_line": "Marlowe thought of us? Then the day improves. Tell Marlowe the thanks here are warm and the bench is dry.",
		"done": "Word delivered and gift received at the Open Sky bridgehead, both readings of the day kept side by side. Marlowe put the warm kettle on for whoever arrives next.",
		"material": "mist", "count": 2, "coins": 192,
	},
	"willa_onward_poppy_sixth": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_awning_for_board",
		"name": "Standard Cloth for Poppy, Passed Onward",
		"ask": "Pass this onward for me: a mended strip of standard cloth, for Poppy at the fox camp kettle. A kindness received is only finished when it is moving again.",
		"remind": "Poppy at the fox camp kettle. A mended strip of standard cloth, passed onward whenever your road bends there.",
		"target_line": "Passed onward from Willa? That is the best kind. Tell Willa it landed soft and the lamp here answers theirs.",
		"done": "The kindness landed soft at the fox camp kettle and is already being talked of as something to pass on. Willa smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 193,
	},
	"otto_onward_nessa_sixth": {
		"giver": "windgrass-otto", "target": "windgrass-nessa",
		"after": "otto_strap_for_camp_gate",
		"name": "Checked Strap for Nessa, Passed Onward",
		"ask": "A new pairing, then, and a glad one: carry a checked-twice strap, oiled soft to Nessa at the signal tower ropes, and tell them it comes with the whole road's thanks behind it.",
		"remind": "Nessa keeps the signal tower ropes. A checked-twice strap, oiled soft for them, with the road's thanks.",
		"target_line": "For us, from Otto? Gladly, and tell Otto the thanks go back with interest paid in lamplight.",
		"done": "Received with interest at the signal tower ropes: thanks, lamplight, and a promise to pass the next kindness on. Otto counts that a fair trade.",
		"material": "bark", "count": 2, "coins": 194,
	},
	"nessa_onward_ivo_sixth": {
		"giver": "windgrass-nessa", "target": "windgrass-ivo",
		"after": "nessa_rope_for_lookout",
		"name": "Tower Rope for Ivo, Passed Onward",
		"ask": "Do not let the kindness cool at my threshold. Ask Ivo at the waystation note board to accept a sound length of tower rope, knots minded, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Ivo at the waystation note board. Neighbour to neighbour: a sound length of tower rope, knots minded, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Nessa? Accepted with both hands. Tell Nessa our door answers theirs, always.",
		"done": "Accepted with both hands at the waystation note board, door answering door down the road. Nessa left the threshold lamp lit for the next arrival.",
		"material": "stew", "count": 1, "coins": 195,
	},
	"ivo_onward_mabel_sixth": {
		"giver": "windgrass-ivo", "target": "windgrass-mabel",
		"after": "ivo_thanks_for_bridgehead",
		"name": "Traveller's Note for Mabel, Passed Onward",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Mabel at the Eastern Waystation kettle: a traveller's thank-you note from the board is theirs, with thanks and no hurry attached.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A traveller's thank-you note from the board for them, whenever your road passes kindly.",
		"target_line": "Ivo's gift, carried onward? Gladly. Tell Ivo the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "The gift rests at the Eastern Waystation kettle in warm lamplight, received like it was always expected. Ivo left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 196,
	},
	"mabel_onward_sorrel_sixth": {
		"giver": "windgrass-mabel", "target": "windgrass-sorrel",
		"after": "mabel_cushion_for_milestone",
		"name": "Waystation Tea for Sorrel, Passed Onward",
		"ask": "One more kindness, to a door I have not sent you to before: ask Sorrel at the horizon streamer poles whether a flask of waystation tea would serve, from my hands to theirs by way of yours.",
		"remind": "Sorrel at the horizon streamer poles. Ask whether a flask of waystation tea would serve, whenever you pass.",
		"target_line": "From Mabel, by your carrying? Then yes, gladly. Tell Mabel thanks travels back the same road it came.",
		"done": "It serves, and then some: the horizon streamer poles looks kinder for it in the evening light, and Mabel chalked the kindness done without keeping score.",
		"material": "feather", "count": 3, "coins": 197,
	},
	"sorrel_onward_otto_sixth": {
		"giver": "windgrass-sorrel", "target": "windgrass-otto",
		"after": "sorrel_ribbon_for_lookout",
		"name": "Horizon Ribbon for Otto, Passed Onward",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Otto, who keeps the courier station saddle bench, that a horizon ribbon, untangled and bright waits for them whenever the road is kind.",
		"remind": "Otto keeps the courier station saddle bench. Word that a horizon ribbon, untangled and bright waits, no hurry on it.",
		"target_line": "Sorrel thought of us? Then the day improves. Tell Sorrel the thanks here are warm and the bench is dry.",
		"done": "Word delivered and gift received at the courier station saddle bench, both readings of the day kept side by side. Sorrel put the warm kettle on for whoever arrives next.",
		"material": "mist", "count": 2, "coins": 198,
	},
}

## Seventh asks (wave 2026-12-19 09:30): one more errand per
## neighbour, chain-gated on completing their own sixth errand.
## NOTE: the sixth round already landed in wave 24 (#422); this
## is its successor. Five cross-region rounds exhausted every
## frontier<->Windgrass pairing and the sixth passed kindness
## home-side, so the seventh continues home-side to a same-side
## neighbour no earlier round used -- every pairing still new,
## each target visited once. State lives only in flags.chests
## string keys (ch5os_ask7_/ch5os_met7_/ch5os_done7_).
const SEVENTH_QUESTS := {
	"poppy_bowl_for_bridgehead": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_onward_hollis_sixth",
		"name": "A Covered Bowl for the Bridgehead",
		"ask": "Hollis has had camp soup, so the next bowl travels to Willa at the Open Sky bridgehead: tell her a covered bowl waits for the quiet bridge hours, soup first and standards after, and the camp gate strap Otto mended swings kind for her return.",
		"remind": "Willa keeps the Open Sky bridgehead. A covered bowl for the quiet hours, whenever your road passes the standards.",
		"target_line": "Poppy's bowl for the bridgehead? Gladly. A quiet bridge and a warm supper — that is the whole job done kindly. Tell her the bridgehead lantern glows thanks.",
		"done": "Willa ate by the standards as the bridge lamps came on, bowl warm to the last spoonful. Poppy left the camp lantern lit and the gate swinging kind for whoever arrives hungry.",
		"material": "stew", "count": 1, "coins": 199,
	},
	"hollis_slate_for_camp": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_onward_marlowe_sixth",
		"name": "A Supper Slate for the Fox Camp",
		"ask": "Marlowe has his slate, so one copy more, home-side: ask Poppy at the fox camp whether tonight's weather may chalk beside her fire, so supper plans itself around the sky and nobody's soup meets a surprise shower.",
		"remind": "Poppy cooks at the fox camp. Tonight's weather chalked by the fire, if it would serve the supper plan.",
		"target_line": "Hollis sends weather for my fire? Gladly. Soup first, and now the sky RSVPs before supper. Tell him the camp lantern glows thanks.",
		"done": "The slate leans by the fire in the lantern glow, fair chalked under the soup of the evening. Hollis kept the lookout lamp steady, and the owls kept their own counsel above.",
		"material": "feather", "count": 3, "coins": 200,
	},
	"marlowe_miles_for_lookout": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_onward_willa_sixth",
		"name": "Kind Miles Chalked for the Lookout",
		"ask": "Willa has her rubbing, so carry the count up the ladder: tell Hollis at the owl lookout that the milestone now reckons his lamp among the kind miles, so climbers know the light they climb toward is counted kindly below.",
		"remind": "Hollis tends the owl lookout. Word that the milestone counts his lamp among the kind miles.",
		"target_line": "Marlowe counts my lamp a kind mile? Then it stays lit for every mile after. Tell him the lookout lantern glows thanks.",
		"done": "Hollis chalked a small milestone beside the weather, grass and sky and kind miles agreeing. Marlowe left the stone's lantern warm for tired readers home.",
		"material": "mist", "count": 3, "coins": 201,
	},
	"willa_ribbon_for_reading_stone": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_onward_poppy_sixth",
		"name": "Standard Ribbon for the Reading Stone",
		"ask": "Poppy has her cloth, so one ribbon home-side: ask Marlowe at the lantern-road milestone whether a standard ribbon may tie Mabel's cushion to the reading stone, ally colours holding the soft seat where tired readers rest.",
		"remind": "Marlowe mends the milestone. A standard ribbon to tie the cushion kindly, whenever you pass the stone.",
		"target_line": "Willa's ribbon for my reading stone? Gladly. The cushion stays, the readers rest, the miles wait patiently. Tell her the milestone lantern glows thanks.",
		"done": "The ribbon ties bright over the cushion in the lantern light, holding soft and letting go kind. Willa swept the bridgehead stones and left its lantern lit.",
		"material": "wickthread", "count": 3, "coins": 202,
	},
	"otto_loop_for_note_board": {
		"giver": "windgrass-otto", "target": "windgrass-ivo",
		"after": "otto_onward_nessa_sixth",
		"name": "A Leather Loop for the Note-Board Tin",
		"ask": "Nessa has her strap, so one loop home-side: tell Ivo at the waystation note board that a saddle-leather loop is his for the chalk tin under Willa's awning, checked twice, so kind words never spill into the grass.",
		"remind": "Ivo keeps the waystation note board. A leather loop for the chalk tin, whenever your road passes the awning.",
		"target_line": "Otto's loop for my tin? Gladly. Notes, weather, chalk, and one empty corner, all held kindly. Tell him the board lamp glows thanks.",
		"done": "The tin hangs true in its loop under the awning's warm lamplight, chalk ready for lost pencils. Otto oiled the buckles twice and left the station lamp warm.",
		"material": "bark", "count": 2, "coins": 203,
	},
	"nessa_guyline_for_streamers": {
		"giver": "windgrass-nessa", "target": "windgrass-sorrel",
		"after": "nessa_onward_ivo_sixth",
		"name": "A Tower Guy-Line for the Streamer Poles",
		"ask": "Ivo has his rope, so one length home-side: ask Sorrel at the horizon streamer poles whether a sound tower guy-line would steady the tallest pole, knots minded, so the ribbons dance without the pole joining in.",
		"remind": "Sorrel tends the horizon streamers. A guy-line for the tallest pole, if it would steady the dance kindly.",
		"target_line": "Nessa's line for my pole? Gladly. Ribbons wild, pole patient — that is the horizon at its best. Tell her the streamer lanterns glow thanks at dusk.",
		"done": "The guy-line holds true in the evening light while the ribbons turn slow circles above. Nessa minded the tower knots by lantern light and left the light steady.",
		"material": "wickthread", "count": 3, "coins": 204,
	},
	"ivo_thanks_for_saddle_bench": {
		"giver": "windgrass-ivo", "target": "windgrass-otto",
		"after": "ivo_onward_mabel_sixth",
		"name": "A Courier's Thanks for the Saddle Bench",
		"ask": "Mabel has her note, so one thanks home-side: tell Otto at the courier station that a courier left gratitude on my board for a strap that held the whole day, and it belongs by his bench, under Willa's small standard.",
		"remind": "Otto saddles the couriers in Windgrass. A courier's thanks for the saddle bench, whenever you pass the station.",
		"target_line": "Ivo brings a courier's thanks? Then it pins by the milestone rubbing, kind miles and held straps together. Tell him the station lantern glows thanks.",
		"done": "The note pins by the bench in warm lamplight, read once and smiled at twice. Ivo kept one corner of his board empty still, lamp lit for whoever has not arrived yet.",
		"material": "feather", "count": 3, "coins": 205,
	},
	"mabel_tea_for_tower": {
		"giver": "windgrass-mabel", "target": "windgrass-nessa",
		"after": "mabel_onward_sorrel_sixth",
		"name": "Kettle Tea for the Tower Rope Bench",
		"ask": "Sorrel has had her tea, so one flask home-side: tell Nessa at the signal tower that kettle tea is hers for the rope bench, beside Poppy's soup flask, for the cold hour when the light is up and the hands want warming.",
		"remind": "Nessa keeps the signal tower ropes. Kettle tea for the rope bench, whenever your road passes the tower.",
		"target_line": "Mabel's tea by my ropes? Gladly. Soup and tea and a steady light — the tower keeps good company. Tell her the tower lantern burns warm thanks.",
		"done": "The flask stands by the rope bench in the tower lamplight, half shared with whoever climbed down last. Mabel put the kettle back on, warm for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 2, "coins": 206,
	},
	"sorrel_ribbon_for_kettle": {
		"giver": "windgrass-sorrel", "target": "windgrass-mabel",
		"after": "sorrel_onward_otto_sixth",
		"name": "A Horizon Ribbon for the Kettle Bench",
		"ask": "Otto has his ribbon, so one more home-side: tell Mabel at the Eastern Waystation kettle that a horizon ribbon is hers to tie by the bench, so travellers see the wind coming kindly while the kettle warms.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A horizon ribbon by the bench, whenever your road passes the waystation.",
		"target_line": "Sorrel's ribbon by my bench? Gladly. Kettle on, bench dry, wind announced kindly. Tell her the waystation lamp glows thanks.",
		"done": "The ribbon stirs above the bench in the warm dusk, telling the wind's mood before the grass does. Sorrel untangled the last streamer by lantern light and left the poles glowing.",
		"material": "mist", "count": 2, "coins": 207,
	},
}

## Eighth asks (wave 28): one more errand per neighbour,
## chain-gated on completing their own seventh errand. Still
## home-side (cross-region pairings were spent by the fifth
## round): the four frontier givers each had exactly one
## same-side door unvisited, and this round visits it, so
## frontier home-side rotation is now complete; the five
## Windgrass givers each keep one same-side door for a ninth.
## Every pairing new, each target visited once. State lives
## only in flags.chests string keys
## (ch5os_ask8_/ch5os_met8_/ch5os_done8_).
const EIGHTH_QUESTS := {
	"poppy_supper_for_milestone": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_bowl_for_bridgehead",
		"name": "Camp Supper for the Reading Stone",
		"ask": "Willa has her covered bowl, so the last frontier door I have not sent you to: tell Marlowe at the lantern-road milestone that camp supper is his by the reading stone, soup first, and the miles can wait until the bowl is empty.",
		"remind": "Marlowe mends the milestone on the Great Plains. Camp supper by the reading stone, whenever your road passes the lantern stone.",
		"target_line": "Poppy's supper for my stone? Gladly. Readers rest better fed, and the milestone lantern will keep the bowl warm company until the last spoonful.",
		"done": "Marlowe ate by the cushion and ribbon as the milestone lamp came on, chalking a small bowl beside the kind miles. Poppy left the camp lantern lit for whoever arrives hungry home.",
		"material": "stew", "count": 1, "coins": 208,
	},
	"hollis_slate_for_bridgehead": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_slate_for_camp",
		"name": "A Weather Slate for the Bridgehead",
		"ask": "Poppy has her supper slate, so the last frontier door left to me: ask Willa at the Open Sky bridgehead whether tonight's weather may chalk by the standards, so bridge hours plan themselves around the sky, kindly.",
		"remind": "Willa keeps the Open Sky bridgehead. Tonight's weather chalked by the standards, whenever your road crosses the quiet bridge.",
		"target_line": "Hollis sends weather for my bridge? Gladly. A quiet bridge and an honest sky — the standards and I will keep both, by lantern light.",
		"done": "The slate leans by the standards in the bridgehead glow, fair chalked under the ally colours. Hollis kept the lookout lamp steady, and the owls kept their own counsel above.",
		"material": "feather", "count": 3, "coins": 209,
	},
	"marlowe_miles_for_camp": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_miles_for_lookout",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "Hollis has his kind miles, so the count comes home-side to the last door: tell Poppy at the fox camp that the milestone now reckons her fire among the kind miles, so hungry travellers know the warmest mile by name.",
		"remind": "Poppy cooks at the fox camp. Word that the milestone counts her fire a kind mile, whenever your road passes the camp gate.",
		"target_line": "Marlowe counts my fire a kind mile? Then the soup stays on for every mile after. Tell him the camp lantern glows thanks, warm as supper.",
		"done": "Poppy chalked a small milestone beside the fire in the lantern glow, soup and kind miles agreeing. Marlowe left the stone's lamp warm for tired readers heading home.",
		"material": "mist", "count": 3, "coins": 210,
	},
	"willa_standard_for_lookout": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_ribbon_for_reading_stone",
		"name": "A Small Standard for the Lookout Ladder",
		"ask": "Marlowe has his ribbon, so one standard home-side to my last unvisited door: ask Hollis at the owl lookout whether a small ally standard may tie by the ladder, so climbers see a friendly colour before the weather slate.",
		"remind": "Hollis tends the owl lookout. A small standard by the ladder, friendly colours first, whenever your road passes under the lookout.",
		"target_line": "Willa's standard for my ladder? Gladly. Climbers greeted kindly climb steadier, and the lookout lantern will keep the colours warm company.",
		"done": "The standard stirs by the ladder in the evening light, ally colours above the weather slate. Willa swept the bridgehead stones and left its lantern lit for the road home.",
		"material": "wickthread", "count": 3, "coins": 211,
	},
	"otto_strap_for_kettle_bench": {
		"giver": "windgrass-otto", "target": "windgrass-mabel",
		"after": "otto_loop_for_note_board",
		"name": "A Checked Strap for the Kettle Bench",
		"ask": "Ivo has his loop, so one strap home-side: tell Mabel at the Eastern Waystation kettle that a checked-twice strap is hers for the bench cushion, so the soft seat stays put for every traveller who sits down tired.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A checked strap for the bench cushion, whenever your road passes the waystation bench.",
		"target_line": "Otto's strap for my bench? Gladly. Kettle on, bench dry, cushion held kind — tell him the waystation lamp glows thanks over all three.",
		"done": "The strap holds the cushion true in the warm lamplight, sat on twice before dusk and thanked both times. Otto oiled the buckles and left the station lamp warm home.",
		"material": "bark", "count": 2, "coins": 212,
	},
	"nessa_line_for_saddle_bench": {
		"giver": "windgrass-nessa", "target": "windgrass-otto",
		"after": "nessa_guyline_for_streamers",
		"name": "A Tower Line for the Saddle Bench",
		"ask": "Sorrel has her guy-line, so one length home-side: ask Otto at the courier station whether a sound tower line would serve above the saddle bench, for hanging straps to dry where the station lamp can admire them.",
		"remind": "Otto saddles the couriers in Windgrass. A tower line above the saddle bench for drying straps, whenever you pass the station.",
		"target_line": "Nessa's line for my bench? Gladly. Straps checked twice deserve a kind place to dry, and the station lantern will keep them warm company.",
		"done": "The line holds true above the bench in the station glow, straps drying in a neat kind row. Nessa minded the tower knots by lantern light and left the light steady.",
		"material": "wickthread", "count": 3, "coins": 213,
	},
	"ivo_note_for_streamers": {
		"giver": "windgrass-ivo", "target": "windgrass-sorrel",
		"after": "ivo_thanks_for_saddle_bench",
		"name": "A Wind Note for the Streamer Poles",
		"ask": "Otto has his thanks, so one note home-side: ask Sorrel at the horizon streamer poles whether a traveller's wind note from my board may pin by the ribbons, so the next reader learns what the wind was kind about yesterday.",
		"remind": "Sorrel tends the horizon streamers. A traveller's wind note pinned by the ribbons, whenever your road passes the streamer poles.",
		"target_line": "Ivo's note for my poles? Gladly. Ribbons tell today's wind and the note keeps yesterday's kindness — tell him the streamer lanterns glow thanks.",
		"done": "The note pins soft among the ribbons in the warm dusk, read once and smiled at twice. Ivo kept one corner of his board empty still, lamp lit for whoever arrives next.",
		"material": "feather", "count": 3, "coins": 214,
	},
	"mabel_tea_for_note_board": {
		"giver": "windgrass-mabel", "target": "windgrass-ivo",
		"after": "mabel_tea_for_tower",
		"name": "Kettle Tea for the Note-Board Keeper",
		"ask": "Nessa has her tea, so one flask home-side: tell Ivo at the waystation note board that kettle tea is his for the pinning hour, beside the chalk tin, for cold fingers sorting kind words into their corners.",
		"remind": "Ivo keeps the waystation note board. Kettle tea for the pinning hour, whenever your road passes the board's warm lamp.",
		"target_line": "Mabel's tea by my board? Gladly. Notes, weather, chalk, and one empty corner, all warmer for it — tell her the board lamp glows thanks.",
		"done": "The flask stands by the chalk tin in the awning's lamplight, half shared with a traveller pinning thanks. Mabel put the kettle back on, warm for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 2, "coins": 215,
	},
	"sorrel_ribbon_for_tower": {
		"giver": "windgrass-sorrel", "target": "windgrass-nessa",
		"after": "sorrel_ribbon_for_kettle",
		"name": "A Horizon Ribbon for the Tower Light",
		"ask": "Mabel has her ribbon, so one more home-side: tell Nessa at the signal tower that a horizon ribbon is hers to tie below the light, so the tower announces the wind kindly before the signal ever needs to speak.",
		"remind": "Nessa keeps the signal tower ropes. A horizon ribbon below the tower light, whenever your road passes under the tower.",
		"target_line": "Sorrel's ribbon for my tower? Gladly. Rope, pulley, patience, and now the wind introduced politely — tell her the tower lantern burns warm thanks.",
		"done": "The ribbon turns slow circles below the steady light in the evening glow. Sorrel untangled the last streamer by lantern light and left the poles shining for the road home.",
		"material": "mist", "count": 2, "coins": 216,
	},
}

## Ninth asks (wave 29): one more errand per neighbour,
## chain-gated on completing their own eighth errand. Still
## home-side: the five Windgrass givers each visit their last
## unvisited same-side door, completing the Windgrass home-side
## rotation; the four frontier givers, who have now sent a
## kindness to every other neighbour, rotate once more among
## their own doors. Targets visited once per round. State
## lives only in flags.chests string keys
## (ch5os_ask9_/ch5os_met9_/ch5os_done9_).
const NINTH_QUESTS := {
	"poppy_supper_for_bridgehead": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone",
		"name": "Camp Supper for the Bridgehead Keeper",
		"ask": "Marlowe has his reading-stone supper, so one more frontier door: tell Willa at the Open Sky bridgehead that camp supper is hers by the standards, soup first, and the bridge hours can wait until the bowl is empty.",
		"remind": "Willa keeps the Open Sky bridgehead. Camp supper by the standards, whenever your road crosses the quiet bridge at dusk.",
		"target_line": "Poppy's supper for my bridge? Gladly. A quiet bridge and a warm bowl — the standards and I will keep both, by lantern light.",
		"done": "Willa ate by the standards as the bridgehead lamp came on, ally colours stirring soft above her. Poppy left the camp lantern lit for whoever arrives hungry home.",
		"material": "stew", "count": 1, "coins": 217,
	},
	"hollis_weather_for_camp": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_slate_for_bridgehead",
		"name": "Tonight's Weather for the Fox Camp",
		"ask": "Willa has her bridgehead slate, so one forecast home-side: tell Poppy at the fox camp that tonight's weather is fair for an outdoor fire, chalked honest from the lookout ladder before the owls settled.",
		"remind": "Poppy cooks at the fox camp. Word that tonight is fair for an outdoor fire, whenever your road passes the camp gate.",
		"target_line": "Hollis sends fair weather for my fire? Then the soup stays on outside where the stars can supervise. Tell him the camp lantern glows thanks.",
		"done": "The fire burned under a fair sky exactly as chalked, soup shared with two late travellers. Hollis kept the lookout lamp steady, and the owls kept their own counsel above.",
		"material": "feather", "count": 3, "coins": 218,
	},
	"marlowe_kind_miles_for_lookout": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_miles_for_camp",
		"name": "Kind Miles Chalked for the Lookout",
		"ask": "Poppy has her kind miles, so the count climbs home-side: tell Hollis at the owl lookout that the milestone now reckons his ladder among the kind miles, so climbers know the warmest view by name.",
		"remind": "Hollis tends the owl lookout. Word that the milestone counts his ladder a kind mile, whenever your road passes under the lookout.",
		"target_line": "Marlowe counts my ladder a kind mile? Then the weather slate stays honest for every climber. Tell him the lookout lantern glows thanks.",
		"done": "Hollis chalked a small milestone beside the ladder in the evening light, kind miles and fair weather agreeing. Marlowe left the stone's lamp warm for tired readers heading home.",
		"material": "mist", "count": 3, "coins": 219,
	},
	"willa_standard_for_milestone": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout",
		"name": "A Small Standard for the Milestone",
		"ask": "Hollis has his ladder standard, so one standard home-side: ask Marlowe at the lantern-road milestone whether a small ally standard may tie by the reading stone, so resting readers see a friendly colour first.",
		"remind": "Marlowe mends the milestone on the Great Plains. A small standard by the reading stone, friendly colours first, whenever you pass.",
		"target_line": "Willa's standard for my stone? Gladly. Readers greeted kindly rest steadier, and the milestone lantern will keep the colours warm company.",
		"done": "The standard stirs by the reading stone in the dusk glow, above the cushion and ribbon. Willa swept the bridgehead stones and left its lantern lit for the road home.",
		"material": "wickthread", "count": 3, "coins": 220,
	},
	"otto_strap_for_streamers": {
		"giver": "windgrass-otto", "target": "windgrass-sorrel",
		"after": "otto_strap_for_kettle_bench",
		"name": "A Checked Strap for the Streamer Poles",
		"ask": "Mabel has her bench strap, so the last Windgrass door I have not sent you to: tell Sorrel at the horizon streamer poles that a checked-twice strap is hers for the spare ribbons, so they wait tidy for kind winds.",
		"remind": "Sorrel tends the horizon streamers. A checked strap for the spare ribbons, whenever your road passes the streamer poles.",
		"target_line": "Otto's strap for my ribbons? Gladly. Ribbons checked twice deserve a tidy wait — tell him the streamer lanterns glow thanks over all of them.",
		"done": "The strap holds the spare ribbons true in the warm dusk, counted twice and thanked both times. Otto oiled the buckles and left the station lamp warm home.",
		"material": "bark", "count": 2, "coins": 221,
	},
	"nessa_line_for_kettle_bench": {
		"giver": "windgrass-nessa", "target": "windgrass-mabel",
		"after": "nessa_line_for_saddle_bench",
		"name": "A Tower Line for the Kettle Bench",
		"ask": "Otto has his drying line, so wait — one length to my last unvisited Windgrass door: ask Mabel at the Eastern Waystation kettle whether a sound tower line would serve above the kettle bench, for hanging cups to dry warm.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A tower line above the kettle bench for drying cups, whenever your road passes the waystation.",
		"target_line": "Nessa's line for my bench? Gladly. Kettle on, bench dry, cups drying kind — tell her the waystation lamp glows thanks over all three.",
		"done": "The line holds true above the bench in the waystation glow, cups drying in a neat kind row. Nessa minded the tower knots by lantern light and left the light steady.",
		"material": "wickthread", "count": 3, "coins": 222,
	},
	"ivo_note_for_tower": {
		"giver": "windgrass-ivo", "target": "windgrass-nessa",
		"after": "ivo_note_for_streamers",
		"name": "A Wind Note for the Signal Tower",
		"ask": "Sorrel has her streamer note, so one note to my last unvisited Windgrass door: ask Nessa at the signal tower whether a traveller's wind note from my board may pin by the ropes, so the next keeper learns what the wind was kind about.",
		"remind": "Nessa keeps the signal tower ropes. A traveller's wind note pinned by the ropes, whenever your road passes under the tower.",
		"target_line": "Ivo's note for my tower? Gladly. Rope, pulley, patience, and yesterday's kindness introduced politely — tell him the tower lantern burns warm thanks.",
		"done": "The note pins soft by the ropes in the evening glow, read once and smiled at twice. Ivo kept one corner of his board empty still, lamp lit for whoever arrives next.",
		"material": "feather", "count": 3, "coins": 223,
	},
	"mabel_tea_for_saddle_bench": {
		"giver": "windgrass-mabel", "target": "windgrass-otto",
		"after": "mabel_tea_for_note_board",
		"name": "Kettle Tea for the Saddle Bench",
		"ask": "Ivo has his pinning-hour tea, so one flask to my last unvisited Windgrass door: tell Otto at the courier station that kettle tea is his for the saddle bench, beside the drying straps, for cold fingers checking buckles twice.",
		"remind": "Otto saddles the couriers in Windgrass. Kettle tea for the saddle bench, whenever your road passes the courier station.",
		"target_line": "Mabel's tea by my bench? Gladly. Straps, saddles, and one warm flask, all kinder for it — tell her the station lantern glows thanks.",
		"done": "The flask stands by the saddle bench in the station lamplight, half shared with a courier checking straps. Mabel put the kettle back on, warm for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 2, "coins": 224,
	},
	"sorrel_ribbon_for_note_board": {
		"giver": "windgrass-sorrel", "target": "windgrass-ivo",
		"after": "sorrel_ribbon_for_tower",
		"name": "A Horizon Ribbon for the Note Board",
		"ask": "Nessa has her tower ribbon, so one more to my last unvisited Windgrass door: tell Ivo at the waystation note board that a horizon ribbon is his to tie by the chalk tin, so the board announces the wind kindly before the notes speak.",
		"remind": "Ivo keeps the waystation note board. A horizon ribbon by the chalk tin, whenever your road passes the board's warm lamp.",
		"target_line": "Sorrel's ribbon for my board? Gladly. Notes, weather, chalk, and the wind introduced politely — tell her the board lamp glows thanks.",
		"done": "The ribbon turns slow circles by the chalk tin in the awning's lamplight, read by two travellers before dusk. Sorrel untangled the last streamer by lantern light and left the poles shining home.",
		"material": "mist", "count": 2, "coins": 225,
	},
}

## Tenth asks (wave 30): one more errand per neighbour,
## chain-gated on completing their own ninth errand. Every
## neighbour has now sent a kindness to every other door, so
## the home-side ring turns back to its first offset: each
## pairing is a second visit, none repeats the giver's ninth,
## and targets are visited once per round. State lives only
## in flags.chests string keys
## (ch5os_ask10_/ch5os_met10_/ch5os_done10_).
const TENTH_QUESTS := {
	"poppy_supper_for_lookout": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead",
		"name": "Camp Supper for the Lookout Tender",
		"ask": "Willa has her bridgehead supper, so the home-side ring turns back to its first door: tell Hollis at the owl lookout that camp supper is his at the ladder's foot, soup first, and the weather slate can wait until the bowl is empty.",
		"remind": "Hollis tends the owl lookout on the Great Plains. Camp supper at the ladder's foot, whenever your road passes under the lookout at dusk.",
		"target_line": "Poppy's supper for my ladder? Gladly. Fair weather, kind miles, and now a warm bowl below. Tell her the lookout lantern glows thanks.",
		"done": "Hollis ate at the ladder's foot as the lookout lamp came on, owls settling soft above him. Poppy left the camp lantern lit for whoever arrives hungry home.",
		"material": "stew", "count": 1, "coins": 226,
	},
	"hollis_weather_for_milestone": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp",
		"name": "Tonight's Weather for the Milestone",
		"ask": "Poppy has her fair-weather word, so one forecast home-side: tell Marlowe at the lantern-road milestone that tonight is clear for late readers, chalked honest from the lookout ladder before the owls settled for the evening.",
		"remind": "Marlowe mends the milestone on the Great Plains. Word that tonight is clear for late readers, whenever your road passes the reading stone.",
		"target_line": "Hollis sends clear skies for my stone? Then the small standard and the cushion get company. Tell him the milestone lantern glows thanks.",
		"done": "Late readers lingered under a clear sky exactly as chalked, kind miles agreeing with the weather. Hollis kept the lookout lamp steady, and the owls kept their own counsel.",
		"material": "feather", "count": 3, "coins": 227,
	},
	"marlowe_kind_miles_for_bridgehead": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout",
		"name": "Kind Miles Chalked for the Bridgehead",
		"ask": "Hollis has his kind mile, so the count climbs home-side: tell Willa at the Open Sky bridgehead that the milestone now reckons her quiet bridge among the kind miles, so crossers know the warmest stones by name.",
		"remind": "Willa keeps the Open Sky bridgehead. Word that the milestone counts her bridge a kind mile, whenever you cross the quiet bridge.",
		"target_line": "Marlowe counts my bridge a kind mile? Then the standards stand a little prouder. Tell him the bridgehead lantern glows thanks over the stones.",
		"done": "Willa chalked a small milestone beside the standards in the evening light, kind miles and quiet bridge agreeing. Marlowe left the stone's lamp warm for tired readers heading home.",
		"material": "mist", "count": 3, "coins": 228,
	},
	"willa_standard_for_camp": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone",
		"name": "A Small Standard for the Fox Camp",
		"ask": "Marlowe has his reading-stone standard, so one standard home-side: ask Poppy at the fox camp whether a small ally standard may tie by the soup fire, so hungry travellers see a friendly colour before they smell supper.",
		"remind": "Poppy cooks at the fox camp on the Great Plains. A small standard by the soup fire, friendly colours first, whenever you pass the camp gate.",
		"target_line": "Willa's standard for my fire? Gladly. Soup first, questions after, and a friendly colour over both. Tell her the camp lantern glows thanks.",
		"done": "The standard stirs by the soup fire in the dusk glow, above the tent lines and the warm pot. Willa swept the bridgehead stones and left its lantern lit for the road home.",
		"material": "wickthread", "count": 3, "coins": 229,
	},
	"otto_strap_for_tower": {
		"giver": "windgrass-otto", "target": "windgrass-nessa",
		"after": "otto_strap_for_streamers",
		"name": "A Checked Strap for the Signal Tower",
		"ask": "Sorrel has her ribbon strap, so the Windgrass ring turns back to its first door: tell Nessa at the signal tower that a checked-twice strap is hers for the spare rope coils, so they wait tidy for kind winds and steady hands.",
		"remind": "Nessa keeps the signal tower ropes in Windgrass. A checked strap for the spare rope coils, whenever your road passes under the tower.",
		"target_line": "Otto's strap for my coils? Gladly. Rope, pulley, patience, and now tidy spares checked twice. Tell him the tower lantern burns warm thanks.",
		"done": "The strap holds the spare coils true in the warm dusk, counted twice and thanked both times. Otto oiled the buckles and left the station lamp warm home.",
		"material": "bark", "count": 2, "coins": 230,
	},
	"nessa_line_for_note_board": {
		"giver": "windgrass-nessa", "target": "windgrass-ivo",
		"after": "nessa_line_for_kettle_bench",
		"name": "A Tower Line for the Note Board",
		"ask": "Mabel has her cup line, so one length home-side: ask Ivo at the Eastern Waystation note board whether a sound tower line would serve above the board, for hanging fresh notes to dry flat before they are pinned.",
		"remind": "Ivo keeps the waystation note board in Windgrass. A tower line above the board for drying notes, whenever your road passes the waystation.",
		"target_line": "Nessa's line for my board? Gladly. Notes, weather, chalk, and yesterday's words drying kind. Tell her the board lamp glows thanks over all of it.",
		"done": "The line holds true above the board in the waystation glow, fresh notes drying in a neat kind row. Nessa minded the tower knots by lantern light and left the light steady.",
		"material": "wickthread", "count": 3, "coins": 231,
	},
	"ivo_note_for_kettle_bench": {
		"giver": "windgrass-ivo", "target": "windgrass-mabel",
		"after": "ivo_note_for_tower",
		"name": "A Traveller's Note for the Kettle Bench",
		"ask": "Nessa has her wind note, so one note home-side: ask Mabel at the Eastern Waystation kettle whether a traveller's thank-you note from my board may pin by the kettle bench, so the next guest reads what kindness tastes like.",
		"remind": "Mabel keeps the Eastern Waystation kettle in Windgrass. A traveller's thank-you note by the kettle bench, whenever your road passes the waystation.",
		"target_line": "Ivo's note for my bench? Gladly. Kettle on, bench dry, and gratitude pinned where guests sit. Tell him the waystation lamp glows thanks over all three.",
		"done": "The note pins soft by the bench in the evening glow, read once and smiled at twice. Ivo kept one corner of his board empty still, lamp lit for whoever arrives next.",
		"material": "feather", "count": 3, "coins": 232,
	},
	"mabel_tea_for_streamers": {
		"giver": "windgrass-mabel", "target": "windgrass-sorrel",
		"after": "mabel_tea_for_saddle_bench",
		"name": "Kettle Tea for the Streamer Poles",
		"ask": "Otto has his saddle-bench tea, so one flask home-side: tell Sorrel at the horizon streamer poles that kettle tea is hers for the ribbon-mending hour, beside the spare ribbons, for cold fingers untangling kind winds.",
		"remind": "Sorrel tends the horizon streamers in Windgrass. Kettle tea for the ribbon-mending hour, whenever your road passes the streamer poles.",
		"target_line": "Mabel's tea by my poles? Gladly. Ribbons, wind readings, and one warm flask, all kinder for it. Tell her the streamer lanterns glow thanks at dusk.",
		"done": "The flask stands by the streamer poles in the evening lamplight, half shared with a traveller reading the wind. Mabel put the kettle back on, warm for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 2, "coins": 233,
	},
	"sorrel_ribbon_for_saddle_bench": {
		"giver": "windgrass-sorrel", "target": "windgrass-otto",
		"after": "sorrel_ribbon_for_note_board",
		"name": "A Horizon Ribbon for the Saddle Bench",
		"ask": "Ivo has his board ribbon, so one more home-side: tell Otto at the courier station that a horizon ribbon is his to tie by the saddle bench, so the station announces the wind kindly before the couriers ask.",
		"remind": "Otto saddles the couriers in Windgrass. A horizon ribbon by the saddle bench, whenever your road passes the courier station's warm lamp.",
		"target_line": "Sorrel's ribbon for my bench? Gladly. Straps, saddles, and the wind introduced politely. Tell her the station lantern glows thanks over all of them.",
		"done": "The ribbon turns slow circles by the saddle bench in the station lamplight, read by two couriers before dusk. Sorrel untangled the last streamer by lantern light and left the poles shining home.",
		"material": "mist", "count": 2, "coins": 234,
	},
}

## Eleventh asks (wave 32): one more errand per neighbour,
## chain-gated on completing their own tenth errand. The
## home-side ring turns to its next offset: each pairing is
## a second visit, none repeats the giver's tenth door, and
## targets are visited once per round. State lives only in
## flags.chests string keys
## (ch5os_ask11_/ch5os_met11_/ch5os_done11_).
const ELEVENTH_QUESTS := {
	"poppy_supper_for_reading_stone": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout",
		"name": "Camp Supper for the Reading Stone",
		"ask": "Hollis has his ladder-foot supper, so the home-side ring turns onward: tell Marlowe at the lantern-road milestone that camp supper is his by the reading stone, soup first, and the kind miles can wait until the bowl is empty.",
		"remind": "Marlowe mends the milestone on the Great Plains. Camp supper by the reading stone, whenever your road passes the stone at dusk.",
		"target_line": "Poppy's supper for my stone? Gladly. Kind miles, clear skies, and now a warm bowl beside them. Tell her the milestone lantern glows thanks.",
		"done": "Marlowe ate by the reading stone as the milestone lamp came on, the small standard stirring soft above him. Poppy left the camp lantern lit for whoever arrives hungry home.",
		"material": "stew", "count": 1, "coins": 235,
	},
	"hollis_weather_for_bridgehead": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone",
		"name": "Tonight's Weather for the Bridgehead",
		"ask": "Marlowe has his clear-sky word, so one forecast home-side: tell Willa at the Open Sky bridgehead that tonight is calm for the standards, chalked honest from the lookout ladder before the owls settled for the evening.",
		"remind": "Willa keeps the Open Sky bridgehead. Word that tonight is calm for the standards, whenever you cross the quiet bridge.",
		"target_line": "Hollis sends calm skies for my bridge? Then the standards rest easy and so do I. Tell him the bridgehead lantern glows thanks.",
		"done": "The standards hung quiet under a calm sky exactly as chalked, the bridge stones warm from the day. Hollis kept the lookout lamp steady, and the owls kept their own counsel.",
		"material": "feather", "count": 3, "coins": 236,
	},
	"marlowe_kind_miles_for_camp": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "Willa has her kind mile, so the count climbs home-side: tell Poppy at the fox camp that the milestone now reckons her soup fire among the kind miles, so hungry travellers know the warmest bowl by name.",
		"remind": "Poppy cooks at the fox camp on the Great Plains. Word that the milestone counts her fire a kind mile, whenever you pass the camp gate.",
		"target_line": "Marlowe counts my fire a kind mile? Then the soup stays on and the bench stays dry. Tell him the camp lantern glows thanks.",
		"done": "Poppy chalked a small milestone beside the fire in the evening light, kind miles and warm soup agreeing. Marlowe left the stone's lamp warm for tired readers heading home.",
		"material": "mist", "count": 3, "coins": 237,
	},
	"willa_standard_for_owl_lookout": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp",
		"name": "A Small Standard for the Owl Lookout",
		"ask": "Poppy has her soup-fire standard, so one standard home-side: ask Hollis at the owl lookout whether a small ally standard may tie by the ladder, so climbers see a friendly colour before the weather slate.",
		"remind": "Hollis tends the owl lookout on the Great Plains. A small standard by the ladder, friendly colours first, whenever you pass under the lookout.",
		"target_line": "Willa's standard for my ladder? Gladly. Fair weather, kind miles, and a friendly colour over both. Tell her the lookout lantern glows thanks.",
		"done": "The standard stirs by the ladder in the dusk glow, above the weather slate and the warm rungs. Willa swept the bridgehead stones and left its lantern lit for the road home.",
		"material": "wickthread", "count": 3, "coins": 238,
	},
	"otto_strap_for_note_board": {
		"giver": "windgrass-otto", "target": "windgrass-ivo",
		"after": "otto_strap_for_tower",
		"name": "A Checked Strap for the Note Board",
		"ask": "Nessa has her coil strap, so the Windgrass ring turns onward: tell Ivo at the Eastern Waystation note board that a checked-twice strap is his for the spare chalk tin, so it hangs tidy beside the notes.",
		"remind": "Ivo keeps the waystation note board in Windgrass. A checked strap for the chalk tin, whenever your road passes the board's warm lamp.",
		"target_line": "Otto's strap for my board? Gladly. Notes, weather, chalk, and now tidy spares checked twice. Tell him the board lamp glows thanks over all of it.",
		"done": "The strap holds the chalk tin true in the warm dusk, counted twice and thanked both times. Otto oiled the buckles and left the station lamp warm home.",
		"material": "bark", "count": 2, "coins": 239,
	},
	"nessa_line_for_kettle_cups": {
		"giver": "windgrass-nessa", "target": "windgrass-mabel",
		"after": "nessa_line_for_note_board",
		"name": "A Tower Line for the Kettle Cups",
		"ask": "Ivo has his note line, so one length home-side: ask Mabel at the Eastern Waystation kettle whether a second sound tower line would serve by the kettle, for hanging the good cups where guests can reach them warm.",
		"remind": "Mabel keeps the Eastern Waystation kettle in Windgrass. A tower line for the good cups, whenever your road passes the waystation.",
		"target_line": "Nessa's line for my cups? Gladly. Kettle on, bench dry, cups hanging kind — tell her the waystation lamp glows thanks over all three.",
		"done": "The line holds true by the kettle in the waystation glow, good cups hanging in a neat kind row. Nessa minded the tower knots by lantern light and left the light steady.",
		"material": "wickthread", "count": 3, "coins": 240,
	},
	"ivo_note_for_streamer_poles": {
		"giver": "windgrass-ivo", "target": "windgrass-sorrel",
		"after": "ivo_note_for_kettle_bench",
		"name": "A Traveller's Note for the Streamer Poles",
		"ask": "Mabel has her bench note, so one note home-side: ask Sorrel at the horizon streamer poles whether a traveller's thank-you note from my board may pin by the spare ribbons, so the wind reads what kindness looks like.",
		"remind": "Sorrel tends the horizon streamers in Windgrass. A traveller's thank-you note by the spare ribbons, whenever your road passes the streamer poles.",
		"target_line": "Ivo's note for my poles? Gladly. Ribbons, wind readings, and gratitude pinned where the breeze can read it. Tell him the streamer lanterns glow thanks.",
		"done": "The note pins soft by the spare ribbons in the evening glow, read once and smiled at twice. Ivo kept one corner of his board empty still, lamp lit for whoever arrives next.",
		"material": "feather", "count": 3, "coins": 241,
	},
	"mabel_tea_for_courier_station": {
		"giver": "windgrass-mabel", "target": "windgrass-otto",
		"after": "mabel_tea_for_streamers",
		"name": "Kettle Tea for the Courier Station",
		"ask": "Sorrel has her ribbon-hour tea, so one flask home-side: tell Otto at the courier station that kettle tea is his for the strap-checking hour, beside the oiled buckles, for cold fingers counting twice.",
		"remind": "Otto saddles the couriers in Windgrass. Kettle tea for the strap-checking hour, whenever your road passes the courier station's warm lamp.",
		"target_line": "Mabel's tea by my bench again? Gladly. Straps, saddles, and one warm flask, all kinder for it. Tell her the station lantern glows thanks.",
		"done": "The flask stands by the saddle bench in the station lamplight, half shared with a courier oiling buckles. Mabel put the kettle back on, warm for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 2, "coins": 242,
	},
	"sorrel_ribbon_for_signal_tower": {
		"giver": "windgrass-sorrel", "target": "windgrass-nessa",
		"after": "sorrel_ribbon_for_saddle_bench",
		"name": "A Horizon Ribbon for the Signal Tower",
		"ask": "Otto has his bench ribbon, so one more home-side: tell Nessa at the signal tower that a horizon ribbon is hers to tie by the rope coils, so the tower announces the wind kindly before the light goes up.",
		"remind": "Nessa keeps the signal tower ropes in Windgrass. A horizon ribbon by the rope coils, whenever your road passes under the tower.",
		"target_line": "Sorrel's ribbon for my coils? Gladly. Rope, pulley, patience, and the wind introduced politely. Tell her the tower lantern burns warm thanks.",
		"done": "The ribbon turns slow circles by the rope coils in the evening lamplight, read by two travellers before dusk. Sorrel untangled the last streamer by lantern light and left the poles shining home.",
		"material": "mist", "count": 2, "coins": 243,
	},
}

## Twelfth asks (wave 34): one more errand per neighbour,
## chain-gated on completing their own eleventh errand. The
## home-side ring turns to its next offset: no pairing
## repeats the giver's eleventh door, and targets are
## visited once per round. State lives only in
## flags.chests string keys
## (ch5os_ask12_/ch5os_met12_/ch5os_done12_).
const TWELFTH_QUESTS := {
	"poppy_supper_for_bridgehead_twelfth": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_reading_stone",
		"name": "Camp Supper for the Bridgehead",
		"ask": "Marlowe has his reading-stone supper, so the home-side ring turns to its next offset: tell Willa at the Open Sky bridgehead that camp supper is hers by the swept stones, soup first, standards resting.",
		"remind": "Willa keeps the Open Sky bridgehead. Camp supper by the swept stones, whenever your road crosses the quiet bridge at dusk.",
		"target_line": "Poppy's supper for my bridgehead? Gladly. A quiet bridge, a warm bowl, and kind miles both ways. Tell her the bridgehead lantern glows thanks.",
		"done": "Willa ate by the bridgehead stones as the lamp came on, the small standard stirring soft above her. Poppy left the camp lantern lit for whoever arrives hungry home.",
		"material": "stew", "count": 1, "coins": 244,
	},
	"hollis_weather_for_camp_twelfth": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead",
		"name": "Tonight's Weather for the Fox Camp",
		"ask": "Willa has her calm-sky word, so one forecast home-side: tell Poppy at the fox camp that tonight is clear for an outdoor supper, chalked honest from the lookout ladder before the owls settled.",
		"remind": "Poppy cooks at the fox camp on the Great Plains. Word that tonight is clear for supper outdoors, whenever you pass the camp gate.",
		"target_line": "Hollis sends clear skies for my fire? Then supper goes outside and the bench stays dry. Tell him the camp lantern glows thanks.",
		"done": "Supper was served under a clear sky exactly as chalked, bowls warm in the evening light. Hollis kept the lookout lamp steady, and the owls kept their own counsel.",
		"material": "feather", "count": 3, "coins": 245,
	},
	"marlowe_kind_miles_for_lookout_twelfth": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp",
		"name": "Kind Miles Chalked for the Owl Lookout",
		"ask": "Poppy has her kind mile, so the count climbs home-side: tell Hollis at the owl lookout that the milestone now reckons his ladder among the kind miles, so tired travellers know where the weather is kept honest.",
		"remind": "Hollis tends the owl lookout on the Great Plains. Word that the milestone counts his ladder a kind mile, whenever you pass under the lookout.",
		"target_line": "Marlowe counts my ladder a kind mile? Then the slate stays honest and the rungs stay sound. Tell him the lookout lantern glows thanks.",
		"done": "Hollis chalked a small milestone beside the ladder in the evening light, kind miles and honest weather agreeing. Marlowe left the stone's lamp warm for tired readers heading home.",
		"material": "mist", "count": 3, "coins": 246,
	},
	"willa_standard_for_milestone_twelfth": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_owl_lookout",
		"name": "A Small Standard for the Milestone",
		"ask": "Hollis has his ladder standard, so one standard home-side: ask Marlowe at the lantern-road milestone whether a small ally standard may tie by the reading stone, so travellers see a friendly colour before the kind miles.",
		"remind": "Marlowe mends the milestone on the Great Plains. A small standard by the reading stone, friendly colours first, whenever you pass the stone.",
		"target_line": "Willa's standard for my stone? Gladly. Kind miles, clear skies, and a friendly colour over both. Tell her the milestone lantern glows thanks.",
		"done": "The standard stirs by the reading stone in the dusk glow, above the chalked miles and the warm lamp. Willa swept the bridgehead stones and left its lantern lit for the road home.",
		"material": "wickthread", "count": 3, "coins": 247,
	},
	"otto_strap_for_kettle": {
		"giver": "windgrass-otto", "target": "windgrass-mabel",
		"after": "otto_strap_for_note_board",
		"name": "A Checked Strap for the Kettle Handle",
		"ask": "Ivo has his chalk-tin strap, so the Windgrass ring turns to its next offset: tell Mabel at the Eastern Waystation kettle that a checked-twice strap is hers for the kettle handle, so it hangs tidy and cool beside the bench.",
		"remind": "Mabel keeps the Eastern Waystation kettle in Windgrass. A checked strap for the kettle handle, whenever your road passes the waystation.",
		"target_line": "Otto's strap for my kettle? Gladly. Kettle on, bench dry, handle tidy — tell him the waystation lamp glows thanks over all three.",
		"done": "The strap holds the kettle handle true in the warm dusk, counted twice and thanked both times. Otto oiled the buckles and left the station lamp warm home.",
		"material": "bark", "count": 2, "coins": 248,
	},
	"nessa_line_for_streamers": {
		"giver": "windgrass-nessa", "target": "windgrass-sorrel",
		"after": "nessa_line_for_kettle_cups",
		"name": "A Tower Line for the Streamer Poles",
		"ask": "Mabel has her cup line, so one length home-side: ask Sorrel at the horizon streamer poles whether a second sound tower line would serve for the spare ribbons, so they hang untangled where the wind can read them kindly.",
		"remind": "Sorrel tends the horizon streamers in Windgrass. A tower line for the spare ribbons, whenever your road passes the streamer poles.",
		"target_line": "Nessa's line for my poles? Gladly. Ribbons, wind readings, and spares hanging kind — tell her the streamer lanterns glow thanks.",
		"done": "The line holds true by the streamer poles in the evening glow, spare ribbons hanging in a neat kind row. Nessa minded the tower knots by lantern light and left the light steady.",
		"material": "wickthread", "count": 3, "coins": 249,
	},
	"ivo_note_for_courier_station": {
		"giver": "windgrass-ivo", "target": "windgrass-otto",
		"after": "ivo_note_for_streamer_poles",
		"name": "A Traveller's Note for the Courier Station",
		"ask": "Sorrel has her ribbon-pole note, so one note home-side: ask Otto at the courier station whether a traveller's thank-you note from my board may pin by the saddle bench, so couriers read what kindness looks like before the road.",
		"remind": "Otto saddles the couriers in Windgrass. A traveller's thank-you note by the saddle bench, whenever your road passes the courier station.",
		"target_line": "Ivo's note for my bench? Gladly. Straps, saddles, and gratitude pinned where cold fingers can read it. Tell him the station lantern glows thanks.",
		"done": "The note pins soft by the saddle bench in the station lamplight, read once and smiled at twice. Ivo kept one corner of his board empty still, lamp lit for whoever arrives next.",
		"material": "feather", "count": 3, "coins": 250,
	},
	"mabel_tea_for_signal_tower": {
		"giver": "windgrass-mabel", "target": "windgrass-nessa",
		"after": "mabel_tea_for_courier_station",
		"name": "Kettle Tea for the Signal Tower",
		"ask": "Otto has his strap-checking tea, so one flask home-side: tell Nessa at the signal tower that kettle tea is hers for the rope-minding hour, beside the coils, for cold fingers counting knots twice.",
		"remind": "Nessa keeps the signal tower ropes in Windgrass. Kettle tea for the rope-minding hour, whenever your road passes under the tower.",
		"target_line": "Mabel's tea by my coils? Gladly. Rope, pulley, patience, and one warm flask, all kinder for it. Tell her the tower lantern burns warm thanks.",
		"done": "The flask stands by the rope coils in the tower lamplight, half shared with a traveller minding knots. Mabel put the kettle back on, warm for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 2, "coins": 251,
	},
	"sorrel_ribbon_for_note_board_twelfth": {
		"giver": "windgrass-sorrel", "target": "windgrass-ivo",
		"after": "sorrel_ribbon_for_signal_tower",
		"name": "A Horizon Ribbon for the Note Board",
		"ask": "Nessa has her coil ribbon, so one more home-side: tell Ivo at the Eastern Waystation note board that a horizon ribbon is his to tie by the empty corner, so whoever has not arrived yet is announced kindly by the wind.",
		"remind": "Ivo keeps the waystation note board in Windgrass. A horizon ribbon by the empty corner, whenever your road passes the board's warm lamp.",
		"target_line": "Sorrel's ribbon for my board? Gladly. Notes, weather, chalk, and the empty corner dressed kind. Tell her the board lamp glows thanks over all of it.",
		"done": "The ribbon turns slow circles by the empty corner in the evening lamplight, read by two travellers before dusk. Sorrel untangled the last streamer by lantern light and left the poles shining home.",
		"material": "mist", "count": 2, "coins": 252,
	},
}

## Thirteenth asks (wave 35): one more errand per neighbour,
## chain-gated on completing their own twelfth errand. The
## home-side ring turns to its next offset: no pairing
## repeats the giver's twelfth door, and targets are
## visited once per round. State lives only in
## flags.chests string keys
## (ch5os_ask13_/ch5os_met13_/ch5os_done13_).
const THIRTEENTH_QUESTS := {
	"poppy_supper_for_lookout_thirteenth": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_twelfth",
		"name": "Camp Supper for the Owl Lookout",
		"ask": "Willa has her bridgehead supper, so the home-side ring turns to its next offset: tell Hollis at the owl lookout that camp supper is his by the ladder foot, soup first, slate resting.",
		"remind": "Hollis tends the owl lookout on the Great Plains. Camp supper by the ladder foot, whenever your road passes under the lookout at dusk.",
		"target_line": "Poppy's supper for my lookout? Gladly. Honest weather, a warm bowl, and kind miles both ways. Tell her the lookout lantern glows thanks.",
		"done": "Hollis ate by the ladder foot as the lamp came on, the owls settling soft above him. Poppy left the camp lantern lit for whoever arrives hungry home.",
		"material": "stew", "count": 1, "coins": 253,
	},
	"hollis_weather_for_milestone_thirteenth": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_twelfth",
		"name": "Tonight's Weather for the Milestone",
		"ask": "Poppy has her clear-sky word, so one forecast home-side: tell Marlowe at the lantern-road milestone that tonight is clear for reading the kind miles late, chalked honest from the lookout ladder.",
		"remind": "Marlowe mends the milestone on the Great Plains. Word that tonight is clear for late reading, whenever you pass the reading stone.",
		"target_line": "Hollis sends clear skies for my stone? Then the lamp stays lit and the miles stay kind. Tell him the milestone lantern glows thanks.",
		"done": "The kind miles were read late under a clear sky exactly as chalked, lamp warm on the stone. Hollis kept the lookout lamp steady, and the owls kept their own counsel.",
		"material": "feather", "count": 3, "coins": 254,
	},
	"marlowe_kind_miles_for_bridgehead_thirteenth": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_twelfth",
		"name": "Kind Miles Chalked for the Bridgehead",
		"ask": "Hollis has his ladder mile, so the count climbs home-side: tell Willa at the Open Sky bridgehead that the milestone now reckons her swept stones among the kind miles, so tired travellers know where the bridge rests quiet.",
		"remind": "Willa keeps the Open Sky bridgehead. Word that the milestone counts her stones a kind mile, whenever you cross the quiet bridge.",
		"target_line": "Marlowe counts my bridgehead a kind mile? Then the stones stay swept and the standard stays kind. Tell him the bridgehead lantern glows thanks.",
		"done": "Willa chalked a small milestone beside the bridgehead stones in the evening light, kind miles and quiet bridge agreeing. Marlowe left the stone's lamp warm for tired readers heading home.",
		"material": "mist", "count": 3, "coins": 255,
	},
	"willa_standard_for_camp_thirteenth": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_twelfth",
		"name": "A Small Standard for the Fox Camp",
		"ask": "Marlowe has his reading-stone standard, so one standard home-side: ask Poppy at the fox camp whether a small ally standard may tie by the supper bench, so hungry travellers see a friendly colour before the soup.",
		"remind": "Poppy cooks at the fox camp on the Great Plains. A small standard by the supper bench, friendly colours first, whenever you pass the camp gate.",
		"target_line": "Willa's standard for my camp? Gladly. Soup, benches, and a friendly colour over both. Tell her the camp lantern glows thanks.",
		"done": "The standard stirs by the supper bench in the dusk glow, above the warm bowls and the camp lamp. Willa swept the bridgehead stones and left its lantern lit for the road home.",
		"material": "wickthread", "count": 3, "coins": 256,
	},
	"otto_strap_for_streamers_thirteenth": {
		"giver": "windgrass-otto", "target": "windgrass-sorrel",
		"after": "otto_strap_for_kettle",
		"name": "A Checked Strap for the Streamer Poles",
		"ask": "Mabel has her kettle strap, so the Windgrass ring turns to its next offset: tell Sorrel at the horizon streamer poles that a checked-twice strap is hers for the spare-ribbon bundle, so it hangs tidy where the wind can read it.",
		"remind": "Sorrel tends the horizon streamers in Windgrass. A checked strap for the spare-ribbon bundle, whenever your road passes the streamer poles.",
		"target_line": "Otto's strap for my poles? Gladly. Ribbons, wind readings, and spares hanging kind — tell him the streamer lanterns glow thanks.",
		"done": "The strap holds the spare ribbons true in the warm dusk, counted twice and thanked both times. Otto oiled the buckles and left the station lamp warm home.",
		"material": "bark", "count": 2, "coins": 257,
	},
	"nessa_line_for_courier_station_thirteenth": {
		"giver": "windgrass-nessa", "target": "windgrass-otto",
		"after": "nessa_line_for_streamers",
		"name": "A Tower Line for the Courier Station",
		"ask": "Sorrel has her streamer line, so one length home-side: ask Otto at the courier station whether a sound tower line would serve for the spare-strap rail, so the checked straps hang untangled where couriers reach them kindly.",
		"remind": "Otto saddles the couriers in Windgrass. A tower line for the spare-strap rail, whenever your road passes the courier station.",
		"target_line": "Nessa's line for my rail? Gladly. Straps, saddles, and spares hanging kind — tell her the station lantern glows thanks.",
		"done": "The line holds true by the saddle bench in the evening glow, spare straps hanging in a neat kind row. Nessa minded the tower knots by lantern light and left the light steady.",
		"material": "wickthread", "count": 3, "coins": 258,
	},
	"ivo_note_for_signal_tower_thirteenth": {
		"giver": "windgrass-ivo", "target": "windgrass-nessa",
		"after": "ivo_note_for_courier_station",
		"name": "A Traveller's Note for the Signal Tower",
		"ask": "Otto has his bench note, so one note home-side: ask Nessa at the signal tower whether a traveller's thank-you note from my board may pin by the rope coils, so the tower reads what kindness looks like before the light goes up.",
		"remind": "Nessa keeps the signal tower ropes in Windgrass. A traveller's thank-you note by the rope coils, whenever your road passes under the tower.",
		"target_line": "Ivo's note for my coils? Gladly. Rope, pulley, patience, and gratitude pinned where cold fingers can read it. Tell him the tower lantern burns warm thanks.",
		"done": "The note pins soft by the rope coils in the tower lamplight, read once and smiled at twice. Ivo kept one corner of his board empty still, lamp lit for whoever arrives next.",
		"material": "feather", "count": 3, "coins": 259,
	},
	"mabel_tea_for_note_board_thirteenth": {
		"giver": "windgrass-mabel", "target": "windgrass-ivo",
		"after": "mabel_tea_for_signal_tower",
		"name": "Kettle Tea for the Note Board",
		"ask": "Nessa has her rope-hour tea, so one flask home-side: tell Ivo at the Eastern Waystation note board that kettle tea is his for the pinning hour, beside the empty corner, for cold fingers sorting notes twice.",
		"remind": "Ivo keeps the waystation note board in Windgrass. Kettle tea for the pinning hour, whenever your road passes the board's warm lamp.",
		"target_line": "Mabel's tea by my board again? Gladly. Notes, weather, chalk, and one warm flask, all kinder for it. Tell her the board lamp glows thanks.",
		"done": "The flask stands by the note board in the waystation lamplight, half shared with a traveller pinning thanks. Mabel put the kettle back on, warm for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 2, "coins": 260,
	},
	"sorrel_ribbon_for_kettle_thirteenth": {
		"giver": "windgrass-sorrel", "target": "windgrass-mabel",
		"after": "sorrel_ribbon_for_note_board_twelfth",
		"name": "A Horizon Ribbon for the Kettle Bench",
		"ask": "Ivo has his board ribbon, so one more home-side: tell Mabel at the Eastern Waystation kettle that a horizon ribbon is hers to tie by the bench, so whoever sits down tired is announced kindly by the wind.",
		"remind": "Mabel keeps the Eastern Waystation kettle in Windgrass. A horizon ribbon by the bench, whenever your road passes the waystation.",
		"target_line": "Sorrel's ribbon for my bench? Gladly. Kettle on, bench dry, ribbons kind — tell her the waystation lamp glows thanks over all three.",
		"done": "The ribbon turns slow circles by the bench in the evening lamplight, read by two travellers before dusk. Sorrel untangled the last streamer by lantern light and left the poles shining home.",
		"material": "mist", "count": 2, "coins": 261,
	},
}

## Fourteenth asks (wave 36): one more chain-gated errand
## per neighbour on ch5os_ask14_/ch5os_met14_/ch5os_done14_
## keys, home-side ring next offset (+2 plains / +1
## windgrass, wrapping past the giver's own door), none
## repeats the giver's thirteenth door, targets once.
const FOURTEENTH_QUESTS := {
	"poppy_supper_for_milestone_fourteenth": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_thirteenth",
		"name": "Camp Supper for the Milestone Mender",
		"ask": "Hollis has his lookout supper, so the home-side ring turns to its next offset: tell Marlowe at the lantern-road milestone that camp supper is his by the reading stone, soup first, chalk resting.",
		"remind": "Marlowe mends the milestone on the Great Plains. Camp supper by the reading stone, whenever your road passes the kind miles at dusk.",
		"target_line": "Poppy's supper for my milestone? Gladly. Kind miles, a warm bowl, and honest road both ways. Tell her the milestone lantern glows thanks.",
		"done": "Marlowe ate by the reading stone as the lamp came on, the kind miles quiet around him. Poppy left the camp lantern lit for whoever arrives hungry home.",
		"material": "stew", "count": 1, "coins": 262,
	},
	"hollis_weather_for_bridgehead_fourteenth": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_thirteenth",
		"name": "Tonight's Weather for the Bridgehead",
		"ask": "Marlowe has his clear-sky word, so one forecast home-side: tell Willa at the Open Sky bridgehead that tonight is clear for sweeping stones late, chalked honest from the lookout ladder.",
		"remind": "Willa keeps the Open Sky bridgehead. Word that tonight is clear for late sweeping, whenever you cross the quiet bridge.",
		"target_line": "Hollis sends clear skies for my bridgehead? Then the stones stay swept and the standard stays kind. Tell him the bridgehead lantern glows thanks.",
		"done": "The bridgehead stones were swept late under a clear sky exactly as chalked, lamp warm on the standard. Hollis kept the lookout lamp steady, and the owls kept their own counsel.",
		"material": "feather", "count": 3, "coins": 263,
	},
	"marlowe_kind_miles_for_camp_fourteenth": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_thirteenth",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "Willa has her bridgehead mile, so the count climbs home-side: tell Poppy at the fox camp that the milestone now reckons her supper bench among the kind miles, so tired travellers know where the soup rests warm.",
		"remind": "Poppy cooks at the fox camp on the Great Plains. Word that the milestone counts her bench a kind mile, whenever you pass the camp gate.",
		"target_line": "Marlowe counts my camp a kind mile? Then the soup stays warm and the bench stays kind. Tell him the camp lantern glows thanks.",
		"done": "Poppy chalked a small milestone beside the supper bench in the evening light, kind miles and warm soup agreeing. Marlowe left the stone's lamp warm for tired readers heading home.",
		"material": "mist", "count": 3, "coins": 264,
	},
	"willa_standard_for_lookout_fourteenth": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_thirteenth",
		"name": "A Small Standard for the Owl Lookout",
		"ask": "Poppy has her camp standard, so one standard home-side: ask Hollis at the owl lookout whether a small ally standard may tie by the ladder foot, so night travellers see a friendly colour before the weather slate.",
		"remind": "Hollis tends the owl lookout on the Great Plains. A small standard by the ladder foot, friendly colours first, whenever you pass under the lookout.",
		"target_line": "Willa's standard for my lookout? Gladly. Honest weather, a sound ladder, and a friendly colour over both. Tell her the lookout lantern glows thanks.",
		"done": "The standard stirs by the ladder foot in the dusk glow, above the weather slate and the warm lamp. Willa swept the bridgehead stones and left its lantern lit for the road home.",
		"material": "wickthread", "count": 3, "coins": 265,
	},
	"otto_strap_for_signal_tower_fourteenth": {
		"giver": "windgrass-otto", "target": "windgrass-nessa",
		"after": "otto_strap_for_streamers_thirteenth",
		"name": "A Checked Strap for the Signal Tower",
		"ask": "Sorrel has her streamer strap, so the Windgrass ring turns to its next offset: tell Nessa at the signal tower that a checked-twice strap is hers for the spare-rope coils, so they hang tidy where cold fingers reach them kindly.",
		"remind": "Nessa keeps the signal tower ropes in Windgrass. A checked strap for the spare-rope coils, whenever your road passes under the tower.",
		"target_line": "Otto's strap for my tower? Gladly. Rope, pulley, patience, and spares hanging kind — tell him the tower lantern burns warm thanks.",
		"done": "The strap holds the spare coils true in the warm dusk, counted twice and thanked both times. Otto oiled the buckles and left the station lamp warm home.",
		"material": "bark", "count": 2, "coins": 266,
	},
	"nessa_line_for_note_board_fourteenth": {
		"giver": "windgrass-nessa", "target": "windgrass-ivo",
		"after": "nessa_line_for_courier_station_thirteenth",
		"name": "A Tower Line for the Note Board",
		"ask": "Otto has his station line, so one length home-side: ask Ivo at the Eastern Waystation note board whether a sound tower line would serve for the spare-note string, so travellers' thanks hang untangled beside the empty corner.",
		"remind": "Ivo keeps the waystation note board in Windgrass. A tower line for the spare-note string, whenever your road passes the board's warm lamp.",
		"target_line": "Nessa's line for my board? Gladly. Notes, weather, chalk, and thanks hanging kind — tell her the board lamp glows thanks.",
		"done": "The line holds true by the note board in the evening glow, spare notes hanging in a neat kind row. Nessa minded the tower knots by lantern light and left the light steady.",
		"material": "wickthread", "count": 3, "coins": 267,
	},
	"ivo_note_for_kettle_fourteenth": {
		"giver": "windgrass-ivo", "target": "windgrass-mabel",
		"after": "ivo_note_for_signal_tower_thirteenth",
		"name": "A Traveller's Note for the Kettle Bench",
		"ask": "Nessa has her tower note, so one note home-side: ask Mabel at the Eastern Waystation kettle whether a traveller's thank-you note from my board may pin by the bench, so whoever sits down tired reads kindness before the tea.",
		"remind": "Mabel keeps the Eastern Waystation kettle in Windgrass. A traveller's thank-you note by the bench, whenever your road passes the waystation.",
		"target_line": "Ivo's note for my bench? Gladly. Kettle on, bench dry, gratitude pinned kind — tell him the waystation lamp glows thanks over all three.",
		"done": "The note pins soft by the kettle bench in the waystation lamplight, read once and smiled at twice. Ivo kept one corner of his board empty still, lamp lit for whoever arrives next.",
		"material": "feather", "count": 3, "coins": 268,
	},
	"mabel_tea_for_streamers_fourteenth": {
		"giver": "windgrass-mabel", "target": "windgrass-sorrel",
		"after": "mabel_tea_for_note_board_thirteenth",
		"name": "Kettle Tea for the Streamer Poles",
		"ask": "Ivo has his board tea, so one flask home-side: tell Sorrel at the horizon streamer poles that kettle tea is hers for the untangling hour, beside the spare ribbons, for cold fingers sorting wind twice.",
		"remind": "Sorrel tends the horizon streamers in Windgrass. Kettle tea for the untangling hour, whenever your road passes the streamer poles.",
		"target_line": "Mabel's tea by my poles? Gladly. Ribbons, wind readings, and one warm flask, all kinder for it. Tell her the streamer lanterns glow thanks.",
		"done": "The flask stands by the streamer poles in the evening lamplight, half shared with a traveller reading the wind. Mabel put the kettle back on, warm for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 2, "coins": 269,
	},
	"sorrel_ribbon_for_courier_station_fourteenth": {
		"giver": "windgrass-sorrel", "target": "windgrass-otto",
		"after": "sorrel_ribbon_for_kettle_thirteenth",
		"name": "A Horizon Ribbon for the Courier Station",
		"ask": "Mabel has her bench ribbon, so one more home-side: tell Otto at the courier station that a horizon ribbon is his to tie by the saddle bench, so whoever rides out early is announced kindly by the wind.",
		"remind": "Otto saddles the couriers in Windgrass. A horizon ribbon by the saddle bench, whenever your road passes the courier station.",
		"target_line": "Sorrel's ribbon for my station? Gladly. Straps checked, buckles oiled, ribbons kind — tell her the station lantern glows thanks over all three.",
		"done": "The ribbon turns slow circles by the saddle bench in the evening lamplight, read by two couriers before dusk. Sorrel untangled the last streamer by lantern light and left the poles shining home.",
		"material": "mist", "count": 2, "coins": 270,
	},
}

## Fifteenth asks (wave 37): one more chain-gated errand
## per neighbour on ch5os_ask15_/ch5os_met15_/ch5os_done15_
## keys, home-side ring next offset (+3 plains / +2
## windgrass, wrapping past the giver's own door), none
## repeats the giver's fourteenth door, targets once.
const FIFTEENTH_QUESTS := {
	"poppy_supper_for_bridgehead_fifteenth": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_fourteenth",
		"name": "Camp Supper for the Bridgehead",
		"ask": "Marlowe has his milestone supper, so the home-side ring turns to its next offset: tell Willa at the Open Sky bridgehead that camp supper is hers by the swept stones, soup first, standard resting.",
		"remind": "Willa keeps the Open Sky bridgehead. Camp supper by the swept stones, whenever your road crosses the quiet bridge at dusk.",
		"target_line": "Poppy's supper for my bridgehead? Gladly. Swept stones, a warm bowl, and honest road both ways. Tell her the bridgehead lantern glows thanks.",
		"done": "Willa ate by the bridgehead stones as the lamp came on, the standard quiet above her. Poppy left the camp lantern lit for whoever arrives hungry home.",
		"material": "stew", "count": 1, "coins": 271,
	},
	"hollis_weather_for_camp_fifteenth": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_fourteenth",
		"name": "Tonight's Weather for the Fox Camp",
		"ask": "Willa has her clear-sky word, so one forecast home-side: tell Poppy at the fox camp that tonight is clear for supper under the open sky, chalked honest from the lookout ladder.",
		"remind": "Poppy cooks at the fox camp on the Great Plains. Word that tonight is clear for supper outside, whenever you pass the camp gate.",
		"target_line": "Hollis sends clear skies for my camp? Then the benches go out and the soup stays warm. Tell him the camp lantern glows thanks.",
		"done": "Supper was eaten under a clear sky exactly as chalked, lamp warm on the bench. Hollis kept the lookout lamp steady, and the owls kept their own counsel.",
		"material": "feather", "count": 3, "coins": 272,
	},
	"marlowe_kind_miles_for_lookout_fifteenth": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_fourteenth",
		"name": "Kind Miles Chalked for the Owl Lookout",
		"ask": "Poppy has her camp mile, so the count climbs home-side: tell Hollis at the owl lookout that the milestone now reckons his ladder foot among the kind miles, so tired travellers know where the weather rests honest.",
		"remind": "Hollis tends the owl lookout on the Great Plains. Word that the milestone counts his ladder foot a kind mile, whenever you pass under the lookout.",
		"target_line": "Marlowe counts my lookout a kind mile? Then the slate stays honest and the ladder sound. Tell him the lookout lantern glows thanks.",
		"done": "Hollis chalked a small milestone beside the ladder foot in the evening light, kind miles and honest weather agreeing. Marlowe left the stone's lamp warm for tired readers heading home.",
		"material": "mist", "count": 3, "coins": 273,
	},
	"willa_standard_for_milestone_fifteenth": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_fourteenth",
		"name": "A Small Standard for the Milestone",
		"ask": "Hollis has his lookout standard, so one standard home-side: ask Marlowe at the lantern-road milestone whether a small ally standard may tie by the reading stone, so night travellers see a friendly colour before the chalk.",
		"remind": "Marlowe mends the milestone on the Great Plains. A small standard by the reading stone, friendly colours first, whenever you pass the kind miles.",
		"target_line": "Willa's standard for my milestone? Gladly. Kind miles, honest chalk, and a friendly colour over both. Tell her the milestone lantern glows thanks.",
		"done": "The standard stirs by the reading stone in the dusk glow, above the chalk and the warm lamp. Willa swept the bridgehead stones and left its lantern lit for the road home.",
		"material": "wickthread", "count": 3, "coins": 274,
	},
	"otto_strap_for_note_board_fifteenth": {
		"giver": "windgrass-otto", "target": "windgrass-ivo",
		"after": "otto_strap_for_signal_tower_fourteenth",
		"name": "A Checked Strap for the Note Board",
		"ask": "Nessa has her tower strap, so the Windgrass ring turns to its next offset: tell Ivo at the Eastern Waystation note board that a checked-twice strap is his for the spare-note bundle, so thanks hang tidy where cold fingers reach them kindly.",
		"remind": "Ivo keeps the waystation note board in Windgrass. A checked strap for the spare-note bundle, whenever your road passes the board's warm lamp.",
		"target_line": "Otto's strap for my board? Gladly. Notes, weather, chalk, and thanks hanging kind -- tell him the board lamp glows thanks.",
		"done": "The strap holds the spare notes true in the warm dusk, counted twice and thanked both times. Otto oiled the buckles and left the station lamp warm home.",
		"material": "bark", "count": 2, "coins": 275,
	},
	"nessa_line_for_kettle_fifteenth": {
		"giver": "windgrass-nessa", "target": "windgrass-mabel",
		"after": "nessa_line_for_note_board_fourteenth",
		"name": "A Tower Line for the Kettle Bench",
		"ask": "Ivo has his board line, so one length home-side: ask Mabel at the Eastern Waystation kettle whether a sound tower line would serve for the bench-side drying string, so travellers' gloves hang warm beside the steam.",
		"remind": "Mabel keeps the Eastern Waystation kettle in Windgrass. A tower line for the drying string, whenever your road passes the waystation.",
		"target_line": "Nessa's line for my bench? Gladly. Kettle on, bench dry, gloves warm -- tell her the waystation lamp glows thanks over all three.",
		"done": "The line holds true by the kettle bench in the evening glow, gloves steaming in a neat kind row. Nessa minded the tower knots by lantern light and left the light steady.",
		"material": "wickthread", "count": 3, "coins": 276,
	},
	"ivo_note_for_streamers_fifteenth": {
		"giver": "windgrass-ivo", "target": "windgrass-sorrel",
		"after": "ivo_note_for_kettle_fourteenth",
		"name": "A Traveller's Note for the Streamer Poles",
		"ask": "Mabel has her kettle note, so one note home-side: ask Sorrel at the horizon streamer poles whether a traveller's thank-you note from my board may pin by the spare ribbons, so whoever untangles tired reads kindness before the wind.",
		"remind": "Sorrel tends the horizon streamers in Windgrass. A traveller's thank-you note by the spare ribbons, whenever your road passes the streamer poles.",
		"target_line": "Ivo's note for my poles? Gladly. Ribbons, wind readings, and one kind note, all warmer for it. Tell him the streamer lanterns glow thanks.",
		"done": "The note pins soft by the streamer poles in the evening lamplight, read once and smiled at twice. Ivo kept one corner of his board empty still, lamp lit for whoever arrives next.",
		"material": "feather", "count": 3, "coins": 277,
	},
	"mabel_tea_for_courier_station_fifteenth": {
		"giver": "windgrass-mabel", "target": "windgrass-otto",
		"after": "mabel_tea_for_streamers_fourteenth",
		"name": "Kettle Tea for the Courier Station",
		"ask": "Sorrel has her streamer tea, so one flask home-side: tell Otto at the courier station that kettle tea is his for the saddle-bench hour, beside the checked straps, for cold fingers sorting buckles twice.",
		"remind": "Otto saddles the couriers in Windgrass. Kettle tea for the saddle-bench hour, whenever your road passes the courier station.",
		"target_line": "Mabel's tea by my bench? Gladly. Straps checked, buckles oiled, and one warm flask -- tell her the station lantern glows thanks over all three.",
		"done": "The flask stands by the saddle bench in the evening lamplight, half shared with a courier reading the wind. Mabel put the kettle back on, warm for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 2, "coins": 278,
	},
	"sorrel_ribbon_for_signal_tower_fifteenth": {
		"giver": "windgrass-sorrel", "target": "windgrass-nessa",
		"after": "sorrel_ribbon_for_courier_station_fourteenth",
		"name": "A Horizon Ribbon for the Signal Tower",
		"ask": "Otto has his station ribbon, so one more home-side: tell Nessa at the signal tower that a horizon ribbon is hers to tie by the spare-rope coils, so whoever climbs early is announced kindly by the wind.",
		"remind": "Nessa keeps the signal tower ropes in Windgrass. A horizon ribbon by the spare-rope coils, whenever your road passes under the tower.",
		"target_line": "Sorrel's ribbon for my tower? Gladly. Rope, pulley, patience, and ribbons kind -- tell her the tower lantern burns warm thanks.",
		"done": "The ribbon turns slow circles by the spare-rope coils in the evening lamplight, read by two climbers before dusk. Sorrel untangled the last streamer by lantern light and left the poles shining home.",
		"material": "mist", "count": 2, "coins": 279,
	},
}

## Sixteenth asks (wave 38): one more chain-gated errand
## per neighbour on ch5os_ask16_/ch5os_met16_/ch5os_done16_
## keys, home-side ring next offset (+1 plains / +3
## windgrass, wrapping past the giver's own door), none
## repeats the giver's fifteenth door, targets once.
const SIXTEENTH_QUESTS := {
	"poppy_supper_for_lookout_sixteenth": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_fifteenth",
		"name": "Camp Supper for the Owl Lookout",
		"ask": "The home-side ring turns to its next offset: tell Hollis at the owl lookout that camp supper is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Hollis keeps the owl lookout. Camp supper, whenever your road passes that way home under the open sky.",
		"target_line": "Poppy sends this for my lookout? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the owl lookout in the evening lamplight, thanked twice over before dusk. Poppy left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 280,
	},
	"hollis_weather_for_milestone_sixteenth": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_fifteenth",
		"name": "Tonight's Weather for the Milestone",
		"ask": "The home-side ring turns to its next offset: tell Marlowe at the lantern-road milestone that word that tonight is clear for chalking kind miles is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Marlowe keeps the lantern-road milestone. Word that tonight is clear for chalking kind miles, whenever your road passes that way home under the open sky.",
		"target_line": "Hollis sends this for my milestone? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the lantern-road milestone in the evening lamplight, thanked twice over before dusk. Hollis left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 281,
	},
	"marlowe_kind_miles_for_bridgehead_sixteenth": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_fifteenth",
		"name": "Kind Miles Chalked for the Bridgehead",
		"ask": "The home-side ring turns to its next offset: tell Willa at the Open Sky bridgehead that word that the milestone now reckons her bridgehead among the kind miles is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Willa keeps the Open Sky bridgehead. Word that the milestone now reckons her bridgehead among the kind miles, whenever your road passes that way home under the open sky.",
		"target_line": "Marlowe sends this for my bridgehead? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Open Sky bridgehead in the evening lamplight, thanked twice over before dusk. Marlowe left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 282,
	},
	"willa_standard_for_camp_sixteenth": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_fifteenth",
		"name": "A Small Standard for the Fox Camp",
		"ask": "The home-side ring turns to its next offset: tell Poppy at the fox camp that a small ally standard for the camp gate is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Poppy keeps the fox camp. A small ally standard for the camp gate, whenever your road passes that way home under the open sky.",
		"target_line": "Willa sends this for my camp? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the fox camp in the evening lamplight, thanked twice over before dusk. Willa left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 283,
	},
	"otto_strap_for_kettle_sixteenth": {
		"giver": "windgrass-otto", "target": "windgrass-mabel",
		"after": "otto_strap_for_note_board_fifteenth",
		"name": "A Checked Strap for the Kettle Bench",
		"ask": "The home-side ring turns to its next offset: tell Mabel at the Eastern Waystation kettle that a checked-twice strap for the bench-side bundle is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A checked-twice strap for the bench-side bundle, whenever your road passes that way home under the open sky.",
		"target_line": "Otto sends this for my kettle? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation kettle in the evening lamplight, thanked twice over before dusk. Otto left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 284,
	},
	"nessa_line_for_streamers_sixteenth": {
		"giver": "windgrass-nessa", "target": "windgrass-sorrel",
		"after": "nessa_line_for_kettle_fifteenth",
		"name": "A Tower Line for the Streamer Poles",
		"ask": "The home-side ring turns to its next offset: tell Sorrel at the horizon streamer poles that a sound tower line for the spare-ribbon string is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Sorrel keeps the horizon streamer poles. A sound tower line for the spare-ribbon string, whenever your road passes that way home under the open sky.",
		"target_line": "Nessa sends this for my poles? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the horizon streamer poles in the evening lamplight, thanked twice over before dusk. Nessa left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 285,
	},
	"ivo_note_for_courier_station_sixteenth": {
		"giver": "windgrass-ivo", "target": "windgrass-otto",
		"after": "ivo_note_for_streamers_fifteenth",
		"name": "A Traveller's Note for the Courier Station",
		"ask": "The home-side ring turns to its next offset: tell Otto at the courier station that a traveller's thank-you note for the saddle bench is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Otto keeps the courier station. A traveller's thank-you note for the saddle bench, whenever your road passes that way home under the open sky.",
		"target_line": "Ivo sends this for my station? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the courier station in the evening lamplight, thanked twice over before dusk. Ivo left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 286,
	},
	"mabel_tea_for_signal_tower_sixteenth": {
		"giver": "windgrass-mabel", "target": "windgrass-nessa",
		"after": "mabel_tea_for_courier_station_fifteenth",
		"name": "Kettle Tea for the Signal Tower",
		"ask": "The home-side ring turns to its next offset: tell Nessa at the signal tower that kettle tea for the tower-climb hour is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Nessa keeps the signal tower. Kettle tea for the tower-climb hour, whenever your road passes that way home under the open sky.",
		"target_line": "Mabel sends this for my tower? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the signal tower in the evening lamplight, thanked twice over before dusk. Mabel left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 287,
	},
	"sorrel_ribbon_for_note_board_sixteenth": {
		"giver": "windgrass-sorrel", "target": "windgrass-ivo",
		"after": "sorrel_ribbon_for_signal_tower_fifteenth",
		"name": "A Horizon Ribbon for the Note Board",
		"ask": "The home-side ring turns to its next offset: tell Ivo at the Eastern Waystation note board that a horizon ribbon for the note board corner is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Ivo keeps the Eastern Waystation note board. A horizon ribbon for the note board corner, whenever your road passes that way home under the open sky.",
		"target_line": "Sorrel sends this for my board? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation note board in the evening lamplight, thanked twice over before dusk. Sorrel left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 288,
	},
}

## Seventeenth asks (wave 39): one more chain-gated errand
## per neighbour on ch5os_ask17_/ch5os_met17_/ch5os_done17_
## keys, home-side ring next offset (+2 plains / +4
## windgrass, wrapping past the giver's own door), none
## repeats the giver's sixteenth door, targets once.
const SEVENTEENTH_QUESTS := {
	"poppy_supper_for_milestone_seventeenth": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_sixteenth",
		"name": "Camp Supper for the Milestone Mender",
		"ask": "The home-side ring turns to its next offset once more: tell Marlowe at the lantern-road milestone that camp supper by the reading stone is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Marlowe keeps the lantern-road milestone. Camp supper by the reading stone, whenever your road passes that way home under the open sky.",
		"target_line": "Poppy sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the lantern-road milestone in the evening lamplight, thanked twice over before dusk. Poppy left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 289,
	},
	"hollis_weather_for_bridgehead_seventeenth": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_sixteenth",
		"name": "Tonight's Weather for the Bridgehead",
		"ask": "The home-side ring turns to its next offset once more: tell Willa at the Open Sky bridgehead that word that tonight is clear for sweeping stones late is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Willa keeps the Open Sky bridgehead. Word that tonight is clear for sweeping stones late, whenever your road passes that way home under the open sky.",
		"target_line": "Hollis sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Open Sky bridgehead in the evening lamplight, thanked twice over before dusk. Hollis left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 290,
	},
	"marlowe_kind_miles_for_camp_seventeenth": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_sixteenth",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "The home-side ring turns to its next offset once more: tell Poppy at the fox camp that word that the milestone now reckons her supper bench among the kind miles is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Poppy keeps the fox camp. Word that the milestone now reckons her supper bench among the kind miles, whenever your road passes that way home under the open sky.",
		"target_line": "Marlowe sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the fox camp in the evening lamplight, thanked twice over before dusk. Marlowe left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 291,
	},
	"willa_standard_for_lookout_seventeenth": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_sixteenth",
		"name": "A Small Standard for the Owl Lookout",
		"ask": "The home-side ring turns to its next offset once more: tell Hollis at the owl lookout that a small ally standard for the ladder foot is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Hollis keeps the owl lookout. A small ally standard for the ladder foot, whenever your road passes that way home under the open sky.",
		"target_line": "Willa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the owl lookout in the evening lamplight, thanked twice over before dusk. Willa left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 292,
	},
	"otto_strap_for_streamers_seventeenth": {
		"giver": "windgrass-otto", "target": "windgrass-sorrel",
		"after": "otto_strap_for_kettle_sixteenth",
		"name": "A Checked Strap for the Streamer Poles",
		"ask": "The home-side ring turns to its next offset once more: tell Sorrel at the horizon streamer poles that a checked-twice strap for the spare-ribbon bundle is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Sorrel keeps the horizon streamer poles. A checked-twice strap for the spare-ribbon bundle, whenever your road passes that way home under the open sky.",
		"target_line": "Otto sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the horizon streamer poles in the evening lamplight, thanked twice over before dusk. Otto left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 293,
	},
	"nessa_line_for_courier_station_seventeenth": {
		"giver": "windgrass-nessa", "target": "windgrass-otto",
		"after": "nessa_line_for_streamers_sixteenth",
		"name": "A Tower Line for the Courier Station",
		"ask": "The home-side ring turns to its next offset once more: tell Otto at the courier station that a sound tower line for the saddle-bench coils is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Otto keeps the courier station. A sound tower line for the saddle-bench coils, whenever your road passes that way home under the open sky.",
		"target_line": "Nessa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the courier station in the evening lamplight, thanked twice over before dusk. Nessa left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 294,
	},
	"ivo_note_for_signal_tower_seventeenth": {
		"giver": "windgrass-ivo", "target": "windgrass-nessa",
		"after": "ivo_note_for_courier_station_sixteenth",
		"name": "A Traveller's Note for the Signal Tower",
		"ask": "The home-side ring turns to its next offset once more: tell Nessa at the signal tower that a traveller's thank-you note for the tower-climb hour is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Nessa keeps the signal tower. A traveller's thank-you note for the tower-climb hour, whenever your road passes that way home under the open sky.",
		"target_line": "Ivo sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the signal tower in the evening lamplight, thanked twice over before dusk. Ivo left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 295,
	},
	"mabel_tea_for_note_board_seventeenth": {
		"giver": "windgrass-mabel", "target": "windgrass-ivo",
		"after": "mabel_tea_for_signal_tower_sixteenth",
		"name": "Kettle Tea for the Note Board",
		"ask": "The home-side ring turns to its next offset once more: tell Ivo at the Eastern Waystation note board that kettle tea for the note-board hour is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Ivo keeps the Eastern Waystation note board. Kettle tea for the note-board hour, whenever your road passes that way home under the open sky.",
		"target_line": "Mabel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation note board in the evening lamplight, thanked twice over before dusk. Mabel left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 296,
	},
	"sorrel_ribbon_for_kettle_seventeenth": {
		"giver": "windgrass-sorrel", "target": "windgrass-mabel",
		"after": "sorrel_ribbon_for_note_board_sixteenth",
		"name": "A Horizon Ribbon for the Kettle Bench",
		"ask": "The home-side ring turns to its next offset once more: tell Mabel at the Eastern Waystation kettle that a horizon ribbon for the kettle bench corner is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A horizon ribbon for the kettle bench corner, whenever your road passes that way home under the open sky.",
		"target_line": "Sorrel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation kettle in the evening lamplight, thanked twice over before dusk. Sorrel left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 297,
	},
}

## Eighteenth asks (wave 40): one more chain-gated errand
## per neighbour on ch5os_ask18_/ch5os_met18_/ch5os_done18_
## keys, home-side ring next offset (+3 plains / +1
## windgrass, wrapping past the giver's own door), none
## repeats the giver's seventeenth door, targets once.
const EIGHTEENTH_QUESTS := {
	"poppy_supper_for_bridgehead_eighteenth": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_seventeenth",
		"name": "Camp Supper for the Bridgehead Keeper",
		"ask": "The home-side ring turns to its next offset once more: tell Willa at the Open Sky bridgehead that camp supper by the reading stone is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Willa keeps the Open Sky bridgehead. Camp supper by the reading stone, whenever your road passes that way home under the open sky.",
		"target_line": "Poppy sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Open Sky bridgehead in the evening lamplight, thanked twice over before dusk. Poppy left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 298,
	},
	"hollis_weather_for_camp_eighteenth": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_seventeenth",
		"name": "Tonight's Weather for the Fox Camp",
		"ask": "The home-side ring turns to its next offset once more: tell Poppy at the fox camp that word that tonight is clear for sweeping stones late is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Poppy keeps the fox camp. Word that tonight is clear for sweeping stones late, whenever your road passes that way home under the open sky.",
		"target_line": "Hollis sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the fox camp in the evening lamplight, thanked twice over before dusk. Hollis left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 299,
	},
	"marlowe_kind_miles_for_lookout_eighteenth": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_seventeenth",
		"name": "Kind Miles Chalked for the Owl Lookout",
		"ask": "The home-side ring turns to its next offset once more: tell Hollis at the owl lookout that word that the milestone now reckons his lookout ladder among the kind miles is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Hollis keeps the owl lookout. Word that the milestone now reckons the lookout ladder among the kind miles, whenever your road passes that way home under the open sky.",
		"target_line": "Marlowe sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the owl lookout in the evening lamplight, thanked twice over before dusk. Marlowe left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 300,
	},
	"willa_standard_for_milestone_eighteenth": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_seventeenth",
		"name": "A Small Standard for the Milestone",
		"ask": "The home-side ring turns to its next offset once more: tell Marlowe at the lantern-road milestone that a small ally standard for the milestone foot is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Marlowe keeps the lantern-road milestone. A small ally standard for the milestone foot, whenever your road passes that way home under the open sky.",
		"target_line": "Willa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the lantern-road milestone in the evening lamplight, thanked twice over before dusk. Willa left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 301,
	},
	"otto_strap_for_signal_tower_eighteenth": {
		"giver": "windgrass-otto", "target": "windgrass-nessa",
		"after": "otto_strap_for_streamers_seventeenth",
		"name": "A Checked Strap for the Signal Tower",
		"ask": "The home-side ring turns to its next offset once more: tell Nessa at the signal tower that a checked-twice strap for the tower-climb coils is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Nessa keeps the signal tower. A checked-twice strap for the tower-climb coils, whenever your road passes that way home under the open sky.",
		"target_line": "Otto sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the signal tower in the evening lamplight, thanked twice over before dusk. Otto left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 302,
	},
	"nessa_line_for_note_board_eighteenth": {
		"giver": "windgrass-nessa", "target": "windgrass-ivo",
		"after": "nessa_line_for_courier_station_seventeenth",
		"name": "A Tower Line for the Note Board",
		"ask": "The home-side ring turns to its next offset once more: tell Ivo at the Eastern Waystation note board that a sound tower line for the note-board pegs is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Ivo keeps the Eastern Waystation note board. A sound tower line for the note-board pegs, whenever your road passes that way home under the open sky.",
		"target_line": "Nessa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation note board in the evening lamplight, thanked twice over before dusk. Nessa left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 303,
	},
	"ivo_note_for_kettle_eighteenth": {
		"giver": "windgrass-ivo", "target": "windgrass-mabel",
		"after": "ivo_note_for_signal_tower_seventeenth",
		"name": "A Traveller's Note for the Kettle Bench",
		"ask": "The home-side ring turns to its next offset once more: tell Mabel at the Eastern Waystation kettle that a traveller's thank-you note for the kettle hour is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A traveller's thank-you note for the kettle hour, whenever your road passes that way home under the open sky.",
		"target_line": "Ivo sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation kettle in the evening lamplight, thanked twice over before dusk. Ivo left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 304,
	},
	"mabel_tea_for_streamers_eighteenth": {
		"giver": "windgrass-mabel", "target": "windgrass-sorrel",
		"after": "mabel_tea_for_note_board_seventeenth",
		"name": "Kettle Tea for the Streamer Poles",
		"ask": "The home-side ring turns to its next offset once more: tell Sorrel at the horizon streamer poles that kettle tea for the streamer-mending hour is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Sorrel keeps the horizon streamer poles. Kettle tea for the streamer-mending hour, whenever your road passes that way home under the open sky.",
		"target_line": "Mabel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the horizon streamer poles in the evening lamplight, thanked twice over before dusk. Mabel left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 305,
	},
	"sorrel_ribbon_for_courier_station_eighteenth": {
		"giver": "windgrass-sorrel", "target": "windgrass-otto",
		"after": "sorrel_ribbon_for_kettle_seventeenth",
		"name": "A Horizon Ribbon for the Courier Station",
		"ask": "The home-side ring turns to its next offset once more: tell Otto at the courier station that a horizon ribbon for the saddle-bench corner is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Otto keeps the courier station. A horizon ribbon for the saddle-bench corner, whenever your road passes that way home under the open sky.",
		"target_line": "Sorrel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the courier station in the evening lamplight, thanked twice over before dusk. Sorrel left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 306,
	},
}

## Nineteenth asks (wave 41): one more chain-gated errand
## per neighbour on ch5os_ask19_/ch5os_met19_/ch5os_done19_
## keys, home-side ring next offset (+1 plains / +2
## windgrass, wrapping past the giver's own door), none
## repeats the giver's eighteenth door, targets once.
const NINETEENTH_QUESTS := {
	"poppy_supper_for_lookout_nineteenth": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_eighteenth",
		"name": "Camp Supper for the Owl Lookout",
		"ask": "The home-side ring turns to its next offset once more: tell Hollis at the owl lookout that a warm camp supper parcel for the foot of the lookout ladder is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Hollis keeps the owl lookout. A warm camp supper parcel for the foot of the lookout ladder, whenever your road passes that way home under the open sky.",
		"target_line": "Poppy sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the owl lookout in the evening lamplight, thanked twice over before dusk. Poppy left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 307,
	},
	"hollis_weather_for_milestone_nineteenth": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_eighteenth",
		"name": "Tonight's Weather for the Milestone",
		"ask": "The home-side ring turns to its next offset once more: tell Marlowe at the lantern-road milestone that word that tonight stays clear and kind for stone-readers on the lantern road is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Marlowe keeps the lantern-road milestone. Word that tonight stays clear and kind for stone-readers on the lantern road, whenever your road passes that way home under the open sky.",
		"target_line": "Hollis sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the lantern-road milestone in the evening lamplight, thanked twice over before dusk. Hollis left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 308,
	},
	"marlowe_kind_miles_for_bridgehead_nineteenth": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_eighteenth",
		"name": "Kind Miles Chalked for the Bridgehead",
		"ask": "The home-side ring turns to its next offset once more: tell Willa at the Open Sky bridgehead that word that the milestone now reckons her swept bridgehead stones among the kind miles is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Willa keeps the Open Sky bridgehead. Word that the milestone now reckons her swept bridgehead stones among the kind miles, whenever your road passes that way home under the open sky.",
		"target_line": "Marlowe sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Open Sky bridgehead in the evening lamplight, thanked twice over before dusk. Marlowe left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 309,
	},
	"willa_standard_for_camp_nineteenth": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_eighteenth",
		"name": "A Small Standard for the Fox Camp",
		"ask": "The home-side ring turns to its next offset once more: tell Poppy at the fox camp that a small ally standard for the reading-stone corner of the camp is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Poppy keeps the fox camp. A small ally standard for the reading-stone corner of the camp, whenever your road passes that way home under the open sky.",
		"target_line": "Willa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the fox camp in the evening lamplight, thanked twice over before dusk. Willa left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 310,
	},
	"otto_strap_for_note_board_nineteenth": {
		"giver": "windgrass-otto", "target": "windgrass-ivo",
		"after": "otto_strap_for_signal_tower_eighteenth",
		"name": "A Checked Strap for the Note Board",
		"ask": "The home-side ring turns to its next offset once more: tell Ivo at the Eastern Waystation note board that a checked-twice strap for the note-board cover on windy nights is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Ivo keeps the Eastern Waystation note board. A checked-twice strap for the note-board cover on windy nights, whenever your road passes that way home under the open sky.",
		"target_line": "Otto sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation note board in the evening lamplight, thanked twice over before dusk. Otto left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 311,
	},
	"nessa_line_for_kettle_nineteenth": {
		"giver": "windgrass-nessa", "target": "windgrass-mabel",
		"after": "nessa_line_for_note_board_eighteenth",
		"name": "A Tower Line for the Kettle Bench",
		"ask": "The home-side ring turns to its next offset once more: tell Mabel at the Eastern Waystation kettle that a sound tower line for hanging the kettle cloths where they dry warm is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A sound tower line for hanging the kettle cloths where they dry warm, whenever your road passes that way home under the open sky.",
		"target_line": "Nessa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation kettle in the evening lamplight, thanked twice over before dusk. Nessa left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 312,
	},
	"ivo_note_for_streamers_nineteenth": {
		"giver": "windgrass-ivo", "target": "windgrass-sorrel",
		"after": "ivo_note_for_kettle_eighteenth",
		"name": "A Traveller's Note for the Streamer Poles",
		"ask": "The home-side ring turns to its next offset once more: tell Sorrel at the horizon streamer poles that a traveller's thank-you note for the ribbons that showed the kind wind home is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Sorrel keeps the horizon streamer poles. A traveller's thank-you note for the ribbons that showed the kind wind home, whenever your road passes that way home under the open sky.",
		"target_line": "Ivo sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the horizon streamer poles in the evening lamplight, thanked twice over before dusk. Ivo left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 313,
	},
	"mabel_tea_for_courier_station_nineteenth": {
		"giver": "windgrass-mabel", "target": "windgrass-otto",
		"after": "mabel_tea_for_streamers_eighteenth",
		"name": "Kettle Tea for the Courier Station",
		"ask": "The home-side ring turns to its next offset once more: tell Otto at the courier station that kettle tea for the saddle-bench hour when the couriers come in is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Otto keeps the courier station. Kettle tea for the saddle-bench hour when the couriers come in, whenever your road passes that way home under the open sky.",
		"target_line": "Mabel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the courier station in the evening lamplight, thanked twice over before dusk. Mabel left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 314,
	},
	"sorrel_ribbon_for_signal_tower_nineteenth": {
		"giver": "windgrass-sorrel", "target": "windgrass-nessa",
		"after": "sorrel_ribbon_for_courier_station_eighteenth",
		"name": "A Horizon Ribbon for the Signal Tower",
		"ask": "The home-side ring turns to its next offset once more: tell Nessa at the signal tower that a horizon ribbon for the tower rail where the light goes up steady is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Nessa keeps the signal tower. A horizon ribbon for the tower rail where the light goes up steady, whenever your road passes that way home under the open sky.",
		"target_line": "Sorrel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the signal tower in the evening lamplight, thanked twice over before dusk. Sorrel left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 315,
	},
}

## Twentieth asks (wave 42): one more chain-gated errand
## per neighbour on ch5os_ask20_/ch5os_met20_/ch5os_done20_
## keys, home-side ring next offset (+2 plains / +3
## windgrass, wrapping past the giver's own door), none
## repeats the giver's nineteenth door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const TWENTIETH_QUESTS := {
	"poppy_supper_for_milestone_twentieth": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_nineteenth",
		"name": "Camp Supper for the Milestone",
		"ask": "The home-side ring turns to its next offset once more: tell Marlowe at the lantern-road milestone that a warm camp supper parcel for whoever reads the stone at dusk is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Marlowe keeps the lantern-road milestone. A warm camp supper parcel for whoever reads the stone at dusk, whenever your road passes that way home under the open sky.",
		"target_line": "Poppy sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the lantern-road milestone in the evening lamplight, thanked twice over before dusk. Poppy left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 316,
	},
	"hollis_weather_for_bridgehead_twentieth": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_nineteenth",
		"name": "Tonight's Weather for the Bridgehead",
		"ask": "The home-side ring turns to its next offset once more: tell Willa at the Open Sky bridgehead that word that tonight stays clear and kind for the bridgehead watch is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Willa keeps the Open Sky bridgehead. Word that tonight stays clear and kind for the bridgehead watch, whenever your road passes that way home under the open sky.",
		"target_line": "Hollis sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Open Sky bridgehead in the evening lamplight, thanked twice over before dusk. Hollis left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 317,
	},
	"marlowe_kind_miles_for_camp_twentieth": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_nineteenth",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "The home-side ring turns to its next offset once more: tell Poppy at the fox camp that word that the milestone now reckons her campfire among the kind miles is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Poppy keeps the fox camp. Word that the milestone now reckons her campfire among the kind miles, whenever your road passes that way home under the open sky.",
		"target_line": "Marlowe sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the fox camp in the evening lamplight, thanked twice over before dusk. Marlowe left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 318,
	},
	"willa_standard_for_lookout_twentieth": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_nineteenth",
		"name": "A Small Standard for the Owl Lookout",
		"ask": "The home-side ring turns to its next offset once more: tell Hollis at the owl lookout that a small ally standard for the foot of the lookout ladder is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Hollis keeps the owl lookout. A small ally standard for the foot of the lookout ladder, whenever your road passes that way home under the open sky.",
		"target_line": "Willa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the owl lookout in the evening lamplight, thanked twice over before dusk. Willa left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 319,
	},
	"otto_strap_for_kettle_twentieth": {
		"giver": "windgrass-otto", "target": "windgrass-mabel",
		"after": "otto_strap_for_note_board_nineteenth",
		"name": "A Checked Strap for the Kettle Bench",
		"ask": "The home-side ring turns to its next offset once more: tell Mabel at the Eastern Waystation kettle that a checked-twice strap for the kettle bench cover on windy nights is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A checked-twice strap for the kettle bench cover on windy nights, whenever your road passes that way home under the open sky.",
		"target_line": "Otto sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation kettle in the evening lamplight, thanked twice over before dusk. Otto left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 320,
	},
	"nessa_line_for_streamers_twentieth": {
		"giver": "windgrass-nessa", "target": "windgrass-sorrel",
		"after": "nessa_line_for_kettle_nineteenth",
		"name": "A Tower Line for the Streamer Poles",
		"ask": "The home-side ring turns to its next offset once more: tell Sorrel at the horizon streamer poles that a sound tower line for the streamer pole that leans in a gale is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Sorrel keeps the horizon streamer poles. A sound tower line for the streamer pole that leans in a gale, whenever your road passes that way home under the open sky.",
		"target_line": "Nessa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the horizon streamer poles in the evening lamplight, thanked twice over before dusk. Nessa left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 321,
	},
	"ivo_note_for_courier_station_twentieth": {
		"giver": "windgrass-ivo", "target": "windgrass-otto",
		"after": "ivo_note_for_streamers_nineteenth",
		"name": "A Traveller's Note for the Courier Station",
		"ask": "The home-side ring turns to its next offset once more: tell Otto at the courier station that a traveller's thank-you note for the saddle bench and its patient keeper is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Otto keeps the courier station. A traveller's thank-you note for the saddle bench and its patient keeper, whenever your road passes that way home under the open sky.",
		"target_line": "Ivo sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the courier station in the evening lamplight, thanked twice over before dusk. Ivo left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 322,
	},
	"mabel_tea_for_signal_tower_twentieth": {
		"giver": "windgrass-mabel", "target": "windgrass-nessa",
		"after": "mabel_tea_for_courier_station_nineteenth",
		"name": "Kettle Tea for the Signal Tower",
		"ask": "The home-side ring turns to its next offset once more: tell Nessa at the signal tower that kettle tea for the tower foot when the light goes up steady is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Nessa keeps the signal tower. Kettle tea for the tower foot when the light goes up steady, whenever your road passes that way home under the open sky.",
		"target_line": "Mabel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the signal tower in the evening lamplight, thanked twice over before dusk. Mabel left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 323,
	},
	"sorrel_ribbon_for_note_board_twentieth": {
		"giver": "windgrass-sorrel", "target": "windgrass-ivo",
		"after": "sorrel_ribbon_for_signal_tower_nineteenth",
		"name": "A Horizon Ribbon for the Note Board",
		"ask": "The home-side ring turns to its next offset once more: tell Ivo at the Eastern Waystation note board that a horizon ribbon for the note board corner kept empty for arrivals is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Ivo keeps the Eastern Waystation note board. A horizon ribbon for the note board corner kept empty for arrivals, whenever your road passes that way home under the open sky.",
		"target_line": "Sorrel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation note board in the evening lamplight, thanked twice over before dusk. Sorrel left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 324,
	},
}

## Twenty-first asks (wave 43): one more chain-gated errand
## per neighbour on ch5os_ask21_/ch5os_met21_/ch5os_done21_
## keys, home-side ring next offset (+3 plains / +4
## windgrass, wrapping past the giver's own door), none
## repeats the giver's twentieth door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const TWENTY_FIRST_QUESTS := {
	"poppy_supper_for_bridgehead_twenty_first": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_twentieth",
		"name": "Camp Supper for the Bridgehead",
		"ask": "The home-side ring turns to its next offset once more: tell Willa at the Open Sky bridgehead that a warm camp supper parcel for the watch that keeps the bridgehead stones swept is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Willa keeps the Open Sky bridgehead. A warm camp supper parcel for the watch that keeps the bridgehead stones swept, whenever your road passes that way home under the open sky.",
		"target_line": "Poppy sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Open Sky bridgehead in the evening lamplight, thanked twice over before dusk. Poppy left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 325,
	},
	"hollis_weather_for_camp_twenty_first": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_twentieth",
		"name": "Tonight's Weather for the Fox Camp",
		"ask": "The home-side ring turns to its next offset once more: tell Poppy at the fox camp that word that tonight stays clear and kind over the fox camp reading stone is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Poppy keeps the fox camp. Word that tonight stays clear and kind over the fox camp reading stone, whenever your road passes that way home under the open sky.",
		"target_line": "Hollis sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the fox camp in the evening lamplight, thanked twice over before dusk. Hollis left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 326,
	},
	"marlowe_kind_miles_for_lookout_twenty_first": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_twentieth",
		"name": "Kind Miles Chalked for the Owl Lookout",
		"ask": "The home-side ring turns to its next offset once more: tell Hollis at the owl lookout that word that the milestone now reckons his lookout lamp among the kind miles is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Hollis keeps the owl lookout. Word that the milestone now reckons his lookout lamp among the kind miles, whenever your road passes that way home under the open sky.",
		"target_line": "Marlowe sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the owl lookout in the evening lamplight, thanked twice over before dusk. Marlowe left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 327,
	},
	"willa_standard_for_milestone_twenty_first": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_twentieth",
		"name": "A Small Standard for the Milestone",
		"ask": "The home-side ring turns to its next offset once more: tell Marlowe at the lantern-road milestone that a small ally standard for the milestone lamp post where travellers rest is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Marlowe keeps the lantern-road milestone. A small ally standard for the milestone lamp post where travellers rest, whenever your road passes that way home under the open sky.",
		"target_line": "Willa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the lantern-road milestone in the evening lamplight, thanked twice over before dusk. Willa left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 328,
	},
	"otto_strap_for_streamers_twenty_first": {
		"giver": "windgrass-otto", "target": "windgrass-sorrel",
		"after": "otto_strap_for_kettle_twentieth",
		"name": "A Checked Strap for the Streamer Poles",
		"ask": "The home-side ring turns to its next offset once more: tell Sorrel at the horizon streamer poles that a checked-twice strap for the streamer-mending basket by the poles is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Sorrel keeps the horizon streamer poles. A checked-twice strap for the streamer-mending basket by the poles, whenever your road passes that way home under the open sky.",
		"target_line": "Otto sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the horizon streamer poles in the evening lamplight, thanked twice over before dusk. Otto left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 329,
	},
	"nessa_line_for_courier_station_twenty_first": {
		"giver": "windgrass-nessa", "target": "windgrass-otto",
		"after": "nessa_line_for_streamers_twentieth",
		"name": "A Tower Line for the Courier Station",
		"ask": "The home-side ring turns to its next offset once more: tell Otto at the courier station that a sound tower line for the courier station parcel shelf on windy nights is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Otto keeps the courier station. A sound tower line for the courier station parcel shelf on windy nights, whenever your road passes that way home under the open sky.",
		"target_line": "Nessa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the courier station in the evening lamplight, thanked twice over before dusk. Nessa left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 330,
	},
	"ivo_note_for_signal_tower_twenty_first": {
		"giver": "windgrass-ivo", "target": "windgrass-nessa",
		"after": "ivo_note_for_courier_station_twentieth",
		"name": "A Traveller's Note for the Signal Tower",
		"ask": "The home-side ring turns to its next offset once more: tell Nessa at the signal tower that a traveller's thank-you note for the light that answered kindly from the tower is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Nessa keeps the signal tower. A traveller's thank-you note for the light that answered kindly from the tower, whenever your road passes that way home under the open sky.",
		"target_line": "Ivo sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the signal tower in the evening lamplight, thanked twice over before dusk. Ivo left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 331,
	},
	"mabel_tea_for_note_board_twenty_first": {
		"giver": "windgrass-mabel", "target": "windgrass-ivo",
		"after": "mabel_tea_for_signal_tower_twentieth",
		"name": "Kettle Tea for the Note Board",
		"ask": "The home-side ring turns to its next offset once more: tell Ivo at the Eastern Waystation note board that kettle tea for the note-board hour when new arrivals read their names is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Ivo keeps the Eastern Waystation note board. Kettle tea for the note-board hour when new arrivals read their names, whenever your road passes that way home under the open sky.",
		"target_line": "Mabel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation note board in the evening lamplight, thanked twice over before dusk. Mabel left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 332,
	},
	"sorrel_ribbon_for_kettle_twenty_first": {
		"giver": "windgrass-sorrel", "target": "windgrass-mabel",
		"after": "sorrel_ribbon_for_note_board_twentieth",
		"name": "A Horizon Ribbon for the Kettle Bench",
		"ask": "The home-side ring turns to its next offset once more: tell Mabel at the Eastern Waystation kettle that a horizon ribbon for the kettle bench rail where cups wait warm is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A horizon ribbon for the kettle bench rail where cups wait warm, whenever your road passes that way home under the open sky.",
		"target_line": "Sorrel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation kettle in the evening lamplight, thanked twice over before dusk. Sorrel left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 333,
	},
}

## Twenty-second asks (wave 44): one more chain-gated errand
## per neighbour on ch5os_ask22_/ch5os_met22_/ch5os_done22_
## keys, home-side ring next offset (+1 plains / +1
## windgrass, wrapping past the giver's own door), none
## repeats the giver's twenty-first door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const TWENTY_SECOND_QUESTS := {
	"poppy_supper_for_lookout_twenty_second": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_twenty_first",
		"name": "Camp Supper for the Lookout Watch",
		"ask": "The home-side ring turns to its next offset once more: tell Hollis at the owl lookout that a warm camp supper parcel for the lookout watch's late hour, when the ladder creaks and the slate is done is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Hollis keeps the owl lookout. A warm camp supper parcel for the lookout watch's late hour, when the ladder creaks and the slate is done, whenever your road passes that way home under the open sky.",
		"target_line": "Poppy sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the owl lookout in the evening lamplight, thanked twice over before dusk. Poppy left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 334,
	},
	"hollis_weather_for_milestone_twenty_second": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_twenty_first",
		"name": "Clear Weather for the Milestone Readers",
		"ask": "The home-side ring turns to its next offset once more: tell Marlowe at the lantern-road milestone that word that tonight stays clear and kind for stone-readers who rest a while at the milestone lamp is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Marlowe keeps the lantern-road milestone. Word that tonight stays clear and kind for stone-readers who rest a while at the milestone lamp, whenever your road passes that way home under the open sky.",
		"target_line": "Hollis sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the lantern-road milestone in the evening lamplight, thanked twice over before dusk. Hollis left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 335,
	},
	"marlowe_kind_miles_for_bridgehead_twenty_second": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_twenty_first",
		"name": "Kind Miles Chalked for the Bridgehead Stones",
		"ask": "The home-side ring turns to its next offset once more: tell Willa at the Open Sky bridgehead that word that the milestone now reckons her swept bridgehead stones and steady standards among the kind miles is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Willa keeps the Open Sky bridgehead. Word that the milestone now reckons her swept bridgehead stones and steady standards among the kind miles, whenever your road passes that way home under the open sky.",
		"target_line": "Marlowe sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Open Sky bridgehead in the evening lamplight, thanked twice over before dusk. Marlowe left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 336,
	},
	"willa_standard_for_camp_twenty_second": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_twenty_first",
		"name": "A Small Standard for the Camp Reading Stone",
		"ask": "The home-side ring turns to its next offset once more: tell Poppy at the fox camp that a small ally standard for the camp reading-stone corner, where travellers sit before the soup is ready is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Poppy keeps the fox camp. A small ally standard for the camp reading-stone corner, where travellers sit before the soup is ready, whenever your road passes that way home under the open sky.",
		"target_line": "Willa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the fox camp in the evening lamplight, thanked twice over before dusk. Willa left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 337,
	},
	"otto_strap_for_signal_tower_twenty_second": {
		"giver": "windgrass-otto", "target": "windgrass-nessa",
		"after": "otto_strap_for_streamers_twenty_first",
		"name": "A Checked Strap for the Signal Tower",
		"ask": "The home-side ring turns to its next offset once more: tell Nessa at the signal tower that a checked-twice strap for the tower foot bench, where the ropekeeper rests between the light going up is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Nessa keeps the signal tower. A checked-twice strap for the tower foot bench, where the ropekeeper rests between the light going up, whenever your road passes that way home under the open sky.",
		"target_line": "Otto sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the signal tower in the evening lamplight, thanked twice over before dusk. Otto left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 338,
	},
	"nessa_line_for_note_board_twenty_second": {
		"giver": "windgrass-nessa", "target": "windgrass-ivo",
		"after": "nessa_line_for_courier_station_twenty_first",
		"name": "A Tower Line for the Note Board",
		"ask": "The home-side ring turns to its next offset once more: tell Ivo at the Eastern Waystation note board that a sound tower line for the note-board cover, so pinned notes stay dry when the wind gets playful is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Ivo keeps the Eastern Waystation note board. A sound tower line for the note-board cover, so pinned notes stay dry when the wind gets playful, whenever your road passes that way home under the open sky.",
		"target_line": "Nessa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation note board in the evening lamplight, thanked twice over before dusk. Nessa left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 339,
	},
	"ivo_note_for_kettle_twenty_second": {
		"giver": "windgrass-ivo", "target": "windgrass-mabel",
		"after": "ivo_note_for_signal_tower_twenty_first",
		"name": "A Traveller's Note for the Kettle Bench",
		"ask": "The home-side ring turns to its next offset once more: tell Mabel at the Eastern Waystation kettle that a traveller's thank-you note for the kettle bench, from someone who arrived tired and left warmed through is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A traveller's thank-you note for the kettle bench, from someone who arrived tired and left warmed through, whenever your road passes that way home under the open sky.",
		"target_line": "Ivo sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation kettle in the evening lamplight, thanked twice over before dusk. Ivo left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 340,
	},
	"mabel_tea_for_streamers_twenty_second": {
		"giver": "windgrass-mabel", "target": "windgrass-sorrel",
		"after": "mabel_tea_for_note_board_twenty_first",
		"name": "Kettle Tea for the Streamer Poles",
		"ask": "The home-side ring turns to its next offset once more: tell Sorrel at the horizon streamer poles that kettle tea for the streamer-mending hour, when ribbons are untangled and the wind is read kindly is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Sorrel keeps the horizon streamer poles. Kettle tea for the streamer-mending hour, when ribbons are untangled and the wind is read kindly, whenever your road passes that way home under the open sky.",
		"target_line": "Mabel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the horizon streamer poles in the evening lamplight, thanked twice over before dusk. Mabel left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 341,
	},
	"sorrel_ribbon_for_courier_station_twenty_second": {
		"giver": "windgrass-sorrel", "target": "windgrass-otto",
		"after": "sorrel_ribbon_for_kettle_twenty_first",
		"name": "A Horizon Ribbon for the Courier Station",
		"ask": "The home-side ring turns to its next offset once more: tell Otto at the courier station that a horizon ribbon for the courier station door, so riders see the kind wind before they saddle up is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Otto keeps the courier station. A horizon ribbon for the courier station door, so riders see the kind wind before they saddle up, whenever your road passes that way home under the open sky.",
		"target_line": "Sorrel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the courier station in the evening lamplight, thanked twice over before dusk. Sorrel left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 342,
	},
}

## Twenty-third asks (wave 45): one more chain-gated errand
## per neighbour on ch5os_ask23_/ch5os_met23_/ch5os_done23_
## keys, home-side ring next offset (+2 plains / +2
## windgrass, wrapping past the giver's own door), none
## repeats the giver's twenty-second door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const TWENTY_THIRD_QUESTS := {
	"poppy_supper_for_milestone_twenty_third": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_twenty_second",
		"name": "Camp Supper for the Milestone Readers",
		"ask": "The home-side ring turns to its next offset once more: tell Marlowe at the lantern-road milestone that a warm camp supper parcel for the milestone readers who pause longest, counting kind miles before the road home is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Marlowe keeps the lantern-road milestone. A warm camp supper parcel for the milestone readers who pause longest, counting kind miles before the road home, whenever your road passes that way home under the open sky.",
		"target_line": "Poppy sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the lantern-road milestone in the evening lamplight, thanked twice over before dusk. Poppy left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 343,
	},
	"hollis_weather_for_bridgehead_twenty_third": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_twenty_second",
		"name": "Clear Weather for the Bridgehead Watch",
		"ask": "The home-side ring turns to its next offset once more: tell Willa at the Open Sky bridgehead that word that tonight stays clear and kind over the bridgehead stones and the standards she keeps swept is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Willa keeps the Open Sky bridgehead. Word that tonight stays clear and kind over the bridgehead stones and the standards she keeps swept, whenever your road passes that way home under the open sky.",
		"target_line": "Hollis sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Open Sky bridgehead in the evening lamplight, thanked twice over before dusk. Hollis left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 344,
	},
	"marlowe_kind_miles_for_camp_twenty_third": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_twenty_second",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "The home-side ring turns to its next offset once more: tell Poppy at the fox camp that word that the milestone now reckons her fox camp soup pot among the kind miles every traveller carries home is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Poppy keeps the fox camp. Word that the milestone now reckons her fox camp soup pot among the kind miles every traveller carries home, whenever your road passes that way home under the open sky.",
		"target_line": "Marlowe sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the fox camp in the evening lamplight, thanked twice over before dusk. Marlowe left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 345,
	},
	"willa_standard_for_lookout_twenty_third": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_twenty_second",
		"name": "A Small Standard for the Owl Lookout",
		"ask": "The home-side ring turns to its next offset once more: tell Hollis at the owl lookout that a small ally standard for the lookout ladder foot, where the weather slate rests between readings is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Hollis keeps the owl lookout. A small ally standard for the lookout ladder foot, where the weather slate rests between readings, whenever your road passes that way home under the open sky.",
		"target_line": "Willa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the owl lookout in the evening lamplight, thanked twice over before dusk. Willa left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 346,
	},
	"otto_strap_for_note_board_twenty_third": {
		"giver": "windgrass-otto", "target": "windgrass-ivo",
		"after": "otto_strap_for_signal_tower_twenty_second",
		"name": "A Checked Strap for the Note Board",
		"ask": "The home-side ring turns to its next offset once more: tell Ivo at the Eastern Waystation note board that a checked-twice strap for the note-board cover roll, so spare notes stay bundled dry through playful weather is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Ivo keeps the Eastern Waystation note board. A checked-twice strap for the note-board cover roll, so spare notes stay bundled dry through playful weather, whenever your road passes that way home under the open sky.",
		"target_line": "Otto sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation note board in the evening lamplight, thanked twice over before dusk. Otto left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 347,
	},
	"nessa_line_for_kettle_twenty_third": {
		"giver": "windgrass-nessa", "target": "windgrass-mabel",
		"after": "nessa_line_for_note_board_twenty_second",
		"name": "A Tower Line for the Kettle Bench",
		"ask": "The home-side ring turns to its next offset once more: tell Mabel at the Eastern Waystation kettle that a sound tower line for the kettle bench awning, so shade holds steady over the cups on bright afternoons is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A sound tower line for the kettle bench awning, so shade holds steady over the cups on bright afternoons, whenever your road passes that way home under the open sky.",
		"target_line": "Nessa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation kettle in the evening lamplight, thanked twice over before dusk. Nessa left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 348,
	},
	"ivo_note_for_streamers_twenty_third": {
		"giver": "windgrass-ivo", "target": "windgrass-sorrel",
		"after": "ivo_note_for_kettle_twenty_second",
		"name": "A Traveller's Note for the Streamer Poles",
		"ask": "The home-side ring turns to its next offset once more: tell Sorrel at the horizon streamer poles that a traveller's thank-you note for the streamer poles, from someone who read the kind wind and found the road is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Sorrel keeps the horizon streamer poles. A traveller's thank-you note for the streamer poles, from someone who read the kind wind and found the road, whenever your road passes that way home under the open sky.",
		"target_line": "Ivo sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the horizon streamer poles in the evening lamplight, thanked twice over before dusk. Ivo left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 349,
	},
	"mabel_tea_for_courier_station_twenty_third": {
		"giver": "windgrass-mabel", "target": "windgrass-otto",
		"after": "mabel_tea_for_streamers_twenty_second",
		"name": "Kettle Tea for the Courier Station",
		"ask": "The home-side ring turns to its next offset once more: tell Otto at the courier station that kettle tea for the courier station saddling hour, when straps are checked twice and riders warm their hands is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Otto keeps the courier station. Kettle tea for the courier station saddling hour, when straps are checked twice and riders warm their hands, whenever your road passes that way home under the open sky.",
		"target_line": "Mabel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the courier station in the evening lamplight, thanked twice over before dusk. Mabel left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 350,
	},
	"sorrel_ribbon_for_signal_tower_twenty_third": {
		"giver": "windgrass-sorrel", "target": "windgrass-nessa",
		"after": "sorrel_ribbon_for_courier_station_twenty_second",
		"name": "A Horizon Ribbon for the Signal Tower",
		"ask": "The home-side ring turns to its next offset once more: tell Nessa at the signal tower that a horizon ribbon for the signal tower foot rail, so the ropekeeper sees the kind wind before the light goes up is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Nessa keeps the signal tower. A horizon ribbon for the signal tower foot rail, so the ropekeeper sees the kind wind before the light goes up, whenever your road passes that way home under the open sky.",
		"target_line": "Sorrel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the signal tower in the evening lamplight, thanked twice over before dusk. Sorrel left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 351,
	},
}

## Twenty-fourth asks (wave 46): one more chain-gated errand
## per neighbour on ch5os_ask24_/ch5os_met24_/ch5os_done24_
## keys, home-side ring next offset (+3 plains / +3
## windgrass, wrapping past the giver's own door), none
## repeats the giver's twenty-third door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const TWENTY_FOURTH_QUESTS := {
	"poppy_supper_for_bridgehead_twenty_fourth": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_twenty_third",
		"name": "Camp Supper for the Bridgehead Watch",
		"ask": "The home-side ring turns to its next offset once more: tell Willa at the Open Sky bridgehead that a warm camp supper parcel for the bridgehead watch who sweep the standards before the road wakes is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Willa keeps the Open Sky bridgehead. A warm camp supper parcel for the bridgehead watch who sweep the standards before the road wakes, whenever your road passes that way home under the open sky.",
		"target_line": "Poppy sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Open Sky bridgehead in the evening lamplight, thanked twice over before dusk. Poppy left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 352,
	},
	"hollis_weather_for_camp_twenty_fourth": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_twenty_third",
		"name": "Clear Weather for the Fox Camp",
		"ask": "The home-side ring turns to its next offset once more: tell Poppy at the fox camp that word that tonight stays clear and kind over the fox camp soup pot and the tents pitched round it is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Poppy keeps the fox camp. Word that tonight stays clear and kind over the fox camp soup pot and the tents pitched round it, whenever your road passes that way home under the open sky.",
		"target_line": "Hollis sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the fox camp in the evening lamplight, thanked twice over before dusk. Hollis left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 353,
	},
	"marlowe_kind_miles_for_lookout_twenty_fourth": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_twenty_third",
		"name": "Kind Miles Chalked for the Owl Lookout",
		"ask": "The home-side ring turns to its next offset once more: tell Hollis at the owl lookout that word that the milestone now reckons the owl lookout ladder among the kind miles every traveller carries home is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Hollis keeps the owl lookout. Word that the milestone now reckons the owl lookout ladder among the kind miles every traveller carries home, whenever your road passes that way home under the open sky.",
		"target_line": "Marlowe sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the owl lookout in the evening lamplight, thanked twice over before dusk. Marlowe left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 354,
	},
	"willa_standard_for_milestone_twenty_fourth": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_twenty_third",
		"name": "A Small Standard for the Milestone",
		"ask": "The home-side ring turns to its next offset once more: tell Marlowe at the lantern-road milestone that a small ally standard for the milestone foot, where readers pause longest before the road home is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Marlowe keeps the lantern-road milestone. A small ally standard for the milestone foot, where readers pause longest before the road home, whenever your road passes that way home under the open sky.",
		"target_line": "Willa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the lantern-road milestone in the evening lamplight, thanked twice over before dusk. Willa left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 355,
	},
	"otto_strap_for_kettle_twenty_fourth": {
		"giver": "windgrass-otto", "target": "windgrass-mabel",
		"after": "otto_strap_for_note_board_twenty_third",
		"name": "A Checked Strap for the Kettle Bench",
		"ask": "The home-side ring turns to its next offset once more: tell Mabel at the Eastern Waystation kettle that a checked-twice strap for the kettle bench awning roll, so the shade cloth stays bundled dry through playful weather is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A checked-twice strap for the kettle bench awning roll, so the shade cloth stays bundled dry through playful weather, whenever your road passes that way home under the open sky.",
		"target_line": "Otto sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation kettle in the evening lamplight, thanked twice over before dusk. Otto left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 356,
	},
	"nessa_line_for_streamers_twenty_fourth": {
		"giver": "windgrass-nessa", "target": "windgrass-sorrel",
		"after": "nessa_line_for_kettle_twenty_third",
		"name": "A Tower Line for the Streamer Poles",
		"ask": "The home-side ring turns to its next offset once more: tell Sorrel at the horizon streamer poles that a sound tower line for the streamer pole foot rail, so the ribbons hold steady when the kind wind freshens is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Sorrel keeps the horizon streamer poles. A sound tower line for the streamer pole foot rail, so the ribbons hold steady when the kind wind freshens, whenever your road passes that way home under the open sky.",
		"target_line": "Nessa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the horizon streamer poles in the evening lamplight, thanked twice over before dusk. Nessa left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 357,
	},
	"ivo_note_for_courier_station_twenty_fourth": {
		"giver": "windgrass-ivo", "target": "windgrass-otto",
		"after": "ivo_note_for_streamers_twenty_third",
		"name": "A Traveller's Note for the Courier Station",
		"ask": "The home-side ring turns to its next offset once more: tell Otto at the courier station that a traveller's thank-you note for the courier station door, from someone whose straps were checked twice and held is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Otto keeps the courier station. A traveller's thank-you note for the courier station door, from someone whose straps were checked twice and held, whenever your road passes that way home under the open sky.",
		"target_line": "Ivo sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the courier station in the evening lamplight, thanked twice over before dusk. Ivo left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 358,
	},
	"mabel_tea_for_signal_tower_twenty_fourth": {
		"giver": "windgrass-mabel", "target": "windgrass-nessa",
		"after": "mabel_tea_for_courier_station_twenty_third",
		"name": "Kettle Tea for the Signal Tower",
		"ask": "The home-side ring turns to its next offset once more: tell Nessa at the signal tower that kettle tea for the signal tower ropekeeper's hour, when the light goes up and hands want warming is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Nessa keeps the signal tower. Kettle tea for the signal tower ropekeeper's hour, when the light goes up and hands want warming, whenever your road passes that way home under the open sky.",
		"target_line": "Mabel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the signal tower in the evening lamplight, thanked twice over before dusk. Mabel left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 359,
	},
	"sorrel_ribbon_for_note_board_twenty_fourth": {
		"giver": "windgrass-sorrel", "target": "windgrass-ivo",
		"after": "sorrel_ribbon_for_signal_tower_twenty_third",
		"name": "A Horizon Ribbon for the Note Board",
		"ask": "The home-side ring turns to its next offset once more: tell Ivo at the Eastern Waystation note board that a horizon ribbon for the note-board cover roll, so spare notes are easy to find by lamplight is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Ivo keeps the Eastern Waystation note board. A horizon ribbon for the note-board cover roll, so spare notes are easy to find by lamplight, whenever your road passes that way home under the open sky.",
		"target_line": "Sorrel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation note board in the evening lamplight, thanked twice over before dusk. Sorrel left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 360,
	},
}

## Twenty-fifth asks (wave 47): one more chain-gated errand
## per neighbour on ch5os_ask25_/ch5os_met25_/ch5os_done25_
## keys, home-side ring next offset (+1 plains / +4
## windgrass, wrapping past the giver's own door), none
## repeats the giver's twenty-fourth door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const TWENTY_FIFTH_QUESTS := {
	"poppy_supper_for_lookout_twenty_fifth": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_twenty_fourth",
		"name": "Camp Supper for the Owl Lookout",
		"ask": "The home-side ring turns to its next offset once more: tell Hollis at the owl lookout that a warm camp supper parcel for the owl lookout shelf, so the night watch eats kindly between sky checks is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Hollis keeps the owl lookout. A warm camp supper parcel for the owl lookout shelf, so the night watch eats kindly between sky checks, whenever your road passes that way home under the open sky.",
		"target_line": "Poppy sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the owl lookout in the evening lamplight, thanked twice over before dusk. Poppy left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 361,
	},
	"hollis_weather_for_milestone_twenty_fifth": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_twenty_fourth",
		"name": "Clear Weather for the Milestone",
		"ask": "The home-side ring turns to its next offset once more: tell Marlowe at the lantern-road milestone that word that tonight stays clear and kind over the lantern-road milestone and every reader who pauses there is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Marlowe keeps the lantern-road milestone. Word that tonight stays clear and kind over the lantern-road milestone and every reader who pauses there, whenever your road passes that way home under the open sky.",
		"target_line": "Hollis sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the lantern-road milestone in the evening lamplight, thanked twice over before dusk. Hollis left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 362,
	},
	"marlowe_kind_miles_for_bridgehead_twenty_fifth": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_twenty_fourth",
		"name": "Kind Miles Chalked for the Bridgehead",
		"ask": "The home-side ring turns to its next offset once more: tell Willa at the Open Sky bridgehead that word that the milestone now reckons the Open Sky bridgehead among the kind miles every traveller carries home is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Willa keeps the Open Sky bridgehead. Word that the milestone now reckons the Open Sky bridgehead among the kind miles every traveller carries home, whenever your road passes that way home under the open sky.",
		"target_line": "Marlowe sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Open Sky bridgehead in the evening lamplight, thanked twice over before dusk. Marlowe left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 363,
	},
	"willa_standard_for_camp_twenty_fifth": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_twenty_fourth",
		"name": "A Small Standard for the Fox Camp",
		"ask": "The home-side ring turns to its next offset once more: tell Poppy at the fox camp that a small ally standard for the fox camp soup-pot circle, where guests gather warmest before the road home is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Poppy keeps the fox camp. A small ally standard for the fox camp soup-pot circle, where guests gather warmest before the road home, whenever your road passes that way home under the open sky.",
		"target_line": "Willa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the fox camp in the evening lamplight, thanked twice over before dusk. Willa left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 364,
	},
	"otto_strap_for_streamers_twenty_fifth": {
		"giver": "windgrass-otto", "target": "windgrass-sorrel",
		"after": "otto_strap_for_kettle_twenty_fourth",
		"name": "A Checked Strap for the Streamer Poles",
		"ask": "The home-side ring turns to its next offset once more: tell Sorrel at the horizon streamer poles that a checked-twice strap for the streamer pole spare-ribbon bundle, so the bright lengths stay bundled dry through playful weather is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Sorrel keeps the horizon streamer poles. A checked-twice strap for the streamer pole spare-ribbon bundle, so the bright lengths stay bundled dry through playful weather, whenever your road passes that way home under the open sky.",
		"target_line": "Otto sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the horizon streamer poles in the evening lamplight, thanked twice over before dusk. Otto left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 365,
	},
	"nessa_line_for_courier_station_twenty_fifth": {
		"giver": "windgrass-nessa", "target": "windgrass-otto",
		"after": "nessa_line_for_streamers_twenty_fourth",
		"name": "A Tower Line for the Courier Station",
		"ask": "The home-side ring turns to its next offset once more: tell Otto at the courier station that a sound tower line for the courier station awning rail, so the shade cloth holds steady when the kind wind freshens is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Otto keeps the courier station. A sound tower line for the courier station awning rail, so the shade cloth holds steady when the kind wind freshens, whenever your road passes that way home under the open sky.",
		"target_line": "Nessa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the courier station in the evening lamplight, thanked twice over before dusk. Nessa left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 366,
	},
	"ivo_note_for_signal_tower_twenty_fifth": {
		"giver": "windgrass-ivo", "target": "windgrass-nessa",
		"after": "ivo_note_for_courier_station_twenty_fourth",
		"name": "A Traveller's Note for the Signal Tower",
		"ask": "The home-side ring turns to its next offset once more: tell Nessa at the signal tower that a traveller's thank-you note for the signal tower door, from someone who followed the light up and found the road kind is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Nessa keeps the signal tower. A traveller's thank-you note for the signal tower door, from someone who followed the light up and found the road kind, whenever your road passes that way home under the open sky.",
		"target_line": "Ivo sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the signal tower in the evening lamplight, thanked twice over before dusk. Ivo left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 367,
	},
	"mabel_tea_for_note_board_twenty_fifth": {
		"giver": "windgrass-mabel", "target": "windgrass-ivo",
		"after": "mabel_tea_for_signal_tower_twenty_fourth",
		"name": "Kettle Tea for the Note Board",
		"ask": "The home-side ring turns to its next offset once more: tell Ivo at the Eastern Waystation note board that kettle tea for the note-board keeper's hour, when the last notes are pinned and hands want warming is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Ivo keeps the Eastern Waystation note board. Kettle tea for the note-board keeper's hour, when the last notes are pinned and hands want warming, whenever your road passes that way home under the open sky.",
		"target_line": "Mabel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation note board in the evening lamplight, thanked twice over before dusk. Mabel left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 368,
	},
	"sorrel_ribbon_for_kettle_twenty_fifth": {
		"giver": "windgrass-sorrel", "target": "windgrass-mabel",
		"after": "sorrel_ribbon_for_note_board_twenty_fourth",
		"name": "A Horizon Ribbon for the Kettle Bench",
		"ask": "The home-side ring turns to its next offset once more: tell Mabel at the Eastern Waystation kettle that a horizon ribbon for the kettle bench cover roll, so spare cloths are easy to find by lamplight is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A horizon ribbon for the kettle bench cover roll, so spare cloths are easy to find by lamplight, whenever your road passes that way home under the open sky.",
		"target_line": "Sorrel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation kettle in the evening lamplight, thanked twice over before dusk. Sorrel left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 369,
	},
}

## Twenty-sixth asks (wave 48): one more chain-gated errand
## per neighbour on ch5os_ask26_/ch5os_met26_/ch5os_done26_
## keys, home-side ring next offset (+2 plains / +1
## windgrass, wrapping past the giver's own door), none
## repeats the giver's twenty-fifth door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const TWENTY_SIXTH_QUESTS := {
	"poppy_supper_for_milestone_twenty_sixth": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_twenty_fifth",
		"name": "Camp Supper for the Milestone Readers",
		"ask": "The home-side ring turns to its next offset once more: tell Marlowe at the lantern-road milestone that a warm camp supper parcel for the milestone readers who pause longest, counting kind miles before the road home is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Marlowe keeps the lantern-road milestone. A warm camp supper parcel for the milestone readers who pause longest, counting kind miles before the road home, whenever your road passes that way home under the open sky.",
		"target_line": "Poppy sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the lantern-road milestone in the evening lamplight, thanked twice over before dusk. Poppy left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 370,
	},
	"hollis_weather_for_bridgehead_twenty_sixth": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_twenty_fifth",
		"name": "Clear Weather for the Bridgehead Watch",
		"ask": "The home-side ring turns to its next offset once more: tell Willa at the Open Sky bridgehead that word that tonight stays clear and kind over the bridgehead stones and the standards she keeps swept is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Willa keeps the Open Sky bridgehead. Word that tonight stays clear and kind over the bridgehead stones and the standards she keeps swept, whenever your road passes that way home under the open sky.",
		"target_line": "Hollis sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Open Sky bridgehead in the evening lamplight, thanked twice over before dusk. Hollis left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 371,
	},
	"marlowe_kind_miles_for_camp_twenty_sixth": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_twenty_fifth",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "The home-side ring turns to its next offset once more: tell Poppy at the fox camp that word that the milestone now reckons her fox camp soup pot among the kind miles every traveller carries home is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Poppy keeps the fox camp. Word that the milestone now reckons her fox camp soup pot among the kind miles every traveller carries home, whenever your road passes that way home under the open sky.",
		"target_line": "Marlowe sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the fox camp in the evening lamplight, thanked twice over before dusk. Marlowe left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 372,
	},
	"willa_standard_for_lookout_twenty_sixth": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_twenty_fifth",
		"name": "A Small Standard for the Owl Lookout",
		"ask": "The home-side ring turns to its next offset once more: tell Hollis at the owl lookout that a small ally standard for the lookout ladder foot, where the weather slate rests between readings is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Hollis keeps the owl lookout. A small ally standard for the lookout ladder foot, where the weather slate rests between readings, whenever your road passes that way home under the open sky.",
		"target_line": "Willa sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the owl lookout in the evening lamplight, thanked twice over before dusk. Willa left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 373,
	},
	"otto_strap_for_signal_tower_twenty_sixth": {
		"giver": "windgrass-otto", "target": "windgrass-nessa",
		"after": "otto_strap_for_streamers_twenty_fifth",
		"name": "A Checked Strap for the Signal Tower",
		"ask": "The home-side ring turns to its next offset once more: tell Nessa at the signal tower that a checked-twice strap for the signal tower spare-rope bundle, so the sound lengths stay bundled dry through playful weather is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Nessa keeps the signal tower. A checked-twice strap for the signal tower spare-rope bundle, so the sound lengths stay bundled dry through playful weather, whenever your road passes that way home under the open sky.",
		"target_line": "Otto sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the signal tower in the evening lamplight, thanked twice over before dusk. Otto left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 374,
	},
	"nessa_line_for_note_board_twenty_sixth": {
		"giver": "windgrass-nessa", "target": "windgrass-ivo",
		"after": "nessa_line_for_courier_station_twenty_fifth",
		"name": "A Tower Line for the Note Board",
		"ask": "The home-side ring turns to its next offset once more: tell Ivo at the Eastern Waystation note board that a sound tower line for the note-board cover roll, so spare notes stay bundled dry through playful weather is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Ivo keeps the Eastern Waystation note board. A sound tower line for the note-board cover roll, so spare notes stay bundled dry through playful weather, whenever your road passes that way home under the open sky.",
		"target_line": "Nessa sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation note board in the evening lamplight, thanked twice over before dusk. Nessa left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 375,
	},
	"ivo_note_for_kettle_twenty_sixth": {
		"giver": "windgrass-ivo", "target": "windgrass-mabel",
		"after": "ivo_note_for_signal_tower_twenty_fifth",
		"name": "A Traveller's Note for the Kettle Bench",
		"ask": "The home-side ring turns to its next offset once more: tell Mabel at the Eastern Waystation kettle that a traveller's thank-you note for the kettle bench, from someone who warmed their hands and found the road kind is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A traveller's thank-you note for the kettle bench, from someone who warmed their hands and found the road kind, whenever your road passes that way home under the open sky.",
		"target_line": "Ivo sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation kettle in the evening lamplight, thanked twice over before dusk. Ivo left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 376,
	},
	"mabel_tea_for_streamers_twenty_sixth": {
		"giver": "windgrass-mabel", "target": "windgrass-sorrel",
		"after": "mabel_tea_for_note_board_twenty_fifth",
		"name": "Kettle Tea for the Streamer Poles",
		"ask": "The home-side ring turns to its next offset once more: tell Sorrel at the horizon streamer poles that kettle tea for the streamer tender's hour, when the ribbons are untangled and hands want warming is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Sorrel keeps the horizon streamer poles. Kettle tea for the streamer tender's hour, when the ribbons are untangled and hands want warming, whenever your road passes that way home under the open sky.",
		"target_line": "Mabel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the horizon streamer poles in the evening lamplight, thanked twice over before dusk. Mabel left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 377,
	},
	"sorrel_ribbon_for_courier_station_twenty_sixth": {
		"giver": "windgrass-sorrel", "target": "windgrass-otto",
		"after": "sorrel_ribbon_for_kettle_twenty_fifth",
		"name": "A Horizon Ribbon for the Courier Station",
		"ask": "The home-side ring turns to its next offset once more: tell Otto at the courier station that a horizon ribbon for the courier station door rail, so riders see the kind wind before they saddle up is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Otto keeps the courier station. A horizon ribbon for the courier station door rail, so riders see the kind wind before they saddle up, whenever your road passes that way home under the open sky.",
		"target_line": "Sorrel sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the courier station in the evening lamplight, thanked twice over before dusk. Sorrel left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 378,
	},
}

## Twenty-seventh asks (wave 49): one more chain-gated errand
## per neighbour on ch5os_ask27_/ch5os_met27_/ch5os_done27_
## keys, home-side ring next offset (+3 plains / +2
## windgrass, wrapping past the giver's own door), none
## repeats the giver's twenty-sixth door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const TWENTY_SEVENTH_QUESTS := {
	"poppy_supper_for_bridgehead_twenty_seventh": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_twenty_sixth",
		"name": "Camp Supper for the Bridgehead Watch",
		"ask": "The home-side ring turns to its next offset once more: tell Willa at the Open Sky bridgehead that a warm camp supper parcel for the bridgehead watch who sweep the stones before dusk, so the evening shift eats kind is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Willa keeps the Open Sky bridgehead. A warm camp supper parcel for the bridgehead watch who sweep the stones before dusk, so the evening shift eats kind, whenever your road passes that way home under the open sky.",
		"target_line": "Poppy sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Open Sky bridgehead in the evening lamplight, thanked twice over before dusk. Poppy left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 379,
	},
	"hollis_weather_for_camp_twenty_seventh": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_twenty_sixth",
		"name": "Clear Weather for the Fox Camp",
		"ask": "The home-side ring turns to its next offset once more: tell Poppy at the fox camp that word that tonight stays clear and kind over the fox camp soup pot and the tents she keeps welcoming is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Poppy keeps the fox camp. Word that tonight stays clear and kind over the fox camp soup pot and the tents she keeps welcoming, whenever your road passes that way home under the open sky.",
		"target_line": "Hollis sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the fox camp in the evening lamplight, thanked twice over before dusk. Hollis left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 380,
	},
	"marlowe_kind_miles_for_lookout_twenty_seventh": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_twenty_sixth",
		"name": "Kind Miles Chalked for the Owl Lookout",
		"ask": "The home-side ring turns to its next offset once more: tell Hollis at the owl lookout that word that the milestone now reckons the owl lookout ladder among the kind miles every traveller carries home is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Hollis keeps the owl lookout. Word that the milestone now reckons the owl lookout ladder among the kind miles every traveller carries home, whenever your road passes that way home under the open sky.",
		"target_line": "Marlowe sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the owl lookout in the evening lamplight, thanked twice over before dusk. Marlowe left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 381,
	},
	"willa_standard_for_milestone_twenty_seventh": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_twenty_sixth",
		"name": "A Small Standard for the Milestone",
		"ask": "The home-side ring turns to its next offset once more: tell Marlowe at the lantern-road milestone that a small ally standard for the milestone foot, where the readers pause and the road remembers kindly is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Marlowe keeps the lantern-road milestone. A small ally standard for the milestone foot, where the readers pause and the road remembers kindly, whenever your road passes that way home under the open sky.",
		"target_line": "Willa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the lantern-road milestone in the evening lamplight, thanked twice over before dusk. Willa left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 382,
	},
	"otto_strap_for_note_board_twenty_seventh": {
		"giver": "windgrass-otto", "target": "windgrass-ivo",
		"after": "otto_strap_for_signal_tower_twenty_sixth",
		"name": "A Checked Strap for the Note Board",
		"ask": "The home-side ring turns to its next offset once more: tell Ivo at the Eastern Waystation note board that a checked-twice strap for the note-board cover roll, so spare notes stay bundled dry through playful weather is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Ivo keeps the Eastern Waystation note board. A checked-twice strap for the note-board cover roll, so spare notes stay bundled dry through playful weather, whenever your road passes that way home under the open sky.",
		"target_line": "Otto sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation note board in the evening lamplight, thanked twice over before dusk. Otto left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 383,
	},
	"nessa_line_for_kettle_twenty_seventh": {
		"giver": "windgrass-nessa", "target": "windgrass-mabel",
		"after": "nessa_line_for_note_board_twenty_sixth",
		"name": "A Tower Line for the Kettle Bench",
		"ask": "The home-side ring turns to its next offset once more: tell Mabel at the Eastern Waystation kettle that a sound tower line for the kettle bench cover roll, so spare cloths stay bundled dry through playful weather is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A sound tower line for the kettle bench cover roll, so spare cloths stay bundled dry through playful weather, whenever your road passes that way home under the open sky.",
		"target_line": "Nessa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation kettle in the evening lamplight, thanked twice over before dusk. Nessa left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 384,
	},
	"ivo_note_for_streamers_twenty_seventh": {
		"giver": "windgrass-ivo", "target": "windgrass-sorrel",
		"after": "ivo_note_for_kettle_twenty_sixth",
		"name": "A Traveller's Note for the Streamer Poles",
		"ask": "The home-side ring turns to its next offset once more: tell Sorrel at the horizon streamer poles that a traveller's thank-you note for the streamer tender, from someone who read the ribbons and found the road kind is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Sorrel keeps the horizon streamer poles. A traveller's thank-you note for the streamer tender, from someone who read the ribbons and found the road kind, whenever your road passes that way home under the open sky.",
		"target_line": "Ivo sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the horizon streamer poles in the evening lamplight, thanked twice over before dusk. Ivo left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 385,
	},
	"mabel_tea_for_courier_station_twenty_seventh": {
		"giver": "windgrass-mabel", "target": "windgrass-otto",
		"after": "mabel_tea_for_streamers_twenty_sixth",
		"name": "Kettle Tea for the Courier Station",
		"ask": "The home-side ring turns to its next offset once more: tell Otto at the courier station that kettle tea for the courier station hour, when the riders come in and hands want warming is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Otto keeps the courier station. Kettle tea for the courier station hour, when the riders come in and hands want warming, whenever your road passes that way home under the open sky.",
		"target_line": "Mabel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the courier station in the evening lamplight, thanked twice over before dusk. Mabel left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 386,
	},
	"sorrel_ribbon_for_signal_tower_twenty_seventh": {
		"giver": "windgrass-sorrel", "target": "windgrass-nessa",
		"after": "sorrel_ribbon_for_courier_station_twenty_sixth",
		"name": "A Horizon Ribbon for the Signal Tower",
		"ask": "The home-side ring turns to its next offset once more: tell Nessa at the signal tower that a horizon ribbon for the signal tower door rail, so the ropekeeper sees the kind wind before the light goes up is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Nessa keeps the signal tower. A horizon ribbon for the signal tower door rail, so the ropekeeper sees the kind wind before the light goes up, whenever your road passes that way home under the open sky.",
		"target_line": "Sorrel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the signal tower in the evening lamplight, thanked twice over before dusk. Sorrel left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 387,
	},
}

## Twenty-eighth asks (wave 50): one more chain-gated errand
## per neighbour on ch5os_ask28_/ch5os_met28_/ch5os_done28_
## keys, home-side ring next offset (+1 plains / +3
## windgrass, wrapping past the giver's own door), none
## repeats the giver's twenty-seventh door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const TWENTY_EIGHTH_QUESTS := {
	"poppy_supper_for_lookout_twenty_eighth": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_twenty_seventh",
		"name": "Camp Supper for the Owl Lookout",
		"ask": "The home-side ring turns to its next offset once more: tell Hollis at the owl lookout that a warm camp supper parcel for the lookout watch who read the weather slate before dusk, so the evening reading eats kind is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Hollis keeps the owl lookout. A warm camp supper parcel for the lookout watch who read the weather slate before dusk, so the evening reading eats kind, whenever your road passes that way home under the open sky.",
		"target_line": "Poppy sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the owl lookout in the evening lamplight, thanked twice over before dusk. Poppy left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 388,
	},
	"hollis_weather_for_milestone_twenty_eighth": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_twenty_seventh",
		"name": "Clear Weather for the Milestone",
		"ask": "The home-side ring turns to its next offset once more: tell Marlowe at the lantern-road milestone that word that tonight stays clear and kind over the lantern-road milestone and the kind miles chalked there for homeward feet is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Marlowe keeps the lantern-road milestone. Word that tonight stays clear and kind over the lantern-road milestone and the kind miles chalked there for homeward feet, whenever your road passes that way home under the open sky.",
		"target_line": "Hollis sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the lantern-road milestone in the evening lamplight, thanked twice over before dusk. Hollis left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 389,
	},
	"marlowe_kind_miles_for_bridgehead_twenty_eighth": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_twenty_seventh",
		"name": "Kind Miles Chalked for the Bridgehead",
		"ask": "The home-side ring turns to its next offset once more: tell Willa at the Open Sky bridgehead that word that the milestone now reckons the bridgehead stones among the kind miles every traveller carries home is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Willa keeps the Open Sky bridgehead. Word that the milestone now reckons the bridgehead stones among the kind miles every traveller carries home, whenever your road passes that way home under the open sky.",
		"target_line": "Marlowe sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Open Sky bridgehead in the evening lamplight, thanked twice over before dusk. Marlowe left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 390,
	},
	"willa_standard_for_camp_twenty_eighth": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_twenty_seventh",
		"name": "A Small Standard for the Fox Camp",
		"ask": "The home-side ring turns to its next offset once more: tell Poppy at the fox camp that a small ally standard for the fox camp soup-pot rail, where travellers rest and the road remembers kindly is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Poppy keeps the fox camp. A small ally standard for the fox camp soup-pot rail, where travellers rest and the road remembers kindly, whenever your road passes that way home under the open sky.",
		"target_line": "Willa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the fox camp in the evening lamplight, thanked twice over before dusk. Willa left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 391,
	},
	"otto_strap_for_kettle_twenty_eighth": {
		"giver": "windgrass-otto", "target": "windgrass-mabel",
		"after": "otto_strap_for_note_board_twenty_seventh",
		"name": "A Checked Strap for the Kettle Bench",
		"ask": "The home-side ring turns to its next offset once more: tell Mabel at the Eastern Waystation kettle that a checked-twice strap for the kettle bench cover roll, so spare cloths stay bundled dry through playful weather is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A checked-twice strap for the kettle bench cover roll, so spare cloths stay bundled dry through playful weather, whenever your road passes that way home under the open sky.",
		"target_line": "Otto sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation kettle in the evening lamplight, thanked twice over before dusk. Otto left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 392,
	},
	"nessa_line_for_streamers_twenty_eighth": {
		"giver": "windgrass-nessa", "target": "windgrass-sorrel",
		"after": "nessa_line_for_kettle_twenty_seventh",
		"name": "A Tower Line for the Streamer Poles",
		"ask": "The home-side ring turns to its next offset once more: tell Sorrel at the horizon streamer poles that a sound tower line for the streamer pole cover roll, so spare ribbons stay bundled dry through playful weather is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Sorrel keeps the horizon streamer poles. A sound tower line for the streamer pole cover roll, so spare ribbons stay bundled dry through playful weather, whenever your road passes that way home under the open sky.",
		"target_line": "Nessa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the horizon streamer poles in the evening lamplight, thanked twice over before dusk. Nessa left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 393,
	},
	"ivo_note_for_courier_station_twenty_eighth": {
		"giver": "windgrass-ivo", "target": "windgrass-otto",
		"after": "ivo_note_for_streamers_twenty_seventh",
		"name": "A Traveller's Note for the Courier Station",
		"ask": "The home-side ring turns to its next offset once more: tell Otto at the courier station that a traveller's thank-you note for the courier station, from someone who saddled up rested and found the road kind is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Otto keeps the courier station. A traveller's thank-you note for the courier station, from someone who saddled up rested and found the road kind, whenever your road passes that way home under the open sky.",
		"target_line": "Ivo sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the courier station in the evening lamplight, thanked twice over before dusk. Ivo left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 394,
	},
	"mabel_tea_for_signal_tower_twenty_eighth": {
		"giver": "windgrass-mabel", "target": "windgrass-nessa",
		"after": "mabel_tea_for_courier_station_twenty_seventh",
		"name": "Kettle Tea for the Signal Tower",
		"ask": "The home-side ring turns to its next offset once more: tell Nessa at the signal tower that kettle tea for the signal tower hour, when the ropekeeper comes down and hands want warming is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Nessa keeps the signal tower. Kettle tea for the signal tower hour, when the ropekeeper comes down and hands want warming, whenever your road passes that way home under the open sky.",
		"target_line": "Mabel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the signal tower in the evening lamplight, thanked twice over before dusk. Mabel left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 395,
	},
	"sorrel_ribbon_for_note_board_twenty_eighth": {
		"giver": "windgrass-sorrel", "target": "windgrass-ivo",
		"after": "sorrel_ribbon_for_signal_tower_twenty_seventh",
		"name": "A Horizon Ribbon for the Note Board",
		"ask": "The home-side ring turns to its next offset once more: tell Ivo at the Eastern Waystation note board that a horizon ribbon for the note board rail, so note-leavers see the kind wind before they pin their thanks is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Ivo keeps the Eastern Waystation note board. A horizon ribbon for the note board rail, so note-leavers see the kind wind before they pin their thanks, whenever your road passes that way home under the open sky.",
		"target_line": "Sorrel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation note board in the evening lamplight, thanked twice over before dusk. Sorrel left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 396,
	},
}

## Twenty-ninth asks (wave 51): one more chain-gated errand
## per neighbour on ch5os_ask29_/ch5os_met29_/ch5os_done29_
## keys, home-side ring next offset (+2 plains / +4
## windgrass, wrapping past the giver's own door), none
## repeats the giver's twenty-eighth door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const TWENTY_NINTH_QUESTS := {
	"poppy_supper_for_milestone_twenty_ninth": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_twenty_eighth",
		"name": "Camp Supper for the Milestone",
		"ask": "The home-side ring turns to its next offset once more: tell Marlowe at the lantern-road milestone that a warm camp supper parcel for the milestone reader who counts the kind miles before dusk, so the evening reading eats kind is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Marlowe keeps the lantern-road milestone. A warm camp supper parcel for the milestone reader who counts the kind miles before dusk, so the evening reading eats kind, whenever your road passes that way home under the open sky.",
		"target_line": "Poppy sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the lantern-road milestone in the evening lamplight, thanked twice over before dusk. Poppy left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 397,
	},
	"hollis_weather_for_bridgehead_twenty_ninth": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_twenty_eighth",
		"name": "Clear Weather for the Bridgehead",
		"ask": "The home-side ring turns to its next offset once more: tell Willa at the Open Sky bridgehead that word that tonight stays clear and kind over the Open Sky bridgehead stones and the standards swept there for homeward feet is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Willa keeps the Open Sky bridgehead. Word that tonight stays clear and kind over the Open Sky bridgehead stones and the standards swept there for homeward feet, whenever your road passes that way home under the open sky.",
		"target_line": "Hollis sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Open Sky bridgehead in the evening lamplight, thanked twice over before dusk. Hollis left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 398,
	},
	"marlowe_kind_miles_for_camp_twenty_ninth": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_twenty_eighth",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "The home-side ring turns to its next offset once more: tell Poppy at the fox camp that word that the milestone now reckons the fox camp fire among the kind miles every traveller carries home is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Poppy keeps the fox camp. Word that the milestone now reckons the fox camp fire among the kind miles every traveller carries home, whenever your road passes that way home under the open sky.",
		"target_line": "Marlowe sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the fox camp in the evening lamplight, thanked twice over before dusk. Marlowe left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 399,
	},
	"willa_standard_for_lookout_twenty_ninth": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_twenty_eighth",
		"name": "A Small Standard for the Owl Lookout",
		"ask": "The home-side ring turns to its next offset once more: tell Hollis at the owl lookout that a small ally standard for the owl lookout ladder rail, where climbers rest and the road remembers kindly is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Hollis keeps the owl lookout. A small ally standard for the owl lookout ladder rail, where climbers rest and the road remembers kindly, whenever your road passes that way home under the open sky.",
		"target_line": "Willa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the owl lookout in the evening lamplight, thanked twice over before dusk. Willa left the home lamp lit for whoever crosses next, homeward.",
		"material": "stew", "count": 1, "coins": 400,
	},
	"otto_strap_for_streamers_twenty_ninth": {
		"giver": "windgrass-otto", "target": "windgrass-sorrel",
		"after": "otto_strap_for_kettle_twenty_eighth",
		"name": "A Checked Strap for the Streamer Poles",
		"ask": "The home-side ring turns to its next offset once more: tell Sorrel at the horizon streamer poles that a checked-twice strap for the streamer pole cover roll, so spare ribbons stay bundled dry through playful weather is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Sorrel keeps the horizon streamer poles. A checked-twice strap for the streamer pole cover roll, so spare ribbons stay bundled dry through playful weather, whenever your road passes that way home under the open sky.",
		"target_line": "Otto sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the horizon streamer poles in the evening lamplight, thanked twice over before dusk. Otto left the home lamp lit for whoever crosses next, homeward.",
		"material": "wickthread", "count": 2, "coins": 401,
	},
	"nessa_line_for_courier_station_twenty_ninth": {
		"giver": "windgrass-nessa", "target": "windgrass-otto",
		"after": "nessa_line_for_streamers_twenty_eighth",
		"name": "A Tower Line for the Courier Station",
		"ask": "The home-side ring turns to its next offset once more: tell Otto at the courier station that a sound tower line for the courier station cover roll, so spare straps stay bundled dry through playful weather is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Otto keeps the courier station. A sound tower line for the courier station cover roll, so spare straps stay bundled dry through playful weather, whenever your road passes that way home under the open sky.",
		"target_line": "Nessa sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the courier station in the evening lamplight, thanked twice over before dusk. Nessa left the home lamp lit for whoever crosses next, homeward.",
		"material": "feather", "count": 3, "coins": 402,
	},
	"ivo_note_for_signal_tower_twenty_ninth": {
		"giver": "windgrass-ivo", "target": "windgrass-nessa",
		"after": "ivo_note_for_courier_station_twenty_eighth",
		"name": "A Traveller's Note for the Signal Tower",
		"ask": "The home-side ring turns to its next offset once more: tell Nessa at the signal tower that a traveller's thank-you note for the signal tower, from someone who followed the light and found the road kind is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Nessa keeps the signal tower. A traveller's thank-you note for the signal tower, from someone who followed the light and found the road kind, whenever your road passes that way home under the open sky.",
		"target_line": "Ivo sends this for my door again? Gladly, with both hands. Tell him the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the signal tower in the evening lamplight, thanked twice over before dusk. Ivo left the home lamp lit for whoever crosses next, homeward.",
		"material": "mist", "count": 2, "coins": 403,
	},
	"mabel_tea_for_note_board_twenty_ninth": {
		"giver": "windgrass-mabel", "target": "windgrass-ivo",
		"after": "mabel_tea_for_signal_tower_twenty_eighth",
		"name": "Kettle Tea for the Note Board",
		"ask": "The home-side ring turns to its next offset once more: tell Ivo at the Eastern Waystation note board that kettle tea for the note board hour, when the pinning is done and hands want warming is his to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Ivo keeps the Eastern Waystation note board. Kettle tea for the note board hour, when the pinning is done and hands want warming, whenever your road passes that way home under the open sky.",
		"target_line": "Mabel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation note board in the evening lamplight, thanked twice over before dusk. Mabel left the home lamp lit for whoever crosses next, homeward.",
		"material": "lantern_amber", "count": 3, "coins": 404,
	},
	"sorrel_ribbon_for_kettle_twenty_ninth": {
		"giver": "windgrass-sorrel", "target": "windgrass-mabel",
		"after": "sorrel_ribbon_for_note_board_twenty_eighth",
		"name": "A Horizon Ribbon for the Kettle Bench",
		"ask": "The home-side ring turns to its next offset once more: tell Mabel at the Eastern Waystation kettle that a horizon ribbon for the kettle bench rail, so bench-sitters see the kind wind before they lift their cups is hers to keep by the warm lamp, neighbour to neighbour under the open sky, whenever your road passes kindly.",
		"remind": "Mabel keeps the Eastern Waystation kettle. A horizon ribbon for the kettle bench rail, so bench-sitters see the kind wind before they lift their cups, whenever your road passes that way home under the open sky.",
		"target_line": "Sorrel sends this for my door again? Gladly, with both hands. Tell her the lantern here glows thanks, and the kettle of welcome stays warm.",
		"done": "It rests by the Eastern Waystation kettle in the evening lamplight, thanked twice over before dusk. Sorrel left the home lamp lit for whoever crosses next, homeward.",
		"material": "bark", "count": 2, "coins": 405,
	},
}

## Thirtieth asks (wave 52): one more chain-gated errand
## per neighbour on ch5os_ask30_/ch5os_met30_/ch5os_done30_
## keys, home-side ring next offset (+3 plains / +1
## windgrass, wrapping past the giver's own door), none
## repeats the giver's twenty-ninth door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const THIRTIETH_QUESTS := {
	"poppy_supper_for_bridgehead_thirtieth": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_twenty_ninth",
		"name": "Camp Supper for the Bridgehead",
		"ask": "Willa sweeps the bridgehead stones before anyone thanks her for it, so take her a camp supper parcel from my pot, still warm, and tell her the fox camp counts her bridge among its kind miles now.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. A warm supper parcel from my pot, whenever your road crosses her swept stones kindly.",
		"target_line": "Poppy cooked for my bridgehead? Then the standards can wait one supper. Tell her the bridge eats well tonight, and her campfire is welcome on this side any dusk.",
		"done": "The parcel rests by the bridgehead stones in warm lamplight, eaten slow while the standards stirred. Poppy banked the camp fire low for whoever crosses next.",
		"material": "stew", "count": 1, "coins": 406,
	},
	"hollis_weather_for_camp_thirtieth": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_twenty_ninth",
		"name": "Clear Weather for the Fox Camp",
		"ask": "From the lookout the sky over the fox camp reads clear and staying clear. Carry that word down to Poppy, so she can leave the soup pots uncovered and the camp stools out under the stars.",
		"remind": "Poppy Ashkettle cooks at the fox camp. Word from my slate: clear tonight, clear tomorrow, no need to hurry the pots under canvas.",
		"target_line": "Hollis read clear skies for my camp? Good, then supper stays outdoors where it belongs. Tell him a bowl keeps warm by the fire whenever his ladder lets him down.",
		"done": "Word delivered at the fox camp, and the pots stayed uncovered under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "wickthread", "count": 2, "coins": 407,
	},
	"marlowe_kind_miles_for_lookout_thirtieth": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_twenty_ninth",
		"name": "Kind Miles Chalked for the Owl Lookout",
		"ask": "I have chalked the lookout ladder into the milestone reckoning, Hollis's climbs and all. Tell him the kind miles now count the ones walked upward, so his watching is written on the road itself.",
		"remind": "Hollis Vane tends the owl lookout. The milestone now reckons his ladder climbs among the kind miles, chalked plain for every traveller to read.",
		"target_line": "Marlowe chalked my ladder into the kind miles? Then every climb home counts twice. Tell him the lookout lantern answers his milestone light, rung for rung.",
		"done": "The chalk line rests on the milestone in evening lamplight, ladder and road reckoned together. Marlowe left the milestone lamp lit warm for climbers and walkers alike.",
		"material": "feather", "count": 3, "coins": 408,
	},
	"willa_standard_for_milestone_thirtieth": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_twenty_ninth",
		"name": "A Small Standard for the Milestone",
		"ask": "I mended a small ally standard with the bridgehead offcuts, and it belongs by Marlowe's milestone, where travellers rest. Carry it over and tell him the bridge sends its colours to keep his kind miles company.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A small standard from my bridgehead cloth, to stand where the kind miles are chalked and read.",
		"target_line": "Willa's standard for my milestone? It will stand straight and glad. Tell her every traveller who rests here now rests under both our colours, and the lamp thanks her.",
		"done": "The standard stands by the milestone in warm lamplight, colours quiet over the chalked miles. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 409,
	},
	"otto_strap_for_signal_tower_thirtieth": {
		"giver": "windgrass-otto", "target": "windgrass-nessa",
		"after": "otto_strap_for_streamers_twenty_ninth",
		"name": "A Checked Strap for the Signal Tower",
		"ask": "Nessa's tower lines take the weather full in the face, so I checked a strap twice over for her spare coil. Carry it up to the signal tower and tell her the courier station trusts her knots with its parcels.",
		"remind": "Nessa keeps the signal tower ropes. A checked-twice strap for her spare line coil, whenever your road climbs towerward under the open sky.",
		"target_line": "Otto checked a strap for my tower? Then the spare coil sleeps bundled and dry. Tell him the signal lantern blinks thanks toward the courier station tonight.",
		"done": "The strap rests on the signal tower rail in warm lamplight, coil bundled against playful weather. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 410,
	},
	"nessa_line_for_note_board_thirtieth": {
		"giver": "windgrass-nessa", "target": "windgrass-ivo",
		"after": "nessa_line_for_courier_station_twenty_ninth",
		"name": "A Tower Line for the Note Board",
		"ask": "Ivo's note board sags a thumb's width where the pins gather thickest. Take him a sound tower line to brace it, and tell him the signal tower reads his board kindly from above, every pinned word.",
		"remind": "Ivo keeps the Eastern Waystation note board. A sound line to brace the board where the thank-you notes gather, whenever you pass the waystation.",
		"target_line": "Nessa sent a brace line for my board? Then the notes can gather thicker still. Tell her the board holds straight now, and the kettle lamp thanks the tower.",
		"done": "The line braces the note board in warm lamplight, pinned thanks hanging level and readable. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 411,
	},
	"ivo_note_for_kettle_thirtieth": {
		"giver": "windgrass-ivo", "target": "windgrass-mabel",
		"after": "ivo_note_for_signal_tower_twenty_ninth",
		"name": "A Traveller's Note for the Kettle Bench",
		"ask": "A traveller pinned a thank-you note meant for Mabel's kettle, then walked on before delivering it. Carry it the last few steps for them, and tell her the board keeps her kindnesses where everyone can read them.",
		"remind": "Mabel tends the Eastern Waystation kettle. A traveller's thank-you note from my board, owed to her bench and her tea, whenever your road rests there.",
		"target_line": "A note for my kettle, carried the last steps kindly? Then the bench did its work. Tell Ivo the kettle sings thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the kettle bench in warm lamplight, read twice before the tea cooled. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 412,
	},
	"mabel_tea_for_streamers_thirtieth": {
		"giver": "windgrass-mabel", "target": "windgrass-sorrel",
		"after": "mabel_tea_for_note_board_twenty_ninth",
		"name": "Kettle Tea for the Streamer Poles",
		"ask": "Sorrel ties ribbons until her fingers forget to be warm. Take her a flask of kettle tea to the streamer poles, and tell her the waystation bench misses her humming when the horizon wind gets playful.",
		"remind": "Sorrel keeps the horizon streamer poles. A flask of kettle tea for ribbon-tying hands, whenever your road follows the streamers homeward.",
		"target_line": "Mabel's tea at my poles? Then the ribbons can wait one warm minute. Tell her the streamers fly thanks toward the kettle, every colour of them.",
		"done": "The flask rests by the streamer poles in warm lamplight, ribbons stirring over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 413,
	},
	"sorrel_ribbon_for_courier_station_thirtieth": {
		"giver": "windgrass-sorrel", "target": "windgrass-otto",
		"after": "sorrel_ribbon_for_kettle_twenty_ninth",
		"name": "A Horizon Ribbon for the Courier Station",
		"ask": "I tied a horizon ribbon in the courier colours, long enough to read the wind from Otto's door. Carry it to the courier station and tell him departing riders deserve to see the kind wind before they saddle up.",
		"remind": "Otto saddles couriers at the courier station. A horizon ribbon for his doorpost, so riders read the wind kindly before the road takes them.",
		"target_line": "Sorrel's ribbon on my doorpost? Then every rider leaves knowing the wind's mood. Tell her the station lamp glows thanks, and her colours fly over our parcels now.",
		"done": "The ribbon flies by the courier station door in warm lamplight, reading the evening wind for late riders. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 414,
	},
}

## Thirty-first asks (wave 53): one more chain-gated errand
## per neighbour on ch5os_ask31_/ch5os_met31_/ch5os_done31_
## keys, home-side ring next offset (+1 plains / +2
## windgrass, wrapping past the giver's own door), none
## repeats the giver's thirtieth door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const THIRTY_FIRST_QUESTS := {
	"poppy_supper_for_lookout_thirty_first": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_thirtieth",
		"name": "Camp Supper for the Owl Lookout",
		"ask": "Hollis reads the sky for everyone and eats when the ladder lets him, which is late. Take a camp supper parcel up to the owl lookout, still warm, and tell him the fox camp sends its thanks skyward tonight.",
		"remind": "Hollis Vane tends the owl lookout. A warm supper parcel from my pot, whenever your road passes under his ladder kindly.",
		"target_line": "Poppy cooked for my lookout? Then the sky can keep its own watch one supper. Tell her the ladder climbs easier knowing her fire waits below.",
		"done": "The parcel rests by the lookout ladder in warm lamplight, eaten slow under a clear sky. Poppy banked the camp fire low for whoever crosses next.",
		"material": "mist", "count": 2, "coins": 415,
	},
	"hollis_weather_for_milestone_thirty_first": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_thirtieth",
		"name": "Clear Weather for the Milestone",
		"ask": "From the lookout the sky over the lantern-road milestone reads clear and staying clear. Carry that word to Marlowe, so he can chalk the kind miles without hurrying the lamp under canvas.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. Word from my slate: clear tonight, clear tomorrow, chalk at leisure.",
		"target_line": "Hollis read clear skies for my milestone? Good, then the chalk dries honest. Tell him the milestone lamp answers his lookout light, mile for mile.",
		"done": "Word delivered at the milestone, and the chalk lines dried under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "lantern_amber", "count": 3, "coins": 416,
	},
	"marlowe_kind_miles_for_bridgehead_thirty_first": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_thirtieth",
		"name": "Kind Miles Chalked for the Bridgehead",
		"ask": "I have chalked the bridgehead stones into the milestone reckoning, Willa's sweeping and all. Tell her the kind miles now count the ground kept ready for other people's crossings.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. The milestone now reckons her swept stones among the kind miles, chalked plain for every traveller to read.",
		"target_line": "Marlowe chalked my bridgehead into the kind miles? Then every swept stone counts twice. Tell him the bridge standards dip thanks toward his lamp.",
		"done": "The chalk line rests on the milestone in evening lamplight, bridge and road reckoned together. Marlowe left the milestone lamp lit warm for crossers and walkers alike.",
		"material": "bark", "count": 2, "coins": 417,
	},
	"willa_standard_for_camp_thirty_first": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_thirtieth",
		"name": "A Small Standard for the Fox Camp",
		"ask": "I mended a small ally standard with the bridgehead offcuts, and it belongs by Poppy's camp fire, where travellers are fed. Carry it over and tell her the bridge sends its colours to keep her supper company.",
		"remind": "Poppy Ashkettle cooks at the fox camp. A small standard from my bridgehead cloth, to stand where the camp stools gather warm.",
		"target_line": "Willa's standard for my camp? It will stand straight by the fire. Tell her every traveller who eats here now eats under both our colours, and the pot thanks her.",
		"done": "The standard stands by the camp fire in warm lamplight, colours quiet over the supper stools. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "stew", "count": 1, "coins": 418,
	},
	"otto_strap_for_note_board_thirty_first": {
		"giver": "windgrass-otto", "target": "windgrass-ivo",
		"after": "otto_strap_for_signal_tower_thirtieth",
		"name": "A Checked Strap for the Note Board",
		"ask": "Ivo's note board leans where the pins gather thickest, so I checked a strap twice over for its frame. Carry it to the waystation and tell him the courier station trusts his board with its thanks.",
		"remind": "Ivo keeps the Eastern Waystation note board. A checked-twice strap for the board frame, whenever your road rests at the waystation.",
		"target_line": "Otto checked a strap for my board? Then the notes hang level and proud. Tell him the kettle lamp blinks thanks toward the courier station tonight.",
		"done": "The strap rests on the note board frame in warm lamplight, pinned thanks hanging level and readable. Otto hung the courier station lamp where late riders can see it.",
		"material": "wickthread", "count": 2, "coins": 419,
	},
	"nessa_line_for_kettle_thirty_first": {
		"giver": "windgrass-nessa", "target": "windgrass-mabel",
		"after": "nessa_line_for_note_board_thirtieth",
		"name": "A Tower Line for the Kettle Bench",
		"ask": "Mabel's bench awning sags a thumb's width where the weather worries it. Take her a sound tower line to brace it, and tell her the signal tower reads her kettle steam kindly from above.",
		"remind": "Mabel tends the Eastern Waystation kettle. A sound line to brace the bench awning, whenever your road rests there.",
		"target_line": "Nessa sent a brace line for my awning? Then the bench stays dry for every traveller. Tell her the kettle sings thanks, and the tower lamp is welcome at my bench.",
		"done": "The line braces the kettle bench awning in warm lamplight, steam curling level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "feather", "count": 3, "coins": 420,
	},
	"ivo_note_for_streamers_thirty_first": {
		"giver": "windgrass-ivo", "target": "windgrass-sorrel",
		"after": "ivo_note_for_kettle_thirtieth",
		"name": "A Traveller's Note for the Streamer Poles",
		"ask": "A traveller pinned a thank-you note meant for Sorrel's ribbons, then walked on before delivering it. Carry it the last few steps for them, and tell her the board keeps her kindnesses where everyone can read them.",
		"remind": "Sorrel keeps the horizon streamer poles. A traveller's thank-you note from my board, owed to her ribbons, whenever your road follows the streamers.",
		"target_line": "A note for my ribbons, carried the last steps kindly? Then the poles did their work. Tell Ivo the streamers fly thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the streamer poles in warm lamplight, read twice while the ribbons stirred. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "mist", "count": 2, "coins": 421,
	},
	"mabel_tea_for_courier_station_thirty_first": {
		"giver": "windgrass-mabel", "target": "windgrass-otto",
		"after": "mabel_tea_for_streamers_thirtieth",
		"name": "Kettle Tea for the Courier Station",
		"ask": "Otto saddles couriers until his fingers forget to be warm. Take him a flask of kettle tea to the courier station, and tell him the waystation bench misses his riders when the horizon wind gets playful.",
		"remind": "Otto saddles couriers at the courier station. A flask of kettle tea for strap-checking hands, whenever your road passes his doorpost.",
		"target_line": "Mabel's tea at my station? Then the straps can wait one warm minute. Tell her the station lamp glows thanks toward the kettle, every evening of it.",
		"done": "The flask rests by the courier station door in warm lamplight, ribbons stirring over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "lantern_amber", "count": 3, "coins": 422,
	},
	"sorrel_ribbon_for_signal_tower_thirty_first": {
		"giver": "windgrass-sorrel", "target": "windgrass-nessa",
		"after": "sorrel_ribbon_for_courier_station_thirtieth",
		"name": "A Horizon Ribbon for the Signal Tower",
		"ask": "I tied a horizon ribbon in the signal colours, long enough to read the wind from Nessa's rail. Carry it to the signal tower and tell her the tower deserves to see the kind wind before it answers.",
		"remind": "Nessa keeps the signal tower ropes. A horizon ribbon for her tower rail, so the wind reads kindly before the lantern answers.",
		"target_line": "Sorrel's ribbon on my rail? Then every signal leaves knowing the wind's mood. Tell her the tower lantern blinks thanks, and her colours fly over our lines now.",
		"done": "The ribbon flies by the signal tower rail in warm lamplight, reading the evening wind for late riders. Sorrel tied one more knot and called the horizon done.",
		"material": "bark", "count": 2, "coins": 423,
	},
}

## Thirty-second asks (wave 54): one more chain-gated errand
## per neighbour on ch5os_ask32_/ch5os_met32_/ch5os_done32_
## keys, home-side ring next offset (+2 plains / +3
## windgrass, wrapping past the giver's own door), none
## repeats the giver's thirty-first door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const THIRTY_SECOND_QUESTS := {
	"poppy_supper_for_milestone_thirty_second": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_thirty_first",
		"name": "Camp Supper for the Milestone",
		"ask": "Marlowe chalks kind miles until the lamp oil runs thin and his supper runs later. Take a camp supper parcel to the lantern-road milestone, still warm, and tell him the fox camp counts his chalking among the kind miles too.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A warm supper parcel from my pot, whenever your road passes his lamp kindly.",
		"target_line": "Poppy cooked for the milestone? Then the chalk can rest one supper. Tell her the milestone lamp burns thanks toward her camp fire, mile for mile.",
		"done": "The parcel rests by the milestone in warm lamplight, eaten slow while the chalk dried. Poppy banked the camp fire low for whoever crosses next.",
		"material": "stew", "count": 1, "coins": 424,
	},
	"hollis_weather_for_bridgehead_thirty_second": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_thirty_first",
		"name": "Clear Weather for the Bridgehead",
		"ask": "From the lookout the sky over the Open Sky bridgehead reads clear and staying clear. Carry that word to Willa, so she can air the bridge standards without watching the clouds between sweepings.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. Word from my slate: clear tonight, clear tomorrow, standards aired at leisure.",
		"target_line": "Hollis read clear skies for my bridgehead? Good, then the standards dry honest. Tell him the bridge lamps answer his lookout light, crossing for crossing.",
		"done": "Word delivered at the bridgehead, and the standards aired under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "wickthread", "count": 2, "coins": 425,
	},
	"marlowe_kind_miles_for_camp_thirty_second": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_thirty_first",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "I have chalked the fox camp into the milestone reckoning, Poppy's supper stools and all. Tell her the kind miles now count the ground where travellers are fed before they are asked their road.",
		"remind": "Poppy Ashkettle cooks at the fox camp. The milestone now reckons her supper stools among the kind miles, chalked plain for every traveller to read.",
		"target_line": "Marlowe chalked my camp into the kind miles? Then every supper counts twice. Tell him the camp fire dips thanks toward his lamp, stool for stool.",
		"done": "The chalk line rests on the milestone in evening lamplight, camp and road reckoned together. Marlowe left the milestone lamp lit warm for crossers and walkers alike.",
		"material": "feather", "count": 3, "coins": 426,
	},
	"willa_standard_for_lookout_thirty_second": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_thirty_first",
		"name": "A Small Standard for the Owl Lookout",
		"ask": "I mended a small ally standard with the bridgehead offcuts, and it belongs by Hollis's lookout ladder, where the sky is read for everyone. Carry it over and tell him the bridge sends its colours to keep his watch company.",
		"remind": "Hollis Vane tends the owl lookout. A small standard from my bridgehead cloth, to stand where the ladder meets the road.",
		"target_line": "Willa's standard for my lookout? It will stand straight by the ladder. Tell her every traveller who passes now passes under both our colours, and the slate thanks her.",
		"done": "The standard stands by the lookout ladder in warm lamplight, colours quiet over the road below. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 427,
	},
	"otto_strap_for_kettle_thirty_second": {
		"giver": "windgrass-otto", "target": "windgrass-mabel",
		"after": "otto_strap_for_note_board_thirty_first",
		"name": "A Checked Strap for the Kettle Bench",
		"ask": "Mabel's bench crate leans where the cups gather thickest, so I checked a strap twice over for its frame. Carry it to the waystation and tell her the courier station trusts her kettle with its thanks.",
		"remind": "Mabel tends the Eastern Waystation kettle. A checked-twice strap for the bench crate frame, whenever your road rests at the waystation.",
		"target_line": "Otto checked a strap for my bench? Then the cups sit level and proud. Tell him the kettle lamp blinks thanks toward the courier station tonight.",
		"done": "The strap rests on the kettle bench crate in warm lamplight, cups hanging level and ready. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 428,
	},
	"nessa_line_for_streamers_thirty_second": {
		"giver": "windgrass-nessa", "target": "windgrass-sorrel",
		"after": "nessa_line_for_kettle_thirty_first",
		"name": "A Tower Line for the Streamer Poles",
		"ask": "Sorrel's tallest streamer pole sways a thumb's width where the weather worries it. Take her a sound tower line to brace it, and tell her the signal tower reads her ribbons kindly from above.",
		"remind": "Sorrel keeps the horizon streamer poles. A sound line to brace the tallest pole, whenever your road follows the streamers.",
		"target_line": "Nessa sent a brace line for my pole? Then the ribbons fly true for every traveller. Tell her the streamers sing thanks, and the tower lamp is welcome at my poles.",
		"done": "The line braces the streamer pole in warm lamplight, ribbons stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 429,
	},
	"ivo_note_for_courier_station_thirty_second": {
		"giver": "windgrass-ivo", "target": "windgrass-otto",
		"after": "ivo_note_for_streamers_thirty_first",
		"name": "A Traveller's Note for the Courier Station",
		"ask": "A traveller pinned a thank-you note meant for Otto's strap-checking, then walked on before delivering it. Carry it the last few steps for them, and tell him the board keeps his kindnesses where everyone can read them.",
		"remind": "Otto saddles couriers at the courier station. A traveller's thank-you note from my board, owed to his checked straps, whenever your road passes his doorpost.",
		"target_line": "A note for my straps, carried the last steps kindly? Then the station did its work. Tell Ivo the station lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the courier station door in warm lamplight, read twice while the ribbons stirred. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 430,
	},
	"mabel_tea_for_signal_tower_thirty_second": {
		"giver": "windgrass-mabel", "target": "windgrass-nessa",
		"after": "mabel_tea_for_courier_station_thirty_first",
		"name": "Kettle Tea for the Signal Tower",
		"ask": "Nessa keeps the tower ropes until her fingers forget to be warm. Take her a flask of kettle tea to the signal tower, and tell her the waystation bench misses her lantern when the horizon wind gets playful.",
		"remind": "Nessa keeps the signal tower ropes. A flask of kettle tea for rope-keeping hands, whenever your road passes under her rail.",
		"target_line": "Mabel's tea at my tower? Then the ropes can wait one warm minute. Tell her the tower lantern blinks thanks toward the kettle, every evening of it.",
		"done": "The flask rests by the signal tower rail in warm lamplight, ribbons stirring over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 431,
	},
	"sorrel_ribbon_for_note_board_thirty_second": {
		"giver": "windgrass-sorrel", "target": "windgrass-ivo",
		"after": "sorrel_ribbon_for_signal_tower_thirty_first",
		"name": "A Horizon Ribbon for the Note Board",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Ivo's board. Carry it to the waystation and tell him the board deserves to see the kind wind before the notes answer.",
		"remind": "Ivo keeps the Eastern Waystation note board. A horizon ribbon for his board frame, so the wind reads kindly before the pins answer.",
		"target_line": "Sorrel's ribbon on my board? Then every note hangs knowing the wind's mood. Tell her the kettle lamp blinks thanks, and her colours fly over our reading now.",
		"done": "The ribbon flies by the note board frame in warm lamplight, reading the evening wind for late riders. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 432,
	},
}

## Thirty-third asks (wave 55): one more chain-gated errand
## per neighbour on ch5os_ask33_/ch5os_met33_/ch5os_done33_
## keys, home-side ring next offset (+3 plains / +4
## windgrass, wrapping past the giver's own door), none
## repeats the giver's thirty-second door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const THIRTY_THIRD_QUESTS := {
	"poppy_supper_for_bridgehead_thirty_third": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_thirty_second",
		"name": "Camp Supper for the Bridgehead",
		"ask": "Willa sweeps the bridgehead until the standards are folded and her supper is an afterthought. Take a camp supper parcel to the Open Sky bridgehead, still warm, and tell her the fox camp feeds its bridge-keeper first tonight.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. A warm supper parcel from my pot, whenever your road crosses her swept stones kindly.",
		"target_line": "Poppy cooked for the bridgehead? Then the broom can rest one supper. Tell her the bridge lamps burn thanks toward her camp fire, crossing for crossing.",
		"done": "The parcel rests by the bridgehead in warm lamplight, eaten slow while the standards settled. Poppy banked the camp fire low for whoever crosses next.",
		"material": "mist", "count": 2, "coins": 433,
	},
	"hollis_weather_for_camp_thirty_third": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_thirty_second",
		"name": "Clear Weather for the Fox Camp",
		"ask": "From the lookout the sky over the fox camp reads clear and staying clear. Carry that word to Poppy, so she can set the supper stools out under the open sky without watching the clouds between servings.",
		"remind": "Poppy Ashkettle cooks at the fox camp. Word from my slate: clear tonight, clear tomorrow, stools out at leisure.",
		"target_line": "Hollis read clear skies for my camp? Good, then the stools stay out honest. Tell him the camp fire answers his lookout light, supper for supper.",
		"done": "Word delivered at the fox camp, and the stools stood out under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "lantern_amber", "count": 3, "coins": 434,
	},
	"marlowe_kind_miles_for_lookout_thirty_third": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_thirty_second",
		"name": "Kind Miles Chalked for the Owl Lookout",
		"ask": "I have chalked the owl lookout into the milestone reckoning, Hollis's sky-reading and all. Tell him the kind miles now count the watch kept over other people's roads, chalked plain for every traveller to read.",
		"remind": "Hollis Vane tends the owl lookout. The milestone now reckons his sky-watch among the kind miles, whenever your road passes under his ladder.",
		"target_line": "Marlowe chalked my lookout into the kind miles? Then every clear reading counts twice. Tell him the lookout lamp dips thanks toward his milestone, mile for mile.",
		"done": "The chalk line rests on the milestone in evening lamplight, lookout and road reckoned together. Marlowe left the milestone lamp lit warm for crossers and walkers alike.",
		"material": "bark", "count": 2, "coins": 435,
	},
	"willa_standard_for_milestone_thirty_third": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_thirty_second",
		"name": "A Small Standard for the Milestone",
		"ask": "I mended a small ally standard with the bridgehead offcuts, and it belongs by Marlowe's milestone, where the kind miles are chalked. Carry it over and tell him the bridge sends its colours to keep his lamp company.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A small standard from my bridgehead cloth, to stand where the chalk lines gather warm.",
		"target_line": "Willa's standard for my milestone? It will stand straight by the lamp. Tell her every traveller who reads the chalk now reads under both our colours, and the milestone thanks her.",
		"done": "The standard stands by the milestone in warm lamplight, colours quiet over the chalk lines. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "stew", "count": 1, "coins": 436,
	},
	"otto_strap_for_streamers_thirty_third": {
		"giver": "windgrass-otto", "target": "windgrass-sorrel",
		"after": "otto_strap_for_kettle_thirty_second",
		"name": "A Checked Strap for the Streamer Poles",
		"ask": "Sorrel's spare streamer poles lean where the ribbons gather thickest, so I checked a strap twice over for their bundle. Carry it to the poles and tell her the courier station trusts her colours with its thanks.",
		"remind": "Sorrel keeps the horizon streamer poles. A checked-twice strap for the spare pole bundle, whenever your road follows the streamers.",
		"target_line": "Otto checked a strap for my poles? Then the spares stand level and proud. Tell him the streamers fly thanks toward the courier station tonight.",
		"done": "The strap rests on the streamer pole bundle in warm lamplight, ribbons stirring level and readable. Otto hung the courier station lamp where late riders can see it.",
		"material": "wickthread", "count": 2, "coins": 437,
	},
	"nessa_line_for_courier_station_thirty_third": {
		"giver": "windgrass-nessa", "target": "windgrass-otto",
		"after": "nessa_line_for_streamers_thirty_second",
		"name": "A Tower Line for the Courier Station",
		"ask": "Otto's station awning sags a thumb's width where the weather worries it. Take him a sound tower line to brace it, and tell him the signal tower reads his station lamp kindly from above.",
		"remind": "Otto saddles couriers at the courier station. A sound line to brace the station awning, whenever your road passes his doorpost.",
		"target_line": "Nessa sent a brace line for my awning? Then the parcels stay dry for every rider. Tell her the station lamp glows thanks, and the tower lantern is welcome at my door.",
		"done": "The line braces the courier station awning in warm lamplight, ribbons stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "feather", "count": 3, "coins": 438,
	},
	"ivo_note_for_signal_tower_thirty_third": {
		"giver": "windgrass-ivo", "target": "windgrass-nessa",
		"after": "ivo_note_for_courier_station_thirty_second",
		"name": "A Traveller's Note for the Signal Tower",
		"ask": "A traveller pinned a thank-you note meant for Nessa's tower lantern, then walked on before delivering it. Carry it the last few steps for them, and tell her the board keeps her kindnesses where everyone can read them.",
		"remind": "Nessa keeps the signal tower ropes. A traveller's thank-you note from my board, owed to her lantern, whenever your road passes under her rail.",
		"target_line": "A note for my lantern, carried the last steps kindly? Then the tower did its work. Tell Ivo the tower lantern blinks thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the signal tower rail in warm lamplight, read twice while the ropes stirred. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "mist", "count": 2, "coins": 439,
	},
	"mabel_tea_for_note_board_thirty_third": {
		"giver": "windgrass-mabel", "target": "windgrass-ivo",
		"after": "mabel_tea_for_signal_tower_thirty_second",
		"name": "Kettle Tea for the Note Board",
		"ask": "Ivo sorts the note board until his fingers forget to be warm. Take him a flask of kettle tea to the waystation board, and tell him the bench misses his pinned thanks when the horizon wind gets playful.",
		"remind": "Ivo keeps the Eastern Waystation note board. A flask of kettle tea for note-sorting hands, whenever your road rests at the waystation.",
		"target_line": "Mabel's tea at my board? Then the notes can wait one warm minute. Tell her the kettle lamp blinks thanks toward the bench, every evening of it.",
		"done": "The flask rests by the note board frame in warm lamplight, pinned thanks hanging level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "lantern_amber", "count": 3, "coins": 440,
	},
	"sorrel_ribbon_for_kettle_thirty_third": {
		"giver": "windgrass-sorrel", "target": "windgrass-mabel",
		"after": "sorrel_ribbon_for_note_board_thirty_second",
		"name": "A Horizon Ribbon for the Kettle Bench",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Mabel's bench. Carry it to the kettle bench and tell her the bench deserves to see the kind wind before the kettle answers.",
		"remind": "Mabel tends the Eastern Waystation kettle. A horizon ribbon for her bench frame, so the wind reads kindly before the steam answers.",
		"target_line": "Sorrel's ribbon on my bench? Then every cup leaves knowing the wind's mood. Tell her the kettle sings thanks, and her colours fly over our bench now.",
		"done": "The ribbon flies by the kettle bench frame in warm lamplight, reading the evening wind for late travellers. Sorrel tied one more knot and called the horizon done.",
		"material": "bark", "count": 2, "coins": 441,
	},
}

## Thirty-fourth asks (wave 56): one more chain-gated errand
## per neighbour on ch5os_ask34_/ch5os_met34_/ch5os_done34_
## keys, home-side ring next offset (+1 plains / +1
## windgrass, wrapping past the giver's own door), none
## repeats the giver's thirty-third door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const THIRTY_FOURTH_QUESTS := {
	"poppy_supper_for_lookout_thirty_fourth": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_thirty_third",
		"name": "Camp Supper for the Owl Lookout",
		"ask": "Hollis watches the sky until the slate is full and his supper is an afterthought. Take a camp supper parcel up to the owl lookout, still warm, and tell him the fox camp feeds its sky-keeper first tonight.",
		"remind": "Hollis Vane tends the owl lookout. A warm supper parcel from my pot, whenever your road passes under his ladder kindly.",
		"target_line": "Poppy cooked for the lookout? Then the slate can rest one supper. Tell her the lookout lamp burns thanks toward her camp fire, watch for watch.",
		"done": "The parcel rests by the lookout ladder in warm lamplight, eaten slow while the sky settled. Poppy banked the camp fire low for whoever watches next.",
		"material": "stew", "count": 1, "coins": 442,
	},
	"hollis_weather_for_milestone_thirty_fourth": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_thirty_third",
		"name": "Clear Weather for the Milestone",
		"ask": "From the lookout the sky over the lantern-road milestone reads clear and staying clear. Carry that word to Marlowe, so he can chalk the kind miles out under the open sky without watching the clouds between lines.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. Word from my slate: clear tonight, clear tomorrow, chalking at leisure.",
		"target_line": "Hollis read clear skies for my milestone? Good, then the chalk stays out honest. Tell him the milestone lamp answers his lookout light, mile for mile.",
		"done": "Word delivered at the milestone, and the chalk lines stood out under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "wickthread", "count": 2, "coins": 443,
	},
	"marlowe_kind_miles_for_bridgehead_thirty_fourth": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_thirty_third",
		"name": "Kind Miles Chalked for the Bridgehead",
		"ask": "I have chalked the Open Sky bridgehead into the milestone reckoning, Willa's swept stones and all. Tell her the kind miles now count the crossings kept safe for other people's roads, chalked plain for every traveller to read.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. The milestone now reckons her bridge-keeping among the kind miles, whenever your road crosses her stones.",
		"target_line": "Marlowe chalked my bridgehead into the kind miles? Then every safe crossing counts twice. Tell him the bridge lamps dip thanks toward his milestone, crossing for crossing.",
		"done": "The chalk line rests on the milestone in evening lamplight, bridgehead and road reckoned together. Marlowe left the milestone lamp lit warm for crossers and walkers alike.",
		"material": "feather", "count": 3, "coins": 444,
	},
	"willa_standard_for_camp_thirty_fourth": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_thirty_third",
		"name": "A Small Standard for the Fox Camp",
		"ask": "I mended a small ally standard with the bridgehead offcuts, and it belongs by Poppy's fox camp, where the supper stools gather. Carry it over and tell her the bridge sends its colours to keep her camp fire company.",
		"remind": "Poppy Ashkettle cooks at the fox camp. A small standard from my bridgehead cloth, to stand where the supper stools gather warm.",
		"target_line": "Willa's standard for my camp? It will stand straight by the fire. Tell her every traveller who eats here now eats under both our colours, and the camp thanks her.",
		"done": "The standard stands by the fox camp in warm lamplight, colours quiet over the supper stools. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 445,
	},
	"otto_strap_for_signal_tower_thirty_fourth": {
		"giver": "windgrass-otto", "target": "windgrass-nessa",
		"after": "otto_strap_for_streamers_thirty_third",
		"name": "A Checked Strap for the Signal Tower",
		"ask": "Nessa's spare tower ropes lean where the pulleys gather thickest, so I checked a strap twice over for their bundle. Carry it to the signal tower and tell her the courier station trusts her knots with its thanks.",
		"remind": "Nessa keeps the signal tower ropes. A checked-twice strap for the spare rope bundle, whenever your road passes under her rail.",
		"target_line": "Otto checked a strap for my ropes? Then the spares hang level and proud. Tell him the tower lantern flies thanks toward the courier station tonight.",
		"done": "The strap rests on the tower rope bundle in warm lamplight, pulleys stirring level and readable. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 446,
	},
	"nessa_line_for_note_board_thirty_fourth": {
		"giver": "windgrass-nessa", "target": "windgrass-ivo",
		"after": "nessa_line_for_courier_station_thirty_third",
		"name": "A Tower Line for the Note Board",
		"ask": "Ivo's note board frame sags a thumb's width where the weather worries it. Take him a sound tower line to brace it, and tell him the signal tower reads his pinned thanks kindly from above.",
		"remind": "Ivo keeps the Eastern Waystation note board. A sound line to brace the board frame, whenever your road rests at the waystation.",
		"target_line": "Nessa sent a brace line for my board? Then the notes stay dry for every traveller. Tell her the board lamp glows thanks, and the tower lantern is welcome at my corner.",
		"done": "The line braces the note board frame in warm lamplight, pinned thanks hanging level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 447,
	},
	"ivo_note_for_kettle_thirty_fourth": {
		"giver": "windgrass-ivo", "target": "windgrass-mabel",
		"after": "ivo_note_for_signal_tower_thirty_third",
		"name": "A Traveller's Note for the Kettle Bench",
		"ask": "A traveller pinned a thank-you note meant for Mabel's kettle bench, then walked on before delivering it. Carry it the last few steps for them, and tell her the board keeps her kindnesses where everyone can read them.",
		"remind": "Mabel tends the Eastern Waystation kettle. A traveller's thank-you note from my board, owed to her bench, whenever your road rests at the waystation.",
		"target_line": "A note for my bench, carried the last steps kindly? Then the kettle did its work. Tell Ivo the kettle sings thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the kettle bench frame in warm lamplight, read twice while the steam stirred. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 448,
	},
	"mabel_tea_for_streamers_thirty_fourth": {
		"giver": "windgrass-mabel", "target": "windgrass-sorrel",
		"after": "mabel_tea_for_note_board_thirty_third",
		"name": "Kettle Tea for the Streamer Poles",
		"ask": "Sorrel sorts the streamer ribbons until her fingers forget to be warm. Take her a flask of kettle tea to the horizon poles, and tell her the bench misses her colours when the horizon wind gets playful.",
		"remind": "Sorrel keeps the horizon streamer poles. A flask of kettle tea for ribbon-sorting hands, whenever your road follows the streamers.",
		"target_line": "Mabel's tea at my poles? Then the ribbons can wait one warm minute. Tell her the streamers fly thanks toward the bench, every evening of it.",
		"done": "The flask rests by the streamer pole frame in warm lamplight, ribbons hanging level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 449,
	},
	"sorrel_ribbon_for_courier_station_thirty_fourth": {
		"giver": "windgrass-sorrel", "target": "windgrass-otto",
		"after": "sorrel_ribbon_for_kettle_thirty_third",
		"name": "A Horizon Ribbon for the Courier Station",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Otto's courier station. Carry it to the station doorpost and tell him the station deserves to see the kind wind before the riders answer.",
		"remind": "Otto saddles couriers at the courier station. A horizon ribbon for his doorpost, so the wind reads kindly before the riders answer.",
		"target_line": "Sorrel's ribbon on my doorpost? Then every rider leaves knowing the wind's mood. Tell her the station lamp glows thanks, and her colours fly over our yard now.",
		"done": "The ribbon flies by the courier station doorpost in warm lamplight, reading the evening wind for late riders. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 450,
	},
}

## Thirty-fifth asks (wave 57): one more chain-gated errand
## per neighbour on ch5os_ask35_/ch5os_met35_/ch5os_done35_
## keys, home-side ring next offset (+2 plains / +2
## windgrass, wrapping past the giver's own door), none
## repeats the giver's thirty-fourth door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const THIRTY_FIFTH_QUESTS := {
	"poppy_supper_for_milestone_thirty_fifth": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_thirty_fourth",
		"name": "Camp Supper for the Milestone Mender",
		"ask": "Marlowe chalks kind miles until his own supper goes cold beside the milestone. Take him a camp supper parcel, still warm from my pot, and tell him the fox camp counts his road-keeping among the kindest miles of all.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A warm supper parcel from my pot, whenever your road passes his chalk lines kindly.",
		"target_line": "Poppy cooked for the milestone? Then the chalk rests one supper. Tell her the milestone lamp burns thanks toward her camp fire, mile for mile.",
		"done": "The parcel rests by the milestone in warm lamplight, eaten slow while the chalk dried. Poppy banked the camp fire low for whoever walks next.",
		"material": "mist", "count": 2, "coins": 451,
	},
	"hollis_weather_for_bridgehead_thirty_fifth": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_thirty_fourth",
		"name": "Fair Weather for the Bridgehead",
		"ask": "From the lookout the sky over the Open Sky bridgehead reads fair and settling fairer. Carry that word to Willa, so she can air the ally standards over her swept stones without watching the clouds between seams.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. Word from my slate: fair tonight, fair tomorrow, standards airing at leisure.",
		"target_line": "Hollis read fair skies for my bridgehead? Good, then the standards breathe easy. Tell him the bridge lamps answer his lookout light, crossing for crossing.",
		"done": "Word delivered at the bridgehead, and the standards aired under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "lantern_amber", "count": 3, "coins": 452,
	},
	"marlowe_kind_miles_for_camp_thirty_fifth": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_thirty_fourth",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "I have chalked Poppy's fox camp into the milestone reckoning, supper stools and all. Tell her the kind miles now count every traveller fed before the road asked anything of them, chalked plain for all to read.",
		"remind": "Poppy Ashkettle cooks at the fox camp. The milestone now reckons her suppers among the kind miles, whenever your road passes her fire.",
		"target_line": "Marlowe chalked my camp into the kind miles? Then every supper counts twice. Tell him the camp fire dips thanks toward his milestone, bowl for bowl.",
		"done": "The chalk line rests on the milestone in evening lamplight, camp and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and cooks alike.",
		"material": "bark", "count": 2, "coins": 453,
	},
	"willa_standard_for_lookout_thirty_fifth": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_thirty_fourth",
		"name": "A Small Standard for the Owl Lookout",
		"ask": "I mended a small ally standard with the bridgehead offcuts, and it belongs by Hollis's owl lookout, where the weather slate gathers. Carry it up and tell him the bridge sends its colours to keep his ladder company.",
		"remind": "Hollis Vane tends the owl lookout. A small standard from my bridgehead cloth, to stand where the weather slate gathers warm.",
		"target_line": "Willa's standard for my lookout? It will stand straight by the ladder. Tell her every sky I read now reads under both our colours, and the lookout thanks her.",
		"done": "The standard stands by the owl lookout in warm lamplight, colours quiet over the weather slate. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "stew", "count": 1, "coins": 454,
	},
	"otto_strap_for_note_board_thirty_fifth": {
		"giver": "windgrass-otto", "target": "windgrass-ivo",
		"after": "otto_strap_for_signal_tower_thirty_fourth",
		"name": "A Checked Strap for the Note Board",
		"ask": "Ivo's note board frame leans where the weather worries it most, so I checked a strap twice over for its corner. Carry it to the waystation board and tell him the courier station trusts his pinned thanks with its own.",
		"remind": "Ivo keeps the Eastern Waystation note board. A checked-twice strap for the board frame corner, whenever your road rests at the waystation.",
		"target_line": "Otto checked a strap for my board? Then the notes hang level and proud. Tell him the board lamp flies thanks toward the courier station tonight.",
		"done": "The strap rests on the note board frame in warm lamplight, pinned thanks hanging level and readable. Otto hung the courier station lamp where late riders can see it.",
		"material": "wickthread", "count": 2, "coins": 455,
	},
	"nessa_line_for_kettle_thirty_fifth": {
		"giver": "windgrass-nessa", "target": "windgrass-mabel",
		"after": "nessa_line_for_note_board_thirty_fourth",
		"name": "A Tower Line for the Kettle Bench",
		"ask": "Mabel's kettle bench awning sags a thumb's width where the steam worries it. Take her a sound tower line to brace it, and tell her the signal tower reads her bench's welcome kindly from above.",
		"remind": "Mabel tends the Eastern Waystation kettle. A sound line to brace the bench awning, whenever your road rests at the waystation.",
		"target_line": "Nessa sent a brace line for my awning? Then the bench stays dry for every traveller. Tell her the kettle sings thanks, and the tower lantern is welcome at my bench.",
		"done": "The line braces the kettle bench awning in warm lamplight, steam stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "feather", "count": 3, "coins": 456,
	},
	"ivo_note_for_streamers_thirty_fifth": {
		"giver": "windgrass-ivo", "target": "windgrass-sorrel",
		"after": "ivo_note_for_kettle_thirty_fourth",
		"name": "A Traveller's Note for the Streamer Poles",
		"ask": "A traveller pinned a thank-you note meant for Sorrel's streamer poles, then walked on before delivering it. Carry it the last stretch for them, and tell her the board keeps her colours where everyone can read them.",
		"remind": "Sorrel keeps the horizon streamer poles. A traveller's thank-you note from my board, owed to her ribbons, whenever your road follows the streamers.",
		"target_line": "A note for my poles, carried the last stretch kindly? Then the ribbons did their work. Tell Ivo the streamers fly thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the streamer pole frame in warm lamplight, read twice while the ribbons stirred. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "mist", "count": 2, "coins": 457,
	},
	"mabel_tea_for_courier_station_thirty_fifth": {
		"giver": "windgrass-mabel", "target": "windgrass-otto",
		"after": "mabel_tea_for_streamers_thirty_fourth",
		"name": "Kettle Tea for the Courier Station",
		"ask": "Otto checks straps twice over until his fingers forget to be warm. Take him a flask of kettle tea to the courier station, and tell him the bench misses his checked-twice kindness when the riders come in cold.",
		"remind": "Otto saddles couriers at the courier station. A flask of kettle tea for strap-checking hands, whenever your road passes the station yard.",
		"target_line": "Mabel's tea at my station? Then the straps can wait one warm minute. Tell her the station lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the courier station bench in warm lamplight, straps hanging level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "lantern_amber", "count": 3, "coins": 458,
	},
	"sorrel_ribbon_for_signal_tower_thirty_fifth": {
		"giver": "windgrass-sorrel", "target": "windgrass-nessa",
		"after": "sorrel_ribbon_for_courier_station_thirty_fourth",
		"name": "A Horizon Ribbon for the Signal Tower",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Nessa's signal tower rail. Carry it to the tower and tell her the tower deserves to see the kind wind before the lantern answers.",
		"remind": "Nessa keeps the signal tower ropes. A horizon ribbon for her tower rail, so the wind reads kindly before the lantern answers.",
		"target_line": "Sorrel's ribbon on my rail? Then every lantern rises knowing the wind's mood. Tell her the tower lantern glows thanks, and her colours fly over our ropes now.",
		"done": "The ribbon flies by the signal tower rail in warm lamplight, reading the evening wind for late walkers. Sorrel tied one more knot and called the horizon done.",
		"material": "bark", "count": 2, "coins": 459,
	},
}

## Thirty-sixth asks (wave 58): one more chain-gated errand
## per neighbour on ch5os_ask36_/ch5os_met36_/ch5os_done36_
## keys, home-side ring next offset (+3 plains / +3
## windgrass, wrapping past the giver's own door), none
## repeats the giver's thirty-fifth door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const THIRTY_SIXTH_QUESTS := {
	"poppy_supper_for_bridgehead_thirty_sixth": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_thirty_fifth",
		"name": "Camp Supper for the Bridgehead",
		"ask": "Willa sweeps the bridgehead stones until her own supper hour slips past unnoticed. Take her a camp supper parcel, still warm from my pot, and tell her the fox camp counts a quiet bridge among the kindest crossings of all.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. A warm supper parcel from my pot, whenever your road crosses her swept stones kindly.",
		"target_line": "Poppy cooked for the bridgehead again? Then the standards rest one supper. Tell her the bridge lamps burn thanks toward her camp fire, crossing for crossing.",
		"done": "The parcel rests by the bridgehead stones in warm lamplight, eaten slow while the small standard stirred. Poppy banked the camp fire low for whoever arrives hungry next.",
		"material": "stew", "count": 1, "coins": 460,
	},
	"hollis_weather_for_camp_thirty_sixth": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_thirty_fifth",
		"name": "Clear Weather for the Fox Camp",
		"ask": "From the lookout the sky over Poppy's fox camp reads clear and settling clearer. Carry that word down to her, so she can set the supper stools out under the open sky without watching the clouds between servings.",
		"remind": "Poppy Ashkettle cooks at the fox camp. Word from my slate: clear tonight, clear tomorrow, supper stools out at leisure.",
		"target_line": "Hollis read clear skies for my camp again? Good, then the stools go out early. Tell him the camp fire answers his lookout light, supper for supper.",
		"done": "Word delivered at the fox camp, and the stools set out under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "wickthread", "count": 2, "coins": 461,
	},
	"marlowe_kind_miles_for_lookout_thirty_sixth": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_thirty_fifth",
		"name": "Kind Miles Chalked for the Owl Lookout",
		"ask": "I have chalked Hollis's owl lookout into the milestone reckoning, weather slate and all. Tell him the kind miles now count every honest forecast that sent a traveller out fed and unhurried, chalked plain for all to read.",
		"remind": "Hollis Vane tends the owl lookout. The milestone now reckons his forecasts among the kind miles, whenever your road passes his ladder.",
		"target_line": "Marlowe chalked my lookout into the kind miles again? Then every slate counts twice. Tell him the lookout light dips thanks toward his milestone, mile for mile.",
		"done": "The chalk line rests on the milestone in evening lamplight, lookout and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and watchers alike.",
		"material": "feather", "count": 3, "coins": 462,
	},
	"willa_standard_for_milestone_thirty_sixth": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_thirty_fifth",
		"name": "A Small Standard for the Milestone",
		"ask": "I mended a small ally standard with the bridgehead offcuts, and it belongs by Marlowe's milestone, where the chalk lines gather. Carry it over and tell him the bridge sends its colours to keep his kind miles company.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A small standard from my bridgehead cloth, to stand where the chalk lines gather warm.",
		"target_line": "Willa's standard for my milestone again? It will stand straight by the chalk. Tell her every mile I reckon now reckons under both our colours, and the milestone thanks her.",
		"done": "The standard stands by the milestone in warm lamplight, colours quiet over the chalk lines. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 463,
	},
	"otto_strap_for_kettle_thirty_sixth": {
		"giver": "windgrass-otto", "target": "windgrass-mabel",
		"after": "otto_strap_for_note_board_thirty_fifth",
		"name": "A Checked Strap for the Kettle Bench",
		"ask": "Mabel's kettle bench strap frays where the steam worries it most, so I checked a sound one twice over for its corner. Carry it to the waystation bench and tell her the courier station trusts her welcome with its own.",
		"remind": "Mabel tends the Eastern Waystation kettle. A checked-twice strap for the bench corner, whenever your road rests at the waystation.",
		"target_line": "Otto checked a strap for my bench again? Then the kettle hangs level and proud. Tell him the bench lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the kettle bench frame in warm lamplight, steam stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 464,
	},
	"nessa_line_for_streamers_thirty_sixth": {
		"giver": "windgrass-nessa", "target": "windgrass-sorrel",
		"after": "nessa_line_for_kettle_thirty_fifth",
		"name": "A Tower Line for the Streamer Poles",
		"ask": "Sorrel's streamer pole line sags a thumb's width where the wind worries it. Take her a sound tower line to brace it, and tell her the signal tower reads her ribbons' welcome kindly from above.",
		"remind": "Sorrel keeps the horizon streamer poles. A sound line to brace the pole frame, whenever your road follows the streamers home.",
		"target_line": "Nessa sent a brace line for my poles again? Then the ribbons fly level for every traveller. Tell her the streamers sing thanks, and the tower lantern is welcome at my poles.",
		"done": "The line braces the streamer pole frame in warm lamplight, ribbons stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 465,
	},
	"ivo_note_for_courier_station_thirty_sixth": {
		"giver": "windgrass-ivo", "target": "windgrass-otto",
		"after": "ivo_note_for_streamers_thirty_fifth",
		"name": "A Traveller's Note for the Courier Station",
		"ask": "A traveller pinned a thank-you note meant for Otto's courier station, then rode on before delivering it. Carry it the last stretch for them, and tell him the board keeps his checked-twice kindness where everyone can read it.",
		"remind": "Otto saddles couriers at the courier station. A traveller's thank-you note from my board, owed to his straps, whenever your road passes the station yard.",
		"target_line": "A note for my station, carried the last stretch kindly again? Then the straps did their work. Tell Ivo the station lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the courier station bench in warm lamplight, read twice while the straps hung level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 466,
	},
	"mabel_tea_for_signal_tower_thirty_sixth": {
		"giver": "windgrass-mabel", "target": "windgrass-nessa",
		"after": "mabel_tea_for_courier_station_thirty_fifth",
		"name": "Kettle Tea for the Signal Tower",
		"ask": "Nessa minds her knots until her fingers forget to be warm. Take her a flask of kettle tea up to the signal tower, and tell her the bench misses her steady lantern when the riders come in cold.",
		"remind": "Nessa keeps the signal tower ropes. A flask of kettle tea for knot-minding hands, whenever your road passes beneath the tower.",
		"target_line": "Mabel's tea at my tower again? Then the ropes can wait one warm minute. Tell her the tower lantern glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the signal tower rope coils in warm lamplight, knots hanging level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 467,
	},
	"sorrel_ribbon_for_note_board_thirty_sixth": {
		"giver": "windgrass-sorrel", "target": "windgrass-ivo",
		"after": "sorrel_ribbon_for_signal_tower_thirty_fifth",
		"name": "A Horizon Ribbon for the Note Board",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Ivo's note board frame. Carry it to the board and tell him the poles deserve to see the kind wind before the notes answer.",
		"remind": "Ivo keeps the Eastern Waystation note board. A horizon ribbon for his board frame, so the wind reads kindly before the notes answer.",
		"target_line": "Sorrel's ribbon on my frame again? Then every note hangs knowing the wind's mood. Tell her the board lamp glows thanks, and her colours fly over our pinned thanks now.",
		"done": "The ribbon flies by the note board frame in warm lamplight, reading the evening wind for late walkers, a Chorling humming somewhere along the poles. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 468,
	},
}

## Thirty-seventh asks (wave 59): one more chain-gated errand
## per neighbour on ch5os_ask37_/ch5os_met37_/ch5os_done37_
## keys, home-side ring next offset (+1 plains, wrapping past
## the giver's own door / +4 windgrass), none repeats the
## giver's thirty-sixth door, targets once. Every giver has
## long since visited every other door, so these are
## home-side revisits, neighbour to neighbour.
const THIRTY_SEVENTH_QUESTS := {
	"poppy_supper_for_lookout_thirty_seventh": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_thirty_sixth",
		"name": "Camp Supper for the Owl Lookout",
		"ask": "Hollis reads the weather until his own supper goes cold beside the slate. Take him a camp supper parcel, still warm from my pot, and tell him the fox camp counts his honest forecasts among the kindest miles of all.",
		"remind": "Hollis Vane tends the owl lookout. A warm supper parcel from my pot, whenever your road passes his ladder kindly.",
		"target_line": "Poppy cooked for the lookout again? Then the slate rests one supper. Tell her the lookout light burns thanks toward her camp fire, forecast for forecast.",
		"done": "The parcel rests by the lookout ladder in warm lamplight, eaten slow while the evening sky settled. Poppy banked the camp fire low for whoever climbs down hungry next.",
		"material": "mist", "count": 2, "coins": 469,
	},
	"hollis_weather_for_milestone_thirty_seventh": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_thirty_sixth",
		"name": "Fair Weather for the Milestone",
		"ask": "From the lookout the sky over Marlowe's milestone reads fair and settling fairer. Carry that word down to him, so he can chalk the kind miles fresh without watching the clouds between lines.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. Word from my slate: fair tonight, fair tomorrow, chalking at leisure.",
		"target_line": "Hollis read fair skies for my milestone again? Good, then the chalk goes on dry. Tell him the milestone lamp answers his lookout light, mile for mile.",
		"done": "Word delivered at the milestone, and the chalk lines dried under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "lantern_amber", "count": 3, "coins": 470,
	},
	"marlowe_kind_miles_for_bridgehead_thirty_seventh": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_thirty_sixth",
		"name": "Kind Miles Chalked for the Bridgehead",
		"ask": "I have chalked Willa's bridgehead into the milestone reckoning, swept stones and all. Tell her the kind miles now count every quiet crossing kept safe for strangers, chalked plain for all to read.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. The milestone now reckons her crossings among the kind miles, whenever your road passes her stones.",
		"target_line": "Marlowe chalked my bridgehead into the kind miles again? Then every crossing counts twice. Tell him the bridge lamps dip thanks toward his milestone, stone for stone.",
		"done": "The chalk line rests on the milestone in evening lamplight, bridge and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and keepers alike.",
		"material": "bark", "count": 2, "coins": 471,
	},
	"willa_standard_for_camp_thirty_seventh": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_thirty_sixth",
		"name": "A Small Standard for the Fox Camp",
		"ask": "I mended a small ally standard with the bridgehead offcuts, and it belongs by Poppy's fox camp, where the supper stools gather. Carry it over and tell her the bridge sends its colours to keep her fire company.",
		"remind": "Poppy Ashkettle cooks at the fox camp. A small standard from my bridgehead cloth, to stand where the supper stools gather warm.",
		"target_line": "Willa's standard for my camp again? It will stand straight by the stools. Tell her every supper I serve now serves under both our colours, and the camp thanks her.",
		"done": "The standard stands by the fox camp in warm lamplight, colours quiet over the supper stools. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "stew", "count": 1, "coins": 472,
	},
	"otto_strap_for_streamers_thirty_seventh": {
		"giver": "windgrass-otto", "target": "windgrass-sorrel",
		"after": "otto_strap_for_kettle_thirty_sixth",
		"name": "A Checked Strap for the Streamer Poles",
		"ask": "Sorrel's streamer pole strap frays where the wind worries it most, so I checked a sound one twice over for its corner. Carry it to the poles and tell her the courier station trusts her ribbons with its own.",
		"remind": "Sorrel keeps the horizon streamer poles. A checked-twice strap for the pole frame corner, whenever your road follows the streamers.",
		"target_line": "Otto checked a strap for my poles again? Then the ribbons hang level and proud. Tell him the streamers fly thanks toward the courier station tonight.",
		"done": "The strap rests on the streamer pole frame in warm lamplight, ribbons stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "wickthread", "count": 2, "coins": 473,
	},
	"nessa_line_for_courier_station_thirty_seventh": {
		"giver": "windgrass-nessa", "target": "windgrass-otto",
		"after": "nessa_line_for_streamers_thirty_sixth",
		"name": "A Tower Line for the Courier Station",
		"ask": "Otto's courier station awning sags a thumb's width where the yard wind worries it. Take him a sound tower line to brace it, and tell him the signal tower reads his station's welcome kindly from above.",
		"remind": "Otto saddles couriers at the courier station. A sound line to brace the yard awning, whenever your road passes the station yard.",
		"target_line": "Nessa sent a brace line for my awning again? Then the yard stays dry for every rider. Tell her the station lamp glows thanks, and the tower lantern is welcome at my bench.",
		"done": "The line braces the courier station awning in warm lamplight, straps hanging level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "feather", "count": 3, "coins": 474,
	},
	"ivo_note_for_signal_tower_thirty_seventh": {
		"giver": "windgrass-ivo", "target": "windgrass-nessa",
		"after": "ivo_note_for_courier_station_thirty_sixth",
		"name": "A Traveller's Note for the Signal Tower",
		"ask": "A traveller pinned a thank-you note meant for Nessa's signal tower, then walked on before delivering it. Carry it the last stretch for them, and tell her the board keeps her steady lantern where everyone can read it.",
		"remind": "Nessa keeps the signal tower ropes. A traveller's thank-you note from my board, owed to her lantern, whenever your road passes beneath the tower.",
		"target_line": "A note for my tower, carried the last stretch kindly again? Then the lantern did its work. Tell Ivo the tower light glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the signal tower rope coils in warm lamplight, read twice while the lantern stirred. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "mist", "count": 2, "coins": 475,
	},
	"mabel_tea_for_note_board_thirty_seventh": {
		"giver": "windgrass-mabel", "target": "windgrass-ivo",
		"after": "mabel_tea_for_signal_tower_thirty_sixth",
		"name": "Kettle Tea for the Note Board",
		"ask": "Ivo pins and re-pins the travellers' thanks until his fingers forget to be warm. Take him a flask of kettle tea to the note board, and tell him the bench misses his warmest reading when the riders come in cold.",
		"remind": "Ivo keeps the Eastern Waystation note board. A flask of kettle tea for pin-minding hands, whenever your road rests at the waystation.",
		"target_line": "Mabel's tea at my board again? Then the notes can wait one warm minute. Tell her the board lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the note board frame in warm lamplight, pinned thanks hanging level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "lantern_amber", "count": 3, "coins": 476,
	},
	"sorrel_ribbon_for_kettle_thirty_seventh": {
		"giver": "windgrass-sorrel", "target": "windgrass-mabel",
		"after": "sorrel_ribbon_for_note_board_thirty_sixth",
		"name": "A Horizon Ribbon for the Kettle Bench",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Mabel's kettle bench. Carry it to the bench and tell her the poles deserve to see the kind wind before the kettle answers, a Chorling humming somewhere along the ribbons.",
		"remind": "Mabel tends the Eastern Waystation kettle. A horizon ribbon for her bench frame, so the wind reads kindly before the kettle answers.",
		"target_line": "Sorrel's ribbon on my bench again? Then every cup pours knowing the wind's mood. Tell her the kettle sings thanks, and her colours fly over our bench now.",
		"done": "The ribbon flies by the kettle bench frame in warm lamplight, reading the evening wind for late walkers. Sorrel tied one more knot and called the horizon done.",
		"material": "bark", "count": 2, "coins": 477,
	},
}

## Thirty-eighth asks (wave 60): one more chain-gated errand
## per neighbour on ch5os_ask38_/ch5os_met38_/ch5os_done38_
## keys, home-side ring next offset (+2 plains / +1 windgrass),
## none repeats the giver's thirty-seventh door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const THIRTY_EIGHTH_QUESTS := {
	"poppy_supper_for_milestone_thirty_eighth": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_thirty_seventh",
		"name": "Camp Supper for the Milestone",
		"ask": "Marlowe chalks kind miles until his own supper goes cold beside the milestone. Take him a camp supper parcel, still warm from my pot, and tell him the fox camp counts his honest reckoning among the kindest miles of all.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A warm supper parcel from my pot, whenever your road passes his chalk kindly.",
		"target_line": "Poppy cooked for the milestone again? Then the chalk rests one supper. Tell her the milestone lamp burns thanks toward her camp fire, mile for mile.",
		"done": "The parcel rests by the milestone in warm lamplight, eaten slow while the evening road settled. Poppy banked the camp fire low for whoever walks in hungry next.",
		"material": "stew", "count": 1, "coins": 478,
	},
	"hollis_weather_for_bridgehead_thirty_eighth": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_thirty_seventh",
		"name": "Fair Weather for the Bridgehead",
		"ask": "From the lookout the sky over Willa's bridgehead reads fair and settling fairer. Carry that word down to her, so she can sweep the crossing stones fresh without watching the clouds between strokes.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. Word from my slate: fair tonight, fair tomorrow, sweeping at leisure.",
		"target_line": "Hollis read fair skies for my bridgehead again? Good, then the stones sweep dry. Tell him the bridge lamps answer his lookout light, crossing for crossing.",
		"done": "Word delivered at the bridgehead, and the swept stones dried under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "wickthread", "count": 2, "coins": 479,
	},
	"marlowe_kind_miles_for_camp_thirty_eighth": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_thirty_seventh",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "I have chalked Poppy's fox camp into the milestone reckoning, supper stools and all. Tell her the kind miles now count every warm meal shared with strangers, chalked plain for all to read.",
		"remind": "Poppy Ashkettle cooks at the fox camp. The milestone now reckons her suppers among the kind miles, whenever your road passes her fire.",
		"target_line": "Marlowe chalked my camp into the kind miles again? Then every supper counts twice. Tell him the camp fire dips thanks toward his milestone, stool for stool.",
		"done": "The chalk line rests on the milestone in evening lamplight, camp and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and cooks alike.",
		"material": "feather", "count": 3, "coins": 480,
	},
	"willa_standard_for_lookout_thirty_eighth": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_thirty_seventh",
		"name": "A Small Standard for the Owl Lookout",
		"ask": "I mended a small ally standard with the bridgehead offcuts, and it belongs by Hollis's owl lookout, where the weather slate gathers. Carry it up and tell him the bridge sends its colours to keep his forecasts company.",
		"remind": "Hollis Vane tends the owl lookout. A small standard from my bridgehead cloth, to stand where the weather slate gathers warm.",
		"target_line": "Willa's standard for my lookout again? It will stand straight by the slate. Tell her every forecast I read now reads under both our colours, and the lookout thanks her.",
		"done": "The standard stands by the owl lookout in warm lamplight, colours quiet over the weather slate. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 481,
	},
	"otto_strap_for_signal_tower_thirty_eighth": {
		"giver": "windgrass-otto", "target": "windgrass-nessa",
		"after": "otto_strap_for_streamers_thirty_seventh",
		"name": "A Checked Strap for the Signal Tower",
		"ask": "Nessa's signal tower strap frays where the ropes worry it most, so I checked a sound one twice over for its corner. Carry it to the tower and tell her the courier station trusts her lantern with its own.",
		"remind": "Nessa keeps the signal tower ropes. A checked-twice strap for the tower frame corner, whenever your road passes beneath the lantern.",
		"target_line": "Otto checked a strap for my tower again? Then the ropes hang level and proud. Tell him the tower light glows thanks toward the courier station tonight.",
		"done": "The strap rests on the signal tower frame in warm lamplight, ropes stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 482,
	},
	"nessa_line_for_note_board_thirty_eighth": {
		"giver": "windgrass-nessa", "target": "windgrass-ivo",
		"after": "nessa_line_for_courier_station_thirty_seventh",
		"name": "A Tower Line for the Note Board",
		"ask": "Ivo's note board awning sags a thumb's width where the yard wind worries it. Take him a sound tower line to brace it, and tell him the signal tower reads his pinned thanks kindly from above.",
		"remind": "Ivo keeps the Eastern Waystation note board. A sound line to brace the board awning, whenever your road rests at the waystation.",
		"target_line": "Nessa sent a brace line for my awning again? Then the notes stay dry for every reader. Tell her the board lamp glows thanks, and the tower lantern is welcome at my frame.",
		"done": "The line braces the note board awning in warm lamplight, pinned thanks hanging level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 483,
	},
	"ivo_note_for_kettle_thirty_eighth": {
		"giver": "windgrass-ivo", "target": "windgrass-mabel",
		"after": "ivo_note_for_signal_tower_thirty_seventh",
		"name": "A Traveller's Note for the Kettle Bench",
		"ask": "A traveller pinned a thank-you note meant for Mabel's kettle bench, then walked on before delivering it. Carry it the last stretch for them, and tell her the board keeps her steady kettle where everyone can read it.",
		"remind": "Mabel tends the Eastern Waystation kettle. A traveller's thank-you note from my board, owed to her bench, whenever your road rests at the waystation.",
		"target_line": "A note for my bench, carried the last stretch kindly again? Then the kettle did its work. Tell Ivo the bench lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the kettle bench in warm lamplight, read twice while the kettle stirred. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 484,
	},
	"mabel_tea_for_streamers_thirty_eighth": {
		"giver": "windgrass-mabel", "target": "windgrass-sorrel",
		"after": "mabel_tea_for_note_board_thirty_seventh",
		"name": "Kettle Tea for the Streamer Poles",
		"ask": "Sorrel ties and re-ties the horizon ribbons until her fingers forget to be warm. Take her a flask of kettle tea to the streamer poles, and tell her the bench misses her kindest colours when the riders come in cold.",
		"remind": "Sorrel keeps the horizon streamer poles. A flask of kettle tea for ribbon-tying hands, whenever your road follows the streamers.",
		"target_line": "Mabel's tea at my poles again? Then the ribbons can wait one warm minute. Tell her the streamers fly thanks toward the bench, every evening of it.",
		"done": "The flask rests by the streamer pole frame in warm lamplight, ribbons hanging level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 485,
	},
	"sorrel_ribbon_for_courier_station_thirty_eighth": {
		"giver": "windgrass-sorrel", "target": "windgrass-otto",
		"after": "sorrel_ribbon_for_kettle_thirty_seventh",
		"name": "A Horizon Ribbon for the Courier Station",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Otto's courier station yard. Carry it to the station and tell him the poles deserve to see the kind wind before the riders answer, a Chorling humming somewhere along the ribbons.",
		"remind": "Otto saddles couriers at the courier station. A horizon ribbon for his yard frame, so the wind reads kindly before the riders answer.",
		"target_line": "Sorrel's ribbon on my yard again? Then every rider leaves knowing the wind's mood. Tell her the station lamp glows thanks, and her colours fly over our yard now.",
		"done": "The ribbon flies by the courier station frame in warm lamplight, reading the evening wind for late riders. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 486,
	},
}

## Thirty-ninth asks (wave 61): one more chain-gated errand
## per neighbour on ch5os_ask39_/ch5os_met39_/ch5os_done39_
## keys, home-side ring next offset (+3 plains / +2 windgrass),
## none repeats the giver's thirty-eighth door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const THIRTY_NINTH_QUESTS := {
	"poppy_supper_for_bridgehead_thirty_ninth": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_thirty_eighth",
		"name": "A Warm Supper for the Bridgehead",
		"ask": "Willa sweeps the bridgehead until the lamps come on and her own supper hour goes by. Take her a camp supper parcel, still warm from my pot, and tell her the fox camp sends it with thanks for every quiet crossing.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. A warm supper parcel from my pot, whenever your road crosses her swept stones.",
		"target_line": "Poppy cooked for the bridgehead again? Then the broom rests and the standards keep watch. Tell her the bridge lamps burn thanks toward her camp fire tonight.",
		"done": "The parcel rests by the bridgehead stones in warm lamplight, eaten slow while the standards stirred overhead. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "stew", "count": 1, "coins": 487,
	},
	"hollis_weather_for_camp_thirty_ninth": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_thirty_eighth",
		"name": "Kind Weather for the Fox Camp",
		"ask": "From the lookout the sky over Poppy's fox camp reads kind and settling kinder. Carry that word down to her, so she can leave the supper stools out and the pot uncovered without a glance at the clouds.",
		"remind": "Poppy Ashkettle cooks at the fox camp. Word from my slate: kind tonight, kind tomorrow, stools out and pot uncovered.",
		"target_line": "Hollis read kind skies for my camp again? Good, then supper stays under the open sky. Tell him the camp fire answers his lookout light, meal for meal.",
		"done": "Word delivered at the fox camp, and the stools stayed out under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "wickthread", "count": 2, "coins": 488,
	},
	"marlowe_kind_miles_for_lookout_thirty_ninth": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_thirty_eighth",
		"name": "Kind Miles Chalked for the Lookout",
		"ask": "I have chalked Hollis's owl lookout into the milestone reckoning once more, weather slate and all. Tell him the kind miles count every honest forecast that sent a traveller out unhurried, chalked plain for all to read.",
		"remind": "Hollis Vane tends the owl lookout. The milestone reckons his forecasts among the kind miles, whenever your road passes his ladder.",
		"target_line": "Marlowe chalked my lookout into the kind miles again? Then every slate counts twice over. Tell him the lookout light dips thanks toward his milestone.",
		"done": "The chalk line rests on the milestone in evening lamplight, lookout and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and watchers alike.",
		"material": "feather", "count": 3, "coins": 489,
	},
	"willa_standard_for_milestone_thirty_ninth": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_thirty_eighth",
		"name": "A Small Standard for the Milestone",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Marlowe's milestone where the chalk lines gather. Carry it over and tell him the bridge sends its colours to keep his kind miles company.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A small standard from my bridgehead cloth, to stand where the chalk lines gather.",
		"target_line": "Willa's standard for my milestone again? It will stand straight by the chalk. Tell her every mile I reckon now reckons under both our colours, and the milestone thanks her.",
		"done": "The standard stands by the milestone in warm lamplight, colours quiet over the chalk lines. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 490,
	},
	"otto_strap_for_note_board_thirty_ninth": {
		"giver": "windgrass-otto", "target": "windgrass-ivo",
		"after": "otto_strap_for_signal_tower_thirty_eighth",
		"name": "A Checked Strap for the Note Board",
		"ask": "Ivo's note board strap frays where the pinned cards worry it most, so I checked a sound one twice over for its frame. Carry it to the waystation board and tell him the courier station trusts his pinned thanks with its own.",
		"remind": "Ivo keeps the Eastern Waystation note board. A checked-twice strap for the board frame, whenever your road rests at the waystation.",
		"target_line": "Otto checked a strap for my board again? Then the notes hang level and proud. Tell him the board lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the note board frame in warm lamplight, pinned thanks stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 491,
	},
	"nessa_line_for_kettle_thirty_ninth": {
		"giver": "windgrass-nessa", "target": "windgrass-mabel",
		"after": "nessa_line_for_note_board_thirty_eighth",
		"name": "A Tower Line for the Kettle Bench",
		"ask": "Mabel's kettle bench line sags a thumb's width where the steam worries it. Take her a sound tower line to brace it, and tell her the signal tower reads her bench's welcome kindly from above.",
		"remind": "Mabel tends the Eastern Waystation kettle. A sound line to brace the bench frame, whenever your road rests at the waystation.",
		"target_line": "Nessa sent a brace line for my bench again? Then the kettle hangs level for every rider. Tell her the bench lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the kettle bench frame in warm lamplight, steam stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 492,
	},
	"ivo_note_for_streamers_thirty_ninth": {
		"giver": "windgrass-ivo", "target": "windgrass-sorrel",
		"after": "ivo_note_for_kettle_thirty_eighth",
		"name": "A Traveller's Note for the Streamer Poles",
		"ask": "A traveller pinned a thank-you note meant for Sorrel's streamer poles, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her ribbons' welcome where everyone can read it.",
		"remind": "Sorrel keeps the horizon streamer poles. A traveller's thank-you note from my board, owed to her ribbons, whenever your road follows the streamers.",
		"target_line": "A note for my poles, carried the last stretch kindly again? Then the ribbons did their work. Tell Ivo the streamers fly thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the streamer pole frame in warm lamplight, read twice while the ribbons stirred. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 493,
	},
	"mabel_tea_for_courier_station_thirty_ninth": {
		"giver": "windgrass-mabel", "target": "windgrass-otto",
		"after": "mabel_tea_for_streamers_thirty_eighth",
		"name": "Kettle Tea for the Courier Station",
		"ask": "Otto checks his straps until his fingers forget to be warm. Take him a flask of kettle tea to the courier station, and tell him the bench misses his steady lamp when the riders come in cold.",
		"remind": "Otto saddles couriers at the courier station. A flask of kettle tea for strap-checking hands, whenever your road passes the station yard.",
		"target_line": "Mabel's tea at my station again? Then the straps can wait one warm minute. Tell her the station lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the courier station bench in warm lamplight, straps hanging level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 494,
	},
	"sorrel_ribbon_for_signal_tower_thirty_ninth": {
		"giver": "windgrass-sorrel", "target": "windgrass-nessa",
		"after": "sorrel_ribbon_for_courier_station_thirty_eighth",
		"name": "A Horizon Ribbon for the Signal Tower",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Nessa's signal tower frame. Carry it up and tell her the poles deserve to see the kind wind before the lantern answers, a Chorling humming somewhere along the ribbons.",
		"remind": "Nessa keeps the signal tower ropes. A horizon ribbon for her tower frame, so the wind reads kindly before the lantern answers.",
		"target_line": "Sorrel's ribbon on my frame again? Then every rope hangs knowing the wind's mood. Tell her the tower light glows thanks, and her colours fly over our lantern now.",
		"done": "The ribbon flies by the signal tower frame in warm lamplight, reading the evening wind for late walkers. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 495,
	},
}

## Fortieth asks (wave 62): one more chain-gated errand
## per neighbour on ch5os_ask40_/ch5os_met40_/ch5os_done40_
## keys, home-side ring next offset (+1 plains wrapping
## past the giver's own door / +3 windgrass), none repeats
## the giver's thirty-ninth door, targets once. Every giver
## has long since visited every other door, so these are
## home-side revisits, neighbour to neighbour.
const FORTIETH_QUESTS := {
	"poppy_supper_for_lookout_fortieth": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_thirty_ninth",
		"name": "A Warm Supper for the Lookout",
		"ask": "Hollis reads the sky from his owl lookout until his own supper hour slips past unnoticed. Take him a camp supper parcel, still warm from my pot, and tell him the fox camp thanks every honest forecast that sent us out unhurried.",
		"remind": "Hollis Vane tends the owl lookout. A warm supper parcel from my pot, whenever your road passes his ladder kindly.",
		"target_line": "Poppy cooked for the lookout again? Then the slate rests and supper comes first. Tell her the lookout light burns thanks toward her camp fire tonight.",
		"done": "The parcel rests by the lookout ladder in warm lamplight, eaten slow while the evening sky settled kind. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "mist", "count": 2, "coins": 496,
	},
	"hollis_weather_for_milestone_fortieth": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_thirty_ninth",
		"name": "Kind Weather for the Milestone",
		"ask": "From the lookout the sky over Marlowe's milestone reads kind and settling kinder. Carry that word down to him, so he can chalk the kind miles in the open without watching the clouds between lines.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. Word from my slate: kind tonight, kind tomorrow, chalk out at leisure.",
		"target_line": "Hollis read kind skies for my milestone again? Good, then the chalk stays out. Tell him the milestone lamp answers his lookout light, mile for mile.",
		"done": "Word delivered at the milestone, and the chalk lines stayed out under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "lantern_amber", "count": 3, "coins": 497,
	},
	"marlowe_kind_miles_for_bridgehead_fortieth": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_thirty_ninth",
		"name": "Kind Miles Chalked for the Bridgehead",
		"ask": "I have chalked Willa's bridgehead into the milestone reckoning once more, swept stones and all. Tell her the kind miles count every quiet crossing her broom ever kept, chalked plain for all to read.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. The milestone reckons her crossings among the kind miles, whenever your road crosses her stones.",
		"target_line": "Marlowe chalked my bridgehead into the kind miles again? Then every swept stone counts twice. Tell him the bridge lamps dip thanks toward his milestone.",
		"done": "The chalk line rests on the milestone in evening lamplight, bridgehead and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and keepers alike.",
		"material": "bark", "count": 2, "coins": 498,
	},
	"willa_standard_for_camp_fortieth": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_thirty_ninth",
		"name": "A Small Standard for the Fox Camp",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Poppy's fox camp where the supper stools gather. Carry it over and tell her the bridge sends its colours to keep her camp fire company.",
		"remind": "Poppy Ashkettle cooks at the fox camp. A small standard from my bridgehead cloth, to stand where the supper stools gather.",
		"target_line": "Willa's standard for my camp again? It will stand straight by the stools. Tell her every supper I serve now serves under both our colours, and the camp thanks her.",
		"done": "The standard stands by the fox camp in warm lamplight, colours quiet over the supper stools. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "stew", "count": 1, "coins": 499,
	},
	"otto_strap_for_kettle_fortieth": {
		"giver": "windgrass-otto", "target": "windgrass-mabel",
		"after": "otto_strap_for_note_board_thirty_ninth",
		"name": "A Checked Strap for the Kettle Bench",
		"ask": "Mabel's kettle bench strap frays where the steam worries it most, so I checked a sound one twice over for its corner. Carry it to the waystation bench and tell her the courier station trusts her welcome with its own.",
		"remind": "Mabel tends the Eastern Waystation kettle. A checked-twice strap for the bench corner, whenever your road rests at the waystation.",
		"target_line": "Otto checked a strap for my bench again? Then the kettle hangs level and proud. Tell him the bench lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the kettle bench frame in warm lamplight, steam stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "wickthread", "count": 2, "coins": 500,
	},
	"nessa_line_for_streamers_fortieth": {
		"giver": "windgrass-nessa", "target": "windgrass-sorrel",
		"after": "nessa_line_for_kettle_thirty_ninth",
		"name": "A Tower Line for the Streamer Poles",
		"ask": "Sorrel's streamer pole line sags a thumb's width where the wind worries it. Take her a sound tower line to brace it, and tell her the signal tower reads her ribbons' welcome kindly from above.",
		"remind": "Sorrel keeps the horizon streamer poles. A sound line to brace the pole frame, whenever your road follows the streamers home.",
		"target_line": "Nessa sent a brace line for my poles again? Then the ribbons fly level for every traveller. Tell her the streamers sing thanks, and the tower lantern is welcome at my poles.",
		"done": "The line braces the streamer pole frame in warm lamplight, ribbons stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "feather", "count": 3, "coins": 501,
	},
	"ivo_note_for_courier_station_fortieth": {
		"giver": "windgrass-ivo", "target": "windgrass-otto",
		"after": "ivo_note_for_streamers_thirty_ninth",
		"name": "A Traveller's Note for the Courier Station",
		"ask": "A traveller pinned a thank-you note meant for Otto's courier station, then rode on before delivering it. Carry it the last stretch for them, and tell him the board keeps his checked-twice kindness where everyone can read it.",
		"remind": "Otto saddles couriers at the courier station. A traveller's thank-you note from my board, owed to his straps, whenever your road passes the station yard.",
		"target_line": "A note for my station, carried the last stretch kindly again? Then the straps did their work. Tell Ivo the station lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the courier station bench in warm lamplight, read twice while the straps hung level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "mist", "count": 2, "coins": 502,
	},
	"mabel_tea_for_signal_tower_fortieth": {
		"giver": "windgrass-mabel", "target": "windgrass-nessa",
		"after": "mabel_tea_for_courier_station_thirty_ninth",
		"name": "Kettle Tea for the Signal Tower",
		"ask": "Nessa minds her knots until her fingers forget to be warm. Take her a flask of kettle tea up to the signal tower, and tell her the bench misses her steady lantern when the riders come in cold.",
		"remind": "Nessa keeps the signal tower ropes. A flask of kettle tea for knot-minding hands, whenever your road passes beneath the tower.",
		"target_line": "Mabel's tea at my tower again? Then the ropes can wait one warm minute. Tell her the tower lantern glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the signal tower rope coils in warm lamplight, knots hanging level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "lantern_amber", "count": 3, "coins": 503,
	},
	"sorrel_ribbon_for_note_board_fortieth": {
		"giver": "windgrass-sorrel", "target": "windgrass-ivo",
		"after": "sorrel_ribbon_for_signal_tower_thirty_ninth",
		"name": "A Horizon Ribbon for the Note Board",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Ivo's note board frame. Carry it to the board and tell him the poles deserve to see the kind wind before the notes answer, a Chorling humming somewhere along the ribbons.",
		"remind": "Ivo keeps the Eastern Waystation note board. A horizon ribbon for his board frame, so the wind reads kindly before the notes answer.",
		"target_line": "Sorrel's ribbon on my frame again? Then every note hangs knowing the wind's mood. Tell her the board lamp glows thanks, and her colours fly over our pinned thanks now.",
		"done": "The ribbon flies by the note board frame in warm lamplight, reading the evening wind for late walkers. Sorrel tied one more knot and called the horizon done.",
		"material": "bark", "count": 2, "coins": 504,
	},
}

## Forty-first asks (wave 63): one more chain-gated errand
## per neighbour on ch5os_ask41_/ch5os_met41_/ch5os_done41_
## keys, home-side ring next offset (+2 plains / +4
## windgrass), none repeats the giver's fortieth door,
## targets once. Every giver has long since visited every
## other door, so these are home-side revisits, neighbour
## to neighbour.
const FORTY_FIRST_QUESTS := {
	"poppy_supper_for_milestone_forty_first": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_fortieth",
		"name": "A Warm Supper for the Milestone",
		"ask": "Marlowe chalks his kind miles long past the hour his stomach keeps, so I packed a supper parcel still warm from the camp pot. Take it to the milestone and tell him the fox camp counts his road-keeping among the kindest miles of all.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A warm supper parcel from my pot, whenever your road passes his chalk kindly.",
		"target_line": "Poppy cooked for the milestone again? Then the chalk rests and supper comes first. Tell her the milestone lamp burns thanks toward her camp fire tonight.",
		"done": "The parcel rests by the milestone in warm lamplight, eaten slow while the chalk lines dried kind. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "stew", "count": 1, "coins": 505,
	},
	"hollis_weather_for_bridgehead_forty_first": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_fortieth",
		"name": "Kind Weather for the Bridgehead",
		"ask": "From the lookout the sky over Willa's bridgehead reads clear and settling clearer. Carry that word down to her, so she can sweep her stones in the open and hang the small standards without watching the clouds between strokes.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. Word from my slate: clear tonight, clear tomorrow, sweep out at leisure.",
		"target_line": "Hollis read kind skies for my bridgehead again? Good, then the broom stays out. Tell him the bridge lamps answer his lookout light, stone for stone.",
		"done": "Word delivered at the bridgehead, and the broom stayed out under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "wickthread", "count": 2, "coins": 506,
	},
	"marlowe_kind_miles_for_camp_forty_first": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_fortieth",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "I have chalked Poppy's fox camp into the milestone reckoning once more, supper stools and all. Tell her the kind miles count every warm welcome her pot ever kept, chalked plain for all to read.",
		"remind": "Poppy Ashkettle cooks at the fox camp. The milestone reckons her welcomes among the kind miles, whenever your road passes her fire.",
		"target_line": "Marlowe chalked my camp into the kind miles again? Then every supper counts twice. Tell him the camp fire dips thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, camp and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and cooks alike.",
		"material": "feather", "count": 3, "coins": 507,
	},
	"willa_standard_for_lookout_forty_first": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_fortieth",
		"name": "A Small Standard for the Lookout",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Hollis's owl lookout where the weather slate rests. Carry it up and tell him the bridge sends its colours to keep his long watch company.",
		"remind": "Hollis Vane tends the owl lookout. A small standard from my bridgehead cloth, to stand where the weather slate rests.",
		"target_line": "Willa's standard for my lookout again? It will stand straight by the slate. Tell her every forecast I chalk now flies under both our colours, and the lookout thanks her.",
		"done": "The standard stands by the lookout in warm lamplight, colours quiet over the weather slate. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 508,
	},
	"otto_strap_for_streamers_forty_first": {
		"giver": "windgrass-otto", "target": "windgrass-sorrel",
		"after": "otto_strap_for_kettle_fortieth",
		"name": "A Checked Strap for the Streamer Poles",
		"ask": "Sorrel's streamer pole strap frays where the wind worries it most, so I checked a sound one twice over for its frame. Carry it to the horizon poles and tell her the courier station trusts her welcome with its own.",
		"remind": "Sorrel keeps the horizon streamer poles. A checked-twice strap for the pole frame, whenever your road follows the streamers home.",
		"target_line": "Otto checked a strap for my poles again? Then the ribbons hang level and proud. Tell him the streamers glow thanks toward the courier station tonight.",
		"done": "The strap rests on the streamer pole frame in warm lamplight, ribbons stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 509,
	},
	"nessa_line_for_courier_station_forty_first": {
		"giver": "windgrass-nessa", "target": "windgrass-otto",
		"after": "nessa_line_for_streamers_fortieth",
		"name": "A Tower Line for the Courier Station",
		"ask": "Otto's courier station line sags a thumb's width where the saddles worry it. Take him a sound tower line to brace it, and tell him the signal tower reads his checked-twice kindness kindly from above.",
		"remind": "Otto saddles couriers at the courier station. A sound line to brace the station frame, whenever your road passes the station yard.",
		"target_line": "Nessa sent a brace line for my station again? Then the straps hang level for every rider. Tell her the station lamp glows thanks, and the tower lantern is welcome at my yard.",
		"done": "The line braces the courier station frame in warm lamplight, straps hanging level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 510,
	},
	"ivo_note_for_signal_tower_forty_first": {
		"giver": "windgrass-ivo", "target": "windgrass-nessa",
		"after": "ivo_note_for_courier_station_fortieth",
		"name": "A Traveller's Note for the Signal Tower",
		"ask": "A traveller pinned a thank-you note meant for Nessa's signal tower, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her steady lantern where everyone can read it.",
		"remind": "Nessa keeps the signal tower ropes. A traveller's thank-you note from my board, owed to her lantern, whenever your road passes beneath the tower.",
		"target_line": "A note for my tower, carried the last stretch kindly again? Then the lantern did its work. Tell Ivo the tower light glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the signal tower rope coils in warm lamplight, read twice while the knots hung level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 511,
	},
	"mabel_tea_for_note_board_forty_first": {
		"giver": "windgrass-mabel", "target": "windgrass-ivo",
		"after": "mabel_tea_for_signal_tower_fortieth",
		"name": "Kettle Tea for the Note Board",
		"ask": "Ivo minds his pinned notes until his fingers forget to be warm. Take him a flask of kettle tea over to the note board, and tell him the bench misses his kind reading when the riders come in cold.",
		"remind": "Ivo keeps the Eastern Waystation note board. A flask of kettle tea for note-minding hands, whenever your road passes the board.",
		"target_line": "Mabel's tea at my board again? Then the notes can wait one warm minute. Tell her the board lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the note board frame in warm lamplight, pinned thanks hanging level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 512,
	},
	"sorrel_ribbon_for_kettle_forty_first": {
		"giver": "windgrass-sorrel", "target": "windgrass-mabel",
		"after": "sorrel_ribbon_for_note_board_fortieth",
		"name": "A Horizon Ribbon for the Kettle Bench",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Mabel's kettle bench frame. Carry it to the bench and tell her the poles deserve to see the kind wind before the kettle answers, a Chorling humming somewhere along the ribbons.",
		"remind": "Mabel tends the Eastern Waystation kettle. A horizon ribbon for her bench frame, so the wind reads kindly before the kettle answers.",
		"target_line": "Sorrel's ribbon on my frame again? Then every cup pours knowing the wind's mood. Tell her the bench lamp glows thanks, and her colours fly over our warm welcome now.",
		"done": "The ribbon flies by the kettle bench frame in warm lamplight, reading the evening wind for late walkers. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 513,
	},
}

## Forty-second asks (wave 64): one more chain-gated errand
## per neighbour on ch5os_ask42_/ch5os_met42_/ch5os_done42_
## keys, home-side ring next offset (+3 plains / +1
## windgrass wrapping past the giver's own door), none
## repeats the giver's forty-first door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const FORTY_SECOND_QUESTS := {
	"poppy_supper_for_bridgehead_forty_second": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_forty_first",
		"name": "A Warm Supper for the Bridgehead",
		"ask": "Willa sweeps her bridgehead stones long past the hour her stomach keeps, so I packed a supper parcel still warm from the camp pot. Take it to the bridge and tell her the fox camp counts every kept crossing among the kindest roads of all.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. A warm supper parcel from my pot, whenever your road crosses her stones kindly.",
		"target_line": "Poppy cooked for the bridgehead again? Then the broom rests and supper comes first. Tell her the bridge lamps burn thanks toward her camp fire tonight.",
		"done": "The parcel rests by the bridgehead stones in warm lamplight, eaten slow while the standards stirred kind. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "mist", "count": 2, "coins": 514,
	},
	"hollis_weather_for_camp_forty_second": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_forty_first",
		"name": "Kind Weather for the Fox Camp",
		"ask": "From the lookout the sky over Poppy's fox camp reads gentle and settling gentler. Carry that word down to her, so she can set the supper stools in the open without watching the clouds between servings.",
		"remind": "Poppy Ashkettle cooks at the fox camp. Word from my slate: gentle tonight, gentle tomorrow, stools out at leisure.",
		"target_line": "Hollis read kind skies for my camp again? Good, then the stools stay out. Tell him the camp fire answers his lookout light, supper for forecast.",
		"done": "Word delivered at the fox camp, and the stools stayed out under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "lantern_amber", "count": 3, "coins": 515,
	},
	"marlowe_kind_miles_for_lookout_forty_second": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_forty_first",
		"name": "Kind Miles Chalked for the Lookout",
		"ask": "I have chalked Hollis's owl lookout into the milestone reckoning once more, weather slate and all. Tell him the kind miles count every honest forecast his lamp ever kept, chalked plain for all to read.",
		"remind": "Hollis Vane tends the owl lookout. The milestone reckons his forecasts among the kind miles, whenever your road passes his ladder.",
		"target_line": "Marlowe chalked my lookout into the kind miles again? Then every forecast counts twice. Tell him the lookout light dips thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, lookout and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and watchers alike.",
		"material": "bark", "count": 2, "coins": 516,
	},
	"willa_standard_for_milestone_forty_second": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_forty_first",
		"name": "A Small Standard for the Milestone",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Marlowe's milestone where the chalk lines rest. Carry it over and tell him the bridge sends its colours to keep his kind miles company.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A small standard from my bridgehead cloth, to stand where the chalk lines rest.",
		"target_line": "Willa's standard for my milestone again? It will stand straight by the chalk. Tell her every kind mile I reckon now flies under both our colours, and the milestone thanks her.",
		"done": "The standard stands by the milestone in warm lamplight, colours quiet over the chalk lines. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "stew", "count": 1, "coins": 517,
	},
	"otto_strap_for_signal_tower_forty_second": {
		"giver": "windgrass-otto", "target": "windgrass-nessa",
		"after": "otto_strap_for_streamers_forty_first",
		"name": "A Checked Strap for the Signal Tower",
		"ask": "Nessa's signal tower strap frays where the ropes worry it most, so I checked a sound one twice over for its frame. Carry it up to the tower and tell her the courier station trusts her lantern with its own.",
		"remind": "Nessa keeps the signal tower ropes. A checked-twice strap for the tower frame, whenever your road passes beneath the tower.",
		"target_line": "Otto checked a strap for my tower again? Then the ropes hang level and proud. Tell him the tower lantern glows thanks toward the courier station tonight.",
		"done": "The strap rests on the signal tower frame in warm lamplight, ropes stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "wickthread", "count": 2, "coins": 518,
	},
	"nessa_line_for_note_board_forty_second": {
		"giver": "windgrass-nessa", "target": "windgrass-ivo",
		"after": "nessa_line_for_courier_station_forty_first",
		"name": "A Tower Line for the Note Board",
		"ask": "Ivo's note board line sags a thumb's width where the pinned notes worry it. Take him a sound tower line to brace it, and tell him the signal tower reads his warm welcome kindly from above.",
		"remind": "Ivo keeps the Eastern Waystation note board. A sound line to brace the board frame, whenever your road passes the board.",
		"target_line": "Nessa sent a brace line for my board again? Then the notes hang level for every reader. Tell her the board lamp glows thanks, and the tower lantern is welcome at my frame.",
		"done": "The line braces the note board frame in warm lamplight, pinned thanks stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "feather", "count": 3, "coins": 519,
	},
	"ivo_note_for_kettle_forty_second": {
		"giver": "windgrass-ivo", "target": "windgrass-mabel",
		"after": "ivo_note_for_signal_tower_forty_first",
		"name": "A Traveller's Note for the Kettle Bench",
		"ask": "A traveller pinned a thank-you note meant for Mabel's kettle bench, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her warm welcome where everyone can read it.",
		"remind": "Mabel tends the Eastern Waystation kettle. A traveller's thank-you note from my board, owed to her welcome, whenever your road rests at the waystation.",
		"target_line": "A note for my bench, carried the last stretch kindly again? Then the kettle did its work. Tell Ivo the bench lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the kettle bench in warm lamplight, read twice while the steam rose level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "mist", "count": 2, "coins": 520,
	},
	"mabel_tea_for_streamers_forty_second": {
		"giver": "windgrass-mabel", "target": "windgrass-sorrel",
		"after": "mabel_tea_for_note_board_forty_first",
		"name": "Kettle Tea for the Streamer Poles",
		"ask": "Sorrel minds her ribbons until her fingers forget to be warm. Take her a flask of kettle tea out to the streamer poles, and tell her the bench misses her horizon welcome when the riders come in cold.",
		"remind": "Sorrel keeps the horizon streamer poles. A flask of kettle tea for ribbon-minding hands, whenever your road follows the streamers home.",
		"target_line": "Mabel's tea at my poles again? Then the ribbons can wait one warm minute. Tell her the streamers glow thanks toward the bench, every evening of it.",
		"done": "The flask rests by the streamer pole frame in warm lamplight, ribbons stirring level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "lantern_amber", "count": 3, "coins": 521,
	},
	"sorrel_ribbon_for_courier_station_forty_second": {
		"giver": "windgrass-sorrel", "target": "windgrass-otto",
		"after": "sorrel_ribbon_for_kettle_forty_first",
		"name": "A Horizon Ribbon for the Courier Station",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Otto's courier station frame. Carry it to the station and tell him the poles deserve to see the kind wind before the riders answer, a Chorling humming somewhere along the ribbons.",
		"remind": "Otto saddles couriers at the courier station. A horizon ribbon for his station frame, so the wind reads kindly before the riders answer.",
		"target_line": "Sorrel's ribbon on my frame again? Then every strap hangs knowing the wind's mood. Tell her the station lamp glows thanks, and her colours fly over our checked-twice kindness now.",
		"done": "The ribbon flies by the courier station frame in warm lamplight, reading the evening wind for late riders. Sorrel tied one more knot and called the horizon done.",
		"material": "bark", "count": 2, "coins": 522,
	},
}

## Forty-third asks (wave 65): one more chain-gated errand
## per neighbour on ch5os_ask43_/ch5os_met43_/ch5os_done43_
## keys, home-side ring next offset (+1 plains wrapping
## past the giver's own door / +2 windgrass), none repeats
## the giver's forty-second door, targets once. Every giver
## has long since visited every other door, so these are
## home-side revisits, neighbour to neighbour.
const FORTY_THIRD_QUESTS := {
	"poppy_supper_for_lookout_forty_third": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_forty_second",
		"name": "A Warm Supper for the Lookout",
		"ask": "Hollis reads the sky until the lamps come on and his own supper hour goes by up there. Take him a camp supper parcel, still warm from my pot, and tell him the fox camp sends it with thanks for every kind forecast.",
		"remind": "Hollis Vane tends the owl lookout. A warm supper parcel from my pot, whenever your road passes his ladder kindly.",
		"target_line": "Poppy cooked for the lookout again? Then the slate rests and supper comes first. Tell her the lookout light burns thanks toward her camp fire tonight.",
		"done": "The parcel rests by the lookout ladder in warm lamplight, eaten slow while the standards stirred far below. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "stew", "count": 1, "coins": 523,
	},
	"hollis_weather_for_milestone_forty_third": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_forty_second",
		"name": "Kind Weather for the Milestone",
		"ask": "From the lookout the sky over Marlowe's milestone reads gentle and settling gentler. Carry that word down to him, so he can chalk the kind miles in the open without watching the clouds between lines.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. Word from my slate: gentle tonight, gentle tomorrow, chalk out at leisure.",
		"target_line": "Hollis read kind skies for my milestone again? Good, then the chalk stays out. Tell him the milestone lamp answers his lookout light, line for forecast.",
		"done": "Word delivered at the milestone, and the chalk stayed out under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "wickthread", "count": 2, "coins": 524,
	},
	"marlowe_kind_miles_for_bridgehead_forty_third": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_forty_second",
		"name": "Kind Miles Chalked for the Bridgehead",
		"ask": "I have chalked Willa's bridgehead into the milestone reckoning once more, swept stones and all. Tell her the kind miles count every quiet crossing her broom ever kept, chalked plain for all to read.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. The milestone reckons her crossings among the kind miles, whenever your road crosses her stones.",
		"target_line": "Marlowe chalked my bridgehead into the kind miles again? Then every crossing counts twice. Tell him the bridge lamps dip thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, bridgehead and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and keepers alike.",
		"material": "feather", "count": 3, "coins": 525,
	},
	"willa_standard_for_camp_forty_third": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_forty_second",
		"name": "A Small Standard for the Fox Camp",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Poppy's fox camp where the supper stools gather. Carry it over and tell her the bridge sends its colours to keep her warm welcome company.",
		"remind": "Poppy Ashkettle cooks at the fox camp. A small standard from my bridgehead cloth, to stand where the supper stools gather.",
		"target_line": "Willa's standard for my camp again? It will stand straight by the stools. Tell her every supper I serve now flies under both our colours, and the camp thanks her.",
		"done": "The standard stands by the fox camp in warm lamplight, colours quiet over the supper stools. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 526,
	},
	"otto_strap_for_note_board_forty_third": {
		"giver": "windgrass-otto", "target": "windgrass-ivo",
		"after": "otto_strap_for_signal_tower_forty_second",
		"name": "A Checked Strap for the Note Board",
		"ask": "Ivo's note board strap frays where the pinned cards worry it most, so I checked a sound one twice over for its frame. Carry it to the waystation board and tell him the courier station trusts his pinned thanks with its own.",
		"remind": "Ivo keeps the Eastern Waystation note board. A checked-twice strap for the board frame, whenever your road rests at the waystation.",
		"target_line": "Otto checked a strap for my board again? Then the notes hang level and proud. Tell him the board lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the note board frame in warm lamplight, pinned thanks stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 527,
	},
	"nessa_line_for_kettle_forty_third": {
		"giver": "windgrass-nessa", "target": "windgrass-mabel",
		"after": "nessa_line_for_note_board_forty_second",
		"name": "A Tower Line for the Kettle Bench",
		"ask": "Mabel's kettle bench line sags a thumb's width where the steam worries it. Take her a sound tower line to brace it, and tell her the signal tower reads her bench's welcome kindly from above.",
		"remind": "Mabel tends the Eastern Waystation kettle. A sound line to brace the bench frame, whenever your road rests at the waystation.",
		"target_line": "Nessa sent a brace line for my bench again? Then the kettle hangs level for every rider. Tell her the bench lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the kettle bench frame in warm lamplight, steam stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 528,
	},
	"ivo_note_for_streamers_forty_third": {
		"giver": "windgrass-ivo", "target": "windgrass-sorrel",
		"after": "ivo_note_for_kettle_forty_second",
		"name": "A Traveller's Note for the Streamer Poles",
		"ask": "A traveller pinned a thank-you note meant for Sorrel's streamer poles, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her ribbons' welcome where everyone can read it.",
		"remind": "Sorrel keeps the horizon streamer poles. A traveller's thank-you note from my board, owed to her ribbons, whenever your road follows the streamers.",
		"target_line": "A note for my poles, carried the last stretch kindly again? Then the ribbons did their work. Tell Ivo the streamers fly thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the streamer pole frame in warm lamplight, read twice while the ribbons stirred. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 529,
	},
	"mabel_tea_for_courier_station_forty_third": {
		"giver": "windgrass-mabel", "target": "windgrass-otto",
		"after": "mabel_tea_for_streamers_forty_second",
		"name": "Kettle Tea for the Courier Station",
		"ask": "Otto checks his straps until his fingers forget to be warm. Take him a flask of kettle tea to the courier station, and tell him the bench misses his steady lamp when the riders come in cold.",
		"remind": "Otto saddles couriers at the courier station. A flask of kettle tea for strap-checking hands, whenever your road passes the station yard.",
		"target_line": "Mabel's tea at my station again? Then the straps can wait one warm minute. Tell her the station lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the courier station bench in warm lamplight, straps hanging level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 530,
	},
	"sorrel_ribbon_for_signal_tower_forty_third": {
		"giver": "windgrass-sorrel", "target": "windgrass-nessa",
		"after": "sorrel_ribbon_for_courier_station_forty_second",
		"name": "A Horizon Ribbon for the Signal Tower",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Nessa's signal tower frame. Carry it up and tell her the poles deserve to see the kind wind before the lantern answers, a Chorling humming somewhere along the ribbons.",
		"remind": "Nessa keeps the signal tower ropes. A horizon ribbon for her tower frame, so the wind reads kindly before the lantern answers.",
		"target_line": "Sorrel's ribbon on my frame again? Then every rope hangs knowing the wind's mood. Tell her the tower light glows thanks, and her colours fly over our lantern now.",
		"done": "The ribbon flies by the signal tower frame in warm lamplight, reading the evening wind for late walkers. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 531,
	},
}

## Forty-fourth asks (wave 66): one more chain-gated errand
## per neighbour on ch5os_ask44_/ch5os_met44_/ch5os_done44_
## keys, home-side ring next offset (+2 plains / +3
## windgrass), none repeats the giver's forty-third door,
## targets once. Every giver has long since visited every
## other door, so these are home-side revisits, neighbour
## to neighbour.
const FORTY_FOURTH_QUESTS := {
	"poppy_supper_for_milestone_forty_fourth": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_forty_third",
		"name": "A Warm Supper for the Milestone",
		"ask": "Marlowe chalks kind miles until the lamps come on and his own supper hour goes by at the milestone. Take him a camp supper parcel, still warm from my pot, and tell him the fox camp sends it with thanks for every swept stone he counts.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A warm supper parcel from my pot, whenever your road passes his chalk kindly.",
		"target_line": "Poppy cooked for the milestone again? Then the chalk rests and supper comes first. Tell her the milestone lamp burns thanks toward her camp fire tonight.",
		"done": "The parcel rests by the milestone in warm lamplight, eaten slow while the chalk lines stirred in the dusk. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "mist", "count": 2, "coins": 532,
	},
	"hollis_weather_for_bridgehead_forty_fourth": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_forty_third",
		"name": "Kind Weather for the Bridgehead",
		"ask": "From the lookout the sky over Willa's bridgehead reads gentle and settling gentler. Carry that word down to her, so she can sweep the stones in the open without watching the clouds between strokes.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. Word from my slate: gentle tonight, gentle tomorrow, sweep out at leisure.",
		"target_line": "Hollis read kind skies for my bridgehead again? Good, then the broom stays out. Tell him the bridge lamps answer his lookout light, stone for forecast.",
		"done": "Word delivered at the bridgehead, and the broom stayed out under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "lantern_amber", "count": 3, "coins": 533,
	},
	"marlowe_kind_miles_for_camp_forty_fourth": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_forty_third",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "I have chalked Poppy's fox camp into the milestone reckoning once more, supper stools and all. Tell her the kind miles count every warm welcome her pot ever kept, chalked plain for all to read.",
		"remind": "Poppy Ashkettle cooks at the fox camp. The milestone reckons her suppers among the kind miles, whenever your road passes her fire.",
		"target_line": "Marlowe chalked my camp into the kind miles again? Then every supper counts twice. Tell him the camp fire dips thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, camp and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and cooks alike.",
		"material": "bark", "count": 2, "coins": 534,
	},
	"willa_standard_for_lookout_forty_fourth": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_forty_third",
		"name": "A Small Standard for the Lookout",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Hollis's owl lookout where the forecast slate rests. Carry it over and tell him the bridge sends its colours to keep his kind weather company.",
		"remind": "Hollis Vane tends the owl lookout. A small standard from my bridgehead cloth, to stand where the forecast slate rests.",
		"target_line": "Willa's standard for my lookout again? It will stand straight by the slate. Tell her every forecast I chalk now flies under both our colours, and the lookout thanks her.",
		"done": "The standard stands by the lookout in warm lamplight, colours quiet over the forecast slate. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "stew", "count": 1, "coins": 535,
	},
	"otto_strap_for_kettle_forty_fourth": {
		"giver": "windgrass-otto", "target": "windgrass-mabel",
		"after": "otto_strap_for_note_board_forty_third",
		"name": "A Checked Strap for the Kettle Bench",
		"ask": "Mabel's kettle bench strap frays where the steam worries it most, so I checked a sound one twice over for its frame. Carry it to the waystation bench and tell her the courier station trusts her warm welcome with its own.",
		"remind": "Mabel tends the Eastern Waystation kettle. A checked-twice strap for the bench frame, whenever your road rests at the waystation.",
		"target_line": "Otto checked a strap for my bench again? Then the kettle hangs level and proud. Tell him the bench lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the kettle bench frame in warm lamplight, steam stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "wickthread", "count": 2, "coins": 536,
	},
	"nessa_line_for_streamers_forty_fourth": {
		"giver": "windgrass-nessa", "target": "windgrass-sorrel",
		"after": "nessa_line_for_kettle_forty_third",
		"name": "A Tower Line for the Streamer Poles",
		"ask": "Sorrel's streamer pole line sags a thumb's width where the wind worries it. Take her a sound tower line to brace it, and tell her the signal tower reads her ribbons' welcome kindly from above.",
		"remind": "Sorrel keeps the horizon streamer poles. A sound line to brace the pole frame, whenever your road follows the streamers home.",
		"target_line": "Nessa sent a brace line for my poles again? Then the ribbons hang level for every rider. Tell her the streamer lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the streamer pole frame in warm lamplight, ribbons stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "feather", "count": 3, "coins": 537,
	},
	"ivo_note_for_courier_station_forty_fourth": {
		"giver": "windgrass-ivo", "target": "windgrass-otto",
		"after": "ivo_note_for_streamers_forty_third",
		"name": "A Traveller's Note for the Courier Station",
		"ask": "A traveller pinned a thank-you note meant for Otto's courier station, then rode on before delivering it. Carry it the last stretch for them, and tell him the board keeps his checked-twice kindness where everyone can read it.",
		"remind": "Otto saddles couriers at the courier station. A traveller's thank-you note from my board, owed to his straps, whenever your road passes the station yard.",
		"target_line": "A note for my station, carried the last stretch kindly again? Then the straps did their work. Tell Ivo the station lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the courier station frame in warm lamplight, read twice while the straps hung level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "mist", "count": 2, "coins": 538,
	},
	"mabel_tea_for_signal_tower_forty_fourth": {
		"giver": "windgrass-mabel", "target": "windgrass-nessa",
		"after": "mabel_tea_for_courier_station_forty_third",
		"name": "Kettle Tea for the Signal Tower",
		"ask": "Nessa minds her ropes until her fingers forget to be warm. Take her a flask of kettle tea up to the signal tower, and tell her the bench misses her lantern welcome when the riders come in cold.",
		"remind": "Nessa keeps the signal tower ropes. A flask of kettle tea for rope-minding hands, whenever your road passes her ladder kindly.",
		"target_line": "Mabel's tea at my tower again? Then the ropes can wait one warm minute. Tell her the tower light glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the signal tower frame in warm lamplight, ropes stirring level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "lantern_amber", "count": 3, "coins": 539,
	},
	"sorrel_ribbon_for_note_board_forty_fourth": {
		"giver": "windgrass-sorrel", "target": "windgrass-ivo",
		"after": "sorrel_ribbon_for_signal_tower_forty_third",
		"name": "A Horizon Ribbon for the Note Board",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Ivo's note board frame. Carry it over and tell him the poles deserve to see the kind wind before the notes answer, a Chorling humming somewhere along the ribbons.",
		"remind": "Ivo keeps the Eastern Waystation note board. A horizon ribbon for his board frame, so the wind reads kindly before the notes answer.",
		"target_line": "Sorrel's ribbon on my frame again? Then every note hangs knowing the wind's mood. Tell her the board lamp glows thanks, and her colours fly over our pinned thanks now.",
		"done": "The ribbon flies by the note board frame in warm lamplight, reading the evening wind for late travellers. Sorrel tied one more knot and called the horizon done.",
		"material": "bark", "count": 2, "coins": 540,
	},
}

## Forty-fifth asks (wave 67): one more chain-gated errand
## per neighbour on ch5os_ask45_/ch5os_met45_/ch5os_done45_
## keys, home-side ring next offset (+3 plains / +4
## windgrass), none repeats the giver's forty-fourth door,
## targets once. Every giver has long since visited every
## other door, so these are home-side revisits, neighbour
## to neighbour.
const FORTY_FIFTH_QUESTS := {
	"poppy_supper_for_bridgehead_forty_fifth": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_forty_fourth",
		"name": "A Warm Supper for the Bridgehead",
		"ask": "Willa sweeps her bridgehead stones until the lamps come on and her own supper hour goes by among them. Take her a camp supper parcel, still warm from my pot, and tell her the fox camp sends it with thanks for every quiet crossing.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. A warm supper parcel from my pot, whenever your road crosses her stones kindly.",
		"target_line": "Poppy cooked for the bridgehead again? Then the broom rests and supper comes first. Tell her the bridge lamps burn thanks toward her camp fire tonight.",
		"done": "The parcel rests by the bridgehead stones in warm lamplight, eaten slow while the standards stirred overhead. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "stew", "count": 1, "coins": 541,
	},
	"hollis_weather_for_camp_forty_fifth": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_forty_fourth",
		"name": "Kind Weather for the Fox Camp",
		"ask": "From the lookout the sky over Poppy's fox camp reads gentle and settling gentler. Carry that word down to her, so she can set the supper stools in the open without watching the clouds between servings.",
		"remind": "Poppy Ashkettle cooks at the fox camp. Word from my slate: gentle tonight, gentle tomorrow, stools out at leisure.",
		"target_line": "Hollis read kind skies for my camp again? Good, then the stools stay out. Tell him the camp fire answers his lookout light, supper for forecast.",
		"done": "Word delivered at the fox camp, and the stools stayed out under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "wickthread", "count": 2, "coins": 542,
	},
	"marlowe_kind_miles_for_lookout_forty_fifth": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_forty_fourth",
		"name": "Kind Miles Chalked for the Lookout",
		"ask": "I have chalked Hollis's owl lookout into the milestone reckoning once more, weather slate and all. Tell him the kind miles count every honest forecast his lamp ever kept, chalked plain for all to read.",
		"remind": "Hollis Vane tends the owl lookout. The milestone reckons his forecasts among the kind miles, whenever your road passes his ladder.",
		"target_line": "Marlowe chalked my lookout into the kind miles again? Then every forecast counts twice. Tell him the lookout light dips thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, lookout and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and watchers alike.",
		"material": "feather", "count": 3, "coins": 543,
	},
	"willa_standard_for_milestone_forty_fifth": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_forty_fourth",
		"name": "A Small Standard for the Milestone",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Marlowe's milestone where the chalk lines rest. Carry it over and tell him the bridge sends its colours to keep his kind miles company.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A small standard from my bridgehead cloth, to stand where the chalk lines rest.",
		"target_line": "Willa's standard for my milestone again? It will stand straight by the chalk. Tell her every kind mile I reckon now flies under both our colours, and the milestone thanks her.",
		"done": "The standard stands by the milestone in warm lamplight, colours quiet over the chalk lines. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 544,
	},
	"otto_strap_for_streamers_forty_fifth": {
		"giver": "windgrass-otto", "target": "windgrass-sorrel",
		"after": "otto_strap_for_kettle_forty_fourth",
		"name": "A Checked Strap for the Streamer Poles",
		"ask": "Sorrel's streamer pole strap frays where the ribbons worry it most, so I checked a sound one twice over for its frame. Carry it out to the poles and tell her the courier station trusts her horizon with its own.",
		"remind": "Sorrel keeps the horizon streamer poles. A checked-twice strap for the pole frame, whenever your road follows the streamers home.",
		"target_line": "Otto checked a strap for my poles again? Then the ribbons hang level and proud. Tell him the streamer lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the streamer pole frame in warm lamplight, ribbons stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 545,
	},
	"nessa_line_for_courier_station_forty_fifth": {
		"giver": "windgrass-nessa", "target": "windgrass-otto",
		"after": "nessa_line_for_streamers_forty_fourth",
		"name": "A Tower Line for the Courier Station",
		"ask": "Otto's courier station line sags a thumb's width where the checked straps worry it. Take him a sound tower line to brace it, and tell him the signal tower reads his steady lamp kindly from above.",
		"remind": "Otto saddles couriers at the courier station. A sound line to brace the station frame, whenever your road passes the station yard.",
		"target_line": "Nessa sent a brace line for my station again? Then the straps hang level for every rider. Tell her the station lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the courier station frame in warm lamplight, straps stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 546,
	},
	"ivo_note_for_signal_tower_forty_fifth": {
		"giver": "windgrass-ivo", "target": "windgrass-nessa",
		"after": "ivo_note_for_courier_station_forty_fourth",
		"name": "A Traveller's Note for the Signal Tower",
		"ask": "A traveller pinned a thank-you note meant for Nessa's signal tower, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her lantern's welcome where everyone can read it.",
		"remind": "Nessa keeps the signal tower ropes. A traveller's thank-you note from my board, owed to her lantern, whenever your road passes her ladder.",
		"target_line": "A note for my tower, carried the last stretch kindly again? Then the lantern did its work. Tell Ivo the tower light glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the signal tower frame in warm lamplight, read twice while the ropes stirred. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 547,
	},
	"mabel_tea_for_note_board_forty_fifth": {
		"giver": "windgrass-mabel", "target": "windgrass-ivo",
		"after": "mabel_tea_for_signal_tower_forty_fourth",
		"name": "Kettle Tea for the Note Board",
		"ask": "Ivo pins his travellers' notes until his fingers forget to be warm. Take him a flask of kettle tea to the note board, and tell him the bench misses his warm reading when the riders come in cold.",
		"remind": "Ivo keeps the Eastern Waystation note board. A flask of kettle tea for note-pinning hands, whenever your road rests at the waystation.",
		"target_line": "Mabel's tea at my board again? Then the notes can wait one warm minute. Tell her the board lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the note board frame in warm lamplight, pinned thanks stirring level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 548,
	},
	"sorrel_ribbon_for_kettle_forty_fifth": {
		"giver": "windgrass-sorrel", "target": "windgrass-mabel",
		"after": "sorrel_ribbon_for_note_board_forty_fourth",
		"name": "A Horizon Ribbon for the Kettle Bench",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Mabel's kettle bench frame. Carry it over and tell her the poles deserve to see the kind wind before the kettle answers, a Chorling humming somewhere along the ribbons.",
		"remind": "Mabel tends the Eastern Waystation kettle. A horizon ribbon for her bench frame, so the wind reads kindly before the kettle answers.",
		"target_line": "Sorrel's ribbon on my frame again? Then every cup hangs knowing the wind's mood. Tell her the bench lamp glows thanks, and her colours fly over our warm welcome now.",
		"done": "The ribbon flies by the kettle bench frame in warm lamplight, reading the evening wind for late riders. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 549,
	},
}

## Forty-sixth asks (wave 68): one more chain-gated errand
## per neighbour on ch5os_ask46_/ch5os_met46_/ch5os_done46_
## keys, home-side ring next offset (+1 plains / +1
## windgrass, wrapping past the giver's own door), none
## repeats the giver's forty-fifth door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const FORTY_SIXTH_QUESTS := {
	"poppy_supper_for_lookout_forty_sixth": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_forty_fifth",
		"name": "A Warm Supper for the Lookout",
		"ask": "Hollis reads the sky until the lamps come on and his own supper hour goes by up there. Take him a camp supper parcel, still warm from my pot, and tell him the fox camp sends it with thanks for every kind forecast.",
		"remind": "Hollis Vane tends the owl lookout. A warm supper parcel from my pot, whenever your road passes his ladder kindly.",
		"target_line": "Poppy cooked for the lookout again? Then the slate rests and supper comes first. Tell her the lookout light burns thanks toward her camp fire tonight.",
		"done": "The parcel rests by the lookout ladder in warm lamplight, eaten slow while the standards stirred far below. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "mist", "count": 2, "coins": 550,
	},
	"hollis_weather_for_milestone_forty_sixth": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_forty_fifth",
		"name": "Kind Weather for the Milestone",
		"ask": "From the lookout the sky over Marlowe's milestone reads gentle and settling gentler. Carry that word down to him, so he can chalk the kind miles in the open without watching the clouds between lines.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. Word from my slate: gentle tonight, gentle tomorrow, chalk out at leisure.",
		"target_line": "Hollis read kind skies for my milestone again? Good, then the chalk stays out. Tell him the milestone lamp answers his lookout light, line for forecast.",
		"done": "Word delivered at the milestone, and the chalk stayed out under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "lantern_amber", "count": 3, "coins": 551,
	},
	"marlowe_kind_miles_for_bridgehead_forty_sixth": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_forty_fifth",
		"name": "Kind Miles Chalked for the Bridgehead",
		"ask": "I have chalked Willa's bridgehead into the milestone reckoning once more, swept stones and all. Tell her the kind miles count every quiet crossing her broom ever kept, chalked plain for all to read.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. The milestone reckons her crossings among the kind miles, whenever your road crosses her stones.",
		"target_line": "Marlowe chalked my bridgehead into the kind miles again? Then every crossing counts twice. Tell him the bridge lamps dip thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, bridgehead and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and keepers alike.",
		"material": "bark", "count": 2, "coins": 552,
	},
	"willa_standard_for_camp_forty_sixth": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_forty_fifth",
		"name": "A Small Standard for the Fox Camp",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Poppy's fox camp where the supper stools gather. Carry it over and tell her the bridge sends its colours to keep her warm welcome company.",
		"remind": "Poppy Ashkettle cooks at the fox camp. A small standard from my bridgehead cloth, to stand where the supper stools gather.",
		"target_line": "Willa's standard for my camp again? It will stand straight by the stools. Tell her every supper I serve now flies under both our colours, and the camp thanks her.",
		"done": "The standard stands by the fox camp in warm lamplight, colours quiet over the supper stools. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "stew", "count": 1, "coins": 553,
	},
	"otto_strap_for_signal_tower_forty_sixth": {
		"giver": "windgrass-otto", "target": "windgrass-nessa",
		"after": "otto_strap_for_streamers_forty_fifth",
		"name": "A Checked Strap for the Signal Tower",
		"ask": "Nessa's signal tower strap frays where the ropes worry it most, so I checked a sound one twice over for its frame. Carry it up to the tower and tell her the courier station trusts her lantern with its own.",
		"remind": "Nessa keeps the signal tower ropes. A checked-twice strap for the tower frame, whenever your road passes beneath the tower.",
		"target_line": "Otto checked a strap for my tower again? Then the ropes hang level and proud. Tell him the tower lantern glows thanks toward the courier station tonight.",
		"done": "The strap rests on the signal tower frame in warm lamplight, ropes stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "wickthread", "count": 2, "coins": 554,
	},
	"nessa_line_for_note_board_forty_sixth": {
		"giver": "windgrass-nessa", "target": "windgrass-ivo",
		"after": "nessa_line_for_courier_station_forty_fifth",
		"name": "A Tower Line for the Note Board",
		"ask": "Ivo's note board line sags a thumb's width where the pinned notes worry it. Take him a sound tower line to brace it, and tell him the signal tower reads his warm welcome kindly from above.",
		"remind": "Ivo keeps the Eastern Waystation note board. A sound line to brace the board frame, whenever your road passes the board.",
		"target_line": "Nessa sent a brace line for my board again? Then the notes hang level for every reader. Tell her the board lamp glows thanks, and the tower lantern is welcome at my frame.",
		"done": "The line braces the note board frame in warm lamplight, pinned thanks stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "feather", "count": 3, "coins": 555,
	},
	"ivo_note_for_kettle_forty_sixth": {
		"giver": "windgrass-ivo", "target": "windgrass-mabel",
		"after": "ivo_note_for_signal_tower_forty_fifth",
		"name": "A Traveller's Note for the Kettle Bench",
		"ask": "A traveller pinned a thank-you note meant for Mabel's kettle bench, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her warm welcome where everyone can read it.",
		"remind": "Mabel tends the Eastern Waystation kettle. A traveller's thank-you note from my board, owed to her welcome, whenever your road rests at the waystation.",
		"target_line": "A note for my bench, carried the last stretch kindly again? Then the kettle did its work. Tell Ivo the bench lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the kettle bench in warm lamplight, read twice while the steam rose level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "mist", "count": 2, "coins": 556,
	},
	"mabel_tea_for_streamers_forty_sixth": {
		"giver": "windgrass-mabel", "target": "windgrass-sorrel",
		"after": "mabel_tea_for_note_board_forty_fifth",
		"name": "Kettle Tea for the Streamer Poles",
		"ask": "Sorrel minds her ribbons until her fingers forget to be warm. Take her a flask of kettle tea out to the streamer poles, and tell her the bench misses her horizon welcome when the riders come in cold.",
		"remind": "Sorrel keeps the horizon streamer poles. A flask of kettle tea for ribbon-minding hands, whenever your road follows the streamers home.",
		"target_line": "Mabel's tea at my poles again? Then the ribbons can wait one warm minute. Tell her the streamers glow thanks toward the bench, every evening of it.",
		"done": "The flask rests by the streamer pole frame in warm lamplight, ribbons stirring level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "lantern_amber", "count": 3, "coins": 557,
	},
	"sorrel_ribbon_for_courier_station_forty_sixth": {
		"giver": "windgrass-sorrel", "target": "windgrass-otto",
		"after": "sorrel_ribbon_for_kettle_forty_fifth",
		"name": "A Horizon Ribbon for the Courier Station",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Otto's courier station frame. Carry it to the station and tell him the poles deserve to see the kind wind before the riders answer, a Chorling humming somewhere along the ribbons.",
		"remind": "Otto saddles couriers at the courier station. A horizon ribbon for his station frame, so the wind reads kindly before the riders answer.",
		"target_line": "Sorrel's ribbon on my frame again? Then every strap hangs knowing the wind's mood. Tell her the station lamp glows thanks, and her colours fly over our checked-twice kindness now.",
		"done": "The ribbon flies by the courier station frame in warm lamplight, reading the evening wind for late riders. Sorrel tied one more knot and called the horizon done.",
		"material": "bark", "count": 2, "coins": 558,
	},
}

## Forty-seventh asks (wave 69): one more chain-gated errand
## per neighbour on ch5os_ask47_/ch5os_met47_/ch5os_done47_
## keys, home-side ring next offset (+2 plains / +2
## windgrass), none repeats the giver's forty-sixth door,
## targets once. Every giver has long since visited every
## other door, so these are home-side revisits, neighbour
## to neighbour.
const FORTY_SEVENTH_QUESTS := {
	"poppy_supper_for_milestone_forty_seventh": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_forty_sixth",
		"name": "A Camp Supper for the Milestone Keeper",
		"ask": "Marlowe chalks kind miles until his own supper hour slips past the milestone lamp. Carry him a camp parcel, still warm, and tell him the fox camp counts his chalk lines among the kindest miles we know.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A warm camp supper parcel from my pot, whenever your road passes his chalk kindly.",
		"target_line": "Poppy sent supper to the milestone again? Then the chalk rests and eating comes first. Tell her the milestone lamp burns thanks toward her camp fire tonight.",
		"done": "The parcel rests by the milestone in warm lamplight, eaten slow while the chalk lines dried pale and kind. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "feather", "count": 3, "coins": 559,
	},
	"hollis_weather_for_bridgehead_forty_seventh": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_forty_sixth",
		"name": "Settled Skies for the Bridgehead",
		"ask": "From the lookout the sky over Willa's bridgehead reads settled and settling kinder. Carry that word down to her, so she can sweep the stones in the open without watching the clouds between strokes.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. Word from my slate: settled tonight, settled tomorrow, broom out at leisure.",
		"target_line": "Hollis read settled skies for my bridgehead again? Good, then the broom stays out. Tell him the bridge lamps answer his lookout light, stroke for forecast.",
		"done": "Word delivered at the bridgehead, and the broom stayed out under a settled sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "bark", "count": 2, "coins": 560,
	},
	"marlowe_kind_miles_for_camp_forty_seventh": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_forty_sixth",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "I have chalked Poppy's fox camp into the milestone reckoning once more, supper stools and all. Tell her the kind miles count every warm welcome her pot ever kept, chalked plain for all to read.",
		"remind": "Poppy Ashkettle cooks at the fox camp. The milestone reckons her welcome among the kind miles, whenever your road rests at her stools.",
		"target_line": "Marlowe chalked my camp into the kind miles again? Then every supper counts twice. Tell him the camp fire dips thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, camp and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and cooks alike.",
		"material": "stew", "count": 1, "coins": 561,
	},
	"willa_standard_for_lookout_forty_seventh": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_forty_sixth",
		"name": "A Small Standard for the Owl Lookout",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Hollis's owl lookout where the slate rests. Carry it up and tell him the bridge sends its colours to keep his kind forecasts company.",
		"remind": "Hollis Vane tends the owl lookout. A small standard from my bridgehead cloth, to stand where the weather slate rests.",
		"target_line": "Willa's standard for my lookout again? It will stand straight by the slate. Tell her every forecast I chalk now flies under both our colours, and the lookout thanks her.",
		"done": "The standard stands by the lookout in warm lamplight, colours quiet over the weather slate. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "wickthread", "count": 2, "coins": 562,
	},
	"otto_strap_for_note_board_forty_seventh": {
		"giver": "windgrass-otto", "target": "windgrass-ivo",
		"after": "otto_strap_for_signal_tower_forty_sixth",
		"name": "A Twice-Checked Strap for the Note Board",
		"ask": "Ivo's note board strap frays where the pinned cards worry it most, so I checked a sound one twice over for its frame. Carry it to the waystation board and tell him the courier station trusts his pinned thanks with its own.",
		"remind": "Ivo keeps the Eastern Waystation note board. A checked-twice strap for the board frame, whenever your road rests at the waystation.",
		"target_line": "Otto checked a strap for my board again? Then the notes hang level and proud. Tell him the board lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the note board frame in warm lamplight, pinned thanks stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "mist", "count": 2, "coins": 563,
	},
	"nessa_line_for_kettle_forty_seventh": {
		"giver": "windgrass-nessa", "target": "windgrass-mabel",
		"after": "nessa_line_for_note_board_forty_sixth",
		"name": "A Sound Tower Line for the Kettle Bench",
		"ask": "Mabel's kettle bench line sags a thumb's width where the steam worries it. Take her a sound tower line to brace it, and tell her the signal tower reads her bench's welcome kindly from above.",
		"remind": "Mabel tends the Eastern Waystation kettle. A sound line to brace the bench frame, whenever your road rests at the waystation.",
		"target_line": "Nessa sent a brace line for my bench again? Then the kettle hangs level for every rider. Tell her the bench lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the kettle bench frame in warm lamplight, steam stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "lantern_amber", "count": 3, "coins": 564,
	},
	"ivo_note_for_streamers_forty_seventh": {
		"giver": "windgrass-ivo", "target": "windgrass-sorrel",
		"after": "ivo_note_for_kettle_forty_sixth",
		"name": "A Pinned Note for the Streamer Poles",
		"ask": "A traveller pinned a thank-you note meant for Sorrel's streamer poles, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her ribbons' welcome where everyone can read it.",
		"remind": "Sorrel keeps the horizon streamer poles. A traveller's thank-you note from my board, owed to her ribbons, whenever your road follows the streamers.",
		"target_line": "A note for my poles, carried the last stretch kindly again? Then the ribbons did their work. Tell Ivo the streamers fly thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the streamer pole frame in warm lamplight, read twice while the ribbons stirred. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "bark", "count": 2, "coins": 565,
	},
	"mabel_tea_for_courier_station_forty_seventh": {
		"giver": "windgrass-mabel", "target": "windgrass-otto",
		"after": "mabel_tea_for_streamers_forty_sixth",
		"name": "Warm Kettle Tea for the Courier Station",
		"ask": "Otto checks his straps until his fingers forget to be warm. Take him a flask of kettle tea to the courier station, and tell him the bench misses his steady lamp when the riders come in cold, a Chorling humming by the yard gate.",
		"remind": "Otto saddles couriers at the courier station. A flask of kettle tea for strap-checking hands, whenever your road passes the station yard.",
		"target_line": "Mabel's tea at my station again? Then the straps can wait one warm minute. Tell her the station lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the courier station bench in warm lamplight, straps hanging level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "stew", "count": 1, "coins": 566,
	},
	"sorrel_ribbon_for_signal_tower_forty_seventh": {
		"giver": "windgrass-sorrel", "target": "windgrass-nessa",
		"after": "sorrel_ribbon_for_courier_station_forty_sixth",
		"name": "A Waystation Ribbon for the Signal Tower",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Nessa's signal tower frame. Carry it up and tell her the poles deserve to see the kind wind before the lantern answers it.",
		"remind": "Nessa keeps the signal tower ropes. A horizon ribbon for her tower frame, so the wind reads kindly before the lantern answers.",
		"target_line": "Sorrel's ribbon on my frame again? Then every rope hangs knowing the wind's mood. Tell her the tower light glows thanks, and her colours fly over our lantern now.",
		"done": "The ribbon flies by the signal tower frame in warm lamplight, reading the evening wind for late walkers. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 567,
	},
}

## Forty-eighth asks (wave 70): one more chain-gated errand
## per neighbour on ch5os_ask48_/ch5os_met48_/ch5os_done48_
## keys, home-side ring next offset (+3 plains / +3
## windgrass), none repeats the giver's forty-seventh door,
## targets once. Every giver has long since visited every
## other door, so these are home-side revisits, neighbour
## to neighbour.
const FORTY_EIGHTH_QUESTS := {
	"poppy_supper_for_bridgehead_forty_eighth": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_forty_seventh",
		"name": "A Camp Supper for the Bridgehead Keeper",
		"ask": "Willa sweeps the bridgehead stones until her own supper hour slips past the bridge lamps. Carry her a camp parcel, still warm, and tell her the fox camp counts her swept stones among the kindest crossings we know.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. A warm camp supper parcel from my pot, whenever your road crosses her stones kindly.",
		"target_line": "Poppy sent supper to the bridgehead again? Then the broom rests and eating comes first. Tell her the bridge lamps burn thanks toward her camp fire tonight.",
		"done": "The parcel rests by the bridgehead in warm lamplight, eaten slow while the swept stones cooled pale and kind. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "stew", "count": 1, "coins": 568,
	},
	"hollis_weather_for_camp_forty_eighth": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_forty_seventh",
		"name": "Settled Skies for the Fox Camp",
		"ask": "From the lookout the sky over Poppy's fox camp reads settled and settling kinder. Carry that word down to her, so she can set the supper stools in the open without watching the clouds between ladles.",
		"remind": "Poppy Ashkettle cooks at the fox camp. Word from my slate: settled tonight, settled tomorrow, stools out at leisure.",
		"target_line": "Hollis read settled skies for my camp again? Good, then the stools stay out. Tell him the camp fire answers his lookout light, ladle for forecast.",
		"done": "Word delivered at the fox camp, and the stools stayed out under a settled sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "wickthread", "count": 2, "coins": 569,
	},
	"marlowe_kind_miles_for_lookout_forty_eighth": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_forty_seventh",
		"name": "Kind Miles Chalked for the Owl Lookout",
		"ask": "I have chalked Hollis's owl lookout into the milestone reckoning once more, weather slate and all. Tell him the kind miles count every fair forecast his slate ever kept, chalked plain for all to read.",
		"remind": "Hollis Vane tends the owl lookout. The milestone reckons his forecasts among the kind miles, whenever your road climbs to his slate.",
		"target_line": "Marlowe chalked my lookout into the kind miles again? Then every forecast counts twice. Tell him the lookout lamp dips thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, lookout and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and watchers alike.",
		"material": "feather", "count": 3, "coins": 570,
	},
	"willa_standard_for_milestone_forty_eighth": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_forty_seventh",
		"name": "A Small Standard for the Milestone",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Marlowe's milestone where the chalk rests. Carry it along and tell him the bridge sends its colours to keep his kind miles company.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A small standard from my bridgehead cloth, to stand where the chalk lines rest.",
		"target_line": "Willa's standard for my milestone again? It will stand straight by the chalk. Tell her every kind mile I chalk now flies under both our colours, and the milestone thanks her.",
		"done": "The standard stands by the milestone in warm lamplight, colours quiet over the chalk lines. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 571,
	},
	"otto_strap_for_kettle_forty_eighth": {
		"giver": "windgrass-otto", "target": "windgrass-mabel",
		"after": "otto_strap_for_note_board_forty_seventh",
		"name": "A Twice-Checked Strap for the Kettle Bench",
		"ask": "Mabel's kettle bench strap frays where the steam worries it most, so I checked a sound one twice over for its frame. Carry it to the waystation bench and tell her the courier station trusts her welcome with its own.",
		"remind": "Mabel tends the Eastern Waystation kettle. A checked-twice strap for the bench frame, whenever your road rests at the waystation.",
		"target_line": "Otto checked a strap for my bench again? Then the kettle hangs level and proud. Tell him the bench lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the kettle bench frame in warm lamplight, steam stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 572,
	},
	"nessa_line_for_streamers_forty_eighth": {
		"giver": "windgrass-nessa", "target": "windgrass-sorrel",
		"after": "nessa_line_for_kettle_forty_seventh",
		"name": "A Sound Tower Line for the Streamer Poles",
		"ask": "Sorrel's streamer pole line sags a thumb's width where the horizon wind worries it. Take her a sound tower line to brace it, and tell her the signal tower reads her ribbons' welcome kindly from above.",
		"remind": "Sorrel keeps the horizon streamer poles. A sound line to brace the pole frame, whenever your road follows the streamers.",
		"target_line": "Nessa sent a brace line for my poles again? Then the ribbons fly level for every walker. Tell her the pole lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the streamer pole frame in warm lamplight, ribbons stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 573,
	},
	"ivo_note_for_courier_station_forty_eighth": {
		"giver": "windgrass-ivo", "target": "windgrass-otto",
		"after": "ivo_note_for_streamers_forty_seventh",
		"name": "A Pinned Note for the Courier Station",
		"ask": "A traveller pinned a thank-you note meant for Otto's courier station, then rode on before delivering it. Carry it the last stretch for them, and tell him the board keeps his station's welcome where everyone can read it.",
		"remind": "Otto saddles couriers at the courier station. A traveller's thank-you note from my board, owed to his station, whenever your road passes the yard.",
		"target_line": "A note for my station, carried the last stretch kindly again? Then the straps did their work. Tell Ivo the station lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the courier station bench in warm lamplight, read twice while the straps hung level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 574,
	},
	"mabel_tea_for_signal_tower_forty_eighth": {
		"giver": "windgrass-mabel", "target": "windgrass-nessa",
		"after": "mabel_tea_for_courier_station_forty_seventh",
		"name": "Warm Kettle Tea for the Signal Tower",
		"ask": "Nessa checks her tower ropes until her fingers forget to be warm. Take her a flask of kettle tea to the signal tower, and tell her the bench misses her steady lantern when the riders come in cold, a Chorling humming by the yard gate.",
		"remind": "Nessa keeps the signal tower ropes. A flask of kettle tea for rope-checking hands, whenever your road passes the tower foot.",
		"target_line": "Mabel's tea at my tower again? Then the ropes can wait one warm minute. Tell her the tower lantern glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the signal tower frame in warm lamplight, ropes hanging level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 575,
	},
	"sorrel_ribbon_for_note_board_forty_eighth": {
		"giver": "windgrass-sorrel", "target": "windgrass-ivo",
		"after": "sorrel_ribbon_for_signal_tower_forty_seventh",
		"name": "A Waystation Ribbon for the Note Board",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Ivo's note board frame. Carry it along and tell him the poles deserve to see the kind wind before the pinned thanks stir.",
		"remind": "Ivo keeps the Eastern Waystation note board. A horizon ribbon for his board frame, so the wind reads kindly before the notes answer.",
		"target_line": "Sorrel's ribbon on my frame again? Then every note hangs knowing the wind's mood. Tell her the board lamp glows thanks, and her colours fly over our thanks now.",
		"done": "The ribbon flies by the note board frame in warm lamplight, reading the evening wind for late walkers. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 576,
	},
}

## Forty-ninth asks (wave 71): one more chain-gated errand
## per neighbour on ch5os_ask49_/ch5os_met49_/ch5os_done49_
## keys, home-side ring next offset (+1 plains / +4
## windgrass), none repeats the giver's forty-eighth door,
## targets once. Every giver has long since visited every
## other door, so these are home-side revisits, neighbour
## to neighbour.
const FORTY_NINTH_QUESTS := {
	"poppy_supper_for_lookout_forty_ninth": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_forty_eighth",
		"name": "A Camp Supper for the Owl Lookout",
		"ask": "Hollis reads the sky from the lookout until his own supper hour slips past the first stars. Carry him a camp parcel, still warm, and tell him the fox camp counts his fair forecasts among the kindest weather we know.",
		"remind": "Hollis Vane tends the owl lookout above the road. A warm camp supper parcel from my pot, whenever your road climbs kindly to his slate.",
		"target_line": "Poppy sent supper up to the lookout again? Then the slate rests and eating comes first. Tell her the lookout lamp burns thanks toward her camp fire tonight.",
		"done": "The parcel rests by the lookout in warm lamplight, eaten slow while the evening sky settled pale and kind. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "mist", "count": 2, "coins": 577,
	},
	"hollis_weather_for_milestone_forty_ninth": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_forty_eighth",
		"name": "Settled Skies for the Milestone",
		"ask": "From the lookout the sky over Marlowe's milestone reads settled and settling kinder. Carry that word down to him, so he can chalk the kind miles in the open without watching the clouds between lines.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. Word from my slate: settled tonight, settled tomorrow, chalk out at leisure.",
		"target_line": "Hollis read settled skies for my milestone again? Good, then the chalk stays out. Tell him the milestone lamp answers his lookout light, line for forecast.",
		"done": "Word delivered at the milestone, and the chalk lines rested under a settled sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "lantern_amber", "count": 3, "coins": 578,
	},
	"marlowe_kind_miles_for_bridgehead_forty_ninth": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_forty_eighth",
		"name": "Kind Miles Chalked for the Bridgehead",
		"ask": "I have chalked Willa's bridgehead into the milestone reckoning once more, swept stones and all. Tell her the kind miles count every crossing her broom ever kept clear, chalked plain for all to read.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. The milestone reckons her swept stones among the kind miles, whenever your road crosses them.",
		"target_line": "Marlowe chalked my bridgehead into the kind miles again? Then every swept stone counts twice. Tell him the bridge lamps dip thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, bridgehead and road reckoned together. Marlowe left the milestone lamp lit warm for walkers alike.",
		"material": "bark", "count": 2, "coins": 579,
	},
	"willa_standard_for_camp_forty_ninth": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_forty_eighth",
		"name": "A Small Standard for the Fox Camp",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Poppy's fox camp where the supper stools stand. Carry it along and tell her the bridge sends its colours to keep her fire company.",
		"remind": "Poppy Ashkettle cooks at the fox camp. A small standard from my bridgehead cloth, to stand where the supper stools gather round.",
		"target_line": "Willa's standard for my camp again? It will stand straight by the stools. Tell her every supper I ladle now flies under both our colours, and the camp thanks her.",
		"done": "The standard stands by the fox camp in warm lamplight, colours quiet over the supper stools. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "stew", "count": 1, "coins": 580,
	},
	"otto_strap_for_streamers_forty_ninth": {
		"giver": "windgrass-otto", "target": "windgrass-sorrel",
		"after": "otto_strap_for_kettle_forty_eighth",
		"name": "A Twice-Checked Strap for the Streamer Poles",
		"ask": "Sorrel's streamer pole strap frays where the horizon wind worries it most, so I checked a sound one twice over for its frame. Carry it to the poles and tell her the courier station trusts her welcome with its own.",
		"remind": "Sorrel keeps the horizon streamer poles. A checked-twice strap for the pole frame, whenever your road follows the streamers home.",
		"target_line": "Otto checked a strap for my poles again? Then the ribbons hang level and proud. Tell him the pole lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the streamer pole frame in warm lamplight, ribbons stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "wickthread", "count": 2, "coins": 581,
	},
	"nessa_line_for_courier_station_forty_ninth": {
		"giver": "windgrass-nessa", "target": "windgrass-otto",
		"after": "nessa_line_for_streamers_forty_eighth",
		"name": "A Sound Tower Line for the Courier Station",
		"ask": "Otto's courier station line sags a thumb's width where the yard wind worries it. Take him a sound tower line to brace it, and tell him the signal tower reads his station's welcome kindly from above.",
		"remind": "Otto saddles couriers at the courier station. A sound line to brace the yard frame, whenever your road passes the station gate.",
		"target_line": "Nessa sent a brace line for my station again? Then the straps hang level for every rider. Tell her the station lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the courier station frame in warm lamplight, straps hanging level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "feather", "count": 3, "coins": 582,
	},
	"ivo_note_for_signal_tower_forty_ninth": {
		"giver": "windgrass-ivo", "target": "windgrass-nessa",
		"after": "ivo_note_for_courier_station_forty_eighth",
		"name": "A Pinned Note for the Signal Tower",
		"ask": "A traveller pinned a thank-you note meant for Nessa's signal tower, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her tower's welcome where everyone can read it.",
		"remind": "Nessa keeps the signal tower ropes. A traveller's thank-you note from my board, owed to her tower, whenever your road passes the tower foot.",
		"target_line": "A note for my tower, carried the last stretch kindly again? Then the ropes did their work. Tell Ivo the tower lantern glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the signal tower frame in warm lamplight, read twice while the ropes hung level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "mist", "count": 2, "coins": 583,
	},
	"mabel_tea_for_note_board_forty_ninth": {
		"giver": "windgrass-mabel", "target": "windgrass-ivo",
		"after": "mabel_tea_for_signal_tower_forty_eighth",
		"name": "Warm Kettle Tea for the Note Board",
		"ask": "Ivo reads his pinned notes until his fingers forget to be warm. Take him a flask of kettle tea to the note board, and tell him the bench misses his steady reading when the riders come in cold, a Chorling humming by the yard gate.",
		"remind": "Ivo keeps the Eastern Waystation note board. A flask of kettle tea for note-reading hands, whenever your road rests at the waystation.",
		"target_line": "Mabel's tea at my board again? Then the notes can wait one warm minute. Tell her the board lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the note board frame in warm lamplight, pinned thanks stirring over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "lantern_amber", "count": 3, "coins": 584,
	},
	"sorrel_ribbon_for_kettle_forty_ninth": {
		"giver": "windgrass-sorrel", "target": "windgrass-mabel",
		"after": "sorrel_ribbon_for_note_board_forty_eighth",
		"name": "A Waystation Ribbon for the Kettle Bench",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Mabel's kettle bench frame. Carry it along and tell her the poles deserve to see the kind wind before the kettle steam stirs.",
		"remind": "Mabel tends the Eastern Waystation kettle. A horizon ribbon for her bench frame, so the wind reads kindly before the steam answers.",
		"target_line": "Sorrel's ribbon on my frame again? Then the kettle hangs knowing the wind's mood. Tell her the bench lamp glows thanks, and her colours fly over our welcome now.",
		"done": "The ribbon flies by the kettle bench frame in warm lamplight, reading the evening wind for late walkers. Sorrel tied one more knot and called the horizon done.",
		"material": "bark", "count": 2, "coins": 585,
	},
}

## Fiftieth asks (wave 72): one more chain-gated errand
## per neighbour on ch5os_ask50_/ch5os_met50_/ch5os_done50_
## keys, home-side ring next offset (+2 plains / +1
## windgrass, wrapping past the giver's own door), none
## repeats the giver's forty-ninth door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const FIFTIETH_QUESTS := {
	"poppy_supper_for_milestone_fiftieth": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_forty_ninth",
		"name": "A Camp Supper for the Milestone",
		"ask": "Marlowe chalks kind miles until his own supper hour slips past the milestone lamp. Take him a camp supper parcel from my pot, still warm, and tell him the fox camp thanks him for every mile he ever chalked kindly.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A warm supper parcel from my pot, whenever your road passes his chalk lines kindly.",
		"target_line": "Poppy cooked for the milestone again? Then the chalk rests and supper comes first. Tell her the milestone lamp burns thanks toward her camp fire tonight.",
		"done": "The parcel rests by the milestone in warm lamplight, eaten slow while the kind miles dried in the evening air. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "stew", "count": 1, "coins": 586,
	},
	"hollis_weather_for_bridgehead_fiftieth": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_forty_ninth",
		"name": "Kind Weather for the Bridgehead",
		"ask": "From the lookout the sky over Willa's bridgehead reads gentle and settling gentler. Carry that word down to her, so she can sweep the stones in the open without watching the clouds between strokes.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. Word from my slate: gentle tonight, gentle tomorrow, sweep out at leisure.",
		"target_line": "Hollis read kind skies for my bridgehead again? Good, then the broom stays out. Tell him the bridge lamps answer his lookout light, stone for forecast.",
		"done": "Word delivered at the bridgehead, and the broom stayed out under a kind sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "wickthread", "count": 2, "coins": 587,
	},
	"marlowe_kind_miles_for_camp_fiftieth": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_forty_ninth",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "I have chalked Poppy's fox camp into the milestone reckoning once more, supper stools and all. Tell her the kind miles count every warm welcome her camp fire ever kept, chalked plain for all to read.",
		"remind": "Poppy Ashkettle cooks at the fox camp. The milestone reckons her welcomes among the kind miles, whenever your road rests at her fire.",
		"target_line": "Marlowe chalked my camp into the kind miles again? Then every supper counts twice. Tell him the camp fire dips thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, camp and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and cooks alike.",
		"material": "feather", "count": 3, "coins": 588,
	},
	"willa_standard_for_lookout_fiftieth": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_forty_ninth",
		"name": "A Small Standard for the Lookout",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Hollis's owl lookout where the forecast slate rests. Carry it up and tell him the bridge sends its colours to keep his kind weather company.",
		"remind": "Hollis Vane tends the owl lookout. A small standard from my bridgehead cloth, to stand where the forecast slate rests.",
		"target_line": "Willa's standard for my lookout again? It will stand straight by the slate. Tell her every forecast I read now flies under both our colours, and the lookout thanks her.",
		"done": "The standard stands by the lookout in warm lamplight, colours quiet over the forecast slate. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 589,
	},
	"otto_strap_for_signal_tower_fiftieth": {
		"giver": "windgrass-otto", "target": "windgrass-nessa",
		"after": "otto_strap_for_streamers_forty_ninth",
		"name": "A Checked Strap for the Signal Tower",
		"ask": "Nessa's signal tower strap frays where the ropes worry it most, so I checked a sound one twice over for its frame. Carry it up to the tower and tell her the courier station trusts her lantern with its own.",
		"remind": "Nessa keeps the signal tower ropes. A checked-twice strap for the tower frame, whenever your road passes beneath the tower.",
		"target_line": "Otto checked a strap for my tower again? Then the ropes hang level and proud. Tell him the tower lantern glows thanks toward the courier station tonight.",
		"done": "The strap rests on the signal tower frame in warm lamplight, ropes stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 590,
	},
	"nessa_line_for_note_board_fiftieth": {
		"giver": "windgrass-nessa", "target": "windgrass-ivo",
		"after": "nessa_line_for_courier_station_forty_ninth",
		"name": "A Tower Line for the Note Board",
		"ask": "Ivo's note board line sags a thumb's width where the pinned notes worry it. Take him a sound tower line to brace it, and tell him the signal tower reads his warm welcome kindly from above.",
		"remind": "Ivo keeps the Eastern Waystation note board. A sound line to brace the board frame, whenever your road passes the board.",
		"target_line": "Nessa sent a brace line for my board again? Then the notes hang level for every reader. Tell her the board lamp glows thanks, and the tower lantern is welcome at my frame.",
		"done": "The line braces the note board frame in warm lamplight, pinned thanks stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 591,
	},
	"ivo_note_for_kettle_fiftieth": {
		"giver": "windgrass-ivo", "target": "windgrass-mabel",
		"after": "ivo_note_for_signal_tower_forty_ninth",
		"name": "A Traveller's Note for the Kettle Bench",
		"ask": "A traveller pinned a thank-you note meant for Mabel's kettle bench, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her warm welcome where everyone can read it.",
		"remind": "Mabel tends the Eastern Waystation kettle. A traveller's thank-you note from my board, owed to her welcome, whenever your road rests at the waystation.",
		"target_line": "A note for my bench, carried the last stretch kindly again? Then the kettle did its work. Tell Ivo the bench lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the kettle bench in warm lamplight, read twice while the steam rose level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 592,
	},
	"mabel_tea_for_streamers_fiftieth": {
		"giver": "windgrass-mabel", "target": "windgrass-sorrel",
		"after": "mabel_tea_for_note_board_forty_ninth",
		"name": "Kettle Tea for the Streamer Poles",
		"ask": "Sorrel minds her ribbons until her fingers forget to be warm. Take her a flask of kettle tea out to the streamer poles, and tell her the bench misses her horizon welcome when the riders come in cold.",
		"remind": "Sorrel keeps the horizon streamer poles. A flask of kettle tea for ribbon-minding hands, whenever your road follows the streamers home.",
		"target_line": "Mabel's tea at my poles again? Then the ribbons can wait one warm minute. Tell her the streamers glow thanks toward the bench, every evening of it.",
		"done": "The flask rests by the streamer pole frame in warm lamplight, ribbons stirring level over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 593,
	},
	"sorrel_ribbon_for_courier_station_fiftieth": {
		"giver": "windgrass-sorrel", "target": "windgrass-otto",
		"after": "sorrel_ribbon_for_kettle_forty_ninth",
		"name": "A Horizon Ribbon for the Courier Station",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Otto's courier station frame. Carry it to the station and tell him the poles deserve to see the kind wind before the riders answer, a Chorling humming somewhere along the ribbons.",
		"remind": "Otto saddles couriers at the courier station. A horizon ribbon for his station frame, so the wind reads kindly before the riders answer.",
		"target_line": "Sorrel's ribbon on my frame again? Then every strap hangs knowing the wind's mood. Tell her the station lamp glows thanks, and her colours fly over our checked-twice kindness now.",
		"done": "The ribbon flies by the courier station frame in warm lamplight, reading the evening wind for late riders. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 594,
	},
}

## Fifty-first asks (wave 73): one more chain-gated errand
## per neighbour on ch5os_ask51_/ch5os_met51_/ch5os_done51_
## keys, home-side ring next offset (+3 plains / +2
## windgrass), none repeats the giver's fiftieth door,
## targets once. Every giver has long since visited every
## other door, so these are home-side revisits, neighbour
## to neighbour.
const FIFTY_FIRST_QUESTS := {
	"poppy_supper_for_bridgehead_fifty_first": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_fiftieth",
		"name": "A Camp Supper for the Bridgehead",
		"ask": "Willa sweeps the bridgehead stones until her own supper hour slips past the bridge lamps. Carry her a camp parcel, still warm, and tell her the fox camp counts her clear crossings among the kindest roads we know.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. A warm camp supper parcel from my pot, whenever your road crosses her swept stones kindly.",
		"target_line": "Poppy sent supper to the bridgehead again? Then the broom rests and eating comes first. Tell her the bridge lamps burn thanks toward her camp fire tonight.",
		"done": "The parcel rests by the bridgehead in warm lamplight, eaten slow while the swept stones cooled pale and kind. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "mist", "count": 2, "coins": 595,
	},
	"hollis_weather_for_camp_fifty_first": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_fiftieth",
		"name": "Settled Skies for the Fox Camp",
		"ask": "From the lookout the sky over Poppy's fox camp reads settled and settling kinder. Carry that word down to her, so she can set the supper stools in the open without watching the clouds between ladles.",
		"remind": "Poppy Ashkettle cooks at the fox camp. Word from my slate: settled tonight, settled tomorrow, stools out at leisure.",
		"target_line": "Hollis read settled skies for my camp again? Good, then the stools stay out. Tell him the camp fire answers his lookout light, supper for forecast.",
		"done": "Word delivered at the fox camp, and the stools rested under a settled sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "lantern_amber", "count": 3, "coins": 596,
	},
	"marlowe_kind_miles_for_lookout_fifty_first": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_fiftieth",
		"name": "Kind Miles Chalked for the Lookout",
		"ask": "I have chalked Hollis's lookout into the milestone reckoning once more, forecast slate and all. Tell him the kind miles count every fair sky his slate ever promised, chalked plain for all to read.",
		"remind": "Hollis Vane tends the owl lookout. The milestone reckons his forecasts among the kind miles, whenever your road climbs to his slate.",
		"target_line": "Marlowe chalked my lookout into the kind miles again? Then every forecast counts twice. Tell him the lookout lamp dips thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, lookout and road reckoned together. Marlowe left the milestone lamp lit warm for walkers alike.",
		"material": "bark", "count": 2, "coins": 597,
	},
	"willa_standard_for_milestone_fifty_first": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_fiftieth",
		"name": "A Small Standard for the Milestone",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Marlowe's milestone where the chalk lines rest. Carry it along and tell him the bridge sends its colours to keep his kind miles company.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A small standard from my bridgehead cloth, to stand where the chalk lines gather round.",
		"target_line": "Willa's standard for my milestone again? It will stand straight by the chalk. Tell her every kind mile I reckon now flies under both our colours, and the milestone thanks her.",
		"done": "The standard stands by the milestone in warm lamplight, colours quiet over the chalk lines. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "stew", "count": 1, "coins": 598,
	},
	"otto_strap_for_note_board_fifty_first": {
		"giver": "windgrass-otto", "target": "windgrass-ivo",
		"after": "otto_strap_for_signal_tower_fiftieth",
		"name": "A Twice-Checked Strap for the Note Board",
		"ask": "Ivo's note board strap frays where the pinned notes worry it most, so I checked a sound one twice over for its frame. Carry it to the board and tell him the courier station trusts his warm welcome with its own.",
		"remind": "Ivo keeps the Eastern Waystation note board. A checked-twice strap for the board frame, whenever your road rests at the waystation.",
		"target_line": "Otto checked a strap for my board again? Then the notes hang level and proud. Tell him the board lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the note board frame in warm lamplight, pinned thanks stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "wickthread", "count": 2, "coins": 599,
	},
	"nessa_line_for_kettle_fifty_first": {
		"giver": "windgrass-nessa", "target": "windgrass-mabel",
		"after": "nessa_line_for_note_board_fiftieth",
		"name": "A Sound Tower Line for the Kettle Bench",
		"ask": "Mabel's kettle bench line sags a thumb's width where the steam worries it. Take her a sound tower line to brace it, and tell her the signal tower reads her bench's welcome kindly from above.",
		"remind": "Mabel tends the Eastern Waystation kettle. A sound line to brace the bench frame, whenever your road rests at the waystation.",
		"target_line": "Nessa sent a brace line for my bench again? Then the cups hang level for every guest. Tell her the bench lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the kettle bench frame in warm lamplight, cups hanging level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "feather", "count": 3, "coins": 600,
	},
	"ivo_note_for_streamers_fifty_first": {
		"giver": "windgrass-ivo", "target": "windgrass-sorrel",
		"after": "ivo_note_for_kettle_fiftieth",
		"name": "A Pinned Note for the Streamer Poles",
		"ask": "A traveller pinned a thank-you note meant for Sorrel's streamer poles, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her horizon welcome where everyone can read it.",
		"remind": "Sorrel keeps the horizon streamer poles. A traveller's thank-you note from my board, owed to her poles, whenever your road follows the streamers home.",
		"target_line": "A note for my poles, carried the last stretch kindly again? Then the ribbons did their work. Tell Ivo the pole lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the streamer pole frame in warm lamplight, read twice while the ribbons hung level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "mist", "count": 2, "coins": 601,
	},
	"mabel_tea_for_courier_station_fifty_first": {
		"giver": "windgrass-mabel", "target": "windgrass-otto",
		"after": "mabel_tea_for_streamers_fiftieth",
		"name": "Warm Kettle Tea for the Courier Station",
		"ask": "Otto checks his straps until his fingers forget to be warm. Take him a flask of kettle tea to the courier station, and tell him the bench misses his steady welcome when the riders come in cold, a Chorling humming by the station gate.",
		"remind": "Otto saddles couriers at the courier station. A flask of kettle tea for strap-checking hands, whenever your road passes the station gate.",
		"target_line": "Mabel's tea at my station again? Then the straps can wait one warm minute. Tell her the station lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the courier station frame in warm lamplight, checked straps stirring over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "lantern_amber", "count": 3, "coins": 602,
	},
	"sorrel_ribbon_for_signal_tower_fifty_first": {
		"giver": "windgrass-sorrel", "target": "windgrass-nessa",
		"after": "sorrel_ribbon_for_courier_station_fiftieth",
		"name": "A Horizon Ribbon for the Signal Tower",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Nessa's signal tower frame. Carry it up and tell her the poles deserve to see the kind wind before the tower lantern stirs.",
		"remind": "Nessa keeps the signal tower ropes. A horizon ribbon for her tower frame, so the wind reads kindly before the lantern answers.",
		"target_line": "Sorrel's ribbon on my frame again? Then the ropes hang knowing the wind's mood. Tell her the tower lantern glows thanks, and her colours fly over our welcome now.",
		"done": "The ribbon flies by the signal tower frame in warm lamplight, reading the evening wind for late walkers. Sorrel tied one more knot and called the horizon done.",
		"material": "bark", "count": 2, "coins": 603,
	},
}

## Fifty-second asks (wave 74): one more chain-gated errand
## per neighbour on ch5os_ask52_/ch5os_met52_/ch5os_done52_
## keys, home-side ring next offset (+1 plains wrapping
## past the giver's own door / +3 windgrass), none repeats
## the giver's fifty-first door, targets once. Every giver
## has long since visited every other door, so these are
## home-side revisits, neighbour to neighbour.
const FIFTY_SECOND_QUESTS := {
	"poppy_supper_for_lookout_fifty_second": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_fifty_first",
		"name": "A Camp Supper for the Lookout",
		"ask": "Hollis reads the sky from the lookout until his own supper hour slips past the lamp-lighting. Carry him a camp parcel, still warm, and tell him the fox camp counts his fair forecasts among the kindest roads we know.",
		"remind": "Hollis Vane tends the owl lookout. A warm camp supper parcel from my pot, whenever your road climbs to his slate kindly.",
		"target_line": "Poppy sent supper up to the lookout again? Then the slate rests and eating comes first. Tell her the lookout lamp burns thanks toward her camp fire tonight.",
		"done": "The parcel rests by the lookout in warm lamplight, eaten slow while the settled sky cooled pale and kind. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "stew", "count": 1, "coins": 604,
	},
	"hollis_weather_for_milestone_fifty_second": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_fifty_first",
		"name": "Settled Skies for the Milestone",
		"ask": "From the lookout the sky over Marlowe's milestone reads settled and settling kinder. Carry that word down to him, so he can chalk his kind miles in the open without watching the clouds between lines.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. Word from my slate: settled tonight, settled tomorrow, chalk out at leisure.",
		"target_line": "Hollis read settled skies for my milestone again? Good, then the chalk stays out. Tell him every kind mile answers his lookout light, reckoning for forecast.",
		"done": "Word delivered at the milestone, and the chalk lines rested under a settled sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "wickthread", "count": 2, "coins": 605,
	},
	"marlowe_kind_miles_for_bridgehead_fifty_second": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_fifty_first",
		"name": "Kind Miles Chalked for the Bridgehead",
		"ask": "I have chalked Willa's bridgehead into the milestone reckoning once more, swept stones and all. Tell her the kind miles count every clear crossing her broom ever promised, chalked plain for all to read.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. The milestone reckons her clear crossings among the kind miles, whenever your road crosses her stones.",
		"target_line": "Marlowe chalked my bridgehead into the kind miles again? Then every crossing counts twice. Tell him the bridge lamps dip thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, bridgehead and road reckoned together. Marlowe left the milestone lamp lit warm for walkers alike.",
		"material": "feather", "count": 3, "coins": 606,
	},
	"willa_standard_for_camp_fifty_second": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_fifty_first",
		"name": "A Small Standard for the Fox Camp",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Poppy's fox camp where the supper stools gather. Carry it along and tell her the bridge sends its colours to keep her camp fire company.",
		"remind": "Poppy Ashkettle cooks at the fox camp. A small standard from my bridgehead cloth, to stand where the supper stools gather round.",
		"target_line": "Willa's standard for my camp again? It will stand straight by the stools. Tell her every supper I serve now flies under both our colours, and the camp thanks her.",
		"done": "The standard stands by the fox camp in warm lamplight, colours quiet over the supper stools. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 607,
	},
	"otto_strap_for_kettle_fifty_second": {
		"giver": "windgrass-otto", "target": "windgrass-mabel",
		"after": "otto_strap_for_note_board_fifty_first",
		"name": "A Twice-Checked Strap for the Kettle Bench",
		"ask": "Mabel's kettle bench strap frays where the cups worry it most, so I checked a sound one twice over for its frame. Carry it to the bench and tell her the courier station trusts her warm welcome with its own.",
		"remind": "Mabel tends the Eastern Waystation kettle. A checked-twice strap for the bench frame, whenever your road rests at the waystation.",
		"target_line": "Otto checked a strap for my bench again? Then the cups hang level and proud. Tell him the bench lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the kettle bench frame in warm lamplight, hanging cups stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 608,
	},
	"nessa_line_for_streamers_fifty_second": {
		"giver": "windgrass-nessa", "target": "windgrass-sorrel",
		"after": "nessa_line_for_kettle_fifty_first",
		"name": "A Sound Tower Line for the Streamer Poles",
		"ask": "Sorrel's streamer pole line sags a thumb's width where the ribbons worry it. Take her a sound tower line to brace it, and tell her the signal tower reads her horizon welcome kindly from above.",
		"remind": "Sorrel keeps the horizon streamer poles. A sound line to brace the pole frame, whenever your road follows the streamers home.",
		"target_line": "Nessa sent a brace line for my poles again? Then the ribbons hang level for every rider. Tell her the pole lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the streamer pole frame in warm lamplight, ribbons hanging level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 609,
	},
	"ivo_note_for_courier_station_fifty_second": {
		"giver": "windgrass-ivo", "target": "windgrass-otto",
		"after": "ivo_note_for_streamers_fifty_first",
		"name": "A Pinned Note for the Courier Station",
		"ask": "A traveller pinned a thank-you note meant for Otto's courier station, then rode on before delivering it. Carry it the last stretch for them, and tell him the board keeps his steady welcome where everyone can read it.",
		"remind": "Otto saddles couriers at the courier station. A traveller's thank-you note from my board, owed to his station, whenever your road passes the gate.",
		"target_line": "A note for my station, carried the last stretch kindly again? Then the checked straps did their work. Tell Ivo the station lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the courier station frame in warm lamplight, read twice while the straps hung level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 610,
	},
	"mabel_tea_for_signal_tower_fifty_second": {
		"giver": "windgrass-mabel", "target": "windgrass-nessa",
		"after": "mabel_tea_for_courier_station_fifty_first",
		"name": "Warm Kettle Tea for the Signal Tower",
		"ask": "Nessa minds her tower ropes until her fingers forget to be warm. Take her a flask of kettle tea up to the signal tower, and tell her the bench misses her lantern welcome when the walkers come in cold, a Chorling humming by the tower stair.",
		"remind": "Nessa keeps the signal tower ropes. A flask of kettle tea for rope-minding hands, whenever your road climbs to the tower lantern.",
		"target_line": "Mabel's tea at my tower again? Then the ropes can wait one warm minute. Tell her the tower lantern glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the signal tower frame in warm lamplight, coiled ropes stirring over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 611,
	},
	"sorrel_ribbon_for_note_board_fifty_second": {
		"giver": "windgrass-sorrel", "target": "windgrass-ivo",
		"after": "sorrel_ribbon_for_signal_tower_fifty_first",
		"name": "A Horizon Ribbon for the Note Board",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Ivo's note board frame. Carry it to the board and tell him the poles deserve to see the kind wind before the pinned notes stir.",
		"remind": "Ivo keeps the Eastern Waystation note board. A horizon ribbon for his board frame, so the wind reads kindly before the notes answer.",
		"target_line": "Sorrel's ribbon on my frame again? Then the notes hang knowing the wind's mood. Tell her the board lamp glows thanks, and her colours fly over our welcome now.",
		"done": "The ribbon flies by the note board frame in warm lamplight, reading the evening wind for late travellers. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 612,
	},
}

## Fifty-third asks (wave 75): one more chain-gated errand
## per neighbour on ch5os_ask53_/ch5os_met53_/ch5os_done53_
## keys, home-side ring next offset (+2 plains / +4
## windgrass), none repeats the giver's fifty-second door,
## targets once. Every giver has long since visited every
## other door, so these are home-side revisits, neighbour
## to neighbour.
const FIFTY_THIRD_QUESTS := {
	"poppy_supper_for_milestone_fifty_third": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_fifty_second",
		"name": "A Camp Supper for the Milestone Keeper",
		"ask": "Marlowe chalks his kind miles straight through the supper hour when the road is busy. Carry him a camp parcel from my pot, still warm, and tell him the fox camp counts his milestone among the places a traveller is always expected home.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A warm camp supper parcel, whenever your road passes his chalk lines and the lamp is lit.",
		"target_line": "Poppy cooked for the milestone again? Then the chalk rests and supper comes first. Tell her the milestone lamp burns thanks toward her camp fire, every kind mile of it.",
		"done": "The parcel rests by the milestone in warm lamplight, eaten slow while the chalk dried pale beside the road. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "stew", "count": 1, "coins": 613,
	},
	"hollis_weather_for_bridgehead_fifty_third": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_fifty_second",
		"name": "Fair Skies for the Bridgehead",
		"ask": "From the lookout the sky over Willa's bridgehead reads fair and settling fairer, with a Chorling riding the warm air above the stones. Carry that word down to her, so she can mend her standards in the open without watching the clouds between stitches.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. Word from my slate: fair tonight, fair tomorrow, mend out at leisure.",
		"target_line": "Hollis read fair skies for my bridgehead again? Good, then the cloth stays out. Tell him the bridge lamps answer his lookout light, stitch for forecast.",
		"done": "Word delivered at the bridgehead, and the mending stayed out under a fair sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "wickthread", "count": 2, "coins": 614,
	},
	"marlowe_kind_miles_for_camp_fifty_third": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_fifty_second",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "The milestone reckoning has a fresh chalk line for Poppy's fox camp, supper stools and all, counted in the open where walkers can read it. Tell her the kind miles keep her warm welcome at the head of the road home.",
		"remind": "Poppy Ashkettle cooks at the fox camp. A fresh chalk line reckons her welcome among the kind miles, whenever your road rests at her fire.",
		"target_line": "A fresh chalk line for my camp, counted in the open? Then every supper is witnessed kindly. Tell Marlowe the camp fire dips thanks toward his milestone tonight.",
		"done": "The fresh chalk line rests on the milestone in evening lamplight, camp and road reckoned together. Marlowe left the milestone lamp lit warm for walkers and cooks alike.",
		"material": "feather", "count": 3, "coins": 615,
	},
	"willa_standard_for_lookout_fifty_third": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_fifty_second",
		"name": "A Small Standard for the Lookout",
		"ask": "A small ally standard came off my mending frame this morning, bridgehead colours and all, and it belongs by Hollis's owl lookout. Carry it up and tell him the bridge sends its colours to stand beside his forecast slate.",
		"remind": "Hollis Vane tends the owl lookout. A freshly mended standard from my frame, to stand beside the forecast slate.",
		"target_line": "A standard fresh off Willa's mending frame, for my lookout? It will stand straight by the slate. Tell her every forecast I read now flies under both our colours, and the lookout thanks her.",
		"done": "The standard stands by the lookout in warm lamplight, colours quiet over the forecast slate. Willa folded her mending cloth once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 616,
	},
	"otto_strap_for_streamers_fifty_third": {
		"giver": "windgrass-otto", "target": "windgrass-sorrel",
		"after": "otto_strap_for_kettle_fifty_second",
		"name": "A Checked Strap for the Streamer Poles",
		"ask": "Sorrel's streamer pole strap frays where the ribbons worry it most, so I checked a sound one twice over for its frame. Carry it out to the poles and tell her the courier station trusts her horizon welcome with its own.",
		"remind": "Sorrel keeps the horizon streamer poles. A checked-twice strap for the pole frame, whenever your road follows the streamers home.",
		"target_line": "Otto checked a strap for my poles again? Then the ribbons hang level and proud. Tell him the pole lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the streamer pole frame in warm lamplight, ribbons stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 617,
	},
	"nessa_line_for_courier_station_fifty_third": {
		"giver": "windgrass-nessa", "target": "windgrass-otto",
		"after": "nessa_line_for_streamers_fifty_second",
		"name": "A Sound Tower Line for the Courier Station",
		"ask": "Otto's courier station line sags a thumb's width where the checked straps worry it. Take him a sound tower line to brace it, and tell him the signal tower reads his steady welcome kindly from above.",
		"remind": "Otto saddles couriers at the courier station. A sound line to brace the station frame, whenever your road passes the gate.",
		"target_line": "Nessa sent a brace line for my station again? Then the straps hang level for every rider. Tell her the station lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the courier station frame in warm lamplight, straps hanging level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 618,
	},
	"ivo_note_for_signal_tower_fifty_third": {
		"giver": "windgrass-ivo", "target": "windgrass-nessa",
		"after": "ivo_note_for_courier_station_fifty_second",
		"name": "A Pinned Note for the Signal Tower",
		"ask": "A traveller pinned a thank-you note meant for Nessa's signal tower, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her lantern welcome where everyone can read it.",
		"remind": "Nessa keeps the signal tower ropes. A traveller's thank-you note from my board, owed to her lantern, whenever your road climbs to the tower.",
		"target_line": "A note for my tower, carried the last stretch kindly again? Then the ropes did their work. Tell Ivo the tower lantern glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the signal tower frame in warm lamplight, read twice while the ropes hung level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 619,
	},
	"mabel_tea_for_note_board_fifty_third": {
		"giver": "windgrass-mabel", "target": "windgrass-ivo",
		"after": "mabel_tea_for_signal_tower_fifty_second",
		"name": "Warm Kettle Tea for the Note Board",
		"ask": "Ivo minds his pinned notes until his fingers forget to be warm. Take him a flask of kettle tea out to the note board, and tell him the bench misses his warm reading when the walkers come in cold.",
		"remind": "Ivo keeps the Eastern Waystation note board. A flask of kettle tea for note-minding hands, whenever your road passes the board frame.",
		"target_line": "Mabel's tea at my board again? Then the notes can wait one warm minute. Tell her the board lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the note board frame in warm lamplight, pinned thanks stirring over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 620,
	},
	"sorrel_ribbon_for_kettle_fifty_third": {
		"giver": "windgrass-sorrel", "target": "windgrass-mabel",
		"after": "sorrel_ribbon_for_note_board_fifty_second",
		"name": "A Horizon Ribbon for the Kettle Bench",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Mabel's kettle bench frame. Carry it to the bench and tell her the poles deserve to see the kind wind before the cups stir.",
		"remind": "Mabel tends the Eastern Waystation kettle. A horizon ribbon for her bench frame, so the wind reads kindly before the steam answers.",
		"target_line": "Sorrel's ribbon on my frame again? Then the cups hang knowing the wind's mood. Tell her the bench lamp glows thanks, and her colours fly over our welcome now.",
		"done": "The ribbon flies by the kettle bench frame in warm lamplight, reading the evening wind for late travellers. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 621,
	},
}

## Fifty-fourth asks (wave 76): one more chain-gated errand
## per neighbour on ch5os_ask54_/ch5os_met54_/ch5os_done54_
## keys, home-side ring next offset (+3 plains / +1
## windgrass), none repeats the giver's fifty-third door,
## targets once. Every giver has long since visited every
## other door, so these are home-side revisits, neighbour to
## neighbour.
const FIFTY_FOURTH_QUESTS := {
	"poppy_supper_for_bridgehead_fifty_fourth": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_fifty_third",
		"name": "A Camp Supper for the Bridgehead",
		"ask": "Willa sweeps the bridgehead until the lamps are lit and her own supper slips past the hour. Carry her a camp parcel, still warm, and tell her the fox camp counts her clear crossings among the kindest roads we know.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. A warm camp supper parcel from my pot, whenever your road crosses her swept stones kindly.",
		"target_line": "Poppy sent supper to the bridgehead again? Then the broom rests and eating comes first. Tell her the bridge lamps burn thanks toward her camp fire tonight.",
		"done": "The parcel rests by the bridgehead in warm lamplight, eaten slow while the settled sky cooled pale and kind. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "stew", "count": 1, "coins": 622,
	},
	"hollis_weather_for_camp_fifty_fourth": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_fifty_third",
		"name": "Settled Skies for the Fox Camp",
		"ask": "From the lookout the sky over Poppy's fox camp reads settled and settling kinder. Carry that word down to her, so she can set the supper stools in the open without watching the clouds between servings.",
		"remind": "Poppy Ashkettle cooks at the fox camp. Word from my slate: settled tonight, settled tomorrow, stools out under the open sky.",
		"target_line": "Hollis read settled skies for my camp again? Good, then the stools stay out. Tell him every supper I serve answers his lookout light, bowl for forecast.",
		"done": "Word delivered at the fox camp, and the supper stools rested under a settled sky. Hollis trimmed the lookout lamp and left it burning warm for the road below.",
		"material": "wickthread", "count": 2, "coins": 623,
	},
	"marlowe_kind_miles_for_lookout_fifty_fourth": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_fifty_third",
		"name": "Kind Miles Chalked for the Lookout",
		"ask": "I have chalked Hollis's lookout into the milestone reckoning once more, fair forecasts and all. Tell him the kind miles count every settled sky his slate ever promised, chalked plain for all to read.",
		"remind": "Hollis Vane tends the owl lookout. The milestone reckons his fair forecasts among the kind miles, whenever your road climbs to his slate.",
		"target_line": "Marlowe chalked my lookout into the kind miles again? Then every forecast counts twice. Tell him the lookout lamp dips thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, lookout and road reckoned together. Marlowe left the milestone lamp lit warm for walkers alike.",
		"material": "feather", "count": 3, "coins": 624,
	},
	"willa_standard_for_milestone_fifty_fourth": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_fifty_third",
		"name": "A Small Standard for the Milestone",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Marlowe's milestone where the kind miles gather. Carry it along and tell him the bridge sends its colours to keep his chalk lines company.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A small standard from my bridgehead cloth, to stand where the kind miles are chalked round.",
		"target_line": "Willa's standard for my milestone again? It will stand straight by the chalk. Tell her every kind mile I reckon now flies under both our colours, and the road thanks her.",
		"done": "The standard stands by the milestone in warm lamplight, colours quiet over the chalk lines. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 625,
	},
	"otto_strap_for_signal_tower_fifty_fourth": {
		"giver": "windgrass-otto", "target": "windgrass-nessa",
		"after": "otto_strap_for_streamers_fifty_third",
		"name": "A Twice-Checked Strap for the Signal Tower",
		"ask": "Nessa's tower rope strap frays where the climbing hands worry it most, so I checked a sound one twice over for its frame. Carry it to the tower and tell her the courier station trusts her lantern welcome with its own.",
		"remind": "Nessa keeps the signal tower ropes. A checked-twice strap for the tower frame, whenever your road climbs to the tower lantern.",
		"target_line": "Otto checked a strap for my tower again? Then the ropes hang level and proud. Tell him the tower lantern glows thanks toward the courier station tonight.",
		"done": "The strap rests on the signal tower frame in warm lamplight, hanging ropes stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 626,
	},
	"nessa_line_for_note_board_fifty_fourth": {
		"giver": "windgrass-nessa", "target": "windgrass-ivo",
		"after": "nessa_line_for_courier_station_fifty_third",
		"name": "A Sound Tower Line for the Note Board",
		"ask": "Ivo's note board line sags a thumb's width where the pinned notes worry it. Take him a sound tower line to brace it, and tell him the signal tower reads his board welcome kindly from above.",
		"remind": "Ivo keeps the Eastern Waystation note board. A sound line to brace the board frame, whenever your road rests at the waystation.",
		"target_line": "Nessa sent a brace line for my board again? Then the notes hang level for every reader. Tell her the board lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the note board frame in warm lamplight, pinned notes hanging level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 627,
	},
	"ivo_note_for_kettle_fifty_fourth": {
		"giver": "windgrass-ivo", "target": "windgrass-mabel",
		"after": "ivo_note_for_signal_tower_fifty_third",
		"name": "A Pinned Note for the Kettle Bench",
		"ask": "A traveller pinned a thank-you note meant for Mabel's kettle bench, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her warm welcome where everyone can read it.",
		"remind": "Mabel tends the Eastern Waystation kettle. A traveller's thank-you note from my board, owed to her bench, whenever your road passes the gate.",
		"target_line": "A note for my bench, carried the last stretch kindly again? Then the kettle did its work. Tell Ivo the bench lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the kettle bench frame in warm lamplight, read twice while the cups hung level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 628,
	},
	"mabel_tea_for_streamers_fifty_fourth": {
		"giver": "windgrass-mabel", "target": "windgrass-sorrel",
		"after": "mabel_tea_for_note_board_fifty_third",
		"name": "Warm Kettle Tea for the Streamer Poles",
		"ask": "Sorrel minds her streamer poles until her fingers forget to be warm. Take her a flask of kettle tea out to the poles, and tell her the bench misses her ribbon welcome when the walkers come in cold, a Chorling humming by the pole stair.",
		"remind": "Sorrel keeps the horizon streamer poles. A flask of kettle tea for ribbon-minding hands, whenever your road follows the streamers home.",
		"target_line": "Mabel's tea at my poles again? Then the ribbons can wait one warm minute. Tell her the pole lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the streamer pole frame in warm lamplight, ribbons stirring over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 629,
	},
	"sorrel_ribbon_for_courier_station_fifty_fourth": {
		"giver": "windgrass-sorrel", "target": "windgrass-otto",
		"after": "sorrel_ribbon_for_kettle_fifty_third",
		"name": "A Horizon Ribbon for the Courier Station",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Otto's courier station frame. Carry it to the station and tell him the poles deserve to see the kind wind before the checked straps stir.",
		"remind": "Otto saddles couriers at the courier station. A horizon ribbon for his station frame, so the wind reads kindly before the straps answer.",
		"target_line": "Sorrel's ribbon on my frame again? Then the straps hang knowing the wind's mood. Tell her the station lamp glows thanks, and her colours fly over our welcome now.",
		"done": "The ribbon flies by the courier station frame in warm lamplight, reading the evening wind for late travellers. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 630,
	},
}

## Fifty-fifth asks (wave 77): one more chain-gated errand
## per neighbour on ch5os_ask55_/ch5os_met55_/ch5os_done55_
## keys, home-side ring next offset (+1 plains wrap / +2
## windgrass), none repeats the giver's fifty-fourth door,
## targets once. Every giver has long since visited every
## other door, so these are home-side revisits, neighbour to
## neighbour.
const FIFTY_FIFTH_QUESTS := {
	"poppy_supper_for_lookout_fifty_fifth": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_fifty_fourth",
		"name": "A Camp Supper for the Lookout, Once More",
		"ask": "Hollis keeps his slate through the supper hour again, and a Chorling hums over the lookout stair as if it knew the menu. Carry him a camp parcel, still warm, and tell him the fox camp counts a fed forecaster among the kindest roads we know.",
		"remind": "Hollis Vane tends the owl lookout. A warm camp supper parcel from my pot, whenever your road climbs to his slate and the lamp is lit.",
		"target_line": "Poppy sent supper up the lookout stair again? Then the slate rests and eating comes first. Tell her the lookout lamp burns thanks toward her camp fire tonight.",
		"done": "The parcel rests by the lookout in warm lamplight, eaten slow while the settled sky cooled pale and kind. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "stew", "count": 1, "coins": 631,
	},
	"hollis_weather_for_milestone_fifty_fifth": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_fifty_fourth",
		"name": "Fair Skies for the Milestone",
		"ask": "From the lookout the sky over Marlowe's milestone reads fair and settling fairer. Carry that word down to him, so he can chalk his kind miles in the open without watching the clouds between lines.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. Word from my slate: fair tonight, fair tomorrow, chalk out at leisure under a kind sky.",
		"target_line": "Hollis read fair skies for my milestone again? Good, then the chalk stays out. Tell him every kind mile answers his lookout light, reckoning for forecast.",
		"done": "Word delivered at the milestone, and the chalk lines rested under a fair sky in warm lamplight. Hollis trimmed the lookout lamp and left it burning for the road below.",
		"material": "wickthread", "count": 2, "coins": 632,
	},
	"marlowe_kind_miles_for_bridgehead_fifty_fifth": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_fifty_fourth",
		"name": "Kind Miles Chalked for the Bridgehead, Once More",
		"ask": "I have chalked Willa's bridgehead into the milestone reckoning once more, swept stones and all. Tell her the kind miles count every clear crossing her broom ever promised, chalked plain for all to read.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. The milestone reckons her clear crossings among the kind miles, whenever your road crosses her stones.",
		"target_line": "Marlowe chalked my bridgehead into the kind miles again? Then every crossing counts twice. Tell him the bridge lamps dip thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, bridgehead and road reckoned together. Marlowe left the milestone lamp lit warm for walkers alike.",
		"material": "feather", "count": 3, "coins": 633,
	},
	"willa_standard_for_camp_fifty_fifth": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_fifty_fourth",
		"name": "A Small Standard for the Fox Camp, Once More",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Poppy's fox camp where the supper stools gather. Carry it along and tell her the bridge sends its colours to keep her camp fire company.",
		"remind": "Poppy Ashkettle cooks at the fox camp. A small standard from my bridgehead cloth, to stand where the supper stools gather round the warm fire.",
		"target_line": "Willa's standard for my camp again? It will stand straight by the stools. Tell her every supper I serve now flies under both our colours, and the camp thanks her.",
		"done": "The standard stands by the fox camp in warm lamplight, colours quiet over the supper stools. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 634,
	},
	"otto_strap_for_note_board_fifty_fifth": {
		"giver": "windgrass-otto", "target": "windgrass-ivo",
		"after": "otto_strap_for_signal_tower_fifty_fourth",
		"name": "A Checked Strap for the Note Board",
		"ask": "Ivo's note board strap frays where the pinned cards worry it most, so I checked a sound one twice over for its frame. Carry it to the board and tell him the courier station trusts his warm welcome with its own.",
		"remind": "Ivo keeps the Eastern Waystation note board. A checked-twice strap for the board frame, whenever your road rests at the waystation gate.",
		"target_line": "Otto checked a strap for my board again? Then the notes hang level and proud. Tell him the board lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the note board frame in warm lamplight, pinned thanks stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 635,
	},
	"nessa_line_for_kettle_fifty_fifth": {
		"giver": "windgrass-nessa", "target": "windgrass-mabel",
		"after": "nessa_line_for_note_board_fifty_fourth",
		"name": "A Sound Tower Line for the Kettle Bench",
		"ask": "Mabel's kettle bench line sags a thumb's width where the hanging cups worry it. Take her a sound tower line to brace it, and tell her the signal tower reads her warm welcome kindly from above.",
		"remind": "Mabel tends the Eastern Waystation kettle. A sound line to brace the bench frame, whenever your road rests at the waystation kettle.",
		"target_line": "Nessa sent a brace line for my bench again? Then the cups hang level for every walker. Tell her the bench lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the kettle bench frame in warm lamplight, cups hanging level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 636,
	},
	"ivo_note_for_streamers_fifty_fifth": {
		"giver": "windgrass-ivo", "target": "windgrass-sorrel",
		"after": "ivo_note_for_kettle_fifty_fourth",
		"name": "A Pinned Note for the Streamer Poles",
		"ask": "A traveller pinned a thank-you note meant for Sorrel's streamer poles, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her horizon welcome where everyone can read it.",
		"remind": "Sorrel keeps the horizon streamer poles. A traveller's thank-you note from my board, owed to her ribbons, whenever your road follows the streamers home.",
		"target_line": "A note for my poles, carried the last stretch kindly again? Then the ribbons did their work. Tell Ivo the pole lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the streamer pole frame in warm lamplight, read twice while the ribbons hung level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 637,
	},
	"mabel_tea_for_courier_station_fifty_fifth": {
		"giver": "windgrass-mabel", "target": "windgrass-otto",
		"after": "mabel_tea_for_streamers_fifty_fourth",
		"name": "Warm Kettle Tea for the Courier Station",
		"ask": "Otto minds his checked straps until his fingers forget to be warm. Take him a flask of kettle tea out to the courier station, and tell him the bench misses his steady welcome when the riders come in cold.",
		"remind": "Otto saddles couriers at the courier station. A flask of kettle tea for strap-checking hands, whenever your road passes the station gate.",
		"target_line": "Mabel's tea at my station again? Then the straps can wait one warm minute. Tell her the station lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the courier station frame in warm lamplight, checked straps stirring over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 638,
	},
	"sorrel_ribbon_for_signal_tower_fifty_fifth": {
		"giver": "windgrass-sorrel", "target": "windgrass-nessa",
		"after": "sorrel_ribbon_for_courier_station_fifty_fourth",
		"name": "A Horizon Ribbon for the Signal Tower",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Nessa's signal tower frame. Carry it to the tower and tell her the poles deserve to see the kind wind before the ropes stir.",
		"remind": "Nessa keeps the signal tower ropes. A horizon ribbon for her tower frame, so the wind reads kindly before the ropes answer it.",
		"target_line": "Sorrel's ribbon on my frame again? Then the ropes hang knowing the wind's mood. Tell her the tower lantern glows thanks, and her colours fly over our welcome now.",
		"done": "The ribbon flies by the signal tower frame in warm lamplight, reading the evening wind for late travellers. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 639,
	},
}

## Fifty-sixth asks (wave 78): one more chain-gated errand
## per neighbour on ch5os_ask56_/ch5os_met56_/ch5os_done56_
## keys, home-side ring next offset (+2 plains / +3
## windgrass), none repeats the giver's fifty-fifth door,
## targets once. Every giver has long since visited every
## other door, so these are home-side revisits, neighbour to
## neighbour.
const FIFTY_SIXTH_QUESTS := {
	"poppy_supper_for_milestone_fifty_sixth": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_fifty_fifth",
		"name": "A Camp Supper for the Milestone, Once More",
		"ask": "Marlowe chalks his kind miles through the supper hour again, and a Chorling hums over the milestone stair as if it knew the menu. Carry him a camp parcel, still warm, and tell him the fox camp counts a fed reckoner among the kindest roads we know.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A warm camp supper parcel from my pot, whenever your road passes his chalk and the lamp is lit.",
		"target_line": "Poppy sent supper to the milestone again? Then the chalk rests and eating comes first. Tell her the milestone lamp burns thanks toward her camp fire tonight.",
		"done": "The parcel rests by the milestone in warm lamplight, eaten slow while the settled sky cooled pale and kind. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "stew", "count": 1, "coins": 640,
	},
	"hollis_weather_for_bridgehead_fifty_sixth": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_fifty_fifth",
		"name": "Fair Skies for the Bridgehead",
		"ask": "From the lookout the sky over Willa's bridgehead reads fair and settling fairer. Carry that word down to her, so she can sweep the stones in the open without watching the clouds between strokes.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. Word from my slate: fair tonight, fair tomorrow, broom out at leisure under a kind sky.",
		"target_line": "Hollis read fair skies for my bridgehead again? Good, then the sweeping stays easy. Tell him every clear crossing answers his lookout light, stone for forecast.",
		"done": "Word delivered at the bridgehead, and the swept stones rested under a fair sky in warm lamplight. Hollis trimmed the lookout lamp and left it burning for the road below.",
		"material": "wickthread", "count": 2, "coins": 641,
	},
	"marlowe_kind_miles_for_camp_fifty_sixth": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_fifty_fifth",
		"name": "Kind Miles Chalked for the Fox Camp, Once More",
		"ask": "I have chalked Poppy's fox camp into the milestone reckoning once more, supper stools and all. Tell her the kind miles count every warm bowl her fire ever promised, chalked plain for all to read.",
		"remind": "Poppy Ashkettle cooks at the fox camp. The milestone reckons her warm suppers among the kind miles, whenever your road crosses to her stools.",
		"target_line": "Marlowe chalked my camp into the kind miles again? Then every supper counts twice. Tell him the camp fire dips thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, camp and road reckoned together. Marlowe left the milestone lamp lit warm for walkers alike.",
		"material": "feather", "count": 3, "coins": 642,
	},
	"willa_standard_for_lookout_fifty_sixth": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_fifty_fifth",
		"name": "A Small Standard for the Lookout, Once More",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Hollis's lookout where the fair forecasts gather. Carry it along and tell him the bridge sends its colours to keep his slate company.",
		"remind": "Hollis Vane tends the owl lookout. A small standard from my bridgehead cloth, to stand where the forecasts gather round the warm lamp.",
		"target_line": "Willa's standard for my lookout again? It will stand straight by the slate. Tell her every forecast I read now flies under both our colours, and the lookout thanks her.",
		"done": "The standard stands by the lookout in warm lamplight, colours quiet over the slate. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 643,
	},
	"otto_strap_for_kettle_fifty_sixth": {
		"giver": "windgrass-otto", "target": "windgrass-mabel",
		"after": "otto_strap_for_note_board_fifty_fifth",
		"name": "A Checked Strap for the Kettle Bench",
		"ask": "Mabel's kettle bench strap frays where the hanging cups worry it most, so I checked a sound one twice over for its frame. Carry it to the bench and tell her the courier station trusts her warm welcome with its own.",
		"remind": "Mabel tends the Eastern Waystation kettle. A checked-twice strap for the bench frame, whenever your road rests at the waystation kettle.",
		"target_line": "Otto checked a strap for my bench again? Then the cups hang level and proud. Tell him the bench lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the kettle bench frame in warm lamplight, hanging cups stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 644,
	},
	"nessa_line_for_streamers_fifty_sixth": {
		"giver": "windgrass-nessa", "target": "windgrass-sorrel",
		"after": "nessa_line_for_kettle_fifty_fifth",
		"name": "A Sound Tower Line for the Streamer Poles",
		"ask": "Sorrel's streamer pole line sags a thumb's width where the ribbons worry it. Take her a sound tower line to brace it, and tell her the signal tower reads her horizon welcome kindly from above.",
		"remind": "Sorrel keeps the horizon streamer poles. A sound line to brace the pole frame, whenever your road follows the streamers home.",
		"target_line": "Nessa sent a brace line for my poles again? Then the ribbons hang level for every walker. Tell her the pole lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the streamer pole frame in warm lamplight, ribbons stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 645,
	},
	"ivo_note_for_courier_station_fifty_sixth": {
		"giver": "windgrass-ivo", "target": "windgrass-otto",
		"after": "ivo_note_for_streamers_fifty_fifth",
		"name": "A Pinned Note for the Courier Station",
		"ask": "A traveller pinned a thank-you note meant for Otto's courier station, then rode on before delivering it. Carry it the last stretch for them, and tell him the board keeps his steady welcome where everyone can read it.",
		"remind": "Otto saddles couriers at the courier station. A traveller's thank-you note from my board, owed to his station, whenever your road passes the gate.",
		"target_line": "A note for my station, carried the last stretch kindly again? Then the straps did their work. Tell Ivo the station lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the courier station frame in warm lamplight, read twice while the straps hung level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 646,
	},
	"mabel_tea_for_signal_tower_fifty_sixth": {
		"giver": "windgrass-mabel", "target": "windgrass-nessa",
		"after": "mabel_tea_for_courier_station_fifty_fifth",
		"name": "Warm Kettle Tea for the Signal Tower",
		"ask": "Nessa minds her tower ropes until her fingers forget to be warm. Take her a flask of kettle tea up to the signal tower, and tell her the bench misses her lantern welcome when the walkers come in cold, a Chorling humming by the tower stair.",
		"remind": "Nessa keeps the signal tower ropes. A flask of kettle tea for rope-minding hands, whenever your road climbs to the tower lantern.",
		"target_line": "Mabel's tea at my tower again? Then the ropes can wait one warm minute. Tell her the tower lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the signal tower frame in warm lamplight, ropes stirring over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 647,
	},
	"sorrel_ribbon_for_note_board_fifty_sixth": {
		"giver": "windgrass-sorrel", "target": "windgrass-ivo",
		"after": "sorrel_ribbon_for_signal_tower_fifty_fifth",
		"name": "A Horizon Ribbon for the Note Board",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Ivo's note board frame. Carry it to the board and tell him the poles deserve to see the kind wind before the pinned notes stir.",
		"remind": "Ivo keeps the Eastern Waystation note board. A horizon ribbon for his board frame, so the wind reads kindly before the notes answer it.",
		"target_line": "Sorrel's ribbon on my frame again? Then the notes hang knowing the wind's mood. Tell her the board lamp glows thanks, and her colours fly over our welcome now.",
		"done": "The ribbon flies by the note board frame in warm lamplight, reading the evening wind for late travellers. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 648,
	},
}

## Fifty-seventh asks (wave 79): one more chain-gated errand
## per neighbour on ch5os_ask57_/ch5os_met57_/ch5os_done57_
## keys, home-side ring next offset (+3 plains / +4
## windgrass), none repeats the giver's fifty-sixth door,
## targets once. Every giver has long since visited every
## other door, so these are home-side revisits, neighbour to
## neighbour.
const FIFTY_SEVENTH_QUESTS := {
	"poppy_supper_for_bridgehead_fifty_seventh": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_fifty_sixth",
		"name": "A Camp Supper for the Bridgehead",
		"ask": "Willa sweeps her bridgehead through the supper hour again, banner pole in one hand and broom in the other. Carry her a camp parcel, still warm, and tell her the fox camp counts a fed bridgekeeper among the kindest crossings we know, a Chorling humming by the stones.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. A warm camp supper parcel from my pot, whenever your road crosses her swept stones and the lamp is lit.",
		"target_line": "Poppy sent supper to the bridgehead again? Then the broom rests and eating comes first. Tell her the bridgehead lamp burns thanks toward her camp fire tonight.",
		"done": "The parcel rests by the bridgehead in warm lamplight, eaten slow while the settled sky cooled pale and kind. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "stew", "count": 1, "coins": 649,
	},
	"hollis_weather_for_camp_fifty_seventh": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_fifty_sixth",
		"name": "Fair Skies for the Fox Camp",
		"ask": "From the lookout the sky over Poppy's fox camp reads fair and settling fairer. Carry that word down to her, so she can bank the supper fire in the open without watching the clouds between ladlefuls.",
		"remind": "Poppy Ashkettle cooks at the fox camp. Word from my slate: fair tonight, fair tomorrow, supper stools out at leisure under a kind sky.",
		"target_line": "Hollis read fair skies for my camp again? Good, then the suppers stay easy. Tell him every warm bowl answers his lookout light, ladleful for forecast.",
		"done": "Word delivered at the fox camp, and the supper stools rested under a fair sky in warm lamplight. Hollis trimmed the lookout lamp and left it burning for the road below.",
		"material": "wickthread", "count": 2, "coins": 650,
	},
	"marlowe_kind_miles_for_lookout_fifty_seventh": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_fifty_sixth",
		"name": "Kind Miles Chalked for the Lookout, Once More",
		"ask": "I have chalked Hollis's owl lookout into the milestone reckoning once more, weather slate and all. Tell him the kind miles count every fair forecast his lamp ever promised, chalked plain for all to read.",
		"remind": "Hollis Vane tends the owl lookout. The milestone reckons his fair forecasts among the kind miles, whenever your road climbs to his slate.",
		"target_line": "Marlowe chalked my lookout into the kind miles again? Then every forecast counts twice. Tell him the lookout lamp dips thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, lookout and road reckoned together. Marlowe left the milestone lamp lit warm for walkers alike.",
		"material": "feather", "count": 3, "coins": 651,
	},
	"willa_standard_for_milestone_fifty_seventh": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_fifty_sixth",
		"name": "A Small Standard for the Milestone, Once More",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Marlowe's milestone where the kind miles gather. Carry it along and tell him the bridge sends its colours to keep his chalk company.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A small standard from my bridgehead cloth, to stand where the kind miles gather round the warm lamp.",
		"target_line": "Willa's standard for my milestone again? It will stand straight by the chalk. Tell her every kind mile I reckon now flies under both our colours, and the milestone thanks her.",
		"done": "The standard stands by the milestone in warm lamplight, colours quiet over the chalk. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 652,
	},
	"otto_strap_for_streamers_fifty_seventh": {
		"giver": "windgrass-otto", "target": "windgrass-sorrel",
		"after": "otto_strap_for_kettle_fifty_sixth",
		"name": "A Checked Strap for the Streamer Poles",
		"ask": "Sorrel's streamer pole strap frays where the ribbons worry it most, so I checked a sound one twice over for its frame. Carry it to the poles and tell her the courier station trusts her horizon welcome with its own.",
		"remind": "Sorrel keeps the horizon streamer poles. A checked-twice strap for the pole frame, whenever your road follows the streamers home.",
		"target_line": "Otto checked a strap for my poles again? Then the ribbons hang level and proud. Tell him the pole lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the streamer pole frame in warm lamplight, ribbons stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 653,
	},
	"nessa_line_for_courier_station_fifty_seventh": {
		"giver": "windgrass-nessa", "target": "windgrass-otto",
		"after": "nessa_line_for_streamers_fifty_sixth",
		"name": "A Sound Tower Line for the Courier Station",
		"ask": "Otto's courier station line sags a thumb's width where the hanging straps worry it. Take him a sound tower line to brace it, and tell him the signal tower reads his steady welcome kindly from above.",
		"remind": "Otto saddles couriers at the courier station. A sound line to brace the station frame, whenever your road passes the gate and the lamp.",
		"target_line": "Nessa sent a brace line for my station again? Then the straps hang level for every rider. Tell her the station lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the courier station frame in warm lamplight, straps stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 654,
	},
	"ivo_note_for_signal_tower_fifty_seventh": {
		"giver": "windgrass-ivo", "target": "windgrass-nessa",
		"after": "ivo_note_for_courier_station_fifty_sixth",
		"name": "A Pinned Note for the Signal Tower",
		"ask": "A traveller pinned a thank-you note meant for Nessa's signal tower, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her lantern welcome where everyone can read it, a Chorling humming by the tower stair.",
		"remind": "Nessa keeps the signal tower ropes. A traveller's thank-you note from my board, owed to her tower, whenever your road climbs to the lantern.",
		"target_line": "A note for my tower, carried the last stretch kindly again? Then the ropes did their work. Tell Ivo the tower lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the signal tower frame in warm lamplight, read twice while the ropes hung level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 655,
	},
	"mabel_tea_for_note_board_fifty_seventh": {
		"giver": "windgrass-mabel", "target": "windgrass-ivo",
		"after": "mabel_tea_for_signal_tower_fifty_sixth",
		"name": "Warm Kettle Tea for the Note Board",
		"ask": "Ivo minds his note board until his fingers forget to be warm. Take him a flask of kettle tea to the board, and tell him the bench misses his pinned welcome when the walkers come in cold.",
		"remind": "Ivo keeps the Eastern Waystation note board. A flask of kettle tea for note-pinning hands, whenever your road rests at the board lamp.",
		"target_line": "Mabel's tea at my board again? Then the notes can wait one warm minute. Tell her the board lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the note board frame in warm lamplight, pinned notes stirring over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 656,
	},
	"sorrel_ribbon_for_kettle_fifty_seventh": {
		"giver": "windgrass-sorrel", "target": "windgrass-mabel",
		"after": "sorrel_ribbon_for_note_board_fifty_sixth",
		"name": "A Horizon Ribbon for the Kettle Bench",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Mabel's kettle bench frame. Carry it to the bench and tell her the poles deserve to see the kind wind before the hanging cups stir.",
		"remind": "Mabel tends the Eastern Waystation kettle. A horizon ribbon for her bench frame, so the wind reads kindly before the cups answer it.",
		"target_line": "Sorrel's ribbon on my frame again? Then the cups hang knowing the wind's mood. Tell her the bench lamp glows thanks, and her colours fly over our welcome now.",
		"done": "The ribbon flies by the kettle bench frame in warm lamplight, reading the evening wind for late travellers. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 657,
	},
}

## Fifty-eighth asks (wave 80): one more chain-gated errand
## per neighbour on ch5os_ask58_/ch5os_met58_/ch5os_done58_
## keys, home-side ring offsets wrap (+1 plains / +1
## windgrass), none repeats the giver's fifty-seventh door,
## targets once. Every giver has long since visited every
## other door, so these are home-side revisits, neighbour to
## neighbour.
const FIFTY_EIGHTH_QUESTS := {
	"poppy_supper_for_lookout_fifty_eighth": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_fifty_seventh",
		"name": "A Camp Supper for the Lookout, Once More",
		"ask": "Hollis keeps his owl lookout through the supper hour again, weather slate in one hand and lamp trimmer in the other. Carry him a camp parcel, still warm, and tell him the fox camp counts a fed lookout keeper among the kindest skies we know, a Chorling humming by the ladder foot.",
		"remind": "Hollis Vane tends the owl lookout. A warm camp supper parcel from my pot, whenever your road climbs to his slate and the lamp is lit.",
		"target_line": "Poppy sent supper up to the lookout again? Then the slate rests and eating comes first. Tell her the lookout lamp burns thanks toward her camp fire tonight.",
		"done": "The parcel rests by the lookout in warm lamplight, eaten slow while the settled sky cooled pale and kind. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "stew", "count": 1, "coins": 658,
	},
	"hollis_weather_for_milestone_fifty_eighth": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_fifty_seventh",
		"name": "Fair Skies for the Milestone",
		"ask": "From the lookout the sky over Marlowe's milestone reads fair and settling fairer. Carry that word down to him, so he can chalk the kind miles in the open without watching the clouds between strokes of the chalk.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. Word from my slate: fair tonight, fair tomorrow, chalking at leisure under a kind sky.",
		"target_line": "Hollis read fair skies for my milestone again? Good, then the chalk stays easy. Tell him every kind mile answers his lookout light, stroke for forecast.",
		"done": "Word delivered at the milestone, and the chalk line rested under a fair sky in warm lamplight. Hollis trimmed the lookout lamp and left it burning for the road below.",
		"material": "wickthread", "count": 2, "coins": 659,
	},
	"marlowe_kind_miles_for_bridgehead_fifty_eighth": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_fifty_seventh",
		"name": "Kind Miles Chalked for the Bridgehead, Once More",
		"ask": "I have chalked Willa's bridgehead into the milestone reckoning once more, swept stones and all. Tell her the kind miles count every crossing her lamp ever promised, chalked plain for all to read.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. The milestone reckons her swept crossings among the kind miles, whenever your road crosses her stones.",
		"target_line": "Marlowe chalked my bridgehead into the kind miles again? Then every crossing counts twice. Tell him the bridgehead lamp dips thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, bridgehead and road reckoned together. Marlowe left the milestone lamp lit warm for walkers alike.",
		"material": "feather", "count": 3, "coins": 660,
	},
	"willa_standard_for_camp_fifty_eighth": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_fifty_seventh",
		"name": "A Small Standard for the Fox Camp, Once More",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Poppy's fox camp where the supper stools gather. Carry it along and tell her the bridge sends its colours to keep her camp fire company.",
		"remind": "Poppy Ashkettle cooks at the fox camp. A small standard from my bridgehead cloth, to stand where the supper stools gather round the warm fire.",
		"target_line": "Willa's standard for my camp again? It will stand straight by the stools. Tell her every supper I serve now flies under both our colours, and the camp thanks her.",
		"done": "The standard stands by the fox camp in warm lamplight, colours quiet over the supper stools. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 661,
	},
	"otto_strap_for_signal_tower_fifty_eighth": {
		"giver": "windgrass-otto", "target": "windgrass-nessa",
		"after": "otto_strap_for_streamers_fifty_seventh",
		"name": "A Checked Strap for the Signal Tower",
		"ask": "Nessa's signal tower strap frays where the ropes worry it most, so I checked a sound one twice over for its frame. Carry it to the tower and tell her the courier station trusts her lantern welcome with its own.",
		"remind": "Nessa keeps the signal tower ropes. A checked-twice strap for the tower frame, whenever your road climbs to the lantern.",
		"target_line": "Otto checked a strap for my tower again? Then the ropes hang level and proud. Tell him the tower lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the signal tower frame in warm lamplight, ropes stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 662,
	},
	"nessa_line_for_note_board_fifty_eighth": {
		"giver": "windgrass-nessa", "target": "windgrass-ivo",
		"after": "nessa_line_for_courier_station_fifty_seventh",
		"name": "A Sound Tower Line for the Note Board",
		"ask": "Ivo's note board line sags a thumb's width where the pinned cards worry it. Take him a sound tower line to brace it, and tell him the signal tower reads his steady welcome kindly from above.",
		"remind": "Ivo keeps the Eastern Waystation note board. A sound line to brace the board frame, whenever your road rests at the board lamp.",
		"target_line": "Nessa sent a brace line for my board again? Then the notes hang level for every reader. Tell her the board lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the note board frame in warm lamplight, pinned notes stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 663,
	},
	"ivo_note_for_kettle_fifty_eighth": {
		"giver": "windgrass-ivo", "target": "windgrass-mabel",
		"after": "ivo_note_for_signal_tower_fifty_seventh",
		"name": "A Pinned Note for the Kettle Bench",
		"ask": "A traveller pinned a thank-you note meant for Mabel's kettle bench, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her warm welcome where everyone can read it, a Chorling humming by the bench.",
		"remind": "Mabel tends the Eastern Waystation kettle. A traveller's thank-you note from my board, owed to her bench, whenever your road rests at the kettle lamp.",
		"target_line": "A note for my bench, carried the last stretch kindly again? Then the kettle did its work. Tell Ivo the bench lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the kettle bench frame in warm lamplight, read twice while the cups hung level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 664,
	},
	"mabel_tea_for_streamers_fifty_eighth": {
		"giver": "windgrass-mabel", "target": "windgrass-sorrel",
		"after": "mabel_tea_for_note_board_fifty_seventh",
		"name": "Warm Kettle Tea for the Streamer Poles",
		"ask": "Sorrel minds her streamer poles until her fingers forget to be warm. Take her a flask of kettle tea to the poles, and tell her the bench misses her horizon welcome when the walkers come in cold.",
		"remind": "Sorrel keeps the horizon streamer poles. A flask of kettle tea for ribbon-tying hands, whenever your road follows the streamers home.",
		"target_line": "Mabel's tea at my poles again? Then the ribbons can wait one warm minute. Tell her the pole lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the streamer pole frame in warm lamplight, ribbons stirring over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 665,
	},
	"sorrel_ribbon_for_courier_station_fifty_eighth": {
		"giver": "windgrass-sorrel", "target": "windgrass-otto",
		"after": "sorrel_ribbon_for_kettle_fifty_seventh",
		"name": "A Horizon Ribbon for the Courier Station",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Otto's courier station frame. Carry it to the station and tell him the poles deserve to see the kind wind before the hanging straps stir.",
		"remind": "Otto saddles couriers at the courier station. A horizon ribbon for his station frame, so the wind reads kindly before the straps answer it.",
		"target_line": "Sorrel's ribbon on my frame again? Then the straps hang knowing the wind's mood. Tell her the station lamp glows thanks, and her colours fly over our welcome now.",
		"done": "The ribbon flies by the courier station frame in warm lamplight, reading the evening wind for late travellers. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 666,
	},
}

## Fifty-ninth asks (wave 81): one more chain-gated errand
## per neighbour on ch5os_ask59_/ch5os_met59_/ch5os_done59_
## keys, home-side ring offsets +2 plains / +2 windgrass,
## none repeats the giver's fifty-eighth door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const FIFTY_NINTH_QUESTS := {
	"poppy_supper_for_milestone_fifty_ninth": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_fifty_eighth",
		"name": "A Camp Supper for the Milestone, Once More",
		"ask": "Marlowe chalks his kind miles past the supper hour again, slate in one hand and lamp trimmer in the other. Carry him a camp parcel, still warm, and tell him the fox camp counts a fed milestone keeper among the kindest skies we know, a Chorling humming by the stone foot.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A warm camp supper parcel from my pot, whenever your road passes his chalk and the lamp is lit.",
		"target_line": "Poppy sent supper down to the milestone again? Then the chalk rests and eating comes first. Tell her the milestone lamp burns thanks toward her camp fire tonight.",
		"done": "The parcel rests by the milestone in warm lamplight, eaten slow while the settled sky cooled pale and kind. Poppy banked the camp fire low for the next hungry traveller.",
		"material": "stew", "count": 1, "coins": 667,
	},
	"hollis_weather_for_bridgehead_fifty_ninth": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_fifty_eighth",
		"name": "Fair Skies for the Bridgehead",
		"ask": "From the lookout the sky over Willa's bridgehead reads fair and settling fairer. Carry that word down to her, so she can sweep the crossing stones in the open without watching the clouds between strokes of the broom.",
		"remind": "Willa Bannerkeep keeps the Open Sky bridgehead. Word from my slate: fair tonight, fair tomorrow, sweeping at leisure under a kind sky.",
		"target_line": "Hollis read fair skies for my bridgehead again? Good, then the broom stays easy. Tell him every crossing answers his lookout light, stroke for forecast.",
		"done": "Word delivered at the bridgehead, and the swept stones rested under a fair sky in warm lamplight. Hollis trimmed the lookout lamp and left it burning for the road below.",
		"material": "wickthread", "count": 2, "coins": 668,
	},
	"marlowe_kind_miles_for_camp_fifty_ninth": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_fifty_eighth",
		"name": "Kind Miles Chalked for the Fox Camp, Once More",
		"ask": "I have chalked Poppy's fox camp into the milestone reckoning once more, supper stools and all. Tell her the kind miles count every traveller her fire ever fed, chalked plain for all to read.",
		"remind": "Poppy Ashkettle cooks at the fox camp. The milestone reckons her fed travellers among the kind miles, whenever your road passes her fire.",
		"target_line": "Marlowe chalked my camp into the kind miles again? Then every supper counts twice. Tell him the camp lantern dips thanks toward his milestone tonight.",
		"done": "The chalk line rests on the milestone in evening lamplight, camp and road reckoned together. Marlowe left the milestone lamp lit warm for walkers alike.",
		"material": "feather", "count": 3, "coins": 669,
	},
	"willa_standard_for_lookout_fifty_ninth": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_fifty_eighth",
		"name": "A Small Standard for the Lookout, Once More",
		"ask": "I mended another small ally standard from the bridgehead offcuts, and it belongs by Hollis's owl lookout where the forecasts gather. Carry it up and tell him the bridge sends its colours to keep his slate company.",
		"remind": "Hollis Vane tends the owl lookout. A small standard from my bridgehead cloth, to stand where the forecasts gather round the warm lamp.",
		"target_line": "Willa's standard for my lookout again? It will stand straight by the slate. Tell her every forecast I chalk now flies under both our colours, and the lookout thanks her.",
		"done": "The standard stands by the owl lookout in warm lamplight, colours quiet over the weather slate. Willa swept the bridgehead once more before dusk, satisfied.",
		"material": "mist", "count": 2, "coins": 670,
	},
	"otto_strap_for_note_board_fifty_ninth": {
		"giver": "windgrass-otto", "target": "windgrass-ivo",
		"after": "otto_strap_for_signal_tower_fifty_eighth",
		"name": "A Checked Strap for the Note Board",
		"ask": "Ivo's note board strap frays where the pinned cards worry it most, so I checked a sound one twice over for its frame. Carry it to the board and tell him the courier station trusts his steady welcome with its own.",
		"remind": "Ivo keeps the Eastern Waystation note board. A checked-twice strap for the board frame, whenever your road rests at the board lamp.",
		"target_line": "Otto checked a strap for my board again? Then the notes hang level and proud. Tell him the board lamp glows thanks toward the courier station tonight.",
		"done": "The strap rests on the note board frame in warm lamplight, pinned notes stirring level into the evening. Otto hung the courier station lamp where late riders can see it.",
		"material": "lantern_amber", "count": 3, "coins": 671,
	},
	"nessa_line_for_kettle_fifty_ninth": {
		"giver": "windgrass-nessa", "target": "windgrass-mabel",
		"after": "nessa_line_for_note_board_fifty_eighth",
		"name": "A Sound Tower Line for the Kettle Bench",
		"ask": "Mabel's kettle bench line sags a thumb's width where the hanging cups worry it. Take her a sound tower line to brace it, and tell her the signal tower reads her warm welcome kindly from above.",
		"remind": "Mabel tends the Eastern Waystation kettle. A sound line to brace the bench frame, whenever your road rests at the kettle lamp.",
		"target_line": "Nessa sent a brace line for my bench again? Then the cups hang level for every traveller. Tell her the bench lamp glows thanks, and the tower lantern is welcome here.",
		"done": "The line braces the kettle bench frame in warm lamplight, hanging cups stirring level into the evening. Nessa coiled her spare rope and left the tower lantern trimmed.",
		"material": "bark", "count": 2, "coins": 672,
	},
	"ivo_note_for_streamers_fifty_ninth": {
		"giver": "windgrass-ivo", "target": "windgrass-sorrel",
		"after": "ivo_note_for_kettle_fifty_eighth",
		"name": "A Pinned Note for the Streamer Poles",
		"ask": "A traveller pinned a thank-you note meant for Sorrel's streamer poles, then rode on before delivering it. Carry it the last stretch for them, and tell her the board keeps her horizon welcome where everyone can read it, a Chorling humming by the poles.",
		"remind": "Sorrel keeps the horizon streamer poles. A traveller's thank-you note from my board, owed to her poles, whenever your road follows the streamers home.",
		"target_line": "A note for my poles, carried the last stretch kindly again? Then the ribbons did their work. Tell Ivo the pole lamp glows thanks, and his board keeps the warmest reading in the Reach.",
		"done": "The note rests by the streamer pole frame in warm lamplight, read twice while the ribbons hung level. Ivo pinned a fresh blank card where the delivered one had hung.",
		"material": "stew", "count": 1, "coins": 673,
	},
	"mabel_tea_for_courier_station_fifty_ninth": {
		"giver": "windgrass-mabel", "target": "windgrass-otto",
		"after": "mabel_tea_for_streamers_fifty_eighth",
		"name": "Warm Kettle Tea for the Courier Station",
		"ask": "Otto saddles couriers until his fingers forget to be warm. Take him a flask of kettle tea to the station, and tell him the bench misses his strap-checked welcome when the riders come in cold.",
		"remind": "Otto saddles couriers at the courier station. A flask of kettle tea for strap-checking hands, whenever your road rests at the station lamp.",
		"target_line": "Mabel's tea at my station again? Then the straps can wait one warm minute. Tell her the station lamp glows thanks toward the bench, every evening of it.",
		"done": "The flask rests by the courier station frame in warm lamplight, straps stirring over an empty cup. Mabel set a second cup out on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 674,
	},
	"sorrel_ribbon_for_signal_tower_fifty_ninth": {
		"giver": "windgrass-sorrel", "target": "windgrass-nessa",
		"after": "sorrel_ribbon_for_courier_station_fifty_eighth",
		"name": "A Horizon Ribbon for the Signal Tower",
		"ask": "I tied a horizon ribbon in the waystation colours, long enough to read the wind from Nessa's signal tower frame. Carry it to the tower and tell her the poles deserve to see the kind wind before the tower ropes stir.",
		"remind": "Nessa keeps the signal tower ropes. A horizon ribbon for her tower frame, so the wind reads kindly before the ropes answer it.",
		"target_line": "Sorrel's ribbon on my frame again? Then the ropes hang knowing the wind's mood. Tell her the tower lamp glows thanks, and her colours fly over our welcome now.",
		"done": "The ribbon flies by the signal tower frame in warm lamplight, reading the evening wind for late travellers. Sorrel tied one more knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 675,
	},
}

## Sixtieth asks (wave 82): one more chain-gated errand
## per neighbour on ch5os_ask60_/ch5os_met60_/ch5os_done60_
## keys, home-side ring offsets +3 plains / +3 windgrass,
## none repeats the giver's fifty-ninth door, targets once.
## Every giver has long since visited every other door, so
## these are home-side revisits, neighbour to neighbour.
const SIXTIETH_QUESTS := {
	"poppy_supper_for_bridgehead_sixtieth": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_fifty_ninth",
		"name": "Bridgehead Supper from the Fox Camp",
		"ask": "Willa sweeps her crossing stones long after the standards have gone quiet for the night. Take her a covered supper bowl from my fire, and say the fox camp thinks a bridge kept kindly deserves a keeper fed just as kindly.",
		"remind": "Willa Bannerkeep minds the Open Sky bridgehead. A covered supper bowl from the camp pot, whenever your road crosses her swept stones.",
		"target_line": "Poppy sent supper to the bridgehead? Then the broom leans easy and the standards can watch without me a minute. Tell her the bridge lamp will answer her camp fire.",
		"done": "The bowl emptied slowly beside the standards while the crossing rested in amber lamplight. Poppy set the camp kettle singing for whoever came next.",
		"material": "stew", "count": 1, "coins": 676,
	},
	"hollis_weather_for_camp_sixtieth": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_fifty_ninth",
		"name": "A Clear Night for the Camp Fire",
		"ask": "The slate reads clear over Poppy's camp from dusk until the small hours, with barely a breath to worry the soup steam. Carry her that word so the stools can stay out under the stars a while longer.",
		"remind": "Poppy Ashkettle cooks at the fox camp. Word from the lookout: a clear, still night, fine for stools out under the stars.",
		"target_line": "Hollis promises us a clear night? Then supper moves outside and nobody hurries a spoon. Tell him a bowl will be waiting under the lookout lamp's side of the sky.",
		"done": "Word reached the camp before dusk, and the stools ringed the fire under a wide, clear dark. Hollis trimmed the lookout lantern and watched the sparks rise straight.",
		"material": "wickthread", "count": 2, "coins": 677,
	},
	"marlowe_kind_miles_for_lookout_sixtieth": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_fifty_ninth",
		"name": "Kind Miles Chalked for the Lookout",
		"ask": "I have chalked the lookout climb into the milestone reckoning, ladder rungs and weather slate alike. Tell Hollis the road counts every fair warning he ever sent down as miles already travelled kindly.",
		"remind": "Hollis Vane tends the owl lookout. The milestone now reckons his fair warnings among the kind miles, whenever your road climbs his way.",
		"target_line": "Marlowe chalked my climb into the kind miles? Then the slate feels lighter already. Tell him the lookout light burns a thanks down toward his stone tonight.",
		"done": "The chalk line dried on the milestone in the last of the light, climb and road counted together. Marlowe left the stone's lantern warm for late walkers.",
		"material": "feather", "count": 3, "coins": 678,
	},
	"willa_standard_for_milestone_sixtieth": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_fifty_ninth",
		"name": "A Bridge Standard for the Milestone",
		"ask": "The bridgehead cloth left one more small standard than the standards row needs, and Marlowe's milestone has bare ground beside it. Carry it over and say the bridge sends its colours to stand with the kind miles.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A small bridgehead standard for the bare ground by his stone, whenever you pass.",
		"target_line": "Willa's colours for my milestone? It will stand straight where the chalk can see it. Tell her every kind mile I chalk now flies under the bridge's welcome too.",
		"done": "The standard took root beside the milestone, colours quiet in the lantern glow over the chalk. Willa swept the bridgehead stones once more, content.",
		"material": "mist", "count": 2, "coins": 679,
	},
	"otto_strap_for_kettle_sixtieth": {
		"giver": "windgrass-otto", "target": "windgrass-mabel",
		"after": "otto_strap_for_note_board_fifty_ninth",
		"name": "A Sound Strap for the Kettle Bench",
		"ask": "Mabel's bench strap has stretched where travellers lean their packs against it all day. I checked a sound replacement twice, buckle and stitching both. Carry it to the kettle and say the courier station trusts her welcome with its best leather.",
		"remind": "Mabel tends the Eastern Waystation kettle. A checked-twice strap for the bench where the packs lean, whenever your road rests there.",
		"target_line": "Otto sent bench leather again? Then the packs can lean and the tea stays level. Tell him the kettle lamp glows toward the courier station every evening.",
		"done": "The new strap held the bench frame true in warm lamplight, packs leaning easy beside the kettle. Otto hung the station lantern where late riders look first.",
		"material": "lantern_amber", "count": 3, "coins": 680,
	},
	"nessa_line_for_streamers_sixtieth": {
		"giver": "windgrass-nessa", "target": "windgrass-sorrel",
		"after": "nessa_line_for_kettle_fifty_ninth",
		"name": "A Tower Line for the Streamer Poles",
		"ask": "Sorrel's tallest pole leans a thumb's width when the Reach wind leans with it. Take her a sound tower line to guy it true, and say the signal tower reads her ribbons before it trusts its own ropes.",
		"remind": "Sorrel keeps the horizon streamer poles. A sound guy line for the tallest pole, whenever your road follows the ribbons home.",
		"target_line": "Nessa sent tower line for my poles? Then the tall one stands true and the ribbons tell the wind honestly. Tell her the pole lamp thanks the tower.",
		"done": "The line drew the tall pole true against the evening sky, ribbons stirring level in the lamplight. Nessa coiled her spare rope under the trimmed tower lantern.",
		"material": "bark", "count": 2, "coins": 681,
	},
	"ivo_note_for_courier_station_sixtieth": {
		"giver": "windgrass-ivo", "target": "windgrass-otto",
		"after": "ivo_note_for_streamers_fifty_ninth",
		"name": "A Traveller's Note for the Courier Station",
		"ask": "A courier pinned a thank-you for Otto on my board and rode out before the ink dried. Carry it the last stretch to the station, and say the board keeps his strap-checked welcome where everyone can read it.",
		"remind": "Otto saddles couriers at the courier station. A traveller's thank-you note from the board, owed to his station, whenever you pass.",
		"target_line": "A note for the station, carried kindly? Then the straps wait while I read it twice. Tell Ivo the station lamp thanks his board, and the welcome stands.",
		"done": "The note rests by the station frame in warm lamplight, read once more after the last saddle was checked. Ivo pinned a fresh card in its place on the board.",
		"material": "stew", "count": 1, "coins": 682,
	},
	"mabel_tea_for_signal_tower_sixtieth": {
		"giver": "windgrass-mabel", "target": "windgrass-nessa",
		"after": "mabel_tea_for_courier_station_fifty_ninth",
		"name": "Kettle Tea for the Signal Tower",
		"ask": "Nessa minds her ropes through the coldest part of the evening watch. Take her a flask of kettle tea up to the tower foot, and say the bench thinks of the hands that keep the light climbing steady.",
		"remind": "Nessa keeps the signal tower ropes. A flask of kettle tea for the evening watch, whenever your road passes the tower foot.",
		"target_line": "Mabel's tea at the tower foot? Then the ropes can rest one warm minute. Tell her the tower lantern answers her kettle lamp, evening for evening.",
		"done": "The flask emptied slowly under the tower frame while the light climbed steady into the dusk. Mabel set a second cup on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 683,
	},
	"sorrel_ribbon_for_note_board_sixtieth": {
		"giver": "windgrass-sorrel", "target": "windgrass-ivo",
		"after": "sorrel_ribbon_for_signal_tower_fifty_ninth",
		"name": "A Horizon Ribbon for the Note Board",
		"ask": "I tied a short horizon ribbon for Ivo's board frame, colours bright enough to find in lamplight. Carry it over and say the poles send a little of the Reach wind to stir above his pinned words.",
		"remind": "Ivo keeps the Eastern Waystation note board. A short horizon ribbon for the board frame, so the wind stirs above the notes.",
		"target_line": "Sorrel's ribbon for my frame? Then the board reads the wind before the words. Tell her the board lamp glows thanks toward her poles tonight.",
		"done": "The ribbon stirs above the pinned notes in warm lamplight, bright against the board's weathered frame. Sorrel tied one last knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 684,
	},
}

## Sixty-first asks (wave 83): one more chain-gated errand
## per neighbour on ch5os_ask61_/ch5os_met61_/ch5os_done61_
## keys, home-side ring offsets wrap (+1 plains / +4
## windgrass), none repeats the giver's sixtieth door,
## targets once. Every giver has long since visited every
## other door, so these are home-side revisits, neighbour to
## neighbour.
const SIXTY_FIRST_QUESTS := {
	"poppy_supper_for_lookout_sixty_first": {
		"giver": "plains-poppy", "target": "plains-hollis",
		"after": "poppy_supper_for_bridgehead_sixtieth",
		"name": "A Camp Supper for the Lookout, Once More",
		"ask": "Hollis reads the sky until the slate goes dim, and supper slips his mind whenever the clouds behave. Carry him a covered bowl from my fire, a Chorling humming by the ladder foot, and say the fox camp feeds its sky-watchers before the stars ask twice.",
		"remind": "Hollis Vane tends the owl lookout. A covered supper bowl from the camp pot, whenever your road climbs toward his lantern.",
		"target_line": "Poppy sent supper up the lookout again? Then the slate can rest and the sky can keep its own counsel a minute. Tell her the lookout lamp answers her camp fire, bowl for bowl.",
		"done": "The bowl emptied slowly under the lookout lantern while the first stars settled over the plains. Poppy set the camp kettle singing for whoever came next.",
		"material": "stew", "count": 1, "coins": 685,
	},
	"hollis_weather_for_milestone_sixty_first": {
		"giver": "plains-hollis", "target": "plains-marlowe",
		"after": "hollis_weather_for_camp_sixtieth",
		"name": "A Clear Night for the Milestone",
		"ask": "The slate reads clear over Marlowe's milestone from dusk until the small hours, with barely a breath to worry his chalk. Carry him that word so the kind miles can dry under an honest sky.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. Word from the lookout: a clear, still night, fine for chalk and kind miles.",
		"target_line": "Hollis promises the stone a clear night? Then I chalk the last miles slow and enjoy them. Tell him the milestone lantern thanks the lookout for every fair warning.",
		"done": "Word reached the milestone before dusk, and the chalk dried crisp in the lantern glow. Hollis trimmed the lookout light and watched the road shine faintly home.",
		"material": "wickthread", "count": 2, "coins": 686,
	},
	"marlowe_kind_miles_for_bridgehead_sixty_first": {
		"giver": "plains-marlowe", "target": "plains-willa",
		"after": "marlowe_kind_miles_for_lookout_sixtieth",
		"name": "Kind Miles Chalked for the Bridgehead",
		"ask": "I have chalked the bridgehead crossing into the milestone reckoning, swept stones and standards alike. Tell Willa the road counts every kindly kept crossing as miles already travelled well.",
		"remind": "Willa Bannerkeep minds the Open Sky bridgehead. The milestone now reckons her kept crossing among the kind miles, whenever your road crosses her stones.",
		"target_line": "Marlowe chalked my crossing into the kind miles? Then the broom rests easier tonight. Tell him the bridge lamp will answer his stone, crossing for crossing.",
		"done": "The chalk line dried on the milestone in the last of the light, bridge and road counted together. Marlowe left the stone's lantern warm for late walkers.",
		"material": "feather", "count": 3, "coins": 687,
	},
	"willa_standard_for_camp_sixty_first": {
		"giver": "plains-willa", "target": "plains-poppy",
		"after": "willa_standard_for_milestone_sixtieth",
		"name": "A Bridge Standard for the Fox Camp",
		"ask": "The bridgehead cloth left one more small standard than the standards row needs, and Poppy's camp has bare ground beside the kettle. Carry it over and say the bridge sends its colours to stand with the camp fire.",
		"remind": "Poppy Ashkettle cooks at the fox camp. A small bridgehead standard for the bare ground by her kettle, whenever your road rests there.",
		"target_line": "Willa's colours for my camp? It will stand straight where the kettle steam can see it. Tell her every supper I serve now flies under the bridge's welcome too.",
		"done": "The standard took root beside the camp fire, colours quiet in the warm lamplight over the stools. Willa swept the bridgehead stones once more, content.",
		"material": "mist", "count": 2, "coins": 688,
	},
	"otto_strap_for_streamers_sixty_first": {
		"giver": "windgrass-otto", "target": "windgrass-sorrel",
		"after": "otto_strap_for_kettle_sixtieth",
		"name": "A Sound Strap for the Streamer Poles",
		"ask": "Sorrel's pole bundle strap has stretched where the ribbons pull against it all day. I checked a sound replacement twice, buckle and stitching both. Carry it to the poles and say the courier station trusts her horizon with its best leather.",
		"remind": "Sorrel keeps the horizon streamer poles. A checked-twice strap for the pole bundle, whenever your road follows the ribbons home.",
		"target_line": "Otto sent pole leather again? Then the bundle holds and the ribbons fly level. Tell him the pole lamp glows toward the courier station every evening.",
		"done": "The new strap held the pole bundle true in warm lamplight, ribbons stirring easy overhead. Otto hung the station lantern where late riders look first.",
		"material": "lantern_amber", "count": 3, "coins": 689,
	},
	"nessa_line_for_courier_station_sixty_first": {
		"giver": "windgrass-nessa", "target": "windgrass-otto",
		"after": "nessa_line_for_streamers_sixtieth",
		"name": "A Tower Line for the Courier Station",
		"ask": "Otto's station sign leans a thumb's width when the Reach wind leans with it. Take him a sound tower line to guy it true, and say the signal tower reads his welcome before it trusts its own ropes.",
		"remind": "Otto saddles couriers at the courier station. A sound guy line for the station sign, whenever your road rests there.",
		"target_line": "Nessa sent tower line for my sign? Then it stands true and the welcome reads honestly. Tell her the station lamp thanks the tower, evening for evening.",
		"done": "The line drew the station sign true against the evening sky, lamplight steady beneath it. Nessa coiled her spare rope under the trimmed tower lantern.",
		"material": "bark", "count": 2, "coins": 690,
	},
	"ivo_note_for_signal_tower_sixty_first": {
		"giver": "windgrass-ivo", "target": "windgrass-nessa",
		"after": "ivo_note_for_courier_station_sixtieth",
		"name": "A Traveller's Note for the Signal Tower",
		"ask": "A traveller pinned a thank-you for Nessa on my board and rode out before the ink dried. Carry it the last stretch to the tower foot, and say the board keeps her rope-steady welcome where everyone can read it.",
		"remind": "Nessa keeps the signal tower ropes. A traveller's thank-you note from the board, owed to her tower, whenever you pass.",
		"target_line": "A note for the tower, carried kindly? Then the ropes wait while I read it twice. Tell Ivo the tower lantern thanks his board, and the welcome stands.",
		"done": "The note rests by the tower frame in warm lamplight, read once more after the last rope was checked. Ivo pinned a fresh card in its place on the board.",
		"material": "stew", "count": 1, "coins": 691,
	},
	"mabel_tea_for_note_board_sixty_first": {
		"giver": "windgrass-mabel", "target": "windgrass-ivo",
		"after": "mabel_tea_for_signal_tower_sixtieth",
		"name": "Kettle Tea for the Note Board",
		"ask": "Ivo minds his pinned words through the coldest part of the evening. Take him a flask of kettle tea to the board, and say the bench thinks of the hands that keep every traveller's words dry and readable.",
		"remind": "Ivo keeps the Eastern Waystation note board. A flask of kettle tea for the evening sorting, whenever your road passes the board.",
		"target_line": "Mabel's tea at the board? Then the notes can rest one warm minute. Tell her the board lamp answers her kettle lamp, evening for evening.",
		"done": "The flask emptied slowly beside the note board while the pinned cards stirred in the lamplight. Mabel set a second cup on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 692,
	},
	"sorrel_ribbon_for_kettle_sixty_first": {
		"giver": "windgrass-sorrel", "target": "windgrass-mabel",
		"after": "sorrel_ribbon_for_note_board_sixtieth",
		"name": "A Horizon Ribbon for the Kettle Bench",
		"ask": "I tied a short horizon ribbon for Mabel's bench frame, colours bright enough to find in lamplight. Carry it over and say the poles send a little of the Reach wind to stir above her kettle steam.",
		"remind": "Mabel tends the Eastern Waystation kettle. A short horizon ribbon for the bench frame, so the wind stirs above the kettle.",
		"target_line": "Sorrel's ribbon for my frame? Then the bench reads the wind before the tea. Tell her the kettle lamp glows thanks toward her poles tonight.",
		"done": "The ribbon stirs above the kettle bench in warm lamplight, bright against the weathered frame. Sorrel tied one last knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 693,
	},
}

## Sixty-second asks (wave 84): one more chain-gated errand
## per neighbour on ch5os_ask62_/ch5os_met62_/ch5os_done62_
## keys, home-side ring offsets +2 plains / +1 windgrass
## wrap, none repeats the giver's sixty-first door, targets
## once. Every giver has long since visited every other
## door, so these are home-side revisits, neighbour to
## neighbour.
const SIXTY_SECOND_QUESTS := {
	"poppy_supper_for_milestone_sixty_second": {
		"giver": "plains-poppy", "target": "plains-marlowe",
		"after": "poppy_supper_for_lookout_sixty_first",
		"name": "A Camp Supper for the Milestone, Once More",
		"ask": "Marlowe chalks kind miles until the lantern thins, and supper waits at the end of his reckoning. Carry him a covered bowl from my fire, a Chorling trotting at your heel, and say the fox camp feeds its road-keepers before the stone asks twice.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A covered supper bowl from the camp pot, whenever your road passes his stone.",
		"target_line": "Poppy sent supper to the milestone again? Then the chalk rests and the miles can wait one warm minute. Tell her the milestone lantern answers her camp fire, bowl for bowl.",
		"done": "The bowl emptied slowly under the milestone lantern while the chalk dried crisp beside it. Poppy set the camp kettle singing for whoever came next.",
		"material": "stew", "count": 1, "coins": 694,
	},
	"hollis_weather_for_bridgehead_sixty_second": {
		"giver": "plains-hollis", "target": "plains-willa",
		"after": "hollis_weather_for_milestone_sixty_first",
		"name": "A Still Morning for the Bridgehead",
		"ask": "The slate reads still over Willa's bridgehead from first light, with barely a breath to worry her standards. Carry her that word so the cloth can dry and the swept stones can shine under an honest sky.",
		"remind": "Willa Bannerkeep minds the Open Sky bridgehead. Word from the lookout: a still, clear morning, fine for standards and swept stones.",
		"target_line": "Hollis promises the bridge a still morning? Then I hang the cloth slow and enjoy it. Tell him the bridge lamp thanks the lookout for every fair warning.",
		"done": "Word reached the bridgehead before the cloth was hung, and the standards dried bright in the lantern glow. Hollis trimmed the lookout light for late walkers.",
		"material": "wickthread", "count": 2, "coins": 695,
	},
	"marlowe_kind_miles_for_camp_sixty_second": {
		"giver": "plains-marlowe", "target": "plains-poppy",
		"after": "marlowe_kind_miles_for_bridgehead_sixty_first",
		"name": "Kind Miles Chalked for the Fox Camp",
		"ask": "I have chalked the fox camp crossing into the milestone reckoning, kettle smoke and stools alike. Tell Poppy the road counts every warmly kept camp as miles already travelled well.",
		"remind": "Poppy Ashkettle cooks at the fox camp. The milestone now reckons her kept camp among the kind miles, whenever your road rests there.",
		"target_line": "Marlowe chalked my camp into the kind miles? Then the kettle sings a little prouder tonight. Tell him every supper here answers his stone, mile for mile.",
		"done": "The chalk line dried on the milestone in the last of the light, camp and road counted together. Marlowe left the stone's lantern warm for late walkers.",
		"material": "feather", "count": 3, "coins": 696,
	},
	"willa_standard_for_lookout_sixty_second": {
		"giver": "plains-willa", "target": "plains-hollis",
		"after": "willa_standard_for_camp_sixty_first",
		"name": "A Bridge Standard for the Lookout",
		"ask": "The bridgehead cloth left one more small standard than the standards row needs, and Hollis's lookout has bare ground beside the ladder. Carry it over and say the bridge sends its colours to stand with the sky-watch.",
		"remind": "Hollis Vane tends the owl lookout. A small bridgehead standard for the bare ground by his ladder, whenever your road climbs there.",
		"target_line": "Willa's colours for my lookout? It will stand straight where the slate can see it. Tell her every fair reading now flies under the bridge's welcome too.",
		"done": "The standard took root beside the lookout ladder, colours quiet in the warm lamplight over the slate. Willa swept the bridgehead stones once more, content.",
		"material": "mist", "count": 2, "coins": 697,
	},
	"otto_strap_for_signal_tower_sixty_second": {
		"giver": "windgrass-otto", "target": "windgrass-nessa",
		"after": "otto_strap_for_streamers_sixty_first",
		"name": "A Sound Strap for the Signal Tower",
		"ask": "Nessa's tower bundle strap has stretched where the ropes pull against it all day. I checked a sound replacement twice, buckle and stitching both. Carry it to the tower and say the courier station trusts her knots with its best leather.",
		"remind": "Nessa keeps the signal tower ropes. A checked-twice strap for the tower bundle, whenever your road follows the ropes home.",
		"target_line": "Otto sent tower leather again? Then the bundle holds and the light climbs level. Tell him the tower lantern glows toward the courier station every evening.",
		"done": "The new strap held the tower bundle true in warm lamplight, ropes stirring easy overhead. Otto hung the station lantern where late riders look first.",
		"material": "lantern_amber", "count": 3, "coins": 698,
	},
	"nessa_line_for_note_board_sixty_second": {
		"giver": "windgrass-nessa", "target": "windgrass-ivo",
		"after": "nessa_line_for_courier_station_sixty_first",
		"name": "A Tower Line for the Note Board",
		"ask": "Ivo's board frame leans a thumb's width when the Reach wind leans with it. Take him a sound tower line to guy it true, and say the signal tower reads his pinned words before it trusts its own ropes.",
		"remind": "Ivo keeps the Eastern Waystation note board. A sound guy line for the board frame, whenever your road rests there.",
		"target_line": "Nessa sent tower line for my frame? Then it stands true and the notes read honestly. Tell her the board lamp thanks the tower, evening for evening.",
		"done": "The line drew the board frame true against the evening sky, lamplight steady beneath the pinned cards. Nessa coiled her spare rope under the trimmed tower lantern.",
		"material": "bark", "count": 2, "coins": 699,
	},
	"ivo_note_for_kettle_sixty_second": {
		"giver": "windgrass-ivo", "target": "windgrass-mabel",
		"after": "ivo_note_for_signal_tower_sixty_first",
		"name": "A Traveller's Note for the Kettle",
		"ask": "A traveller pinned a thank-you for Mabel on my board and rode out before the ink dried. Carry it the last stretch to the kettle bench, and say the board keeps her warm welcome where everyone can read it.",
		"remind": "Mabel tends the Eastern Waystation kettle. A traveller's thank-you note from the board, owed to her bench, whenever you pass.",
		"target_line": "A note for the kettle, carried kindly? Then the tea waits while I read it twice. Tell Ivo the kettle lamp thanks his board, and the welcome stands.",
		"done": "The note rests by the kettle frame in warm lamplight, read once more after the last cup was poured. Ivo pinned a fresh card in its place on the board.",
		"material": "stew", "count": 1, "coins": 700,
	},
	"mabel_tea_for_streamers_sixty_second": {
		"giver": "windgrass-mabel", "target": "windgrass-sorrel",
		"after": "mabel_tea_for_note_board_sixty_first",
		"name": "Kettle Tea for the Streamer Poles",
		"ask": "Sorrel minds her ribbons through the coldest part of the evening. Take her a flask of kettle tea to the poles, and say the bench thinks of the hands that read the wind for every traveller crossing the Reach.",
		"remind": "Sorrel keeps the horizon streamer poles. A flask of kettle tea for the evening reading, whenever your road passes the poles.",
		"target_line": "Mabel's tea at the poles? Then the ribbons can rest one warm minute. Tell her the pole lamp answers her kettle lamp, evening for evening.",
		"done": "The flask emptied slowly beside the streamer poles while the ribbons stirred in the lamplight. Mabel set a second cup on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 701,
	},
	"sorrel_ribbon_for_courier_station_sixty_second": {
		"giver": "windgrass-sorrel", "target": "windgrass-otto",
		"after": "sorrel_ribbon_for_kettle_sixty_first",
		"name": "A Horizon Ribbon for the Courier Station",
		"ask": "I tied a short horizon ribbon for Otto's station frame, colours bright enough to find in lamplight. Carry it over and say the poles send a little of the Reach wind to stir above his saddle bench.",
		"remind": "Otto saddles couriers at the courier station. A short horizon ribbon for the station frame, so the wind stirs above the bench.",
		"target_line": "Sorrel's ribbon for my frame? Then the station reads the wind before the saddles. Tell her the station lamp glows thanks toward her poles tonight.",
		"done": "The ribbon stirs above the courier station frame in warm lamplight, bright against the weathered wood. Sorrel tied one last knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 702,
	},
}

## Sixty-third asks (wave 85): one more chain-gated errand
## per neighbour on ch5os_ask63_/ch5os_met63_/ch5os_done63_
## keys, home-side ring offsets +3 plains / +2 windgrass
## wrap, none repeats the giver's sixty-second door, targets
## once. Every giver has long since visited every other
## door, so these are home-side revisits, neighbour to
## neighbour.
const SIXTY_THIRD_QUESTS := {
	"poppy_supper_for_bridgehead_sixty_third": {
		"giver": "plains-poppy", "target": "plains-willa",
		"after": "poppy_supper_for_milestone_sixty_second",
		"name": "A Camp Supper for the Bridgehead, Once More",
		"ask": "Willa sweeps her crossing until the bridge lamp thins, and supper waits at the end of her standards row. Carry her a covered bowl from my fire, a Chorling trotting at your heel, and say the fox camp feeds its bridge-keepers before the stones ask twice.",
		"remind": "Willa Bannerkeep minds the Open Sky bridgehead. A covered supper bowl from the camp pot, whenever your road crosses her stones.",
		"target_line": "Poppy sent supper to the bridgehead again? Then the broom rests and the crossing can wait one warm minute. Tell her the bridge lamp answers her camp fire, bowl for bowl.",
		"done": "The bowl emptied slowly under the bridge lamp while the standards stirred quiet overhead. Poppy set the camp kettle singing for whoever came next.",
		"material": "stew", "count": 1, "coins": 703,
	},
	"hollis_weather_for_camp_sixty_third": {
		"giver": "plains-hollis", "target": "plains-poppy",
		"after": "hollis_weather_for_bridgehead_sixty_second",
		"name": "A Clear Evening for the Fox Camp",
		"ask": "The slate reads clear over Poppy's camp from dusk until the small hours, with barely a breath to worry her kettle smoke. Carry her that word so the stools can stay out under an honest sky.",
		"remind": "Poppy Ashkettle cooks at the fox camp. Word from the lookout: a clear, still evening, fine for kettle smoke and late suppers.",
		"target_line": "Hollis promises the camp a clear evening? Then the stools stay out and the kettle sings slow. Tell him the camp fire thanks the lookout for every fair warning.",
		"done": "Word reached the camp before dusk, and the kettle smoke rose straight in the lantern glow. Hollis trimmed the lookout light and watched the fire shine faintly home.",
		"material": "wickthread", "count": 2, "coins": 704,
	},
	"marlowe_kind_miles_for_lookout_sixty_third": {
		"giver": "plains-marlowe", "target": "plains-hollis",
		"after": "marlowe_kind_miles_for_camp_sixty_second",
		"name": "Kind Miles Chalked for the Lookout",
		"ask": "I have chalked the lookout climb into the milestone reckoning, ladder rungs and slate alike. Tell Hollis the road counts every kindly kept sky-watch as miles already travelled well.",
		"remind": "Hollis Vane tends the owl lookout. The milestone now reckons his kept sky-watch among the kind miles, whenever your road climbs there.",
		"target_line": "Marlowe chalked my climb into the kind miles? Then the slate rests easier tonight. Tell him the lookout lamp will answer his stone, reading for reading.",
		"done": "The chalk line dried on the milestone in the last of the light, lookout and road counted together. Marlowe left the stone's lantern warm for late walkers.",
		"material": "feather", "count": 3, "coins": 705,
	},
	"willa_standard_for_milestone_sixty_third": {
		"giver": "plains-willa", "target": "plains-marlowe",
		"after": "willa_standard_for_lookout_sixty_second",
		"name": "A Bridge Standard for the Milestone",
		"ask": "The bridgehead cloth left one more small standard than the standards row needs, and Marlowe's milestone has bare ground beside the chalk. Carry it over and say the bridge sends its colours to stand with the kind miles.",
		"remind": "Marlowe Quinn mends the lantern-road milestone. A small bridgehead standard for the bare ground by his chalk, whenever your road passes his stone.",
		"target_line": "Willa's colours for my milestone? It will stand straight where the chalk can see it. Tell her every kind mile I mark now flies under the bridge's welcome too.",
		"done": "The standard took root beside the milestone, colours quiet in the warm lamplight over the chalk. Willa swept the bridgehead stones once more, content.",
		"material": "mist", "count": 2, "coins": 706,
	},
	"otto_strap_for_note_board_sixty_third": {
		"giver": "windgrass-otto", "target": "windgrass-ivo",
		"after": "otto_strap_for_signal_tower_sixty_second",
		"name": "A Sound Strap for the Note Board",
		"ask": "Ivo's board bundle strap has stretched where the pinned cards pull against it all day. I checked a sound replacement twice, buckle and stitching both. Carry it to the board and say the courier station trusts his pinned words with its best leather.",
		"remind": "Ivo keeps the Eastern Waystation note board. A checked-twice strap for the board bundle, whenever your road follows the notes home.",
		"target_line": "Otto sent board leather again? Then the bundle holds and the cards rest level. Tell him the board lamp glows toward the courier station every evening.",
		"done": "The new strap held the board bundle true in warm lamplight, pinned cards stirring easy overhead. Otto hung the station lantern where late riders look first.",
		"material": "lantern_amber", "count": 3, "coins": 707,
	},
	"nessa_line_for_kettle_sixty_third": {
		"giver": "windgrass-nessa", "target": "windgrass-mabel",
		"after": "nessa_line_for_note_board_sixty_second",
		"name": "A Tower Line for the Kettle Bench",
		"ask": "Mabel's bench frame leans a thumb's width when the Reach wind leans with it. Take her a sound tower line to guy it true, and say the signal tower reads her kettle steam before it trusts its own ropes.",
		"remind": "Mabel tends the Eastern Waystation kettle. A sound guy line for the bench frame, whenever your road rests there.",
		"target_line": "Nessa sent tower line for my frame? Then it stands true and the welcome reads honestly. Tell her the kettle lamp thanks the tower, evening for evening.",
		"done": "The line drew the bench frame true against the evening sky, lamplight steady beneath the kettle steam. Nessa coiled her spare rope under the trimmed tower lantern.",
		"material": "bark", "count": 2, "coins": 708,
	},
	"ivo_note_for_streamers_sixty_third": {
		"giver": "windgrass-ivo", "target": "windgrass-sorrel",
		"after": "ivo_note_for_kettle_sixty_second",
		"name": "A Traveller's Note for the Streamer Poles",
		"ask": "A traveller pinned a thank-you for Sorrel on my board and rode out before the ink dried. Carry it the last stretch to the poles, and say the board keeps her wind-reading welcome where everyone can read it.",
		"remind": "Sorrel keeps the horizon streamer poles. A traveller's thank-you note from the board, owed to her poles, whenever you pass.",
		"target_line": "A note for the poles, carried kindly? Then the ribbons wait while I read it twice. Tell Ivo the pole lamp thanks his board, and the welcome stands.",
		"done": "The note rests by the pole frame in warm lamplight, read once more after the last ribbon was checked. Ivo pinned a fresh card in its place on the board.",
		"material": "stew", "count": 1, "coins": 709,
	},
	"mabel_tea_for_courier_station_sixty_third": {
		"giver": "windgrass-mabel", "target": "windgrass-otto",
		"after": "mabel_tea_for_streamers_sixty_second",
		"name": "Kettle Tea for the Courier Station",
		"ask": "Otto minds his saddles through the coldest part of the evening. Take him a flask of kettle tea to the station, and say the bench thinks of the hands that keep every late rider's road warm and ready.",
		"remind": "Otto saddles couriers at the courier station. A flask of kettle tea for the evening sorting, whenever your road passes the station.",
		"target_line": "Mabel's tea at the station? Then the saddles can rest one warm minute. Tell her the station lamp answers her kettle lamp, evening for evening.",
		"done": "The flask emptied slowly beside the saddle bench while the station sign stirred in the lamplight. Mabel set a second cup on the bench, just in case.",
		"material": "wickthread", "count": 2, "coins": 710,
	},
	"sorrel_ribbon_for_signal_tower_sixty_third": {
		"giver": "windgrass-sorrel", "target": "windgrass-nessa",
		"after": "sorrel_ribbon_for_courier_station_sixty_second",
		"name": "A Horizon Ribbon for the Signal Tower",
		"ask": "I tied a short horizon ribbon for Nessa's tower frame, colours bright enough to find in lamplight. Carry it over and say the poles send a little of the Reach wind to stir above her ropes.",
		"remind": "Nessa keeps the signal tower ropes. A short horizon ribbon for the tower frame, so the wind stirs above the ropes.",
		"target_line": "Sorrel's ribbon for my frame? Then the tower reads the wind before the ropes. Tell her the tower lantern glows thanks toward her poles tonight.",
		"done": "The ribbon stirs above the signal tower frame in warm lamplight, bright against the weathered wood. Sorrel tied one last knot and called the horizon done.",
		"material": "feather", "count": 3, "coins": 711,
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

static func third_ask_key(quest_id: String) -> String:
	return "ch5os_ask3_" + quest_id

static func third_met_key(quest_id: String) -> String:
	return "ch5os_met3_" + quest_id

static func third_done_key(quest_id: String) -> String:
	return "ch5os_done3_" + quest_id

static func third_quest_of_giver(voice_id: String) -> String:
	for quest_id in THIRD_QUESTS:
		if THIRD_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's second errand is complete
## and their testimony has been heard.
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
	return "ch5os_ask4_" + quest_id

static func fourth_met_key(quest_id: String) -> String:
	return "ch5os_met4_" + quest_id

static func fourth_done_key(quest_id: String) -> String:
	return "ch5os_done4_" + quest_id

static func fourth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FOURTH_QUESTS:
		if FOURTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's third errand is complete
## and their testimony has been heard.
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
	return "ch5os_ask5_" + quest_id

static func fifth_met_key(quest_id: String) -> String:
	return "ch5os_met5_" + quest_id

static func fifth_done_key(quest_id: String) -> String:
	return "ch5os_done5_" + quest_id

static func fifth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FIFTH_QUESTS:
		if FIFTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fourth errand is complete
## and their testimony has been heard.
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
	return "ch5os_ask6_" + quest_id

static func sixth_met_key(quest_id: String) -> String:
	return "ch5os_met6_" + quest_id

static func sixth_done_key(quest_id: String) -> String:
	return "ch5os_done6_" + quest_id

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
	return "ch5os_ask7_" + quest_id

static func seventh_met_key(quest_id: String) -> String:
	return "ch5os_met7_" + quest_id

static func seventh_done_key(quest_id: String) -> String:
	return "ch5os_done7_" + quest_id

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
	return "ch5os_ask8_" + quest_id

static func eighth_met_key(quest_id: String) -> String:
	return "ch5os_met8_" + quest_id

static func eighth_done_key(quest_id: String) -> String:
	return "ch5os_done8_" + quest_id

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
	return "ch5os_ask9_" + quest_id

static func ninth_met_key(quest_id: String) -> String:
	return "ch5os_met9_" + quest_id

static func ninth_done_key(quest_id: String) -> String:
	return "ch5os_done9_" + quest_id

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
	return "ch5os_ask10_" + quest_id

static func tenth_met_key(quest_id: String) -> String:
	return "ch5os_met10_" + quest_id

static func tenth_done_key(quest_id: String) -> String:
	return "ch5os_done10_" + quest_id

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
	return "ch5os_ask11_" + quest_id

static func eleventh_met_key(quest_id: String) -> String:
	return "ch5os_met11_" + quest_id

static func eleventh_done_key(quest_id: String) -> String:
	return "ch5os_done11_" + quest_id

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
	return "ch5os_ask12_" + quest_id

static func twelfth_met_key(quest_id: String) -> String:
	return "ch5os_met12_" + quest_id

static func twelfth_done_key(quest_id: String) -> String:
	return "ch5os_done12_" + quest_id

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
	return "ch5os_ask13_" + quest_id

static func thirteenth_met_key(quest_id: String) -> String:
	return "ch5os_met13_" + quest_id

static func thirteenth_done_key(quest_id: String) -> String:
	return "ch5os_done13_" + quest_id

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

## Nearest resident of a region within talking distance, or "".
static func fourteenth_ask_key(quest_id: String) -> String:
	return "ch5os_ask14_" + quest_id

static func fourteenth_met_key(quest_id: String) -> String:
	return "ch5os_met14_" + quest_id

static func fourteenth_done_key(quest_id: String) -> String:
	return "ch5os_done14_" + quest_id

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
	return "ch5os_ask15_" + quest_id

static func fifteenth_met_key(quest_id: String) -> String:
	return "ch5os_met15_" + quest_id

static func fifteenth_done_key(quest_id: String) -> String:
	return "ch5os_done15_" + quest_id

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

static func sixteenth_ask_key(quest_id: String) -> String:
	return "ch5os_ask16_" + quest_id

static func sixteenth_met_key(quest_id: String) -> String:
	return "ch5os_met16_" + quest_id

static func sixteenth_done_key(quest_id: String) -> String:
	return "ch5os_done16_" + quest_id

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
	return "ch5os_ask17_" + quest_id

static func seventeenth_met_key(quest_id: String) -> String:
	return "ch5os_met17_" + quest_id

static func seventeenth_done_key(quest_id: String) -> String:
	return "ch5os_done17_" + quest_id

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
	return "ch5os_ask18_" + quest_id

static func eighteenth_met_key(quest_id: String) -> String:
	return "ch5os_met18_" + quest_id

static func eighteenth_done_key(quest_id: String) -> String:
	return "ch5os_done18_" + quest_id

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
	return "ch5os_ask19_" + quest_id

static func nineteenth_met_key(quest_id: String) -> String:
	return "ch5os_met19_" + quest_id

static func nineteenth_done_key(quest_id: String) -> String:
	return "ch5os_done19_" + quest_id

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

static func twentieth_ask_key(quest_id: String) -> String:
	return "ch5os_ask20_" + quest_id

static func twentieth_met_key(quest_id: String) -> String:
	return "ch5os_met20_" + quest_id

static func twentieth_done_key(quest_id: String) -> String:
	return "ch5os_done20_" + quest_id

static func twentieth_quest_of_giver(voice_id: String) -> String:
	for quest_id in TWENTIETH_QUESTS:
		if TWENTIETH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's nineteenth errand is
## complete and their testimony has been heard.
static func twentieth_state(flags: Dictionary, quest_id: String) -> String:
	if not TWENTIETH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if twentieth_done_key(quest_id) in chests:
		return "complete"
	if twentieth_ask_key(quest_id) in chests:
		return "ready" if twentieth_met_key(quest_id) in chests else "seeking"
	if not TWENTIETH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if nineteenth_state(flags, str(TWENTIETH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func twenty_first_ask_key(quest_id: String) -> String:
	return "ch5os_ask21_" + quest_id

static func twenty_first_met_key(quest_id: String) -> String:
	return "ch5os_met21_" + quest_id

static func twenty_first_done_key(quest_id: String) -> String:
	return "ch5os_done21_" + quest_id

static func twenty_first_quest_of_giver(voice_id: String) -> String:
	for quest_id in TWENTY_FIRST_QUESTS:
		if TWENTY_FIRST_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's twentieth errand is
## complete and their testimony has been heard.
static func twenty_first_state(flags: Dictionary, quest_id: String) -> String:
	if not TWENTY_FIRST_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if twenty_first_done_key(quest_id) in chests:
		return "complete"
	if twenty_first_ask_key(quest_id) in chests:
		return "ready" if twenty_first_met_key(quest_id) in chests else "seeking"
	if not TWENTY_FIRST_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if twentieth_state(flags, str(TWENTY_FIRST_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func twenty_second_ask_key(quest_id: String) -> String:
	return "ch5os_ask22_" + quest_id

static func twenty_second_met_key(quest_id: String) -> String:
	return "ch5os_met22_" + quest_id

static func twenty_second_done_key(quest_id: String) -> String:
	return "ch5os_done22_" + quest_id

static func twenty_second_quest_of_giver(voice_id: String) -> String:
	for quest_id in TWENTY_SECOND_QUESTS:
		if TWENTY_SECOND_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's twenty-first errand is
## complete and their testimony has been heard.
static func twenty_second_state(flags: Dictionary, quest_id: String) -> String:
	if not TWENTY_SECOND_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if twenty_second_done_key(quest_id) in chests:
		return "complete"
	if twenty_second_ask_key(quest_id) in chests:
		return "ready" if twenty_second_met_key(quest_id) in chests else "seeking"
	if not TWENTY_SECOND_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if twenty_first_state(flags, str(TWENTY_SECOND_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func twenty_third_ask_key(quest_id: String) -> String:
	return "ch5os_ask23_" + quest_id

static func twenty_third_met_key(quest_id: String) -> String:
	return "ch5os_met23_" + quest_id

static func twenty_third_done_key(quest_id: String) -> String:
	return "ch5os_done23_" + quest_id

static func twenty_third_quest_of_giver(voice_id: String) -> String:
	for quest_id in TWENTY_THIRD_QUESTS:
		if TWENTY_THIRD_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's twenty-second errand is
## complete and their testimony has been heard.
static func twenty_third_state(flags: Dictionary, quest_id: String) -> String:
	if not TWENTY_THIRD_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if twenty_third_done_key(quest_id) in chests:
		return "complete"
	if twenty_third_ask_key(quest_id) in chests:
		return "ready" if twenty_third_met_key(quest_id) in chests else "seeking"
	if not TWENTY_THIRD_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if twenty_second_state(flags, str(TWENTY_THIRD_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func twenty_fourth_ask_key(quest_id: String) -> String:
	return "ch5os_ask24_" + quest_id

static func twenty_fourth_met_key(quest_id: String) -> String:
	return "ch5os_met24_" + quest_id

static func twenty_fourth_done_key(quest_id: String) -> String:
	return "ch5os_done24_" + quest_id

static func twenty_fourth_quest_of_giver(voice_id: String) -> String:
	for quest_id in TWENTY_FOURTH_QUESTS:
		if TWENTY_FOURTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's twenty-third errand is
## complete and their testimony has been heard.
static func twenty_fourth_state(flags: Dictionary, quest_id: String) -> String:
	if not TWENTY_FOURTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if twenty_fourth_done_key(quest_id) in chests:
		return "complete"
	if twenty_fourth_ask_key(quest_id) in chests:
		return "ready" if twenty_fourth_met_key(quest_id) in chests else "seeking"
	if not TWENTY_FOURTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if twenty_third_state(flags, str(TWENTY_FOURTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func twenty_fifth_ask_key(quest_id: String) -> String:
	return "ch5os_ask25_" + quest_id

static func twenty_fifth_met_key(quest_id: String) -> String:
	return "ch5os_met25_" + quest_id

static func twenty_fifth_done_key(quest_id: String) -> String:
	return "ch5os_done25_" + quest_id

static func twenty_fifth_quest_of_giver(voice_id: String) -> String:
	for quest_id in TWENTY_FIFTH_QUESTS:
		if TWENTY_FIFTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's twenty-fourth errand is
## complete and their testimony has been heard.
static func twenty_fifth_state(flags: Dictionary, quest_id: String) -> String:
	if not TWENTY_FIFTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if twenty_fifth_done_key(quest_id) in chests:
		return "complete"
	if twenty_fifth_ask_key(quest_id) in chests:
		return "ready" if twenty_fifth_met_key(quest_id) in chests else "seeking"
	if not TWENTY_FIFTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if twenty_fourth_state(flags, str(TWENTY_FIFTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func twenty_sixth_ask_key(quest_id: String) -> String:
	return "ch5os_ask26_" + quest_id

static func twenty_sixth_met_key(quest_id: String) -> String:
	return "ch5os_met26_" + quest_id

static func twenty_sixth_done_key(quest_id: String) -> String:
	return "ch5os_done26_" + quest_id

static func twenty_sixth_quest_of_giver(voice_id: String) -> String:
	for quest_id in TWENTY_SIXTH_QUESTS:
		if TWENTY_SIXTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's twenty-fifth errand is
## complete and their testimony has been heard.
static func twenty_sixth_state(flags: Dictionary, quest_id: String) -> String:
	if not TWENTY_SIXTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if twenty_sixth_done_key(quest_id) in chests:
		return "complete"
	if twenty_sixth_ask_key(quest_id) in chests:
		return "ready" if twenty_sixth_met_key(quest_id) in chests else "seeking"
	if not TWENTY_SIXTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if twenty_fifth_state(flags, str(TWENTY_SIXTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func twenty_seventh_ask_key(quest_id: String) -> String:
	return "ch5os_ask27_" + quest_id

static func twenty_seventh_met_key(quest_id: String) -> String:
	return "ch5os_met27_" + quest_id

static func twenty_seventh_done_key(quest_id: String) -> String:
	return "ch5os_done27_" + quest_id

static func twenty_seventh_quest_of_giver(voice_id: String) -> String:
	for quest_id in TWENTY_SEVENTH_QUESTS:
		if TWENTY_SEVENTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's twenty-sixth errand is
## complete and their testimony has been heard.
static func twenty_seventh_state(flags: Dictionary, quest_id: String) -> String:
	if not TWENTY_SEVENTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if twenty_seventh_done_key(quest_id) in chests:
		return "complete"
	if twenty_seventh_ask_key(quest_id) in chests:
		return "ready" if twenty_seventh_met_key(quest_id) in chests else "seeking"
	if not TWENTY_SEVENTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if twenty_sixth_state(flags, str(TWENTY_SEVENTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func twenty_eighth_ask_key(quest_id: String) -> String:
	return "ch5os_ask28_" + quest_id

static func twenty_eighth_met_key(quest_id: String) -> String:
	return "ch5os_met28_" + quest_id

static func twenty_eighth_done_key(quest_id: String) -> String:
	return "ch5os_done28_" + quest_id

static func twenty_eighth_quest_of_giver(voice_id: String) -> String:
	for quest_id in TWENTY_EIGHTH_QUESTS:
		if TWENTY_EIGHTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's twenty-seventh errand is
## complete and their testimony has been heard.
static func twenty_eighth_state(flags: Dictionary, quest_id: String) -> String:
	if not TWENTY_EIGHTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if twenty_eighth_done_key(quest_id) in chests:
		return "complete"
	if twenty_eighth_ask_key(quest_id) in chests:
		return "ready" if twenty_eighth_met_key(quest_id) in chests else "seeking"
	if not TWENTY_EIGHTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if twenty_seventh_state(flags, str(TWENTY_EIGHTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func twenty_ninth_ask_key(quest_id: String) -> String:
	return "ch5os_ask29_" + quest_id

static func twenty_ninth_met_key(quest_id: String) -> String:
	return "ch5os_met29_" + quest_id

static func twenty_ninth_done_key(quest_id: String) -> String:
	return "ch5os_done29_" + quest_id

static func twenty_ninth_quest_of_giver(voice_id: String) -> String:
	for quest_id in TWENTY_NINTH_QUESTS:
		if TWENTY_NINTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's twenty-eighth errand is
## complete and their testimony has been heard.
static func twenty_ninth_state(flags: Dictionary, quest_id: String) -> String:
	if not TWENTY_NINTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if twenty_ninth_done_key(quest_id) in chests:
		return "complete"
	if twenty_ninth_ask_key(quest_id) in chests:
		return "ready" if twenty_ninth_met_key(quest_id) in chests else "seeking"
	if not TWENTY_NINTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if twenty_eighth_state(flags, str(TWENTY_NINTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func thirtieth_ask_key(quest_id: String) -> String:
	return "ch5os_ask30_" + quest_id

static func thirtieth_met_key(quest_id: String) -> String:
	return "ch5os_met30_" + quest_id

static func thirtieth_done_key(quest_id: String) -> String:
	return "ch5os_done30_" + quest_id

static func thirtieth_quest_of_giver(voice_id: String) -> String:
	for quest_id in THIRTIETH_QUESTS:
		if THIRTIETH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's twenty-ninth errand is
## complete and their testimony has been heard.
static func thirtieth_state(flags: Dictionary, quest_id: String) -> String:
	if not THIRTIETH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if thirtieth_done_key(quest_id) in chests:
		return "complete"
	if thirtieth_ask_key(quest_id) in chests:
		return "ready" if thirtieth_met_key(quest_id) in chests else "seeking"
	if not THIRTIETH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if twenty_ninth_state(flags, str(THIRTIETH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func thirty_first_ask_key(quest_id: String) -> String:
	return "ch5os_ask31_" + quest_id

static func thirty_first_met_key(quest_id: String) -> String:
	return "ch5os_met31_" + quest_id

static func thirty_first_done_key(quest_id: String) -> String:
	return "ch5os_done31_" + quest_id

static func thirty_first_quest_of_giver(voice_id: String) -> String:
	for quest_id in THIRTY_FIRST_QUESTS:
		if THIRTY_FIRST_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's thirtieth errand is
## complete and their testimony has been heard.
static func thirty_first_state(flags: Dictionary, quest_id: String) -> String:
	if not THIRTY_FIRST_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if thirty_first_done_key(quest_id) in chests:
		return "complete"
	if thirty_first_ask_key(quest_id) in chests:
		return "ready" if thirty_first_met_key(quest_id) in chests else "seeking"
	if not THIRTY_FIRST_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if thirtieth_state(flags, str(THIRTY_FIRST_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func thirty_second_ask_key(quest_id: String) -> String:
	return "ch5os_ask32_" + quest_id

static func thirty_second_met_key(quest_id: String) -> String:
	return "ch5os_met32_" + quest_id

static func thirty_second_done_key(quest_id: String) -> String:
	return "ch5os_done32_" + quest_id

static func thirty_second_quest_of_giver(voice_id: String) -> String:
	for quest_id in THIRTY_SECOND_QUESTS:
		if THIRTY_SECOND_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's thirty_first errand is
## complete and their testimony has been heard.
static func thirty_second_state(flags: Dictionary, quest_id: String) -> String:
	if not THIRTY_SECOND_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if thirty_second_done_key(quest_id) in chests:
		return "complete"
	if thirty_second_ask_key(quest_id) in chests:
		return "ready" if thirty_second_met_key(quest_id) in chests else "seeking"
	if not THIRTY_SECOND_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if thirty_first_state(flags, str(THIRTY_SECOND_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func thirty_third_ask_key(quest_id: String) -> String:
	return "ch5os_ask33_" + quest_id

static func thirty_third_met_key(quest_id: String) -> String:
	return "ch5os_met33_" + quest_id

static func thirty_third_done_key(quest_id: String) -> String:
	return "ch5os_done33_" + quest_id

static func thirty_third_quest_of_giver(voice_id: String) -> String:
	for quest_id in THIRTY_THIRD_QUESTS:
		if THIRTY_THIRD_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's thirty-second errand is
## complete and their testimony has been heard.
static func thirty_third_state(flags: Dictionary, quest_id: String) -> String:
	if not THIRTY_THIRD_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if thirty_third_done_key(quest_id) in chests:
		return "complete"
	if thirty_third_ask_key(quest_id) in chests:
		return "ready" if thirty_third_met_key(quest_id) in chests else "seeking"
	if not THIRTY_THIRD_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if thirty_second_state(flags, str(THIRTY_THIRD_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func thirty_fourth_ask_key(quest_id: String) -> String:
	return "ch5os_ask34_" + quest_id

static func thirty_fourth_met_key(quest_id: String) -> String:
	return "ch5os_met34_" + quest_id

static func thirty_fourth_done_key(quest_id: String) -> String:
	return "ch5os_done34_" + quest_id

static func thirty_fourth_quest_of_giver(voice_id: String) -> String:
	for quest_id in THIRTY_FOURTH_QUESTS:
		if THIRTY_FOURTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's thirty-third errand is
## complete and their testimony has been heard.
static func thirty_fourth_state(flags: Dictionary, quest_id: String) -> String:
	if not THIRTY_FOURTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if thirty_fourth_done_key(quest_id) in chests:
		return "complete"
	if thirty_fourth_ask_key(quest_id) in chests:
		return "ready" if thirty_fourth_met_key(quest_id) in chests else "seeking"
	if not THIRTY_FOURTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if thirty_third_state(flags, str(THIRTY_FOURTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func thirty_fifth_ask_key(quest_id: String) -> String:
	return "ch5os_ask35_" + quest_id

static func thirty_fifth_met_key(quest_id: String) -> String:
	return "ch5os_met35_" + quest_id

static func thirty_fifth_done_key(quest_id: String) -> String:
	return "ch5os_done35_" + quest_id

static func thirty_fifth_quest_of_giver(voice_id: String) -> String:
	for quest_id in THIRTY_FIFTH_QUESTS:
		if THIRTY_FIFTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's thirty-fourth errand is
## complete and their testimony has been heard.
static func thirty_fifth_state(flags: Dictionary, quest_id: String) -> String:
	if not THIRTY_FIFTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if thirty_fifth_done_key(quest_id) in chests:
		return "complete"
	if thirty_fifth_ask_key(quest_id) in chests:
		return "ready" if thirty_fifth_met_key(quest_id) in chests else "seeking"
	if not THIRTY_FIFTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if thirty_fourth_state(flags, str(THIRTY_FIFTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func thirty_sixth_ask_key(quest_id: String) -> String:
	return "ch5os_ask36_" + quest_id

static func thirty_sixth_met_key(quest_id: String) -> String:
	return "ch5os_met36_" + quest_id

static func thirty_sixth_done_key(quest_id: String) -> String:
	return "ch5os_done36_" + quest_id

static func thirty_sixth_quest_of_giver(voice_id: String) -> String:
	for quest_id in THIRTY_SIXTH_QUESTS:
		if THIRTY_SIXTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's thirty-fifth errand is
## complete and their testimony has been heard.
static func thirty_sixth_state(flags: Dictionary, quest_id: String) -> String:
	if not THIRTY_SIXTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if thirty_sixth_done_key(quest_id) in chests:
		return "complete"
	if thirty_sixth_ask_key(quest_id) in chests:
		return "ready" if thirty_sixth_met_key(quest_id) in chests else "seeking"
	if not THIRTY_SIXTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if thirty_fifth_state(flags, str(THIRTY_SIXTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func thirty_seventh_ask_key(quest_id: String) -> String:
	return "ch5os_ask37_" + quest_id

static func thirty_seventh_met_key(quest_id: String) -> String:
	return "ch5os_met37_" + quest_id

static func thirty_seventh_done_key(quest_id: String) -> String:
	return "ch5os_done37_" + quest_id

static func thirty_seventh_quest_of_giver(voice_id: String) -> String:
	for quest_id in THIRTY_SEVENTH_QUESTS:
		if THIRTY_SEVENTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's thirty-sixth errand is
## complete and their testimony has been heard.
static func thirty_seventh_state(flags: Dictionary, quest_id: String) -> String:
	if not THIRTY_SEVENTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if thirty_seventh_done_key(quest_id) in chests:
		return "complete"
	if thirty_seventh_ask_key(quest_id) in chests:
		return "ready" if thirty_seventh_met_key(quest_id) in chests else "seeking"
	if not THIRTY_SEVENTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if thirty_sixth_state(flags, str(THIRTY_SEVENTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func thirty_eighth_ask_key(quest_id: String) -> String:
	return "ch5os_ask38_" + quest_id

static func thirty_eighth_met_key(quest_id: String) -> String:
	return "ch5os_met38_" + quest_id

static func thirty_eighth_done_key(quest_id: String) -> String:
	return "ch5os_done38_" + quest_id

static func thirty_eighth_quest_of_giver(voice_id: String) -> String:
	for quest_id in THIRTY_EIGHTH_QUESTS:
		if THIRTY_EIGHTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's thirty-seventh errand is
## complete and their testimony has been heard.
static func thirty_eighth_state(flags: Dictionary, quest_id: String) -> String:
	if not THIRTY_EIGHTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if thirty_eighth_done_key(quest_id) in chests:
		return "complete"
	if thirty_eighth_ask_key(quest_id) in chests:
		return "ready" if thirty_eighth_met_key(quest_id) in chests else "seeking"
	if not THIRTY_EIGHTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if thirty_seventh_state(flags, str(THIRTY_EIGHTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func thirty_ninth_ask_key(quest_id: String) -> String:
	return "ch5os_ask39_" + quest_id

static func thirty_ninth_met_key(quest_id: String) -> String:
	return "ch5os_met39_" + quest_id

static func thirty_ninth_done_key(quest_id: String) -> String:
	return "ch5os_done39_" + quest_id

static func thirty_ninth_quest_of_giver(voice_id: String) -> String:
	for quest_id in THIRTY_NINTH_QUESTS:
		if THIRTY_NINTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's thirty-eighth errand is
## complete and their testimony has been heard.
static func thirty_ninth_state(flags: Dictionary, quest_id: String) -> String:
	if not THIRTY_NINTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if thirty_ninth_done_key(quest_id) in chests:
		return "complete"
	if thirty_ninth_ask_key(quest_id) in chests:
		return "ready" if thirty_ninth_met_key(quest_id) in chests else "seeking"
	if not THIRTY_NINTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if thirty_eighth_state(flags, str(THIRTY_NINTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func fortieth_ask_key(quest_id: String) -> String:
	return "ch5os_ask40_" + quest_id

static func fortieth_met_key(quest_id: String) -> String:
	return "ch5os_met40_" + quest_id

static func fortieth_done_key(quest_id: String) -> String:
	return "ch5os_done40_" + quest_id

static func fortieth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FORTIETH_QUESTS:
		if FORTIETH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's thirty-ninth errand is
## complete and their testimony has been heard.
static func fortieth_state(flags: Dictionary, quest_id: String) -> String:
	if not FORTIETH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if fortieth_done_key(quest_id) in chests:
		return "complete"
	if fortieth_ask_key(quest_id) in chests:
		return "ready" if fortieth_met_key(quest_id) in chests else "seeking"
	if not FORTIETH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if thirty_ninth_state(flags, str(FORTIETH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func forty_first_ask_key(quest_id: String) -> String:
	return "ch5os_ask41_" + quest_id

static func forty_first_met_key(quest_id: String) -> String:
	return "ch5os_met41_" + quest_id

static func forty_first_done_key(quest_id: String) -> String:
	return "ch5os_done41_" + quest_id

static func forty_first_quest_of_giver(voice_id: String) -> String:
	for quest_id in FORTY_FIRST_QUESTS:
		if FORTY_FIRST_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fortieth errand is
## complete and their testimony has been heard.
static func forty_first_state(flags: Dictionary, quest_id: String) -> String:
	if not FORTY_FIRST_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if forty_first_done_key(quest_id) in chests:
		return "complete"
	if forty_first_ask_key(quest_id) in chests:
		return "ready" if forty_first_met_key(quest_id) in chests else "seeking"
	if not FORTY_FIRST_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if fortieth_state(flags, str(FORTY_FIRST_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func forty_second_ask_key(quest_id: String) -> String:
	return "ch5os_ask42_" + quest_id

static func forty_second_met_key(quest_id: String) -> String:
	return "ch5os_met42_" + quest_id

static func forty_second_done_key(quest_id: String) -> String:
	return "ch5os_done42_" + quest_id

static func forty_second_quest_of_giver(voice_id: String) -> String:
	for quest_id in FORTY_SECOND_QUESTS:
		if FORTY_SECOND_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's forty-first errand
## is complete and their testimony has been heard.
static func forty_second_state(flags: Dictionary, quest_id: String) -> String:
	if not FORTY_SECOND_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if forty_second_done_key(quest_id) in chests:
		return "complete"
	if forty_second_ask_key(quest_id) in chests:
		return "ready" if forty_second_met_key(quest_id) in chests else "seeking"
	if not FORTY_SECOND_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if forty_first_state(flags, str(FORTY_SECOND_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func forty_third_ask_key(quest_id: String) -> String:
	return "ch5os_ask43_" + quest_id

static func forty_third_met_key(quest_id: String) -> String:
	return "ch5os_met43_" + quest_id

static func forty_third_done_key(quest_id: String) -> String:
	return "ch5os_done43_" + quest_id

static func forty_third_quest_of_giver(voice_id: String) -> String:
	for quest_id in FORTY_THIRD_QUESTS:
		if FORTY_THIRD_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's forty-second errand
## is complete and their testimony has been heard.
static func forty_third_state(flags: Dictionary, quest_id: String) -> String:
	if not FORTY_THIRD_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if forty_third_done_key(quest_id) in chests:
		return "complete"
	if forty_third_ask_key(quest_id) in chests:
		return "ready" if forty_third_met_key(quest_id) in chests else "seeking"
	if not FORTY_THIRD_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if forty_second_state(flags, str(FORTY_THIRD_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func forty_sixth_ask_key(quest_id: String) -> String:
	return "ch5os_ask46_" + quest_id

static func forty_sixth_met_key(quest_id: String) -> String:
	return "ch5os_met46_" + quest_id

static func forty_sixth_done_key(quest_id: String) -> String:
	return "ch5os_done46_" + quest_id

static func forty_sixth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FORTY_SIXTH_QUESTS:
		if FORTY_SIXTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's forty-fifth errand
## is complete and their testimony has been heard.
static func forty_sixth_state(flags: Dictionary, quest_id: String) -> String:
	if not FORTY_SIXTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if forty_sixth_done_key(quest_id) in chests:
		return "complete"
	if forty_sixth_ask_key(quest_id) in chests:
		return "ready" if forty_sixth_met_key(quest_id) in chests else "seeking"
	if not FORTY_SIXTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if forty_fifth_state(flags, str(FORTY_SIXTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func forty_seventh_ask_key(quest_id: String) -> String:
	return "ch5os_ask47_" + quest_id

static func forty_seventh_met_key(quest_id: String) -> String:
	return "ch5os_met47_" + quest_id

static func forty_seventh_done_key(quest_id: String) -> String:
	return "ch5os_done47_" + quest_id

static func forty_seventh_quest_of_giver(voice_id: String) -> String:
	for quest_id in FORTY_SEVENTH_QUESTS:
		if FORTY_SEVENTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's forty-sixth errand
## is complete and their testimony has been heard.
static func forty_seventh_state(flags: Dictionary, quest_id: String) -> String:
	if not FORTY_SEVENTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if forty_seventh_done_key(quest_id) in chests:
		return "complete"
	if forty_seventh_ask_key(quest_id) in chests:
		return "ready" if forty_seventh_met_key(quest_id) in chests else "seeking"
	if not FORTY_SEVENTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if forty_sixth_state(flags, str(FORTY_SEVENTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func forty_eighth_ask_key(quest_id: String) -> String:
	return "ch5os_ask48_" + quest_id

static func forty_eighth_met_key(quest_id: String) -> String:
	return "ch5os_met48_" + quest_id

static func forty_eighth_done_key(quest_id: String) -> String:
	return "ch5os_done48_" + quest_id

static func forty_eighth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FORTY_EIGHTH_QUESTS:
		if FORTY_EIGHTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's forty-seventh errand
## is complete and their testimony has been heard.
static func forty_eighth_state(flags: Dictionary, quest_id: String) -> String:
	if not FORTY_EIGHTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if forty_eighth_done_key(quest_id) in chests:
		return "complete"
	if forty_eighth_ask_key(quest_id) in chests:
		return "ready" if forty_eighth_met_key(quest_id) in chests else "seeking"
	if not FORTY_EIGHTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if forty_seventh_state(flags, str(FORTY_EIGHTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func forty_ninth_ask_key(quest_id: String) -> String:
	return "ch5os_ask49_" + quest_id

static func forty_ninth_met_key(quest_id: String) -> String:
	return "ch5os_met49_" + quest_id

static func forty_ninth_done_key(quest_id: String) -> String:
	return "ch5os_done49_" + quest_id

static func forty_ninth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FORTY_NINTH_QUESTS:
		if FORTY_NINTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's forty-eighth errand
## is complete and their testimony has been heard.
static func forty_ninth_state(flags: Dictionary, quest_id: String) -> String:
	if not FORTY_NINTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if forty_ninth_done_key(quest_id) in chests:
		return "complete"
	if forty_ninth_ask_key(quest_id) in chests:
		return "ready" if forty_ninth_met_key(quest_id) in chests else "seeking"
	if not FORTY_NINTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if forty_eighth_state(flags, str(FORTY_NINTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func fiftieth_ask_key(quest_id: String) -> String:
	return "ch5os_ask50_" + quest_id

static func fiftieth_met_key(quest_id: String) -> String:
	return "ch5os_met50_" + quest_id

static func fiftieth_done_key(quest_id: String) -> String:
	return "ch5os_done50_" + quest_id

static func fiftieth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FIFTIETH_QUESTS:
		if FIFTIETH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's forty-ninth errand
## is complete and their testimony has been heard.
static func fiftieth_state(flags: Dictionary, quest_id: String) -> String:
	if not FIFTIETH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if fiftieth_done_key(quest_id) in chests:
		return "complete"
	if fiftieth_ask_key(quest_id) in chests:
		return "ready" if fiftieth_met_key(quest_id) in chests else "seeking"
	if not FIFTIETH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if forty_ninth_state(flags, str(FIFTIETH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func fifty_first_ask_key(quest_id: String) -> String:
	return "ch5os_ask51_" + quest_id

static func fifty_first_met_key(quest_id: String) -> String:
	return "ch5os_met51_" + quest_id

static func fifty_first_done_key(quest_id: String) -> String:
	return "ch5os_done51_" + quest_id

static func fifty_first_quest_of_giver(voice_id: String) -> String:
	for quest_id in FIFTY_FIRST_QUESTS:
		if FIFTY_FIRST_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fiftieth errand
## is complete and their testimony has been heard.
static func fifty_first_state(flags: Dictionary, quest_id: String) -> String:
	if not FIFTY_FIRST_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if fifty_first_done_key(quest_id) in chests:
		return "complete"
	if fifty_first_ask_key(quest_id) in chests:
		return "ready" if fifty_first_met_key(quest_id) in chests else "seeking"
	if not FIFTY_FIRST_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if fiftieth_state(flags, str(FIFTY_FIRST_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func fifty_second_ask_key(quest_id: String) -> String:
	return "ch5os_ask52_" + quest_id

static func fifty_second_met_key(quest_id: String) -> String:
	return "ch5os_met52_" + quest_id

static func fifty_second_done_key(quest_id: String) -> String:
	return "ch5os_done52_" + quest_id

static func fifty_second_quest_of_giver(voice_id: String) -> String:
	for quest_id in FIFTY_SECOND_QUESTS:
		if FIFTY_SECOND_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fifty-first errand
## is complete and their testimony has been heard.
static func fifty_second_state(flags: Dictionary, quest_id: String) -> String:
	if not FIFTY_SECOND_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if fifty_second_done_key(quest_id) in chests:
		return "complete"
	if fifty_second_ask_key(quest_id) in chests:
		return "ready" if fifty_second_met_key(quest_id) in chests else "seeking"
	if not FIFTY_SECOND_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if fifty_first_state(flags, str(FIFTY_SECOND_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func fifty_third_ask_key(quest_id: String) -> String:
	return "ch5os_ask53_" + quest_id

static func fifty_third_met_key(quest_id: String) -> String:
	return "ch5os_met53_" + quest_id

static func fifty_third_done_key(quest_id: String) -> String:
	return "ch5os_done53_" + quest_id

static func fifty_third_quest_of_giver(voice_id: String) -> String:
	for quest_id in FIFTY_THIRD_QUESTS:
		if FIFTY_THIRD_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fifty-second errand
## is complete and their testimony has been heard.
static func fifty_third_state(flags: Dictionary, quest_id: String) -> String:
	if not FIFTY_THIRD_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if fifty_third_done_key(quest_id) in chests:
		return "complete"
	if fifty_third_ask_key(quest_id) in chests:
		return "ready" if fifty_third_met_key(quest_id) in chests else "seeking"
	if not FIFTY_THIRD_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if fifty_second_state(flags, str(FIFTY_THIRD_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func fifty_fourth_ask_key(quest_id: String) -> String:
	return "ch5os_ask54_" + quest_id

static func fifty_fourth_met_key(quest_id: String) -> String:
	return "ch5os_met54_" + quest_id

static func fifty_fourth_done_key(quest_id: String) -> String:
	return "ch5os_done54_" + quest_id

static func fifty_fourth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FIFTY_FOURTH_QUESTS:
		if FIFTY_FOURTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fifty-third errand
## is complete and their testimony has been heard.
static func fifty_fourth_state(flags: Dictionary, quest_id: String) -> String:
	if not FIFTY_FOURTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if fifty_fourth_done_key(quest_id) in chests:
		return "complete"
	if fifty_fourth_ask_key(quest_id) in chests:
		return "ready" if fifty_fourth_met_key(quest_id) in chests else "seeking"
	if not FIFTY_FOURTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if fifty_third_state(flags, str(FIFTY_FOURTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func fifty_fifth_ask_key(quest_id: String) -> String:
	return "ch5os_ask55_" + quest_id

static func fifty_fifth_met_key(quest_id: String) -> String:
	return "ch5os_met55_" + quest_id

static func fifty_fifth_done_key(quest_id: String) -> String:
	return "ch5os_done55_" + quest_id

static func fifty_fifth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FIFTY_FIFTH_QUESTS:
		if FIFTY_FIFTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fifty-fourth errand
## is complete and their testimony has been heard.
static func fifty_fifth_state(flags: Dictionary, quest_id: String) -> String:
	if not FIFTY_FIFTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if fifty_fifth_done_key(quest_id) in chests:
		return "complete"
	if fifty_fifth_ask_key(quest_id) in chests:
		return "ready" if fifty_fifth_met_key(quest_id) in chests else "seeking"
	if not FIFTY_FIFTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if fifty_fourth_state(flags, str(FIFTY_FIFTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"
static func fifty_sixth_ask_key(quest_id: String) -> String:
	return "ch5os_ask56_" + quest_id

static func fifty_sixth_met_key(quest_id: String) -> String:
	return "ch5os_met56_" + quest_id

static func fifty_sixth_done_key(quest_id: String) -> String:
	return "ch5os_done56_" + quest_id

static func fifty_sixth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FIFTY_SIXTH_QUESTS:
		if FIFTY_SIXTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fifty-fifth errand
## is complete and their testimony has been heard.
static func fifty_sixth_state(flags: Dictionary, quest_id: String) -> String:
	if not FIFTY_SIXTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if fifty_sixth_done_key(quest_id) in chests:
		return "complete"
	if fifty_sixth_ask_key(quest_id) in chests:
		return "ready" if fifty_sixth_met_key(quest_id) in chests else "seeking"
	if not FIFTY_SIXTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if fifty_fifth_state(flags, str(FIFTY_SIXTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"
static func fifty_seventh_ask_key(quest_id: String) -> String:
	return "ch5os_ask57_" + quest_id

static func fifty_seventh_met_key(quest_id: String) -> String:
	return "ch5os_met57_" + quest_id

static func fifty_seventh_done_key(quest_id: String) -> String:
	return "ch5os_done57_" + quest_id

static func fifty_seventh_quest_of_giver(voice_id: String) -> String:
	for quest_id in FIFTY_SEVENTH_QUESTS:
		if FIFTY_SEVENTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fifty-sixth errand
## is complete and their testimony has been heard.
static func fifty_seventh_state(flags: Dictionary, quest_id: String) -> String:
	if not FIFTY_SEVENTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if fifty_seventh_done_key(quest_id) in chests:
		return "complete"
	if fifty_seventh_ask_key(quest_id) in chests:
		return "ready" if fifty_seventh_met_key(quest_id) in chests else "seeking"
	if not FIFTY_SEVENTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if fifty_sixth_state(flags, str(FIFTY_SEVENTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func fifty_eighth_ask_key(quest_id: String) -> String:
	return "ch5os_ask58_" + quest_id

static func fifty_eighth_met_key(quest_id: String) -> String:
	return "ch5os_met58_" + quest_id

static func fifty_eighth_done_key(quest_id: String) -> String:
	return "ch5os_done58_" + quest_id

static func fifty_eighth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FIFTY_EIGHTH_QUESTS:
		if FIFTY_EIGHTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fifty-seventh errand
## is complete and their testimony has been heard.
static func fifty_eighth_state(flags: Dictionary, quest_id: String) -> String:
	if not FIFTY_EIGHTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if fifty_eighth_done_key(quest_id) in chests:
		return "complete"
	if fifty_eighth_ask_key(quest_id) in chests:
		return "ready" if fifty_eighth_met_key(quest_id) in chests else "seeking"
	if not FIFTY_EIGHTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if fifty_seventh_state(flags, str(FIFTY_EIGHTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"


static func fifty_ninth_ask_key(quest_id: String) -> String:
	return "ch5os_ask59_" + quest_id

static func fifty_ninth_met_key(quest_id: String) -> String:
	return "ch5os_met59_" + quest_id

static func fifty_ninth_done_key(quest_id: String) -> String:
	return "ch5os_done59_" + quest_id

static func fifty_ninth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FIFTY_NINTH_QUESTS:
		if FIFTY_NINTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fifty-eighth errand
## is complete and their testimony has been heard.
static func fifty_ninth_state(flags: Dictionary, quest_id: String) -> String:
	if not FIFTY_NINTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if fifty_ninth_done_key(quest_id) in chests:
		return "complete"
	if fifty_ninth_ask_key(quest_id) in chests:
		return "ready" if fifty_ninth_met_key(quest_id) in chests else "seeking"
	if not FIFTY_NINTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if fifty_eighth_state(flags, str(FIFTY_NINTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func sixtieth_ask_key(quest_id: String) -> String:
	return "ch5os_ask60_" + quest_id

static func sixtieth_met_key(quest_id: String) -> String:
	return "ch5os_met60_" + quest_id

static func sixtieth_done_key(quest_id: String) -> String:
	return "ch5os_done60_" + quest_id

static func sixtieth_quest_of_giver(voice_id: String) -> String:
	for quest_id in SIXTIETH_QUESTS:
		if SIXTIETH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's fifty-ninth errand
## is complete and their testimony has been heard.
static func sixtieth_state(flags: Dictionary, quest_id: String) -> String:
	if not SIXTIETH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if sixtieth_done_key(quest_id) in chests:
		return "complete"
	if sixtieth_ask_key(quest_id) in chests:
		return "ready" if sixtieth_met_key(quest_id) in chests else "seeking"
	if not SIXTIETH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if fifty_ninth_state(flags, str(SIXTIETH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func sixty_first_ask_key(quest_id: String) -> String:
	return "ch5os_ask61_" + quest_id

static func sixty_first_met_key(quest_id: String) -> String:
	return "ch5os_met61_" + quest_id

static func sixty_first_done_key(quest_id: String) -> String:
	return "ch5os_done61_" + quest_id

static func sixty_first_quest_of_giver(voice_id: String) -> String:
	for quest_id in SIXTY_FIRST_QUESTS:
		if SIXTY_FIRST_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's sixtieth errand
## is complete and their testimony has been heard.
static func sixty_first_state(flags: Dictionary, quest_id: String) -> String:
	if not SIXTY_FIRST_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if sixty_first_done_key(quest_id) in chests:
		return "complete"
	if sixty_first_ask_key(quest_id) in chests:
		return "ready" if sixty_first_met_key(quest_id) in chests else "seeking"
	if not SIXTY_FIRST_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if sixtieth_state(flags, str(SIXTY_FIRST_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func sixty_second_ask_key(quest_id: String) -> String:
	return "ch5os_ask62_" + quest_id

static func sixty_second_met_key(quest_id: String) -> String:
	return "ch5os_met62_" + quest_id

static func sixty_second_done_key(quest_id: String) -> String:
	return "ch5os_done62_" + quest_id

static func sixty_second_quest_of_giver(voice_id: String) -> String:
	for quest_id in SIXTY_SECOND_QUESTS:
		if SIXTY_SECOND_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's sixty-first errand
## is complete and their testimony has been heard.
static func sixty_second_state(flags: Dictionary, quest_id: String) -> String:
	if not SIXTY_SECOND_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if sixty_second_done_key(quest_id) in chests:
		return "complete"
	if sixty_second_ask_key(quest_id) in chests:
		return "ready" if sixty_second_met_key(quest_id) in chests else "seeking"
	if not SIXTY_SECOND_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if sixty_first_state(flags, str(SIXTY_SECOND_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func sixty_third_ask_key(quest_id: String) -> String:
	return "ch5os_ask63_" + quest_id

static func sixty_third_met_key(quest_id: String) -> String:
	return "ch5os_met63_" + quest_id

static func sixty_third_done_key(quest_id: String) -> String:
	return "ch5os_done63_" + quest_id

static func sixty_third_quest_of_giver(voice_id: String) -> String:
	for quest_id in SIXTY_THIRD_QUESTS:
		if SIXTY_THIRD_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's sixty-second errand
## is complete and their testimony has been heard.
static func sixty_third_state(flags: Dictionary, quest_id: String) -> String:
	if not SIXTY_THIRD_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if sixty_third_done_key(quest_id) in chests:
		return "complete"
	if sixty_third_ask_key(quest_id) in chests:
		return "ready" if sixty_third_met_key(quest_id) in chests else "seeking"
	if not SIXTY_THIRD_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if sixty_second_state(flags, str(SIXTY_THIRD_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

## One conversation with a resident. Mutates flags in place
## (testimonies / chests / bag / coins only) and returns
## {line, changed, testimony}, mirroring the Ch IV depth modules.

static func forty_fourth_ask_key(quest_id: String) -> String:
	return "ch5os_ask44_" + quest_id

static func forty_fourth_met_key(quest_id: String) -> String:
	return "ch5os_met44_" + quest_id

static func forty_fourth_done_key(quest_id: String) -> String:
	return "ch5os_done44_" + quest_id

static func forty_fourth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FORTY_FOURTH_QUESTS:
		if FORTY_FOURTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's forty-third errand
## is complete and their testimony has been heard.
static func forty_fourth_state(flags: Dictionary, quest_id: String) -> String:
	if not FORTY_FOURTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if forty_fourth_done_key(quest_id) in chests:
		return "complete"
	if forty_fourth_ask_key(quest_id) in chests:
		return "ready" if forty_fourth_met_key(quest_id) in chests else "seeking"
	if not FORTY_FOURTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if forty_third_state(flags, str(FORTY_FOURTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

static func forty_fifth_ask_key(quest_id: String) -> String:
	return "ch5os_ask45_" + quest_id

static func forty_fifth_met_key(quest_id: String) -> String:
	return "ch5os_met45_" + quest_id

static func forty_fifth_done_key(quest_id: String) -> String:
	return "ch5os_done45_" + quest_id

static func forty_fifth_quest_of_giver(voice_id: String) -> String:
	for quest_id in FORTY_FIFTH_QUESTS:
		if FORTY_FIFTH_QUESTS[quest_id].giver == voice_id:
			return quest_id
	return ""

## Chain-gated: locked until the giver's forty-fourth errand
## is complete and their testimony has been heard.
static func forty_fifth_state(flags: Dictionary, quest_id: String) -> String:
	if not FORTY_FIFTH_QUESTS.has(quest_id):
		return ""
	var chests: Array = flags.get("chests", [])
	if forty_fifth_done_key(quest_id) in chests:
		return "complete"
	if forty_fifth_ask_key(quest_id) in chests:
		return "ready" if forty_fifth_met_key(quest_id) in chests else "seeking"
	if not FORTY_FIFTH_QUESTS[quest_id].giver in flags.get("testimonies", []):
		return "locked"
	if forty_fourth_state(flags, str(FORTY_FIFTH_QUESTS[quest_id].after)) != "complete":
		return "locked"
	return "offer"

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
	for quest_id in TWENTIETH_QUESTS:
		if TWENTIETH_QUESTS[quest_id].target != voice_id:
			continue
		if twentieth_state(flags, quest_id) == "seeking":
			flags.chests.append(twentieth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(TWENTIETH_QUESTS[quest_id].target_line))
	for quest_id in TWENTY_FIRST_QUESTS:
		if TWENTY_FIRST_QUESTS[quest_id].target != voice_id:
			continue
		if twenty_first_state(flags, quest_id) == "seeking":
			flags.chests.append(twenty_first_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(TWENTY_FIRST_QUESTS[quest_id].target_line))
	for quest_id in TWENTY_SECOND_QUESTS:
		if TWENTY_SECOND_QUESTS[quest_id].target != voice_id:
			continue
		if twenty_second_state(flags, quest_id) == "seeking":
			flags.chests.append(twenty_second_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(TWENTY_SECOND_QUESTS[quest_id].target_line))
	for quest_id in TWENTY_THIRD_QUESTS:
		if TWENTY_THIRD_QUESTS[quest_id].target != voice_id:
			continue
		if twenty_third_state(flags, quest_id) == "seeking":
			flags.chests.append(twenty_third_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(TWENTY_THIRD_QUESTS[quest_id].target_line))
	for quest_id in TWENTY_FOURTH_QUESTS:
		if TWENTY_FOURTH_QUESTS[quest_id].target != voice_id:
			continue
		if twenty_fourth_state(flags, quest_id) == "seeking":
			flags.chests.append(twenty_fourth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(TWENTY_FOURTH_QUESTS[quest_id].target_line))
	for quest_id in TWENTY_FIFTH_QUESTS:
		if TWENTY_FIFTH_QUESTS[quest_id].target != voice_id:
			continue
		if twenty_fifth_state(flags, quest_id) == "seeking":
			flags.chests.append(twenty_fifth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(TWENTY_FIFTH_QUESTS[quest_id].target_line))
	for quest_id in TWENTY_SIXTH_QUESTS:
		if TWENTY_SIXTH_QUESTS[quest_id].target != voice_id:
			continue
		if twenty_sixth_state(flags, quest_id) == "seeking":
			flags.chests.append(twenty_sixth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(TWENTY_SIXTH_QUESTS[quest_id].target_line))
	for quest_id in TWENTY_SEVENTH_QUESTS:
		if TWENTY_SEVENTH_QUESTS[quest_id].target != voice_id:
			continue
		if twenty_seventh_state(flags, quest_id) == "seeking":
			flags.chests.append(twenty_seventh_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(TWENTY_SEVENTH_QUESTS[quest_id].target_line))
	for quest_id in TWENTY_EIGHTH_QUESTS:
		if TWENTY_EIGHTH_QUESTS[quest_id].target != voice_id:
			continue
		if twenty_eighth_state(flags, quest_id) == "seeking":
			flags.chests.append(twenty_eighth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(TWENTY_EIGHTH_QUESTS[quest_id].target_line))
	for quest_id in TWENTY_NINTH_QUESTS:
		if TWENTY_NINTH_QUESTS[quest_id].target != voice_id:
			continue
		if twenty_ninth_state(flags, quest_id) == "seeking":
			flags.chests.append(twenty_ninth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(TWENTY_NINTH_QUESTS[quest_id].target_line))
	for quest_id in THIRTIETH_QUESTS:
		if THIRTIETH_QUESTS[quest_id].target != voice_id:
			continue
		if thirtieth_state(flags, quest_id) == "seeking":
			flags.chests.append(thirtieth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(THIRTIETH_QUESTS[quest_id].target_line))
	for quest_id in THIRTY_FIRST_QUESTS:
		if THIRTY_FIRST_QUESTS[quest_id].target != voice_id:
			continue
		if thirty_first_state(flags, quest_id) == "seeking":
			flags.chests.append(thirty_first_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(THIRTY_FIRST_QUESTS[quest_id].target_line))
	for quest_id in THIRTY_SECOND_QUESTS:
		if THIRTY_SECOND_QUESTS[quest_id].target != voice_id:
			continue
		if thirty_second_state(flags, quest_id) == "seeking":
			flags.chests.append(thirty_second_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(THIRTY_SECOND_QUESTS[quest_id].target_line))
	for quest_id in THIRTY_THIRD_QUESTS:
		if THIRTY_THIRD_QUESTS[quest_id].target != voice_id:
			continue
		if thirty_third_state(flags, quest_id) == "seeking":
			flags.chests.append(thirty_third_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(THIRTY_THIRD_QUESTS[quest_id].target_line))
	for quest_id in THIRTY_FOURTH_QUESTS:
		if THIRTY_FOURTH_QUESTS[quest_id].target != voice_id:
			continue
		if thirty_fourth_state(flags, quest_id) == "seeking":
			flags.chests.append(thirty_fourth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(THIRTY_FOURTH_QUESTS[quest_id].target_line))
	for quest_id in THIRTY_FIFTH_QUESTS:
		if THIRTY_FIFTH_QUESTS[quest_id].target != voice_id:
			continue
		if thirty_fifth_state(flags, quest_id) == "seeking":
			flags.chests.append(thirty_fifth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(THIRTY_FIFTH_QUESTS[quest_id].target_line))
	for quest_id in THIRTY_SIXTH_QUESTS:
		if THIRTY_SIXTH_QUESTS[quest_id].target != voice_id:
			continue
		if thirty_sixth_state(flags, quest_id) == "seeking":
			flags.chests.append(thirty_sixth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(THIRTY_SIXTH_QUESTS[quest_id].target_line))
	for quest_id in THIRTY_SEVENTH_QUESTS:
		if THIRTY_SEVENTH_QUESTS[quest_id].target != voice_id:
			continue
		if thirty_seventh_state(flags, quest_id) == "seeking":
			flags.chests.append(thirty_seventh_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(THIRTY_SEVENTH_QUESTS[quest_id].target_line))
	for quest_id in THIRTY_EIGHTH_QUESTS:
		if THIRTY_EIGHTH_QUESTS[quest_id].target != voice_id:
			continue
		if thirty_eighth_state(flags, quest_id) == "seeking":
			flags.chests.append(thirty_eighth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(THIRTY_EIGHTH_QUESTS[quest_id].target_line))
	for quest_id in THIRTY_NINTH_QUESTS:
		if THIRTY_NINTH_QUESTS[quest_id].target != voice_id:
			continue
		if thirty_ninth_state(flags, quest_id) == "seeking":
			flags.chests.append(thirty_ninth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(THIRTY_NINTH_QUESTS[quest_id].target_line))
	for quest_id in FORTIETH_QUESTS:
		if FORTIETH_QUESTS[quest_id].target != voice_id:
			continue
		if fortieth_state(flags, quest_id) == "seeking":
			flags.chests.append(fortieth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FORTIETH_QUESTS[quest_id].target_line))
	for quest_id in FORTY_FIRST_QUESTS:
		if FORTY_FIRST_QUESTS[quest_id].target != voice_id:
			continue
		if forty_first_state(flags, quest_id) == "seeking":
			flags.chests.append(forty_first_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FORTY_FIRST_QUESTS[quest_id].target_line))
	for quest_id in FORTY_SECOND_QUESTS:
		if FORTY_SECOND_QUESTS[quest_id].target != voice_id:
			continue
		if forty_second_state(flags, quest_id) == "seeking":
			flags.chests.append(forty_second_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FORTY_SECOND_QUESTS[quest_id].target_line))
	for quest_id in FORTY_THIRD_QUESTS:
		if FORTY_THIRD_QUESTS[quest_id].target != voice_id:
			continue
		if forty_third_state(flags, quest_id) == "seeking":
			flags.chests.append(forty_third_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FORTY_THIRD_QUESTS[quest_id].target_line))
	for quest_id in FORTY_FOURTH_QUESTS:
		if FORTY_FOURTH_QUESTS[quest_id].target != voice_id:
			continue
		if forty_fourth_state(flags, quest_id) == "seeking":
			flags.chests.append(forty_fourth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FORTY_FOURTH_QUESTS[quest_id].target_line))
	for quest_id in FORTY_FIFTH_QUESTS:
		if FORTY_FIFTH_QUESTS[quest_id].target != voice_id:
			continue
		if forty_fifth_state(flags, quest_id) == "seeking":
			flags.chests.append(forty_fifth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FORTY_FIFTH_QUESTS[quest_id].target_line))
	for quest_id in FORTY_SIXTH_QUESTS:
		if FORTY_SIXTH_QUESTS[quest_id].target != voice_id:
			continue
		if forty_sixth_state(flags, quest_id) == "seeking":
			flags.chests.append(forty_sixth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FORTY_SIXTH_QUESTS[quest_id].target_line))
	for quest_id in FORTY_SEVENTH_QUESTS:
		if FORTY_SEVENTH_QUESTS[quest_id].target != voice_id:
			continue
		if forty_seventh_state(flags, quest_id) == "seeking":
			flags.chests.append(forty_seventh_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FORTY_SEVENTH_QUESTS[quest_id].target_line))
	for quest_id in FORTY_EIGHTH_QUESTS:
		if FORTY_EIGHTH_QUESTS[quest_id].target != voice_id:
			continue
		if forty_eighth_state(flags, quest_id) == "seeking":
			flags.chests.append(forty_eighth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FORTY_EIGHTH_QUESTS[quest_id].target_line))
	for quest_id in FORTY_NINTH_QUESTS:
		if FORTY_NINTH_QUESTS[quest_id].target != voice_id:
			continue
		if forty_ninth_state(flags, quest_id) == "seeking":
			flags.chests.append(forty_ninth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FORTY_NINTH_QUESTS[quest_id].target_line))
	for quest_id in FIFTIETH_QUESTS:
		if FIFTIETH_QUESTS[quest_id].target != voice_id:
			continue
		if fiftieth_state(flags, quest_id) == "seeking":
			flags.chests.append(fiftieth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FIFTIETH_QUESTS[quest_id].target_line))
	for quest_id in FIFTY_FIRST_QUESTS:
		if FIFTY_FIRST_QUESTS[quest_id].target != voice_id:
			continue
		if fifty_first_state(flags, quest_id) == "seeking":
			flags.chests.append(fifty_first_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FIFTY_FIRST_QUESTS[quest_id].target_line))
	for quest_id in FIFTY_SECOND_QUESTS:
		if FIFTY_SECOND_QUESTS[quest_id].target != voice_id:
			continue
		if fifty_second_state(flags, quest_id) == "seeking":
			flags.chests.append(fifty_second_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FIFTY_SECOND_QUESTS[quest_id].target_line))
	for quest_id in FIFTY_THIRD_QUESTS:
		if FIFTY_THIRD_QUESTS[quest_id].target != voice_id:
			continue
		if fifty_third_state(flags, quest_id) == "seeking":
			flags.chests.append(fifty_third_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FIFTY_THIRD_QUESTS[quest_id].target_line))
	for quest_id in FIFTY_FOURTH_QUESTS:
		if FIFTY_FOURTH_QUESTS[quest_id].target != voice_id:
			continue
		if fifty_fourth_state(flags, quest_id) == "seeking":
			flags.chests.append(fifty_fourth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FIFTY_FOURTH_QUESTS[quest_id].target_line))
	for quest_id in FIFTY_FIFTH_QUESTS:
		if FIFTY_FIFTH_QUESTS[quest_id].target != voice_id:
			continue
		if fifty_fifth_state(flags, quest_id) == "seeking":
			flags.chests.append(fifty_fifth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FIFTY_FIFTH_QUESTS[quest_id].target_line))
	for quest_id in FIFTY_SIXTH_QUESTS:
		if FIFTY_SIXTH_QUESTS[quest_id].target != voice_id:
			continue
		if fifty_sixth_state(flags, quest_id) == "seeking":
			flags.chests.append(fifty_sixth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FIFTY_SIXTH_QUESTS[quest_id].target_line))
	for quest_id in FIFTY_SEVENTH_QUESTS:
		if FIFTY_SEVENTH_QUESTS[quest_id].target != voice_id:
			continue
		if fifty_seventh_state(flags, quest_id) == "seeking":
			flags.chests.append(fifty_seventh_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FIFTY_SEVENTH_QUESTS[quest_id].target_line))
	for quest_id in FIFTY_EIGHTH_QUESTS:
		if FIFTY_EIGHTH_QUESTS[quest_id].target != voice_id:
			continue
		if fifty_eighth_state(flags, quest_id) == "seeking":
			flags.chests.append(fifty_eighth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FIFTY_EIGHTH_QUESTS[quest_id].target_line))
	for quest_id in FIFTY_NINTH_QUESTS:
		if FIFTY_NINTH_QUESTS[quest_id].target != voice_id:
			continue
		if fifty_ninth_state(flags, quest_id) == "seeking":
			flags.chests.append(fifty_ninth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(FIFTY_NINTH_QUESTS[quest_id].target_line))
	for quest_id in SIXTIETH_QUESTS:
		if SIXTIETH_QUESTS[quest_id].target != voice_id:
			continue
		if sixtieth_state(flags, quest_id) == "seeking":
			flags.chests.append(sixtieth_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(SIXTIETH_QUESTS[quest_id].target_line))
	for quest_id in SIXTY_FIRST_QUESTS:
		if SIXTY_FIRST_QUESTS[quest_id].target != voice_id:
			continue
		if sixty_first_state(flags, quest_id) == "seeking":
			flags.chests.append(sixty_first_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(SIXTY_FIRST_QUESTS[quest_id].target_line))
	for quest_id in SIXTY_SECOND_QUESTS:
		if SIXTY_SECOND_QUESTS[quest_id].target != voice_id:
			continue
		if sixty_second_state(flags, quest_id) == "seeking":
			flags.chests.append(sixty_second_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(SIXTY_SECOND_QUESTS[quest_id].target_line))
	for quest_id in SIXTY_THIRD_QUESTS:
		if SIXTY_THIRD_QUESTS[quest_id].target != voice_id:
			continue
		if sixty_third_state(flags, quest_id) == "seeking":
			flags.chests.append(sixty_third_met_key(quest_id))
			result.changed = true
			met_any = true
			lines.append(str(SIXTY_THIRD_QUESTS[quest_id].target_line))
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
				var second_was_complete := second_state(flags, second_id) == "complete"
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
				# Third ask opens on a later talk, not the
				# second-completing one; once the second is done
				# the third ask's line carries the conversation.
				if second_was_complete:
					var third_id := third_quest_of_giver(voice_id)
					if third_id != "":
						var third: Dictionary = THIRD_QUESTS[third_id]
						var third_was_complete := third_state(flags, third_id) == "complete"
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
						# Fourth ask opens on a later talk, not the
						# third-completing one; once the third is done
						# the fourth ask's line carries the conversation.
						if third_was_complete:
							var fourth_id := fourth_quest_of_giver(voice_id)
							if fourth_id != "":
								var fourth: Dictionary = FOURTH_QUESTS[fourth_id]
								var fourth_was_complete := fourth_state(flags, fourth_id) == "complete"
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
								# Fifth ask opens on a later talk, not the
								# fourth-completing one; once the fourth is done
								# the fifth ask's line carries the conversation.
								if fourth_was_complete:
									var fifth_id := fifth_quest_of_giver(voice_id)
									if fifth_id != "":
										var fifth: Dictionary = FIFTH_QUESTS[fifth_id]
										var fifth_was_complete := fifth_state(flags, fifth_id) == "complete"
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
												# Sixth ask opens on a later talk, not the
												# fifth-completing one.
												if fifth_was_complete:
													var sixth_id := sixth_quest_of_giver(voice_id)
													if sixth_id != "":
														var sixth: Dictionary = SIXTH_QUESTS[sixth_id]
														var sixth_was_complete := sixth_state(flags, sixth_id) == "complete"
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
																# Seventh ask opens on a later talk, not the
																# sixth-completing one.
																if sixth_was_complete:
																	var seventh_id := seventh_quest_of_giver(voice_id)
																	if seventh_id != "":
																		var seventh: Dictionary = SEVENTH_QUESTS[seventh_id]
																		var seventh_was_complete := seventh_state(flags, seventh_id) == "complete"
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
																				# Eighth ask opens on a later talk, not the
																				# seventh-completing one.
																				if seventh_was_complete:
																					var eighth_id := eighth_quest_of_giver(voice_id)
																					if eighth_id != "":
																						var eighth: Dictionary = EIGHTH_QUESTS[eighth_id]
																						var eighth_was_complete := eighth_state(flags, eighth_id) == "complete"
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
																								# Ninth ask opens on a later talk, not the
																								# eighth-completing one.
																								if eighth_was_complete:
																									var ninth_id := ninth_quest_of_giver(voice_id)
																									if ninth_id != "":
																										var ninth: Dictionary = NINTH_QUESTS[ninth_id]
																										var ninth_was_complete := ninth_state(flags, ninth_id) == "complete"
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
																												# Tenth ask opens on a later talk, not the
																												# ninth-completing one.
																												if ninth_was_complete:
																													var tenth_id := tenth_quest_of_giver(voice_id)
																													if tenth_id != "":
																														var tenth: Dictionary = TENTH_QUESTS[tenth_id]
																														var tenth_was_complete := tenth_state(flags, tenth_id) == "complete"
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
																																# Eleventh ask opens on a later talk, not the
																																# tenth-completing one.
																																if tenth_was_complete:
																																	var eleventh_id := eleventh_quest_of_giver(voice_id)
																																	if eleventh_id != "":
																																		var eleventh: Dictionary = ELEVENTH_QUESTS[eleventh_id]
																																		var eleventh_was_complete := eleventh_state(flags, eleventh_id) == "complete"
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
																																				# Twelfth ask opens on a later talk, not the
																																				# eleventh-completing one.
																																				if eleventh_was_complete:
																																					var twelfth_id := twelfth_quest_of_giver(voice_id)
																																					if twelfth_id != "":
																																						var twelfth: Dictionary = TWELFTH_QUESTS[twelfth_id]
																																						var twelfth_was_complete := twelfth_state(flags, twelfth_id) == "complete"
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
																																								# Thirteenth ask opens on a later talk, not the
																																								# twelfth-completing one.
																																								if twelfth_was_complete:
																																									var thirteenth_id := thirteenth_quest_of_giver(voice_id)
																																									if thirteenth_id != "":
																																										var thirteenth: Dictionary = THIRTEENTH_QUESTS[thirteenth_id]
																																										var thirteenth_was_complete := thirteenth_state(flags, thirteenth_id) == "complete"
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
																																												# Fourteenth ask opens on a later talk, not the
																																												# thirteenth-completing one.
																																												if thirteenth_was_complete:
																																													var fourteenth_id := fourteenth_quest_of_giver(voice_id)
																																													if fourteenth_id != "":
																																														var fourteenth: Dictionary = FOURTEENTH_QUESTS[fourteenth_id]
																																														var fourteenth_was_complete := fourteenth_state(flags, fourteenth_id) == "complete"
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
																																																# Fifteenth ask opens on a later talk, not the
																																																# fourteenth-completing one.
																																																if fourteenth_was_complete:
																																																	var fifteenth_id := fifteenth_quest_of_giver(voice_id)
																																																	if fifteenth_id != "":
																																																		var fifteenth: Dictionary = FIFTEENTH_QUESTS[fifteenth_id]
																																																		var fifteenth_was_complete := fifteenth_state(flags, fifteenth_id) == "complete"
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
																																																				# Sixteenth ask opens on a later talk, not the
																																																				# fifteenth-completing one.
																																																				if fifteenth_was_complete:
																																																					var sixteenth_id := sixteenth_quest_of_giver(voice_id)
																																																					if sixteenth_id != "":
																																																						var sixteenth: Dictionary = SIXTEENTH_QUESTS[sixteenth_id]
																																																						var sixteenth_was_complete := sixteenth_state(flags, sixteenth_id) == "complete"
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
																																																								# Seventeenth ask opens on a later talk, not the
																																																								# sixteenth-completing one.
																																																								if sixteenth_was_complete:
																																																									var seventeenth_id := seventeenth_quest_of_giver(voice_id)
																																																									if seventeenth_id != "":
																																																										var seventeenth: Dictionary = SEVENTEENTH_QUESTS[seventeenth_id]
																																																										var seventeenth_was_complete := seventeenth_state(flags, seventeenth_id) == "complete"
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
																																																												# Eighteenth ask opens on a later talk, not the
																																																												# seventeenth-completing one.
																																																												if seventeenth_was_complete:
																																																													var eighteenth_id := eighteenth_quest_of_giver(voice_id)
																																																													if eighteenth_id != "":
																																																														var eighteenth: Dictionary = EIGHTEENTH_QUESTS[eighteenth_id]
																																																														var eighteenth_was_complete := eighteenth_state(flags, eighteenth_id) == "complete"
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
																																																																# Nineteenth ask opens on a later talk, not the
																																																																# eighteenth-completing one.
																																																																if eighteenth_was_complete:
																																																																	var nineteenth_id := nineteenth_quest_of_giver(voice_id)
																																																																	if nineteenth_id != "":
																																																																		var nineteenth: Dictionary = NINETEENTH_QUESTS[nineteenth_id]
																																																																		var nineteenth_was_complete := nineteenth_state(flags, nineteenth_id) == "complete"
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
																																																																				# Twentieth ask opens on a later talk, not the
																																																																				# nineteenth-completing one.
																																																																				if nineteenth_was_complete:
																																																																					var twentieth_id := twentieth_quest_of_giver(voice_id)
																																																																					if twentieth_id != "":
																																																																						var twentieth: Dictionary = TWENTIETH_QUESTS[twentieth_id]
																																																																						var twentieth_was_complete := twentieth_state(flags, twentieth_id) == "complete"
																																																																						match twentieth_state(flags, twentieth_id):
																																																																							"offer":
																																																																								flags.chests.append(twentieth_ask_key(twentieth_id))
																																																																								result.changed = true
																																																																								lines.append("%s — %s" % [str(twentieth.name), str(twentieth.ask)])
																																																																							"seeking":
																																																																								lines.append(str(twentieth.remind))
																																																																							"ready":
																																																																								flags.chests.append(twentieth_done_key(twentieth_id))
																																																																								Items.add(flags, str(twentieth.material), int(twentieth.count))
																																																																								flags.coins = int(flags.get("coins", 0)) + int(twentieth.coins)
																																																																								result.changed = true
																																																																								lines.append("%s (+%d %s, +%d Chimes)" % [str(twentieth.done),
																																																																									int(twentieth.count), str(Items.ITEMS[twentieth.material].name),
																																																																									int(twentieth.coins)])
																																																																							"complete":
																																																																								# Twenty-first ask opens on a later talk, not the
																																																																								# twentieth-completing one.
																																																																								if twentieth_was_complete:
																																																																									var twenty_first_id := twenty_first_quest_of_giver(voice_id)
																																																																									if twenty_first_id != "":
																																																																										var twenty_first: Dictionary = TWENTY_FIRST_QUESTS[twenty_first_id]
																																																																										var twenty_first_was_complete := twenty_first_state(flags, twenty_first_id) == "complete"
																																																																										match twenty_first_state(flags, twenty_first_id):
																																																																											"offer":
																																																																												flags.chests.append(twenty_first_ask_key(twenty_first_id))
																																																																												result.changed = true
																																																																												lines.append("%s — %s" % [str(twenty_first.name), str(twenty_first.ask)])
																																																																											"seeking":
																																																																												lines.append(str(twenty_first.remind))
																																																																											"ready":
																																																																												flags.chests.append(twenty_first_done_key(twenty_first_id))
																																																																												Items.add(flags, str(twenty_first.material), int(twenty_first.count))
																																																																												flags.coins = int(flags.get("coins", 0)) + int(twenty_first.coins)
																																																																												result.changed = true
																																																																												lines.append("%s (+%d %s, +%d Chimes)" % [str(twenty_first.done),
																																																																													int(twenty_first.count), str(Items.ITEMS[twenty_first.material].name),
																																																																													int(twenty_first.coins)])
																																																																											"complete":
																																																																												# Twenty-second ask opens on a later talk, not the
																																																																												# twenty-first-completing one.
																																																																												if twenty_first_was_complete:
																																																																													var twenty_second_id := twenty_second_quest_of_giver(voice_id)
																																																																													if twenty_second_id != "":
																																																																														var twenty_second: Dictionary = TWENTY_SECOND_QUESTS[twenty_second_id]
																																																																														var twenty_second_was_complete := twenty_second_state(flags, twenty_second_id) == "complete"
																																																																														match twenty_second_state(flags, twenty_second_id):
																																																																															"offer":
																																																																																flags.chests.append(twenty_second_ask_key(twenty_second_id))
																																																																																result.changed = true
																																																																																lines.append("%s — %s" % [str(twenty_second.name), str(twenty_second.ask)])
																																																																															"seeking":
																																																																																lines.append(str(twenty_second.remind))
																																																																															"ready":
																																																																																flags.chests.append(twenty_second_done_key(twenty_second_id))
																																																																																Items.add(flags, str(twenty_second.material), int(twenty_second.count))
																																																																																flags.coins = int(flags.get("coins", 0)) + int(twenty_second.coins)
																																																																																result.changed = true
																																																																																lines.append("%s (+%d %s, +%d Chimes)" % [str(twenty_second.done),
																																																																																	int(twenty_second.count), str(Items.ITEMS[twenty_second.material].name),
																																																																																	int(twenty_second.coins)])
																																																																															"complete":
																																																																																# Twenty-third ask opens on a later talk, not the
																																																																																# twenty-second-completing one.
																																																																																if twenty_second_was_complete:
																																																																																	var twenty_third_id := twenty_third_quest_of_giver(voice_id)
																																																																																	if twenty_third_id != "":
																																																																																		var twenty_third: Dictionary = TWENTY_THIRD_QUESTS[twenty_third_id]
																																																																																		var twenty_third_was_complete := twenty_third_state(flags, twenty_third_id) == "complete"
																																																																																		match twenty_third_state(flags, twenty_third_id):
																																																																																			"offer":
																																																																																				flags.chests.append(twenty_third_ask_key(twenty_third_id))
																																																																																				result.changed = true
																																																																																				lines.append("%s — %s" % [str(twenty_third.name), str(twenty_third.ask)])
																																																																																			"seeking":
																																																																																				lines.append(str(twenty_third.remind))
																																																																																			"ready":
																																																																																				flags.chests.append(twenty_third_done_key(twenty_third_id))
																																																																																				Items.add(flags, str(twenty_third.material), int(twenty_third.count))
																																																																																				flags.coins = int(flags.get("coins", 0)) + int(twenty_third.coins)
																																																																																				result.changed = true
																																																																																				lines.append("%s (+%d %s, +%d Chimes)" % [str(twenty_third.done),
																																																																																					int(twenty_third.count), str(Items.ITEMS[twenty_third.material].name),
																																																																																					int(twenty_third.coins)])
																																																																																			"complete":
																																																																																				# Twenty-fourth ask opens on a later talk, not the
																																																																																				# twenty-third-completing one.
																																																																																				if twenty_third_was_complete:
																																																																																					var twenty_fourth_id := twenty_fourth_quest_of_giver(voice_id)
																																																																																					if twenty_fourth_id != "":
																																																																																						var twenty_fourth: Dictionary = TWENTY_FOURTH_QUESTS[twenty_fourth_id]
																																																																																						var twenty_fourth_was_complete := twenty_fourth_state(flags, twenty_fourth_id) == "complete"
																																																																																						match twenty_fourth_state(flags, twenty_fourth_id):
																																																																																							"offer":
																																																																																								flags.chests.append(twenty_fourth_ask_key(twenty_fourth_id))
																																																																																								result.changed = true
																																																																																								lines.append("%s — %s" % [str(twenty_fourth.name), str(twenty_fourth.ask)])
																																																																																							"seeking":
																																																																																								lines.append(str(twenty_fourth.remind))
																																																																																							"ready":
																																																																																								flags.chests.append(twenty_fourth_done_key(twenty_fourth_id))
																																																																																								Items.add(flags, str(twenty_fourth.material), int(twenty_fourth.count))
																																																																																								flags.coins = int(flags.get("coins", 0)) + int(twenty_fourth.coins)
																																																																																								result.changed = true
																																																																																								lines.append("%s (+%d %s, +%d Chimes)" % [str(twenty_fourth.done),
																																																																																									int(twenty_fourth.count), str(Items.ITEMS[twenty_fourth.material].name),
																																																																																									int(twenty_fourth.coins)])
																																																																																							"complete":
																																																																																								# Twenty-fifth ask opens on a later talk, not the
																																																																																								# twenty-fourth-completing one.
																																																																																								if twenty_fourth_was_complete:
																																																																																									var twenty_fifth_id := twenty_fifth_quest_of_giver(voice_id)
																																																																																									if twenty_fifth_id != "":
																																																																																										var twenty_fifth: Dictionary = TWENTY_FIFTH_QUESTS[twenty_fifth_id]
																																																																																										var twenty_fifth_was_complete := twenty_fifth_state(flags, twenty_fifth_id) == "complete"
																																																																																										match twenty_fifth_state(flags, twenty_fifth_id):
																																																																																											"offer":
																																																																																												flags.chests.append(twenty_fifth_ask_key(twenty_fifth_id))
																																																																																												result.changed = true
																																																																																												lines.append("%s — %s" % [str(twenty_fifth.name), str(twenty_fifth.ask)])
																																																																																											"seeking":
																																																																																												lines.append(str(twenty_fifth.remind))
																																																																																											"ready":
																																																																																												flags.chests.append(twenty_fifth_done_key(twenty_fifth_id))
																																																																																												Items.add(flags, str(twenty_fifth.material), int(twenty_fifth.count))
																																																																																												flags.coins = int(flags.get("coins", 0)) + int(twenty_fifth.coins)
																																																																																												result.changed = true
																																																																																												lines.append("%s (+%d %s, +%d Chimes)" % [str(twenty_fifth.done),
																																																																																													int(twenty_fifth.count), str(Items.ITEMS[twenty_fifth.material].name),
																																																																																													int(twenty_fifth.coins)])
																																																																																											"complete":
																																																																																												# Twenty-sixth ask opens on a later talk, not the
																																																																																												# twenty-fifth-completing one.
																																																																																												if twenty_fifth_was_complete:
																																																																																													var twenty_sixth_id := twenty_sixth_quest_of_giver(voice_id)
																																																																																													if twenty_sixth_id != "":
																																																																																														var twenty_sixth: Dictionary = TWENTY_SIXTH_QUESTS[twenty_sixth_id]
																																																																																														var twenty_sixth_was_complete := twenty_sixth_state(flags, twenty_sixth_id) == "complete"
																																																																																														match twenty_sixth_state(flags, twenty_sixth_id):
																																																																																															"offer":
																																																																																																flags.chests.append(twenty_sixth_ask_key(twenty_sixth_id))
																																																																																																result.changed = true
																																																																																																lines.append("%s — %s" % [str(twenty_sixth.name), str(twenty_sixth.ask)])
																																																																																															"seeking":
																																																																																																lines.append(str(twenty_sixth.remind))
																																																																																															"ready":
																																																																																																flags.chests.append(twenty_sixth_done_key(twenty_sixth_id))
																																																																																																Items.add(flags, str(twenty_sixth.material), int(twenty_sixth.count))
																																																																																																flags.coins = int(flags.get("coins", 0)) + int(twenty_sixth.coins)
																																																																																																result.changed = true
																																																																																																lines.append("%s (+%d %s, +%d Chimes)" % [str(twenty_sixth.done),
																																																																																																	int(twenty_sixth.count), str(Items.ITEMS[twenty_sixth.material].name),
																																																																																																	int(twenty_sixth.coins)])
																																																																																															"complete":
																																																																																																# Twenty-seventh ask opens on a later talk, not the
																																																																																																# twenty-sixth-completing one.
																																																																																																if twenty_sixth_was_complete:
																																																																																																	var twenty_seventh_id := twenty_seventh_quest_of_giver(voice_id)
																																																																																																	if twenty_seventh_id != "":
																																																																																																		var twenty_seventh: Dictionary = TWENTY_SEVENTH_QUESTS[twenty_seventh_id]
																																																																																																		var twenty_seventh_was_complete := twenty_seventh_state(flags, twenty_seventh_id) == "complete"
																																																																																																		match twenty_seventh_state(flags, twenty_seventh_id):
																																																																																																			"offer":
																																																																																																				flags.chests.append(twenty_seventh_ask_key(twenty_seventh_id))
																																																																																																				result.changed = true
																																																																																																				lines.append("%s — %s" % [str(twenty_seventh.name), str(twenty_seventh.ask)])
																																																																																																			"seeking":
																																																																																																				lines.append(str(twenty_seventh.remind))
																																																																																																			"ready":
																																																																																																				flags.chests.append(twenty_seventh_done_key(twenty_seventh_id))
																																																																																																				Items.add(flags, str(twenty_seventh.material), int(twenty_seventh.count))
																																																																																																				flags.coins = int(flags.get("coins", 0)) + int(twenty_seventh.coins)
																																																																																																				result.changed = true
																																																																																																				lines.append("%s (+%d %s, +%d Chimes)" % [str(twenty_seventh.done),
																																																																																																					int(twenty_seventh.count), str(Items.ITEMS[twenty_seventh.material].name),
																																																																																																					int(twenty_seventh.coins)])
																																																																																																			"complete":
																																																																																																				# Twenty-eighth ask opens on a later talk, not the
																																																																																																				# twenty-seventh-completing one.
																																																																																																				if twenty_seventh_was_complete:
																																																																																																					var twenty_eighth_id := twenty_eighth_quest_of_giver(voice_id)
																																																																																																					if twenty_eighth_id != "":
																																																																																																						var twenty_eighth: Dictionary = TWENTY_EIGHTH_QUESTS[twenty_eighth_id]
																																																																																																						var twenty_eighth_was_complete := twenty_eighth_state(flags, twenty_eighth_id) == "complete"
																																																																																																						match twenty_eighth_state(flags, twenty_eighth_id):
																																																																																																							"offer":
																																																																																																								flags.chests.append(twenty_eighth_ask_key(twenty_eighth_id))
																																																																																																								result.changed = true
																																																																																																								lines.append("%s — %s" % [str(twenty_eighth.name), str(twenty_eighth.ask)])
																																																																																																							"seeking":
																																																																																																								lines.append(str(twenty_eighth.remind))
																																																																																																							"ready":
																																																																																																								flags.chests.append(twenty_eighth_done_key(twenty_eighth_id))
																																																																																																								Items.add(flags, str(twenty_eighth.material), int(twenty_eighth.count))
																																																																																																								flags.coins = int(flags.get("coins", 0)) + int(twenty_eighth.coins)
																																																																																																								result.changed = true
																																																																																																								lines.append("%s (+%d %s, +%d Chimes)" % [str(twenty_eighth.done),
																																																																																																									int(twenty_eighth.count), str(Items.ITEMS[twenty_eighth.material].name),
																																																																																																									int(twenty_eighth.coins)])
																																																																																																							"complete":
																																																																																																								# Twenty-ninth ask opens on a later talk, not the
																																																																																																								# twenty-eighth-completing one.
																																																																																																								if twenty_eighth_was_complete:
																																																																																																									var twenty_ninth_id := twenty_ninth_quest_of_giver(voice_id)
																																																																																																									if twenty_ninth_id != "":
																																																																																																										var twenty_ninth: Dictionary = TWENTY_NINTH_QUESTS[twenty_ninth_id]
																																																																																																										var twenty_ninth_was_complete := twenty_ninth_state(flags, twenty_ninth_id) == "complete"
																																																																																																										match twenty_ninth_state(flags, twenty_ninth_id):
																																																																																																											"offer":
																																																																																																												flags.chests.append(twenty_ninth_ask_key(twenty_ninth_id))
																																																																																																												result.changed = true
																																																																																																												lines.append("%s — %s" % [str(twenty_ninth.name), str(twenty_ninth.ask)])
																																																																																																											"seeking":
																																																																																																												lines.append(str(twenty_ninth.remind))
																																																																																																											"ready":
																																																																																																												flags.chests.append(twenty_ninth_done_key(twenty_ninth_id))
																																																																																																												Items.add(flags, str(twenty_ninth.material), int(twenty_ninth.count))
																																																																																																												flags.coins = int(flags.get("coins", 0)) + int(twenty_ninth.coins)
																																																																																																												result.changed = true
																																																																																																												lines.append("%s (+%d %s, +%d Chimes)" % [str(twenty_ninth.done),
																																																																																																													int(twenty_ninth.count), str(Items.ITEMS[twenty_ninth.material].name),
																																																																																																													int(twenty_ninth.coins)])
																																																																																																											"complete":
																																																																																																												# Thirtieth ask opens on a later talk, not the
																																																																																																												# twenty-ninth-completing one.
																																																																																																												if twenty_ninth_was_complete:
																																																																																																													var thirtieth_id := thirtieth_quest_of_giver(voice_id)
																																																																																																													if thirtieth_id != "":
																																																																																																														var thirtieth: Dictionary = THIRTIETH_QUESTS[thirtieth_id]
																																																																																																														var thirtieth_was_complete := thirtieth_state(flags, thirtieth_id) == "complete"
																																																																																																														match thirtieth_state(flags, thirtieth_id):
																																																																																																															"offer":
																																																																																																																flags.chests.append(thirtieth_ask_key(thirtieth_id))
																																																																																																																result.changed = true
																																																																																																																lines.append("%s — %s" % [str(thirtieth.name), str(thirtieth.ask)])
																																																																																																															"seeking":
																																																																																																																lines.append(str(thirtieth.remind))
																																																																																																															"ready":
																																																																																																																flags.chests.append(thirtieth_done_key(thirtieth_id))
																																																																																																																Items.add(flags, str(thirtieth.material), int(thirtieth.count))
																																																																																																																flags.coins = int(flags.get("coins", 0)) + int(thirtieth.coins)
																																																																																																																result.changed = true
																																																																																																																lines.append("%s (+%d %s, +%d Chimes)" % [str(thirtieth.done),
																																																																																																																	int(thirtieth.count), str(Items.ITEMS[thirtieth.material].name),
																																																																																																																	int(thirtieth.coins)])
																																																																																																															"complete":
																																																																																																																# Thirty-first ask opens on a later talk, not the
																																																																																																																# thirtieth-completing one.
																																																																																																																if thirtieth_was_complete:
																																																																																																																	var thirty_first_id := thirty_first_quest_of_giver(voice_id)
																																																																																																																	if thirty_first_id != "":
																																																																																																																		var thirty_first: Dictionary = THIRTY_FIRST_QUESTS[thirty_first_id]
																																																																																																																		var thirty_first_was_complete := thirty_first_state(flags, thirty_first_id) == "complete"
																																																																																																																		match thirty_first_state(flags, thirty_first_id):
																																																																																																																			"offer":
																																																																																																																				flags.chests.append(thirty_first_ask_key(thirty_first_id))
																																																																																																																				result.changed = true
																																																																																																																				lines.append("%s — %s" % [str(thirty_first.name), str(thirty_first.ask)])
																																																																																																																			"seeking":
																																																																																																																				lines.append(str(thirty_first.remind))
																																																																																																																			"ready":
																																																																																																																				flags.chests.append(thirty_first_done_key(thirty_first_id))
																																																																																																																				Items.add(flags, str(thirty_first.material), int(thirty_first.count))
																																																																																																																				flags.coins = int(flags.get("coins", 0)) + int(thirty_first.coins)
																																																																																																																				result.changed = true
																																																																																																																				lines.append("%s (+%d %s, +%d Chimes)" % [str(thirty_first.done),
																																																																																																																					int(thirty_first.count), str(Items.ITEMS[thirty_first.material].name),
																																																																																																																					int(thirty_first.coins)])
																																																																																																																			"complete":
																																																																																																																				# Thirty-second ask opens on a later talk, not the
																																																																																																																				# thirty_first-completing one.
																																																																																																																				if thirty_first_was_complete:
																																																																																																																					var thirty_second_id := thirty_second_quest_of_giver(voice_id)
																																																																																																																					if thirty_second_id != "":
																																																																																																																						var thirty_second: Dictionary = THIRTY_SECOND_QUESTS[thirty_second_id]
																																																																																																																						var thirty_second_was_complete := thirty_second_state(flags, thirty_second_id) == "complete"
																																																																																																																						match thirty_second_state(flags, thirty_second_id):
																																																																																																																							"offer":
																																																																																																																								flags.chests.append(thirty_second_ask_key(thirty_second_id))
																																																																																																																								result.changed = true
																																																																																																																								lines.append("%s — %s" % [str(thirty_second.name), str(thirty_second.ask)])
																																																																																																																							"seeking":
																																																																																																																								lines.append(str(thirty_second.remind))
																																																																																																																							"ready":
																																																																																																																								flags.chests.append(thirty_second_done_key(thirty_second_id))
																																																																																																																								Items.add(flags, str(thirty_second.material), int(thirty_second.count))
																																																																																																																								flags.coins = int(flags.get("coins", 0)) + int(thirty_second.coins)
																																																																																																																								result.changed = true
																																																																																																																								lines.append("%s (+%d %s, +%d Chimes)" % [str(thirty_second.done),
																																																																																																																									int(thirty_second.count), str(Items.ITEMS[thirty_second.material].name),
																																																																																																																									int(thirty_second.coins)])
																																																																																																																							"complete":
																																																																																																																								# Thirty-third ask opens on a later talk, not the
																																																																																																																								# thirty_second-completing one.
																																																																																																																								if thirty_second_was_complete:
																																																																																																																									var thirty_third_id := thirty_third_quest_of_giver(voice_id)
																																																																																																																									if thirty_third_id != "":
																																																																																																																										var thirty_third: Dictionary = THIRTY_THIRD_QUESTS[thirty_third_id]
																																																																																																																										var thirty_third_was_complete := thirty_third_state(flags, thirty_third_id) == "complete"
																																																																																																																										match thirty_third_state(flags, thirty_third_id):
																																																																																																																											"offer":
																																																																																																																												flags.chests.append(thirty_third_ask_key(thirty_third_id))
																																																																																																																												result.changed = true
																																																																																																																												lines.append("%s — %s" % [str(thirty_third.name), str(thirty_third.ask)])
																																																																																																																											"seeking":
																																																																																																																												lines.append(str(thirty_third.remind))
																																																																																																																											"ready":
																																																																																																																												flags.chests.append(thirty_third_done_key(thirty_third_id))
																																																																																																																												Items.add(flags, str(thirty_third.material), int(thirty_third.count))
																																																																																																																												flags.coins = int(flags.get("coins", 0)) + int(thirty_third.coins)
																																																																																																																												result.changed = true
																																																																																																																												lines.append("%s (+%d %s, +%d Chimes)" % [str(thirty_third.done),
																																																																																																																													int(thirty_third.count), str(Items.ITEMS[thirty_third.material].name),
																																																																																																																													int(thirty_third.coins)])
																																																																																																																											"complete":
																																																																																																																												# Thirty-fourth ask opens on a later talk, not the
																																																																																																																												# thirty_third-completing one.
																																																																																																																												if thirty_third_was_complete:
																																																																																																																													var thirty_fourth_id := thirty_fourth_quest_of_giver(voice_id)
																																																																																																																													if thirty_fourth_id != "":
																																																																																																																														var thirty_fourth: Dictionary = THIRTY_FOURTH_QUESTS[thirty_fourth_id]
																																																																																																																														var thirty_fourth_was_complete := thirty_fourth_state(flags, thirty_fourth_id) == "complete"
																																																																																																																														match thirty_fourth_state(flags, thirty_fourth_id):
																																																																																																																															"offer":
																																																																																																																																flags.chests.append(thirty_fourth_ask_key(thirty_fourth_id))
																																																																																																																																result.changed = true
																																																																																																																																lines.append("%s — %s" % [str(thirty_fourth.name), str(thirty_fourth.ask)])
																																																																																																																															"seeking":
																																																																																																																																lines.append(str(thirty_fourth.remind))
																																																																																																																															"ready":
																																																																																																																																flags.chests.append(thirty_fourth_done_key(thirty_fourth_id))
																																																																																																																																Items.add(flags, str(thirty_fourth.material), int(thirty_fourth.count))
																																																																																																																																flags.coins = int(flags.get("coins", 0)) + int(thirty_fourth.coins)
																																																																																																																																result.changed = true
																																																																																																																																lines.append("%s (+%d %s, +%d Chimes)" % [str(thirty_fourth.done),
																																																																																																																																	int(thirty_fourth.count), str(Items.ITEMS[thirty_fourth.material].name),
																																																																																																																																	int(thirty_fourth.coins)])
																																																																																																																															"complete":
																																																																																																																																# Thirty-fifth ask opens on a later talk, not the
																																																																																																																																# thirty_fourth-completing one.
																																																																																																																																if thirty_fourth_was_complete:
																																																																																																																																	var thirty_fifth_id := thirty_fifth_quest_of_giver(voice_id)
																																																																																																																																	if thirty_fifth_id != "":
																																																																																																																																		var thirty_fifth: Dictionary = THIRTY_FIFTH_QUESTS[thirty_fifth_id]
																																																																																																																																		var thirty_fifth_was_complete := thirty_fifth_state(flags, thirty_fifth_id) == "complete"
																																																																																																																																		match thirty_fifth_state(flags, thirty_fifth_id):
																																																																																																																																			"offer":
																																																																																																																																				flags.chests.append(thirty_fifth_ask_key(thirty_fifth_id))
																																																																																																																																				result.changed = true
																																																																																																																																				lines.append("%s — %s" % [str(thirty_fifth.name), str(thirty_fifth.ask)])
																																																																																																																																			"seeking":
																																																																																																																																				lines.append(str(thirty_fifth.remind))
																																																																																																																																			"ready":
																																																																																																																																				flags.chests.append(thirty_fifth_done_key(thirty_fifth_id))
																																																																																																																																				Items.add(flags, str(thirty_fifth.material), int(thirty_fifth.count))
																																																																																																																																				flags.coins = int(flags.get("coins", 0)) + int(thirty_fifth.coins)
																																																																																																																																				result.changed = true
																																																																																																																																				lines.append("%s (+%d %s, +%d Chimes)" % [str(thirty_fifth.done),
																																																																																																																																					int(thirty_fifth.count), str(Items.ITEMS[thirty_fifth.material].name),
																																																																																																																																					int(thirty_fifth.coins)])
																																																																																																																																			"complete":
																																																																																																																																				# Thirty-sixth ask opens on a later talk, not the
																																																																																																																																				# thirty_fifth-completing one.
																																																																																																																																				if thirty_fifth_was_complete:
																																																																																																																																					var thirty_sixth_id := thirty_sixth_quest_of_giver(voice_id)
																																																																																																																																					if thirty_sixth_id != "":
																																																																																																																																						var thirty_sixth: Dictionary = THIRTY_SIXTH_QUESTS[thirty_sixth_id]
																																																																																																																																						var thirty_sixth_was_complete := thirty_sixth_state(flags, thirty_sixth_id) == "complete"
																																																																																																																																						match thirty_sixth_state(flags, thirty_sixth_id):
																																																																																																																																							"offer":
																																																																																																																																								flags.chests.append(thirty_sixth_ask_key(thirty_sixth_id))
																																																																																																																																								result.changed = true
																																																																																																																																								lines.append("%s — %s" % [str(thirty_sixth.name), str(thirty_sixth.ask)])
																																																																																																																																							"seeking":
																																																																																																																																								lines.append(str(thirty_sixth.remind))
																																																																																																																																							"ready":
																																																																																																																																								flags.chests.append(thirty_sixth_done_key(thirty_sixth_id))
																																																																																																																																								Items.add(flags, str(thirty_sixth.material), int(thirty_sixth.count))
																																																																																																																																								flags.coins = int(flags.get("coins", 0)) + int(thirty_sixth.coins)
																																																																																																																																								result.changed = true
																																																																																																																																								lines.append("%s (+%d %s, +%d Chimes)" % [str(thirty_sixth.done),
																																																																																																																																									int(thirty_sixth.count), str(Items.ITEMS[thirty_sixth.material].name),
																																																																																																																																									int(thirty_sixth.coins)])
																																																																																																																																							"complete":
																																																																																																																																								# Thirty-seventh ask opens on a later talk, not the
																																																																																																																																								# thirty_sixth-completing one.
																																																																																																																																								if thirty_sixth_was_complete:
																																																																																																																																									var thirty_seventh_id := thirty_seventh_quest_of_giver(voice_id)
																																																																																																																																									if thirty_seventh_id != "":
																																																																																																																																										var thirty_seventh: Dictionary = THIRTY_SEVENTH_QUESTS[thirty_seventh_id]
																																																																																																																																										var thirty_seventh_was_complete := thirty_seventh_state(flags, thirty_seventh_id) == "complete"
																																																																																																																																										match thirty_seventh_state(flags, thirty_seventh_id):
																																																																																																																																											"offer":
																																																																																																																																												flags.chests.append(thirty_seventh_ask_key(thirty_seventh_id))
																																																																																																																																												result.changed = true
																																																																																																																																												lines.append("%s — %s" % [str(thirty_seventh.name), str(thirty_seventh.ask)])
																																																																																																																																											"seeking":
																																																																																																																																												lines.append(str(thirty_seventh.remind))
																																																																																																																																											"ready":
																																																																																																																																												flags.chests.append(thirty_seventh_done_key(thirty_seventh_id))
																																																																																																																																												Items.add(flags, str(thirty_seventh.material), int(thirty_seventh.count))
																																																																																																																																												flags.coins = int(flags.get("coins", 0)) + int(thirty_seventh.coins)
																																																																																																																																												result.changed = true
																																																																																																																																												lines.append("%s (+%d %s, +%d Chimes)" % [str(thirty_seventh.done),
																																																																																																																																													int(thirty_seventh.count), str(Items.ITEMS[thirty_seventh.material].name),
																																																																																																																																													int(thirty_seventh.coins)])
																																																																																																																																											"complete":
																																																																																																																																												# Thirty-eighth ask opens on a later talk, not the
																																																																																																																																												# thirty_seventh-completing one.
																																																																																																																																												if thirty_seventh_was_complete:
																																																																																																																																													var thirty_eighth_id := thirty_eighth_quest_of_giver(voice_id)
																																																																																																																																													if thirty_eighth_id != "":
																																																																																																																																														var thirty_eighth: Dictionary = THIRTY_EIGHTH_QUESTS[thirty_eighth_id]
																																																																																																																																														var thirty_eighth_was_complete := thirty_eighth_state(flags, thirty_eighth_id) == "complete"
																																																																																																																																														match thirty_eighth_state(flags, thirty_eighth_id):
																																																																																																																																															"offer":
																																																																																																																																																flags.chests.append(thirty_eighth_ask_key(thirty_eighth_id))
																																																																																																																																																result.changed = true
																																																																																																																																																lines.append("%s — %s" % [str(thirty_eighth.name), str(thirty_eighth.ask)])
																																																																																																																																															"seeking":
																																																																																																																																																lines.append(str(thirty_eighth.remind))
																																																																																																																																															"ready":
																																																																																																																																																flags.chests.append(thirty_eighth_done_key(thirty_eighth_id))
																																																																																																																																																Items.add(flags, str(thirty_eighth.material), int(thirty_eighth.count))
																																																																																																																																																flags.coins = int(flags.get("coins", 0)) + int(thirty_eighth.coins)
																																																																																																																																																result.changed = true
																																																																																																																																																lines.append("%s (+%d %s, +%d Chimes)" % [str(thirty_eighth.done),
																																																																																																																																																	int(thirty_eighth.count), str(Items.ITEMS[thirty_eighth.material].name),
																																																																																																																																																	int(thirty_eighth.coins)])
																																																																																																																																															"complete":
																																																																																																																																																# Thirty-ninth ask opens on a later talk, not the
																																																																																																																																																# thirty_eighth-completing one.
																																																																																																																																																if thirty_eighth_was_complete:
																																																																																																																																																	var thirty_ninth_id := thirty_ninth_quest_of_giver(voice_id)
																																																																																																																																																	if thirty_ninth_id != "":
																																																																																																																																																		var thirty_ninth: Dictionary = THIRTY_NINTH_QUESTS[thirty_ninth_id]
																																																																																																																																																		var thirty_ninth_was_complete := thirty_ninth_state(flags, thirty_ninth_id) == "complete"
																																																																																																																																																		match thirty_ninth_state(flags, thirty_ninth_id):
																																																																																																																																																			"offer":
																																																																																																																																																				flags.chests.append(thirty_ninth_ask_key(thirty_ninth_id))
																																																																																																																																																				result.changed = true
																																																																																																																																																				lines.append("%s — %s" % [str(thirty_ninth.name), str(thirty_ninth.ask)])
																																																																																																																																																			"seeking":
																																																																																																																																																				lines.append(str(thirty_ninth.remind))
																																																																																																																																																			"ready":
																																																																																																																																																				flags.chests.append(thirty_ninth_done_key(thirty_ninth_id))
																																																																																																																																																				Items.add(flags, str(thirty_ninth.material), int(thirty_ninth.count))
																																																																																																																																																				flags.coins = int(flags.get("coins", 0)) + int(thirty_ninth.coins)
																																																																																																																																																				result.changed = true
																																																																																																																																																				lines.append("%s (+%d %s, +%d Chimes)" % [str(thirty_ninth.done),
																																																																																																																																																					int(thirty_ninth.count), str(Items.ITEMS[thirty_ninth.material].name),
																																																																																																																																																					int(thirty_ninth.coins)])
																																																																																																																																																			"complete":
																																																																																																																																																				# Fortieth ask opens on a later talk, not the
																																																																																																																																																				# thirty_ninth-completing one.
																																																																																																																																																				if thirty_ninth_was_complete:
																																																																																																																																																					var fortieth_id := fortieth_quest_of_giver(voice_id)
																																																																																																																																																					if fortieth_id != "":
																																																																																																																																																						var fortieth: Dictionary = FORTIETH_QUESTS[fortieth_id]
																																																																																																																																																						var fortieth_was_complete := fortieth_state(flags, fortieth_id) == "complete"
																																																																																																																																																						match fortieth_state(flags, fortieth_id):
																																																																																																																																																							"offer":
																																																																																																																																																								flags.chests.append(fortieth_ask_key(fortieth_id))
																																																																																																																																																								result.changed = true
																																																																																																																																																								lines.append("%s — %s" % [str(fortieth.name), str(fortieth.ask)])
																																																																																																																																																							"seeking":
																																																																																																																																																								lines.append(str(fortieth.remind))
																																																																																																																																																							"ready":
																																																																																																																																																								flags.chests.append(fortieth_done_key(fortieth_id))
																																																																																																																																																								Items.add(flags, str(fortieth.material), int(fortieth.count))
																																																																																																																																																								flags.coins = int(flags.get("coins", 0)) + int(fortieth.coins)
																																																																																																																																																								result.changed = true
																																																																																																																																																								lines.append("%s (+%d %s, +%d Chimes)" % [str(fortieth.done),
																																																																																																																																																									int(fortieth.count), str(Items.ITEMS[fortieth.material].name),
																																																																																																																																																									int(fortieth.coins)])
																																																																																																																																																							"complete":
																																																																																																																																																								# Forty-first ask opens on a later talk, not the
																																																																																																																																																								# fortieth-completing one.
																																																																																																																																																								if fortieth_was_complete:
																																																																																																																																																									var forty_first_id := forty_first_quest_of_giver(voice_id)
																																																																																																																																																									if forty_first_id != "":
																																																																																																																																																										var forty_first: Dictionary = FORTY_FIRST_QUESTS[forty_first_id]
																																																																																																																																																										var forty_first_was_complete := forty_first_state(flags, forty_first_id) == "complete"
																																																																																																																																																										match forty_first_state(flags, forty_first_id):
																																																																																																																																																											"offer":
																																																																																																																																																												flags.chests.append(forty_first_ask_key(forty_first_id))
																																																																																																																																																												result.changed = true
																																																																																																																																																												lines.append("%s — %s" % [str(forty_first.name), str(forty_first.ask)])
																																																																																																																																																											"seeking":
																																																																																																																																																												lines.append(str(forty_first.remind))
																																																																																																																																																											"ready":
																																																																																																																																																												flags.chests.append(forty_first_done_key(forty_first_id))
																																																																																																																																																												Items.add(flags, str(forty_first.material), int(forty_first.count))
																																																																																																																																																												flags.coins = int(flags.get("coins", 0)) + int(forty_first.coins)
																																																																																																																																																												result.changed = true
																																																																																																																																																												lines.append("%s (+%d %s, +%d Chimes)" % [str(forty_first.done),
																																																																																																																																																													int(forty_first.count), str(Items.ITEMS[forty_first.material].name),
																																																																																																																																																													int(forty_first.coins)])
																																																																																																																																																											"complete":
																																																																																																																																																												# Forty-second ask opens on a later talk, not the
																																																																																																																																																												# forty_first-completing one.
																																																																																																																																																												if forty_first_was_complete:
																																																																																																																																																													var forty_second_id := forty_second_quest_of_giver(voice_id)
																																																																																																																																																													if forty_second_id != "":
																																																																																																																																																														var forty_second: Dictionary = FORTY_SECOND_QUESTS[forty_second_id]
																																																																																																																																																														var forty_second_was_complete := forty_second_state(flags, forty_second_id) == "complete"
																																																																																																																																																														match forty_second_state(flags, forty_second_id):
																																																																																																																																																															"offer":
																																																																																																																																																																flags.chests.append(forty_second_ask_key(forty_second_id))
																																																																																																																																																																result.changed = true
																																																																																																																																																																lines.append("%s — %s" % [str(forty_second.name), str(forty_second.ask)])
																																																																																																																																																															"seeking":
																																																																																																																																																																lines.append(str(forty_second.remind))
																																																																																																																																																															"ready":
																																																																																																																																																																flags.chests.append(forty_second_done_key(forty_second_id))
																																																																																																																																																																Items.add(flags, str(forty_second.material), int(forty_second.count))
																																																																																																																																																																flags.coins = int(flags.get("coins", 0)) + int(forty_second.coins)
																																																																																																																																																																result.changed = true
																																																																																																																																																																lines.append("%s (+%d %s, +%d Chimes)" % [str(forty_second.done),
																																																																																																																																																																	int(forty_second.count), str(Items.ITEMS[forty_second.material].name),
																																																																																																																																																																	int(forty_second.coins)])
																																																																																																																																																															"complete":
																																																																																																																																																																# Forty-third ask opens on a later talk, not the
																																																																																																																																																																# forty_second-completing one.
																																																																																																																																																																if forty_second_was_complete:
																																																																																																																																																																	var forty_third_id := forty_third_quest_of_giver(voice_id)
																																																																																																																																																																	if forty_third_id != "":
																																																																																																																																																																		var forty_third: Dictionary = FORTY_THIRD_QUESTS[forty_third_id]
																																																																																																																																																																		var forty_third_was_complete := forty_third_state(flags, forty_third_id) == "complete"
																																																																																																																																																																		match forty_third_state(flags, forty_third_id):
																																																																																																																																																																			"offer":
																																																																																																																																																																				flags.chests.append(forty_third_ask_key(forty_third_id))
																																																																																																																																																																				result.changed = true
																																																																																																																																																																				lines.append("%s — %s" % [str(forty_third.name), str(forty_third.ask)])
																																																																																																																																																																			"seeking":
																																																																																																																																																																				lines.append(str(forty_third.remind))
																																																																																																																																																																			"ready":
																																																																																																																																																																				flags.chests.append(forty_third_done_key(forty_third_id))
																																																																																																																																																																				Items.add(flags, str(forty_third.material), int(forty_third.count))
																																																																																																																																																																				flags.coins = int(flags.get("coins", 0)) + int(forty_third.coins)
																																																																																																																																																																				result.changed = true
																																																																																																																																																																				lines.append("%s (+%d %s, +%d Chimes)" % [str(forty_third.done),
																																																																																																																																																																					int(forty_third.count), str(Items.ITEMS[forty_third.material].name),
																																																																																																																																																																					int(forty_third.coins)])
																																																																																																																																																																			"complete":
																																																																																																																																																																				# Forty-fourth ask opens on a later talk, not the
																																																																																																																																																																				# forty_third-completing one.
																																																																																																																																																																				if forty_third_was_complete:
																																																																																																																																																																					var forty_fourth_id := forty_fourth_quest_of_giver(voice_id)
																																																																																																																																																																					if forty_fourth_id != "":
																																																																																																																																																																						var forty_fourth: Dictionary = FORTY_FOURTH_QUESTS[forty_fourth_id]
																																																																																																																																																																						var forty_fourth_was_complete := forty_fourth_state(flags, forty_fourth_id) == "complete"
																																																																																																																																																																						match forty_fourth_state(flags, forty_fourth_id):
																																																																																																																																																																							"offer":
																																																																																																																																																																								flags.chests.append(forty_fourth_ask_key(forty_fourth_id))
																																																																																																																																																																								result.changed = true
																																																																																																																																																																								lines.append("%s — %s" % [str(forty_fourth.name), str(forty_fourth.ask)])
																																																																																																																																																																							"seeking":
																																																																																																																																																																								lines.append(str(forty_fourth.remind))
																																																																																																																																																																							"ready":
																																																																																																																																																																								flags.chests.append(forty_fourth_done_key(forty_fourth_id))
																																																																																																																																																																								Items.add(flags, str(forty_fourth.material), int(forty_fourth.count))
																																																																																																																																																																								flags.coins = int(flags.get("coins", 0)) + int(forty_fourth.coins)
																																																																																																																																																																								result.changed = true
																																																																																																																																																																								lines.append("%s (+%d %s, +%d Chimes)" % [str(forty_fourth.done),
																																																																																																																																																																									int(forty_fourth.count), str(Items.ITEMS[forty_fourth.material].name),
																																																																																																																																																																									int(forty_fourth.coins)])
																																																																																																																																																																							"complete":
																																																																																																																																																																								# Forty-fifth ask opens on a later talk, not the
																																																																																																																																																																								# forty_fourth-completing one.
																																																																																																																																																																								if forty_fourth_was_complete:
																																																																																																																																																																									var forty_fifth_id := forty_fifth_quest_of_giver(voice_id)
																																																																																																																																																																									if forty_fifth_id != "":
																																																																																																																																																																										var forty_fifth: Dictionary = FORTY_FIFTH_QUESTS[forty_fifth_id]
																																																																																																																																																																										var forty_fifth_was_complete := forty_fifth_state(flags, forty_fifth_id) == "complete"
																																																																																																																																																																										match forty_fifth_state(flags, forty_fifth_id):
																																																																																																																																																																											"offer":
																																																																																																																																																																												flags.chests.append(forty_fifth_ask_key(forty_fifth_id))
																																																																																																																																																																												result.changed = true
																																																																																																																																																																												lines.append("%s — %s" % [str(forty_fifth.name), str(forty_fifth.ask)])
																																																																																																																																																																											"seeking":
																																																																																																																																																																												lines.append(str(forty_fifth.remind))
																																																																																																																																																																											"ready":
																																																																																																																																																																												flags.chests.append(forty_fifth_done_key(forty_fifth_id))
																																																																																																																																																																												Items.add(flags, str(forty_fifth.material), int(forty_fifth.count))
																																																																																																																																																																												flags.coins = int(flags.get("coins", 0)) + int(forty_fifth.coins)
																																																																																																																																																																												result.changed = true
																																																																																																																																																																												lines.append("%s (+%d %s, +%d Chimes)" % [str(forty_fifth.done),
																																																																																																																																																																													int(forty_fifth.count), str(Items.ITEMS[forty_fifth.material].name),
																																																																																																																																																																													int(forty_fifth.coins)])
																																																																																																																																																																											"complete":
																																																																																																																																																																												# Forty-sixth ask opens on a later talk, not the
																																																																																																																																																																												# forty_fifth-completing one.
																																																																																																																																																																												if forty_fifth_was_complete:
																																																																																																																																																																													var forty_sixth_id := forty_sixth_quest_of_giver(voice_id)
																																																																																																																																																																													if forty_sixth_id != "":
																																																																																																																																																																														var forty_sixth: Dictionary = FORTY_SIXTH_QUESTS[forty_sixth_id]
																																																																																																																																																																														var forty_sixth_was_complete := forty_sixth_state(flags, forty_sixth_id) == "complete"
																																																																																																																																																																														match forty_sixth_state(flags, forty_sixth_id):
																																																																																																																																																																															"offer":
																																																																																																																																																																																flags.chests.append(forty_sixth_ask_key(forty_sixth_id))
																																																																																																																																																																																result.changed = true
																																																																																																																																																																																lines.append("%s — %s" % [str(forty_sixth.name), str(forty_sixth.ask)])
																																																																																																																																																																															"seeking":
																																																																																																																																																																																lines.append(str(forty_sixth.remind))
																																																																																																																																																																															"ready":
																																																																																																																																																																																flags.chests.append(forty_sixth_done_key(forty_sixth_id))
																																																																																																																																																																																Items.add(flags, str(forty_sixth.material), int(forty_sixth.count))
																																																																																																																																																																																flags.coins = int(flags.get("coins", 0)) + int(forty_sixth.coins)
																																																																																																																																																																																result.changed = true
																																																																																																																																																																																lines.append("%s (+%d %s, +%d Chimes)" % [str(forty_sixth.done),
																																																																																																																																																																																	int(forty_sixth.count), str(Items.ITEMS[forty_sixth.material].name),
																																																																																																																																																																																	int(forty_sixth.coins)])
																																																																																																																																																																															"complete":
																																																																																																																																																																																# Forty-seventh ask opens on a later talk, not the
																																																																																																																																																																																# forty_sixth-completing one.
																																																																																																																																																																																if forty_sixth_was_complete:
																																																																																																																																																																																	var forty_seventh_id := forty_seventh_quest_of_giver(voice_id)
																																																																																																																																																																																	if forty_seventh_id != "":
																																																																																																																																																																																		var forty_seventh: Dictionary = FORTY_SEVENTH_QUESTS[forty_seventh_id]
																																																																																																																																																																																		var forty_seventh_was_complete := forty_seventh_state(flags, forty_seventh_id) == "complete"
																																																																																																																																																																																		match forty_seventh_state(flags, forty_seventh_id):
																																																																																																																																																																																			"offer":
																																																																																																																																																																																				flags.chests.append(forty_seventh_ask_key(forty_seventh_id))
																																																																																																																																																																																				result.changed = true
																																																																																																																																																																																				lines.append("%s — %s" % [str(forty_seventh.name), str(forty_seventh.ask)])
																																																																																																																																																																																			"seeking":
																																																																																																																																																																																				lines.append(str(forty_seventh.remind))
																																																																																																																																																																																			"ready":
																																																																																																																																																																																				flags.chests.append(forty_seventh_done_key(forty_seventh_id))
																																																																																																																																																																																				Items.add(flags, str(forty_seventh.material), int(forty_seventh.count))
																																																																																																																																																																																				flags.coins = int(flags.get("coins", 0)) + int(forty_seventh.coins)
																																																																																																																																																																																				result.changed = true
																																																																																																																																																																																				lines.append("%s (+%d %s, +%d Chimes)" % [str(forty_seventh.done),
																																																																																																																																																																																					int(forty_seventh.count), str(Items.ITEMS[forty_seventh.material].name),
																																																																																																																																																																																					int(forty_seventh.coins)])
																																																																																																																																																																																			"complete":
																																																																																																																																																																																				# Forty-eighth ask opens on a later talk, not the
																																																																																																																																																																																				# forty_seventh-completing one.
																																																																																																																																																																																				if forty_seventh_was_complete:
																																																																																																																																																																																					var forty_eighth_id := forty_eighth_quest_of_giver(voice_id)
																																																																																																																																																																																					if forty_eighth_id != "":
																																																																																																																																																																																						var forty_eighth: Dictionary = FORTY_EIGHTH_QUESTS[forty_eighth_id]
																																																																																																																																																																																						var forty_eighth_was_complete := forty_eighth_state(flags, forty_eighth_id) == "complete"
																																																																																																																																																																																						match forty_eighth_state(flags, forty_eighth_id):
																																																																																																																																																																																							"offer":
																																																																																																																																																																																								flags.chests.append(forty_eighth_ask_key(forty_eighth_id))
																																																																																																																																																																																								result.changed = true
																																																																																																																																																																																								lines.append("%s — %s" % [str(forty_eighth.name), str(forty_eighth.ask)])
																																																																																																																																																																																							"seeking":
																																																																																																																																																																																								lines.append(str(forty_eighth.remind))
																																																																																																																																																																																							"ready":
																																																																																																																																																																																								flags.chests.append(forty_eighth_done_key(forty_eighth_id))
																																																																																																																																																																																								Items.add(flags, str(forty_eighth.material), int(forty_eighth.count))
																																																																																																																																																																																								flags.coins = int(flags.get("coins", 0)) + int(forty_eighth.coins)
																																																																																																																																																																																								result.changed = true
																																																																																																																																																																																								lines.append("%s (+%d %s, +%d Chimes)" % [str(forty_eighth.done),
																																																																																																																																																																																									int(forty_eighth.count), str(Items.ITEMS[forty_eighth.material].name),
																																																																																																																																																																																									int(forty_eighth.coins)])
																																																																																																																																																																																							"complete":
																																																																																																																																																																																								# Forty-ninth ask opens on a later talk, not the
																																																																																																																																																																																								# forty_eighth-completing one.
																																																																																																																																																																																								if forty_eighth_was_complete:
																																																																																																																																																																																									var forty_ninth_id := forty_ninth_quest_of_giver(voice_id)
																																																																																																																																																																																									if forty_ninth_id != "":
																																																																																																																																																																																										var forty_ninth: Dictionary = FORTY_NINTH_QUESTS[forty_ninth_id]
																																																																																																																																																																																										var forty_ninth_was_complete := forty_ninth_state(flags, forty_ninth_id) == "complete"
																																																																																																																																																																																										match forty_ninth_state(flags, forty_ninth_id):
																																																																																																																																																																																											"offer":
																																																																																																																																																																																												flags.chests.append(forty_ninth_ask_key(forty_ninth_id))
																																																																																																																																																																																												result.changed = true
																																																																																																																																																																																												lines.append("%s — %s" % [str(forty_ninth.name), str(forty_ninth.ask)])
																																																																																																																																																																																											"seeking":
																																																																																																																																																																																												lines.append(str(forty_ninth.remind))
																																																																																																																																																																																											"ready":
																																																																																																																																																																																												flags.chests.append(forty_ninth_done_key(forty_ninth_id))
																																																																																																																																																																																												Items.add(flags, str(forty_ninth.material), int(forty_ninth.count))
																																																																																																																																																																																												flags.coins = int(flags.get("coins", 0)) + int(forty_ninth.coins)
																																																																																																																																																																																												result.changed = true
																																																																																																																																																																																												lines.append("%s (+%d %s, +%d Chimes)" % [str(forty_ninth.done),
																																																																																																																																																																																													int(forty_ninth.count), str(Items.ITEMS[forty_ninth.material].name),
																																																																																																																																																																																													int(forty_ninth.coins)])
																																																																																																																																																																																											"complete":
																																																																																																																																																																																												# Fiftieth ask opens on a later talk, not the
																																																																																																																																																																																												# forty_ninth-completing one.
																																																																																																																																																																																												if forty_ninth_was_complete:
																																																																																																																																																																																													var fiftieth_id := fiftieth_quest_of_giver(voice_id)
																																																																																																																																																																																													if fiftieth_id != "":
																																																																																																																																																																																														var fiftieth: Dictionary = FIFTIETH_QUESTS[fiftieth_id]
																																																																																																																																																																																														var fiftieth_was_complete := fiftieth_state(flags, fiftieth_id) == "complete"
																																																																																																																																																																																														match fiftieth_state(flags, fiftieth_id):
																																																																																																																																																																																															"offer":
																																																																																																																																																																																																flags.chests.append(fiftieth_ask_key(fiftieth_id))
																																																																																																																																																																																																result.changed = true
																																																																																																																																																																																																lines.append("%s — %s" % [str(fiftieth.name), str(fiftieth.ask)])
																																																																																																																																																																																															"seeking":
																																																																																																																																																																																																lines.append(str(fiftieth.remind))
																																																																																																																																																																																															"ready":
																																																																																																																																																																																																flags.chests.append(fiftieth_done_key(fiftieth_id))
																																																																																																																																																																																																Items.add(flags, str(fiftieth.material), int(fiftieth.count))
																																																																																																																																																																																																flags.coins = int(flags.get("coins", 0)) + int(fiftieth.coins)
																																																																																																																																																																																																result.changed = true
																																																																																																																																																																																																lines.append("%s (+%d %s, +%d Chimes)" % [str(fiftieth.done),
																																																																																																																																																																																																	int(fiftieth.count), str(Items.ITEMS[fiftieth.material].name),
																																																																																																																																																																																																	int(fiftieth.coins)])
																																																																																																																																																																																															"complete":
																																																																																																																																																																																																# Fifty-first ask opens on a later talk, not the
																																																																																																																																																																																																# fiftieth-completing one.
																																																																																																																																																																																																if fiftieth_was_complete:
																																																																																																																																																																																																	var fifty_first_id := fifty_first_quest_of_giver(voice_id)
																																																																																																																																																																																																	if fifty_first_id != "":
																																																																																																																																																																																																		var fifty_first: Dictionary = FIFTY_FIRST_QUESTS[fifty_first_id]
																																																																																																																																																																																																		var fifty_first_was_complete := fifty_first_state(flags, fifty_first_id) == "complete"
																																																																																																																																																																																																		match fifty_first_state(flags, fifty_first_id):
																																																																																																																																																																																																			"offer":
																																																																																																																																																																																																				flags.chests.append(fifty_first_ask_key(fifty_first_id))
																																																																																																																																																																																																				result.changed = true
																																																																																																																																																																																																				lines.append("%s — %s" % [str(fifty_first.name), str(fifty_first.ask)])
																																																																																																																																																																																																			"seeking":
																																																																																																																																																																																																				lines.append(str(fifty_first.remind))
																																																																																																																																																																																																			"ready":
																																																																																																																																																																																																				flags.chests.append(fifty_first_done_key(fifty_first_id))
																																																																																																																																																																																																				Items.add(flags, str(fifty_first.material), int(fifty_first.count))
																																																																																																																																																																																																				flags.coins = int(flags.get("coins", 0)) + int(fifty_first.coins)
																																																																																																																																																																																																				result.changed = true
																																																																																																																																																																																																				lines.append("%s (+%d %s, +%d Chimes)" % [str(fifty_first.done),
																																																																																																																																																																																																					int(fifty_first.count), str(Items.ITEMS[fifty_first.material].name),
																																																																																																																																																																																																					int(fifty_first.coins)])
																																																																																																																																																																																																			"complete":
																																																																																																																																																																																																				# Fifty-second ask opens on a later talk, not the
																																																																																																																																																																																																				# fifty-first-completing one.
																																																																																																																																																																																																				if fifty_first_was_complete:
																																																																																																																																																																																																					var fifty_second_id := fifty_second_quest_of_giver(voice_id)
																																																																																																																																																																																																					if fifty_second_id != "":
																																																																																																																																																																																																						var fifty_second: Dictionary = FIFTY_SECOND_QUESTS[fifty_second_id]
																																																																																																																																																																																																						var fifty_second_was_complete := fifty_second_state(flags, fifty_second_id) == "complete"
																																																																																																																																																																																																						match fifty_second_state(flags, fifty_second_id):
																																																																																																																																																																																																							"offer":
																																																																																																																																																																																																								flags.chests.append(fifty_second_ask_key(fifty_second_id))
																																																																																																																																																																																																								result.changed = true
																																																																																																																																																																																																								lines.append("%s — %s" % [str(fifty_second.name), str(fifty_second.ask)])
																																																																																																																																																																																																							"seeking":
																																																																																																																																																																																																								lines.append(str(fifty_second.remind))
																																																																																																																																																																																																							"ready":
																																																																																																																																																																																																								flags.chests.append(fifty_second_done_key(fifty_second_id))
																																																																																																																																																																																																								Items.add(flags, str(fifty_second.material), int(fifty_second.count))
																																																																																																																																																																																																								flags.coins = int(flags.get("coins", 0)) + int(fifty_second.coins)
																																																																																																																																																																																																								result.changed = true
																																																																																																																																																																																																								lines.append("%s (+%d %s, +%d Chimes)" % [str(fifty_second.done),
																																																																																																																																																																																																									int(fifty_second.count), str(Items.ITEMS[fifty_second.material].name),
																																																																																																																																																																																																									int(fifty_second.coins)])
																																																																																																																																																																																																							"complete":
																																																																																																																																																																																																								# Fifty-third ask opens on a later talk, not the
																																																																																																																																																																																																								# fifty-second-completing one.
																																																																																																																																																																																																								if fifty_second_was_complete:
																																																																																																																																																																																																									var fifty_third_id := fifty_third_quest_of_giver(voice_id)
																																																																																																																																																																																																									if fifty_third_id != "":
																																																																																																																																																																																																										var fifty_third: Dictionary = FIFTY_THIRD_QUESTS[fifty_third_id]
																																																																																																																																																																																																										var fifty_third_was_complete := fifty_third_state(flags, fifty_third_id) == "complete"
																																																																																																																																																																																																										match fifty_third_state(flags, fifty_third_id):
																																																																																																																																																																																																											"offer":
																																																																																																																																																																																																												flags.chests.append(fifty_third_ask_key(fifty_third_id))
																																																																																																																																																																																																												result.changed = true
																																																																																																																																																																																																												lines.append("%s — %s" % [str(fifty_third.name), str(fifty_third.ask)])
																																																																																																																																																																																																											"seeking":
																																																																																																																																																																																																												lines.append(str(fifty_third.remind))
																																																																																																																																																																																																											"ready":
																																																																																																																																																																																																												flags.chests.append(fifty_third_done_key(fifty_third_id))
																																																																																																																																																																																																												Items.add(flags, str(fifty_third.material), int(fifty_third.count))
																																																																																																																																																																																																												flags.coins = int(flags.get("coins", 0)) + int(fifty_third.coins)
																																																																																																																																																																																																												result.changed = true
																																																																																																																																																																																																												lines.append("%s (+%d %s, +%d Chimes)" % [str(fifty_third.done),
																																																																																																																																																																																																													int(fifty_third.count), str(Items.ITEMS[fifty_third.material].name),
																																																																																																																																																																																																													int(fifty_third.coins)])
																																																																																																																																																																																																											"complete":
																																																																																																																																																																																																												# Fifty-fourth ask opens on a later talk, not the
																																																																																																																																																																																																												# fifty-third-completing one.
																																																																																																																																																																																																												if fifty_third_was_complete:
																																																																																																																																																																																																													var fifty_fourth_id := fifty_fourth_quest_of_giver(voice_id)
																																																																																																																																																																																																													if fifty_fourth_id != "":
																																																																																																																																																																																																														var fifty_fourth: Dictionary = FIFTY_FOURTH_QUESTS[fifty_fourth_id]
																																																																																																																																																																																																														var fifty_fourth_was_complete := fifty_fourth_state(flags, fifty_fourth_id) == "complete"
																																																																																																																																																																																																														match fifty_fourth_state(flags, fifty_fourth_id):
																																																																																																																																																																																																															"offer":
																																																																																																																																																																																																																flags.chests.append(fifty_fourth_ask_key(fifty_fourth_id))
																																																																																																																																																																																																																result.changed = true
																																																																																																																																																																																																																lines.append("%s — %s" % [str(fifty_fourth.name), str(fifty_fourth.ask)])
																																																																																																																																																																																																															"seeking":
																																																																																																																																																																																																																lines.append(str(fifty_fourth.remind))
																																																																																																																																																																																																															"ready":
																																																																																																																																																																																																																flags.chests.append(fifty_fourth_done_key(fifty_fourth_id))
																																																																																																																																																																																																																Items.add(flags, str(fifty_fourth.material), int(fifty_fourth.count))
																																																																																																																																																																																																																flags.coins = int(flags.get("coins", 0)) + int(fifty_fourth.coins)
																																																																																																																																																																																																																result.changed = true
																																																																																																																																																																																																																lines.append("%s (+%d %s, +%d Chimes)" % [str(fifty_fourth.done),
																																																																																																																																																																																																																	int(fifty_fourth.count), str(Items.ITEMS[fifty_fourth.material].name),
																																																																																																																																																																																																																	int(fifty_fourth.coins)])
																																																																																																																																																																																																															"complete":
																																																																																																																																																																																																																# Fifty-fifth ask opens on a later talk, not the
																																																																																																																																																																																																																# fifty-fourth-completing one.
																																																																																																																																																																																																																if fifty_fourth_was_complete:
																																																																																																																																																																																																																	var fifty_fifth_id := fifty_fifth_quest_of_giver(voice_id)
																																																																																																																																																																																																																	if fifty_fifth_id != "":
																																																																																																																																																																																																																		var fifty_fifth: Dictionary = FIFTY_FIFTH_QUESTS[fifty_fifth_id]
																																																																																																																																																																																																																		var fifty_fifth_was_complete := fifty_fifth_state(flags, fifty_fifth_id) == "complete"
																																																																																																																																																																																																																		match fifty_fifth_state(flags, fifty_fifth_id):
																																																																																																																																																																																																																			"offer":
																																																																																																																																																																																																																				flags.chests.append(fifty_fifth_ask_key(fifty_fifth_id))
																																																																																																																																																																																																																				result.changed = true
																																																																																																																																																																																																																				lines.append("%s — %s" % [str(fifty_fifth.name), str(fifty_fifth.ask)])
																																																																																																																																																																																																																			"seeking":
																																																																																																																																																																																																																				lines.append(str(fifty_fifth.remind))
																																																																																																																																																																																																																			"ready":
																																																																																																																																																																																																																				flags.chests.append(fifty_fifth_done_key(fifty_fifth_id))
																																																																																																																																																																																																																				Items.add(flags, str(fifty_fifth.material), int(fifty_fifth.count))
																																																																																																																																																																																																																				flags.coins = int(flags.get("coins", 0)) + int(fifty_fifth.coins)
																																																																																																																																																																																																																				result.changed = true
																																																																																																																																																																																																																				lines.append("%s (+%d %s, +%d Chimes)" % [str(fifty_fifth.done),
																																																																																																																																																																																																																					int(fifty_fifth.count), str(Items.ITEMS[fifty_fifth.material].name),
																																																																																																																																																																																																																					int(fifty_fifth.coins)])
																																																																																																																																																																																																																			"complete":
																																																																																																																																																																																																																				# Fifty-sixth ask opens on a later talk, not the
																																																																																																																																																																																																																				# fifty-fifth-completing one.
																																																																																																																																																																																																																				if fifty_fifth_was_complete:
																																																																																																																																																																																																																					var fifty_sixth_id := fifty_sixth_quest_of_giver(voice_id)
																																																																																																																																																																																																																					if fifty_sixth_id != "":
																																																																																																																																																																																																																						var fifty_sixth: Dictionary = FIFTY_SIXTH_QUESTS[fifty_sixth_id]
																																																																																																																																																																																																																						var fifty_sixth_was_complete := fifty_sixth_state(flags, fifty_sixth_id) == "complete"
																																																																																																																																																																																																																						match fifty_sixth_state(flags, fifty_sixth_id):
																																																																																																																																																																																																																							"offer":
																																																																																																																																																																																																																								flags.chests.append(fifty_sixth_ask_key(fifty_sixth_id))
																																																																																																																																																																																																																								result.changed = true
																																																																																																																																																																																																																								lines.append("%s — %s" % [str(fifty_sixth.name), str(fifty_sixth.ask)])
																																																																																																																																																																																																																							"seeking":
																																																																																																																																																																																																																								lines.append(str(fifty_sixth.remind))
																																																																																																																																																																																																																							"ready":
																																																																																																																																																																																																																								flags.chests.append(fifty_sixth_done_key(fifty_sixth_id))
																																																																																																																																																																																																																								Items.add(flags, str(fifty_sixth.material), int(fifty_sixth.count))
																																																																																																																																																																																																																								flags.coins = int(flags.get("coins", 0)) + int(fifty_sixth.coins)
																																																																																																																																																																																																																								result.changed = true
																																																																																																																																																																																																																								lines.append("%s (+%d %s, +%d Chimes)" % [str(fifty_sixth.done),
																																																																																																																																																																																																																									int(fifty_sixth.count), str(Items.ITEMS[fifty_sixth.material].name),
																																																																																																																																																																																																																									int(fifty_sixth.coins)])
																																																																																																																																																																																																																							"complete":
																																																																																																																																																																																																																								# Fifty-seventh ask opens on a later talk, not the
																																																																																																																																																																																																																								# fifty-sixth-completing one.
																																																																																																																																																																																																																								if fifty_sixth_was_complete:
																																																																																																																																																																																																																									var fifty_seventh_id := fifty_seventh_quest_of_giver(voice_id)
																																																																																																																																																																																																																									if fifty_seventh_id != "":
																																																																																																																																																																																																																										var fifty_seventh: Dictionary = FIFTY_SEVENTH_QUESTS[fifty_seventh_id]
																																																																																																																																																																																																																										var fifty_seventh_was_complete := fifty_seventh_state(flags, fifty_seventh_id) == "complete"
																																																																																																																																																																																																																										match fifty_seventh_state(flags, fifty_seventh_id):
																																																																																																																																																																																																																											"offer":
																																																																																																																																																																																																																												flags.chests.append(fifty_seventh_ask_key(fifty_seventh_id))
																																																																																																																																																																																																																												result.changed = true
																																																																																																																																																																																																																												lines.append("%s — %s" % [str(fifty_seventh.name), str(fifty_seventh.ask)])
																																																																																																																																																																																																																											"seeking":
																																																																																																																																																																																																																												lines.append(str(fifty_seventh.remind))
																																																																																																																																																																																																																											"ready":
																																																																																																																																																																																																																												flags.chests.append(fifty_seventh_done_key(fifty_seventh_id))
																																																																																																																																																																																																																												Items.add(flags, str(fifty_seventh.material), int(fifty_seventh.count))
																																																																																																																																																																																																																												flags.coins = int(flags.get("coins", 0)) + int(fifty_seventh.coins)
																																																																																																																																																																																																																												result.changed = true
																																																																																																																																																																																																																												lines.append("%s (+%d %s, +%d Chimes)" % [str(fifty_seventh.done),
																																																																																																																																																																																																																													int(fifty_seventh.count), str(Items.ITEMS[fifty_seventh.material].name),
																																																																																																																																																																																																																													int(fifty_seventh.coins)])
																																																																																																																																																																																																																											"complete":
																																																																																																																																																																																																																												# Fifty-eighth ask opens on a later talk, not the
																																																																																																																																																																																																																												# fifty-seventh-completing one.
																																																																																																																																																																																																																												if fifty_seventh_was_complete:
																																																																																																																																																																																																																													var fifty_eighth_id := fifty_eighth_quest_of_giver(voice_id)
																																																																																																																																																																																																																													if fifty_eighth_id != "":
																																																																																																																																																																																																																														var fifty_eighth: Dictionary = FIFTY_EIGHTH_QUESTS[fifty_eighth_id]
																																																																																																																																																																																																																														var fifty_eighth_was_complete := fifty_eighth_state(flags, fifty_eighth_id) == "complete"
																																																																																																																																																																																																																														match fifty_eighth_state(flags, fifty_eighth_id):
																																																																																																																																																																																																																															"offer":
																																																																																																																																																																																																																																flags.chests.append(fifty_eighth_ask_key(fifty_eighth_id))
																																																																																																																																																																																																																																result.changed = true
																																																																																																																																																																																																																																lines.append("%s — %s" % [str(fifty_eighth.name), str(fifty_eighth.ask)])
																																																																																																																																																																																																																															"seeking":
																																																																																																																																																																																																																																lines.append(str(fifty_eighth.remind))
																																																																																																																																																																																																																															"ready":
																																																																																																																																																																																																																																flags.chests.append(fifty_eighth_done_key(fifty_eighth_id))
																																																																																																																																																																																																																																Items.add(flags, str(fifty_eighth.material), int(fifty_eighth.count))
																																																																																																																																																																																																																																flags.coins = int(flags.get("coins", 0)) + int(fifty_eighth.coins)
																																																																																																																																																																																																																																result.changed = true
																																																																																																																																																																																																																																lines.append("%s (+%d %s, +%d Chimes)" % [str(fifty_eighth.done),
																																																																																																																																																																																																																																	int(fifty_eighth.count), str(Items.ITEMS[fifty_eighth.material].name),
																																																																																																																																																																																																																																	int(fifty_eighth.coins)])
																																																																																																																																																																																																																															"complete":
																																																																																																																																																																																																																																# Fifty-ninth ask opens on a later talk, not the
																																																																																																																																																																																																																																# fifty-eighth-completing one.
																																																																																																																																																																																																																																if fifty_eighth_was_complete:
																																																																																																																																																																																																																																	var fifty_ninth_id := fifty_ninth_quest_of_giver(voice_id)
																																																																																																																																																																																																																																	if fifty_ninth_id != "":
																																																																																																																																																																																																																																		var fifty_ninth: Dictionary = FIFTY_NINTH_QUESTS[fifty_ninth_id]
																																																																																																																																																																																																																																		var fifty_ninth_was_complete := fifty_ninth_state(flags, fifty_ninth_id) == "complete"
																																																																																																																																																																																																																																		match fifty_ninth_state(flags, fifty_ninth_id):
																																																																																																																																																																																																																																			"offer":
																																																																																																																																																																																																																																				flags.chests.append(fifty_ninth_ask_key(fifty_ninth_id))
																																																																																																																																																																																																																																				result.changed = true
																																																																																																																																																																																																																																				lines.append("%s — %s" % [str(fifty_ninth.name), str(fifty_ninth.ask)])
																																																																																																																																																																																																																																			"seeking":
																																																																																																																																																																																																																																				lines.append(str(fifty_ninth.remind))
																																																																																																																																																																																																																																			"ready":
																																																																																																																																																																																																																																				flags.chests.append(fifty_ninth_done_key(fifty_ninth_id))
																																																																																																																																																																																																																																				Items.add(flags, str(fifty_ninth.material), int(fifty_ninth.count))
																																																																																																																																																																																																																																				flags.coins = int(flags.get("coins", 0)) + int(fifty_ninth.coins)
																																																																																																																																																																																																																																				result.changed = true
																																																																																																																																																																																																																																				lines.append("%s (+%d %s, +%d Chimes)" % [str(fifty_ninth.done),
																																																																																																																																																																																																																																					int(fifty_ninth.count), str(Items.ITEMS[fifty_ninth.material].name),
																																																																																																																																																																																																																																					int(fifty_ninth.coins)])
																																																																																																																																																																																																																																			"complete":
																																																																																																																																																																																																																																				# Sixtieth ask opens on a later talk, not the
																																																																																																																																																																																																																																				# fifty-ninth-completing one.
																																																																																																																																																																																																																																				if fifty_ninth_was_complete:
																																																																																																																																																																																																																																					var sixtieth_id := sixtieth_quest_of_giver(voice_id)
																																																																																																																																																																																																																																					if sixtieth_id != "":
																																																																																																																																																																																																																																						var sixtieth: Dictionary = SIXTIETH_QUESTS[sixtieth_id]
																																																																																																																																																																																																																																						var sixtieth_was_complete := sixtieth_state(flags, sixtieth_id) == "complete"
																																																																																																																																																																																																																																						match sixtieth_state(flags, sixtieth_id):
																																																																																																																																																																																																																																							"offer":
																																																																																																																																																																																																																																								flags.chests.append(sixtieth_ask_key(sixtieth_id))
																																																																																																																																																																																																																																								result.changed = true
																																																																																																																																																																																																																																								lines.append("%s — %s" % [str(sixtieth.name), str(sixtieth.ask)])
																																																																																																																																																																																																																																							"seeking":
																																																																																																																																																																																																																																								lines.append(str(sixtieth.remind))
																																																																																																																																																																																																																																							"ready":
																																																																																																																																																																																																																																								flags.chests.append(sixtieth_done_key(sixtieth_id))
																																																																																																																																																																																																																																								Items.add(flags, str(sixtieth.material), int(sixtieth.count))
																																																																																																																																																																																																																																								flags.coins = int(flags.get("coins", 0)) + int(sixtieth.coins)
																																																																																																																																																																																																																																								result.changed = true
																																																																																																																																																																																																																																								lines.append("%s (+%d %s, +%d Chimes)" % [str(sixtieth.done),
																																																																																																																																																																																																																																									int(sixtieth.count), str(Items.ITEMS[sixtieth.material].name),
																																																																																																																																																																																																																																									int(sixtieth.coins)])
																																																																																																																																																																																																																																							"complete":
																																																																																																																																																																																																																																								# Sixty-first ask opens on a later talk, not the
																																																																																																																																																																																																																																								# sixtieth-completing one.
																																																																																																																																																																																																																																								if sixtieth_was_complete:
																																																																																																																																																																																																																																									var sixty_first_id := sixty_first_quest_of_giver(voice_id)
																																																																																																																																																																																																																																									if sixty_first_id != "":
																																																																																																																																																																																																																																										var sixty_first: Dictionary = SIXTY_FIRST_QUESTS[sixty_first_id]
																																																																																																																																																																																																																																										var sixty_first_was_complete := sixty_first_state(flags, sixty_first_id) == "complete"
																																																																																																																																																																																																																																										match sixty_first_state(flags, sixty_first_id):
																																																																																																																																																																																																																																											"offer":
																																																																																																																																																																																																																																												flags.chests.append(sixty_first_ask_key(sixty_first_id))
																																																																																																																																																																																																																																												result.changed = true
																																																																																																																																																																																																																																												lines.append("%s — %s" % [str(sixty_first.name), str(sixty_first.ask)])
																																																																																																																																																																																																																																											"seeking":
																																																																																																																																																																																																																																												lines.append(str(sixty_first.remind))
																																																																																																																																																																																																																																											"ready":
																																																																																																																																																																																																																																												flags.chests.append(sixty_first_done_key(sixty_first_id))
																																																																																																																																																																																																																																												Items.add(flags, str(sixty_first.material), int(sixty_first.count))
																																																																																																																																																																																																																																												flags.coins = int(flags.get("coins", 0)) + int(sixty_first.coins)
																																																																																																																																																																																																																																												result.changed = true
																																																																																																																																																																																																																																												lines.append("%s (+%d %s, +%d Chimes)" % [str(sixty_first.done),
																																																																																																																																																																																																																																													int(sixty_first.count), str(Items.ITEMS[sixty_first.material].name),
																																																																																																																																																																																																																																													int(sixty_first.coins)])
																																																																																																																																																																																																																																											"complete":
																																																																																																																																																																																																																																												# Sixty-second ask opens on a later talk, not the
																																																																																																																																																																																																																																												# sixty-first-completing one.
																																																																																																																																																																																																																																												if sixty_first_was_complete:
																																																																																																																																																																																																																																													var sixty_second_id := sixty_second_quest_of_giver(voice_id)
																																																																																																																																																																																																																																													if sixty_second_id != "":
																																																																																																																																																																																																																																														var sixty_second: Dictionary = SIXTY_SECOND_QUESTS[sixty_second_id]
																																																																																																																																																																																																																																														var sixty_second_was_complete := sixty_second_state(flags, sixty_second_id) == "complete"
																																																																																																																																																																																																																																														match sixty_second_state(flags, sixty_second_id):
																																																																																																																																																																																																																																															"offer":
																																																																																																																																																																																																																																																flags.chests.append(sixty_second_ask_key(sixty_second_id))
																																																																																																																																																																																																																																																result.changed = true
																																																																																																																																																																																																																																																lines.append("%s — %s" % [str(sixty_second.name), str(sixty_second.ask)])
																																																																																																																																																																																																																																															"seeking":
																																																																																																																																																																																																																																																lines.append(str(sixty_second.remind))
																																																																																																																																																																																																																																															"ready":
																																																																																																																																																																																																																																																flags.chests.append(sixty_second_done_key(sixty_second_id))
																																																																																																																																																																																																																																																Items.add(flags, str(sixty_second.material), int(sixty_second.count))
																																																																																																																																																																																																																																																flags.coins = int(flags.get("coins", 0)) + int(sixty_second.coins)
																																																																																																																																																																																																																																																result.changed = true
																																																																																																																																																																																																																																																lines.append("%s (+%d %s, +%d Chimes)" % [str(sixty_second.done),
																																																																																																																																																																																																																																																	int(sixty_second.count), str(Items.ITEMS[sixty_second.material].name),
																																																																																																																																																																																																																																																	int(sixty_second.coins)])
																																																																																																																																																																																																																																															"complete":
																																																																																																																																																																																																																																																# Sixty-third ask opens on a later talk, not the
																																																																																																																																																																																																																																																# sixty-second-completing one.
																																																																																																																																																																																																																																																if sixty_second_was_complete:
																																																																																																																																																																																																																																																	var sixty_third_id := sixty_third_quest_of_giver(voice_id)
																																																																																																																																																																																																																																																	if sixty_third_id != "":
																																																																																																																																																																																																																																																		var sixty_third: Dictionary = SIXTY_THIRD_QUESTS[sixty_third_id]
																																																																																																																																																																																																																																																		var sixty_third_was_complete := sixty_third_state(flags, sixty_third_id) == "complete"
																																																																																																																																																																																																																																																		match sixty_third_state(flags, sixty_third_id):
																																																																																																																																																																																																																																																			"offer":
																																																																																																																																																																																																																																																				flags.chests.append(sixty_third_ask_key(sixty_third_id))
																																																																																																																																																																																																																																																				result.changed = true
																																																																																																																																																																																																																																																				lines.append("%s — %s" % [str(sixty_third.name), str(sixty_third.ask)])
																																																																																																																																																																																																																																																			"seeking":
																																																																																																																																																																																																																																																				lines.append(str(sixty_third.remind))
																																																																																																																																																																																																																																																			"ready":
																																																																																																																																																																																																																																																				flags.chests.append(sixty_third_done_key(sixty_third_id))
																																																																																																																																																																																																																																																				Items.add(flags, str(sixty_third.material), int(sixty_third.count))
																																																																																																																																																																																																																																																				flags.coins = int(flags.get("coins", 0)) + int(sixty_third.coins)
																																																																																																																																																																																																																																																				result.changed = true
																																																																																																																																																																																																																																																				lines.append("%s (+%d %s, +%d Chimes)" % [str(sixty_third.done),
																																																																																																																																																																																																																																																					int(sixty_third.count), str(Items.ITEMS[sixty_third.material].name),
																																																																																																																																																																																																																																																					int(sixty_third.coins)])
																																																																																																																																																																																																																																																			"complete":
																																																																																																																																																																																																																																																				lines.append(str(sixty_third.done))
																																																																																																																																																																																																																																																			_:
																																																																																																																																																																																																																																																				pass
																																																																																																																																																																																																																																																	else:
																																																																																																																																																																																																																																																		lines.append(str(sixty_second.done))
																																																																																																																																																																																																																																																else:
																																																																																																																																																																																																																																																	lines.append(str(sixty_second.done))
																																																																																																																																																																																																																																															_:
																																																																																																																																																																																																																																																pass
																																																																																																																																																																																																																																													else:
																																																																																																																																																																																																																																														lines.append(str(sixty_first.done))
																																																																																																																																																																																																																																												else:
																																																																																																																																																																																																																																													lines.append(str(sixty_first.done))
																																																																																																																																																																																																																																											_:
																																																																																																																																																																																																																																												pass
																																																																																																																																																																																																																																									else:
																																																																																																																																																																																																																																										lines.append(str(sixtieth.done))
																																																																																																																																																																																																																																								else:
																																																																																																																																																																																																																																									lines.append(str(sixtieth.done))
																																																																																																																																																																																																																																							_:
																																																																																																																																																																																																																																								pass
																																																																																																																																																																																																																																					else:
																																																																																																																																																																																																																																						lines.append(str(fifty_ninth.done))
																																																																																																																																																																																																																																				else:
																																																																																																																																																																																																																																					lines.append(str(fifty_ninth.done))
																																																																																																																																																																																																																																			_:
																																																																																																																																																																																																																																				pass
																																																																																																																																																																																																																																	else:
																																																																																																																																																																																																																																		lines.append(str(fifty_eighth.done))
																																																																																																																																																																																																																																else:
																																																																																																																																																																																																																																	lines.append(str(fifty_eighth.done))
																																																																																																																																																																																																																															_:
																																																																																																																																																																																																																																pass
																																																																																																																																																																																																																													else:
																																																																																																																																																																																																																														lines.append(str(fifty_seventh.done))
																																																																																																																																																																																																																												else:
																																																																																																																																																																																																																													lines.append(str(fifty_seventh.done))
																																																																																																																																																																																																																											_:
																																																																																																																																																																																																																												pass
																																																																																																																																																																																																																									else:
																																																																																																																																																																																																																										lines.append(str(fifty_sixth.done))
																																																																																																																																																																																																																								else:
																																																																																																																																																																																																																									lines.append(str(fifty_sixth.done))
																																																																																																																																																																																																																							_:
																																																																																																																																																																																																																								pass
																																																																																																																																																																																																																					else:
																																																																																																																																																																																																																						lines.append(str(fifty_fifth.done))
																																																																																																																																																																																																																				else:
																																																																																																																																																																																																																					lines.append(str(fifty_fifth.done))
																																																																																																																																																																																																																			_:
																																																																																																																																																																																																																				pass
																																																																																																																																																																																																																	else:
																																																																																																																																																																																																																		lines.append(str(fifty_fourth.done))
																																																																																																																																																																																																																else:
																																																																																																																																																																																																																	lines.append(str(fifty_fourth.done))
																																																																																																																																																																																																															_:
																																																																																																																																																																																																																pass
																																																																																																																																																																																																													else:
																																																																																																																																																																																																														lines.append(str(fifty_third.done))
																																																																																																																																																																																																												else:
																																																																																																																																																																																																													lines.append(str(fifty_third.done))
																																																																																																																																																																																																											_:
																																																																																																																																																																																																												pass
																																																																																																																																																																																																									else:
																																																																																																																																																																																																										lines.append(str(fifty_second.done))
																																																																																																																																																																																																								else:
																																																																																																																																																																																																									lines.append(str(fifty_second.done))
																																																																																																																																																																																																							_:
																																																																																																																																																																																																								pass
																																																																																																																																																																																																					else:
																																																																																																																																																																																																						lines.append(str(fifty_first.done))
																																																																																																																																																																																																				else:
																																																																																																																																																																																																					lines.append(str(fifty_first.done))
																																																																																																																																																																																																			_:
																																																																																																																																																																																																				pass
																																																																																																																																																																																																	else:
																																																																																																																																																																																																		lines.append(str(fiftieth.done))
																																																																																																																																																																																																else:
																																																																																																																																																																																																	lines.append(str(fiftieth.done))
																																																																																																																																																																																															_:
																																																																																																																																																																																																pass
																																																																																																																																																																																													else:
																																																																																																																																																																																														lines.append(str(forty_ninth.done))
																																																																																																																																																																																												else:
																																																																																																																																																																																													lines.append(str(forty_ninth.done))
																																																																																																																																																																																											_:
																																																																																																																																																																																												pass
																																																																																																																																																																																									else:
																																																																																																																																																																																										lines.append(str(forty_eighth.done))
																																																																																																																																																																																								else:
																																																																																																																																																																																									lines.append(str(forty_eighth.done))
																																																																																																																																																																																							_:
																																																																																																																																																																																								pass
																																																																																																																																																																																					else:
																																																																																																																																																																																						lines.append(str(forty_seventh.done))
																																																																																																																																																																																				else:
																																																																																																																																																																																					lines.append(str(forty_seventh.done))
																																																																																																																																																																																			_:
																																																																																																																																																																																				pass
																																																																																																																																																																																	else:
																																																																																																																																																																																		lines.append(str(forty_sixth.done))
																																																																																																																																																																																else:
																																																																																																																																																																																	lines.append(str(forty_sixth.done))
																																																																																																																																																																															_:
																																																																																																																																																																																pass
																																																																																																																																																																													else:
																																																																																																																																																																														lines.append(str(forty_fifth.done))
																																																																																																																																																																												else:
																																																																																																																																																																													lines.append(str(forty_fifth.done))
																																																																																																																																																																											_:
																																																																																																																																																																												pass
																																																																																																																																																																									else:
																																																																																																																																																																										lines.append(str(forty_fourth.done))
																																																																																																																																																																								else:
																																																																																																																																																																									lines.append(str(forty_fourth.done))
																																																																																																																																																																							_:
																																																																																																																																																																								pass
																																																																																																																																																																					else:
																																																																																																																																																																						lines.append(str(forty_third.done))
																																																																																																																																																																				else:
																																																																																																																																																																					lines.append(str(forty_third.done))
																																																																																																																																																																			_:
																																																																																																																																																																				pass
																																																																																																																																																																	else:
																																																																																																																																																																		lines.append(str(forty_second.done))
																																																																																																																																																																else:
																																																																																																																																																																	lines.append(str(forty_second.done))
																																																																																																																																																															_:
																																																																																																																																																																pass
																																																																																																																																																													else:
																																																																																																																																																														lines.append(str(forty_first.done))
																																																																																																																																																												else:
																																																																																																																																																													lines.append(str(forty_first.done))
																																																																																																																																																											_:
																																																																																																																																																												pass
																																																																																																																																																									else:
																																																																																																																																																										lines.append(str(fortieth.done))
																																																																																																																																																								else:
																																																																																																																																																									lines.append(str(fortieth.done))
																																																																																																																																																							_:
																																																																																																																																																								pass
																																																																																																																																																					else:
																																																																																																																																																						lines.append(str(thirty_ninth.done))
																																																																																																																																																				else:
																																																																																																																																																					lines.append(str(thirty_ninth.done))
																																																																																																																																																			_:
																																																																																																																																																				pass
																																																																																																																																																	else:
																																																																																																																																																		lines.append(str(thirty_eighth.done))
																																																																																																																																																else:
																																																																																																																																																	lines.append(str(thirty_eighth.done))
																																																																																																																																															_:
																																																																																																																																																pass
																																																																																																																																													else:
																																																																																																																																														lines.append(str(thirty_seventh.done))
																																																																																																																																												else:
																																																																																																																																													lines.append(str(thirty_seventh.done))
																																																																																																																																											_:
																																																																																																																																												pass
																																																																																																																																									else:
																																																																																																																																										lines.append(str(thirty_sixth.done))
																																																																																																																																								else:
																																																																																																																																									lines.append(str(thirty_sixth.done))
																																																																																																																																							_:
																																																																																																																																								pass
																																																																																																																																					else:
																																																																																																																																						lines.append(str(thirty_fifth.done))
																																																																																																																																				else:
																																																																																																																																					lines.append(str(thirty_fifth.done))
																																																																																																																																			_:
																																																																																																																																				pass
																																																																																																																																	else:
																																																																																																																																		lines.append(str(thirty_fourth.done))
																																																																																																																																else:
																																																																																																																																	lines.append(str(thirty_fourth.done))
																																																																																																																															_:
																																																																																																																																pass
																																																																																																																													else:
																																																																																																																														lines.append(str(thirty_third.done))
																																																																																																																												else:
																																																																																																																													lines.append(str(thirty_third.done))
																																																																																																																											_:
																																																																																																																												pass
																																																																																																																									else:
																																																																																																																										lines.append(str(thirty_second.done))
																																																																																																																								else:
																																																																																																																									lines.append(str(thirty_second.done))
																																																																																																																							_:
																																																																																																																								pass
																																																																																																																					else:
																																																																																																																						lines.append(str(thirty_first.done))
																																																																																																																				else:
																																																																																																																					lines.append(str(thirty_first.done))
																																																																																																																			_:
																																																																																																																				pass
																																																																																																																	else:
																																																																																																																		lines.append(str(thirtieth.done))
																																																																																																																else:
																																																																																																																	lines.append(str(thirtieth.done))
																																																																																																															_:
																																																																																																																pass
																																																																																																													else:
																																																																																																														lines.append(str(twenty_ninth.done))
																																																																																																												else:
																																																																																																													lines.append(str(twenty_ninth.done))
																																																																																																											_:
																																																																																																												pass
																																																																																																									else:
																																																																																																										lines.append(str(twenty_eighth.done))
																																																																																																								else:
																																																																																																									lines.append(str(twenty_eighth.done))
																																																																																																							_:
																																																																																																								pass
																																																																																																					else:
																																																																																																						lines.append(str(twenty_seventh.done))
																																																																																																				else:
																																																																																																					lines.append(str(twenty_seventh.done))
																																																																																																			_:
																																																																																																				pass
																																																																																																	else:
																																																																																																		lines.append(str(twenty_sixth.done))
																																																																																																else:
																																																																																																	lines.append(str(twenty_sixth.done))
																																																																																															_:
																																																																																																pass
																																																																																												else:
																																																																																													lines.append(str(twenty_fifth.done))
																																																																																											_:
																																																																																												pass
																																																																																								else:
																																																																																									lines.append(str(twenty_fourth.done))
																																																																																							_:
																																																																																								pass
																																																																																				else:
																																																																																					lines.append(str(twenty_third.done))
																																																																																			_:
																																																																																				pass
																																																																																else:
																																																																																	lines.append(str(twenty_second.done))
																																																																															_:
																																																																																pass
																																																																												else:
																																																																													lines.append(str(twenty_first.done))
																																																																											_:
																																																																												pass
																																																																								else:
																																																																									lines.append(str(twentieth.done))
																																																																							_:
																																																																								pass
																																																																				else:
																																																																					lines.append(str(nineteenth.done))
																																																																			_:
																																																																				pass
																																																																else:
																																																																	lines.append(str(eighteenth.done))
																																																															_:
																																																																pass
																																																												else:
																																																													lines.append(str(seventeenth.done))
																																																											_:
																																																												pass
																																																								else:
																																																									lines.append(str(sixteenth.done))
																																																							_:
																																																								pass
																																																				else:
																																																					lines.append(str(fifteenth.done))
																																																			_:
																																																				pass
																																																else:
																																																	lines.append(str(fourteenth.done))
																																															_:
																																																pass
																																												else:
																																													lines.append(str(thirteenth.done))
																																											_:
																																												pass
																																								else:
																																									lines.append(str(twelfth.done))
																																							_:
																																								pass
																																				else:
																																					lines.append(str(eleventh.done))
																																			_:
																																				pass
																																else:
																																	lines.append(str(tenth.done))
																															_:
																																pass
																												else:
																													lines.append(str(ninth.done))
																											_:
																												pass
																								else:
																									lines.append(str(eighth.done))
																							_:
																								pass
																				else:
																					lines.append(str(seventh.done))
																			_:
																				pass
																else:
																	lines.append(str(sixth.done))
															_:
																pass
												else:
													lines.append(str(fifth.done))
											_:
												pass
	result.line = " ".join(lines)
	return result
