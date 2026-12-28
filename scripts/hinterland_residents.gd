extends RefCounted
const RESIDENTS := {
 "bramble_cabin": {
  "name": "Alder",
  "role": "Woodland keeper",
  "art": "hermit",
  "target": "bramble_rootway",
  "title": "A Gift Beneath the Bark",
  "ask": "Read the old seed tally beneath this cabin. My grandfather left it for a traveler.",
  "done": "It was a promise, never a debt.",
  "material": "wickthread",
  "count": 2,
  "coins": 24
 },
 "clover_pavilion": {
  "name": "Pippa",
  "role": "Seed gardener",
  "art": "farmer",
  "target": "oldroot_shrine",
  "title": "The Missing Season",
  "ask": "Read the Wayside Shrine record. Does it remember our missing season?",
  "done": "Perhaps the empty season is the one we make ourselves.",
  "material": "bark",
  "count": 2,
  "coins": 20
 },
 "oldroot_shrine": {
  "name": "Burdock",
  "role": "Wayside keeper",
  "art": "priest",
  "target": "clover_pavilion",
  "title": "A Calendar of Roots",
  "ask": "Read the Seed Pavilion calendar; its seasons may be older than our bell.",
  "done": "Both accounts deserve a place here.",
  "material": "mist",
  "count": 2,
  "coins": 22
 },
 "aether_windhouse": {
  "name": "Cirrus",
  "role": "Sailwright",
  "art": "owl_wayfinder",
  "target": "sky_rootway",
  "title": "The Wind That Returns",
  "ask": "Follow the floor grate and read the old survey in the gallery.",
  "done": "Two arrows, neither crossed out. Keep both routes open.",
  "material": "kite_silk",
  "count": 2,
  "coins": 60
 },
 "starweft_lens": {
  "name": "Vesper",
  "role": "Sky observer",
  "art": "owl_archivist",
  "target": "nimbus_camp",
  "title": "Stars Under Canvas",
  "ask": "Read the notes at Nimbus Camp. A traveler saw stars below the clouds.",
  "done": "A sky beneath a sky. Leave a blank page for the next observer.",
  "material": "sky_dew",
  "count": 2,
  "coins": 55
 },
 "nimbus_camp": {
  "name": "Lark",
  "role": "Traveling cartographer",
  "art": "owl_wayfinder_festival",
  "target": "starweft_lens",
  "title": "An Upside-down Map",
  "ask": "Read the account at the Lens Tower. Perhaps my map is not upside down.",
  "done": "We can chart what we see without pretending to know where the tree ends.",
  "material": "driftglass",
  "count": 1,
  "coins": 65
 },
 "moonreed_hut": {
  "name": "Nerin",
  "role": "Reedweaver",
  "art": "turtle_orra_work",
  "target": "fen_rootway",
  "title": "The High-water Thread",
  "ask": "Read the cellar record beneath the marsh; its tide mark matches my doorway.",
  "done": "Two histories, one dry shelf. I shall weave both dates into the next door.",
  "material": "wickthread",
  "count": 3,
  "coins": 54
 },
 "shellsong_vault": {
  "name": "Tallow",
  "role": "Shell archivist",
  "art": "turtle_hesh_work",
  "target": "tideglass_lodge",
  "title": "The Guest Without a Date",
  "ask": "Read the Stilt Retreat ledger; a guest left a drawing there.",
  "done": "An undated journey can still belong in our archive.",
  "material": "lantern_amber",
  "count": 2,
  "coins": 60
 },
 "tideglass_lodge": {
  "name": "Mallow",
  "role": "Marsh host",
  "art": "turtle_talla",
  "target": "shellsong_vault",
  "title": "Journeys Instead of Years",
  "ask": "Read the Shellhouse tablets before we add another entry to our guestbook.",
  "done": "Another crossing remembered. Rest here whenever the marsh brings you back.",
  "material": "mist",
  "count": 3,
  "coins": 56
 }
}
const Items=preload("res://scripts/items.gd")
const Props=preload("res://scripts/underroot/props.gd")
const Lore=preload("res://scripts/lore.gd")
## Oral-history voice ids (#296) keyed by resident room id. Heard once
## the resident's request is complete; recorded in flags.testimonies
## like every other testimony, so the journal needs no new format.
const VOICES := {
 "bramble_cabin": "hinterland-alder",
 "clover_pavilion": "hinterland-pippa",
 "oldroot_shrine": "hinterland-sedge",
 "aether_windhouse": "hinterland-cirrus",
 "starweft_lens": "hinterland-vesper",
 "nimbus_camp": "hinterland-lark",
 "moonreed_hut": "hinterland-nerin",
 "shellsong_vault": "hinterland-tallow",
 "tideglass_lodge": "hinterland-mallow",
}
## Second asks (wave 11, Chapter II Inner Roads depth): each
## hinterland resident — the Willowmere marsh trio, the Cloudgrove
## sky trio and the woodland trio — now carries one more kindness
## onward once their first request is complete AND their oral
## history has been heard. The ring crosses woodland -> sky ->
## marsh so no pairing repeats a first errand and every resident
## is visited exactly once. State lives only in flags.chests
## string keys (ch2hr_ask_/ch2hr_met_/ch2hr_done_ + giver room):
## no new save fields, no schema change, old saves load untouched.
## Cozy errands only; Chorlings come and go as they please and
## nothing here settles an old mystery.
const SECOND := {
 "bramble_cabin": {
  "target": "aether_windhouse",
  "title": "A Tally Line for the Windhouse",
  "ask": "You heard my tally's promise, so carry one line onward: tell Cirrus at the Aether Windhouse that this spring's first line reads 'the road home stayed open', and ask whether the returning wind agrees.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. One tally line for the returning wind, whenever your road climbs.",
  "target_line": "Alder's line reached the windhouse? Then write beside it: the wind came back by the other arrow, and both routes stayed open. Tell him the lantern over my door thanks his lamp.",
  "done": "Two lines now share the tally, neither crossed out, and the cabin lamp burns warm for the next traveler down the rootway.",
  "material": "wickthread", "count": 2, "coins": 44
 },
 "aether_windhouse": {
  "target": "moonreed_hut",
  "title": "A Sail Patch for the Reed Door",
  "ask": "Both arrows kept their routes, so pass the kindness down: ask Nerin at the Moonreed Hut whether a spare sail patch, light as breath, would serve as a curtain for the reed door on bright mornings.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. A sail patch for the door curtain, whenever you descend.",
  "target_line": "Cirrus sends sailcloth to the marsh? Gladly. Two histories in the door, and now a little sky in it too. Tell Cirrus the hut lantern will glow through it kindly.",
  "done": "The sail patch hangs in Nerin's reed door, catching marsh light like a small patient sail, and the kettle is on for whoever crosses next.",
  "material": "kite_silk", "count": 2, "coins": 80
 },
 "moonreed_hut": {
  "target": "clover_pavilion",
  "title": "A Reed Tie for the Empty Tray",
  "ask": "Both dates are woven in, so one more kindness: ask Pippa at the Clover Pavilion whether a moonreed tie would mark the empty tray kindly, so the missing season knows its place is kept.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A moonreed tie for the empty tray, whenever your road turns homeward.",
  "target_line": "Nerin's tie for the empty tray? Gladly. Watered soil, a kept place, and neighbours' seeds for company. Tell Nerin the pavilion glows green thanks.",
  "done": "The reed tie marks the empty tray in the warm dusk light, its place kept without hurry, and Pippa waters the soil anyway.",
  "material": "wickthread", "count": 3, "coins": 74
 },
 "clover_pavilion": {
  "target": "starweft_lens",
  "title": "Seeds for the Blank Page",
  "ask": "The empty season is ours to make, so carry this upward: ask Vesper at the Starweft Lens whether a pinch of pavilion seeds may rest beside the blank last page, for the observer who gardens after watching.",
  "remind": "Vesper watches the sky from the Starweft Lens. Pavilion seeds beside the blank page, whenever you climb to the lens tower.",
  "target_line": "Pippa's seeds by my blank page? Gladly. A sky beneath a sky, and now a garden beneath the ledger. Tell her the tower lamp will keep them warm.",
  "done": "The seeds rest beside the blank page in lamplight, unplanted and unhurried, waiting for whichever observer comes next.",
  "material": "sky_dew", "count": 2, "coins": 48
 },
 "starweft_lens": {
  "target": "shellsong_vault",
  "title": "A Star Note for the Shell Archive",
  "ask": "The blank page stays blank, so pass a filled one onward: ask Tallow at the Shellsong Vault whether one dated star note may shelve beside the undated guest drawing, each keeping the other company.",
  "remind": "Tallow keeps the Shellsong Vault in the marsh. A dated star note beside the undated drawing, whenever you descend to Willowmere.",
  "target_line": "Vesper's star note in my archive? Gladly. Dated and undated side by side, in the same careful hand. Tell Vesper the archive lamp thanks the tower.",
  "done": "The star note shelves beside the guest drawing under warm lamplight, and the shells keep their echoes to themselves, mostly.",
  "material": "driftglass", "count": 1, "coins": 84
 },
 "shellsong_vault": {
  "target": "oldroot_shrine",
  "title": "A Shell for the Shrine Shelf",
  "ask": "The undated journey belongs, so carry its echo inland: ask Burdock at the Oldroot Shrine whether one smooth archive shell may rest on the shrine shelf, beside both calendars, saying nothing either way.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. One smooth shell for the shelf, whenever your road turns inland.",
  "target_line": "Tallow's shell for my shelf? Gladly. Both accounts, both banks, and now the marsh's quiet between them. Tell Tallow the shrine lamp approves.",
  "done": "The shell rests between the two calendars in the shrine's warm light, and Chorlings perch nearby through the quiet hour, free to leave whenever.",
  "material": "lantern_amber", "count": 2, "coins": 80
 },
 "oldroot_shrine": {
  "target": "nimbus_camp",
  "title": "A Root Mark for the Travelling Map",
  "ask": "Both accounts keep their place, so one more kindness skyward: ask Lark at Nimbus Camp whether a small root mark may join the travelling map where the shrine path bends, charted only as far as we can see.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A root mark for the map's bending path, whenever you climb.",
  "target_line": "Burdock's root mark on my map? Gladly. Right side up or not, the shrine bend is drawn in warm company now. Tell Burdock the campfire thanks the shrine lamp.",
  "done": "The root mark joins Lark's map by campfire light, no claim about where the tree ends, and the road home stays drawn kindly.",
  "material": "mist", "count": 3, "coins": 50
 },
 "nimbus_camp": {
  "target": "tideglass_lodge",
  "title": "A Journey Line for the Guestbook",
  "ask": "The map keeps what it can see, so carry one journey down: ask Mallow at the Tideglass Lodge whether the guestbook would take a sky crossing written as a journey, not a year, with the kettle mentioned kindly.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A sky journey for the guestbook, written as a crossing, whenever you descend.",
  "target_line": "Lark's crossing in my guestbook? Gladly. Journeys instead of years, and the kettle gets its line. Tell Lark the porch lantern stays lit for the next landing.",
  "done": "The sky crossing joins the guestbook among the marsh journeys, warm ink and all, and Mallow puts the kettle on for whoever arrives next.",
  "material": "sky_dew", "count": 2, "coins": 88
 },
 "tideglass_lodge": {
  "target": "bramble_cabin",
  "title": "A Guestbook Page for the Tally Box",
  "ask": "Rest here whenever the marsh brings you back — and carry this home: ask Alder at Bramble Cabin whether one guestbook page of crossings may rest in the tally box, a promise for the next traveler, never a debt.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A page of crossings for the tally box, whenever your road turns homeward.",
  "target_line": "Mallow's crossings in my tally box? Gladly. Journeys beside seeds, and Chorlings will hide jokes among both. Tell Mallow the cabin lamp thanks the porch lantern.",
  "done": "The guestbook page rests in the tally box under warm lamplight, crossings and seeds together, and the road home stays easy to find.",
  "material": "mist", "count": 3, "coins": 76
 }
}
## Third asks (wave 15, Chapter II Inner Roads depth): each
## hinterland resident carries one more kindness onward once their
## SECOND ask is complete (which already implies their first
## request and oral history are done). The ring turns the other
## way — woodland -> marsh -> sky — so no pairing repeats a first
## or second errand and every resident is visited exactly once.
## State lives only in flags.chests string keys
## (ch2hr_ask3_/ch2hr_met3_/ch2hr_done3_ + giver room): no new
## save fields, no schema change, old saves load untouched.
## Cozy errands only; Chorlings come and go as they please and
## nothing here settles an old mystery.
const THIRD := {
 "bramble_cabin": {
  "target": "moonreed_hut",
  "title": "A Tally Peg for the Reed Door",
  "ask": "Two lines share the tally now, so carry a third kindness marshward: ask Nerin at the Moonreed Hut whether a carved tally peg would hold the reed door kindly on bright mornings, beside Cirrus's sail patch.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. A tally peg for the reed door, whenever your road descends.",
  "target_line": "Alder's peg for my door? Gladly. Two dates, a little sky, and now a woodland peg to hold them all. Tell Alder the hut lantern glows thanks through the curtain.",
  "done": "The tally peg holds Nerin's reed door in the warm marsh light, sail patch and all, and the kettle is on for whoever crosses next.",
  "material": "bark", "count": 3, "coins": 58
 },
 "moonreed_hut": {
  "target": "starweft_lens",
  "title": "A Reed Marker for the Ledger",
  "ask": "The empty tray keeps its place, so pass one kindness skyward: ask Vesper at the Starweft Lens whether a moonreed marker would keep the ledger's place kindly, beside Pippa's seeds and the blank page.",
  "remind": "Vesper watches the sky from the Starweft Lens. A moonreed marker for the ledger, whenever you climb to the lens tower.",
  "target_line": "Nerin's marker in my ledger? Gladly. A sky beneath a sky, a garden beneath the ledger, and now the marsh holding our place. Tell Nerin the tower lamp thanks the hut.",
  "done": "The reed marker rests in Vesper's ledger under warm lamplight, the blank page still blank and unhurried, waiting for the next observer.",
  "material": "wickthread", "count": 3, "coins": 92
 },
 "starweft_lens": {
  "target": "clover_pavilion",
  "title": "A Star Chart for the Seed Trays",
  "ask": "The star note shelves kindly, so carry one chart homeward: ask Pippa at the Clover Pavilion whether a small star chart may hang above the seed trays, for seedlings that lean toward evening.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A star chart above the trays, whenever your road turns homeward.",
  "target_line": "Vesper's chart over my trays? Gladly. Watered soil below, kept places, and now a little sky to lean toward. Tell Vesper the pavilion glows green thanks.",
  "done": "The star chart hangs above Pippa's trays in the warm dusk light, and the empty tray keeps its place beneath the same kind sky.",
  "material": "sky_dew", "count": 3, "coins": 64
 },
 "clover_pavilion": {
  "target": "tideglass_lodge",
  "title": "Seedlings for the Lodge Porch",
  "ask": "The seeds rest by the blank page, so one more kindness marshward: ask Mallow at the Tideglass Lodge whether a pot of pavilion seedlings would like the porch sun, between crossings.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A pot of seedlings for the porch, whenever you descend to Willowmere.",
  "target_line": "Pippa's seedlings on my porch? Gladly. Journeys in the guestbook, green on the porch, and the kettle on. Tell Pippa the porch lantern thanks the pavilion.",
  "done": "The seedlings settle into the lodge porch sun, warm and unhurried, and Mallow waters them whenever a crossing brings her past.",
  "material": "bark", "count": 3, "coins": 62
 },
 "tideglass_lodge": {
  "target": "aether_windhouse",
  "title": "A Crossing Note for the Windhouse",
  "ask": "The guestbook page rests in the tally box, so carry one crossing skyward: ask Cirrus at the Aether Windhouse whether a marsh crossing note may pin beside the survey, both arrows still open.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A crossing note beside the survey, whenever your road climbs.",
  "target_line": "Mallow's crossing by my survey? Gladly. Marsh water, returning wind, and neither route crossed out. Tell Mallow the windhouse lantern thanks the porch.",
  "done": "The crossing note pins beside Cirrus's survey in warm lamplight, and the wind comes back by whichever arrow it pleases.",
  "material": "mist", "count": 3, "coins": 94
 },
 "aether_windhouse": {
  "target": "oldroot_shrine",
  "title": "A Wind Ribbon for the Shrine Shelf",
  "ask": "The sail patch hangs kindly, so pass one ribbon inland: ask Burdock at the Oldroot Shrine whether a wind ribbon may rest on the shrine shelf, beside both calendars and Tallow's shell.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A wind ribbon for the shelf, whenever your road turns inland.",
  "target_line": "Cirrus's ribbon for my shelf? Gladly. Both accounts, the marsh's quiet, and now the sky's. Tell Cirrus the shrine lamp approves, and Chorlings may perch nearby.",
  "done": "The wind ribbon rests between the two calendars in the shrine's warm light, saying nothing either way, and the quiet hour stays kind.",
  "material": "kite_silk", "count": 3, "coins": 96
 },
 "oldroot_shrine": {
  "target": "shellsong_vault",
  "title": "A Root Calendar Copy for the Archive",
  "ask": "The root mark joins Lark's map, so one more kindness marshward: ask Tallow at the Shellsong Vault whether a copy of the root calendar may shelve in the archive, beside the star note and the undated drawing.",
  "remind": "Tallow keeps the Shellsong Vault in the marsh. A root calendar copy for the archive, whenever you descend to Willowmere.",
  "target_line": "Burdock's calendar in my archive? Gladly. Dated, undated, and rooted, side by side in the same careful hand. Tell Burdock the archive lamp thanks the shrine.",
  "done": "The calendar copy shelves under warm lamplight, and the shells keep their echoes to themselves, mostly, while the road home stays easy to find.",
  "material": "lantern_amber", "count": 3, "coins": 66
 },
 "shellsong_vault": {
  "target": "nimbus_camp",
  "title": "A Shell Echo for the Travelling Map",
  "ask": "The shell rests on the shrine shelf, so carry its echo skyward: ask Lark at Nimbus Camp whether a small archive shell may ride with the travelling map, charted only as far as we can hear.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A shell for the travelling map, whenever you climb.",
  "target_line": "Tallow's shell with my map? Gladly. Root mark, sky crossing, and now the marsh humming along. Tell Tallow the campfire thanks the archive lamp.",
  "done": "The shell rides with Lark's map by campfire light, no claim about where the tree ends, and every road on it stays drawn kindly.",
  "material": "driftglass", "count": 2, "coins": 98
 },
 "nimbus_camp": {
  "target": "bramble_cabin",
  "title": "A Sky Line for the Seed Tally",
  "ask": "The guestbook took the sky crossing kindly, so carry one line home: ask Alder at Bramble Cabin whether the seed tally would take a sky line too, beside the windhouse line and Mallow's crossings.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A sky line for the tally, whenever your road turns homeward.",
  "target_line": "Lark's sky line in my tally? Gladly. Seeds, crossings, wind, and now the sky above them all — a promise, never a debt. Tell Lark the cabin lamp thanks the campfire.",
  "done": "The sky line joins the tally under warm lamplight, Chorlings hiding jokes among the lines, and the road home stays open for the next traveler.",
  "material": "sky_dew", "count": 3, "coins": 100
 }
}
## Fourth asks (wave 20, Chapter II Inner Roads depth): each
## hinterland resident carries one more kindness onward once
## their THIRD ask is complete. The ring turns once more so no
## pairing repeats a second or third errand and every resident
## is visited exactly once. State lives only in flags.chests
## string keys (ch2hr_ask4_/ch2hr_met4_/ch2hr_done4_ + giver
## room): no new save fields, no schema change, old saves load
## untouched. Cozy errands only; Chorlings come and go as they
## please and nothing here settles an old mystery.
const FOURTH := {
 "bramble_cabin": {
  "target": "starweft_lens",
  "title": "A Tally Line for the Blank Page",
  "ask": "Three lines share the tally now, so carry a fourth skyward: ask Vesper whether a tally line may rest beside the blank page, a promise for the next observer, never a debt.",
  "remind": "Vesper watches the sky from the Starweft Lens. A tally line beside the blank page, whenever you climb.",
  "target_line": "Alder's line by my blank page? Gladly. A sky beneath a sky, a garden beneath the ledger, and now the woodland keeping count kindly. Tell him the tower lamp thanks the cabin.",
  "done": "The tally line rests beside the blank page in lamplight, unhurried. Alder left the cabin lamp burning warm for the next traveler down the rootway.",
  "material": "wickthread", "count": 3, "coins": 104
 },
 "starweft_lens": {
  "target": "aether_windhouse",
  "title": "A Star Note for the Windhouse Survey",
  "ask": "Pippa's trays have their chart, so pass one note onward: ask Cirrus whether a dated star note may pin beside the survey, both arrows still open beneath it.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A star note beside the survey, whenever your road climbs.",
  "target_line": "Vesper's star note by my survey? Gladly. Marsh crossing, returning wind, and now the stars above both routes. Tell her the windhouse lantern thanks the tower.",
  "done": "The star note pins beside the survey in warm lamplight. Vesper left the ledger open at the blank page, waiting kindly for the next observer.",
  "material": "sky_dew", "count": 3, "coins": 108
 },
 "aether_windhouse": {
  "target": "clover_pavilion",
  "title": "A Sail Patch for the Seed Trays",
  "ask": "Burdock's shelf has its ribbon, so pass the kindness down: ask Pippa whether a spare sail patch would shade the seed trays on bright mornings, light as breath.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A sail patch for tray shade, whenever your road turns homeward.",
  "target_line": "Cirrus sends sailcloth to the pavilion? Gladly. Watered soil, a kept place, and a little sky for shade. Tell Cirrus the pavilion glows green thanks.",
  "done": "The sail patch shades Pippa's trays like a small patient sail, empty tray and all, in the warm dusk light.",
  "material": "kite_silk", "count": 2, "coins": 102
 },
 "clover_pavilion": {
  "target": "shellsong_vault",
  "title": "Seeds for the Shell Archive",
  "ask": "Mallow's porch has its seedlings, so carry a pinch marshward: ask Tallow whether pavilion seeds may shelve beside the guest drawing, for the archivist who gardens after shelving.",
  "remind": "Tallow keeps the Shellsong Vault in the marsh. Pavilion seeds for the archive shelf, whenever you descend to Willowmere.",
  "target_line": "Pippa's seeds in my archive? Gladly. Dated, undated, rooted, and now growing, side by side. Tell her the archive lamp thanks the pavilion.",
  "done": "The seeds rest on the archive shelf under warm lamplight, unplanted and unhurried, and the shells keep their echoes to themselves, mostly.",
  "material": "bark", "count": 3, "coins": 100
 },
 "shellsong_vault": {
  "target": "tideglass_lodge",
  "title": "A Shell for the Lodge Porch",
  "ask": "Lark's map carries its shell, so carry one echo home: ask Mallow whether a smooth archive shell may rest on the lodge porch, beside Pippa's seedlings, saying nothing either way.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A smooth shell for the porch, whenever you descend.",
  "target_line": "Tallow's shell on my porch? Gladly. Journeys in the guestbook, green on the porch, and the marsh humming quietly beside both. Tell Tallow the porch lantern thanks the vault.",
  "done": "The shell rests on the lodge porch in the warm evening light, seedlings beside it, and Mallow puts the kettle on for whoever arrives next.",
  "material": "driftglass", "count": 2, "coins": 106
 },
 "tideglass_lodge": {
  "target": "moonreed_hut",
  "title": "A Guestbook Crossing for the Reed Door",
  "ask": "Cirrus's survey has its crossing note, so carry one marshward: ask Nerin whether a guestbook crossing may weave into the reed door, journeys instead of years, kettle mentioned kindly.",
  "remind": "Nerin weaves reeds at the Moonreed Hut. A guestbook crossing for the reed door, whenever you descend.",
  "target_line": "Mallow's crossing in my door? Gladly. Two dates, a little sky, a woodland peg, and now a journey holding them together. Tell Mallow the hut lantern glows thanks.",
  "done": "The crossing weaves into the reed door, catching marsh light through the sail patch, and the kettle is on for whoever crosses next.",
  "material": "mist", "count": 3, "coins": 103
 },
 "moonreed_hut": {
  "target": "nimbus_camp",
  "title": "A Reed Tie for the Travelling Map",
  "ask": "Vesper's ledger has its marker, so pass one tie skyward: ask Lark whether a moonreed tie would bind the travelling map kindly, charted only as far as we can see.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A reed tie for the travelling map, whenever you climb.",
  "target_line": "Nerin's tie for my map? Gladly. Root mark, sky crossing, marsh shell, and now the reeds holding it all together. Tell Nerin the campfire thanks the hut.",
  "done": "The reed tie binds Lark's map by campfire light, no claim about where the tree ends, and every road on it stays drawn kindly.",
  "material": "wickthread", "count": 3, "coins": 105
 },
 "nimbus_camp": {
  "target": "oldroot_shrine",
  "title": "A Journey Line for the Shrine Shelf",
  "ask": "Alder's tally has its sky line, so carry one journey inland: ask Burdock whether a sky journey may rest on the shrine shelf, beside both calendars, saying nothing either way.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A journey line for the shelf, whenever your road turns inland.",
  "target_line": "Lark's journey on my shelf? Gladly. Both accounts, the marsh's quiet, the sky's, and now the road between them. Tell Lark the shrine lamp approves, and Chorlings may perch nearby.",
  "done": "The journey line rests between the two calendars in the shrine's warm light, and the quiet hour stays kind for whoever rests there.",
  "material": "sky_dew", "count": 3, "coins": 107
 },
 "oldroot_shrine": {
  "target": "bramble_cabin",
  "title": "A Root Mark for the Seed Tally",
  "ask": "Tallow's archive has the calendar copy, so carry one mark home: ask Alder whether a root mark may join the seed tally, beside the windhouse line, the crossings and the sky.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A root mark for the tally, whenever your road turns homeward.",
  "target_line": "Burdock's root mark in my tally? Gladly. Seeds, crossings, wind, sky, and now the roots beneath them all — a promise, never a debt. Tell Burdock the cabin lamp thanks the shrine.",
  "done": "The root mark joins the tally under warm lamplight, Chorlings hiding jokes among the lines, and the road home stays open for the next traveler.",
  "material": "bark", "count": 3, "coins": 101
 },
}
## Fifth asks (wave 24): one more kindness per resident,
## chain-gated on their own fourth ask, to a neighbour no
## earlier round sent them to. State lives only in
## flags.chests string keys (ch2hr_ask5_/ch2hr_met5_/
## ch2hr_done5_ + giver room): no new save fields.
const FIFTH := {
 "bramble_cabin": {
  "target": "oldroot_shrine",
  "title": "Tally Line for Burdock, Passed Onward",
  "ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Burdock at the Oldroot Shrine calendars: a tally line, a promise and never a debt is theirs, with thanks and no hurry attached.",
  "remind": "Burdock keeps the Oldroot Shrine calendars. A tally line, a promise and never a debt for them, whenever your road passes kindly.",
  "target_line": "Alder's gift, carried onward? Gladly. Tell Alder the lamp here glows thanks, and the kettle is already thinking about it.",
  "done": "The gift rests at the Oldroot Shrine calendars in warm lamplight, received like it was always expected. Alder left a lamp burning for the road home.",
  "material": "wickthread", "count": 2, "coins": 118
 },
 "clover_pavilion": {
  "target": "aether_windhouse",
  "title": "Pavilion Seeds for Cirrus, Passed Onward",
  "ask": "One more kindness, to a door I have not sent you to before: ask Cirrus at the Aether Windhouse survey whether a pinch of pavilion seeds would serve, from my hands to theirs by way of yours.",
  "remind": "Cirrus at the Aether Windhouse survey. Ask whether a pinch of pavilion seeds would serve, whenever you pass.",
  "target_line": "From Pippa, by your carrying? Then yes, gladly. Tell Pippa thanks travels back the same road it came.",
  "done": "It serves, and then some: the Aether Windhouse survey looks kinder for it in the evening light, and Pippa chalked the kindness done without keeping score.",
  "material": "feather", "count": 3, "coins": 119
 },
 "oldroot_shrine": {
  "target": "starweft_lens",
  "title": "Root Mark for Vesper, Passed Onward",
  "ask": "The chain of small kindnesses should not stop at my door. Tell Vesper, who keeps the Starweft Lens ledger, that a root mark from the shrine shelf waits for them whenever the road is kind.",
  "remind": "Vesper keeps the Starweft Lens ledger. Word that a root mark from the shrine shelf waits, no hurry on it.",
  "target_line": "Burdock thought of us? Then the day improves. Tell Burdock the thanks here are warm and the bench is dry.",
  "done": "Word delivered and gift received at the Starweft Lens ledger, both readings of the day kept side by side. Burdock put the warm kettle on for whoever arrives next.",
  "material": "mist", "count": 2, "coins": 120
 },
 "aether_windhouse": {
  "target": "nimbus_camp",
  "title": "Sail Patch for Lark, Passed Onward",
  "ask": "Pass this onward for me: a spare sail patch, light as breath, for Lark at Nimbus Camp and the travelling map. A kindness received is only finished when it is moving again.",
  "remind": "Lark at Nimbus Camp and the travelling map. A spare sail patch, light as breath, passed onward whenever your road bends there.",
  "target_line": "Passed onward from Cirrus? That is the best kind. Tell Cirrus it landed soft and the lamp here answers theirs.",
  "done": "The kindness landed soft at Nimbus Camp and the travelling map and is already being talked of as something to pass on. Cirrus smiled and left the light on.",
  "material": "lantern_amber", "count": 3, "coins": 121
 },
 "starweft_lens": {
  "target": "moonreed_hut",
  "title": "Star Note for Nerin, Passed Onward",
  "ask": "A new pairing, then, and a glad one: carry a dated star note to Nerin at the Moonreed Hut reed door, and tell them it comes with the whole road's thanks behind it.",
  "remind": "Nerin keeps the Moonreed Hut reed door. A dated star note for them, with the road's thanks.",
  "target_line": "For us, from Vesper? Gladly, and tell Vesper the thanks go back with interest paid in lamplight.",
  "done": "Received with interest at the Moonreed Hut reed door: thanks, lamplight, and a promise to pass the next kindness on. Vesper counts that a fair trade.",
  "material": "bark", "count": 2, "coins": 122
 },
 "nimbus_camp": {
  "target": "shellsong_vault",
  "title": "Journey Line for Tallow, Passed Onward",
  "ask": "Do not let the kindness cool at my threshold. Ask Tallow at the Shellsong Vault archive to accept a journey line from the sky roads, neighbour to neighbour, the way these roads were meant to work.",
  "remind": "Tallow at the Shellsong Vault archive. Neighbour to neighbour: a journey line from the sky roads, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark? Accepted with both hands. Tell Lark our door answers theirs, always.",
  "done": "Accepted with both hands at the Shellsong Vault archive, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "stew", "count": 1, "coins": 123
 },
 "moonreed_hut": {
  "target": "tideglass_lodge",
  "title": "Reed Tie for Mallow, Passed Onward",
  "ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Mallow at the Tideglass Lodge guestbook: a moonreed tie, woven high-water strong is theirs, with thanks and no hurry attached.",
  "remind": "Mallow keeps the Tideglass Lodge guestbook. A moonreed tie, woven high-water strong for them, whenever your road passes kindly.",
  "target_line": "Nerin's gift, carried onward? Gladly. Tell Nerin the lamp here glows thanks, and the kettle is already thinking about it.",
  "done": "The gift rests at the Tideglass Lodge guestbook in warm lamplight, received like it was always expected. Nerin left a lamp burning for the road home.",
  "material": "wickthread", "count": 2, "coins": 124
 },
 "shellsong_vault": {
  "target": "bramble_cabin",
  "title": "Archive Shell for Alder, Passed Onward",
  "ask": "One more kindness, to a door I have not sent you to before: ask Alder at Bramble Cabin and the seed tally whether a smooth archive shell would serve, from my hands to theirs by way of yours.",
  "remind": "Alder at Bramble Cabin and the seed tally. Ask whether a smooth archive shell would serve, whenever you pass.",
  "target_line": "From Tallow, by your carrying? Then yes, gladly. Tell Tallow thanks travels back the same road it came.",
  "done": "It serves, and then some: Bramble Cabin and the seed tally looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score.",
  "material": "feather", "count": 3, "coins": 125
 },
 "tideglass_lodge": {
  "target": "clover_pavilion",
  "title": "Guestbook Crossing for Pippa, Passed Onward",
  "ask": "The chain of small kindnesses should not stop at my door. Tell Pippa, who keeps the Clover Pavilion seed trays, that a guestbook crossing, journeys instead of years waits for them whenever the road is kind.",
  "remind": "Pippa keeps the Clover Pavilion seed trays. Word that a guestbook crossing, journeys instead of years waits, no hurry on it.",
  "target_line": "Mallow thought of us? Then the day improves. Tell Mallow the thanks here are warm and the bench is dry.",
  "done": "Word delivered and gift received at the Clover Pavilion seed trays, both readings of the day kept side by side. Mallow put the warm kettle on for whoever arrives next.",
  "material": "mist", "count": 2, "coins": 126
 },
}
## Sixth asks (wave 25): one more kindness per resident,
## chain-gated on their own fifth ask, to a neighbour no
## earlier round sent them to. State lives only in
## flags.chests string keys (ch2hr_ask6_/ch2hr_met6_/
## ch2hr_done6_ + giver room): no new save fields.
const SIXTH := {
 "bramble_cabin": {
  "target": "clover_pavilion",
  "title": "Seed Tally for Pippa, Sixth Ask",
  "ask": "One more kindness, then, and a glad one: carry a tally line, a promise and never a debt to Pippa at the Clover Pavilion seed trays, and tell them it comes with thanks and no hurry attached.",
  "remind": "Pippa at the Clover Pavilion seed trays. A tally line, a promise and never a debt for them, whenever your road passes kindly.",
  "target_line": "From Alder, by your carrying? Then yes, gladly. Tell Alder thanks travels back the same road it came, and the lamp here is lit for the walk home.",
  "done": "It rests at the Clover Pavilion seed trays in warm lamplight, received like it was always expected. Alder left a lamp burning for the road home.",
  "material": "wickthread", "count": 2, "coins": 132
 },
 "clover_pavilion": {
  "target": "bramble_cabin",
  "title": "Pavilion Seeds for Alder, Sixth Ask",
  "ask": "One more door I have not sent you to: ask Alder at Bramble Cabin and the seed tally whether a pinch of pavilion seeds would serve, from my hands to theirs by way of yours.",
  "remind": "Alder at Bramble Cabin and the seed tally. Ask whether a pinch of pavilion seeds would serve, whenever you pass.",
  "target_line": "Pippa thought of us? Then the day improves. Tell Pippa the thanks here are warm, the bench is dry, and the kettle is on.",
  "done": "It serves, and then some: Bramble Cabin and the seed tally looks kinder for it in the evening light, and Pippa chalked the kindness done without keeping score, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 133
 },
 "oldroot_shrine": {
  "target": "aether_windhouse",
  "title": "Root Mark for Cirrus, Sixth Ask",
  "ask": "The chain of small kindnesses should not stop at my door. Tell Cirrus, who keeps the Aether Windhouse survey, that a root mark from the shrine shelf waits for them whenever the road is kind.",
  "remind": "Cirrus keeps the Aether Windhouse survey. Word that a root mark from the shrine shelf waits, no hurry on it.",
  "target_line": "Passed onward from Burdock? That is the best kind. Tell Burdock it landed soft and the lamp here answers theirs.",
  "done": "Word delivered and gift received at the Aether Windhouse survey, both readings of the day kept side by side. Burdock put the warm kettle on for whoever arrives next, by lamplight.",
  "material": "mist", "count": 2, "coins": 134
 },
 "aether_windhouse": {
  "target": "shellsong_vault",
  "title": "Sail Patch for Tallow, Sixth Ask",
  "ask": "One more kindness, then, and a glad one: carry a spare sail patch, light as breath to Tallow at the Shellsong Vault archive, and tell them it comes with thanks and no hurry attached.",
  "remind": "Tallow at the Shellsong Vault archive. A spare sail patch, light as breath for them, whenever your road passes kindly.",
  "target_line": "From Cirrus, by your carrying? Then yes, gladly. Tell Cirrus thanks travels back the same road it came, and the lamp here is lit for the walk home.",
  "done": "It rests at the Shellsong Vault archive in warm lamplight, received like it was always expected. Cirrus left a lamp burning for the road home.",
  "material": "lantern_amber", "count": 3, "coins": 135
 },
 "starweft_lens": {
  "target": "tideglass_lodge",
  "title": "Star Note for Mallow, Sixth Ask",
  "ask": "One more door I have not sent you to: ask Mallow at the Tideglass Lodge guestbook whether a dated star note would serve, from my hands to theirs by way of yours.",
  "remind": "Mallow at the Tideglass Lodge guestbook. Ask whether a dated star note would serve, whenever you pass.",
  "target_line": "Vesper thought of us? Then the day improves. Tell Vesper the thanks here are warm, the bench is dry, and the kettle is on.",
  "done": "It serves, and then some: the Tideglass Lodge guestbook looks kinder for it in the evening light, and Vesper chalked the kindness done without keeping score, under a steady lamp.",
  "material": "bark", "count": 2, "coins": 136
 },
 "nimbus_camp": {
  "target": "starweft_lens",
  "title": "Journey Line for Vesper, Sixth Ask",
  "ask": "The chain of small kindnesses should not stop at my door. Tell Vesper, who keeps the Starweft Lens ledger, that a journey line from the sky roads waits for them whenever the road is kind.",
  "remind": "Vesper keeps the Starweft Lens ledger. Word that a journey line from the sky roads waits, no hurry on it.",
  "target_line": "Passed onward from Lark? That is the best kind. Tell Lark it landed soft and the lamp here answers theirs.",
  "done": "Word delivered and gift received at the Starweft Lens ledger, both readings of the day kept side by side. Lark put the warm kettle on for whoever arrives next, by lamplight.",
  "material": "stew", "count": 1, "coins": 137
 },
 "moonreed_hut": {
  "target": "oldroot_shrine",
  "title": "Reed Tie for Burdock, Sixth Ask",
  "ask": "One more kindness, then, and a glad one: carry a moonreed tie, woven high-water strong to Burdock at the Oldroot Shrine calendars, and tell them it comes with thanks and no hurry attached.",
  "remind": "Burdock at the Oldroot Shrine calendars. A moonreed tie, woven high-water strong for them, whenever your road passes kindly.",
  "target_line": "From Nerin, by your carrying? Then yes, gladly. Tell Nerin thanks travels back the same road it came, and the lamp here is lit for the walk home.",
  "done": "It rests at the Oldroot Shrine calendars in warm lamplight, received like it was always expected. Nerin left a lamp burning for the road home.",
  "material": "wickthread", "count": 2, "coins": 138
 },
 "shellsong_vault": {
  "target": "moonreed_hut",
  "title": "Archive Shell for Nerin, Sixth Ask",
  "ask": "One more door I have not sent you to: ask Nerin at the Moonreed Hut reed door whether a smooth archive shell would serve, from my hands to theirs by way of yours.",
  "remind": "Nerin at the Moonreed Hut reed door. Ask whether a smooth archive shell would serve, whenever you pass.",
  "target_line": "Tallow thought of us? Then the day improves. Tell Tallow the thanks here are warm, the bench is dry, and the kettle is on.",
  "done": "It serves, and then some: the Moonreed Hut reed door looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 139
 },
 "tideglass_lodge": {
  "target": "nimbus_camp",
  "title": "Guestbook Crossing for Lark, Sixth Ask",
  "ask": "The chain of small kindnesses should not stop at my door. Tell Lark, who keeps Nimbus Camp and the travelling map, that a guestbook crossing, journeys instead of years waits for them whenever the road is kind.",
  "remind": "Lark keeps Nimbus Camp and the travelling map. Word that a guestbook crossing, journeys instead of years waits, no hurry on it.",
  "target_line": "Passed onward from Mallow? That is the best kind. Tell Mallow it landed soft and the lamp here answers theirs.",
  "done": "Word delivered and gift received at Nimbus Camp and the travelling map, both readings of the day kept side by side. Mallow put the warm kettle on for whoever arrives next, by lamplight.",
  "material": "mist", "count": 2, "coins": 140
 },
}
## Seventh asks (wave 29): one more kindness per resident,
## chain-gated on their own sixth ask, to a neighbour no
## earlier round sent them to. State lives only in
## flags.chests string keys (ch2hr_ask7_/ch2hr_met7_/
## ch2hr_done7_ + giver room): no new save fields.
const SEVENTH := {
 "bramble_cabin": {
  "target": "nimbus_camp",
  "title": "Seed Tally for Lark, Seventh Ask",
  "ask": "One more kindness, to a door I have not sent you to: ask Lark at Nimbus Camp whether a tally line, a promise and never a debt, may join the travelling map's margin, charted only as far as we can see.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A tally line for the map's margin, whenever your road climbs to the campfire.",
  "target_line": "Alder's tally line on my map? Gladly. Seeds, crossings, wind, and now a promise in the margin. Tell Alder the campfire thanks the cabin lamp.",
  "done": "The tally line rests in the map's margin by campfire light, no claim about where the tree ends. Alder left the cabin lamp burning warm for the next traveler.",
  "material": "wickthread", "count": 2, "coins": 146
 },
 "clover_pavilion": {
  "target": "moonreed_hut",
  "title": "Pavilion Seeds for Nerin, Seventh Ask",
  "ask": "One more door I have not sent you to: ask Nerin at the Moonreed Hut whether a pinch of pavilion seeds would serve by the reed door, from my hands to theirs by way of yours, with thanks and no hurry.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. Pavilion seeds for the reed door, whenever your road descends.",
  "target_line": "Pippa's seeds by my door? Gladly. Two dates woven in, a little sky, and now a garden coming. Tell Pippa the hut lantern glows thanks.",
  "done": "The seeds rest by Nerin's reed door in the warm marsh light, sail patch and tally peg keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 147
 },
 "oldroot_shrine": {
  "target": "tideglass_lodge",
  "title": "Root Mark for Mallow, Seventh Ask",
  "ask": "The chain of small kindnesses should not stop at my door. Tell Mallow, who keeps the Tideglass Lodge guestbook, that a root mark from the shrine shelf waits for them whenever the road is kind.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. Word that a root mark from the shrine shelf waits, no hurry on it.",
  "target_line": "Burdock thought of us? Then the day improves. Journeys in the guestbook, and now roots beside them. Tell Burdock the porch lantern thanks the shrine.",
  "done": "Word delivered and gift received at the Tideglass Lodge guestbook, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 148
 },
 "aether_windhouse": {
  "target": "bramble_cabin",
  "title": "Sail Patch for Alder, Seventh Ask",
  "ask": "One more kindness, then, and a glad one: carry a spare sail patch, light as breath, to Alder at Bramble Cabin, and tell him it comes with thanks and no hurry attached, both arrows still open.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A sail patch, light as breath, whenever your road turns homeward.",
  "target_line": "Cirrus sends sailcloth to the woodland? Gladly. Journeys beside seeds, and now a little sky in the tally box. Tell Cirrus the cabin lamp thanks the windhouse.",
  "done": "It rests at Bramble Cabin in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "lantern_amber", "count": 3, "coins": 149
 },
 "starweft_lens": {
  "target": "oldroot_shrine",
  "title": "Star Note for Burdock, Seventh Ask",
  "ask": "One more door I have not sent you to: ask Burdock at the Oldroot Shrine whether a dated star note would serve on the shrine shelf, beside both calendars, saying nothing either way.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A dated star note for the shelf, whenever your road turns inland.",
  "target_line": "Vesper's star note for my shelf? Gladly. Both accounts, both banks, and now the sky's quiet between them. Tell Vesper the shrine lamp approves.",
  "done": "It serves, and then some: the shrine shelf looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "bark", "count": 2, "coins": 150
 },
 "nimbus_camp": {
  "target": "clover_pavilion",
  "title": "Journey Line for Pippa, Seventh Ask",
  "ask": "Do not let the kindness cool at my threshold. Ask Pippa at the Clover Pavilion seed trays to accept a journey line from the sky roads, neighbour to neighbour, the way these roads were meant to work.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. Neighbour to neighbour: a journey line from the sky roads, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark? Accepted with both hands. Watered soil, kept places, and a sky journey among them. Tell Lark the pavilion glows green thanks.",
  "done": "Accepted with both hands at the Clover Pavilion seed trays, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "stew", "count": 1, "coins": 151
 },
 "moonreed_hut": {
  "target": "shellsong_vault",
  "title": "Reed Tie for Tallow, Seventh Ask",
  "ask": "One more kindness, then, and a glad one: carry a moonreed tie, woven high-water strong, to Tallow at the Shellsong Vault archive, and tell them it comes with thanks and no hurry attached.",
  "remind": "Tallow keeps the Shellsong Vault in the marsh. A moonreed tie, woven high-water strong, whenever your road passes kindly.",
  "target_line": "From Nerin, by your carrying? Then yes, gladly. Dated and undated side by side, and now the marsh tying them kindly. Tell Nerin the archive lamp thanks the hut.",
  "done": "It rests at the Shellsong Vault archive in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "wickthread", "count": 2, "coins": 152
 },
 "shellsong_vault": {
  "target": "aether_windhouse",
  "title": "Archive Shell for Cirrus, Seventh Ask",
  "ask": "One more door I have not sent you to: ask Cirrus at the Aether Windhouse whether a smooth archive shell would serve beside the survey, from my hands to theirs by way of yours.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A smooth archive shell beside the survey, whenever your road climbs.",
  "target_line": "Tallow's shell by my survey? Gladly. Marsh water, returning wind, and neither route crossed out. Tell Tallow the windhouse lantern thanks the archive.",
  "done": "It serves, and then some: the survey looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 153
 },
 "tideglass_lodge": {
  "target": "starweft_lens",
  "title": "Guestbook Crossing for Vesper, Seventh Ask",
  "ask": "The chain of small kindnesses should not stop at my door. Tell Vesper, who keeps the Starweft Lens ledger, that a guestbook crossing, journeys instead of years, waits for them whenever the road is kind.",
  "remind": "Vesper watches the sky from the Starweft Lens. Word that a guestbook crossing waits, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow? That is the best kind. A sky beneath a sky, and a crossing beside the blank page. Tell Mallow the tower lamp thanks the porch.",
  "done": "Word delivered and gift received at the Starweft Lens ledger, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 154
 },
}
## Eighth asks (wave 30): one more kindness per resident,
## chain-gated on their own seventh ask, to a neighbour no
## round since the second sent them to; after this round each
## resident has exactly one such door left. State lives only
## in flags.chests string keys (ch2hr_ask8_/ch2hr_met8_/
## ch2hr_done8_ + giver room): no new save fields.
const EIGHTH := {
 "bramble_cabin": {
  "target": "shellsong_vault",
  "title": "Tally Peg for Tallow, Eighth Ask",
  "ask": "One more kindness, to a door I have not sent you to since the second round began: ask Tallow at the Shellsong Vault whether a tally peg from my grandfather's box may rest in the archive, a promise and never a debt, dated or not as they please.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A tally peg from the cabin box, whenever your road descends to the shell shelves.",
  "target_line": "Alder's tally peg for my archive? Gladly. Dated and undated side by side, and now a promise among them. Tell Alder the archive lamp thanks the cabin.",
  "done": "The tally peg rests in the Shellsong Vault archive in warm lamplight, received like it was always expected. Alder left the cabin lamp burning for the next traveler.",
  "material": "bark", "count": 2, "coins": 155
 },
 "clover_pavilion": {
  "target": "nimbus_camp",
  "title": "Pavilion Cutting for Lark, Eighth Ask",
  "ask": "One more door I have not sent you to: ask Lark at Nimbus Camp whether a pavilion cutting in a damp cloth would serve by the campfire, from my seed trays to the travelling map's edge, with thanks and no hurry.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A pavilion cutting for the campfire's edge, whenever your road climbs to the tents.",
  "target_line": "Pippa's cutting by my campfire? Gladly. Seeds, crossings, wind, and now a garden at the map's edge. Tell Pippa the campfire thanks the pavilion.",
  "done": "The cutting rests by Lark's campfire in warm light, tally line and journey line keeping it company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "stew", "count": 1, "coins": 156
 },
 "oldroot_shrine": {
  "target": "clover_pavilion",
  "title": "Shrine Ribbon for Pippa, Eighth Ask",
  "ask": "The chain of small kindnesses should not stop at my door. Tell Pippa, who tends the Clover Pavilion seed trays, that a shrine ribbon waits for the trays whenever the road is kind, both calendars agreeing it is a good day for one.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. Word that a shrine ribbon waits for the trays, no hurry on it at all.",
  "target_line": "Burdock thought of the trays? Then the day improves. Watered soil, kept places, and now a ribbon from the shrine. Tell Burdock the pavilion glows green thanks.",
  "done": "Word delivered and ribbon received at the Clover Pavilion seed trays, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "feather", "count": 3, "coins": 157
 },
 "aether_windhouse": {
  "target": "tideglass_lodge",
  "title": "Sailcloth Square for Mallow, Eighth Ask",
  "ask": "One more kindness, then, and a glad one: carry a sailcloth square, light as breath, to Mallow at the Tideglass Lodge for the guestbook table, and tell them it comes with thanks and no hurry attached, both arrows still open.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A sailcloth square for the guestbook table, whenever your road descends kindly.",
  "target_line": "Cirrus sends sailcloth to the marsh? Gladly. Journeys in the guestbook, and now a little sky on the table. Tell Cirrus the porch lantern thanks the windhouse.",
  "done": "It rests on the Tideglass Lodge guestbook table in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "mist", "count": 2, "coins": 158
 },
 "starweft_lens": {
  "target": "bramble_cabin",
  "title": "Dated Star Note for Alder, Eighth Ask",
  "ask": "One more door I have not sent you to: ask Alder at Bramble Cabin whether a dated star note would serve in the tally box, beside the seed counts, saying nothing either way about the seasons it watched.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A dated star note for the tally box, whenever your road turns homeward.",
  "target_line": "Vesper's star note for my tally box? Gladly. Seeds, journeys, a little sky, and now the stars counted kindly. Tell Vesper the cabin lamp approves.",
  "done": "It serves, and then some: the tally box looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "wickthread", "count": 2, "coins": 159
 },
 "nimbus_camp": {
  "target": "moonreed_hut",
  "title": "Campfire Journey Line for Nerin, Eighth Ask",
  "ask": "Do not let the kindness cool at my threshold. Ask Nerin at the Moonreed Hut to accept a journey line from the campfire chart, neighbour to neighbour, the way these roads were meant to work, woven in or pinned up as they please.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. A campfire journey line, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark? Accepted with both hands. Two dates woven in, and now a sky journey among them. Tell Lark the hut lantern glows thanks.",
  "done": "Accepted with both hands at the Moonreed Hut reed door, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "lantern_amber", "count": 2, "coins": 160
 },
 "moonreed_hut": {
  "target": "aether_windhouse",
  "title": "Reed Tie for Cirrus, Eighth Ask",
  "ask": "One more kindness, then, and a glad one: carry a moonreed tie, woven high-water strong, to Cirrus at the Aether Windhouse for the spare sail bundle, and tell them it comes with thanks and no hurry attached.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A moonreed tie for the spare sail bundle, whenever your road climbs kindly.",
  "target_line": "From Nerin, by your carrying? Then yes, gladly. Marsh water, returning wind, and neither route crossed out. Tell Nerin the windhouse lantern thanks the hut.",
  "done": "It rests at the Aether Windhouse sail bundle in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "bark", "count": 2, "coins": 161
 },
 "shellsong_vault": {
  "target": "starweft_lens",
  "title": "Archive Shell for Vesper, Eighth Ask",
  "ask": "One more door I have not sent you to: ask Vesper at the Starweft Lens whether a smooth archive shell would serve beside the ledger, from my hands to theirs by way of yours, its journey undated and welcome anyway.",
  "remind": "Vesper watches the sky from the Starweft Lens. A smooth archive shell beside the ledger, whenever your road climbs to the tower.",
  "target_line": "Tallow's shell by my ledger? Gladly. A sky beneath a sky, and a shell beside the blank page. Tell Tallow the tower lamp thanks the archive.",
  "done": "It serves, and then some: the ledger shelf looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 162
 },
 "tideglass_lodge": {
  "target": "oldroot_shrine",
  "title": "Guestbook Crossing for Burdock, Eighth Ask",
  "ask": "The chain of small kindnesses should not stop at my door. Tell Burdock, who keeps the Oldroot Shrine shelf, that a guestbook crossing, journeys instead of years, waits for them whenever the road is kind.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. Word that a guestbook crossing waits, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow? That is the best kind. Both accounts, both banks, and a crossing beside them. Tell Mallow the shrine lamp thanks the porch.",
  "done": "Word delivered and gift received at the Oldroot Shrine shelf, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 163
 },
}
## Ninth asks (wave 31): the final door for every resident --
## chain-gated on their own eighth ask, to the one neighbour
## no round since the second sent them to. After this round
## each resident has sent a kindness to every other resident
## exactly once across rounds two to nine. State lives only
## in flags.chests string keys (ch2hr_ask9_/ch2hr_met9_/
## ch2hr_done9_ + giver room): no new save fields.
const NINTH := {
 "bramble_cabin": {
  "target": "tideglass_lodge",
  "title": "Tally Line for Mallow, Ninth Ask",
  "ask": "The last door I had not sent you to, and a glad one: ask Mallow at the Tideglass Lodge whether a tally line from my grandfather's box, a promise and never a debt, may rest in the guestbook margin, journeys beside seeds.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A tally line for the guestbook margin, the last door of the round, whenever your road descends kindly.",
  "target_line": "Alder's tally line in my guestbook? Gladly. Journeys instead of years, and now seeds beside them. Tell Alder the porch lantern thanks the cabin.",
  "done": "The tally line rests in the guestbook margin in warm lamplight, every door of the round now visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "wickthread", "count": 2, "coins": 164
 },
 "clover_pavilion": {
  "target": "oldroot_shrine",
  "title": "Pavilion Seeds for Burdock, Ninth Ask",
  "ask": "One last door I have not sent you to: ask Burdock at the Oldroot Shrine whether a pinch of pavilion seeds would serve along the shrine shelf edge, both calendars agreeing it is a good day for them.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. Pavilion seeds for the shelf edge, whenever your road turns inland.",
  "target_line": "Pippa's seeds on my shelf? Gladly. Both accounts, both banks, and now a garden coming. Tell Pippa the shrine lamp glows thanks.",
  "done": "The seeds rest along the shrine shelf edge in warm light, star note and ribbon keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 165
 },
 "oldroot_shrine": {
  "target": "moonreed_hut",
  "title": "Root Mark for Nerin, Ninth Ask",
  "ask": "The chain of small kindnesses should not stop at my door, and this is its last unvisited one: tell Nerin, who weaves reeds at the Moonreed Hut, that a root mark from the shrine shelf waits for the reed door whenever the road is kind.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. Word that a root mark waits for the reed door, no hurry on it at all.",
  "target_line": "Burdock thought of my door? Then the day improves. Two dates woven in, a sky journey, and now roots beside them. Tell Burdock the hut lantern thanks the shrine.",
  "done": "Word delivered and gift received at the Moonreed Hut reed door, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 166
 },
 "aether_windhouse": {
  "target": "starweft_lens",
  "title": "Sail Patch for Vesper, Ninth Ask",
  "ask": "One last kindness, then, and a glad one: carry a spare sail patch, light as breath, to Vesper at the Starweft Lens for the ledger cover, and tell them it comes with thanks and no hurry attached, both arrows still open.",
  "remind": "Vesper watches the sky from the Starweft Lens. A sail patch for the ledger cover, whenever your road climbs to the tower.",
  "target_line": "Cirrus sends sailcloth to the tower? Gladly. A sky beneath a sky, and now a little wind in the ledger. Tell Cirrus the tower lamp thanks the windhouse.",
  "done": "It rests on the Starweft Lens ledger in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "stew", "count": 1, "coins": 167
 },
 "starweft_lens": {
  "target": "nimbus_camp",
  "title": "Star Note for Lark, Ninth Ask",
  "ask": "The last door I have not sent you to: ask Lark at Nimbus Camp whether a dated star note would serve in the travelling map's margin, beside the tally line, saying nothing either way about where the tree ends.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A dated star note for the map's margin, whenever your road climbs to the campfire.",
  "target_line": "Vesper's star note on my map? Gladly. Seeds, crossings, wind, and now the stars counted kindly. Tell Vesper the campfire thanks the tower.",
  "done": "It serves, and then some: the map's margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "feather", "count": 3, "coins": 168
 },
 "nimbus_camp": {
  "target": "aether_windhouse",
  "title": "Journey Line for Cirrus, Ninth Ask",
  "ask": "Do not let the kindness cool at my threshold, not on its last door: ask Cirrus at the Aether Windhouse to accept a journey line from the campfire chart for the survey margin, neighbour to neighbour, neither route crossed out.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A campfire journey line for the survey margin, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark? Accepted with both hands. Marsh water, returning wind, and now a sky journey among them. Tell Lark the windhouse lantern glows thanks.",
  "done": "Accepted with both hands at the Aether Windhouse survey, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "mist", "count": 2, "coins": 169
 },
 "moonreed_hut": {
  "target": "bramble_cabin",
  "title": "Reed Tie for Alder, Ninth Ask",
  "ask": "One last kindness, then, and a glad one: carry a moonreed tie, woven high-water strong, to Alder at Bramble Cabin for the tally box, and tell them it comes with thanks and no hurry attached.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A moonreed tie for the tally box, whenever your road turns homeward.",
  "target_line": "From Nerin, by your carrying? Then yes, gladly. Journeys beside seeds, and now the marsh tying them kindly. Tell Nerin the cabin lamp thanks the hut.",
  "done": "It rests at Bramble Cabin in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "wickthread", "count": 2, "coins": 170
 },
 "shellsong_vault": {
  "target": "clover_pavilion",
  "title": "Archive Shell for Pippa, Ninth Ask",
  "ask": "The last door I have not sent you to: ask Pippa at the Clover Pavilion whether a smooth archive shell would serve among the seed trays, from my hands to theirs by way of yours, its journey undated and welcome anyway.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A smooth archive shell for the trays, whenever your road descends to the garden.",
  "target_line": "Tallow's shell among my trays? Gladly. Watered soil, kept places, and now the marsh keeping company. Tell Tallow the pavilion glows green thanks.",
  "done": "It serves, and then some: the seed trays look kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 171
 },
 "tideglass_lodge": {
  "target": "shellsong_vault",
  "title": "Guestbook Crossing for Tallow, Ninth Ask",
  "ask": "The chain of small kindnesses should not stop at my door, and this is its last unvisited one: tell Tallow, who keeps the Shellsong Vault archive, that a guestbook crossing, journeys instead of years, waits for the archive shelf whenever the road is kind.",
  "remind": "Tallow keeps the Shellsong Vault in the marsh. Word that a guestbook crossing waits for the archive shelf, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow? That is the best kind. Dated and undated side by side, and a crossing beside them. Tell Mallow the archive lamp thanks the porch.",
  "done": "Word delivered and gift received at the Shellsong Vault archive, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 172
 },
}
## Tenth asks (wave 42): second visits begin -- rounds two
## to nine sent every resident to every other door exactly
## once, so the tenth ask returns each giver to the door
## their second ask first sent you to, the longest-ago
## kindness, chain-gated on their own ninth ask. Targets
## once, none repeats the giver's ninth door. State lives
## only in flags.chests string keys (ch2hr_ask10_/
## ch2hr_met10_/ch2hr_done10_ + giver room): no new save
## fields, no mystery answered.
const TENTH := {
 "bramble_cabin": {
  "target": "aether_windhouse",
  "title": "Tally Line for Cirrus, Tenth Ask",
  "ask": "Second visits begin at the door my second ask first sent you to: ask Cirrus at the Aether Windhouse whether a tally line from my grandfather's box may rest in the survey margin, a promise and never a debt, both arrows still open.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A tally line for the survey margin, a second visit to a glad door, whenever your road climbs kindly.",
  "target_line": "Alder's tally line in my survey? Gladly. The wind returns, the tally returns, and both routes stay open. Tell Alder the windhouse lantern thanks the cabin.",
  "done": "The tally line rests in the survey margin in warm lamplight, the first door of the second round visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "wickthread", "count": 2, "coins": 173
 },
 "clover_pavilion": {
  "target": "starweft_lens",
  "title": "Pavilion Seeds for Vesper, Tenth Ask",
  "ask": "Second visits begin where my second ask first sent you: ask Vesper at the Starweft Lens whether a pinch of pavilion seeds would serve along the ledger shelf edge, both calendars agreeing it is a good day for them.",
  "remind": "Vesper watches the sky from the Starweft Lens. Pavilion seeds for the ledger shelf, a second visit to a glad door, whenever your road climbs to the tower.",
  "target_line": "Pippa's seeds on my shelf again? Gladly. Both accounts, both banks, and a garden coming twice over. Tell Pippa the tower lamp glows thanks.",
  "done": "The seeds rest along the ledger shelf edge in warm light, star note and ribbon keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 174
 },
 "oldroot_shrine": {
  "target": "nimbus_camp",
  "title": "Root Mark for Lark, Tenth Ask",
  "ask": "The chain of small kindnesses comes round again, beginning at my second ask's door: tell Lark at Nimbus Camp that a root mark from the shrine shelf waits for the travelling map's margin whenever the road is kind.",
  "remind": "Lark charts the sky roads from Nimbus Camp. Word that a root mark waits for the map's margin, a second visit, no hurry on it at all.",
  "target_line": "Burdock thought of my door again? Then the day improves twice. Two dates woven in, and now roots beside the stars. Tell Burdock the campfire thanks the shrine.",
  "done": "Word delivered and gift received at Nimbus Camp, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 175
 },
 "aether_windhouse": {
  "target": "moonreed_hut",
  "title": "Sail Patch for Nerin, Tenth Ask",
  "ask": "Second visits begin at the door my second ask first sent you to: carry a spare sail patch, light as breath, to Nerin at the Moonreed Hut for the reed door's weather edge, with thanks and no hurry attached.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. A sail patch for the reed door, a second visit to a glad door, whenever your road descends kindly.",
  "target_line": "Cirrus sends sailcloth to the marsh again? Gladly. Two dates woven in, and now a little wind in the reeds. Tell Cirrus the hut lantern thanks the windhouse.",
  "done": "It rests on the Moonreed Hut reed door in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "stew", "count": 1, "coins": 176
 },
 "starweft_lens": {
  "target": "shellsong_vault",
  "title": "Star Note for Tallow, Tenth Ask",
  "ask": "Second visits begin where my second ask first sent you: ask Tallow at the Shellsong Vault whether a dated star note would serve in the archive margin, saying nothing either way about where the tree ends.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A dated star note for the archive margin, a second visit to a glad door, whenever your road descends.",
  "target_line": "Vesper's star note in my archive again? Gladly. Dated and undated side by side, and the stars counted kindly twice. Tell Vesper the archive lamp thanks the tower.",
  "done": "It serves, and then some: the archive margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "feather", "count": 3, "coins": 177
 },
 "nimbus_camp": {
  "target": "tideglass_lodge",
  "title": "Journey Line for Mallow, Tenth Ask",
  "ask": "Do not let the kindness cool at my threshold as the second round begins: ask Mallow at the Tideglass Lodge to accept a journey line from the campfire chart for the guestbook margin, neighbour to neighbour.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A campfire journey line for the guestbook margin, a second visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark again? Accepted with both hands. Journeys instead of years, and now a sky journey among them twice. Tell Lark the porch lantern glows thanks.",
  "done": "Accepted with both hands at the Tideglass Lodge guestbook, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "mist", "count": 2, "coins": 178
 },
 "moonreed_hut": {
  "target": "clover_pavilion",
  "title": "Reed Tie for Pippa, Tenth Ask",
  "ask": "Second visits begin at the door my second ask first sent you to: carry a moonreed tie, woven high-water strong, to Pippa at the Clover Pavilion for the seed tray that leans, with thanks and no hurry attached.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A moonreed tie for the leaning tray, a second visit to a glad door, whenever your road turns inland.",
  "target_line": "From Nerin, by your carrying again? Then yes, gladly. Watered soil, kept places, and the marsh tying them kindly twice. Tell Nerin the pavilion glows green thanks.",
  "done": "It rests at the Clover Pavilion in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "wickthread", "count": 2, "coins": 179
 },
 "shellsong_vault": {
  "target": "oldroot_shrine",
  "title": "Archive Shell for Burdock, Tenth Ask",
  "ask": "Second visits begin where my second ask first sent you: ask Burdock at the Oldroot Shrine whether a smooth archive shell would serve along the shrine shelf, from my hands to theirs by way of yours, its journey welcome anyway.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. An archive shell for the shrine shelf, a second visit to a glad door, whenever your road turns inland.",
  "target_line": "Tallow's shell on my shelf again? Gladly. Both accounts, both banks, and now the marsh keeping company twice. Tell Tallow the shrine lamp glows thanks.",
  "done": "It serves, and then some: the shrine shelf looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 180
 },
 "tideglass_lodge": {
  "target": "bramble_cabin",
  "title": "Guestbook Crossing for Alder, Tenth Ask",
  "ask": "The chain of small kindnesses comes round again, beginning at my second ask's door: tell Alder at Bramble Cabin that a guestbook crossing, journeys instead of years, waits for the tally box whenever the road is kind.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. Word that a guestbook crossing waits for the tally box, a second visit, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow again? That is the best kind. Journeys beside seeds, and a crossing beside them twice. Tell Mallow the cabin lamp thanks the porch.",
  "done": "Word delivered and gift received at Bramble Cabin, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 181
 },
}
## Eleventh asks (wave 44): second visits continue --
## the tenth ask returned each giver to their second ask's
## door, so the eleventh moves to the door their third ask
## first sent you to, chain-gated on their own tenth ask.
## Targets once, none repeats the giver's tenth door. State
## lives only in flags.chests string keys (ch2hr_ask11_/
## ch2hr_met11_/ch2hr_done11_ + giver room): no new save
## fields, no mystery answered.
const ELEVENTH := {
 "bramble_cabin": {
  "target": "moonreed_hut",
  "title": "Tally Line for Nerin, Eleventh Ask",
  "ask": "Second visits move to the door my third ask first sent you to: ask Nerin at the Moonreed Hut whether a tally line from my grandfather's box may rest in the reed door's margin, a promise and never a debt, both dates woven in.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. A tally line for the reed door margin, a second visit, whenever your road descends kindly.",
  "target_line": "Alder's tally line in my reeds? Gladly. Two dates woven in, and now a promise beside them twice. Tell Alder the hut lantern thanks the cabin.",
  "done": "The tally line rests in the reed door margin in warm lamplight, the third door of the second round visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "stew", "count": 1, "coins": 182
 },
 "clover_pavilion": {
  "target": "tideglass_lodge",
  "title": "Pavilion Seeds for Mallow, Eleventh Ask",
  "ask": "Second visits move where my third ask first sent you: ask Mallow at the Tideglass Lodge whether a pinch of pavilion seeds would serve along the guestbook shelf edge, both calendars agreeing it is a good day for them.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. Pavilion seeds for the guestbook shelf, a second visit to a glad door, whenever your road descends kindly.",
  "target_line": "Pippa's seeds on my shelf again? Gladly. Journeys instead of years, and a garden coming twice over. Tell Pippa the porch lantern glows thanks.",
  "done": "The seeds rest along the guestbook shelf edge in warm light, crossing and ribbon keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 183
 },
 "oldroot_shrine": {
  "target": "shellsong_vault",
  "title": "Root Mark for Tallow, Eleventh Ask",
  "ask": "The chain of small kindnesses comes round again, moving to my third ask's door: tell Tallow at the Shellsong Vault that a root mark from the shrine shelf waits for the archive margin whenever the road is kind.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. Word that a root mark waits for the archive margin, a second visit, no hurry on it at all.",
  "target_line": "Burdock thought of my door again? Then the day improves twice. Dated and undated side by side, and now roots beside the shells. Tell Burdock the archive lamp thanks the shrine.",
  "done": "Word delivered and gift received at the Shellsong Vault, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 184
 },
 "aether_windhouse": {
  "target": "oldroot_shrine",
  "title": "Sail Patch for Burdock, Eleventh Ask",
  "ask": "Second visits move to the door my third ask first sent you to: carry a spare sail patch, light as breath, to Burdock at the Oldroot Shrine for the calendar shelf's weather edge, with thanks and no hurry attached.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A sail patch for the calendar shelf, a second visit, whenever your road descends kindly.",
  "target_line": "Cirrus sends sailcloth to the shrine again? Gladly. Both accounts, both banks, and a little wind among the roots. Tell Cirrus the shrine lamp thanks the windhouse.",
  "done": "It rests on the Oldroot Shrine calendar shelf in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "wickthread", "count": 2, "coins": 185
 },
 "starweft_lens": {
  "target": "clover_pavilion",
  "title": "Star Note for Pippa, Eleventh Ask",
  "ask": "Second visits move where my third ask first sent you: ask Pippa at the Clover Pavilion whether a dated star note would serve in the seed tray margin, saying nothing either way about where the tree ends.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A dated star note for the seed tray margin, a second visit, whenever your road descends to the garden.",
  "target_line": "Vesper's star note among my seeds again? Gladly. Both calendars, both banks, and the stars counted kindly twice. Tell Vesper the pavilion glows green thanks.",
  "done": "It serves, and then some: the seed tray margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "lantern_amber", "count": 3, "coins": 186
 },
 "nimbus_camp": {
  "target": "bramble_cabin",
  "title": "Journey Line for Alder, Eleventh Ask",
  "ask": "Do not let the kindness cool at my threshold as the second round moves on: ask Alder at Bramble Cabin to accept a journey line from the campfire chart for the tally box margin, neighbour to neighbour.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A campfire journey line for the tally box, a second visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark again? Accepted with both hands. A promise, never a debt, and now a sky journey beside the seeds twice. Tell Lark the cabin lamp thanks the campfire.",
  "done": "Accepted with both hands at Bramble Cabin, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "bark", "count": 2, "coins": 187
 },
 "moonreed_hut": {
  "target": "starweft_lens",
  "title": "Reed Tie for Vesper, Eleventh Ask",
  "ask": "Second visits move to the door my third ask first sent you to: carry a moonreed tie, woven high-water strong, to Vesper at the Starweft Lens for the ledger shelf that leans, with thanks and no hurry attached.",
  "remind": "Vesper watches the sky from the Starweft Lens. A moonreed tie for the leaning ledger shelf, a second visit, whenever your road climbs kindly.",
  "target_line": "From Nerin, by your carrying again? Then yes, gladly. Watered soil, kept places, and the marsh tying them kindly twice. Tell Nerin the tower lamp glows thanks.",
  "done": "It rests at the Starweft Lens in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "stew", "count": 1, "coins": 188
 },
 "shellsong_vault": {
  "target": "nimbus_camp",
  "title": "Archive Shell for Lark, Eleventh Ask",
  "ask": "Second visits move where my third ask first sent you: ask Lark at Nimbus Camp whether a smooth archive shell would serve along the travelling map's margin, from my hands to theirs by way of yours, its journey welcome anyway.",
  "remind": "Lark charts the sky roads from Nimbus Camp. An archive shell for the map margin, a second visit to a glad door, whenever your road climbs kindly.",
  "target_line": "Tallow's shell on my map again? Gladly. Two dates woven in, and now the marsh keeping company twice. Tell Tallow the campfire thanks the vault.",
  "done": "It serves, and then some: the travelling map's margin looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 189
 },
 "tideglass_lodge": {
  "target": "aether_windhouse",
  "title": "Guestbook Crossing for Cirrus, Eleventh Ask",
  "ask": "The chain of small kindnesses comes round again, moving to my third ask's door: tell Cirrus at the Aether Windhouse that a guestbook crossing, journeys instead of years, waits for the survey margin whenever the road is kind.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. Word that a guestbook crossing waits for the survey margin, a second visit, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow again? That is the best kind. Both routes open, and a crossing beside them twice. Tell Mallow the windhouse lantern thanks the porch.",
  "done": "Word delivered and gift received at the Aether Windhouse, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 190
 },
}
## Twelfth asks (wave 46): second visits continue --
## the eleventh ask moved each giver to their third ask's
## door, so the twelfth moves to the door their fourth ask
## first sent you to, chain-gated on their own eleventh ask.
## Targets once, none repeats the giver's eleventh door. State
## lives only in flags.chests string keys (ch2hr_ask12_/
## ch2hr_met12_/ch2hr_done12_ + giver room): no new save
## fields, no mystery answered.
const TWELFTH := {
 "bramble_cabin": {
  "target": "starweft_lens",
  "title": "Tally Line for Vesper, Twelfth Ask",
  "ask": "Second visits move to the door my fourth ask first sent you to: ask Vesper at the Starweft Lens whether a tally line from my grandfather's box may rest in the ledger shelf's margin, a promise and never a debt, both dates woven in.",
  "remind": "Vesper watches the sky from the Starweft Lens. A tally line for the ledger shelf margin, a second visit, whenever your road climbs kindly.",
  "target_line": "Alder's tally line among my ledgers? Gladly. Two dates woven in, and now a promise beside them twice. Tell Alder the tower lantern thanks the cabin.",
  "done": "The tally line rests in the ledger shelf margin in warm lamplight, the fourth door of the second round visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "stew", "count": 1, "coins": 191
 },
 "clover_pavilion": {
  "target": "shellsong_vault",
  "title": "Pavilion Seeds for Tallow, Twelfth Ask",
  "ask": "Second visits move where my fourth ask first sent you: ask Tallow at the Shellsong Vault whether a pinch of pavilion seeds would serve along the archive shelf edge, both calendars agreeing it is a good day for them.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. Pavilion seeds for the archive shelf, a second visit to a glad door, whenever your road descends kindly.",
  "target_line": "Pippa's seeds in my archive again? Gladly. Journeys instead of years, and a garden coming twice over. Tell Pippa the vault lantern glows thanks.",
  "done": "The seeds rest along the archive shelf edge in warm light, crossing and ribbon keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 192
 },
 "oldroot_shrine": {
  "target": "bramble_cabin",
  "title": "Root Mark for Alder, Twelfth Ask",
  "ask": "The chain of small kindnesses comes round again, moving to my fourth ask's door: tell Alder at Bramble Cabin that a root mark from the shrine shelf waits for the tally box margin whenever the road is kind.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. Word that a root mark waits for the tally box, a second visit, no hurry on it at all.",
  "target_line": "Burdock thought of my door again? Then the day improves twice. Dated and undated side by side, and now roots beside the seeds. Tell Burdock the cabin lamp thanks the shrine.",
  "done": "Word delivered and gift received at Bramble Cabin, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 193
 },
 "aether_windhouse": {
  "target": "clover_pavilion",
  "title": "Sail Patch for Pippa, Twelfth Ask",
  "ask": "Second visits move to the door my fourth ask first sent you to: carry a spare sail patch, light as breath, to Pippa at the Clover Pavilion for the seed tray's weather edge, with thanks and no hurry attached.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A sail patch for the seed tray edge, a second visit, whenever your road descends kindly.",
  "target_line": "Cirrus sends sailcloth to the garden again? Gladly. Both accounts, both banks, and a little wind among the seeds. Tell Cirrus the pavilion glows green thanks.",
  "done": "It rests on the Clover Pavilion seed tray edge in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "wickthread", "count": 2, "coins": 194
 },
 "starweft_lens": {
  "target": "aether_windhouse",
  "title": "Star Note for Cirrus, Twelfth Ask",
  "ask": "Second visits move where my fourth ask first sent you: ask Cirrus at the Aether Windhouse whether a dated star note would serve in the survey margin, saying nothing either way about where the tree ends.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A dated star note for the survey margin, a second visit, whenever your road climbs kindly.",
  "target_line": "Vesper's star note among my surveys again? Gladly. Both calendars, both banks, and the stars counted kindly twice. Tell Vesper the windhouse lantern thanks the tower.",
  "done": "It serves, and then some: the survey margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "lantern_amber", "count": 3, "coins": 195
 },
 "nimbus_camp": {
  "target": "oldroot_shrine",
  "title": "Journey Line for Burdock, Twelfth Ask",
  "ask": "Do not let the kindness cool at my threshold as the second round moves on: ask Burdock at the Oldroot Shrine to accept a journey line from the campfire chart for the calendar shelf margin, neighbour to neighbour.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A campfire journey line for the calendar shelf, a second visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark again? Accepted with both hands. A promise, never a debt, and now a sky journey beside the roots twice. Tell Lark the shrine lamp thanks the campfire.",
  "done": "Accepted with both hands at the Oldroot Shrine, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "bark", "count": 2, "coins": 196
 },
 "moonreed_hut": {
  "target": "nimbus_camp",
  "title": "Reed Tie for Lark, Twelfth Ask",
  "ask": "Second visits move to the door my fourth ask first sent you to: carry a moonreed tie, woven high-water strong, to Lark at Nimbus Camp for the travelling map's leaning edge, with thanks and no hurry attached.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A moonreed tie for the travelling map edge, a second visit, whenever your road climbs kindly.",
  "target_line": "From Nerin, by your carrying again? Then yes, gladly. Watered soil, kept places, and the marsh tying them kindly twice. Tell Nerin the campfire glows thanks.",
  "done": "It rests at Nimbus Camp in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "stew", "count": 1, "coins": 197
 },
 "shellsong_vault": {
  "target": "tideglass_lodge",
  "title": "Archive Shell for Mallow, Twelfth Ask",
  "ask": "Second visits move where my fourth ask first sent you: ask Mallow at the Tideglass Lodge whether a smooth archive shell would serve along the guestbook shelf margin, from my hands to theirs by way of yours, its journey welcome anyway.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. An archive shell for the guestbook shelf, a second visit to a glad door, whenever your road descends kindly.",
  "target_line": "Tallow's shell on my shelf again? Gladly. Two dates woven in, and now the marsh keeping company twice. Tell Tallow the porch lantern thanks the vault.",
  "done": "It serves, and then some: the guestbook shelf margin looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 198
 },
 "tideglass_lodge": {
  "target": "moonreed_hut",
  "title": "Guestbook Crossing for Nerin, Twelfth Ask",
  "ask": "The chain of small kindnesses comes round again, moving to my fourth ask's door: tell Nerin at the Moonreed Hut that a guestbook crossing, journeys instead of years, waits for the reed door margin whenever the road is kind.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. Word that a guestbook crossing waits for the reed door, a second visit, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow again? That is the best kind. Both routes open, and a crossing beside them twice. Tell Mallow the hut lantern thanks the porch.",
  "done": "Word delivered and gift received at the Moonreed Hut, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 199
 },
}
## Thirteenth asks (wave 48): second visits continue --
## the twelfth ask moved each giver to their fourth ask's
## door, so the thirteenth moves to the door their fifth ask
## first sent you to, chain-gated on their own twelfth ask.
## Targets once, none repeats the giver's twelfth door. State
## lives only in flags.chests string keys (ch2hr_ask13_/
## ch2hr_met13_/ch2hr_done13_ + giver room): no new save
## fields, no mystery answered.
const THIRTEENTH := {
 "bramble_cabin": {
  "target": "oldroot_shrine",
  "title": "Tally Line for Burdock, Thirteenth Ask",
  "ask": "Second visits move to the door my fifth ask first sent you to: ask Burdock at the Oldroot Shrine whether a tally line from my grandfather's box may rest in the calendar shelf margin, a promise and never a debt, both accounts keeping their place.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A tally line for the calendar shelf margin, a second visit, whenever your road turns inland kindly.",
  "target_line": "Alder's tally line among my calendars? Gladly. Both accounts, both banks, and now a promise beside them twice. Tell Alder the shrine lamp thanks the cabin.",
  "done": "The tally line rests in the calendar shelf margin in warm lamplight, the fifth door of the second round visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "wickthread", "count": 2, "coins": 200
 },
 "clover_pavilion": {
  "target": "aether_windhouse",
  "title": "Pavilion Seeds for Cirrus, Thirteenth Ask",
  "ask": "Second visits move where my fifth ask first sent you: ask Cirrus at the Aether Windhouse whether a pinch of pavilion seeds would serve along the survey shelf edge, both arrows agreeing it is a good day for them.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. Pavilion seeds for the survey shelf, a second visit to a glad door, whenever your road climbs kindly.",
  "target_line": "Pippa's seeds in my windhouse again? Gladly. Both routes open, and a garden coming twice over. Tell Pippa the windhouse lantern glows thanks.",
  "done": "The seeds rest along the survey shelf edge in warm light, arrows and ribbon keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 201
 },
 "oldroot_shrine": {
  "target": "starweft_lens",
  "title": "Root Mark for Vesper, Thirteenth Ask",
  "ask": "The chain of small kindnesses comes round again, moving to my fifth ask's door: tell Vesper at the Starweft Lens that a root mark from the shrine shelf waits for the ledger margin whenever the road is kind.",
  "remind": "Vesper watches the sky from the Starweft Lens. Word that a root mark waits for the ledger margin, a second visit, no hurry on it at all.",
  "target_line": "Burdock thought of my door again? Then the day improves twice. A sky beneath a sky, and now roots beside the stars. Tell Burdock the tower lamp thanks the shrine.",
  "done": "Word delivered and gift received at the Starweft Lens, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 202
 },
 "aether_windhouse": {
  "target": "nimbus_camp",
  "title": "Sail Patch for Lark, Thirteenth Ask",
  "ask": "Second visits move to the door my fifth ask first sent you to: carry a spare sail patch, light as breath, to Lark at Nimbus Camp for the travelling map's weather edge, with thanks and no hurry attached.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A sail patch for the travelling map edge, a second visit, whenever your road climbs kindly.",
  "target_line": "Cirrus sends sailcloth to the camp again? Gladly. Right side up or not, a little wind among the charts twice over. Tell Cirrus the campfire glows thanks.",
  "done": "It rests on the Nimbus Camp map edge in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "stew", "count": 1, "coins": 203
 },
 "starweft_lens": {
  "target": "moonreed_hut",
  "title": "Star Note for Nerin, Thirteenth Ask",
  "ask": "Second visits move where my fifth ask first sent you: ask Nerin at the Moonreed Hut whether a dated star note would serve in the reed door margin, saying nothing either way about where the tree ends.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. A dated star note for the reed door margin, a second visit, whenever your road descends kindly.",
  "target_line": "Vesper's star note in my hut again? Gladly. Two histories in the door, and the stars counted kindly twice. Tell Vesper the hut lantern thanks the tower.",
  "done": "It serves, and then some: the reed door margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "feather", "count": 3, "coins": 204
 },
 "nimbus_camp": {
  "target": "shellsong_vault",
  "title": "Journey Line for Tallow, Thirteenth Ask",
  "ask": "Do not let the kindness cool at my threshold as the second round moves on: ask Tallow at the Shellsong Vault to accept a journey line from the campfire chart for the archive shelf margin, neighbour to neighbour.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A campfire journey line for the archive shelf, a second visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark again? Accepted with both hands. Journeys instead of years, and now a sky journey beside the shells twice. Tell Lark the vault lantern thanks the campfire.",
  "done": "Accepted with both hands at the Shellsong Vault, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "mist", "count": 2, "coins": 205
 },
 "moonreed_hut": {
  "target": "tideglass_lodge",
  "title": "Reed Tie for Mallow, Thirteenth Ask",
  "ask": "Second visits move to the door my fifth ask first sent you to: carry a moonreed tie, woven high-water strong, to Mallow at the Tideglass Lodge for the guestbook's leaning edge, with thanks and no hurry attached.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A moonreed tie for the guestbook edge, a second visit, whenever your road descends kindly.",
  "target_line": "From Nerin, by your carrying again? Then yes, gladly. Rest here whenever the marsh brings you back, and the reeds tie us kindly twice. Tell Nerin the porch lantern glows thanks.",
  "done": "It rests at the Tideglass Lodge in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "wickthread", "count": 2, "coins": 206
 },
 "shellsong_vault": {
  "target": "bramble_cabin",
  "title": "Archive Shell for Alder, Thirteenth Ask",
  "ask": "Second visits move where my fifth ask first sent you: ask Alder at Bramble Cabin whether a smooth archive shell would serve along the tally box margin, from my hands to theirs by way of yours, its journey welcome anyway.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. An archive shell for the tally box, a second visit to a glad door, whenever your road turns inland kindly.",
  "target_line": "Tallow's shell by my tally again? Gladly. A promise, never a debt, and now the marsh keeping company twice. Tell Tallow the cabin lamp thanks the vault.",
  "done": "It serves, and then some: the tally box margin looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 207
 },
 "tideglass_lodge": {
  "target": "clover_pavilion",
  "title": "Guestbook Crossing for Pippa, Thirteenth Ask",
  "ask": "The chain of small kindnesses comes round again, moving to my fifth ask's door: tell Pippa at the Clover Pavilion that a guestbook crossing, journeys instead of years, waits for the seed tray margin whenever the road is kind.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. Word that a guestbook crossing waits for the seed tray, a second visit, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow again? That is the best kind. Watered soil, kept places, and a crossing beside them twice. Tell Mallow the pavilion glows green thanks.",
  "done": "Word delivered and gift received at the Clover Pavilion, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 208
 },
}
## Fourteenth asks (wave 50): second visits continue --
## the thirteenth ask moved each giver to their fifth ask's
## door, so the fourteenth moves to the door their sixth ask
## first sent you to, chain-gated on their own thirteenth ask.
## Targets once, none repeats the giver's thirteenth door. State
## lives only in flags.chests string keys (ch2hr_ask14_/
## ch2hr_met14_/ch2hr_done14_ + giver room): no new save
## fields, no mystery answered.
const FOURTEENTH := {
 "bramble_cabin": {
  "target": "clover_pavilion",
  "title": "Tally Line for Pippa, Fourteenth Ask",
  "ask": "Second visits move to the door my sixth ask first sent you to: ask Pippa at the Clover Pavilion whether a tally line from my grandfather's box may rest in the seed tray margin, a promise and never a debt, both dates woven in.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A tally line for the seed tray margin, a second visit, whenever your road turns gardenward kindly.",
  "target_line": "Alder's tally line among my seed trays? Gladly. Two dates woven in, and now a promise beside them twice. Tell Alder the pavilion glows green thanks.",
  "done": "The tally line rests in the seed tray margin in warm lamplight, the sixth door of the second round visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "feather", "count": 3, "coins": 209
 },
 "clover_pavilion": {
  "target": "bramble_cabin",
  "title": "Pavilion Seeds for Alder, Fourteenth Ask",
  "ask": "Second visits move where my sixth ask first sent you: ask Alder at Bramble Cabin whether a pinch of pavilion seeds would serve along the tally box edge, both calendars agreeing it is a good day for them.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. Pavilion seeds for the tally box edge, a second visit to a glad door, whenever your road turns inland kindly.",
  "target_line": "Pippa's seeds by my tally again? Gladly. Journeys instead of years, and a garden coming twice over. Tell Pippa the cabin lamp glows thanks.",
  "done": "The seeds rest along the tally box edge in warm light, crossing and ribbon keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "bark", "count": 2, "coins": 210
 },
 "oldroot_shrine": {
  "target": "aether_windhouse",
  "title": "Root Mark for Cirrus, Fourteenth Ask",
  "ask": "The chain of small kindnesses comes round again, moving to my sixth ask's door: tell Cirrus at the Aether Windhouse that a root mark from the shrine shelf waits for the survey margin whenever the road is kind.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. Word that a root mark waits for the survey margin, a second visit, no hurry on it at all.",
  "target_line": "Burdock thought of my door again? Then the day improves twice. Both routes open, and now roots beside the surveys. Tell Burdock the windhouse lantern thanks the shrine.",
  "done": "Word delivered and gift received at the Aether Windhouse, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "stew", "count": 1, "coins": 211
 },
 "aether_windhouse": {
  "target": "shellsong_vault",
  "title": "Sail Patch for Tallow, Fourteenth Ask",
  "ask": "Second visits move to the door my sixth ask first sent you to: carry a spare sail patch, light as breath, to Tallow at the Shellsong Vault for the archive shelf's weather edge, with thanks and no hurry attached.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A sail patch for the archive shelf edge, a second visit, whenever your road descends kindly.",
  "target_line": "Cirrus sends sailcloth to the archive again? Gladly. Both accounts, both banks, and a little wind among the shells twice over. Tell Cirrus the vault lantern glows thanks.",
  "done": "It rests on the Shellsong Vault archive shelf edge in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "wickthread", "count": 2, "coins": 212
 },
 "starweft_lens": {
  "target": "tideglass_lodge",
  "title": "Star Note for Mallow, Fourteenth Ask",
  "ask": "Second visits move where my sixth ask first sent you: ask Mallow at the Tideglass Lodge whether a dated star note would serve in the guestbook margin, saying nothing either way about where the tree ends.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A dated star note for the guestbook margin, a second visit, whenever your road descends kindly.",
  "target_line": "Vesper's star note in my guestbook again? Gladly. Watered soil, kept places, and the stars counted kindly twice. Tell Vesper the porch lantern thanks the tower.",
  "done": "It serves, and then some: the guestbook margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "mist", "count": 2, "coins": 213
 },
 "nimbus_camp": {
  "target": "starweft_lens",
  "title": "Journey Line for Vesper, Fourteenth Ask",
  "ask": "Do not let the kindness cool at my threshold as the second round moves on: ask Vesper at the Starweft Lens to accept a journey line from the campfire chart for the ledger shelf margin, neighbour to neighbour.",
  "remind": "Vesper watches the sky from the Starweft Lens. A campfire journey line for the ledger shelf, a second visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark again? Accepted with both hands. A sky beneath a sky, and now a sky journey beside the ledgers twice. Tell Lark the tower lamp thanks the campfire.",
  "done": "Accepted with both hands at the Starweft Lens, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "lantern_amber", "count": 3, "coins": 214
 },
 "moonreed_hut": {
  "target": "oldroot_shrine",
  "title": "Reed Tie for Burdock, Fourteenth Ask",
  "ask": "Second visits move to the door my sixth ask first sent you to: carry a moonreed tie, woven high-water strong, to Burdock at the Oldroot Shrine for the calendar shelf's leaning edge, with thanks and no hurry attached.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A moonreed tie for the calendar shelf edge, a second visit, whenever your road turns inland kindly.",
  "target_line": "From Nerin, by your carrying again? Then yes, gladly. Dated and undated side by side, and the marsh tying them kindly twice. Tell Nerin the shrine lamp glows thanks.",
  "done": "It rests at the Oldroot Shrine in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "feather", "count": 3, "coins": 215
 },
 "shellsong_vault": {
  "target": "moonreed_hut",
  "title": "Archive Shell for Nerin, Fourteenth Ask",
  "ask": "Second visits move where my sixth ask first sent you: ask Nerin at the Moonreed Hut whether a smooth archive shell would serve along the reed door margin, from my hands to theirs by way of yours, its journey welcome anyway.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. An archive shell for the reed door, a second visit to a glad door, whenever your road descends kindly.",
  "target_line": "Tallow's shell in my hut again? Gladly. Two histories in the door, and now the marsh keeping company twice. Tell Tallow the hut lantern thanks the vault.",
  "done": "It serves, and then some: the reed door margin looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "bark", "count": 2, "coins": 216
 },
 "tideglass_lodge": {
  "target": "nimbus_camp",
  "title": "Guestbook Crossing for Lark, Fourteenth Ask",
  "ask": "The chain of small kindnesses comes round again, moving to my sixth ask's door: tell Lark at Nimbus Camp that a guestbook crossing, journeys instead of years, waits for the travelling map margin whenever the road is kind.",
  "remind": "Lark charts the sky roads from Nimbus Camp. Word that a guestbook crossing waits for the travelling map, a second visit, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow again? That is the best kind. Right side up or not, and a crossing beside the charts twice. Tell Mallow the campfire thanks the porch.",
  "done": "Word delivered and gift received at Nimbus Camp, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "stew", "count": 1, "coins": 217
 },
}
## Fifteenth asks (wave 52): second visits continue --
## the fourteenth ask moved each giver to their sixth ask's
## door, so the fifteenth moves to the door their seventh ask
## first sent you to, chain-gated on their own fourteenth ask.
## Targets once, none repeats the giver's fourteenth door. State
## lives only in flags.chests string keys (ch2hr_ask15_/
## ch2hr_met15_/ch2hr_done15_ + giver room): no new save
## fields, no mystery answered.
const FIFTEENTH := {
 "bramble_cabin": {
  "target": "nimbus_camp",
  "title": "Tally Line for Lark, Fifteenth Ask",
  "ask": "Second visits move to the door my seventh ask first sent you to: ask Lark at Nimbus Camp whether a tally line from my grandfather's box may rest in the travelling map margin, journeys counted kindly.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A tally line for the map margin, a second visit, whenever your road turns campward under a steady sky.",
  "target_line": "Alder's tally line in my map margin? Gladly. Journeys instead of years, and a promise counted beside them twice. Tell Alder the campfire glows thanks toward the cabin.",
  "done": "The tally line rests in the travelling map margin in warm lamplight, the seventh door of the second round visited kindly. Alder left the cabin lamp burning.",
  "material": "wickthread", "count": 2, "coins": 218
 },
 "clover_pavilion": {
  "target": "moonreed_hut",
  "title": "Pavilion Seeds for Nerin, Fifteenth Ask",
  "ask": "Second visits move where my seventh ask first sent you: ask Nerin at the Moonreed Hut whether a pinch of pavilion seeds would serve along the reed door margin, both calendars agreeing on the day.",
  "remind": "Nerin weaves reeds at the Moonreed Hut. Pavilion seeds for the reed door margin, a second visit to a glad door, whenever your road turns marshward kindly.",
  "target_line": "Pippa's seeds by my reed door? Gladly. Two histories in the weaving, and now a garden coming twice over. Tell Pippa the hut lantern glows green thanks.",
  "done": "The seeds rest along the reed door margin in warm light, crossing and ribbon keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 219
 },
 "oldroot_shrine": {
  "target": "tideglass_lodge",
  "title": "Root Mark for Mallow, Fifteenth Ask",
  "ask": "The chain of small kindnesses comes round again, moving to my seventh ask's door: tell Mallow at the Tideglass Lodge that a root mark from the shrine shelf waits for the guestbook margin, no hurry on it.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. Word that a root mark waits for the guestbook margin, a second visit, whenever your road descends kindly.",
  "target_line": "Burdock thought of my guestbook again? Then the evening improves twice. Watered soil, kept places, and roots beside the crossings. Tell Burdock the porch lantern thanks the shrine.",
  "done": "Word delivered and gift received at the Tideglass Lodge, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 220
 },
 "aether_windhouse": {
  "target": "bramble_cabin",
  "title": "Sail Patch for Alder, Fifteenth Ask",
  "ask": "Second visits move to the door my seventh ask first sent you to: carry a spare sail patch, light as breath, to Alder at Bramble Cabin for the tally box cover's weather edge, with thanks attached.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A sail patch for the tally box cover, a second visit, whenever your road turns inland kindly.",
  "target_line": "Cirrus sends sailcloth to the cabin again? Gladly. Journeys instead of years, and a little wind over the tally twice over. Tell Cirrus the cabin lamp glows thanks.",
  "done": "It rests on the tally box cover edge in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "stew", "count": 1, "coins": 221
 },
 "starweft_lens": {
  "target": "oldroot_shrine",
  "title": "Star Note for Burdock, Fifteenth Ask",
  "ask": "Second visits move where my seventh ask first sent you: ask Burdock at the Oldroot Shrine whether a dated star note would serve in the calendar margin, saying nothing either way about the tree.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A dated star note for the calendar margin, a second visit, whenever your road turns inland kindly.",
  "target_line": "Vesper's star note in my calendar again? Gladly. Dated and undated side by side, and the stars counted kindly twice. Tell Vesper the shrine lamp thanks the tower.",
  "done": "It serves, and then some: the calendar margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "feather", "count": 3, "coins": 222
 },
 "nimbus_camp": {
  "target": "clover_pavilion",
  "title": "Journey Line for Pippa, Fifteenth Ask",
  "ask": "Do not let the kindness cool at my threshold as the second round moves on: ask Pippa at the Clover Pavilion to accept a journey line from the campfire chart for the seed tray margin, neighbour to neighbour.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A campfire journey line for the seed tray margin, a second visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark again? Accepted with both hands. Both calendars agreeing, and now a sky journey beside the seeds twice. Tell Lark the pavilion lamp thanks the campfire.",
  "done": "Accepted with both hands at the Clover Pavilion, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "mist", "count": 2, "coins": 223
 },
 "moonreed_hut": {
  "target": "shellsong_vault",
  "title": "Reed Tie for Tallow, Fifteenth Ask",
  "ask": "Second visits move to the door my seventh ask first sent you to: carry a moonreed tie, woven high-water strong, to Tallow at the Shellsong Vault for the archive shelf's leaning edge, thanks attached.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A moonreed tie for the archive shelf edge, a second visit, whenever your road descends kindly.",
  "target_line": "From Nerin, by your carrying again? Then yes, gladly. Both accounts, both banks, and the marsh tying them kindly twice. Tell Nerin the vault lantern glows thanks.",
  "done": "It rests at the Shellsong Vault in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "wickthread", "count": 2, "coins": 224
 },
 "shellsong_vault": {
  "target": "aether_windhouse",
  "title": "Archive Shell for Cirrus, Fifteenth Ask",
  "ask": "Second visits move where my seventh ask first sent you: ask Cirrus at the Aether Windhouse whether a smooth archive shell would serve along the survey margin, from my hands to theirs by way of yours.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. An archive shell for the survey margin, a second visit to a glad door, whenever your road climbs kindly.",
  "target_line": "Tallow's shell in my windhouse again? Gladly. Both routes open, and now the marsh keeping company twice. Tell Tallow the windhouse lantern thanks the vault.",
  "done": "It serves, and then some: the survey margin looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 225
 },
 "tideglass_lodge": {
  "target": "starweft_lens",
  "title": "Guestbook Crossing for Vesper, Fifteenth Ask",
  "ask": "The chain of small kindnesses comes round again, moving to my seventh ask's door: tell Vesper at the Starweft Lens that a guestbook crossing, journeys instead of years, waits for the ledger margin.",
  "remind": "Vesper watches the sky from the Starweft Lens. A guestbook crossing for the ledger shelf margin, a second visit, written as a journey, no hurry on it at all.",
  "target_line": "Passed onward from Mallow again? That is the best kind. A sky beneath a sky, and a crossing beside the ledgers twice. Tell Mallow the tower lamp thanks the porch.",
  "done": "Word delivered and gift received at the Starweft Lens, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 226
 },
}
## Sixteenth asks (wave 54): second visits continue --
## the fifteenth ask moved each giver to their seventh ask's
## door, so the sixteenth moves to the door their eighth ask
## first sent you to, chain-gated on their own fifteenth ask.
## Targets once, none repeats the giver's fifteenth door. State
## lives only in flags.chests string keys (ch2hr_ask16_/
## ch2hr_met16_/ch2hr_done16_ + giver room): no new save
## fields, no mystery answered.
const SIXTEENTH := {
 "bramble_cabin": {
  "target": "shellsong_vault",
  "title": "Tally Line for Tallow, Sixteenth Ask",
  "ask": "Second visits move to the door my eighth ask first sent you to: ask Tallow at the Shellsong Vault whether a tally line from my grandfather's box may rest in the archive margin, journeys counted kindly.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A tally line for the archive margin, a second visit, whenever your road descends kindly.",
  "target_line": "Alder's tally line in my archive? Gladly. Journeys instead of years, and a promise counted beside them twice. Tell Alder the vault lantern glows thanks toward the cabin.",
  "done": "The tally line rests in the archive margin in warm lamplight, the eighth door of the second round visited kindly. Alder left the cabin lamp burning.",
  "material": "stew", "count": 1, "coins": 227
 },
 "clover_pavilion": {
  "target": "nimbus_camp",
  "title": "Pavilion Seeds for Lark, Sixteenth Ask",
  "ask": "Second visits move where my eighth ask first sent you: ask Lark at Nimbus Camp whether a pinch of pavilion seeds would serve along the campfire margin, both calendars agreeing on the day.",
  "remind": "Lark charts the sky roads from Nimbus Camp. Pavilion seeds for the campfire margin, a second visit to a glad door, whenever your road turns campward kindly.",
  "target_line": "Pippa's seeds by my campfire? Gladly. Both calendars agreeing, and now a garden coming twice over. Tell Pippa the campfire glows green thanks.",
  "done": "The seeds rest along the campfire margin in warm light, chart and ribbon keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 228
 },
 "oldroot_shrine": {
  "target": "clover_pavilion",
  "title": "Root Mark for Pippa, Sixteenth Ask",
  "ask": "The chain of small kindnesses comes round again, moving to my eighth ask's door: tell Pippa at the Clover Pavilion that a root mark from the shrine shelf waits for the seed tray margin, no hurry on it.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. Word that a root mark waits for the tray margin, a second visit, whenever your road turns gardenward kindly.",
  "target_line": "Burdock thought of my seed trays again? Then the evening improves twice. Watered soil, kept places, and roots beside the seedlings. Tell Burdock the pavilion lamp thanks the shrine.",
  "done": "Word delivered and gift received at the Clover Pavilion, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 229
 },
 "aether_windhouse": {
  "target": "tideglass_lodge",
  "title": "Sail Patch for Mallow, Sixteenth Ask",
  "ask": "Second visits move to the door my eighth ask first sent you to: carry a spare sail patch, light as breath, to Mallow at the Tideglass Lodge for the guestbook cover's weather edge, with thanks attached.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A sail patch for the guestbook cover, a second visit, whenever your road descends kindly.",
  "target_line": "Cirrus sends sailcloth to the lodge again? Gladly. Journeys instead of years, and a little wind over the guestbook twice over. Tell Cirrus the porch lantern glows thanks.",
  "done": "It rests on the guestbook cover edge in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "wickthread", "count": 2, "coins": 230
 },
 "starweft_lens": {
  "target": "bramble_cabin",
  "title": "Star Note for Alder, Sixteenth Ask",
  "ask": "Second visits move where my eighth ask first sent you: ask Alder at Bramble Cabin whether a dated star note would serve in the tally box margin, saying nothing either way about the tree.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A dated star note for the tally margin, a second visit, whenever your road turns inland kindly.",
  "target_line": "Vesper's star note in my tally box again? Gladly. Dated and undated side by side, and the stars counted kindly twice. Tell Vesper the cabin lamp thanks the tower.",
  "done": "It serves, and then some: the tally margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "lantern_amber", "count": 3, "coins": 231
 },
 "nimbus_camp": {
  "target": "moonreed_hut",
  "title": "Journey Line for Nerin, Sixteenth Ask",
  "ask": "Do not let the kindness cool at my threshold as the second round moves on: ask Nerin at the Moonreed Hut to accept a journey line from the campfire chart for the reed door margin, neighbour to neighbour.",
  "remind": "Nerin weaves reeds at the Moonreed Hut. A campfire journey line for the reed door margin, a second visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark again? Accepted with both hands. Two histories in the weaving, and now a sky journey beside them twice. Tell Lark the hut lantern thanks the campfire.",
  "done": "Accepted with both hands at the Moonreed Hut, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "bark", "count": 2, "coins": 232
 },
 "moonreed_hut": {
  "target": "aether_windhouse",
  "title": "Reed Tie for Cirrus, Sixteenth Ask",
  "ask": "Second visits move to the door my eighth ask first sent you to: carry a moonreed tie, woven high-water strong, to Cirrus at the Aether Windhouse for the survey shelf's leaning edge, thanks attached.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A moonreed tie for the survey shelf edge, a second visit, whenever your road climbs kindly.",
  "target_line": "From Nerin, by your carrying again? Then yes, gladly. Both routes open, and the marsh tying them kindly twice. Tell Nerin the windhouse lantern glows thanks.",
  "done": "It rests at the Aether Windhouse in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "stew", "count": 1, "coins": 233
 },
 "shellsong_vault": {
  "target": "starweft_lens",
  "title": "Archive Shell for Vesper, Sixteenth Ask",
  "ask": "Second visits move where my eighth ask first sent you: ask Vesper at the Starweft Lens whether a smooth archive shell would serve along the ledger margin, from my hands to theirs by way of yours.",
  "remind": "Vesper watches the sky from the Starweft Lens. An archive shell for the ledger margin, a second visit to a glad door, whenever your road climbs kindly.",
  "target_line": "Tallow's shell in my lens tower again? Gladly. A sky beneath a sky, and now the marsh keeping company twice. Tell Tallow the tower lamp thanks the vault.",
  "done": "It serves, and then some: the ledger margin looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 234
 },
 "tideglass_lodge": {
  "target": "oldroot_shrine",
  "title": "Guestbook Crossing for Burdock, Sixteenth Ask",
  "ask": "The chain of small kindnesses comes round again, moving to my eighth ask's door: tell Burdock at the Oldroot Shrine that a guestbook crossing, journeys instead of years, waits for the calendar margin.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A guestbook crossing for the calendar margin, a second visit, written as a journey, no hurry on it at all.",
  "target_line": "Passed onward from Mallow again? That is the best kind. Both accounts, both banks, and a crossing beside the calendar twice. Tell Mallow the shrine lamp thanks the porch.",
  "done": "Word delivered and gift received at the Oldroot Shrine, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 235
 },
}
## Seventeenth asks (wave 56): second visits continue --
## the sixteenth ask moved each giver to their eighth ask's
## door, so the seventeenth moves to the door their ninth ask
## first sent you to, chain-gated on their own sixteenth ask.
## Targets once, none repeats the giver's sixteenth door. State
## lives only in flags.chests string keys (ch2hr_ask17_/
## ch2hr_met17_/ch2hr_done17_ + giver room): no new save
## fields, no mystery answered.
const SEVENTEENTH := {
 "bramble_cabin": {
  "target": "tideglass_lodge",
  "title": "Tally Line for Mallow, Seventeenth Ask",
  "ask": "Second visits move to the door my ninth ask first sent you to: ask Mallow at the Tideglass Lodge whether a tally line from my grandfather's box may rest in the guestbook margin, journeys counted kindly.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A tally line for the guestbook margin, a second visit, whenever your road descends kindly.",
  "target_line": "Alder's tally line in my guestbook? Gladly. Journeys instead of years, and a promise counted beside them twice. Tell Alder the porch lantern glows thanks toward the cabin.",
  "done": "The tally line rests in the guestbook margin in warm lamplight, the ninth door of the second round visited kindly. Alder left the cabin lamp burning.",
  "material": "wickthread", "count": 2, "coins": 236
 },
 "clover_pavilion": {
  "target": "oldroot_shrine",
  "title": "Pavilion Seeds for Burdock, Seventeenth Ask",
  "ask": "Second visits move where my ninth ask first sent you: ask Burdock at the Oldroot Shrine whether a pinch of pavilion seeds would serve along the calendar margin, both calendars agreeing on the day.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. Pavilion seeds for the calendar margin, a second visit to a glad door, whenever your road turns shrineward kindly.",
  "target_line": "Pippa's seeds by my calendar? Gladly. Both calendars agreeing, and now a garden coming twice over. Tell Pippa the shrine lamp glows green thanks.",
  "done": "The seeds rest along the calendar margin in warm light, root marks keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 237
 },
 "oldroot_shrine": {
  "target": "moonreed_hut",
  "title": "Root Mark for Nerin, Seventeenth Ask",
  "ask": "The chain of small kindnesses comes round again, moving to my ninth ask's door: tell Nerin at the Moonreed Hut that a root mark from the shrine shelf waits for the reed door margin, no hurry on it.",
  "remind": "Nerin weaves reeds at the Moonreed Hut. Word that a root mark waits for the reed door margin, a second visit, whenever your road turns marshward kindly.",
  "target_line": "Burdock thought of my reed door again? Then the evening improves twice. Woven reeds, kept places, and roots beside the weaving. Tell Burdock the hut lantern thanks the shrine.",
  "done": "Word delivered and gift received at the Moonreed Hut, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 238
 },
 "aether_windhouse": {
  "target": "starweft_lens",
  "title": "Sail Patch for Vesper, Seventeenth Ask",
  "ask": "Second visits move to the door my ninth ask first sent you to: carry a spare sail patch, light as breath, to Vesper at the Starweft Lens for the ledger cover's weather edge, with thanks attached.",
  "remind": "Vesper watches the sky from the Starweft Lens. A sail patch for the ledger cover, a second visit, whenever your road climbs kindly.",
  "target_line": "Cirrus sends sailcloth to the lens tower again? Gladly. A sky beneath a sky, and a little wind over the ledger twice over. Tell Cirrus the tower lamp glows thanks.",
  "done": "It rests on the ledger cover edge in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "stew", "count": 1, "coins": 239
 },
 "starweft_lens": {
  "target": "nimbus_camp",
  "title": "Star Note for Lark, Seventeenth Ask",
  "ask": "Second visits move where my ninth ask first sent you: ask Lark at Nimbus Camp whether a dated star note would serve in the chart margin, saying nothing either way about the tree.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A dated star note for the chart margin, a second visit, whenever your road turns campward kindly.",
  "target_line": "Vesper's star note in my chart again? Gladly. Dated and undated side by side, and the stars counted kindly twice. Tell Vesper the campfire thanks the tower.",
  "done": "It serves, and then some: the chart margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "feather", "count": 3, "coins": 240
 },
 "nimbus_camp": {
  "target": "aether_windhouse",
  "title": "Journey Line for Cirrus, Seventeenth Ask",
  "ask": "Do not let the kindness cool at my threshold as the second round moves on: ask Cirrus at the Aether Windhouse to accept a journey line from the campfire chart for the survey shelf margin, neighbour to neighbour.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A campfire journey line for the survey shelf margin, a second visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark again? Accepted with both hands. Two arrows, neither crossed out, and now a sky journey beside them twice. Tell Lark the windhouse lantern thanks the campfire.",
  "done": "Accepted with both hands at the Aether Windhouse, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "mist", "count": 2, "coins": 241
 },
 "moonreed_hut": {
  "target": "bramble_cabin",
  "title": "Reed Tie for Alder, Seventeenth Ask",
  "ask": "Second visits move to the door my ninth ask first sent you to: carry a moonreed tie, woven high-water strong, to Alder at Bramble Cabin for the tally box's leaning edge, thanks attached.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A moonreed tie for the tally box edge, a second visit, whenever your road turns inland kindly.",
  "target_line": "From Nerin, by your carrying again? Then yes, gladly. A promise, never a debt, and the marsh tying them kindly twice. Tell Nerin the cabin lamp glows thanks.",
  "done": "It rests at Bramble Cabin in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "wickthread", "count": 2, "coins": 242
 },
 "shellsong_vault": {
  "target": "clover_pavilion",
  "title": "Archive Shell for Pippa, Seventeenth Ask",
  "ask": "Second visits move where my ninth ask first sent you: ask Pippa at the Clover Pavilion whether a smooth archive shell would serve along the seed tray margin, from my hands to theirs by way of yours.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. An archive shell for the tray margin, a second visit to a glad door, whenever your road turns gardenward kindly.",
  "target_line": "Tallow's shell in my pavilion again? Gladly. Watered soil, kept places, and now the marsh keeping company twice. Tell Tallow the pavilion lamp thanks the vault.",
  "done": "It serves, and then some: the seed tray margin looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 243
 },
 "tideglass_lodge": {
  "target": "shellsong_vault",
  "title": "Guestbook Crossing for Tallow, Seventeenth Ask",
  "ask": "The chain of small kindnesses comes round again, moving to my ninth ask's door: tell Tallow at the Shellsong Vault that a guestbook crossing, journeys instead of years, waits for the archive margin.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A guestbook crossing for the archive margin, a second visit, written as a journey, no hurry on it at all.",
  "target_line": "Passed onward from Mallow again? That is the best kind. Both accounts, both banks, and a crossing beside the archive twice. Tell Mallow the vault lantern thanks the porch.",
  "done": "Word delivered and gift received at the Shellsong Vault, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 244
 },
}
static func voice_id(id:String)->String:return VOICES.get(id,"")
static func second_ask(id:String)->String:return "ch2hr_ask_"+id
static func second_met(id:String)->String:return "ch2hr_met_"+id
static func second_done(id:String)->String:return "ch2hr_done_"+id
## Eighteenth asks (wave 58): second visits continue --
## the seventeenth ask returned each giver to their ninth
## ask's door, so the eighteenth moves to the door their
## tenth ask revisited, chain-gated on their own
## seventeenth ask. Targets once, none repeats the giver's
## seventeenth door. State lives only in flags.chests
## string keys (ch2hr_ask18_/ch2hr_met18_/ch2hr_done18_ +
## giver room): no new save fields, no mystery answered.
const EIGHTEENTH := {
 "bramble_cabin": {
  "target": "aether_windhouse",
  "title": "Tally Line for Cirrus, Eighteenth Ask",
  "ask": "Second visits come round to the door my tenth ask revisited: ask Cirrus at the Aether Windhouse whether a tally line from my grandfather's box may rest in the survey margin, a promise and never a debt, both arrows still open.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A tally line for the survey margin, a second visit, whenever your road climbs kindly.",
  "target_line": "Alder's tally line in my survey a third time? Gladly. The wind returns, the tally returns, and both routes stay open. Tell Alder the windhouse lantern thanks the cabin.",
  "done": "The tally line rests in the survey margin in warm lamplight, the tenth door of the second round visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "wickthread", "count": 2, "coins": 245
 },
 "clover_pavilion": {
  "target": "starweft_lens",
  "title": "Pavilion Seeds for Vesper, Eighteenth Ask",
  "ask": "Second visits come round where my tenth ask revisited: ask Vesper at the Starweft Lens whether a pinch of pavilion seeds would serve along the ledger shelf edge, both calendars agreeing it is a good day for them.",
  "remind": "Vesper watches the sky from the Starweft Lens. Pavilion seeds for the ledger shelf, a second visit, whenever your road climbs to the tower.",
  "target_line": "Pippa's seeds on my shelf a third time? Gladly. Both accounts, both banks, and a garden coming round again. Tell Pippa the tower lamp glows thanks.",
  "done": "The seeds rest along the ledger shelf edge in warm light, star note and ribbon keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 246
 },
 "oldroot_shrine": {
  "target": "nimbus_camp",
  "title": "Root Mark for Lark, Eighteenth Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my tenth ask's door: tell Lark at Nimbus Camp that a root mark from the shrine shelf waits for the travelling map's margin whenever the road is kind.",
  "remind": "Lark charts the sky roads from Nimbus Camp. Word that a root mark waits for the map's margin, a second visit, no hurry on it at all.",
  "target_line": "Burdock thought of my door a third time? Then the day improves again. Two dates woven in, and now roots beside the stars once more. Tell Burdock the campfire thanks the shrine.",
  "done": "Word delivered and gift received at Nimbus Camp, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 247
 },
 "aether_windhouse": {
  "target": "moonreed_hut",
  "title": "Sail Patch for Nerin, Eighteenth Ask",
  "ask": "Second visits come round to the door my tenth ask revisited: carry a spare sail patch, light as breath, to Nerin at the Moonreed Hut for the reed door's weather edge, with thanks and no hurry attached.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. A sail patch for the reed door, a second visit, whenever your road descends kindly.",
  "target_line": "Cirrus sends sailcloth to the marsh a third time? Gladly. Two dates woven in, and now a little wind in the reeds again. Tell Cirrus the hut lantern thanks the windhouse.",
  "done": "It rests on the Moonreed Hut reed door in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "stew", "count": 1, "coins": 248
 },
 "starweft_lens": {
  "target": "shellsong_vault",
  "title": "Star Note for Tallow, Eighteenth Ask",
  "ask": "Second visits come round where my tenth ask revisited: ask Tallow at the Shellsong Vault whether a dated star note would serve in the archive margin, saying nothing either way about where the tree ends.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A dated star note for the archive margin, a second visit, whenever your road descends.",
  "target_line": "Vesper's star note in my archive a third time? Gladly. Dated and undated side by side, and the stars counted kindly again. Tell Vesper the archive lamp thanks the tower.",
  "done": "It serves, and then some: the archive margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "feather", "count": 3, "coins": 249
 },
 "nimbus_camp": {
  "target": "tideglass_lodge",
  "title": "Journey Line for Mallow, Eighteenth Ask",
  "ask": "Do not let the kindness cool at my threshold as the second round comes round: ask Mallow at the Tideglass Lodge to accept a journey line from the campfire chart for the guestbook margin, neighbour to neighbour.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A campfire journey line for the guestbook margin, a second visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark a third time? Accepted with both hands. Journeys instead of years, and now a sky journey among them again. Tell Lark the porch lantern glows thanks.",
  "done": "Accepted with both hands at the Tideglass Lodge guestbook, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "mist", "count": 2, "coins": 250
 },
 "moonreed_hut": {
  "target": "clover_pavilion",
  "title": "Reed Tie for Pippa, Eighteenth Ask",
  "ask": "Second visits come round to the door my tenth ask revisited: carry a moonreed tie, woven high-water strong, to Pippa at the Clover Pavilion for the seed tray that leans, with thanks and no hurry attached.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A moonreed tie for the leaning tray, a second visit, whenever your road turns inland.",
  "target_line": "From Nerin, by your carrying a third time? Then yes, gladly. Watered soil, kept places, and the marsh tying them kindly again. Tell Nerin the pavilion glows green thanks.",
  "done": "It rests at the Clover Pavilion in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "wickthread", "count": 2, "coins": 251
 },
 "shellsong_vault": {
  "target": "oldroot_shrine",
  "title": "Archive Shell for Burdock, Eighteenth Ask",
  "ask": "Second visits come round where my tenth ask revisited: ask Burdock at the Oldroot Shrine whether a smooth archive shell would serve along the shrine shelf, from my hands to theirs by way of yours, its journey welcome anyway.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. An archive shell for the shrine shelf, a second visit, whenever your road turns inland.",
  "target_line": "Tallow's shell on my shelf a third time? Gladly. Both accounts, both banks, and now the marsh keeping company again. Tell Tallow the shrine lamp glows thanks.",
  "done": "It serves, and then some: the shrine shelf looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 252
 },
 "tideglass_lodge": {
  "target": "bramble_cabin",
  "title": "Guestbook Crossing for Alder, Eighteenth Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my tenth ask's door: tell Alder at Bramble Cabin that a guestbook crossing, journeys instead of years, waits for the tally box whenever the road is kind.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. Word that a guestbook crossing waits for the tally box, a second visit, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow a third time? That is the best kind. Journeys beside seeds, and a crossing beside them again. Tell Mallow the cabin lamp thanks the porch.",
  "done": "Word delivered and gift received at Bramble Cabin, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 253
 },
}
## Nineteenth asks (wave 60): third visits continue --
## the eighteenth ask returned each giver to their tenth
## ask's door, so the nineteenth moves to the door their
## eleventh ask visited, chain-gated on their own
## eighteenth ask. Targets once, none repeats the giver's
## eighteenth door. State lives only in flags.chests
## string keys (ch2hr_ask19_/ch2hr_met19_/ch2hr_done19_ +
## giver room): no new save fields, no mystery answered.
const NINETEENTH := {
 "bramble_cabin": {
  "target": "moonreed_hut",
  "title": "Tally Line for Nerin, Nineteenth Ask",
  "ask": "Third visits come round to the door my eleventh ask visited: ask Nerin at the Moonreed Hut whether a tally line from my grandfather's box may rest in the reed margin, a promise and never a debt, both arrows still open.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. A tally line for the reed margin, a third visit, whenever your road descends kindly.",
  "target_line": "Alder's tally line in my reeds a third time? Gladly. The water returns, the tally returns, and both routes stay open. Tell Alder the hut lantern thanks the cabin.",
  "done": "The tally line rests in the reed margin in warm lamplight, the eleventh door of the third round visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "stew", "count": 1, "coins": 254
 },
 "clover_pavilion": {
  "target": "tideglass_lodge",
  "title": "Pavilion Seeds for Mallow, Nineteenth Ask",
  "ask": "Third visits come round where my eleventh ask visited: ask Mallow at the Tideglass Lodge whether a pinch of pavilion seeds would serve along the guestbook shelf edge, both calendars agreeing it is a good day for them.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. Pavilion seeds for the guestbook shelf, a third visit, whenever your road turns marshward.",
  "target_line": "Pippa's seeds on my shelf a third time? Gladly. Both accounts, both banks, and a garden coming round again. Tell Pippa the porch lamp glows thanks.",
  "done": "The seeds rest along the guestbook shelf edge in warm light, journey line and ribbon keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 255
 },
 "oldroot_shrine": {
  "target": "shellsong_vault",
  "title": "Root Mark for Tallow, Nineteenth Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my eleventh ask's door: tell Tallow at the Shellsong Vault that a root mark from the shrine shelf waits for the archive margin whenever the road is kind.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. Word that a root mark waits for the archive margin, a third visit, no hurry on it at all.",
  "target_line": "Burdock thought of my door a third time? Then the day improves again. Two dates woven in, and now roots beside the shells once more. Tell Burdock the vault lantern thanks the shrine.",
  "done": "Word delivered and gift received at the Shellsong Vault, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 256
 },
 "aether_windhouse": {
  "target": "oldroot_shrine",
  "title": "Sail Patch for Burdock, Nineteenth Ask",
  "ask": "Third visits come round to the door my eleventh ask visited: carry a spare sail patch, light as breath, to Burdock at the Oldroot Shrine for the shrine shelf's weather edge, with thanks and no hurry attached.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A sail patch for the shrine shelf, a third visit, whenever your road turns inland.",
  "target_line": "Cirrus sends sailcloth to the shrine a third time? Gladly. Two dates woven in, and now a little wind in the roots again. Tell Cirrus the shrine lamp thanks the windhouse.",
  "done": "It rests on the Oldroot Shrine shelf in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "wickthread", "count": 2, "coins": 257
 },
 "starweft_lens": {
  "target": "clover_pavilion",
  "title": "Star Note for Pippa, Nineteenth Ask",
  "ask": "Third visits come round where my eleventh ask visited: ask Pippa at the Clover Pavilion whether a dated star note would serve in the seed tray margin, saying nothing either way about where the tree ends.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A dated star note for the tray margin, a third visit, whenever your road turns inland.",
  "target_line": "Vesper's star note by my trays a third time? Gladly. Dated and undated side by side, and the stars counted kindly again. Tell Vesper the pavilion glows green thanks.",
  "done": "It serves, and then some: the seed tray margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "lantern_amber", "count": 3, "coins": 258
 },
 "nimbus_camp": {
  "target": "bramble_cabin",
  "title": "Journey Line for Alder, Nineteenth Ask",
  "ask": "Do not let the kindness cool at my threshold as the third round comes round: ask Alder at Bramble Cabin to accept a journey line from the campfire chart for the tally box margin, neighbour to neighbour.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A campfire journey line for the tally box, a third visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark a third time? Accepted with both hands. Journeys instead of years, and now a sky journey among them again. Tell Lark the cabin lamp glows thanks.",
  "done": "Accepted with both hands at Bramble Cabin, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "bark", "count": 2, "coins": 259
 },
 "moonreed_hut": {
  "target": "starweft_lens",
  "title": "Reed Tie for Vesper, Nineteenth Ask",
  "ask": "Third visits come round to the door my eleventh ask visited: carry a moonreed tie, woven high-water strong, to Vesper at the Starweft Lens for the ledger shelf that leans, with thanks and no hurry attached.",
  "remind": "Vesper watches the sky from the Starweft Lens. A moonreed tie for the leaning ledger shelf, a third visit, whenever your road climbs to the tower.",
  "target_line": "From Nerin, by your carrying a third time? Then yes, gladly. Watered soil, kept places, and the marsh tying them kindly again. Tell Nerin the tower lamp glows thanks.",
  "done": "It rests at the Starweft Lens in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "stew", "count": 1, "coins": 260
 },
 "shellsong_vault": {
  "target": "nimbus_camp",
  "title": "Archive Shell for Lark, Nineteenth Ask",
  "ask": "Third visits come round where my eleventh ask visited: ask Lark at Nimbus Camp whether a smooth archive shell would serve along the travelling map's edge, from my hands to theirs by way of yours, its journey welcome anyway.",
  "remind": "Lark charts the sky roads from Nimbus Camp. An archive shell for the map's edge, a third visit, whenever your road climbs kindly.",
  "target_line": "Tallow's shell by my map a third time? Gladly. Both accounts, both banks, and now the marsh keeping company again. Tell Tallow the campfire glows thanks.",
  "done": "It serves, and then some: the travelling map's edge looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 261
 },
 "tideglass_lodge": {
  "target": "aether_windhouse",
  "title": "Guestbook Crossing for Cirrus, Nineteenth Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my eleventh ask's door: tell Cirrus at the Aether Windhouse that a guestbook crossing, journeys instead of years, waits for the survey margin whenever the road is kind.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. Word that a guestbook crossing waits for the survey margin, a third visit, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow a third time? That is the best kind. Journeys beside routes, and a crossing beside them again. Tell Mallow the windhouse lantern thanks the porch.",
  "done": "Word delivered and gift received at the Aether Windhouse, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 262
 },
}
## Twentieth asks (wave 62): third visits continue --
## the nineteenth ask returned each giver to their eleventh
## ask's door, so the twentieth moves to the door their
## twelfth ask visited, chain-gated on their own
## nineteenth ask. Targets once, none repeats the giver's
## nineteenth door. State lives only in flags.chests
## string keys (ch2hr_ask20_/ch2hr_met20_/ch2hr_done20_ +
## giver room): no new save fields, no mystery answered.
const TWENTIETH := {
 "bramble_cabin": {
  "target": "starweft_lens",
  "title": "Tally Line for Vesper, Twentieth Ask",
  "ask": "Third visits come round to the door my twelfth ask visited: ask Vesper at the Starweft Lens whether a tally line from my grandfather's box may rest in the ledger margin, a promise and never a debt, both arrows still open.",
  "remind": "Vesper watches the sky from the Starweft Lens. A tally line for the ledger margin, a third visit, whenever your road climbs kindly.",
  "target_line": "Alder's tally line in my ledger a third time? Gladly. The stars return, the tally returns, and both routes stay open. Tell Alder the tower lamp thanks the cabin.",
  "done": "The tally line rests in the ledger margin in warm lamplight, the twelfth door of the third round visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "wickthread", "count": 2, "coins": 263
 },
 "clover_pavilion": {
  "target": "shellsong_vault",
  "title": "Pavilion Seeds for Tallow, Twentieth Ask",
  "ask": "Third visits come round where my twelfth ask visited: ask Tallow at the Shellsong Vault whether a pinch of pavilion seeds would serve along the archive shelf edge, both calendars agreeing it is a good day for them.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. Pavilion seeds for the archive shelf, a third visit, whenever your road descends.",
  "target_line": "Pippa's seeds on my shelf a third time? Gladly. Both accounts, both banks, and a garden coming round again. Tell Pippa the archive lamp glows thanks.",
  "done": "The seeds rest along the archive shelf edge in warm light, star note and ribbon keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 264
 },
 "oldroot_shrine": {
  "target": "bramble_cabin",
  "title": "Root Mark for Alder, Twentieth Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my twelfth ask's door: tell Alder at Bramble Cabin that a root mark from the shrine shelf waits for the tally box margin whenever the road is kind.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. Word that a root mark waits for the tally box, a third visit, no hurry on it at all.",
  "target_line": "Burdock thought of my door a third time? Then the day improves again. Two dates woven in, and now roots beside the seeds once more. Tell Burdock the cabin lamp thanks the shrine.",
  "done": "Word delivered and gift received at Bramble Cabin, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 265
 },
 "aether_windhouse": {
  "target": "clover_pavilion",
  "title": "Sail Patch for Pippa, Twentieth Ask",
  "ask": "Third visits come round to the door my twelfth ask visited: carry a spare sail patch, light as breath, to Pippa at the Clover Pavilion for the seed tray's weather edge, with thanks and no hurry attached.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A sail patch for the tray edge, a third visit, whenever your road turns inland.",
  "target_line": "Cirrus sends sailcloth to the pavilion a third time? Gladly. Two dates woven in, and now a little wind in the seedlings again. Tell Cirrus the pavilion glows green thanks.",
  "done": "It rests on the Clover Pavilion tray edge in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "stew", "count": 1, "coins": 266
 },
 "starweft_lens": {
  "target": "aether_windhouse",
  "title": "Star Note for Cirrus, Twentieth Ask",
  "ask": "Third visits come round where my twelfth ask visited: ask Cirrus at the Aether Windhouse whether a dated star note would serve in the survey margin, saying nothing either way about where the tree ends.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A dated star note for the survey margin, a third visit, whenever your road climbs.",
  "target_line": "Vesper's star note in my survey a third time? Gladly. Dated and undated side by side, and the stars counted kindly again. Tell Vesper the windhouse lantern thanks the tower.",
  "done": "It serves, and then some: the survey margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "feather", "count": 3, "coins": 267
 },
 "nimbus_camp": {
  "target": "oldroot_shrine",
  "title": "Journey Line for Burdock, Twentieth Ask",
  "ask": "Do not let the kindness cool at my threshold as the third round comes round: ask Burdock at the Oldroot Shrine to accept a journey line from the campfire chart for the shrine shelf margin, neighbour to neighbour.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A campfire journey line for the shrine shelf, a third visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark a third time? Accepted with both hands. Journeys instead of years, and now a sky journey among them again. Tell Lark the shrine lamp glows thanks.",
  "done": "Accepted with both hands at the Oldroot Shrine shelf, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "mist", "count": 2, "coins": 268
 },
 "moonreed_hut": {
  "target": "nimbus_camp",
  "title": "Reed Tie for Lark, Twentieth Ask",
  "ask": "Third visits come round to the door my twelfth ask visited: carry a moonreed tie, woven high-water strong, to Lark at Nimbus Camp for the travelling map that leans, with thanks and no hurry attached.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A moonreed tie for the leaning map, a third visit, whenever your road climbs kindly.",
  "target_line": "From Nerin, by your carrying a third time? Then yes, gladly. Watered soil, kept places, and the marsh tying them kindly again. Tell Nerin the campfire glows thanks.",
  "done": "It rests at Nimbus Camp in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "wickthread", "count": 2, "coins": 269
 },
 "shellsong_vault": {
  "target": "tideglass_lodge",
  "title": "Archive Shell for Mallow, Twentieth Ask",
  "ask": "Third visits come round where my twelfth ask visited: ask Mallow at the Tideglass Lodge whether a smooth archive shell would serve along the guestbook shelf, from my hands to theirs by way of yours, its journey welcome anyway.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. An archive shell for the guestbook shelf, a third visit, whenever your road turns marshward.",
  "target_line": "Tallow's shell on my shelf a third time? Gladly. Both accounts, both banks, and now the marsh keeping company again. Tell Tallow the porch lantern glows thanks.",
  "done": "It serves, and then some: the guestbook shelf looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 270
 },
 "tideglass_lodge": {
  "target": "moonreed_hut",
  "title": "Guestbook Crossing for Nerin, Twentieth Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my twelfth ask's door: tell Nerin at the Moonreed Hut that a guestbook crossing, journeys instead of years, waits for the reed margin whenever the road is kind.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. Word that a guestbook crossing waits for the reed margin, a third visit, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow a third time? That is the best kind. Journeys beside reeds, and a crossing beside them again. Tell Mallow the hut lantern thanks the porch.",
  "done": "Word delivered and gift received at the Moonreed Hut, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 271
 },
}
## Twenty-first asks (wave 64): third visits continue --
## the twentieth ask returned each giver to their twelfth
## ask's door, so the twenty-first moves to the door their
## thirteenth ask visited, chain-gated on their own
## twentieth ask. Targets once, none repeats the giver's
## twentieth door. State lives only in flags.chests
## string keys (ch2hr_ask21_/ch2hr_met21_/ch2hr_done21_ +
## giver room): no new save fields, no mystery answered.
const TWENTY_FIRST := {
 "bramble_cabin": {
  "target": "oldroot_shrine",
  "title": "Tally Line for Burdock, Twenty-first Ask",
  "ask": "Third visits come round to the door my thirteenth ask visited: ask Burdock at the Oldroot Shrine whether a tally line from my grandfather's box may rest in the shrine shelf margin, a promise and never a debt, both arrows still open.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A tally line for the shrine shelf, a third visit, whenever your road turns rootward.",
  "target_line": "Alder's tally line on my shelf a third time? Gladly. The roots return, the tally returns, and both routes stay open. Tell Alder the shrine lamp thanks the cabin.",
  "done": "The tally line rests on the shrine shelf in warm lamplight, the thirteenth door of the third round visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "stew", "count": 1, "coins": 272
 },
 "clover_pavilion": {
  "target": "aether_windhouse",
  "title": "Pavilion Seeds for Cirrus, Twenty-first Ask",
  "ask": "Third visits come round where my thirteenth ask visited: ask Cirrus at the Aether Windhouse whether a pinch of pavilion seeds would serve along the survey margin edge, both calendars agreeing it is a good day for them.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. Pavilion seeds for the survey margin, a third visit, whenever your road climbs kindly.",
  "target_line": "Pippa's seeds in my survey a third time? Gladly. Both accounts, both banks, and a garden coming round again. Tell Pippa the windhouse lantern glows thanks.",
  "done": "The seeds rest along the survey margin edge in warm light, star note and ribbon keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 273
 },
 "oldroot_shrine": {
  "target": "starweft_lens",
  "title": "Root Mark for Vesper, Twenty-first Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my thirteenth ask's door: tell Vesper at the Starweft Lens that a root mark from the shrine shelf waits for the ledger margin whenever the road is kind.",
  "remind": "Vesper watches the sky from the Starweft Lens. Word that a root mark waits for the ledger margin, a third visit, no hurry on it at all.",
  "target_line": "Burdock thought of my door a third time? Then the night improves again. Two dates woven in, and now roots beside the stars once more. Tell Burdock the tower lamp thanks the shrine.",
  "done": "Word delivered and gift received at the Starweft Lens, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 274
 },
 "aether_windhouse": {
  "target": "nimbus_camp",
  "title": "Sail Patch for Lark, Twenty-first Ask",
  "ask": "Third visits come round to the door my thirteenth ask visited: carry a spare sail patch, light as breath, to Lark at Nimbus Camp for the travelling map's weather edge, with thanks and no hurry attached.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A sail patch for the map edge, a third visit, whenever your road climbs kindly.",
  "target_line": "Cirrus sends sailcloth to the camp a third time? Gladly. Two dates woven in, and now a little wind in the map corners again. Tell Cirrus the campfire glows thanks.",
  "done": "It rests on the Nimbus Camp map edge in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "wickthread", "count": 2, "coins": 275
 },
 "starweft_lens": {
  "target": "moonreed_hut",
  "title": "Star Note for Nerin, Twenty-first Ask",
  "ask": "Third visits come round where my thirteenth ask visited: ask Nerin at the Moonreed Hut whether a dated star note would serve in the reed margin, saying nothing either way about where the tree ends.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. A dated star note for the reed margin, a third visit, whenever your road turns marshward.",
  "target_line": "Vesper's star note in my reeds a third time? Gladly. Dated and undated side by side, and the stars counted kindly again. Tell Vesper the hut lantern thanks the tower.",
  "done": "It serves, and then some: the reed margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "lantern_amber", "count": 3, "coins": 276
 },
 "nimbus_camp": {
  "target": "shellsong_vault",
  "title": "Journey Line for Tallow, Twenty-first Ask",
  "ask": "Do not let the kindness cool at my threshold as the third round comes round: ask Tallow at the Shellsong Vault to accept a journey line from the campfire chart for the archive shelf margin, neighbour to neighbour.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A campfire journey line for the archive shelf, a third visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark a third time? Accepted with both hands. Journeys instead of years, and now a sky journey among them again. Tell Lark the archive lamp glows thanks.",
  "done": "Accepted with both hands at the Shellsong Vault shelf, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "bark", "count": 2, "coins": 277
 },
 "moonreed_hut": {
  "target": "tideglass_lodge",
  "title": "Reed Tie for Mallow, Twenty-first Ask",
  "ask": "Third visits come round to the door my thirteenth ask visited: carry a moonreed tie, woven high-water strong, to Mallow at the Tideglass Lodge for the guestbook that leans, with thanks and no hurry attached.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A moonreed tie for the leaning guestbook, a third visit, whenever your road turns marshward.",
  "target_line": "From Nerin, by your carrying a third time? Then yes, gladly. Watered soil, kept places, and the marsh tying them kindly again. Tell Nerin the porch lantern glows thanks.",
  "done": "It rests at the Tideglass Lodge in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "stew", "count": 1, "coins": 278
 },
 "shellsong_vault": {
  "target": "bramble_cabin",
  "title": "Archive Shell for Alder, Twenty-first Ask",
  "ask": "Third visits come round where my thirteenth ask visited: ask Alder at Bramble Cabin whether a smooth archive shell would serve along the tally box shelf, from my hands to theirs by way of yours, its journey welcome anyway.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. An archive shell for the tally box shelf, a third visit, whenever your road turns cabinward.",
  "target_line": "Tallow's shell on my shelf a third time? Gladly. Both accounts, both banks, and now the marsh keeping company again. Tell Tallow the cabin lamp glows thanks.",
  "done": "It serves, and then some: the tally box shelf looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 279
 },
 "tideglass_lodge": {
  "target": "clover_pavilion",
  "title": "Guestbook Crossing for Pippa, Twenty-first Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my thirteenth ask's door: tell Pippa at the Clover Pavilion that a guestbook crossing, journeys instead of years, waits for the seed tray margin whenever the road is kind.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. Word that a guestbook crossing waits for the tray margin, a third visit, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow a third time? That is the best kind. Journeys beside seedlings, and a crossing beside them again. Tell Mallow the pavilion lantern thanks the porch.",
  "done": "Word delivered and gift received at the Clover Pavilion, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 280
 },
}
## Twenty-second asks (wave 66): third visits continue --
## the twenty-first ask returned each giver to their
## thirteenth ask's door, so the twenty-second moves to
## the door their fourteenth ask visited, chain-gated on
## their own twenty-first ask. Targets once, none repeats
## the giver's twenty-first door. State lives only in
## flags.chests string keys (ch2hr_ask22_/ch2hr_met22_/
## ch2hr_done22_ + giver room): no new save fields, no
## mystery answered.
const TWENTY_SECOND := {
 "bramble_cabin": {
  "target": "clover_pavilion",
  "title": "Tally Line for Pippa, Twenty-second Ask",
  "ask": "Third visits come round to the door my fourteenth ask visited: ask Pippa at the Clover Pavilion whether a tally line from my grandfather's box may rest in the seed tray margin, a promise and never a debt, both dates woven in.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A tally line for the seed tray margin, a third visit, whenever your road turns gardenward kindly.",
  "target_line": "Alder's tally line among my seed trays? Gladly. Two dates woven in, and now a promise beside them a third time. Tell Alder the pavilion glows green thanks.",
  "done": "The tally line rests in the seed tray margin in warm lamplight, the fourteenth door of the third round visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "wickthread", "count": 2, "coins": 281
 },
 "clover_pavilion": {
  "target": "bramble_cabin",
  "title": "Pavilion Seeds for Alder, Twenty-second Ask",
  "ask": "Third visits come round where my fourteenth ask visited: ask Alder at Bramble Cabin whether a pinch of pavilion seeds would serve along the tally box edge, both calendars agreeing it is a good day for them.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. Pavilion seeds for the tally box edge, a third visit to a glad door, whenever your road turns inland kindly.",
  "target_line": "Pippa's seeds by my tally again? Gladly. Journeys instead of years, and a garden coming round a third time. Tell Pippa the cabin lamp glows thanks.",
  "done": "The seeds rest along the tally box edge in warm light, crossing and ribbon keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 282
 },
 "oldroot_shrine": {
  "target": "aether_windhouse",
  "title": "Root Mark for Cirrus, Twenty-second Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my fourteenth ask's door: tell Cirrus at the Aether Windhouse that a root mark from the shrine shelf waits for the survey margin whenever the road is kind.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. Word that a root mark waits for the survey margin, a third visit, no hurry on it at all.",
  "target_line": "Burdock thought of my door again? Then the day improves a third time. Both routes open, and now roots beside the surveys. Tell Burdock the windhouse lantern thanks the shrine.",
  "done": "Word delivered and gift received at the Aether Windhouse, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 283
 },
 "aether_windhouse": {
  "target": "shellsong_vault",
  "title": "Sail Patch for Tallow, Twenty-second Ask",
  "ask": "Third visits come round to the door my fourteenth ask visited: carry a spare sail patch, light as breath, to Tallow at the Shellsong Vault for the archive shelf's weather edge, with thanks and no hurry attached.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A sail patch for the archive shelf edge, a third visit, whenever your road descends kindly.",
  "target_line": "Cirrus sends sailcloth to the archive again? Gladly. Both accounts, both banks, and a little wind among the shells a third time over. Tell Cirrus the vault lantern glows thanks.",
  "done": "It rests on the Shellsong Vault archive shelf edge in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "stew", "count": 1, "coins": 284
 },
 "starweft_lens": {
  "target": "tideglass_lodge",
  "title": "Star Note for Mallow, Twenty-second Ask",
  "ask": "Third visits come round where my fourteenth ask visited: ask Mallow at the Tideglass Lodge whether a dated star note would serve in the guestbook margin, saying nothing either way about where the tree ends.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A dated star note for the guestbook margin, a third visit, whenever your road descends kindly.",
  "target_line": "Vesper's star note in my guestbook again? Gladly. Watered soil, kept places, and the stars counted kindly a third time. Tell Vesper the porch lantern thanks the tower.",
  "done": "It serves, and then some: the guestbook margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "feather", "count": 3, "coins": 285
 },
 "nimbus_camp": {
  "target": "starweft_lens",
  "title": "Journey Line for Vesper, Twenty-second Ask",
  "ask": "Do not let the kindness cool at my threshold as the third round comes round: ask Vesper at the Starweft Lens to accept a journey line from the campfire chart for the ledger shelf margin, neighbour to neighbour.",
  "remind": "Vesper watches the sky from the Starweft Lens. A campfire journey line for the ledger shelf, a third visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark again? Accepted with both hands. A sky beneath a sky, and now a sky journey beside the ledgers a third time. Tell Lark the tower lamp thanks the campfire.",
  "done": "Accepted with both hands at the Starweft Lens, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "mist", "count": 2, "coins": 286
 },
 "moonreed_hut": {
  "target": "oldroot_shrine",
  "title": "Reed Tie for Burdock, Twenty-second Ask",
  "ask": "Third visits come round to the door my fourteenth ask visited: carry a moonreed tie, woven high-water strong, to Burdock at the Oldroot Shrine for the calendar shelf's leaning edge, with thanks and no hurry attached.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A moonreed tie for the calendar shelf edge, a third visit, whenever your road turns inland kindly.",
  "target_line": "From Nerin, by your carrying again? Then yes, gladly. Dated and undated side by side, and the marsh tying them kindly a third time. Tell Nerin the shrine lamp glows thanks.",
  "done": "It rests at the Oldroot Shrine in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "wickthread", "count": 2, "coins": 287
 },
 "shellsong_vault": {
  "target": "moonreed_hut",
  "title": "Archive Shell for Nerin, Twenty-second Ask",
  "ask": "Third visits come round where my fourteenth ask visited: ask Nerin at the Moonreed Hut whether a smooth archive shell would serve along the reed door margin, from my hands to theirs by way of yours, its journey welcome anyway.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. An archive shell for the reed door, a third visit to a glad door, whenever your road descends kindly.",
  "target_line": "Tallow's shell in my hut again? Gladly. Two histories in the door, and now the marsh keeping company a third time. Tell Tallow the hut lantern thanks the vault.",
  "done": "It serves, and then some: the reed door margin looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 288
 },
 "tideglass_lodge": {
  "target": "nimbus_camp",
  "title": "Guestbook Crossing for Lark, Twenty-second Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my fourteenth ask's door: tell Lark at Nimbus Camp that a guestbook crossing, journeys instead of years, waits for the travelling map margin whenever the road is kind.",
  "remind": "Lark charts the sky roads from Nimbus Camp. Word that a guestbook crossing waits for the travelling map, a third visit, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow again? That is the best kind. Right side up or not, and a crossing beside the charts a third time. Tell Mallow the campfire thanks the porch.",
  "done": "Word delivered and gift received at Nimbus Camp, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 289
 },
}
## Twenty-third asks (wave 68): third visits continue --
## the twenty-second ask returned each giver to their
## fourteenth ask's door, so the twenty-third moves to
## the door their fifteenth ask visited, chain-gated on
## their own twenty-second ask. Targets once, none repeats
## the giver's twenty-second door. State lives only in
## flags.chests string keys (ch2hr_ask23_/ch2hr_met23_/
## ch2hr_done23_ + giver room): no new save fields, no
## mystery answered.
const TWENTY_THIRD := {
 "bramble_cabin": {
  "target": "nimbus_camp",
  "title": "Tally Line for Lark, Twenty-third Ask",
  "ask": "Third visits come round to the door my fifteenth ask visited: ask Lark at Nimbus Camp whether a tally line from my grandfather's box may rest in the travelling map margin, a promise and never a debt, both dates woven in.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A tally line for the travelling map margin, a third visit, whenever your road climbs kindly.",
  "target_line": "Alder's tally line beside my charts a third time? Gladly. Journeys instead of years, and a promise beside them again. Tell Alder the campfire glows thanks.",
  "done": "The tally line rests in the travelling map margin in warm lamplight, the fifteenth door of the third round visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "stew", "count": 1, "coins": 290
 },
 "clover_pavilion": {
  "target": "moonreed_hut",
  "title": "Pavilion Seeds for Nerin, Twenty-third Ask",
  "ask": "Third visits come round where my fifteenth ask visited: ask Nerin at the Moonreed Hut whether a pinch of pavilion seeds would serve along the reed door margin, both calendars agreeing it is a good day for them.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. Pavilion seeds for the reed door margin, a third visit, whenever your road descends kindly.",
  "target_line": "Pippa's seeds by my reed door a third time? Gladly. Dated and undated side by side, and a garden coming round again. Tell Pippa the hut lantern glows thanks.",
  "done": "The seeds rest along the reed door margin in warm light, star note and shell keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 291
 },
 "oldroot_shrine": {
  "target": "tideglass_lodge",
  "title": "Root Mark for Mallow, Twenty-third Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my fifteenth ask's door: tell Mallow at the Tideglass Lodge that a root mark from the shrine shelf waits for the guestbook margin whenever the road is kind.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. Word that a root mark waits for the guestbook margin, a third visit, no hurry on it at all.",
  "target_line": "Burdock thought of my door a third time? Then the day improves again. Watered soil, kept places, and now roots beside the guestbook once more. Tell Burdock the porch lantern thanks the shrine.",
  "done": "Word delivered and gift received at the Tideglass Lodge, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 292
 },
 "aether_windhouse": {
  "target": "bramble_cabin",
  "title": "Sail Patch for Alder, Twenty-third Ask",
  "ask": "Third visits come round to the door my fifteenth ask visited: carry a spare sail patch, light as breath, to Alder at Bramble Cabin for the tally box edge, with thanks and no hurry attached.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A sail patch for the tally box edge, a third visit, whenever your road turns inland kindly.",
  "target_line": "Cirrus sends sailcloth to the cabin a third time? Gladly. Both accounts, both banks, and a little wind among the tallies again. Tell Cirrus the cabin lamp glows thanks.",
  "done": "It rests on the Bramble Cabin tally box edge in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "wickthread", "count": 2, "coins": 293
 },
 "starweft_lens": {
  "target": "oldroot_shrine",
  "title": "Star Note for Burdock, Twenty-third Ask",
  "ask": "Third visits come round where my fifteenth ask visited: ask Burdock at the Oldroot Shrine whether a dated star note would serve in the calendar shelf margin, saying nothing either way about where the tree ends.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A dated star note for the calendar shelf margin, a third visit, whenever your road turns rootward.",
  "target_line": "Vesper's star note on my shelf a third time? Gladly. The roots return, the stars return, and both routes stay open. Tell Vesper the shrine lamp thanks the tower.",
  "done": "It serves, and then some: the calendar shelf margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "lantern_amber", "count": 3, "coins": 294
 },
 "nimbus_camp": {
  "target": "clover_pavilion",
  "title": "Journey Line for Pippa, Twenty-third Ask",
  "ask": "Do not let the kindness cool at my threshold as the third round comes round: ask Pippa at the Clover Pavilion to accept a journey line from the campfire chart for the seed tray margin, neighbour to neighbour.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A campfire journey line for the seed tray margin, a third visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark a third time? Accepted with both hands. Journeys beside seedlings, and now a sky journey among them again. Tell Lark the pavilion lantern thanks the campfire.",
  "done": "Accepted with both hands at the Clover Pavilion, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "bark", "count": 2, "coins": 295
 },
 "moonreed_hut": {
  "target": "shellsong_vault",
  "title": "Reed Tie for Tallow, Twenty-third Ask",
  "ask": "Third visits come round to the door my fifteenth ask visited: carry a moonreed tie, woven high-water strong, to Tallow at the Shellsong Vault for the archive shelf's leaning edge, with thanks and no hurry attached.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A moonreed tie for the archive shelf edge, a third visit, whenever your road descends kindly.",
  "target_line": "From Nerin, by your carrying a third time? Then yes, gladly. Two histories in the door, and the marsh tying them kindly again. Tell Nerin the vault lantern glows thanks.",
  "done": "It rests at the Shellsong Vault in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "stew", "count": 1, "coins": 296
 },
 "shellsong_vault": {
  "target": "aether_windhouse",
  "title": "Archive Shell for Cirrus, Twenty-third Ask",
  "ask": "Third visits come round where my fifteenth ask visited: ask Cirrus at the Aether Windhouse whether a smooth archive shell would serve along the survey margin, from my hands to theirs by way of yours, its journey welcome anyway.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. An archive shell for the survey margin, a third visit to a glad door, whenever your road climbs kindly.",
  "target_line": "Tallow's shell in my windhouse a third time? Gladly. Both routes open, and now the marsh keeping company again. Tell Tallow the windhouse lantern glows thanks.",
  "done": "It serves, and then some: the survey margin looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 297
 },
 "tideglass_lodge": {
  "target": "starweft_lens",
  "title": "Guestbook Crossing for Vesper, Twenty-third Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my fifteenth ask's door: tell Vesper at the Starweft Lens that a guestbook crossing, journeys instead of years, waits for the ledger shelf margin whenever the road is kind.",
  "remind": "Vesper watches the sky from the Starweft Lens. Word that a guestbook crossing waits for the ledger shelf, a third visit, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow a third time? That is the best kind. A sky beneath a sky, and a crossing beside the ledgers again. Tell Mallow the tower lamp thanks the porch.",
  "done": "Word delivered and gift received at the Starweft Lens, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 298
 },
}
## Twenty-fourth asks (wave 70): third visits continue --
## the twenty-third ask returned each giver to their
## fifteenth ask's door, so the twenty-fourth moves to
## the door their sixteenth ask visited, chain-gated on
## their own twenty-third ask. Targets once, none repeats
## the giver's twenty-third door. State lives only in
## flags.chests string keys (ch2hr_ask24_/ch2hr_met24_/
## ch2hr_done24_ + giver room): no new save fields, no
## mystery answered.
const TWENTY_FOURTH := {
 "bramble_cabin": {
  "target": "shellsong_vault",
  "title": "Tally Line for Tallow, Twenty-fourth Ask",
  "ask": "Third visits come round to the door my sixteenth ask visited: ask Tallow at the Shellsong Vault whether a tally line from my grandfather's box may rest in the archive margin, a promise and never a debt, both dates woven in.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A tally line for the archive margin, a third visit, whenever your road descends kindly.",
  "target_line": "Alder's tally line beside my archive a third time? Gladly. Journeys instead of years, and a promise beside them again. Tell Alder the vault lantern glows thanks.",
  "done": "The tally line rests in the archive margin in warm lamplight, the sixteenth door of the third round visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "wickthread", "count": 2, "coins": 299
 },
 "clover_pavilion": {
  "target": "nimbus_camp",
  "title": "Pavilion Seeds for Lark, Twenty-fourth Ask",
  "ask": "Third visits come round where my sixteenth ask visited: ask Lark at Nimbus Camp whether a pinch of pavilion seeds would serve along the chart margin, both calendars agreeing it is a good day for them.",
  "remind": "Lark charts the sky roads from Nimbus Camp. Pavilion seeds for the chart margin, a third visit, whenever your road climbs kindly.",
  "target_line": "Pippa's seeds by my charts a third time? Gladly. Dated and undated side by side, and a garden coming round again. Tell Pippa the campfire glows thanks.",
  "done": "The seeds rest along the chart margin in warm light, star note and shell keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 300
 },
 "oldroot_shrine": {
  "target": "clover_pavilion",
  "title": "Root Mark for Pippa, Twenty-fourth Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my sixteenth ask's door: tell Pippa at the Clover Pavilion that a root mark from the shrine shelf waits for the seed tray margin whenever the road is kind.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. Word that a root mark waits for the seed tray margin, a third visit, no hurry on it at all.",
  "target_line": "Burdock thought of my door a third time? Then the day improves again. Watered soil, kept places, and now roots beside the trays once more. Tell Burdock the pavilion lantern thanks the shrine.",
  "done": "Word delivered and gift received at the Clover Pavilion, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 301
 },
 "aether_windhouse": {
  "target": "tideglass_lodge",
  "title": "Sail Patch for Mallow, Twenty-fourth Ask",
  "ask": "Third visits come round to the door my sixteenth ask visited: carry a spare sail patch, light as breath, to Mallow at the Tideglass Lodge for the guestbook edge, with thanks and no hurry attached.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A sail patch for the guestbook edge, a third visit, whenever your road descends kindly.",
  "target_line": "Cirrus sends sailcloth to the lodge a third time? Gladly. Both accounts, both banks, and a little wind among the guestbook pages again. Tell Cirrus the porch lantern glows thanks.",
  "done": "It rests on the Tideglass Lodge guestbook edge in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "stew", "count": 1, "coins": 302
 },
 "starweft_lens": {
  "target": "bramble_cabin",
  "title": "Star Note for Alder, Twenty-fourth Ask",
  "ask": "Third visits come round where my sixteenth ask visited: ask Alder at Bramble Cabin whether a dated star note would serve in the tally box margin, saying nothing either way about where the tree ends.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A dated star note for the tally box margin, a third visit, whenever your road turns inland kindly.",
  "target_line": "Vesper's star note by my tallies a third time? Gladly. The roots return, the stars return, and both routes stay open. Tell Vesper the cabin lamp thanks the tower.",
  "done": "It serves, and then some: the tally box margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "feather", "count": 3, "coins": 303
 },
 "nimbus_camp": {
  "target": "moonreed_hut",
  "title": "Journey Line for Nerin, Twenty-fourth Ask",
  "ask": "Do not let the kindness cool at my threshold as the third round comes round: ask Nerin at the Moonreed Hut to accept a journey line from the campfire chart for the reed door margin, neighbour to neighbour.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. A campfire journey line for the reed door margin, a third visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark a third time? Accepted with both hands. Journeys beside reeds, and now a sky journey among them again. Tell Lark the hut lantern thanks the campfire.",
  "done": "Accepted with both hands at the Moonreed Hut, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "mist", "count": 2, "coins": 304
 },
 "moonreed_hut": {
  "target": "aether_windhouse",
  "title": "Reed Tie for Cirrus, Twenty-fourth Ask",
  "ask": "Third visits come round to the door my sixteenth ask visited: carry a moonreed tie, woven high-water strong, to Cirrus at the Aether Windhouse for the survey margin's leaning edge, with thanks and no hurry attached.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A moonreed tie for the survey margin edge, a third visit, whenever your road climbs kindly.",
  "target_line": "From Nerin, by your carrying a third time? Then yes, gladly. Two histories in the door, and the marsh tying them kindly again. Tell Nerin the windhouse lantern glows thanks.",
  "done": "It rests at the Aether Windhouse in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "wickthread", "count": 2, "coins": 305
 },
 "shellsong_vault": {
  "target": "starweft_lens",
  "title": "Archive Shell for Vesper, Twenty-fourth Ask",
  "ask": "Third visits come round where my sixteenth ask visited: ask Vesper at the Starweft Lens whether a smooth archive shell would serve along the ledger shelf margin, from my hands to theirs by way of yours, its journey welcome anyway.",
  "remind": "Vesper watches the sky from the Starweft Lens. An archive shell for the ledger shelf margin, a third visit to a glad door, whenever your road climbs kindly.",
  "target_line": "Tallow's shell beside my ledgers a third time? Gladly. Both routes open, and now the marsh keeping company again. Tell Tallow the tower lamp glows thanks.",
  "done": "It serves, and then some: the ledger shelf margin looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 306
 },
 "tideglass_lodge": {
  "target": "oldroot_shrine",
  "title": "Guestbook Crossing for Burdock, Twenty-fourth Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my sixteenth ask's door: tell Burdock at the Oldroot Shrine that a guestbook crossing, journeys instead of years, waits for the calendar shelf margin whenever the road is kind.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. Word that a guestbook crossing waits for the calendar shelf, a third visit, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow a third time? That is the best kind. A sky beneath a sky, and a crossing beside the calendars again. Tell Mallow the shrine lamp thanks the porch.",
  "done": "Word delivered and gift received at the Oldroot Shrine, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 307
 },
}
## Twenty-fifth asks (wave 72): third visits continue --
## the twenty-fourth ask returned each giver to their
## sixteenth ask's door, so the twenty-fifth moves to
## the door their seventeenth ask visited, chain-gated on
## their own twenty-fourth ask. Targets once, none repeats
## the giver's twenty-fourth door. State lives only in
## flags.chests string keys (ch2hr_ask25_/ch2hr_met25_/
## ch2hr_done25_ + giver room): no new save fields, no
## mystery answered.
const TWENTY_FIFTH := {
 "bramble_cabin": {
  "target": "tideglass_lodge",
  "title": "Tally Line for Mallow, Twenty-fifth Ask",
  "ask": "Third visits come round to the door my seventeenth ask visited: ask Mallow at the Tideglass Lodge whether a tally line from my grandfather's box may rest in the guestbook margin, a promise and never a debt, both dates woven in.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A tally line for the guestbook margin, a third visit, whenever your road descends kindly.",
  "target_line": "Alder's tally line beside my guestbook a third time? Gladly. Journeys instead of years, and a promise beside them again. Tell Alder the porch lantern glows thanks.",
  "done": "The tally line rests in the guestbook margin in warm lamplight, the seventeenth door of the third round visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "stew", "count": 1, "coins": 308
 },
 "clover_pavilion": {
  "target": "oldroot_shrine",
  "title": "Pavilion Seeds for Burdock, Twenty-fifth Ask",
  "ask": "Third visits come round where my seventeenth ask visited: ask Burdock at the Oldroot Shrine whether a pinch of pavilion seeds would serve along the calendar shelf margin, both calendars agreeing it is a good day for them.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. Pavilion seeds for the calendar shelf margin, a third visit, whenever your road turns rootward.",
  "target_line": "Pippa's seeds by my calendar shelf a third time? Gladly. Dated and undated side by side, and a garden coming round again. Tell Pippa the shrine lamp glows thanks.",
  "done": "The seeds rest along the calendar shelf margin in warm light, star note and shell keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 309
 },
 "oldroot_shrine": {
  "target": "moonreed_hut",
  "title": "Root Mark for Nerin, Twenty-fifth Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my seventeenth ask's door: tell Nerin at the Moonreed Hut that a root mark from the shrine shelf waits for the reed door margin whenever the road is kind.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. Word that a root mark waits for the reed door margin, a third visit, no hurry on it at all.",
  "target_line": "Burdock thought of my door a third time? Then the day improves again. Watered soil, kept places, and now roots beside the reed door once more. Tell Burdock the hut lantern thanks the shrine.",
  "done": "Word delivered and gift received at the Moonreed Hut, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 310
 },
 "aether_windhouse": {
  "target": "starweft_lens",
  "title": "Sail Patch for Vesper, Twenty-fifth Ask",
  "ask": "Third visits come round to the door my seventeenth ask visited: carry a spare sail patch, light as breath, to Vesper at the Starweft Lens for the ledger shelf edge, with thanks and no hurry attached.",
  "remind": "Vesper watches the sky from the Starweft Lens. A sail patch for the ledger shelf edge, a third visit, whenever your road climbs kindly.",
  "target_line": "Cirrus sends sailcloth to the lens a third time? Gladly. Both accounts, both banks, and a little wind among the ledgers again. Tell Cirrus the tower lamp glows thanks.",
  "done": "It rests on the Starweft Lens ledger shelf edge in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "wickthread", "count": 2, "coins": 311
 },
 "starweft_lens": {
  "target": "nimbus_camp",
  "title": "Star Note for Lark, Twenty-fifth Ask",
  "ask": "Third visits come round where my seventeenth ask visited: ask Lark at Nimbus Camp whether a dated star note would serve in the travelling map margin, saying nothing either way about where the sky roads end.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A dated star note for the travelling map margin, a third visit, whenever your road climbs kindly.",
  "target_line": "Vesper's star note beside my charts a third time? Gladly. The roots return, the stars return, and both routes stay open. Tell Vesper the campfire thanks the tower.",
  "done": "It serves, and then some: the travelling map margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "lantern_amber", "count": 3, "coins": 312
 },
 "nimbus_camp": {
  "target": "aether_windhouse",
  "title": "Journey Line for Cirrus, Twenty-fifth Ask",
  "ask": "Do not let the kindness cool at my threshold as the third round comes round: ask Cirrus at the Aether Windhouse to accept a journey line from the campfire chart for the survey margin, neighbour to neighbour.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A campfire journey line for the survey margin, a third visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark a third time? Accepted with both hands. Journeys beside surveys, and now a sky journey among them again. Tell Lark the windhouse lantern thanks the campfire.",
  "done": "Accepted with both hands at the Aether Windhouse, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "bark", "count": 2, "coins": 313
 },
 "moonreed_hut": {
  "target": "bramble_cabin",
  "title": "Reed Tie for Alder, Twenty-fifth Ask",
  "ask": "Third visits come round to the door my seventeenth ask visited: carry a moonreed tie, woven high-water strong, to Alder at Bramble Cabin for the tally box's leaning edge, with thanks and no hurry attached.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A moonreed tie for the tally box edge, a third visit, whenever your road turns inland kindly.",
  "target_line": "From Nerin, by your carrying a third time? Then yes, gladly. Two histories in the door, and the marsh tying them kindly again. Tell Nerin the cabin lamp glows thanks.",
  "done": "It rests at Bramble Cabin in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "stew", "count": 1, "coins": 314
 },
 "shellsong_vault": {
  "target": "clover_pavilion",
  "title": "Archive Shell for Pippa, Twenty-fifth Ask",
  "ask": "Third visits come round where my seventeenth ask visited: ask Pippa at the Clover Pavilion whether a smooth archive shell would serve along the seed tray margin, from my hands to theirs by way of yours, its journey welcome anyway.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. An archive shell for the seed tray margin, a third visit to a glad door, whenever your road passes kindly.",
  "target_line": "Tallow's shell in my pavilion a third time? Gladly. Both routes open, and now the marsh keeping company again. Tell Tallow the pavilion lantern glows thanks.",
  "done": "It serves, and then some: the seed tray margin looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "feather", "count": 3, "coins": 315
 },
 "tideglass_lodge": {
  "target": "shellsong_vault",
  "title": "Guestbook Crossing for Tallow, Twenty-fifth Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my seventeenth ask's door: tell Tallow at the Shellsong Vault that a guestbook crossing, journeys instead of years, waits for the archive shelf margin whenever the road is kind.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. Word that a guestbook crossing waits for the archive shelf, a third visit, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow a third time? That is the best kind. A sky beneath a sky, and a crossing beside the archive again. Tell Mallow the vault lantern thanks the porch.",
  "done": "Word delivered and gift received at the Shellsong Vault, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "mist", "count": 2, "coins": 316
 },
}
## Twenty-sixth asks (wave 74): third visits continue --
## the twenty-fifth ask returned each giver to their
## seventeenth ask's door, so the twenty-sixth moves to
## the door their eighteenth ask visited, chain-gated on
## their own twenty-fifth ask. Targets once, none repeats
## the giver's twenty-fifth door. State lives only in
## flags.chests string keys (ch2hr_ask26_/ch2hr_met26_/
## ch2hr_done26_ + giver room): no new save fields, no
## mystery answered.
const TWENTY_SIXTH := {
 "bramble_cabin": {
  "target": "aether_windhouse",
  "title": "Tally Line for Cirrus, Twenty-sixth Ask",
  "ask": "Third visits come round to the door my eighteenth ask visited: ask Cirrus at the Aether Windhouse whether a tally line from my grandfather's box may rest in the survey margin, a promise and never a debt, both dates woven in.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A tally line for the survey margin, a third visit, whenever your road climbs kindly.",
  "target_line": "Alder's tally line beside my survey a third time? Gladly. Journeys instead of years, and a promise beside them again. Tell Alder the windhouse lantern glows thanks.",
  "done": "The tally line rests in the survey margin in warm lamplight, the eighteenth door of the third round visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "feather", "count": 3, "coins": 317
 },
 "clover_pavilion": {
  "target": "starweft_lens",
  "title": "Pavilion Seeds for Vesper, Twenty-sixth Ask",
  "ask": "Third visits come round where my eighteenth ask visited: ask Vesper at the Starweft Lens whether a pinch of pavilion seeds would serve along the ledger shelf margin, both calendars agreeing it is a good day for them.",
  "remind": "Vesper watches the sky from the Starweft Lens. Pavilion seeds for the ledger shelf margin, a third visit, whenever your road climbs to the tower.",
  "target_line": "Pippa's seeds by my ledger shelf a third time? Gladly. Dated and undated side by side, and a garden coming round again. Tell Pippa the tower lamp glows thanks.",
  "done": "The seeds rest along the ledger shelf margin in warm light, star note and shell keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "mist", "count": 2, "coins": 318
 },
 "oldroot_shrine": {
  "target": "nimbus_camp",
  "title": "Root Mark for Lark, Twenty-sixth Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my eighteenth ask's door: tell Lark at Nimbus Camp that a root mark from the shrine shelf waits for the travelling map's margin whenever the road is kind.",
  "remind": "Lark charts the sky roads from Nimbus Camp. Word that a root mark waits for the map's margin, a third visit, no hurry on it at all.",
  "target_line": "Burdock thought of my door a third time? Then the day improves again. Two dates woven in, and now roots beside the stars once more. Tell Burdock the campfire thanks the shrine.",
  "done": "Word delivered and gift received at Nimbus Camp, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "wickthread", "count": 2, "coins": 319
 },
 "aether_windhouse": {
  "target": "moonreed_hut",
  "title": "Sail Patch for Nerin, Twenty-sixth Ask",
  "ask": "Third visits come round to the door my eighteenth ask visited: carry a spare sail patch, light as breath, to Nerin at the Moonreed Hut for the reed door's weather edge, with thanks and no hurry attached.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. A sail patch for the reed door, a third visit, whenever your road descends kindly.",
  "target_line": "Cirrus sends sailcloth to the marsh a third time? Gladly. Two dates woven in, and now a little wind in the reeds again. Tell Cirrus the hut lantern thanks the windhouse.",
  "done": "It rests on the Moonreed Hut reed door in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "lantern_amber", "count": 3, "coins": 320
 },
 "starweft_lens": {
  "target": "shellsong_vault",
  "title": "Star Note for Tallow, Twenty-sixth Ask",
  "ask": "Third visits come round where my eighteenth ask visited: ask Tallow at the Shellsong Vault whether a dated star note would serve in the archive margin, saying nothing either way about where the tree ends.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A dated star note for the archive margin, a third visit, whenever your road descends kindly.",
  "target_line": "Vesper's star note beside my archive a third time? Gladly. Dated and undated side by side, and the stars counted kindly again. Tell Vesper the archive lamp glows thanks.",
  "done": "It serves, and then some: the archive margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "bark", "count": 2, "coins": 321
 },
 "nimbus_camp": {
  "target": "tideglass_lodge",
  "title": "Journey Line for Mallow, Twenty-sixth Ask",
  "ask": "Do not let the kindness cool at my threshold as the third round comes round: ask Mallow at the Tideglass Lodge to accept a journey line from the campfire chart for the guestbook margin, neighbour to neighbour.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A campfire journey line for the guestbook margin, a third visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark a third time? Accepted with both hands. Journeys instead of years, and now a sky journey among them again. Tell Lark the porch lantern glows thanks.",
  "done": "Accepted with both hands at the Tideglass Lodge guestbook, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "stew", "count": 1, "coins": 322
 },
 "moonreed_hut": {
  "target": "clover_pavilion",
  "title": "Reed Tie for Pippa, Twenty-sixth Ask",
  "ask": "Third visits come round to the door my eighteenth ask visited: carry a moonreed tie, woven high-water strong, to Pippa at the Clover Pavilion for the seed tray that leans, with thanks and no hurry attached.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A moonreed tie for the leaning tray, a third visit, whenever your road turns inland kindly.",
  "target_line": "From Nerin, by your carrying a third time? Then yes, gladly. Watered soil, kept places, and the marsh tying them kindly again. Tell Nerin the pavilion glows green thanks.",
  "done": "It rests at the Clover Pavilion in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "feather", "count": 3, "coins": 323
 },
 "shellsong_vault": {
  "target": "oldroot_shrine",
  "title": "Archive Shell for Burdock, Twenty-sixth Ask",
  "ask": "Third visits come round where my eighteenth ask visited: ask Burdock at the Oldroot Shrine whether a smooth archive shell would serve along the shrine shelf, from my hands to theirs by way of yours, its journey welcome anyway.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. An archive shell for the shrine shelf, a third visit, whenever your road turns inland kindly.",
  "target_line": "Tallow's shell beside my shrine shelf a third time? Gladly. Both accounts, both banks, and now the marsh keeping company again. Tell Tallow the shrine lamp glows thanks.",
  "done": "It serves, and then some: the shrine shelf looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "mist", "count": 2, "coins": 324
 },
 "tideglass_lodge": {
  "target": "bramble_cabin",
  "title": "Guestbook Crossing for Alder, Twenty-sixth Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my eighteenth ask's door: tell Alder at Bramble Cabin that a guestbook crossing, journeys instead of years, waits for the tally box whenever the road is kind.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. Word that a guestbook crossing waits for the tally box, a third visit, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow a third time? That is the best kind. Journeys beside seeds, and a crossing beside them again. Tell Mallow the cabin lamp thanks the porch.",
  "done": "Word delivered and gift received at Bramble Cabin, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "wickthread", "count": 2, "coins": 325
 },
}
## Twenty-seventh asks (wave 76): third visits continue --
## the twenty-sixth ask returned each giver to their
## eighteenth ask's door, so the twenty-seventh moves to
## the door their nineteenth ask visited, chain-gated on
## their own twenty-sixth ask. Targets once, none repeats
## the giver's twenty-sixth door. State lives only in
## flags.chests string keys (ch2hr_ask27_/ch2hr_met27_/
## ch2hr_done27_ + giver room): no new save fields, no
## mystery answered.
const TWENTY_SEVENTH := {
 "bramble_cabin": {
  "target": "moonreed_hut",
  "title": "Tally Line for Nerin, Twenty-seventh Ask",
  "ask": "Third visits come round to the door my nineteenth ask visited: ask Nerin at the Moonreed Hut whether a tally line from my grandfather's box may rest in the reed basket margin, a promise and never a debt, both dates woven in.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. A tally line for the reed basket margin, a third visit, whenever your road descends kindly.",
  "target_line": "Alder's tally line beside my reeds a third time? Gladly. Journeys instead of years, and a promise beside them again. Tell Alder the hut lantern glows thanks.",
  "done": "The tally line rests in the reed basket margin in warm lamplight, the nineteenth door of the third round visited kindly. Alder left the cabin lamp burning for the next traveler.",
  "material": "mist", "count": 2, "coins": 326
 },
 "clover_pavilion": {
  "target": "tideglass_lodge",
  "title": "Pavilion Seeds for Mallow, Twenty-seventh Ask",
  "ask": "Third visits come round where my nineteenth ask visited: ask Mallow at the Tideglass Lodge whether a pinch of pavilion seeds would serve along the guestbook shelf margin, both calendars agreeing it is a good day for them.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. Pavilion seeds for the guestbook shelf margin, a third visit, whenever your road descends kindly.",
  "target_line": "Pippa's seeds by my guestbook shelf a third time? Gladly. Dated and undated side by side, and a garden coming round again. Tell Pippa the porch lamp glows thanks.",
  "done": "The seeds rest along the guestbook shelf margin in warm light, crossing and shell keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "wickthread", "count": 2, "coins": 327
 },
 "oldroot_shrine": {
  "target": "shellsong_vault",
  "title": "Root Mark for Tallow, Twenty-seventh Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my nineteenth ask's door: tell Tallow at the Shellsong Vault that a root mark from the shrine shelf waits for the archive margin whenever the road is kind.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. Word that a root mark waits for the archive margin, a third visit, no hurry on it at all.",
  "target_line": "Burdock thought of my door a third time? Then the day improves again. Two dates woven in, and now roots beside the shells once more. Tell Burdock the vault lantern thanks the shrine.",
  "done": "Word delivered and gift received at the Shellsong Vault, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "lantern_amber", "count": 3, "coins": 328
 },
 "aether_windhouse": {
  "target": "oldroot_shrine",
  "title": "Sail Patch for Burdock, Twenty-seventh Ask",
  "ask": "Third visits come round to the door my nineteenth ask visited: carry a spare sail patch, light as breath, to Burdock at the Oldroot Shrine for the shrine shelf's weather edge, with thanks and no hurry attached.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A sail patch for the shrine shelf, a third visit, whenever your road turns inland kindly.",
  "target_line": "Cirrus sends sailcloth to the shrine a third time? Gladly. Two dates woven in, and now a little wind in the roots again. Tell Cirrus the shrine lamp thanks the windhouse.",
  "done": "It rests on the Oldroot Shrine shelf in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "bark", "count": 2, "coins": 329
 },
 "starweft_lens": {
  "target": "clover_pavilion",
  "title": "Star Note for Pippa, Twenty-seventh Ask",
  "ask": "Third visits come round where my nineteenth ask visited: ask Pippa at the Clover Pavilion whether a dated star note would serve in the seed tray margin, saying nothing either way about where the tree ends.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A dated star note for the seed tray margin, a third visit, whenever your road turns inland kindly.",
  "target_line": "Vesper's star note beside my seed trays a third time? Gladly. Dated and undated side by side, and the stars counted kindly again. Tell Vesper the pavilion lamp glows thanks.",
  "done": "It serves, and then some: the seed tray margin looks kinder for it in the evening light. Vesper counts that a fair trade, tower lamp trimmed warm.",
  "material": "stew", "count": 1, "coins": 330
 },
 "nimbus_camp": {
  "target": "bramble_cabin",
  "title": "Journey Line for Alder, Twenty-seventh Ask",
  "ask": "Do not let the kindness cool at my threshold as the third round comes round: ask Alder at Bramble Cabin to accept a journey line from the campfire chart for the tally box margin, neighbour to neighbour.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A campfire journey line for the tally box margin, a third visit, neighbour to neighbour, whenever you pass.",
  "target_line": "Neighbour to neighbour, from Lark a third time? Accepted with both hands. Journeys instead of years, and now a sky journey among them again. Tell Lark the cabin lamp glows thanks.",
  "done": "Accepted with both hands at the Bramble Cabin tally box, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "feather", "count": 3, "coins": 331
 },
 "moonreed_hut": {
  "target": "starweft_lens",
  "title": "Reed Tie for Vesper, Twenty-seventh Ask",
  "ask": "Third visits come round to the door my nineteenth ask visited: carry a moonreed tie, woven high-water strong, to Vesper at the Starweft Lens for the ledger shelf that leans, with thanks and no hurry attached.",
  "remind": "Vesper watches the sky from the Starweft Lens. A moonreed tie for the leaning ledger shelf, a third visit, whenever your road climbs kindly.",
  "target_line": "From Nerin, by your carrying a third time? Then yes, gladly. Watered soil, kept places, and the marsh tying them kindly again. Tell Nerin the tower lamp glows thanks.",
  "done": "It rests at the Starweft Lens in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "mist", "count": 2, "coins": 332
 },
 "shellsong_vault": {
  "target": "nimbus_camp",
  "title": "Archive Shell for Lark, Twenty-seventh Ask",
  "ask": "Third visits come round where my nineteenth ask visited: ask Lark at Nimbus Camp whether a smooth archive shell would serve along the travelling map's margin, from my hands to theirs by way of yours, its journey welcome anyway.",
  "remind": "Lark charts the sky roads from Nimbus Camp. An archive shell for the travelling map's margin, a third visit, whenever your road climbs kindly.",
  "target_line": "Tallow's shell beside my map a third time? Gladly. Both accounts, both banks, and now the marsh keeping company again. Tell Tallow the campfire lamp glows thanks.",
  "done": "It serves, and then some: the travelling map's margin looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "wickthread", "count": 2, "coins": 333
 },
 "tideglass_lodge": {
  "target": "aether_windhouse",
  "title": "Guestbook Crossing for Cirrus, Twenty-seventh Ask",
  "ask": "The chain of small kindnesses comes round again, returning to my nineteenth ask's door: tell Cirrus at the Aether Windhouse that a guestbook crossing, journeys instead of years, waits for the survey margin whenever the road is kind.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. Word that a guestbook crossing waits for the survey margin, a third visit, written as a journey, no hurry on it.",
  "target_line": "Passed onward from Mallow a third time? That is the best kind. Journeys beside seeds, and a crossing beside them again. Tell Mallow the windhouse lantern thanks the porch.",
  "done": "Word delivered and gift received at the Aether Windhouse, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "lantern_amber", "count": 3, "coins": 334
 },
}
## Twenty-eighth asks (wave 78): third visits continue --
## the twenty-seventh ask returned each giver to their
## nineteenth ask's door, so the twenty-eighth moves to
## the door their twentieth ask visited, chain-gated on
## their own twenty-seventh ask. Targets once, none repeats
## the giver's twenty-seventh door. State lives only in
## flags.chests string keys (ch2hr_ask28_/ch2hr_met28_/
## ch2hr_done28_ + giver room): no new save fields, no
## mystery answered.
const TWENTY_EIGHTH := {
 "bramble_cabin": {
  "target": "starweft_lens",
  "title": "Tally Line for Vesper, Twenty-eighth Ask",
  "ask": "Third visits come round to the door my twentieth ask visited: ask Vesper at the Starweft Lens whether a tally line from Bramble Cabin would serve along the ledger shelf margin, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Vesper watches the sky from the Starweft Lens. A tally line for the ledger shelf margin, a third visit, whenever your road passes kindly.",
  "target_line": "Alder's tally line at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Alder the lantern here glows thanks.",
  "done": "It rests at the Starweft Lens in warm lamplight, received like it was always expected. Alder left the Bramble Cabin lamp burning for the next traveller.",
  "material": "wickthread", "count": 2, "coins": 335
 },
 "clover_pavilion": {
  "target": "shellsong_vault",
  "title": "Pavilion Seeds for Tallow, Twenty-eighth Ask",
  "ask": "Third visits come round to the door my twentieth ask visited: ask Tallow at the Shellsong Vault whether a pavilion seeds from Clover Pavilion would serve along the archive shelf margin, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A pavilion seeds for the archive shelf margin, a third visit, whenever your road passes kindly.",
  "target_line": "Pippa's pavilion seeds at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Pippa the lantern here glows thanks.",
  "done": "It rests at the Shellsong Vault in warm lamplight, received like it was always expected. Pippa left the Clover Pavilion lamp burning for the next traveller.",
  "material": "lantern_amber", "count": 3, "coins": 336
 },
 "oldroot_shrine": {
  "target": "bramble_cabin",
  "title": "Root Mark for Alder, Twenty-eighth Ask",
  "ask": "Third visits come round to the door my twentieth ask visited: ask Alder at the Bramble Cabin whether a root mark from Oldroot Shrine would serve along the tally box margin, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A root mark for the tally box margin, a third visit, whenever your road passes kindly.",
  "target_line": "Burdock's root mark at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Burdock the lantern here glows thanks.",
  "done": "It rests at the Bramble Cabin in warm lamplight, received like it was always expected. Burdock left the Oldroot Shrine lamp burning for the next traveller.",
  "material": "bark", "count": 2, "coins": 337
 },
 "aether_windhouse": {
  "target": "clover_pavilion",
  "title": "Sail Patch for Pippa, Twenty-eighth Ask",
  "ask": "Third visits come round to the door my twentieth ask visited: ask Pippa at the Clover Pavilion whether a sail patch from Aether Windhouse would serve along the seed tray frame's weather edge, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A sail patch for the seed tray frame's weather edge, a third visit, whenever your road passes kindly.",
  "target_line": "Cirrus's sail patch at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Cirrus the lantern here glows thanks.",
  "done": "It rests at the Clover Pavilion in warm lamplight, received like it was always expected. Cirrus left the Aether Windhouse lamp burning for the next traveller.",
  "material": "stew", "count": 1, "coins": 338
 },
 "starweft_lens": {
  "target": "aether_windhouse",
  "title": "Star Note for Cirrus, Twenty-eighth Ask",
  "ask": "Third visits come round to the door my twentieth ask visited: ask Cirrus at the Aether Windhouse whether a star note from Starweft Lens would serve along the survey margin, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A star note for the survey margin, a third visit, whenever your road passes kindly.",
  "target_line": "Vesper's star note at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Vesper the lantern here glows thanks.",
  "done": "It rests at the Aether Windhouse in warm lamplight, received like it was always expected. Vesper left the Starweft Lens lamp burning for the next traveller.",
  "material": "feather", "count": 3, "coins": 339
 },
 "nimbus_camp": {
  "target": "oldroot_shrine",
  "title": "Journey Line for Burdock, Twenty-eighth Ask",
  "ask": "Third visits come round to the door my twentieth ask visited: ask Burdock at the Oldroot Shrine whether a journey line from Nimbus Camp would serve along the shrine shelf margin, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A journey line for the shrine shelf margin, a third visit, whenever your road passes kindly.",
  "target_line": "Lark's journey line at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Lark the lantern here glows thanks.",
  "done": "It rests at the Oldroot Shrine in warm lamplight, received like it was always expected. Lark left the Nimbus Camp lamp burning for the next traveller.",
  "material": "mist", "count": 2, "coins": 340
 },
 "moonreed_hut": {
  "target": "nimbus_camp",
  "title": "Reed Tie for Lark, Twenty-eighth Ask",
  "ask": "Third visits come round to the door my twentieth ask visited: ask Lark at the Nimbus Camp whether a reed tie from Moonreed Hut would serve along the travelling map's leaning edge, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A reed tie for the travelling map's leaning edge, a third visit, whenever your road passes kindly.",
  "target_line": "Nerin's reed tie at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Nerin the lantern here glows thanks.",
  "done": "It rests at the Nimbus Camp in warm lamplight, received like it was always expected. Nerin left the Moonreed Hut lamp burning for the next traveller.",
  "material": "wickthread", "count": 2, "coins": 341
 },
 "shellsong_vault": {
  "target": "tideglass_lodge",
  "title": "Archive Shell for Mallow, Twenty-eighth Ask",
  "ask": "Third visits come round to the door my twentieth ask visited: ask Mallow at the Tideglass Lodge whether a archive shell from Shellsong Vault would serve along the guestbook shelf margin, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A archive shell for the guestbook shelf margin, a third visit, whenever your road passes kindly.",
  "target_line": "Tallow's archive shell at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Tallow the lantern here glows thanks.",
  "done": "It rests at the Tideglass Lodge in warm lamplight, received like it was always expected. Tallow left the Shellsong Vault lamp burning for the next traveller.",
  "material": "lantern_amber", "count": 3, "coins": 342
 },
 "tideglass_lodge": {
  "target": "moonreed_hut",
  "title": "Guestbook Crossing for Nerin, Twenty-eighth Ask",
  "ask": "Third visits come round to the door my twentieth ask visited: ask Nerin at the Moonreed Hut whether a guestbook crossing from Tideglass Lodge would serve along the reed basket margin, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. A guestbook crossing for the reed basket margin, a third visit, whenever your road passes kindly.",
  "target_line": "Mallow's guestbook crossing at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Mallow the lantern here glows thanks.",
  "done": "It rests at the Moonreed Hut in warm lamplight, received like it was always expected. Mallow left the Tideglass Lodge lamp burning for the next traveller.",
  "material": "bark", "count": 2, "coins": 343
 },
}
## Twenty-ninth asks (wave 80): third visits continue --
## the twenty-eighth ask returned each giver to their
## twentieth ask's door, so the twenty-ninth moves to
## the door their twenty-first ask visited, chain-gated on
## their own twenty-eighth ask. Targets once, none repeats
## the giver's twenty-eighth door. State lives only in
## flags.chests string keys (ch2hr_ask29_/ch2hr_met29_/
## ch2hr_done29_ + giver room): no new save fields, no
## mystery answered.
const TWENTY_NINTH := {
 "bramble_cabin": {
  "target": "oldroot_shrine",
  "title": "Tally line for Burdock, Twenty-ninth Ask",
  "ask": "Third visits come round to the door my twenty-first ask visited: ask Burdock at the Oldroot Shrine whether a tally line from Bramble Cabin would serve along the shrine shelf margin, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A tally line for the shrine shelf margin, a third visit, whenever your road passes kindly.",
  "target_line": "Alder's tally line at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Alder the lantern here glows thanks.",
  "done": "It rests at the Oldroot Shrine in warm lamplight, received like it was always expected. Alder left the Bramble Cabin lamp burning for the next traveller.",
  "material": "stew", "count": 1, "coins": 344
 },
 "clover_pavilion": {
  "target": "aether_windhouse",
  "title": "Pavilion seeds for Cirrus, Twenty-ninth Ask",
  "ask": "Third visits come round to the door my twenty-first ask visited: ask Cirrus at the Aether Windhouse whether a pavilion seeds from Clover Pavilion would serve along the survey margin, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. A pavilion seeds for the survey margin, a third visit, whenever your road passes kindly.",
  "target_line": "Pippa's pavilion seeds at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Pippa the lantern here glows thanks.",
  "done": "It rests at the Aether Windhouse in warm lamplight, received like it was always expected. Pippa left the Clover Pavilion lamp burning for the next traveller.",
  "material": "feather", "count": 3, "coins": 345
 },
 "oldroot_shrine": {
  "target": "starweft_lens",
  "title": "Root mark for Vesper, Twenty-ninth Ask",
  "ask": "Third visits come round to the door my twenty-first ask visited: ask Vesper at the Starweft Lens whether a root mark from Oldroot Shrine would serve along the ledger shelf margin, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Vesper watches the sky from the Starweft Lens. A root mark for the ledger shelf margin, a third visit, whenever your road passes kindly.",
  "target_line": "Burdock's root mark at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Burdock the lantern here glows thanks.",
  "done": "It rests at the Starweft Lens in warm lamplight, received like it was always expected. Burdock left the Oldroot Shrine lamp burning for the next traveller.",
  "material": "mist", "count": 2, "coins": 346
 },
 "aether_windhouse": {
  "target": "nimbus_camp",
  "title": "Sail patch for Lark, Twenty-ninth Ask",
  "ask": "Third visits come round to the door my twenty-first ask visited: ask Lark at the Nimbus Camp whether a sail patch from Aether Windhouse would serve along the travelling map's leaning edge, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A sail patch for the travelling map's leaning edge, a third visit, whenever your road passes kindly.",
  "target_line": "Cirrus's sail patch at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Cirrus the lantern here glows thanks.",
  "done": "It rests at the Nimbus Camp in warm lamplight, received like it was always expected. Cirrus left the Aether Windhouse lamp burning for the next traveller.",
  "material": "wickthread", "count": 2, "coins": 347
 },
 "starweft_lens": {
  "target": "moonreed_hut",
  "title": "Star note for Nerin, Twenty-ninth Ask",
  "ask": "Third visits come round to the door my twenty-first ask visited: ask Nerin at the Moonreed Hut whether a star note from Starweft Lens would serve along the reed basket margin, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. A star note for the reed basket margin, a third visit, whenever your road passes kindly.",
  "target_line": "Vesper's star note at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Vesper the lantern here glows thanks.",
  "done": "It rests at the Moonreed Hut in warm lamplight, received like it was always expected. Vesper left the Starweft Lens lamp burning for the next traveller.",
  "material": "lantern_amber", "count": 3, "coins": 348
 },
 "nimbus_camp": {
  "target": "shellsong_vault",
  "title": "Journey line for Tallow, Twenty-ninth Ask",
  "ask": "Third visits come round to the door my twenty-first ask visited: ask Tallow at the Shellsong Vault whether a journey line from Nimbus Camp would serve along the archive shelf margin, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A journey line for the archive shelf margin, a third visit, whenever your road passes kindly.",
  "target_line": "Lark's journey line at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Lark the lantern here glows thanks.",
  "done": "It rests at the Shellsong Vault in warm lamplight, received like it was always expected. Lark left the Nimbus Camp lamp burning for the next traveller.",
  "material": "bark", "count": 2, "coins": 349
 },
 "moonreed_hut": {
  "target": "tideglass_lodge",
  "title": "Reed tie for Mallow, Twenty-ninth Ask",
  "ask": "Third visits come round to the door my twenty-first ask visited: ask Mallow at the Tideglass Lodge whether a reed tie from Moonreed Hut would serve along the guestbook shelf margin, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A reed tie for the guestbook shelf margin, a third visit, whenever your road passes kindly.",
  "target_line": "Nerin's reed tie at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Nerin the lantern here glows thanks.",
  "done": "It rests at the Tideglass Lodge in warm lamplight, received like it was always expected. Nerin left the Moonreed Hut lamp burning for the next traveller.",
  "material": "stew", "count": 1, "coins": 350
 },
 "shellsong_vault": {
  "target": "bramble_cabin",
  "title": "Archive shell for Alder, Twenty-ninth Ask",
  "ask": "Third visits come round to the door my twenty-first ask visited: ask Alder at the Bramble Cabin whether an archive shell from Shellsong Vault would serve along the tally box margin, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. An archive shell for the tally box margin, a third visit, whenever your road passes kindly.",
  "target_line": "Tallow's archive shell at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Tallow the lantern here glows thanks.",
  "done": "It rests at the Bramble Cabin in warm lamplight, received like it was always expected. Tallow left the Shellsong Vault lamp burning for the next traveller.",
  "material": "feather", "count": 3, "coins": 351
 },
 "tideglass_lodge": {
  "target": "clover_pavilion",
  "title": "Guestbook crossing for Pippa, Twenty-ninth Ask",
  "ask": "Third visits come round to the door my twenty-first ask visited: ask Pippa at the Clover Pavilion whether a guestbook crossing from Tideglass Lodge would serve along the seed tray frame's weather edge, neighbour to neighbour, with thanks and no hurry attached.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A guestbook crossing for the seed tray frame's weather edge, a third visit, whenever your road passes kindly.",
  "target_line": "Mallow's guestbook crossing at my door a third time? Gladly. Both accounts kept side by side, and the chain of whispers tying them kindly again. Tell Mallow the lantern here glows thanks.",
  "done": "It rests at the Clover Pavilion in warm lamplight, received like it was always expected. Mallow left the Tideglass Lodge lamp burning for the next traveller.",
  "material": "mist", "count": 2, "coins": 352
 },
}
## Thirtieth asks (wave 82): third visits continue --
## the twenty-ninth ask returned each giver to their
## twenty-first ask's door, so the thirtieth moves to
## the door their twenty-second ask visited, chain-gated on
## their own twenty-ninth ask. Targets once, none repeats
## the giver's twenty-ninth door. State lives only in
## flags.chests string keys (ch2hr_ask30_/ch2hr_met30_/
## ch2hr_done30_ + giver room): no new save fields, no
## mystery answered.
const THIRTIETH := {
 "bramble_cabin": {
  "target": "clover_pavilion",
  "title": "Tally Line for Pippa, Thirtieth Ask",
  "ask": "The third round comes back to the door my twenty-second ask visited: ask Pippa at the Clover Pavilion whether a fresh tally line from the cabin box may rest along her seed tray margin, journeys counted beside the sowings.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A tally line for the tray margin, a third visit, whenever your road passes kindly.",
  "target_line": "Alder's tally line by my trays a third time? Gladly. Seeds and journeys in one reckoning, and the pavilion lamp thanks the cabin.",
  "done": "The tally line rests along the seed tray margin in warm lamplight, sowing and journey counted together. Alder left the cabin lamp lit for the next traveller.",
  "material": "wickthread", "count": 2, "coins": 353
 },
 "clover_pavilion": {
  "target": "bramble_cabin",
  "title": "Pavilion Seeds for Alder, Thirtieth Ask",
  "ask": "Third visits return to my twenty-second ask's door: ask Alder at Bramble Cabin whether a pinch of pavilion seeds would serve along the tally box margin, both calendars agreeing the day is kind enough for planting.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. Pavilion seeds for the tally box margin, a third visit, no hurry on it.",
  "target_line": "Pippa's seeds by the tally box a third time? Gladly. What the tally remembers, the garden can answer. Tell her the cabin lantern glows thanks.",
  "done": "The seeds rest along the tally box margin in warm light, promise and planting side by side. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 354
 },
 "oldroot_shrine": {
  "target": "aether_windhouse",
  "title": "Root Mark for Cirrus, Thirtieth Ask",
  "ask": "The chain of small kindnesses comes round to my twenty-second ask's door: tell Cirrus at the Aether Windhouse that a root mark from the shrine shelf waits for the survey margin whenever the road climbs kindly.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. Word that a root mark waits for the survey margin, a third visit, no hurry at all.",
  "target_line": "Burdock's root mark for my survey a third time? Gladly. Roots below, routes above, both kept open. Tell him the windhouse lantern thanks the shrine.",
  "done": "Word delivered and gift received at the Aether Windhouse, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 355
 },
 "aether_windhouse": {
  "target": "shellsong_vault",
  "title": "Sail Patch for Tallow, Thirtieth Ask",
  "ask": "Third visits come back to the door my twenty-second ask visited: carry a spare sail patch, light as breath, to Tallow at the Shellsong Vault for the archive shelf's weather edge, with thanks attached.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A sail patch for the archive shelf edge, a third visit, whenever you descend kindly.",
  "target_line": "Cirrus sends sailcloth to the vault a third time? Gladly. Wind above, shells below, and the archive keeps both. Tell Cirrus the vault lantern thanks the windhouse.",
  "done": "It rests on the Shellsong Vault shelf in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "stew", "count": 1, "coins": 356
 },
 "starweft_lens": {
  "target": "tideglass_lodge",
  "title": "Star Note for Mallow, Thirtieth Ask",
  "ask": "The third round returns to my twenty-second ask's door: ask Mallow at the Tideglass Lodge whether a dated star note would serve in the guestbook margin, saying nothing either way about where the tree ends.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. A dated star note for the guestbook margin, a third visit, whenever your road descends kindly.",
  "target_line": "Vesper's star note in my guestbook a third time? Gladly. Journeys and stars on facing pages. Tell Vesper the porch lamp glows thanks.",
  "done": "It serves, and then some: the guestbook margin looks kinder for it in the evening light. Vesper counts that fair, tower lamp trimmed warm.",
  "material": "feather", "count": 3, "coins": 357
 },
 "nimbus_camp": {
  "target": "starweft_lens",
  "title": "Journey Line for Vesper, Thirtieth Ask",
  "ask": "Do not let the kindness cool at my threshold as the third round comes round: ask Vesper at the Starweft Lens to accept a journey line from the campfire chart for the ledger shelf margin, neighbour to neighbour.",
  "remind": "Vesper watches the sky from the Starweft Lens. A campfire journey line for the ledger shelf margin, a third visit, whenever you climb kindly.",
  "target_line": "Neighbour to neighbour, from Lark a third time? Accepted with both hands. The chart and the ledger agree tonight. Tell Lark the tower lamp glows thanks.",
  "done": "Accepted with both hands at the Starweft Lens, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "mist", "count": 2, "coins": 358
 },
 "moonreed_hut": {
  "target": "oldroot_shrine",
  "title": "Reed Tie for Burdock, Thirtieth Ask",
  "ask": "Third visits return to the door my twenty-second ask visited: carry a moonreed tie, woven high-water strong, to Burdock at the Oldroot Shrine for the shelf that leans, with thanks and no hurry attached.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A moonreed tie for the leaning shelf, a third visit, whenever you pass kindly.",
  "target_line": "From Nerin, by your carrying a third time? Then yes, gladly. Marsh water and root calendar, tied kindly together. Tell Nerin the shrine lamp glows thanks.",
  "done": "It rests at the Oldroot Shrine in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "wickthread", "count": 2, "coins": 359
 },
 "shellsong_vault": {
  "target": "moonreed_hut",
  "title": "Archive Shell for Nerin, Thirtieth Ask",
  "ask": "The third round comes back to my twenty-second ask's door: ask Nerin at the Moonreed Hut whether a smooth archive shell would serve along the reed basket margin, its journey welcome however it is read.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. An archive shell for the reed basket margin, a third visit, no hurry.",
  "target_line": "Tallow's shell beside my reeds a third time? Gladly. Both dates woven in, and the marsh keeping company again. Tell Tallow the hut lantern glows thanks.",
  "done": "It serves, and then some: the reed basket margin looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "lantern_amber", "count": 3, "coins": 360
 },
 "tideglass_lodge": {
  "target": "nimbus_camp",
  "title": "Guestbook Crossing for Lark, Thirtieth Ask",
  "ask": "Third visits return to my twenty-second ask's door: tell Lark at Nimbus Camp that a guestbook crossing, journeys instead of years, waits for the travelling map's margin whenever the road is kind.",
  "remind": "Lark charts the sky roads from Nimbus Camp. Word that a guestbook crossing waits for the map margin, a third visit, written as a journey.",
  "target_line": "Passed onward from Mallow a third time? That is the best kind. Crossings beside charts, and the campfire thanks the porch lamp.",
  "done": "Word delivered and gift received at Nimbus Camp, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "bark", "count": 2, "coins": 361
 },
}
## Thirty-first asks (wave 84): the thirtieth ask returned
## each giver to their twenty-second ask's door, so the
## thirty-first moves to the door their twenty-third ask
## visited, chain-gated on their own thirtieth ask.
## Targets once, none repeats the giver's thirtieth door.
## State lives only in flags.chests string keys
## (ch2hr_ask31_/ch2hr_met31_/ch2hr_done31_ + giver room):
## no new save fields, no mystery answered.
const THIRTY_FIRST := {
 "bramble_cabin": {
  "target": "nimbus_camp",
  "title": "Tally Line for Lark, Thirty-first Ask",
  "ask": "The third round comes back to the door my twenty-third ask visited: ask Lark at Nimbus Camp whether a fresh tally line from the cabin box may rest along the travelling map margin, journeys counted beside the promises.",
  "remind": "Lark charts the sky roads from Nimbus Camp. A tally line for the map margin, a third visit, whenever your road climbs kindly.",
  "target_line": "Alder's tally line beside my charts a third time? Gladly. Journeys instead of years, and a promise beside them again. Tell Alder the campfire glows thanks.",
  "done": "The tally line rests along the travelling map margin in warm lamplight, journey and promise counted together. Alder left the cabin lamp lit for the next traveller.",
  "material": "stew",
  "count": 1,
  "coins": 362
 },
 "clover_pavilion": {
  "target": "moonreed_hut",
  "title": "Pavilion Seeds for Nerin, Thirty-first Ask",
  "ask": "Third visits return to my twenty-third ask's door: ask Nerin at the Moonreed Hut whether a pinch of pavilion seeds would serve along the reed door margin, both calendars agreeing the day is kind enough for planting.",
  "remind": "Nerin weaves reeds at the Moonreed Hut in the Willowmere marsh. Pavilion seeds for the reed door margin, a third visit, no hurry on it.",
  "target_line": "Pippa's seeds by my reed door a third time? Gladly. Dated and undated side by side, and a garden coming round again. Tell Pippa the hut lantern glows thanks.",
  "done": "The seeds rest along the reed door margin in warm light, star note and shell keeping them company. Pippa waters the empty tray anyway, under a steady lamp.",
  "material": "feather",
  "count": 3,
  "coins": 363
 },
 "oldroot_shrine": {
  "target": "tideglass_lodge",
  "title": "Root Mark for Mallow, Thirty-first Ask",
  "ask": "The chain of small kindnesses comes round to my twenty-third ask's door: tell Mallow at the Tideglass Lodge that a root mark from the shrine shelf waits for the guestbook margin whenever the road descends kindly.",
  "remind": "Mallow hosts the Tideglass Lodge in the marsh. Word that a root mark waits for the guestbook margin, a third visit, no hurry at all.",
  "target_line": "Burdock's root mark for my guestbook a third time? Gladly. Watered soil, kept places, and roots beside the crossings once more. Tell him the porch lantern thanks the shrine.",
  "done": "Word delivered and gift received at the Tideglass Lodge, both readings of the day kept side by side. Burdock put the warm kettle on by lamplight.",
  "material": "mist",
  "count": 2,
  "coins": 364
 },
 "aether_windhouse": {
  "target": "bramble_cabin",
  "title": "Sail Patch for Alder, Thirty-first Ask",
  "ask": "Third visits come back to the door my twenty-third ask visited: carry a spare sail patch, light as breath, to Alder at Bramble Cabin for the tally box edge, with thanks attached.",
  "remind": "Alder keeps Bramble Cabin and his grandfather's seed tally. A sail patch for the tally box edge, a third visit, whenever you turn inland kindly.",
  "target_line": "Cirrus sends sailcloth to the cabin a third time? Gladly. Both accounts, both banks, and a little wind among the tallies again. Tell Cirrus the cabin lamp glows thanks.",
  "done": "It rests on the Bramble Cabin tally box edge in warm lamplight, received like it was always expected. Cirrus left the windhouse lantern lit for whoever lands next.",
  "material": "wickthread",
  "count": 2,
  "coins": 365
 },
 "starweft_lens": {
  "target": "oldroot_shrine",
  "title": "Star Note for Burdock, Thirty-first Ask",
  "ask": "The third round returns to my twenty-third ask's door: ask Burdock at the Oldroot Shrine whether a dated star note would serve in the calendar shelf margin, saying nothing either way about where the tree ends.",
  "remind": "Burdock keeps the Oldroot Shrine and its calendar of roots. A dated star note for the calendar shelf margin, a third visit, whenever your road turns rootward.",
  "target_line": "Vesper's star note on my shelf a third time? Gladly. The roots return, the stars return, and both routes stay open. Tell Vesper the shrine lamp thanks the tower.",
  "done": "It serves, and then some: the calendar shelf margin looks kinder for it in the evening light. Vesper counts that fair, tower lamp trimmed warm.",
  "material": "lantern_amber",
  "count": 3,
  "coins": 366
 },
 "nimbus_camp": {
  "target": "clover_pavilion",
  "title": "Journey Line for Pippa, Thirty-first Ask",
  "ask": "Do not let the kindness cool at my threshold as the third round comes round: ask Pippa at the Clover Pavilion to accept a journey line from the campfire chart for the seed tray margin, neighbour to neighbour.",
  "remind": "Pippa tends the seed trays at the Clover Pavilion. A campfire journey line for the seed tray margin, a third visit, whenever you pass kindly.",
  "target_line": "Neighbour to neighbour, from Lark a third time? Accepted with both hands. Journeys beside seedlings, and a sky journey among them again. Tell Lark the pavilion lantern thanks the campfire.",
  "done": "Accepted with both hands at the Clover Pavilion, door answering door down the road. Lark left the threshold lamp lit for the next arrival.",
  "material": "bark",
  "count": 2,
  "coins": 367
 },
 "moonreed_hut": {
  "target": "shellsong_vault",
  "title": "Reed Tie for Tallow, Thirty-first Ask",
  "ask": "Third visits return to the door my twenty-third ask visited: carry a moonreed tie, woven high-water strong, to Tallow at the Shellsong Vault for the archive shelf's leaning edge, with thanks and no hurry attached.",
  "remind": "Tallow keeps the Shellsong Vault archive in the marsh. A moonreed tie for the archive shelf edge, a third visit, whenever you descend kindly.",
  "target_line": "From Nerin, by your carrying a third time? Then yes, gladly. Two histories in the door, and the marsh tying them kindly again. Tell Nerin the vault lantern glows thanks.",
  "done": "It rests at the Shellsong Vault in warm lamplight, received like it was always expected. Nerin left the hut lantern burning for the road home.",
  "material": "stew",
  "count": 1,
  "coins": 368
 },
 "shellsong_vault": {
  "target": "aether_windhouse",
  "title": "Archive Shell for Cirrus, Thirty-first Ask",
  "ask": "The third round comes back to my twenty-third ask's door: ask Cirrus at the Aether Windhouse whether a smooth archive shell would serve along the survey margin, its journey welcome however it is read.",
  "remind": "Cirrus keeps the Aether Windhouse above Cloudgrove. An archive shell for the survey margin, a third visit, whenever your road climbs kindly.",
  "target_line": "Tallow's shell in my windhouse a third time? Gladly. Both routes open, and now the marsh keeping company again. Tell Tallow the windhouse lantern glows thanks.",
  "done": "It serves, and then some: the survey margin looks kinder for it in the evening light, and Tallow chalked the kindness done without keeping score, under a steady lamp.",
  "material": "feather",
  "count": 3,
  "coins": 369
 },
 "tideglass_lodge": {
  "target": "starweft_lens",
  "title": "Guestbook Crossing for Vesper, Thirty-first Ask",
  "ask": "Third visits return to my twenty-third ask's door: tell Vesper at the Starweft Lens that a guestbook crossing, journeys instead of years, waits for the ledger shelf margin whenever the road is kind.",
  "remind": "Vesper watches the sky from the Starweft Lens. Word that a guestbook crossing waits for the ledger shelf, a third visit, written as a journey.",
  "target_line": "Passed onward from Mallow a third time? That is the best kind. A sky beneath a sky, and a crossing beside the ledgers again. Tell Mallow the tower lamp thanks the porch.",
  "done": "Word delivered and gift received at the Starweft Lens, both readings of the day kept side by side. Mallow put the warm kettle on by lamplight.",
  "material": "mist",
  "count": 2,
  "coins": 370
 },
}
## Chain-gated: locked until the giver's first request is complete
## and their oral history has been heard.
static func second_state(flags:Dictionary,id:String)->String:
	if not SECOND.has(id):return ""
	if second_done(id) in flags.chests:return "complete"
	if second_ask(id) in flags.chests:
		return "ready" if second_met(id) in flags.chests else "seeking"
	if state(flags,id)!="complete":return "locked"
	if not voice_id(id) in flags.get("testimonies",[]):return "locked"
	return "offer"
static func third_ask(id:String)->String:return "ch2hr_ask3_"+id
static func third_met(id:String)->String:return "ch2hr_met3_"+id
static func third_done(id:String)->String:return "ch2hr_done3_"+id
## Chain-gated: locked until the giver's second ask is complete
## (which already implies first request + testimony done).
static func third_state(flags:Dictionary,id:String)->String:
	if not THIRD.has(id):return ""
	if third_done(id) in flags.chests:return "complete"
	if third_ask(id) in flags.chests:
		return "ready" if third_met(id) in flags.chests else "seeking"
	if second_state(flags,id)!="complete":return "locked"
	return "offer"
static func fourth_ask(id:String)->String:return "ch2hr_ask4_"+id
static func fourth_met(id:String)->String:return "ch2hr_met4_"+id
static func fourth_done(id:String)->String:return "ch2hr_done4_"+id
## Chain-gated: locked until the giver's third ask is complete
## (which already implies first, second and testimony done).
static func fourth_state(flags:Dictionary,id:String)->String:
	if not FOURTH.has(id):return ""
	if fourth_done(id) in flags.chests:return "complete"
	if fourth_ask(id) in flags.chests:
		return "ready" if fourth_met(id) in flags.chests else "seeking"
	if third_state(flags,id)!="complete":return "locked"
	return "offer"
static func fifth_ask(id:String)->String:return "ch2hr_ask5_"+id
static func fifth_met(id:String)->String:return "ch2hr_met5_"+id
static func fifth_done(id:String)->String:return "ch2hr_done5_"+id
## Chain-gated: locked until the giver's fourth ask is complete.
static func fifth_state(flags:Dictionary,id:String)->String:
	if not FIFTH.has(id):return ""
	if fifth_done(id) in flags.chests:return "complete"
	if fifth_ask(id) in flags.chests:
		return "ready" if fifth_met(id) in flags.chests else "seeking"
	if fourth_state(flags,id)!="complete":return "locked"
	return "offer"
static func sixth_ask(id:String)->String:return "ch2hr_ask6_"+id
static func sixth_met(id:String)->String:return "ch2hr_met6_"+id
static func sixth_done(id:String)->String:return "ch2hr_done6_"+id
## Chain-gated: locked until the giver's fifth ask is complete.
static func sixth_state(flags:Dictionary,id:String)->String:
	if not SIXTH.has(id):return ""
	if sixth_done(id) in flags.chests:return "complete"
	if sixth_ask(id) in flags.chests:
		return "ready" if sixth_met(id) in flags.chests else "seeking"
	if fifth_state(flags,id)!="complete":return "locked"
	return "offer"
static func seventh_ask(id:String)->String:return "ch2hr_ask7_"+id
static func seventh_met(id:String)->String:return "ch2hr_met7_"+id
static func seventh_done(id:String)->String:return "ch2hr_done7_"+id
## Chain-gated: locked until the giver's sixth ask is complete.
static func seventh_state(flags:Dictionary,id:String)->String:
	if not SEVENTH.has(id):return ""
	if seventh_done(id) in flags.chests:return "complete"
	if seventh_ask(id) in flags.chests:
		return "ready" if seventh_met(id) in flags.chests else "seeking"
	if sixth_state(flags,id)!="complete":return "locked"
	return "offer"
static func eighth_ask(id:String)->String:return "ch2hr_ask8_"+id
static func eighth_met(id:String)->String:return "ch2hr_met8_"+id
static func eighth_done(id:String)->String:return "ch2hr_done8_"+id
## Chain-gated: locked until the giver's seventh ask is complete.
static func eighth_state(flags:Dictionary,id:String)->String:
	if not EIGHTH.has(id):return ""
	if eighth_done(id) in flags.chests:return "complete"
	if eighth_ask(id) in flags.chests:
		return "ready" if eighth_met(id) in flags.chests else "seeking"
	if seventh_state(flags,id)!="complete":return "locked"
	return "offer"
static func ninth_ask(id:String)->String:return "ch2hr_ask9_"+id
static func ninth_met(id:String)->String:return "ch2hr_met9_"+id
static func ninth_done(id:String)->String:return "ch2hr_done9_"+id
## Chain-gated: locked until the giver's eighth ask is complete.
static func ninth_state(flags:Dictionary,id:String)->String:
	if not NINTH.has(id):return ""
	if ninth_done(id) in flags.chests:return "complete"
	if ninth_ask(id) in flags.chests:
		return "ready" if ninth_met(id) in flags.chests else "seeking"
	if eighth_state(flags,id)!="complete":return "locked"
	return "offer"
static func tenth_ask(id:String)->String:return "ch2hr_ask10_"+id
static func tenth_met(id:String)->String:return "ch2hr_met10_"+id
static func tenth_done(id:String)->String:return "ch2hr_done10_"+id
## Chain-gated: locked until the giver's ninth ask is complete.
static func tenth_state(flags:Dictionary,id:String)->String:
	if not TENTH.has(id):return ""
	if tenth_done(id) in flags.chests:return "complete"
	if tenth_ask(id) in flags.chests:
		return "ready" if tenth_met(id) in flags.chests else "seeking"
	if ninth_state(flags,id)!="complete":return "locked"
	return "offer"
static func eleventh_ask(id:String)->String:return "ch2hr_ask11_"+id
static func eleventh_met(id:String)->String:return "ch2hr_met11_"+id
static func eleventh_done(id:String)->String:return "ch2hr_done11_"+id
## Chain-gated: locked until the giver's tenth ask is complete.
static func eleventh_state(flags:Dictionary,id:String)->String:
	if not ELEVENTH.has(id):return ""
	if eleventh_done(id) in flags.chests:return "complete"
	if eleventh_ask(id) in flags.chests:
		return "ready" if eleventh_met(id) in flags.chests else "seeking"
	if tenth_state(flags,id)!="complete":return "locked"
	return "offer"
static func twelfth_ask(id:String)->String:return "ch2hr_ask12_"+id
static func twelfth_met(id:String)->String:return "ch2hr_met12_"+id
static func twelfth_done(id:String)->String:return "ch2hr_done12_"+id
## Chain-gated: locked until the giver's eleventh ask is complete.
static func twelfth_state(flags:Dictionary,id:String)->String:
	if not TWELFTH.has(id):return ""
	if twelfth_done(id) in flags.chests:return "complete"
	if twelfth_ask(id) in flags.chests:
		return "ready" if twelfth_met(id) in flags.chests else "seeking"
	if eleventh_state(flags,id)!="complete":return "locked"
	return "offer"
static func thirteenth_ask(id:String)->String:return "ch2hr_ask13_"+id
static func thirteenth_met(id:String)->String:return "ch2hr_met13_"+id
static func thirteenth_done(id:String)->String:return "ch2hr_done13_"+id
## Chain-gated: locked until the giver's twelfth ask is complete.
static func thirteenth_state(flags:Dictionary,id:String)->String:
	if not THIRTEENTH.has(id):return ""
	if thirteenth_done(id) in flags.chests:return "complete"
	if thirteenth_ask(id) in flags.chests:
		return "ready" if thirteenth_met(id) in flags.chests else "seeking"
	if twelfth_state(flags,id)!="complete":return "locked"
	return "offer"
static func fourteenth_ask(id:String)->String:return "ch2hr_ask14_"+id
static func fourteenth_met(id:String)->String:return "ch2hr_met14_"+id
static func fourteenth_done(id:String)->String:return "ch2hr_done14_"+id
## Chain-gated: locked until the giver's thirteenth ask is complete.
static func fourteenth_state(flags:Dictionary,id:String)->String:
	if not FOURTEENTH.has(id):return ""
	if fourteenth_done(id) in flags.chests:return "complete"
	if fourteenth_ask(id) in flags.chests:
		return "ready" if fourteenth_met(id) in flags.chests else "seeking"
	if thirteenth_state(flags,id)!="complete":return "locked"
	return "offer"
static func fifteenth_ask(id:String)->String:return "ch2hr_ask15_"+id
static func fifteenth_met(id:String)->String:return "ch2hr_met15_"+id
static func fifteenth_done(id:String)->String:return "ch2hr_done15_"+id
## Chain-gated: locked until the giver's fourteenth ask is complete.
static func fifteenth_state(flags:Dictionary,id:String)->String:
	if not FIFTEENTH.has(id):return ""
	if fifteenth_done(id) in flags.chests:return "complete"
	if fifteenth_ask(id) in flags.chests:
		return "ready" if fifteenth_met(id) in flags.chests else "seeking"
	if fourteenth_state(flags,id)!="complete":return "locked"
	return "offer"
static func sixteenth_ask(id:String)->String:return "ch2hr_ask16_"+id
static func sixteenth_met(id:String)->String:return "ch2hr_met16_"+id
static func sixteenth_done(id:String)->String:return "ch2hr_done16_"+id
## Chain-gated: locked until the giver's fifteenth ask is complete.
static func sixteenth_state(flags:Dictionary,id:String)->String:
	if not SIXTEENTH.has(id):return ""
	if sixteenth_done(id) in flags.chests:return "complete"
	if sixteenth_ask(id) in flags.chests:
		return "ready" if sixteenth_met(id) in flags.chests else "seeking"
	if fifteenth_state(flags,id)!="complete":return "locked"
	return "offer"
static func seventeenth_ask(id:String)->String:return "ch2hr_ask17_"+id
static func seventeenth_met(id:String)->String:return "ch2hr_met17_"+id
static func seventeenth_done(id:String)->String:return "ch2hr_done17_"+id
## Chain-gated: locked until the giver's sixteenth ask is complete.
static func seventeenth_state(flags:Dictionary,id:String)->String:
	if not SEVENTEENTH.has(id):return ""
	if seventeenth_done(id) in flags.chests:return "complete"
	if seventeenth_ask(id) in flags.chests:
		return "ready" if seventeenth_met(id) in flags.chests else "seeking"
	if sixteenth_state(flags,id)!="complete":return "locked"
	return "offer"
static func eighteenth_ask(id:String)->String:return "ch2hr_ask18_"+id
static func eighteenth_met(id:String)->String:return "ch2hr_met18_"+id
static func eighteenth_done(id:String)->String:return "ch2hr_done18_"+id
## Chain-gated: locked until the giver's seventeenth ask is complete.
static func eighteenth_state(flags:Dictionary,id:String)->String:
	if not EIGHTEENTH.has(id):return ""
	if eighteenth_done(id) in flags.chests:return "complete"
	if eighteenth_ask(id) in flags.chests:
		return "ready" if eighteenth_met(id) in flags.chests else "seeking"
	if seventeenth_state(flags,id)!="complete":return "locked"
	return "offer"
static func nineteenth_ask(id:String)->String:return "ch2hr_ask19_"+id
static func nineteenth_met(id:String)->String:return "ch2hr_met19_"+id
static func nineteenth_done(id:String)->String:return "ch2hr_done19_"+id
## Chain-gated: locked until the giver's eighteenth ask is complete.
static func nineteenth_state(flags:Dictionary,id:String)->String:
	if not NINETEENTH.has(id):return ""
	if nineteenth_done(id) in flags.chests:return "complete"
	if nineteenth_ask(id) in flags.chests:
		return "ready" if nineteenth_met(id) in flags.chests else "seeking"
	if eighteenth_state(flags,id)!="complete":return "locked"
	return "offer"
static func twentieth_ask(id:String)->String:return "ch2hr_ask20_"+id
static func twentieth_met(id:String)->String:return "ch2hr_met20_"+id
static func twentieth_done(id:String)->String:return "ch2hr_done20_"+id
## Chain-gated: locked until the giver's nineteenth ask is complete.
static func twentieth_state(flags:Dictionary,id:String)->String:
	if not TWENTIETH.has(id):return ""
	if twentieth_done(id) in flags.chests:return "complete"
	if twentieth_ask(id) in flags.chests:
		return "ready" if twentieth_met(id) in flags.chests else "seeking"
	if nineteenth_state(flags,id)!="complete":return "locked"
	return "offer"
static func twenty_first_ask(id:String)->String:return "ch2hr_ask21_"+id
static func twenty_first_met(id:String)->String:return "ch2hr_met21_"+id
static func twenty_first_done(id:String)->String:return "ch2hr_done21_"+id
## Chain-gated: locked until the giver's twentieth ask is complete.
static func twenty_first_state(flags:Dictionary,id:String)->String:
	if not TWENTY_FIRST.has(id):return ""
	if twenty_first_done(id) in flags.chests:return "complete"
	if twenty_first_ask(id) in flags.chests:
		return "ready" if twenty_first_met(id) in flags.chests else "seeking"
	if twentieth_state(flags,id)!="complete":return "locked"
	return "offer"
static func twenty_second_ask(id:String)->String:return "ch2hr_ask22_"+id
static func twenty_second_met(id:String)->String:return "ch2hr_met22_"+id
static func twenty_second_done(id:String)->String:return "ch2hr_done22_"+id
## Chain-gated: locked until the giver's twenty-first ask is complete.
static func twenty_second_state(flags:Dictionary,id:String)->String:
	if not TWENTY_SECOND.has(id):return ""
	if twenty_second_done(id) in flags.chests:return "complete"
	if twenty_second_ask(id) in flags.chests:
		return "ready" if twenty_second_met(id) in flags.chests else "seeking"
	if twenty_first_state(flags,id)!="complete":return "locked"
	return "offer"
static func twenty_third_ask(id:String)->String:return "ch2hr_ask23_"+id
static func twenty_third_met(id:String)->String:return "ch2hr_met23_"+id
static func twenty_third_done(id:String)->String:return "ch2hr_done23_"+id
## Chain-gated: locked until the giver's twenty-second ask is complete.
static func twenty_third_state(flags:Dictionary,id:String)->String:
	if not TWENTY_THIRD.has(id):return ""
	if twenty_third_done(id) in flags.chests:return "complete"
	if twenty_third_ask(id) in flags.chests:
		return "ready" if twenty_third_met(id) in flags.chests else "seeking"
	if twenty_second_state(flags,id)!="complete":return "locked"
	return "offer"
static func twenty_fourth_ask(id:String)->String:return "ch2hr_ask24_"+id
static func twenty_fourth_met(id:String)->String:return "ch2hr_met24_"+id
static func twenty_fourth_done(id:String)->String:return "ch2hr_done24_"+id
## Chain-gated: locked until the giver's twenty-third ask is complete.
static func twenty_fourth_state(flags:Dictionary,id:String)->String:
	if not TWENTY_FOURTH.has(id):return ""
	if twenty_fourth_done(id) in flags.chests:return "complete"
	if twenty_fourth_ask(id) in flags.chests:
		return "ready" if twenty_fourth_met(id) in flags.chests else "seeking"
	if twenty_third_state(flags,id)!="complete":return "locked"
	return "offer"
static func twenty_fifth_ask(id:String)->String:return "ch2hr_ask25_"+id
static func twenty_fifth_met(id:String)->String:return "ch2hr_met25_"+id
static func twenty_fifth_done(id:String)->String:return "ch2hr_done25_"+id
## Chain-gated: locked until the giver's twenty-fourth ask is complete.
static func twenty_fifth_state(flags:Dictionary,id:String)->String:
	if not TWENTY_FIFTH.has(id):return ""
	if twenty_fifth_done(id) in flags.chests:return "complete"
	if twenty_fifth_ask(id) in flags.chests:
		return "ready" if twenty_fifth_met(id) in flags.chests else "seeking"
	if twenty_fourth_state(flags,id)!="complete":return "locked"
	return "offer"
static func twenty_sixth_ask(id:String)->String:return "ch2hr_ask26_"+id
static func twenty_sixth_met(id:String)->String:return "ch2hr_met26_"+id
static func twenty_sixth_done(id:String)->String:return "ch2hr_done26_"+id
## Chain-gated: locked until the giver's twenty-fifth ask is complete.
static func twenty_sixth_state(flags:Dictionary,id:String)->String:
	if not TWENTY_SIXTH.has(id):return ""
	if twenty_sixth_done(id) in flags.chests:return "complete"
	if twenty_sixth_ask(id) in flags.chests:
		return "ready" if twenty_sixth_met(id) in flags.chests else "seeking"
	if twenty_fifth_state(flags,id)!="complete":return "locked"
	return "offer"
static func twenty_seventh_ask(id:String)->String:return "ch2hr_ask27_"+id
static func twenty_seventh_met(id:String)->String:return "ch2hr_met27_"+id
static func twenty_seventh_done(id:String)->String:return "ch2hr_done27_"+id
## Chain-gated: locked until the giver's twenty-sixth ask is complete.
static func twenty_seventh_state(flags:Dictionary,id:String)->String:
	if not TWENTY_SEVENTH.has(id):return ""
	if twenty_seventh_done(id) in flags.chests:return "complete"
	if twenty_seventh_ask(id) in flags.chests:
		return "ready" if twenty_seventh_met(id) in flags.chests else "seeking"
	if twenty_sixth_state(flags,id)!="complete":return "locked"
	return "offer"
static func twenty_eighth_ask(id:String)->String:return "ch2hr_ask28_"+id
static func twenty_eighth_met(id:String)->String:return "ch2hr_met28_"+id
static func twenty_eighth_done(id:String)->String:return "ch2hr_done28_"+id
## Chain-gated: locked until the giver's twenty-seventh ask is complete.
static func twenty_eighth_state(flags:Dictionary,id:String)->String:
	if not TWENTY_EIGHTH.has(id):return ""
	if twenty_eighth_done(id) in flags.chests:return "complete"
	if twenty_eighth_ask(id) in flags.chests:
		return "ready" if twenty_eighth_met(id) in flags.chests else "seeking"
	if twenty_seventh_state(flags,id)!="complete":return "locked"
	return "offer"
static func twenty_ninth_ask(id:String)->String:return "ch2hr_ask29_"+id
static func twenty_ninth_met(id:String)->String:return "ch2hr_met29_"+id
static func twenty_ninth_done(id:String)->String:return "ch2hr_done29_"+id
## Chain-gated: locked until the giver's twenty-eighth ask is complete.
static func twenty_ninth_state(flags:Dictionary,id:String)->String:
	if not TWENTY_NINTH.has(id):return ""
	if twenty_ninth_done(id) in flags.chests:return "complete"
	if twenty_ninth_ask(id) in flags.chests:
		return "ready" if twenty_ninth_met(id) in flags.chests else "seeking"
	if twenty_eighth_state(flags,id)!="complete":return "locked"
	return "offer"
static func thirtieth_ask(id:String)->String:return "ch2hr_ask30_"+id
static func thirtieth_met(id:String)->String:return "ch2hr_met30_"+id
static func thirtieth_done(id:String)->String:return "ch2hr_done30_"+id
## Chain-gated: locked until the giver's twenty-ninth ask is complete.
static func thirtieth_state(flags:Dictionary,id:String)->String:
	if not THIRTIETH.has(id):return ""
	if thirtieth_done(id) in flags.chests:return "complete"
	if thirtieth_ask(id) in flags.chests:
		return "ready" if thirtieth_met(id) in flags.chests else "seeking"
	if twenty_ninth_state(flags,id)!="complete":return "locked"
	return "offer"
static func thirty_first_ask(id:String)->String:return "ch2hr_ask31_"+id
static func thirty_first_met(id:String)->String:return "ch2hr_met31_"+id
static func thirty_first_done(id:String)->String:return "ch2hr_done31_"+id
## Chain-gated: locked until the giver's thirtieth ask is complete.
static func thirty_first_state(flags:Dictionary,id:String)->String:
	if not THIRTY_FIRST.has(id):return ""
	if thirty_first_done(id) in flags.chests:return "complete"
	if thirty_first_ask(id) in flags.chests:
		return "ready" if thirty_first_met(id) in flags.chests else "seeking"
	if thirtieth_state(flags,id)!="complete":return "locked"
	return "offer"
static func spot(centre:Vector3)->Vector3:
	return centre+Vector3(-3.55,0,2.65)
static func accepted(id:String)->String:return "hinterland_request_"+id
static func resolved(id:String)->String:return "hinterland_resolved_"+id
static func record(id:String)->String:return "hinterland_read_"+id
static func state(flags:Dictionary,id:String)->String:
	if not RESIDENTS.has(id):return ""
	if resolved(id) in flags.chests:return "complete"
	if not accepted(id) in flags.chests:return "offer"
	return "ready" if record(RESIDENTS[id].target) in flags.chests else "seeking"
static func remember(game:Node,id:String)->bool:
	var key:=record(id)
	if key in game.flags.chests:return true
	game.flags.chests.append(key)
	if game.save_game():return true
	game.flags.chests.erase(key)
	return false
static func converse(game:Node,id:String)->bool:
	if not RESIDENTS.has(id):return false
	var r:Dictionary=RESIDENTS[id]
	var current:=state(game.flags,id)
	var presence:Node=game.shared_presence
	if is_instance_valid(presence) and (presence.connected or presence.connecting or presence.home_active()):
		game._deny("Local requests are available in solo play.")
		return true
	# A fourth ask carried to this resident lands first, then a
	# third, then a second, whatever stage their own requests
	# are at; the next talk resumes those.
	# A thirty-first ask carried to this resident lands first of all.
	for giver in THIRTY_FIRST:
		if THIRTY_FIRST[giver].target==id and thirty_first_state(game.flags,giver)=="seeking":
			game.flags.chests.append(thirty_first_met(giver))
			if not game.save_game():
				game.flags.chests.erase(thirty_first_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+THIRTY_FIRST[giver].target_line)
			return true
	# A thirtieth ask carried to this resident lands next.
	for giver in THIRTIETH:
		if THIRTIETH[giver].target==id and thirtieth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(thirtieth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(thirtieth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+THIRTIETH[giver].target_line)
			return true
	# A twenty-ninth ask carried to this resident lands next.
	for giver in TWENTY_NINTH:
		if TWENTY_NINTH[giver].target==id and twenty_ninth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(twenty_ninth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(twenty_ninth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+TWENTY_NINTH[giver].target_line)
			return true
	# A twenty-eighth ask carried to this resident lands next.
	for giver in TWENTY_EIGHTH:
		if TWENTY_EIGHTH[giver].target==id and twenty_eighth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(twenty_eighth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(twenty_eighth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+TWENTY_EIGHTH[giver].target_line)
			return true
	# A twenty-seventh ask carried to this resident lands next.
	for giver in TWENTY_SEVENTH:
		if TWENTY_SEVENTH[giver].target==id and twenty_seventh_state(game.flags,giver)=="seeking":
			game.flags.chests.append(twenty_seventh_met(giver))
			if not game.save_game():
				game.flags.chests.erase(twenty_seventh_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+TWENTY_SEVENTH[giver].target_line)
			return true
	# A twenty-sixth ask carried to this resident lands next.
	for giver in TWENTY_SIXTH:
		if TWENTY_SIXTH[giver].target==id and twenty_sixth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(twenty_sixth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(twenty_sixth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+TWENTY_SIXTH[giver].target_line)
			return true
	# A twenty-fifth ask carried to this resident lands next.
	for giver in TWENTY_FIFTH:
		if TWENTY_FIFTH[giver].target==id and twenty_fifth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(twenty_fifth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(twenty_fifth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+TWENTY_FIFTH[giver].target_line)
			return true
	# A twenty-fourth ask carried to this resident lands next.
	for giver in TWENTY_FOURTH:
		if TWENTY_FOURTH[giver].target==id and twenty_fourth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(twenty_fourth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(twenty_fourth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+TWENTY_FOURTH[giver].target_line)
			return true
	# A twenty-third ask carried to this resident lands next.
	for giver in TWENTY_THIRD:
		if TWENTY_THIRD[giver].target==id and twenty_third_state(game.flags,giver)=="seeking":
			game.flags.chests.append(twenty_third_met(giver))
			if not game.save_game():
				game.flags.chests.erase(twenty_third_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+TWENTY_THIRD[giver].target_line)
			return true
	# A twenty-second ask carried to this resident lands next.
	for giver in TWENTY_SECOND:
		if TWENTY_SECOND[giver].target==id and twenty_second_state(game.flags,giver)=="seeking":
			game.flags.chests.append(twenty_second_met(giver))
			if not game.save_game():
				game.flags.chests.erase(twenty_second_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+TWENTY_SECOND[giver].target_line)
			return true
	# A twenty-first ask carried to this resident lands next.
	for giver in TWENTY_FIRST:
		if TWENTY_FIRST[giver].target==id and twenty_first_state(game.flags,giver)=="seeking":
			game.flags.chests.append(twenty_first_met(giver))
			if not game.save_game():
				game.flags.chests.erase(twenty_first_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+TWENTY_FIRST[giver].target_line)
			return true
	# A twentieth ask carried to this resident lands next.
	for giver in TWENTIETH:
		if TWENTIETH[giver].target==id and twentieth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(twentieth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(twentieth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+TWENTIETH[giver].target_line)
			return true
	# A nineteenth ask carried to this resident lands next.
	for giver in NINETEENTH:
		if NINETEENTH[giver].target==id and nineteenth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(nineteenth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(nineteenth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+NINETEENTH[giver].target_line)
			return true
	# An eighteenth ask carried to this resident lands next.
	for giver in EIGHTEENTH:
		if EIGHTEENTH[giver].target==id and eighteenth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(eighteenth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(eighteenth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+EIGHTEENTH[giver].target_line)
			return true
	# A seventeenth ask carried to this resident lands next.
	for giver in SEVENTEENTH:
		if SEVENTEENTH[giver].target==id and seventeenth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(seventeenth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(seventeenth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+SEVENTEENTH[giver].target_line)
			return true
	# A sixteenth ask carried to this resident lands next.
	for giver in SIXTEENTH:
		if SIXTEENTH[giver].target==id and sixteenth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(sixteenth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(sixteenth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+SIXTEENTH[giver].target_line)
			return true
	# A fifteenth ask carried to this resident lands next.
	for giver in FIFTEENTH:
		if FIFTEENTH[giver].target==id and fifteenth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(fifteenth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(fifteenth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+FIFTEENTH[giver].target_line)
			return true
	# A fourteenth ask carried to this resident lands next.
	for giver in FOURTEENTH:
		if FOURTEENTH[giver].target==id and fourteenth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(fourteenth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(fourteenth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+FOURTEENTH[giver].target_line)
			return true
	# A thirteenth ask carried to this resident lands next.
	for giver in THIRTEENTH:
		if THIRTEENTH[giver].target==id and thirteenth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(thirteenth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(thirteenth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+THIRTEENTH[giver].target_line)
			return true
	# A twelfth ask carried to this resident lands next.
	for giver in TWELFTH:
		if TWELFTH[giver].target==id and twelfth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(twelfth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(twelfth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+TWELFTH[giver].target_line)
			return true
	# An eleventh ask carried to this resident lands next.
	for giver in ELEVENTH:
		if ELEVENTH[giver].target==id and eleventh_state(game.flags,giver)=="seeking":
			game.flags.chests.append(eleventh_met(giver))
			if not game.save_game():
				game.flags.chests.erase(eleventh_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+ELEVENTH[giver].target_line)
			return true
	# A tenth ask carried to this resident lands next.
	for giver in TENTH:
		if TENTH[giver].target==id and tenth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(tenth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(tenth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+TENTH[giver].target_line)
			return true
	# A ninth ask carried to this resident lands next.
	for giver in NINTH:
		if NINTH[giver].target==id and ninth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(ninth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(ninth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+NINTH[giver].target_line)
			return true
	# An eighth ask carried to this resident lands next.
	for giver in EIGHTH:
		if EIGHTH[giver].target==id and eighth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(eighth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(eighth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+EIGHTH[giver].target_line)
			return true
	for giver in SEVENTH:
		if SEVENTH[giver].target==id and seventh_state(game.flags,giver)=="seeking":
			game.flags.chests.append(seventh_met(giver))
			if not game.save_game():
				game.flags.chests.erase(seventh_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+SEVENTH[giver].target_line)
			return true
	for giver in SIXTH:
		if SIXTH[giver].target==id and sixth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(sixth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(sixth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+SIXTH[giver].target_line)
			return true
	for giver in FIFTH:
		if FIFTH[giver].target==id and fifth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(fifth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(fifth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+FIFTH[giver].target_line)
			return true
	for giver in FOURTH:
		if FOURTH[giver].target==id and fourth_state(game.flags,giver)=="seeking":
			game.flags.chests.append(fourth_met(giver))
			if not game.save_game():
				game.flags.chests.erase(fourth_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+FOURTH[giver].target_line)
			return true
	for giver in THIRD:
		if THIRD[giver].target==id and third_state(game.flags,giver)=="seeking":
			game.flags.chests.append(third_met(giver))
			if not game.save_game():
				game.flags.chests.erase(third_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+THIRD[giver].target_line)
			return true
	for giver in SECOND:
		if SECOND[giver].target==id and second_state(game.flags,giver)=="seeking":
			game.flags.chests.append(second_met(giver))
			if not game.save_game():
				game.flags.chests.erase(second_met(giver))
				game._deny("The kindness could not be saved.")
				return true
			game.say(r.name+": "+SECOND[giver].target_line)
			return true
	if current=="complete":
		var voice:String=voice_id(id)
		if voice!="" and not voice in game.flags.get("testimonies",[]):
			var account:Array=Lore.voice(voice)
			if account.size()==2 and game.record_testimony(voice):
				game.say(r.name+" - "+str(account[0])+": "+str(account[1]))
				return true
		var second:Dictionary=SECOND.get(id,{})
		if second_state(game.flags,id)=="complete":
			var third:Dictionary=THIRD.get(id,{})
			if third_state(game.flags,id)=="complete":
				var fourth:Dictionary=FOURTH.get(id,{})
				match fourth_state(game.flags,id):
					"offer":
						game.flags.chests.append(fourth_ask(id))
						if not game.save_game():
							game.flags.chests.erase(fourth_ask(id))
							game._deny("The request could not be saved.")
							return true
						game.say(r.name+" - "+fourth.title+": "+fourth.ask)
					"seeking":
						game.say(r.name+": "+fourth.remind)
					"ready":
						var previous4:Dictionary=game.flags.duplicate(true)
						game.flags.chests.append(fourth_done(id))
						Items.add(game.flags,fourth.material,fourth.count)
						game.flags.coins=int(game.flags.get("coins",0))+int(fourth.coins)
						if not game.save_game():
							game.flags=previous4
							game._deny("The reward could not be saved.")
							return true
						game.say(r.name+": "+fourth.done+" (+"+str(fourth.count)+" "+Items.ITEMS[fourth.material].name+", +"+str(fourth.coins)+" Chimes)")
					"complete":
						var fifth:Dictionary=FIFTH.get(id,{})
						match fifth_state(game.flags,id):
							"offer":
								game.flags.chests.append(fifth_ask(id))
								if not game.save_game():
									game.flags.chests.erase(fifth_ask(id))
									game._deny("The request could not be saved.")
									return true
								game.say(r.name+" - "+fifth.title+": "+fifth.ask)
							"seeking":
								game.say(r.name+": "+fifth.remind)
							"ready":
								var previous5:Dictionary=game.flags.duplicate(true)
								game.flags.chests.append(fifth_done(id))
								Items.add(game.flags,fifth.material,fifth.count)
								game.flags.coins=int(game.flags.get("coins",0))+int(fifth.coins)
								if not game.save_game():
									game.flags=previous5
									game._deny("The reward could not be saved.")
									return true
								game.say(r.name+": "+fifth.done+" (+"+str(fifth.count)+" "+Items.ITEMS[fifth.material].name+", +"+str(fifth.coins)+" Chimes)")
							"complete":
								var sixth:Dictionary=SIXTH.get(id,{})
								match sixth_state(game.flags,id):
									"offer":
										game.flags.chests.append(sixth_ask(id))
										if not game.save_game():
											game.flags.chests.erase(sixth_ask(id))
											game._deny("The request could not be saved.")
											return true
										game.say(r.name+" - "+sixth.title+": "+sixth.ask)
									"seeking":
										game.say(r.name+": "+sixth.remind)
									"ready":
										var previous6:Dictionary=game.flags.duplicate(true)
										game.flags.chests.append(sixth_done(id))
										Items.add(game.flags,sixth.material,sixth.count)
										game.flags.coins=int(game.flags.get("coins",0))+int(sixth.coins)
										if not game.save_game():
											game.flags=previous6
											game._deny("The reward could not be saved.")
											return true
										game.say(r.name+": "+sixth.done+" (+"+str(sixth.count)+" "+Items.ITEMS[sixth.material].name+", +"+str(sixth.coins)+" Chimes)")
									"complete":
										var seventh:Dictionary=SEVENTH.get(id,{})
										match seventh_state(game.flags,id):
											"offer":
												game.flags.chests.append(seventh_ask(id))
												if not game.save_game():
													game.flags.chests.erase(seventh_ask(id))
													game._deny("The request could not be saved.")
													return true
												game.say(r.name+" - "+seventh.title+": "+seventh.ask)
											"seeking":
												game.say(r.name+": "+seventh.remind)
											"ready":
												var previous7:Dictionary=game.flags.duplicate(true)
												game.flags.chests.append(seventh_done(id))
												Items.add(game.flags,seventh.material,seventh.count)
												game.flags.coins=int(game.flags.get("coins",0))+int(seventh.coins)
												if not game.save_game():
													game.flags=previous7
													game._deny("The reward could not be saved.")
													return true
												game.say(r.name+": "+seventh.done+" (+"+str(seventh.count)+" "+Items.ITEMS[seventh.material].name+", +"+str(seventh.coins)+" Chimes)")
											"complete":
												var eighth:Dictionary=EIGHTH.get(id,{})
												match eighth_state(game.flags,id):
													"offer":
														game.flags.chests.append(eighth_ask(id))
														if not game.save_game():
															game.flags.chests.erase(eighth_ask(id))
															game._deny("The request could not be saved.")
															return true
														game.say(r.name+" - "+eighth.title+": "+eighth.ask)
													"seeking":
														game.say(r.name+": "+eighth.remind)
													"ready":
														var previous8:Dictionary=game.flags.duplicate(true)
														game.flags.chests.append(eighth_done(id))
														Items.add(game.flags,eighth.material,eighth.count)
														game.flags.coins=int(game.flags.get("coins",0))+int(eighth.coins)
														if not game.save_game():
															game.flags=previous8
															game._deny("The reward could not be saved.")
															return true
														game.say(r.name+": "+eighth.done+" (+"+str(eighth.count)+" "+Items.ITEMS[eighth.material].name+", +"+str(eighth.coins)+" Chimes)")
													"complete":
														var ninth:Dictionary=NINTH.get(id,{})
														match ninth_state(game.flags,id):
															"offer":
																game.flags.chests.append(ninth_ask(id))
																if not game.save_game():
																	game.flags.chests.erase(ninth_ask(id))
																	game._deny("The request could not be saved.")
																	return true
																game.say(r.name+" - "+ninth.title+": "+ninth.ask)
															"seeking":
																game.say(r.name+": "+ninth.remind)
															"ready":
																var previous9:Dictionary=game.flags.duplicate(true)
																game.flags.chests.append(ninth_done(id))
																Items.add(game.flags,ninth.material,ninth.count)
																game.flags.coins=int(game.flags.get("coins",0))+int(ninth.coins)
																if not game.save_game():
																	game.flags=previous9
																	game._deny("The reward could not be saved.")
																	return true
																game.say(r.name+": "+ninth.done+" (+"+str(ninth.count)+" "+Items.ITEMS[ninth.material].name+", +"+str(ninth.coins)+" Chimes)")
															"complete":
																var tenth:Dictionary=TENTH.get(id,{})
																match tenth_state(game.flags,id):
																	"offer":
																		game.flags.chests.append(tenth_ask(id))
																		if not game.save_game():
																			game.flags.chests.erase(tenth_ask(id))
																			game._deny("The request could not be saved.")
																			return true
																		game.say(r.name+" - "+tenth.title+": "+tenth.ask)
																	"seeking":
																		game.say(r.name+": "+tenth.remind)
																	"ready":
																		var previous10:Dictionary=game.flags.duplicate(true)
																		game.flags.chests.append(tenth_done(id))
																		Items.add(game.flags,tenth.material,tenth.count)
																		game.flags.coins=int(game.flags.get("coins",0))+int(tenth.coins)
																		if not game.save_game():
																			game.flags=previous10
																			game._deny("The reward could not be saved.")
																			return true
																		game.say(r.name+": "+tenth.done+" (+"+str(tenth.count)+" "+Items.ITEMS[tenth.material].name+", +"+str(tenth.coins)+" Chimes)")
																	"complete":
																		var eleventh:Dictionary=ELEVENTH.get(id,{})
																		match eleventh_state(game.flags,id):
																			"offer":
																				game.flags.chests.append(eleventh_ask(id))
																				if not game.save_game():
																					game.flags.chests.erase(eleventh_ask(id))
																					game._deny("The request could not be saved.")
																					return true
																				game.say(r.name+" - "+eleventh.title+": "+eleventh.ask)
																			"seeking":
																				game.say(r.name+": "+eleventh.remind)
																			"ready":
																				var previous11:Dictionary=game.flags.duplicate(true)
																				game.flags.chests.append(eleventh_done(id))
																				Items.add(game.flags,eleventh.material,eleventh.count)
																				game.flags.coins=int(game.flags.get("coins",0))+int(eleventh.coins)
																				if not game.save_game():
																					game.flags=previous11
																					game._deny("The reward could not be saved.")
																					return true
																				game.say(r.name+": "+eleventh.done+" (+"+str(eleventh.count)+" "+Items.ITEMS[eleventh.material].name+", +"+str(eleventh.coins)+" Chimes)")
																			"complete":
																				var twelfth:Dictionary=TWELFTH.get(id,{})
																				match twelfth_state(game.flags,id):
																					"offer":
																						game.flags.chests.append(twelfth_ask(id))
																						if not game.save_game():
																							game.flags.chests.erase(twelfth_ask(id))
																							game._deny("The request could not be saved.")
																							return true
																						game.say(r.name+" - "+twelfth.title+": "+twelfth.ask)
																					"seeking":
																						game.say(r.name+": "+twelfth.remind)
																					"ready":
																						var previous12:Dictionary=game.flags.duplicate(true)
																						game.flags.chests.append(twelfth_done(id))
																						Items.add(game.flags,twelfth.material,twelfth.count)
																						game.flags.coins=int(game.flags.get("coins",0))+int(twelfth.coins)
																						if not game.save_game():
																							game.flags=previous12
																							game._deny("The reward could not be saved.")
																							return true
																						game.say(r.name+": "+twelfth.done+" (+"+str(twelfth.count)+" "+Items.ITEMS[twelfth.material].name+", +"+str(twelfth.coins)+" Chimes)")
																					"complete":
																						var thirteenth:Dictionary=THIRTEENTH.get(id,{})
																						match thirteenth_state(game.flags,id):
																							"offer":
																								game.flags.chests.append(thirteenth_ask(id))
																								if not game.save_game():
																									game.flags.chests.erase(thirteenth_ask(id))
																									game._deny("The request could not be saved.")
																									return true
																								game.say(r.name+" - "+thirteenth.title+": "+thirteenth.ask)
																							"seeking":
																								game.say(r.name+": "+thirteenth.remind)
																							"ready":
																								var previous13:Dictionary=game.flags.duplicate(true)
																								game.flags.chests.append(thirteenth_done(id))
																								Items.add(game.flags,thirteenth.material,thirteenth.count)
																								game.flags.coins=int(game.flags.get("coins",0))+int(thirteenth.coins)
																								if not game.save_game():
																									game.flags=previous13
																									game._deny("The reward could not be saved.")
																									return true
																								game.say(r.name+": "+thirteenth.done+" (+"+str(thirteenth.count)+" "+Items.ITEMS[thirteenth.material].name+", +"+str(thirteenth.coins)+" Chimes)")
																							"complete":
																								var fourteenth:Dictionary=FOURTEENTH.get(id,{})
																								match fourteenth_state(game.flags,id):
																									"offer":
																										game.flags.chests.append(fourteenth_ask(id))
																										if not game.save_game():
																											game.flags.chests.erase(fourteenth_ask(id))
																											game._deny("The request could not be saved.")
																											return true
																										game.say(r.name+" - "+fourteenth.title+": "+fourteenth.ask)
																									"seeking":
																										game.say(r.name+": "+fourteenth.remind)
																									"ready":
																										var previous14:Dictionary=game.flags.duplicate(true)
																										game.flags.chests.append(fourteenth_done(id))
																										Items.add(game.flags,fourteenth.material,fourteenth.count)
																										game.flags.coins=int(game.flags.get("coins",0))+int(fourteenth.coins)
																										if not game.save_game():
																											game.flags=previous14
																											game._deny("The reward could not be saved.")
																											return true
																										game.say(r.name+": "+fourteenth.done+" (+"+str(fourteenth.count)+" "+Items.ITEMS[fourteenth.material].name+", +"+str(fourteenth.coins)+" Chimes)")
																									"complete":
																										var fifteenth:Dictionary=FIFTEENTH.get(id,{})
																										match fifteenth_state(game.flags,id):
																											"offer":
																												game.flags.chests.append(fifteenth_ask(id))
																												if not game.save_game():
																													game.flags.chests.erase(fifteenth_ask(id))
																													game._deny("The request could not be saved.")
																													return true
																												game.say(r.name+" - "+fifteenth.title+": "+fifteenth.ask)
																											"seeking":
																												game.say(r.name+": "+fifteenth.remind)
																											"ready":
																												var previous15:Dictionary=game.flags.duplicate(true)
																												game.flags.chests.append(fifteenth_done(id))
																												Items.add(game.flags,fifteenth.material,fifteenth.count)
																												game.flags.coins=int(game.flags.get("coins",0))+int(fifteenth.coins)
																												if not game.save_game():
																													game.flags=previous15
																													game._deny("The reward could not be saved.")
																													return true
																												game.say(r.name+": "+fifteenth.done+" (+"+str(fifteenth.count)+" "+Items.ITEMS[fifteenth.material].name+", +"+str(fifteenth.coins)+" Chimes)")
																											"complete":
																												var sixteenth:Dictionary=SIXTEENTH.get(id,{})
																												match sixteenth_state(game.flags,id):
																													"offer":
																														game.flags.chests.append(sixteenth_ask(id))
																														if not game.save_game():
																															game.flags.chests.erase(sixteenth_ask(id))
																															game._deny("The request could not be saved.")
																															return true
																														game.say(r.name+" - "+sixteenth.title+": "+sixteenth.ask)
																													"seeking":
																														game.say(r.name+": "+sixteenth.remind)
																													"ready":
																														var previous16:Dictionary=game.flags.duplicate(true)
																														game.flags.chests.append(sixteenth_done(id))
																														Items.add(game.flags,sixteenth.material,sixteenth.count)
																														game.flags.coins=int(game.flags.get("coins",0))+int(sixteenth.coins)
																														if not game.save_game():
																															game.flags=previous16
																															game._deny("The reward could not be saved.")
																															return true
																														game.say(r.name+": "+sixteenth.done+" (+"+str(sixteenth.count)+" "+Items.ITEMS[sixteenth.material].name+", +"+str(sixteenth.coins)+" Chimes)")
																													"complete":
																														var seventeenth:Dictionary=SEVENTEENTH.get(id,{})
																														match seventeenth_state(game.flags,id):
																															"offer":
																																game.flags.chests.append(seventeenth_ask(id))
																																if not game.save_game():
																																	game.flags.chests.erase(seventeenth_ask(id))
																																	game._deny("The request could not be saved.")
																																	return true
																																game.say(r.name+" - "+seventeenth.title+": "+seventeenth.ask)
																															"seeking":
																																game.say(r.name+": "+seventeenth.remind)
																															"ready":
																																var previous17:Dictionary=game.flags.duplicate(true)
																																game.flags.chests.append(seventeenth_done(id))
																																Items.add(game.flags,seventeenth.material,seventeenth.count)
																																game.flags.coins=int(game.flags.get("coins",0))+int(seventeenth.coins)
																																if not game.save_game():
																																	game.flags=previous17
																																	game._deny("The reward could not be saved.")
																																	return true
																																game.say(r.name+": "+seventeenth.done+" (+"+str(seventeenth.count)+" "+Items.ITEMS[seventeenth.material].name+", +"+str(seventeenth.coins)+" Chimes)")
																															"complete":
																																var eighteenth:Dictionary=EIGHTEENTH.get(id,{})
																																match eighteenth_state(game.flags,id):
																																	"offer":
																																		game.flags.chests.append(eighteenth_ask(id))
																																		if not game.save_game():
																																			game.flags.chests.erase(eighteenth_ask(id))
																																			game._deny("The request could not be saved.")
																																			return true
																																		game.say(r.name+" - "+eighteenth.title+": "+eighteenth.ask)
																																	"seeking":
																																		game.say(r.name+": "+eighteenth.remind)
																																	"ready":
																																		var previous18:Dictionary=game.flags.duplicate(true)
																																		game.flags.chests.append(eighteenth_done(id))
																																		Items.add(game.flags,eighteenth.material,eighteenth.count)
																																		game.flags.coins=int(game.flags.get("coins",0))+int(eighteenth.coins)
																																		if not game.save_game():
																																			game.flags=previous18
																																			game._deny("The reward could not be saved.")
																																			return true
																																		game.say(r.name+": "+eighteenth.done+" (+"+str(eighteenth.count)+" "+Items.ITEMS[eighteenth.material].name+", +"+str(eighteenth.coins)+" Chimes)")
																																	"complete":
																																		var nineteenth:Dictionary=NINETEENTH.get(id,{})
																																		match nineteenth_state(game.flags,id):
																																			"offer":
																																				game.flags.chests.append(nineteenth_ask(id))
																																				if not game.save_game():
																																					game.flags.chests.erase(nineteenth_ask(id))
																																					game._deny("The request could not be saved.")
																																					return true
																																				game.say(r.name+" - "+nineteenth.title+": "+nineteenth.ask)
																																			"seeking":
																																				game.say(r.name+": "+nineteenth.remind)
																																			"ready":
																																				var previous19:Dictionary=game.flags.duplicate(true)
																																				game.flags.chests.append(nineteenth_done(id))
																																				Items.add(game.flags,nineteenth.material,nineteenth.count)
																																				game.flags.coins=int(game.flags.get("coins",0))+int(nineteenth.coins)
																																				if not game.save_game():
																																					game.flags=previous19
																																					game._deny("The reward could not be saved.")
																																					return true
																																				game.say(r.name+": "+nineteenth.done+" (+"+str(nineteenth.count)+" "+Items.ITEMS[nineteenth.material].name+", +"+str(nineteenth.coins)+" Chimes)")
																																			"complete":
																																				var twentieth:Dictionary=TWENTIETH.get(id,{})
																																				match twentieth_state(game.flags,id):
																																					"offer":
																																						game.flags.chests.append(twentieth_ask(id))
																																						if not game.save_game():
																																							game.flags.chests.erase(twentieth_ask(id))
																																							game._deny("The request could not be saved.")
																																							return true
																																						game.say(r.name+" - "+twentieth.title+": "+twentieth.ask)
																																					"seeking":
																																						game.say(r.name+": "+twentieth.remind)
																																					"ready":
																																						var previous20:Dictionary=game.flags.duplicate(true)
																																						game.flags.chests.append(twentieth_done(id))
																																						Items.add(game.flags,twentieth.material,twentieth.count)
																																						game.flags.coins=int(game.flags.get("coins",0))+int(twentieth.coins)
																																						if not game.save_game():
																																							game.flags=previous20
																																							game._deny("The reward could not be saved.")
																																							return true
																																						game.say(r.name+": "+twentieth.done+" (+"+str(twentieth.count)+" "+Items.ITEMS[twentieth.material].name+", +"+str(twentieth.coins)+" Chimes)")
																																					"complete":
																																						var twenty_first:Dictionary=TWENTY_FIRST.get(id,{})
																																						match twenty_first_state(game.flags,id):
																																							"offer":
																																								game.flags.chests.append(twenty_first_ask(id))
																																								if not game.save_game():
																																									game.flags.chests.erase(twenty_first_ask(id))
																																									game._deny("The request could not be saved.")
																																									return true
																																								game.say(r.name+" - "+twenty_first.title+": "+twenty_first.ask)
																																							"seeking":
																																								game.say(r.name+": "+twenty_first.remind)
																																							"ready":
																																								var previous21:Dictionary=game.flags.duplicate(true)
																																								game.flags.chests.append(twenty_first_done(id))
																																								Items.add(game.flags,twenty_first.material,twenty_first.count)
																																								game.flags.coins=int(game.flags.get("coins",0))+int(twenty_first.coins)
																																								if not game.save_game():
																																									game.flags=previous21
																																									game._deny("The reward could not be saved.")
																																									return true
																																								game.say(r.name+": "+twenty_first.done+" (+"+str(twenty_first.count)+" "+Items.ITEMS[twenty_first.material].name+", +"+str(twenty_first.coins)+" Chimes)")
																																							"complete":
																																								var twenty_second:Dictionary=TWENTY_SECOND.get(id,{})
																																								match twenty_second_state(game.flags,id):
																																									"offer":
																																										game.flags.chests.append(twenty_second_ask(id))
																																										if not game.save_game():
																																											game.flags.chests.erase(twenty_second_ask(id))
																																											game._deny("The request could not be saved.")
																																											return true
																																										game.say(r.name+" - "+twenty_second.title+": "+twenty_second.ask)
																																									"seeking":
																																										game.say(r.name+": "+twenty_second.remind)
																																									"ready":
																																										var previous22:Dictionary=game.flags.duplicate(true)
																																										game.flags.chests.append(twenty_second_done(id))
																																										Items.add(game.flags,twenty_second.material,twenty_second.count)
																																										game.flags.coins=int(game.flags.get("coins",0))+int(twenty_second.coins)
																																										if not game.save_game():
																																											game.flags=previous22
																																											game._deny("The reward could not be saved.")
																																											return true
																																										game.say(r.name+": "+twenty_second.done+" (+"+str(twenty_second.count)+" "+Items.ITEMS[twenty_second.material].name+", +"+str(twenty_second.coins)+" Chimes)")
																																									"complete":
																																										var twenty_third:Dictionary=TWENTY_THIRD.get(id,{})
																																										match twenty_third_state(game.flags,id):
																																											"offer":
																																												game.flags.chests.append(twenty_third_ask(id))
																																												if not game.save_game():
																																													game.flags.chests.erase(twenty_third_ask(id))
																																													game._deny("The request could not be saved.")
																																													return true
																																												game.say(r.name+" - "+twenty_third.title+": "+twenty_third.ask)
																																											"seeking":
																																												game.say(r.name+": "+twenty_third.remind)
																																											"ready":
																																												var previous23:Dictionary=game.flags.duplicate(true)
																																												game.flags.chests.append(twenty_third_done(id))
																																												Items.add(game.flags,twenty_third.material,twenty_third.count)
																																												game.flags.coins=int(game.flags.get("coins",0))+int(twenty_third.coins)
																																												if not game.save_game():
																																													game.flags=previous23
																																													game._deny("The reward could not be saved.")
																																													return true
																																												game.say(r.name+": "+twenty_third.done+" (+"+str(twenty_third.count)+" "+Items.ITEMS[twenty_third.material].name+", +"+str(twenty_third.coins)+" Chimes)")
																																											"complete":
																																												var twenty_fourth:Dictionary=TWENTY_FOURTH.get(id,{})
																																												match twenty_fourth_state(game.flags,id):
																																													"offer":
																																														game.flags.chests.append(twenty_fourth_ask(id))
																																														if not game.save_game():
																																															game.flags.chests.erase(twenty_fourth_ask(id))
																																															game._deny("The request could not be saved.")
																																															return true
																																														game.say(r.name+" - "+twenty_fourth.title+": "+twenty_fourth.ask)
																																													"seeking":
																																														game.say(r.name+": "+twenty_fourth.remind)
																																													"ready":
																																														var previous24:Dictionary=game.flags.duplicate(true)
																																														game.flags.chests.append(twenty_fourth_done(id))
																																														Items.add(game.flags,twenty_fourth.material,twenty_fourth.count)
																																														game.flags.coins=int(game.flags.get("coins",0))+int(twenty_fourth.coins)
																																														if not game.save_game():
																																															game.flags=previous24
																																															game._deny("The reward could not be saved.")
																																															return true
																																														game.say(r.name+": "+twenty_fourth.done+" (+"+str(twenty_fourth.count)+" "+Items.ITEMS[twenty_fourth.material].name+", +"+str(twenty_fourth.coins)+" Chimes)")
																																													"complete":
																																														var twenty_fifth:Dictionary=TWENTY_FIFTH.get(id,{})
																																														match twenty_fifth_state(game.flags,id):
																																															"offer":
																																																game.flags.chests.append(twenty_fifth_ask(id))
																																																if not game.save_game():
																																																	game.flags.chests.erase(twenty_fifth_ask(id))
																																																	game._deny("The request could not be saved.")
																																																	return true
																																																game.say(r.name+" - "+twenty_fifth.title+": "+twenty_fifth.ask)
																																															"seeking":
																																																game.say(r.name+": "+twenty_fifth.remind)
																																															"ready":
																																																var previous25:Dictionary=game.flags.duplicate(true)
																																																game.flags.chests.append(twenty_fifth_done(id))
																																																Items.add(game.flags,twenty_fifth.material,twenty_fifth.count)
																																																game.flags.coins=int(game.flags.get("coins",0))+int(twenty_fifth.coins)
																																																if not game.save_game():
																																																	game.flags=previous25
																																																	game._deny("The reward could not be saved.")
																																																	return true
																																																game.say(r.name+": "+twenty_fifth.done+" (+"+str(twenty_fifth.count)+" "+Items.ITEMS[twenty_fifth.material].name+", +"+str(twenty_fifth.coins)+" Chimes)")
																																															"complete":
																																																var twenty_sixth:Dictionary=TWENTY_SIXTH.get(id,{})
																																																match twenty_sixth_state(game.flags,id):
																																																	"offer":
																																																		game.flags.chests.append(twenty_sixth_ask(id))
																																																		if not game.save_game():
																																																			game.flags.chests.erase(twenty_sixth_ask(id))
																																																			game._deny("The request could not be saved.")
																																																			return true
																																																		game.say(r.name+" - "+twenty_sixth.title+": "+twenty_sixth.ask)
																																																	"seeking":
																																																		game.say(r.name+": "+twenty_sixth.remind)
																																																	"ready":
																																																		var previous26:Dictionary=game.flags.duplicate(true)
																																																		game.flags.chests.append(twenty_sixth_done(id))
																																																		Items.add(game.flags,twenty_sixth.material,twenty_sixth.count)
																																																		game.flags.coins=int(game.flags.get("coins",0))+int(twenty_sixth.coins)
																																																		if not game.save_game():
																																																			game.flags=previous26
																																																			game._deny("The reward could not be saved.")
																																																			return true
																																																		game.say(r.name+": "+twenty_sixth.done+" (+"+str(twenty_sixth.count)+" "+Items.ITEMS[twenty_sixth.material].name+", +"+str(twenty_sixth.coins)+" Chimes)")
																																																	"complete":
																																																		var twenty_seventh:Dictionary=TWENTY_SEVENTH.get(id,{})
																																																		match twenty_seventh_state(game.flags,id):
																																																			"offer":
																																																				game.flags.chests.append(twenty_seventh_ask(id))
																																																				if not game.save_game():
																																																					game.flags.chests.erase(twenty_seventh_ask(id))
																																																					game._deny("The request could not be saved.")
																																																					return true
																																																				game.say(r.name+" - "+twenty_seventh.title+": "+twenty_seventh.ask)
																																																			"seeking":
																																																				game.say(r.name+": "+twenty_seventh.remind)
																																																			"ready":
																																																				var previous27:Dictionary=game.flags.duplicate(true)
																																																				game.flags.chests.append(twenty_seventh_done(id))
																																																				Items.add(game.flags,twenty_seventh.material,twenty_seventh.count)
																																																				game.flags.coins=int(game.flags.get("coins",0))+int(twenty_seventh.coins)
																																																				if not game.save_game():
																																																					game.flags=previous27
																																																					game._deny("The reward could not be saved.")
																																																					return true
																																																				game.say(r.name+": "+twenty_seventh.done+" (+"+str(twenty_seventh.count)+" "+Items.ITEMS[twenty_seventh.material].name+", +"+str(twenty_seventh.coins)+" Chimes)")
																																																			"complete":
																																																				var twenty_eighth:Dictionary=TWENTY_EIGHTH.get(id,{})
																																																				match twenty_eighth_state(game.flags,id):
																																																					"offer":
																																																						game.flags.chests.append(twenty_eighth_ask(id))
																																																						if not game.save_game():
																																																							game.flags.chests.erase(twenty_eighth_ask(id))
																																																							game._deny("The request could not be saved.")
																																																							return true
																																																						game.say(r.name+" - "+twenty_eighth.title+": "+twenty_eighth.ask)
																																																					"seeking":
																																																						game.say(r.name+": "+twenty_eighth.remind)
																																																					"ready":
																																																						var previous28:Dictionary=game.flags.duplicate(true)
																																																						game.flags.chests.append(twenty_eighth_done(id))
																																																						Items.add(game.flags,twenty_eighth.material,twenty_eighth.count)
																																																						game.flags.coins=int(game.flags.get("coins",0))+int(twenty_eighth.coins)
																																																						if not game.save_game():
																																																							game.flags=previous28
																																																							game._deny("The reward could not be saved.")
																																																							return true
																																																						game.say(r.name+": "+twenty_eighth.done+" (+"+str(twenty_eighth.count)+" "+Items.ITEMS[twenty_eighth.material].name+", +"+str(twenty_eighth.coins)+" Chimes)")
																																																					"complete":
																																																						var twenty_ninth:Dictionary=TWENTY_NINTH.get(id,{})
																																																						match twenty_ninth_state(game.flags,id):
																																																							"offer":
																																																								game.flags.chests.append(twenty_ninth_ask(id))
																																																								if not game.save_game():
																																																									game.flags.chests.erase(twenty_ninth_ask(id))
																																																									game._deny("The request could not be saved.")
																																																									return true
																																																								game.say(r.name+" - "+twenty_ninth.title+": "+twenty_ninth.ask)
																																																							"seeking":
																																																								game.say(r.name+": "+twenty_ninth.remind)
																																																							"ready":
																																																								var previous29:Dictionary=game.flags.duplicate(true)
																																																								game.flags.chests.append(twenty_ninth_done(id))
																																																								Items.add(game.flags,twenty_ninth.material,twenty_ninth.count)
																																																								game.flags.coins=int(game.flags.get("coins",0))+int(twenty_ninth.coins)
																																																								if not game.save_game():
																																																									game.flags=previous29
																																																									game._deny("The reward could not be saved.")
																																																									return true
																																																								game.say(r.name+": "+twenty_ninth.done+" (+"+str(twenty_ninth.count)+" "+Items.ITEMS[twenty_ninth.material].name+", +"+str(twenty_ninth.coins)+" Chimes)")
																																																							"complete":
																																																								var thirtieth:Dictionary=THIRTIETH.get(id,{})
																																																								match thirtieth_state(game.flags,id):
																																																									"offer":
																																																										game.flags.chests.append(thirtieth_ask(id))
																																																										if not game.save_game():
																																																											game.flags.chests.erase(thirtieth_ask(id))
																																																											game._deny("The request could not be saved.")
																																																											return true
																																																										game.say(r.name+" - "+thirtieth.title+": "+thirtieth.ask)
																																																									"seeking":
																																																										game.say(r.name+": "+thirtieth.remind)
																																																									"ready":
																																																										var previous30:Dictionary=game.flags.duplicate(true)
																																																										game.flags.chests.append(thirtieth_done(id))
																																																										Items.add(game.flags,thirtieth.material,thirtieth.count)
																																																										game.flags.coins=int(game.flags.get("coins",0))+int(thirtieth.coins)
																																																										if not game.save_game():
																																																											game.flags=previous30
																																																											game._deny("The reward could not be saved.")
																																																											return true
																																																										game.say(r.name+": "+thirtieth.done+" (+"+str(thirtieth.count)+" "+Items.ITEMS[thirtieth.material].name+", +"+str(thirtieth.coins)+" Chimes)")
																																																									"complete":
																																																										var thirty_first:Dictionary=THIRTY_FIRST.get(id,{})
																																																										match thirty_first_state(game.flags,id):
																																																											"offer":
																																																												game.flags.chests.append(thirty_first_ask(id))
																																																												if not game.save_game():
																																																													game.flags.chests.erase(thirty_first_ask(id))
																																																													game._deny("The request could not be saved.")
																																																													return true
																																																												game.say(r.name+" - "+thirty_first.title+": "+thirty_first.ask)
																																																											"seeking":
																																																												game.say(r.name+": "+thirty_first.remind)
																																																											"ready":
																																																												var previous31:Dictionary=game.flags.duplicate(true)
																																																												game.flags.chests.append(thirty_first_done(id))
																																																												Items.add(game.flags,thirty_first.material,thirty_first.count)
																																																												game.flags.coins=int(game.flags.get("coins",0))+int(thirty_first.coins)
																																																												if not game.save_game():
																																																													game.flags=previous31
																																																													game._deny("The reward could not be saved.")
																																																													return true
																																																												game.say(r.name+": "+thirty_first.done+" (+"+str(thirty_first.count)+" "+Items.ITEMS[thirty_first.material].name+", +"+str(thirty_first.coins)+" Chimes)")
																																																											"complete":
																																																												game.say(r.name+": "+thirty_first.done)
																																																											_:
																																																												game.say(r.name+": "+thirtieth.done)
																																																									_:
																																																										game.say(r.name+": "+twenty_ninth.done)
																																																							_:
																																																								game.say(r.name+": "+twenty_eighth.done)
																																																					_:
																																																						game.say(r.name+": "+twenty_seventh.done)
																																																			_:
																																																				game.say(r.name+": "+twenty_sixth.done)
																																																	_:
																																																		game.say(r.name+": "+twenty_fifth.done)
																																															_:
																																																game.say(r.name+": "+twenty_fourth.done)
																																													_:
																																														game.say(r.name+": "+twenty_third.done)
																																													_:
																																														game.say(r.name+": "+twenty_third.done)
																																											_:
																																												game.say(r.name+": "+twenty_second.done)
																																									_:
																																										game.say(r.name+": "+twenty_first.done)
																																							_:
																																								game.say(r.name+": "+twentieth.done)
																																					_:
																																						game.say(r.name+": "+nineteenth.done)
																																			_:
																																				game.say(r.name+": "+eighteenth.done)
																																	_:
																																		game.say(r.name+": "+seventeenth.done)
																															_:
																																game.say(r.name+": "+sixteenth.done)
																													_:
																														game.say(r.name+": "+fifteenth.done)
																											_:
																												game.say(r.name+": "+fourteenth.done)
																									_:
																										game.say(r.name+": "+thirteenth.done)
																							_:
																								game.say(r.name+": "+twelfth.done)
																					_:
																						game.say(r.name+": "+eleventh.done)
																			_:
																				game.say(r.name+": "+tenth.done)
																	_:
																		game.say(r.name+": "+ninth.done)
															_:
																game.say(r.name+": "+eighth.done)
													_:
														game.say(r.name+": "+seventh.done)
											_:
												game.say(r.name+": "+sixth.done)
									_:
										game.say(r.name+": "+fifth.done)
							_:
								game.say(r.name+": "+fourth.done)
					_:
						game.say(r.name+": "+third.done)
				return true
			match third_state(game.flags,id):
				"offer":
					game.flags.chests.append(third_ask(id))
					if not game.save_game():
						game.flags.chests.erase(third_ask(id))
						game._deny("The request could not be saved.")
						return true
					game.say(r.name+" - "+third.title+": "+third.ask)
				"seeking":
					game.say(r.name+": "+third.remind)
				"ready":
					var previous3:Dictionary=game.flags.duplicate(true)
					game.flags.chests.append(third_done(id))
					Items.add(game.flags,third.material,third.count)
					game.flags.coins=int(game.flags.get("coins",0))+int(third.coins)
					if not game.save_game():
						game.flags=previous3
						game._deny("The reward could not be saved.")
						return true
					game.say(r.name+": "+third.done+" (+"+str(third.count)+" "+Items.ITEMS[third.material].name+", +"+str(third.coins)+" Chimes)")
				"complete":
					game.say(r.name+": "+third.done)
				_:
					game.say(r.name+": "+second.done)
			return true
		match second_state(game.flags,id):
			"offer":
				game.flags.chests.append(second_ask(id))
				if not game.save_game():
					game.flags.chests.erase(second_ask(id))
					game._deny("The request could not be saved.")
					return true
				game.say(r.name+" - "+second.title+": "+second.ask)
			"seeking":
				game.say(r.name+": "+second.remind)
			"ready":
				var previous2:Dictionary=game.flags.duplicate(true)
				game.flags.chests.append(second_done(id))
				Items.add(game.flags,second.material,second.count)
				game.flags.coins=int(game.flags.get("coins",0))+int(second.coins)
				if not game.save_game():
					game.flags=previous2
					game._deny("The reward could not be saved.")
					return true
				game.say(r.name+": "+second.done+" (+"+str(second.count)+" "+Items.ITEMS[second.material].name+", +"+str(second.coins)+" Chimes)")
			"complete":
				game.say(r.name+": "+second.done)
			_:
				game.say(r.name+": "+r.done)
		return true
	if current=="seeking":
		game.say(r.name+": "+r.ask)
		return true
	var previous:Dictionary=game.flags.duplicate(true)
	if current=="offer":
		game.flags.chests.append(accepted(id))
		if not game.save_game():
			game.flags=previous
			game._deny("The request could not be saved.")
			return true
		game.say(r.name+" - "+r.title+": "+r.ask)
		return true
	if current=="ready":
		game.flags.chests.append(resolved(id))
		Items.add(game.flags,r.material,r.count)
		game.flags.coins=int(game.flags.get("coins",0))+int(r.coins)
		if not game.save_game():
			game.flags=previous
			game._deny("The reward could not be saved.")
			return true
		game.say(r.name+": "+r.done+" (+"+str(r.count)+" "+Items.ITEMS[r.material].name+", +"+str(r.coins)+" Chimes)")
	return true

static func dress(world:Node3D,id:String,centre:Vector3)->Node3D:
	if not RESIDENTS.has(id):return null
	var r:Dictionary=RESIDENTS[id]
	var actor:=Node3D.new()
	actor.name="Resident_"+id
	actor.position=spot(centre)
	world.add_child(actor)
	var sheet:=load("res://art/heroes/"+r.art+".png") as Texture2D
	if sheet!=null:
		var sprite:=preload("res://scripts/hinterland_resident_idle.gd").new()
		sprite.configure(sheet,world)
		actor.add_child(sprite)
	var sign:=Label3D.new()
	sign.text=r.name+" - "+r.role
	sign.position=Vector3(0,1.9,0)
	sign.font_size=28
	sign.pixel_size=.005
	sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sign.modulate=Color("ffe7bc")
	actor.add_child(sign)
	var wood:=Props.material(Color("9a784c"))
	var paper:=Props.material(Color("e2d5a6"))
	var accent:=Props.material(Color("a5cbd1") if id in ["aether_windhouse","starweft_lens","nimbus_camp"] else Color("b9d1a0"))
	var at:=Vector3(-.73,0,.1)
	match id:
		"bramble_cabin":
			for i in 3:Props.cylinder(actor,at+Vector3(0,.13+i*.1,0),.28-i*.035,.30-i*.035,.12,wood,7)
		"clover_pavilion":
			Props.box(actor,at+Vector3(0,.12,0),Vector3(.54,.24,.42),wood)
			for i in 3:Props.cylinder(actor,at+Vector3((i-1)*.16,.35,0),.06,.10,.22,accent,6)
		"oldroot_shrine":
			Props.cylinder(actor,at+Vector3(0,.28,0),.07,.14,.56,wood,6)
			Props.cylinder(actor,at+Vector3(0,.60,0),.11,.24,.28,paper,8)
		"aether_windhouse":
			var sail:=Props.box(actor,at+Vector3(0,.41,0),Vector3(.58,.54,.05),accent)
			sail.rotation.z=.22
			Props.cylinder(actor,at+Vector3(0,.36,0),.035,.06,.72,wood,6)
		"starweft_lens":
			Props.cylinder(actor,at+Vector3(0,.25,0),.08,.22,.5,wood,7)
			var lens:=Props.cylinder(actor,at+Vector3(0,.63,0),.23,.16,.20,accent,10)
			lens.rotation.x=.8
		"nimbus_camp":
			Props.box(actor,at+Vector3(0,.16,0),Vector3(.55,.30,.39),wood)
			Props.box(actor,at+Vector3(0,.34,0),Vector3(.45,.04,.31),paper)
		"moonreed_hut":
			for i in 4:Props.cylinder(actor,at+Vector3((i-1.5)*.11,.35,0),.025,.045,.70,accent,6)
			Props.box(actor,at+Vector3(0,.28,0),Vector3(.48,.06,.16),wood)
		"shellsong_vault":
			for i in 3:Props.cylinder(actor,at+Vector3(0,.10+i*.14,0),.25-i*.04,.27-i*.04,.13,paper,9)
		"tideglass_lodge":
			Props.cylinder(actor,at+Vector3(0,.16,0),.23,.21,.32,wood,8)
			Props.cylinder(actor,at+Vector3(0,.34,0),.24,.24,.06,accent,8)
	return actor
