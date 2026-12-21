extends RefCounted
## Chapter IV playable depth: Silt Accord, Mnemonic Annex and
## Lantern Vault residents. The Accord had Marl and Rook keeping
## the survey, the Annex had shelves and a damaged index stone,
## and the Vault had its chambers and lamps, but nobody simply
## living in any of them; nine neighbours now keep the planters,
## the ledger copies and the trade stair at the Accord, the shelf
## ends, the lens and the margins in the Annex, and the lanterns,
## gallery and court lamps in the Vault. converse() mirrors
## ch4_lumen_brass_depth: first talk records the oral history
## (existing flags.testimonies), only a later talk offers that
## resident's errand, and every errand carries a kindness across
## to another of the three areas, so the ring walks the deep
## roads. Errand state lives only in flags.chests string keys
## (ch4ava_ask_/ch4ava_met_/ch4ava_done_): no new save fields, no
## schema change, old saves load untouched. Solo play only; the
## game.gd wrapper refuses shared sessions. Cozy errands,
## Chorlings come and go as they please, the index stone, the
## ledgers and the Vault chambers stay unexplained, and nothing
## here settles an old mystery.
##
## Wave 10 (Ch IV second asks): every Accord/Annex/Vault resident
## now gives a second errand too, chain-gated ("after") on
## completing their own first errand and carrying the kindness to
## a new cross-area pairing. Still flags.chests keys only; no new
## voices, so lore.gd is untouched.
##
## Wave 13 (Ch IV third asks): every Accord/Annex/Vault resident
## now gives a third errand too, chain-gated ("after") on
## completing their own second errand and carrying the kindness to
## another new cross-area pairing. Still flags.chests keys only.
##
## Wave 20 (Ch IV fourth asks): a fourth errand per resident,
## chain-gated on their own third, to a new cross-area pairing
## no earlier round used. Still flags.chests keys only; no new
## voices, so lore.gd is untouched.
##
## Wave 24 (Ch IV fifth asks): a fifth errand per resident,
## chain-gated on their own fourth, each crossing between
## Accord, Annex and Vault to a pairing no earlier round used.
## Still flags.chests keys only; no new voices.
## Wave 25 (sixth asks): every resident gives a sixth errand,
## chain-gated on their own fifth, to a pairing no earlier
## round used for that giver. Still flags.chests keys only;
## no mystery answered.

## Seventh asks (2026-12-19): every Accord/Annex/Vault
## resident gives a seventh errand, chain-gated on their own
## sixth, to a pairing no earlier round used for that giver,
## each target visited once. Still flags.chests keys only;
## no mystery answered.

## Eighth asks (wave 44, final round; salvaged from stale
## PR #530): every Accord/Annex/Vault resident gives an
## eighth errand, chain-gated on their own seventh, to the
## one pairing no earlier round used for that giver. At 72
## the family is pairing-exhausted (9 residents x 8 possible
## targets); no ninth round can add a new pairing. Still
## flags.chests keys only; no mystery answered.

const Lore = preload("res://scripts/lore.gd")
const Items = preload("res://scripts/items.gd")
const Props = preload("res://scripts/underroot/props.gd")

## Source key -> resident. Positions are region-local, clear of
## the roads, ports, houses, shelves, partitions, the index
## stone, Marl/Rook/the forge, and the Vault sites, spawns and
## rest shelter, so no resident shadows a story interaction.
const RESIDENTS := {
	"accord_planter": {"region": "underroot_accord", "name": "Petra Loamhand", "role": "Planter keeper", "at": Vector3(-13.2, 0, -4.0), "tint": "#7a8a5c", "speech": "The planters get silt, ash and patience, in that order. Anything green down here has earned its place twice."},
	"accord_copies": {"region": "underroot_accord", "name": "Silas Paircopy", "role": "Ledger copyist", "at": Vector3(-4.6, 0, -6.6), "tint": "#8a7a5e", "speech": "I copy both ledgers page for page and change nothing, not even the smudges. A copy should look like its parent, warts and all."},
	"accord_stair": {"region": "underroot_accord", "name": "Juno Stairwatch", "role": "Trade-stair greeter", "at": Vector3(5.6, 0, 7.9), "tint": "#6d8a7a", "speech": "Everyone arrives at the stair a little out of breath and a little unsure. A greeting and a bench fix most of both."},
	"annex_shelves": {"region": "underroot_annex", "name": "Noor Shelfmark", "role": "Shelf tender", "at": Vector3(-8.6, 0, -5.6), "tint": "#6a6a8a", "speech": "I mark the shelf ends so a tired reader can find the row again. The shelves keep their own counsel about the rest."},
	"annex_lens": {"region": "underroot_annex", "name": "Emrys Lenspolish", "role": "Lens keeper", "at": Vector3(-8.6, 0, 5.9), "tint": "#5c7a8a", "speech": "A clean lens and a soft cloth, every evening. What the lens is for, it has never felt the need to tell me."},
	"annex_margins": {"region": "underroot_annex", "name": "Cleo Marginnote", "role": "Margin annotator", "at": Vector3(13.4, 0, -5.9), "tint": "#8a6a7a", "speech": "I write in the margins only what the page already says, smaller. Future readers deserve a handrail, not a new road."},
	"vault_lanterns": {"region": "underroot_vault", "name": "Basil Wicktrim", "role": "Lantern tender", "at": Vector3(-14.6, 0, -1.6), "tint": "#a28762", "speech": "Trim the wick, mind the oil, and a lantern will do the rest itself. The Vault is dark enough without my help."},
	"vault_gallery": {"region": "underroot_vault", "name": "Rhea Gallerykeep", "role": "Gallery sweeper", "at": Vector3(3.2, 0, -6.9), "tint": "#96805e", "speech": "I sweep the gallery from the lamps inward, so the dust leaves by the lit road. Stone remembers feet; I just tidy the memory."},
	"vault_court": {"region": "underroot_vault", "name": "Amos Courtlamp", "role": "Court lamp keeper", "at": Vector3(15.6, 0, -5.4), "tint": "#7d7466", "speech": "The court lamps burn low and steady, neither flaring nor sulking. Whoever passes through deserves to see their own feet."},
}

const VOICE_BY_SOURCE := {
	"accord_planter": "accord-petra",
	"accord_copies": "accord-silas",
	"accord_stair": "accord-juno",
	"annex_shelves": "annex-noor",
	"annex_lens": "annex-emrys",
	"annex_margins": "annex-cleo",
	"vault_lanterns": "vault-basil",
	"vault_gallery": "vault-rhea",
	"vault_court": "vault-amos",
}

## After-gated follow-ups: giver/target are VOICES ids, four
## errands per resident (first ring, second, third, fourth asks), each crossing
## between Accord, Annex and Vault to a new pairing.
## Rewards are existing materials plus Chimes, granted exactly once.
const QUESTS := {
	"petra_cutting_for_shelves": {
		"giver": "accord-petra", "target": "annex-noor",
		"name": "A Cutting for the Shelf Ends",
		"ask": "Since you listened: ask Noor in the Mnemonic Annex whether a planter cutting in a silt pot would soften the shelf ends, so tired readers find something green at the row's end.",
		"remind": "Noor tends the Annex shelf ends. A planter cutting for the row's end, whenever your road crosses east.",
		"target_line": "Petra's cutting for my shelf ends? Gladly. A little green at the end of a long row, and the shelf lamp will warm it. Tell her the Annex thanks the planters.",
		"done": "The cutting sits at the shelf end in its silt pot, leaves catching the warm lamp glow, and readers pause there a moment longer than they used to.",
		"material": "mist", "count": 3, "coins": 105,
	},
	"noor_ribbon_for_lanterns": {
		"giver": "annex-noor", "target": "vault-basil",
		"name": "Ribbon for the Lantern Hooks",
		"ask": "Since you heard me out: ask Basil in the Lantern Vault whether shelf-mark ribbon would serve for tying the lantern hooks, so a trimmed lantern finds its own hook again in the dark.",
		"remind": "Basil tends the Vault lanterns. Shelf-mark ribbon for the hooks, if it would serve.",
		"target_line": "Noor's ribbon for my hooks? Gladly. Every lantern back on its own hook, warm and accounted for. Tell her the Vault glows a little tidier tonight.",
		"done": "The hooks wear their ribbons in lamplight, each lantern home again, and Basil left the west lamp burning steady for late arrivals.",
		"material": "wickthread", "count": 2, "coins": 105,
	},
	"basil_oil_for_copies": {
		"giver": "vault-basil", "target": "accord-silas",
		"name": "Lamp Oil for the Copy Desk",
		"ask": "You sat with the lanterns a moment, so carry this: tell Silas at the Silt Accord that a flask of clean lamp oil is his for the copy desk, trimmed low so the pages never smoke.",
		"remind": "Silas copies the ledgers at the Accord. Clean lamp oil for the desk, whenever you cross west.",
		"target_line": "Basil's oil for my desk? Then the copies get a clear, warm light and not one smudge more than the parent page. Tell him the desk lamp thanks the Vault.",
		"done": "The copy desk burns clear and low now, both ledgers open in warm light, and Silas copies on past the hour he meant to stop.",
		"material": "lantern_amber", "count": 2, "coins": 110,
	},
	"silas_sheet_for_lens": {
		"giver": "accord-silas", "target": "annex-emrys",
		"name": "A Rota Sheet for the Lens",
		"ask": "Since you listened: ask Emrys in the Mnemonic Annex whether a copied rota sheet would serve by the lens, so the evening polishing is written down kindly and nobody has to remember it alone.",
		"remind": "Emrys keeps the Annex lens. A copied rota sheet for the polishing, if it would serve.",
		"target_line": "Silas offers a rota sheet? Gladly, wide margins and all. The lens gets its cloth every evening, and the sheet glows warm beside it. Tell him the Annex thanks the copy desk.",
		"done": "The rota sheet hangs by the lens in the lamplight, each evening ticked in a careful hand, and the lens shines the steadier for it.",
		"material": "feather", "count": 3, "coins": 110,
	},
	"emrys_cloth_for_gallery": {
		"giver": "annex-emrys", "target": "vault-rhea",
		"name": "A Soft Cloth for the Gallery",
		"ask": "Since you rested by the lens: ask Rhea in the Lantern Vault whether a spare lens cloth would serve for the gallery glass, soft enough to leave no scratch and no smear.",
		"remind": "Rhea sweeps the Vault gallery. A soft lens cloth for the glass, whenever you cross east.",
		"target_line": "Emrys sends a lens cloth? Gladly. The gallery glass will clear without a scratch, and the lamps will double themselves in it. Tell him the gallery glows thanks.",
		"done": "The gallery glass is clear now, lamp reflections warm on the stone, and Rhea sweeps from the light inward as always.",
		"material": "wickthread", "count": 2, "coins": 115,
	},
	"rhea_stone_for_stair": {
		"giver": "vault-rhea", "target": "accord-juno",
		"name": "A Warm Stone for the Stair Bench",
		"ask": "You heard me out, so carry this: tell Juno at the Silt Accord trade stair that the gallery has a smooth stone to spare, warm from the lamps, for the greeter's bench on cold evenings.",
		"remind": "Juno greets travellers at the Accord stair. A lamp-warm stone for the bench, whenever you cross west.",
		"target_line": "Rhea's warm stone for my bench? Then the next out-of-breath traveller sits down warm and unsure of nothing. Tell her the stair lamp thanks the gallery.",
		"done": "The stone rests on the stair bench catching the lantern glow, and Juno's greetings have a warm seat to offer now.",
		"material": "mist", "count": 3, "coins": 115,
	},
	"juno_note_for_margins": {
		"giver": "accord-juno", "target": "annex-cleo",
		"name": "A Kind Note for the Margins",
		"ask": "Since you listened at the stair: ask Cleo in the Mnemonic Annex where a traveller's kind note, left on the bench with thanks for the greeting, should live so it is kept and not lost.",
		"remind": "Cleo annotates the Annex margins. Where a traveller's kind note should live, if she has a shelf for thanks.",
		"target_line": "Juno kept a traveller's thanks? Then it lives in the margin of the guest row, smaller than the page and twice as warm. Tell her the margin lamp approves.",
		"done": "The note rests in the guest row margin under warm light, a handrail of thanks for whoever reads there next.",
		"material": "lantern_amber", "count": 2, "coins": 120,
	},
	"cleo_markers_for_court": {
		"giver": "annex-cleo", "target": "vault-amos",
		"name": "Margin Markers for the Court Log",
		"ask": "Since you heard the whole of my rule: ask Amos in the Lantern Vault whether ribbon margin markers would serve the court lamp log, so each evening's lighting is easy to find again.",
		"remind": "Amos keeps the Vault court lamps. Ribbon markers for the lamp log, whenever you cross east.",
		"target_line": "Cleo's markers for my log? Gladly. Every evening's lighting found again in a moment, low and steady. Tell her the court lamps glow thanks.",
		"done": "The log wears its ribbon markers in the lamplight, each evening easy to find, and the court burns low and steady as ever.",
		"material": "feather", "count": 3, "coins": 120,
	},
	"amos_ash_for_planters": {
		"giver": "vault-amos", "target": "accord-petra",
		"name": "Lamp Ash for the Planters",
		"ask": "Since you listened by the court lamps: tell Petra at the Silt Accord that the court lamp ash is saved in a tin for her planters, silt and ash and patience, in that order.",
		"remind": "Petra keeps the Accord planters. A tin of court lamp ash for the soil, whenever you cross west.",
		"target_line": "Amos saved the ash? Then the planters get their second ingredient and something green earns its place again. Tell him the planter lantern glows warm at dusk now.",
		"done": "Ash worked into the planter soil under warm lantern light, and the green things down here stand a little taller for it.",
		"material": "stew", "count": 1, "coins": 125,
	},
	# Second asks (wave 10): chain-gated on the giver's own first
	# errand, each carrying a kindness to a new cross-area pairing.
	"petra_herbs_for_lanterns": {
		"giver": "accord-petra", "target": "vault-basil",
		"after": "petra_cutting_for_shelves",
		"name": "Planter Herbs for the Lantern Tender",
		"ask": "Noor's shelf ends have something green now, so pass the kindness on: ask Basil in the Lantern Vault whether a bundle of planter herbs would serve for tea between the evening trimmings.",
		"remind": "Basil tends the Vault lanterns. Planter herbs for tea between trimmings, silt and patience included, whenever your road crosses east.",
		"target_line": "Petra's herbs for my tea? Gladly. Trim the wick, mind the oil, then sit a moment warm. Tell her the Vault thanks the planters kindly.",
		"done": "The herbs steam beside Basil's trimmed lanterns, and the west lamp burns steady and warm for whoever arrives late through the Vault.",
		"material": "mist", "count": 3, "coins": 125,
	},
	"noor_ribbon_for_copies": {
		"giver": "annex-noor", "target": "accord-silas",
		"after": "noor_ribbon_for_lanterns",
		"name": "Shelf Ribbon for the Ledger Copies",
		"ask": "Basil's lanterns each found their own hook again, so one more kindness: ask Silas at the Silt Accord whether shelf-mark ribbon would serve as bookmarks in both ledger copies.",
		"remind": "Silas copies the ledgers at the Accord. Shelf-mark ribbon for bookmarks, page for page and smudges and all, if it would serve him.",
		"target_line": "Noor's ribbon in both copies? Gladly. Each ledger keeps its place, and neither copy pretends to be the other. Tell her the desk lamp approves.",
		"done": "Ribbons rest in both ledgers under warm desk light, each copy open at its own page, and Silas copies on past the hour he meant to stop.",
		"material": "wickthread", "count": 2, "coins": 125,
	},
	"basil_lantern_for_lens": {
		"giver": "vault-basil", "target": "annex-emrys",
		"after": "basil_oil_for_copies",
		"name": "A Trimmed Lantern for the Lens",
		"ask": "Silas copies by clear lamplight now, so carry this onward: ask Emrys in the Mnemonic Annex whether a spare trimmed lantern would serve for the evening lens polishing.",
		"remind": "Emrys keeps the Annex lens. A spare trimmed lantern for the evening polishing, soft cloth and all, whenever you cross toward the Annex.",
		"target_line": "Basil sends a lantern? Gladly. A clean lens, a soft cloth, and now a steady light to polish by. Tell him the lens glows thanks tonight.",
		"done": "The spare lantern burns warm beside the lens each evening, the rota ticked in a careful hand, and the glass shines the steadier for it.",
		"material": "lantern_amber", "count": 2, "coins": 130,
	},
	"silas_rota_for_gallery": {
		"giver": "accord-silas", "target": "vault-rhea",
		"after": "silas_sheet_for_lens",
		"name": "A Copied Rota for the Gallery",
		"ask": "Emrys ticks his polishing rota kindly now, so here is the next kindness: ask Rhea in the Lantern Vault whether a copied sweeping rota would serve by the gallery lamps.",
		"remind": "Rhea sweeps the Vault gallery from the lamps inward. A copied rota sheet for the sweeping, if the gallery wall would welcome it.",
		"target_line": "Silas offers a rota? Gladly, wide margins and all. Sweep from the light inward, written down so nobody remembers it alone. Tell him thanks.",
		"done": "The rota hangs by the gallery lamps in warm light, each evening's sweeping ticked kindly, and the dust leaves by the lit road as always.",
		"material": "feather", "count": 3, "coins": 130,
	},
	"emrys_cloth_for_stair": {
		"giver": "annex-emrys", "target": "accord-juno",
		"after": "emrys_cloth_for_gallery",
		"name": "A Soft Cloth for the Stair Sign",
		"ask": "Rhea's gallery glass clears without a scratch now, so pass it on: ask Juno at the Silt Accord trade stair whether a spare lens cloth would serve for polishing the greeting sign.",
		"remind": "Juno greets travellers at the Accord stair. A soft lens cloth for the greeting sign, so arrivals read it kindly in the lamplight.",
		"target_line": "Emrys sends a cloth? Gladly. A greeting and a bench fix most things, and a readable sign fixes the rest. Tell him the stair lamp thanks him.",
		"done": "The greeting sign shines clear above the stair bench now, catching warm lantern glow, and no traveller arrives unsure where to rest.",
		"material": "wickthread", "count": 2, "coins": 135,
	},
	"rhea_pebble_for_margins": {
		"giver": "vault-rhea", "target": "annex-cleo",
		"after": "rhea_stone_for_stair",
		"name": "A Gallery Pebble for the Margins",
		"ask": "Juno's bench offers a warm seat now, so carry this onward: ask Cleo in the Mnemonic Annex whether a smooth gallery pebble would serve as a page weight for her margin work.",
		"remind": "Cleo annotates the Annex margins, smaller than the page. A smooth pebble as a page weight, warm from the gallery lamps, if it would serve.",
		"target_line": "Rhea's pebble for my pages? Gladly. A handrail for future readers, and a small warm weight to hold the road open. Tell her the margin lamp approves.",
		"done": "The pebble rests on Cleo's open page under warm lamplight, holding the margin notes kindly still for whoever reads there next.",
		"material": "mist", "count": 3, "coins": 135,
	},
	"juno_cushion_for_court": {
		"giver": "accord-juno", "target": "vault-amos",
		"after": "juno_note_for_margins",
		"name": "A Bench Cushion for the Court Keeper",
		"ask": "A traveller's thanks lives safely in Cleo's margins now, so one more: ask Amos in the Lantern Vault whether a spare bench cushion would serve the court lamp keeper on long evenings.",
		"remind": "Amos keeps the Vault court lamps, low and steady. A spare bench cushion for the long evenings, whenever your road crosses east to the court.",
		"target_line": "Juno sends a cushion? Then the court lamps get a keeper who sits warm and watches steady. Tell her whoever passes still sees their own feet.",
		"done": "The cushion rests by the court lamps in their low warm glow, and Amos keeps the evening watch a little more kindly for it.",
		"material": "lantern_amber", "count": 2, "coins": 140,
	},
	"cleo_cards_for_planters": {
		"giver": "annex-cleo", "target": "accord-petra",
		"after": "cleo_markers_for_court",
		"name": "Margin Cards for the Planters",
		"ask": "Amos finds each evening's lighting in a moment now, so pass the kindness on: ask Petra at the Silt Accord whether margin-note cards would serve as labels for the planter rows.",
		"remind": "Petra keeps the Accord planters, silt and ash and patience. Margin-note cards for the planter labels, if her rows would welcome them.",
		"target_line": "Cleo's cards for my planters? Gladly. What was planted, when, and a margin for what it teaches us. Tell her the planter lantern glows thanks.",
		"done": "Cards stand in the planter rows under warm lantern light, each green thing labelled kindly, earning its place twice as always.",
		"material": "feather", "count": 3, "coins": 140,
	},
	"amos_oil_for_shelf_lamp": {
		"giver": "vault-amos", "target": "annex-noor",
		"after": "amos_ash_for_planters",
		"name": "Court Lamp Oil for the Shelf Lamp",
		"ask": "Petra's planters stand taller for the ash now, so close the ring kindly: tell Noor in the Mnemonic Annex that a flask of court lamp oil is hers for the shelf lamp, low and steady.",
		"remind": "Noor tends the Annex shelf ends and their lamp. A flask of court lamp oil, trimmed low and steady, whenever you cross toward the Annex.",
		"target_line": "Amos sends oil for my shelf lamp? Gladly. Tired readers will find the row again by warm light. Tell him the shelf ends glow thanks tonight.",
		"done": "The shelf lamp burns low and steady over the row ends now, Petra's cutting green in its glow, and readers pause there a moment longer.",
		"material": "stew", "count": 1, "coins": 145,
	},
	# Third asks (wave 13): chain-gated on the giver's own second
	# errand, each carrying a kindness to a new cross-area pairing.
	"petra_cutting_for_lens": {
		"giver": "accord-petra", "target": "annex-emrys",
		"after": "petra_herbs_for_lanterns",
		"name": "A Cutting for the Lens Shelf",
		"ask": "Basil takes tea between the evening trimmings now, so pass the kindness on: ask Emrys in the Mnemonic Annex whether a small green cutting may sit by the lens shelf, earning its place twice in the lamplight.",
		"remind": "Emrys keeps the Annex lens. A small green cutting for the lens shelf, silt and patience included, whenever your road crosses toward the Annex.",
		"target_line": "Petra's cutting by my lens? Gladly. A clean lens, a soft cloth, a steady lantern, and now something green keeping us company. Tell her the lens glows thanks tonight.",
		"done": "The cutting greens beside the lens under Basil's spare lantern, rota ticked in a careful hand, and the glass shines the steadier for the company.",
		"material": "mist", "count": 3, "coins": 145,
	},
	"noor_ribbon_for_stair": {
		"giver": "annex-noor", "target": "accord-juno",
		"after": "noor_ribbon_for_copies",
		"name": "Shelf Ribbon for the Trade Stair",
		"ask": "Both ledgers keep their ribbons and their own pages now, so one more kindness: ask Juno at the Silt Accord trade stair whether shelf-mark ribbon would serve as a marker on the greeting bench, for travellers saving a seat.",
		"remind": "Juno greets travellers at the Accord stair. Shelf-mark ribbon for the greeting bench, if arrivals would welcome a saved seat in the lamplight.",
		"target_line": "Noor's ribbon for my bench? Gladly. A greeting and a bench fix most things, and a ribbon saying 'this seat is kept for you' fixes the rest. Tell her thanks.",
		"done": "Ribbons mark the greeting bench under the clear sign, catching warm lantern glow, and no traveller arrives unsure where to rest.",
		"material": "wickthread", "count": 2, "coins": 145,
	},
	"basil_lantern_for_margins": {
		"giver": "vault-basil", "target": "annex-cleo",
		"after": "basil_lantern_for_lens",
		"name": "A Trimmed Lantern for the Margins",
		"ask": "Emrys polishes by steady light now, so carry this onward: ask Cleo in the Mnemonic Annex whether a spare trimmed lantern would serve her margin work, beside Rhea's smooth gallery pebble.",
		"remind": "Cleo annotates the Annex margins, smaller than the page. A spare trimmed lantern for the margin desk, whenever you cross toward the Annex.",
		"target_line": "Basil sends a lantern for my margins? Gladly. A handrail for future readers, lit warm and steady. Tell him the margin lamp approves, pebble and all.",
		"done": "The spare lantern burns warm over Cleo's open page, holding the margin notes kindly still for whoever reads there next, late or early.",
		"material": "lantern_amber", "count": 2, "coins": 150,
	},
	"silas_rota_for_court": {
		"giver": "accord-silas", "target": "vault-amos",
		"after": "silas_rota_for_gallery",
		"name": "A Copied Rota for the Court Lamps",
		"ask": "Rhea's sweeping rota hangs by the gallery lamps now, so here is the next kindness: ask Amos in the Lantern Vault whether a copied rota would serve the court lamps, each evening's lighting ticked in both hands.",
		"remind": "Amos keeps the Vault court lamps, low and steady. A copied rota for the court lighting, page for page and smudges and all, if it would serve him.",
		"target_line": "Silas offers a rota for the court? Gladly. Low and steady, written down so nobody remembers it alone. Tell him whoever passes still sees their own feet.",
		"done": "The rota rests by Juno's cushion at the court lamps, each evening ticked kindly in the low warm glow, and the watch goes on a little more gently.",
		"material": "feather", "count": 3, "coins": 150,
	},
	"emrys_cloth_for_planters": {
		"giver": "annex-emrys", "target": "accord-petra",
		"after": "emrys_cloth_for_stair",
		"name": "A Soft Cloth for the Planter Labels",
		"ask": "Juno's greeting sign shines clear above the stair bench now, so pass it on: ask Petra at the Silt Accord whether a spare lens cloth would serve for wiping the planter label cards after watering.",
		"remind": "Petra keeps the Accord planters, silt and ash and patience. A soft lens cloth for the label cards, so the rows read kindly in the lamplight.",
		"target_line": "Emrys sends a cloth for my labels? Gladly. What was planted, when, and a margin for what it teaches us, kept readable. Tell him the planter lantern glows thanks.",
		"done": "The cloth hangs by the planter rows under warm lantern light, each green thing labelled kindly and earning its place twice as always.",
		"material": "wickthread", "count": 2, "coins": 155,
	},
	"rhea_pebble_for_shelves": {
		"giver": "vault-rhea", "target": "annex-noor",
		"after": "rhea_pebble_for_margins",
		"name": "A Gallery Pebble for the Shelf Ends",
		"ask": "Cleo's page rests under her pebble now, so carry this onward: ask Noor in the Mnemonic Annex whether a smooth gallery pebble would serve as a marker at the shelf ends, warm from the gallery lamps.",
		"remind": "Noor tends the Annex shelf ends and their lamp. A smooth gallery pebble as a row marker, if tired readers would welcome it in the lamplight.",
		"target_line": "Rhea's pebble for my shelf ends? Gladly. A tired reader finds the row again by touch and warm light. Tell her the shelf ends glow thanks tonight.",
		"done": "The pebble marks the row end under Amos's steady shelf oil, Petra's cutting green nearby, and readers pause there a moment longer in the warm glow.",
		"material": "mist", "count": 3, "coins": 155,
	},
	"juno_cushion_for_lanterns": {
		"giver": "accord-juno", "target": "vault-basil",
		"after": "juno_cushion_for_court",
		"name": "A Bench Cushion for the Lantern Tender",
		"ask": "Amos keeps the court watch warm and steady now, so one more: ask Basil in the Lantern Vault whether a spare bench cushion would serve between the evening trimmings, beside Petra's planter herbs.",
		"remind": "Basil tends the Vault lanterns. A spare bench cushion for the trimming bench, whenever your road crosses east to the Vault lamps.",
		"target_line": "Juno sends a cushion for my bench? Then trim the wick, mind the oil, sit warm with herb tea. Tell her the west lamp thanks the stair kindly.",
		"done": "The cushion rests by Basil's trimmed lanterns, herbs steaming nearby, and the west lamp burns steady and warm for whoever arrives late through the Vault.",
		"material": "lantern_amber", "count": 2, "coins": 160,
	},
	"cleo_cards_for_copies": {
		"giver": "annex-cleo", "target": "accord-silas",
		"after": "cleo_cards_for_planters",
		"name": "Margin Cards for the Ledger Copies",
		"ask": "Petra's planter rows wear their cards kindly now, so pass the kindness on: ask Silas at the Silt Accord whether margin-note cards would serve beside both ledger copies, smaller than the page and honest.",
		"remind": "Silas copies the ledgers at the Accord. Margin-note cards beside both copies, if his desk would welcome a handrail for future readers.",
		"target_line": "Cleo's cards for my copies? Gladly. Each ledger keeps its place, ribbons and all, and the cards say only what the page already says, smaller. Tell her thanks.",
		"done": "Cards rest beside both ledgers under warm desk light, each copy open at its own page, and Silas copies on past the hour he meant to stop.",
		"material": "feather", "count": 3, "coins": 160,
	},
	"amos_oil_for_margin_lamp": {
		"giver": "vault-amos", "target": "annex-cleo",
		"after": "amos_oil_for_shelf_lamp",
		"name": "Court Lamp Oil for the Margin Lamp",
		"ask": "Noor's shelf lamp burns low and steady now, so close the ring kindly: tell Cleo in the Mnemonic Annex that a flask of court lamp oil is hers for Basil's margin lantern, trimmed low and steady.",
		"remind": "Cleo annotates the Annex margins and their lamp. A flask of court lamp oil, low and steady, whenever you cross toward the Annex desks.",
		"target_line": "Amos sends oil for my margin lamp? Gladly. Future readers get a handrail and a warm light to read it by. Tell him the margins glow thanks tonight.",
		"done": "The margin lamp burns low and steady over the open page, pebble holding it kindly still, and readers pause there a moment longer in the warm light.",
		"material": "stew", "count": 1, "coins": 165,
	},
	"petra_cutting_for_gallery": {
		"giver": "accord-petra", "target": "vault-rhea",
		"after": "petra_cutting_for_lens",
		"name": "A Cutting for the Gallery",
		"ask": "Emrys's lens has its cutting, so one green kindness more: ask Rhea whether a planter cutting would like the gallery lamps, silt and ash and patience in that order.",
		"remind": "Rhea sweeps the Vault gallery from the lamps inward. A planter cutting for the gallery, if it would thrive there.",
		"target_line": "Petra's cutting by my gallery lamps? Gladly — stone remembers feet, and now something green will remember the light too. Tell her the gallery thanks the planters.",
		"done": "The cutting settles under the gallery lamps, green against the stone. Petra watered the planters at dusk, anything green down here earning its place twice, lamplit.",
		"material": "mist", "count": 3, "coins": 170,
	},
	"noor_ribbon_for_planters": {
		"giver": "annex-noor", "target": "accord-petra",
		"after": "noor_ribbon_for_stair",
		"name": "A Shelf Ribbon for the Planters",
		"ask": "Juno's stair has its ribbon, so one marker more: ask Petra whether shelf ribbons would mark the planter rows, so a tired gardener can find the row again.",
		"remind": "Petra keeps the Accord planters. Shelf ribbons for the planter rows, if they would serve.",
		"target_line": "Noor marks my planter rows? Gladly — silt, ash, patience, and now a ribbon to find them by. Tell her the planter lamp thanks the shelf ends.",
		"done": "The ribbons mark each planter row in soft lamplight. Noor marked the shelf ends for the night readers and left the shelves to their own counsel.",
		"material": "wickthread", "count": 3, "coins": 165,
	},
	"basil_lantern_for_shelf_ends": {
		"giver": "vault-basil", "target": "annex-noor",
		"after": "basil_lantern_for_margins",
		"name": "A Lantern for the Shelf Ends",
		"ask": "Cleo's margins have their lantern, so one lamp more: ask Noor whether a trimmed lantern at the shelf ends would help tired readers find their row again.",
		"remind": "Noor tends the Annex shelf ends. A trimmed lantern for the rows, if it would serve.",
		"target_line": "Basil's lantern at my shelf ends? Gladly — a tired reader finds the row, and the shelves keep their counsel in warm light. Tell him the Annex thanks the Vault.",
		"done": "The lantern burns steady at the shelf ends. Basil trimmed the wick, minded the oil, and let the lantern do the rest itself, all evening.",
		"material": "lantern_amber", "count": 2, "coins": 169,
	},
	"silas_copy_for_margins": {
		"giver": "accord-silas", "target": "annex-cleo",
		"after": "silas_rota_for_court",
		"name": "A Fair Copy for the Margins",
		"ask": "Amos's court has its rota, so one copy more: ask Cleo whether a fair copy of the margin notes would serve, smudges and all, a handrail and not a new road.",
		"remind": "Cleo annotates the Annex margins. A fair copy of the margin notes, if it would serve.",
		"target_line": "Silas copies my margins, smudges included? Gladly — future readers deserve the handrail exactly as it was built. Tell him the margin lamp thanks the copy desk.",
		"done": "The fair copy rests beside the original, warts and all. Silas copied both ledgers page for page by lamplight and changed nothing.",
		"material": "wickthread", "count": 2, "coins": 166,
	},
	"emrys_cloth_for_court_lamps": {
		"giver": "annex-emrys", "target": "vault-amos",
		"after": "emrys_cloth_for_planters",
		"name": "A Soft Cloth for the Court Lamps",
		"ask": "Petra's planters have their cloth, so one cloth more: ask Amos whether a lens-soft cloth would polish the court lamps kindly, every evening, low and steady.",
		"remind": "Amos keeps the Vault court lamps. A soft cloth for polishing them, if it would serve.",
		"target_line": "Emrys's cloth for my court lamps? Gladly — neither flaring nor sulking, and now polished besides. Tell him whoever passes will see their own feet in warm light.",
		"done": "The court lamps shine soft and steady under Emrys's cloth. Amos left them burning low for whoever passes through on the way home.",
		"material": "lantern_amber", "count": 2, "coins": 167,
	},
	"rhea_sweepings_for_copies": {
		"giver": "vault-rhea", "target": "accord-silas",
		"after": "rhea_pebble_for_shelves",
		"name": "A Swept Path for the Copy Desk",
		"ask": "Noor's shelves have their pebble, so one kindness back: tell Silas the gallery path to the copy desk is swept from the lamps inward, so copies travel by the lit road.",
		"remind": "Silas copies the Accord ledgers page for page. Word that the gallery path is swept and lit for carrying copies.",
		"target_line": "Rhea sweeps my carrying path? Then both ledgers travel by lamplight, smudges safe. Tell her the copy desk thanks the gallery.",
		"done": "The swept path runs lamp to lamp between gallery and desk. Rhea tidied the stone's memory of feet and left the last lamp lit for late carriers.",
		"material": "mist", "count": 2, "coins": 164,
	},
	"juno_greeting_for_lens": {
		"giver": "accord-juno", "target": "annex-emrys",
		"after": "juno_cushion_for_lanterns",
		"name": "A Bench Greeting for the Lens Keeper",
		"ask": "Basil's lanterns have their cushion, so one greeting more: ask Emrys whether a stair bench cushion would serve the lens keeper's evening rest, out of breath and unsure no longer.",
		"remind": "Emrys keeps the Annex lens, cloth in hand each evening. A bench cushion for the evening rest, if it would serve.",
		"target_line": "Juno sends a cushion for my rest? Gladly — a clean lens, a soft cloth, and now a soft seat. Tell her the lens lamp thanks the stair.",
		"done": "The cushion rests by the lens, warm from the evening lamp. Juno greeted the last arrival at the stair with a bench and a smile, lamplit.",
		"material": "feather", "count": 2, "coins": 165,
	},
	"cleo_cards_for_lanterns": {
		"giver": "annex-cleo", "target": "vault-basil",
		"after": "cleo_cards_for_copies",
		"name": "Margin Cards for the Lantern Tender",
		"ask": "Silas's copies have their cards, so one set more: ask Basil whether margin cards by each lantern would help, writing only what the flame already says, smaller.",
		"remind": "Basil tends the Vault lanterns, wick and oil. Margin cards by the lanterns, if they would serve.",
		"target_line": "Cleo's cards by my lanterns? Gladly — trim the wick, mind the oil, and read the small kind notes. Tell her the Vault is brighter for them.",
		"done": "The cards sit by each lantern in Cleo's small careful hand. Basil lit them one by one at dusk, and the Vault glowed warm end to end.",
		"material": "lantern_amber", "count": 2, "coins": 168,
	},
	"amos_oil_for_stair_lamp": {
		"giver": "vault-amos", "target": "accord-juno",
		"after": "amos_oil_for_margin_lamp",
		"name": "Court Oil for the Stair Lamp",
		"ask": "Cleo's margin lamp has its oil, so one flask more: ask Juno whether court-lamp oil would keep the stair lamp low and steady for arrivals finding their feet.",
		"remind": "Juno greets arrivals at the Accord trade stair. Court-lamp oil for the stair lamp, if it would serve.",
		"target_line": "Amos sends oil for my stair lamp? Gladly — everyone arrives a little unsure, and a steady lamp fixes most of it. Tell him the stair thanks the court.",
		"done": "The stair lamp burns low and steady over the bench. Amos left the court lamps lit behind him and walked home by their light.",
		"material": "lantern_amber", "count": 2, "coins": 169,
	},
	"petra_onward_cleo_fifth": {
		"giver": "accord-petra", "target": "annex-cleo",
		"after": "petra_cutting_for_gallery",
		"name": "Planter Silt for Cleo, Passed Onward",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Cleo at the Annex margins: a scoop of planter silt and ash is theirs, with thanks and no hurry attached.",
		"remind": "Cleo keeps the Annex margins. A scoop of planter silt and ash for them, whenever your road passes kindly.",
		"target_line": "Petra's gift, carried onward? Gladly. Tell Petra the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "The gift rests at the Annex margins in warm lamplight, received like it was always expected. Petra left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 174,
	},
	"silas_onward_noor_fifth": {
		"giver": "accord-silas", "target": "annex-noor",
		"after": "silas_copy_for_margins",
		"name": "Copied Ledger Page for Noor, Passed Onward",
		"ask": "One more kindness, to a door I have not sent you to before: ask Noor at the Annex shelf ends whether a page copied smudge for smudge would serve, from my hands to theirs by way of yours.",
		"remind": "Noor at the Annex shelf ends. Ask whether a page copied smudge for smudge would serve, whenever you pass.",
		"target_line": "From Silas, by your carrying? Then yes, gladly. Tell Silas thanks travels back the same road it came.",
		"done": "It serves, and then some: the Annex shelf ends looks kinder for it in the evening light, and Silas chalked the kindness done without keeping score.",
		"material": "feather", "count": 3, "coins": 175,
	},
	"juno_onward_rhea_fifth": {
		"giver": "accord-juno", "target": "vault-rhea",
		"after": "juno_greeting_for_lens",
		"name": "Stair Greeting for Rhea, Passed Onward",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Rhea, who keeps the Vault gallery, that a stair-side greeting and a dry bench waits for them whenever the road is kind.",
		"remind": "Rhea keeps the Vault gallery. Word that a stair-side greeting and a dry bench waits, no hurry on it.",
		"target_line": "Juno thought of us? Then the day improves. Tell Juno the thanks here are warm and the bench is dry.",
		"done": "Word delivered and gift received at the Vault gallery, both readings of the day kept side by side. Juno put the warm kettle on for whoever arrives next.",
		"material": "mist", "count": 2, "coins": 176,
	},
	"noor_onward_amos_fifth": {
		"giver": "annex-noor", "target": "vault-amos",
		"after": "noor_ribbon_for_planters",
		"name": "Shelf Mark for Amos, Passed Onward",
		"ask": "Pass this onward for me: a shelf-end mark for tired readers, for Amos at the court lamps. A kindness received is only finished when it is moving again.",
		"remind": "Amos at the court lamps. A shelf-end mark for tired readers, passed onward whenever your road bends there.",
		"target_line": "Passed onward from Noor? That is the best kind. Tell Noor it landed soft and the lamp here answers theirs.",
		"done": "The kindness landed soft at the court lamps and is already being talked of as something to pass on. Noor smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 177,
	},
	"emrys_onward_basil_fifth": {
		"giver": "annex-emrys", "target": "vault-basil",
		"after": "emrys_cloth_for_court_lamps",
		"name": "Lens Cloth for Basil, Passed Onward",
		"ask": "A new pairing, then, and a glad one: carry a soft lens cloth, evening-clean to Basil at the Vault lanterns, and tell them it comes with the whole road's thanks behind it.",
		"remind": "Basil keeps the Vault lanterns. A soft lens cloth, evening-clean for them, with the road's thanks.",
		"target_line": "For us, from Emrys? Gladly, and tell Emrys the thanks go back with interest paid in lamplight.",
		"done": "Received with interest at the Vault lanterns: thanks, lamplight, and a promise to pass the next kindness on. Emrys counts that a fair trade.",
		"material": "bark", "count": 2, "coins": 178,
	},
	"cleo_onward_juno_fifth": {
		"giver": "annex-cleo", "target": "accord-juno",
		"after": "cleo_cards_for_lanterns",
		"name": "Margin Note for Juno, Passed Onward",
		"ask": "Do not let the kindness cool at my threshold. Ask Juno at the trade stair bench to accept a margin note, smaller and kind, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Juno at the trade stair bench. Neighbour to neighbour: a margin note, smaller and kind, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Cleo? Accepted with both hands. Tell Cleo our door answers theirs, always.",
		"done": "Accepted with both hands at the trade stair bench, door answering door down the road. Cleo left the threshold lamp lit for the next arrival.",
		"material": "stew", "count": 1, "coins": 179,
	},
	"basil_onward_petra_fifth": {
		"giver": "vault-basil", "target": "accord-petra",
		"after": "basil_lantern_for_shelf_ends",
		"name": "Trimmed Wick for Petra, Passed Onward",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Petra at the Accord planters: a trimmed wick and a measure of oil is theirs, with thanks and no hurry attached.",
		"remind": "Petra keeps the Accord planters. A trimmed wick and a measure of oil for them, whenever your road passes kindly.",
		"target_line": "Basil's gift, carried onward? Gladly. Tell Basil the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "The gift rests at the Accord planters in warm lamplight, received like it was always expected. Basil left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 180,
	},
	"rhea_onward_emrys_fifth": {
		"giver": "vault-rhea", "target": "annex-emrys",
		"after": "rhea_sweepings_for_copies",
		"name": "Swept Path for Emrys, Passed Onward",
		"ask": "One more kindness, to a door I have not sent you to before: ask Emrys at the Annex lens whether a swept path from the lamps inward would serve, from my hands to theirs by way of yours.",
		"remind": "Emrys at the Annex lens. Ask whether a swept path from the lamps inward would serve, whenever you pass.",
		"target_line": "From Rhea, by your carrying? Then yes, gladly. Tell Rhea thanks travels back the same road it came.",
		"done": "It serves, and then some: the Annex lens looks kinder for it in the evening light, and Rhea chalked the kindness done without keeping score.",
		"material": "feather", "count": 3, "coins": 181,
	},
	"amos_onward_silas_fifth": {
		"giver": "vault-amos", "target": "accord-silas",
		"after": "amos_oil_for_stair_lamp",
		"name": "Court-Lamp Flame for Silas, Passed Onward",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Silas, who keeps the paired ledgers, that a low steady court-lamp flame waits for them whenever the road is kind.",
		"remind": "Silas keeps the paired ledgers. Word that a low steady court-lamp flame waits, no hurry on it.",
		"target_line": "Amos thought of us? Then the day improves. Tell Amos the thanks here are warm and the bench is dry.",
		"done": "Word delivered and gift received at the paired ledgers, both readings of the day kept side by side. Amos put the warm kettle on for whoever arrives next.",
		"material": "mist", "count": 2, "coins": 182,
	},
	"petra_onward_silas_sixth": {
		"giver": "accord-petra", "target": "accord-silas",
		"after": "petra_onward_cleo_fifth",
		"name": "Planter Herbs for Silas, Sixth Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Silas, who keeps the paired ledgers, that a bundle of planter herbs waits for them whenever the road is kind.",
		"remind": "Silas keeps the paired ledgers. Word that a bundle of planter herbs waits, no hurry on it.",
		"target_line": "Passed onward from Petra? That is the best kind. Tell Petra it landed soft and the lamp here answers theirs.",
		"done": "Word delivered and gift received at the paired ledgers, both readings of the day kept side by side. Petra put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "mist", "count": 2, "coins": 200,
	},
	"noor_onward_emrys_sixth": {
		"giver": "annex-noor", "target": "annex-emrys",
		"after": "noor_onward_amos_fifth",
		"name": "Shelf End for Emrys, Sixth Ask",
		"ask": "Pass this onward for me: a bookend for the shelf ends, for Emrys at the Annex lens. A kindness received is only finished when it is moving again.",
		"remind": "Emrys at the Annex lens. A bookend for the shelf ends, passed onward whenever your road bends there.",
		"target_line": "For us, from Noor? Gladly, and tell Noor the thanks go back with interest paid in lamplight.",
		"done": "The kindness landed soft at the Annex lens and is already being talked of as something to pass on. Noor smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 201,
	},
	"basil_onward_rhea_sixth": {
		"giver": "vault-basil", "target": "vault-rhea",
		"after": "basil_onward_petra_fifth",
		"name": "Gallery Bench for Rhea, Sixth Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask Rhea at the Vault gallery to accept a cushion for the gallery bench, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Rhea at the Vault gallery. Neighbour to neighbour: a cushion for the gallery bench, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Basil? Accepted with both hands. Tell Basil our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the Vault gallery, door answering door down the road. Basil left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 202,
	},
	"silas_onward_juno_sixth": {
		"giver": "accord-silas", "target": "accord-juno",
		"after": "silas_onward_noor_fifth",
		"name": "Trade Stair for Juno, Sixth Ask",
		"ask": "Kindness has been passed to me often enough; now it goes onward. Carry word to Juno at the trade stair bench: a swept step on the trade stair is theirs, with thanks and no hurry attached.",
		"remind": "Juno keeps the trade stair bench. A swept step on the trade stair for them, whenever your road passes kindly.",
		"target_line": "Silas's gift, carried onward? Gladly. Tell Silas the lamp here glows thanks, and the kettle is already thinking about it.",
		"done": "Received with interest at the trade stair bench: thanks, lamplight, and a promise to pass the next kindness on. Silas counts that a fair trade.",
		"material": "stew", "count": 1, "coins": 203,
	},
	"emrys_onward_cleo_sixth": {
		"giver": "annex-emrys", "target": "annex-cleo",
		"after": "emrys_onward_basil_fifth",
		"name": "Lens Cloth for Cleo, Sixth Ask",
		"ask": "One more kindness, then, and a glad one: carry a soft cloth for the lens to Cleo at the Annex margins, and tell them it comes with thanks and no hurry attached.",
		"remind": "Cleo at the Annex margins. A soft cloth for the lens for them, whenever your road passes kindly.",
		"target_line": "From Emrys, by your carrying? Then yes, gladly. Tell Emrys thanks travels back the same road it came, and the lamp here is lit for the walk home.",
		"done": "It rests at the Annex margins in warm lamplight, received like it was always expected. Emrys left a lamp burning for the road home.",
		"material": "wickthread", "count": 2, "coins": 204,
	},
	"rhea_onward_amos_sixth": {
		"giver": "vault-rhea", "target": "vault-amos",
		"after": "rhea_onward_emrys_fifth",
		"name": "Lantern Glass for Amos, Sixth Ask",
		"ask": "One more door I have not sent you to: ask Amos at the court lamps whether a clean lantern glass, wrapped soft would serve, from my hands to theirs by way of yours.",
		"remind": "Amos at the court lamps. Ask whether a clean lantern glass, wrapped soft would serve, whenever you pass.",
		"target_line": "Rhea thought of us? Then the day improves. Tell Rhea the thanks here are warm, the bench is dry, and the kettle is on.",
		"done": "It serves, and then some: the court lamps looks kinder for it in the evening light, and Rhea chalked the kindness done without keeping score, under a steady lamp.",
		"material": "feather", "count": 3, "coins": 205,
	},
	"juno_onward_petra_sixth": {
		"giver": "accord-juno", "target": "accord-petra",
		"after": "juno_onward_rhea_fifth",
		"name": "Ledger Copy for Petra, Sixth Ask",
		"ask": "The chain of small kindnesses should not stop at my door. Tell Petra, who keeps the Accord planters, that a fair ledger copy, both readings kept waits for them whenever the road is kind.",
		"remind": "Petra keeps the Accord planters. Word that a fair ledger copy, both readings kept waits, no hurry on it.",
		"target_line": "Passed onward from Juno? That is the best kind. Tell Juno it landed soft and the lamp here answers theirs.",
		"done": "Word delivered and gift received at the Accord planters, both readings of the day kept side by side. Juno put the warm kettle on for whoever arrives next, by lamplight.",
		"material": "mist", "count": 2, "coins": 206,
	},
	"cleo_onward_noor_sixth": {
		"giver": "annex-cleo", "target": "annex-noor",
		"after": "cleo_onward_juno_fifth",
		"name": "Margin Note for Noor, Sixth Ask",
		"ask": "Pass this onward for me: a margin note with room to disagree, for Noor at the Annex shelf ends. A kindness received is only finished when it is moving again.",
		"remind": "Noor at the Annex shelf ends. A margin note with room to disagree, passed onward whenever your road bends there.",
		"target_line": "For us, from Cleo? Gladly, and tell Cleo the thanks go back with interest paid in lamplight.",
		"done": "The kindness landed soft at the Annex shelf ends and is already being talked of as something to pass on. Cleo smiled and left the light on.",
		"material": "lantern_amber", "count": 3, "coins": 207,
	},
	"amos_onward_basil_sixth": {
		"giver": "vault-amos", "target": "vault-basil",
		"after": "amos_onward_silas_fifth",
		"name": "Court Lamp for Basil, Sixth Ask",
		"ask": "Do not let the kindness cool at my threshold. Ask Basil at the Vault lanterns to accept oil for the court lamps, neighbour to neighbour, the way these roads were meant to work.",
		"remind": "Basil at the Vault lanterns. Neighbour to neighbour: oil for the court lamps, whenever you pass.",
		"target_line": "Neighbour to neighbour, from Amos? Accepted with both hands. Tell Amos our door answers theirs, always, and a lantern hangs beside it.",
		"done": "Accepted with both hands at the Vault lanterns, door answering door down the road. Amos left the threshold lamp lit for the next arrival.",
		"material": "bark", "count": 2, "coins": 208,
	},
	"petra_onward_juno_seventh": {
		"giver": "accord-petra", "target": "accord-juno",
		"after": "petra_onward_silas_sixth",
		"name": "A Planter for Juno, Seventh Ask",
		"ask": "Pass one along the Accord: tell Juno a planter of green things waits for the trade-stair bench, silt, ash and patience in that order, so arrivals rest beside something growing.",
		"remind": "Juno greets everyone at the Accord trade stair. A planter for the stair bench, whenever you pass.",
		"target_line": "Petra's planter for my bench? Then arrivals rest green-side. Tell Petra the stair lamp will keep the leaves warm company.",
		"done": "The planter sits by the trade-stair bench, leaves catching the warm lamplight, and tired arrivals rest a little longer beside it.",
		"material": "mist", "count": 3, "coins": 220,
	},
	"noor_onward_cleo_seventh": {
		"giver": "annex-noor", "target": "annex-cleo",
		"after": "noor_onward_emrys_sixth",
		"name": "Shelf Marks for Cleo, Seventh Ask",
		"ask": "One Annex neighbour remains on my rounds: ask Cleo whether shelf-end marks in the margin hand would serve the annotated rows, so a tired reader finds the place again. The shelves keep their counsel; the marks just help.",
		"remind": "Cleo annotates the Annex margins. Shelf-end marks in the margin hand, whenever you pass.",
		"target_line": "Noor wants my hand on the shelf marks? Gladly — a handrail at the row's end. Tell Noor the margin lamp approves.",
		"done": "The annotated rows wear their small marks now, catching the lamplight, and tired readers find their place warm and unhurried.",
		"material": "lantern_amber", "count": 3, "coins": 221,
	},
	"basil_onward_amos_seventh": {
		"giver": "vault-basil", "target": "vault-amos",
		"after": "basil_onward_rhea_sixth",
		"name": "Trimmed Wicks for Amos, Seventh Ask",
		"ask": "One lamp-keeper to another: tell Amos the court lamp wicks are trimmed even this week, so they burn low and steady, neither flaring nor sulking. The Vault is dark enough without our help.",
		"remind": "Amos keeps the Vault court lamps. Even-trimmed wicks for the court, whenever your road bends there.",
		"target_line": "Basil trimmed my wicks even? Then the court burns steady all week. Tell Basil the court lamps answer his lanterns, light for light.",
		"done": "The court lamps burn low and even in the warm dark, every passer-by seeing their own feet, just as Amos likes it.",
		"material": "bark", "count": 3, "coins": 222,
	},
	"silas_onward_petra_seventh": {
		"giver": "accord-silas", "target": "accord-petra",
		"after": "silas_onward_juno_sixth",
		"name": "A Planting Ledger for Petra, Seventh Ask",
		"ask": "Pass one back along the Accord: tell Petra I copied the planting ledger page for page, smudges and all, so the planters keep their history even if a page wanders. A copy should look like its parent.",
		"remind": "Petra keeps the Accord planters. A faithful copy of the planting ledger, whenever you pass.",
		"target_line": "Silas copied my planting ledger, smudges included? Then nothing green is forgotten. Tell Silas the planter lamp thanks the copies desk.",
		"done": "The copied ledger rests by the planters under the warm lamp, every smudge preserved, and the green things keep their history.",
		"material": "stew", "count": 2, "coins": 223,
	},
	"emrys_onward_noor_seventh": {
		"giver": "annex-emrys", "target": "annex-noor",
		"after": "emrys_onward_cleo_sixth",
		"name": "A Polished Lens for Noor, Seventh Ask",
		"ask": "One shelf neighbour remains on my rounds: tell Noor a small lens, cleaned and cloth-wrapped, waits for the shelf ends, for reading the faintest marks. What it is for, it need not say; helping is enough.",
		"remind": "Noor tends the Annex shelf ends. A cleaned lens for the faintest marks, whenever you pass.",
		"target_line": "Emrys polished a lens for my shelf ends? Then no mark is too faint to find. Tell Emrys the shelf lamp will shine through it kindly.",
		"done": "The lens rests cloth-wrapped at the shelf end, catching the lamplight, and the faintest marks read clear for tired eyes.",
		"material": "wickthread", "count": 3, "coins": 224,
	},
	"rhea_onward_basil_seventh": {
		"giver": "vault-rhea", "target": "vault-basil",
		"after": "rhea_onward_amos_sixth",
		"name": "A Swept Path for Basil, Seventh Ask",
		"ask": "Carry one within the Vault: tell Basil the path to the lantern stores is swept from the lamps inward, dust gone by the lit road, so oil and wicks travel clean. Stone remembers feet; I tidy the memory.",
		"remind": "Basil tends the Vault lanterns. A swept path to the lantern stores, whenever your road bends there.",
		"target_line": "Rhea swept my stores path? Then the oil travels clean. Tell Rhea the lanterns will burn brighter for the tidy road.",
		"done": "The stores path lies clean in the lamplight, wicks and oil carried through without a speck, and the Vault glows the steadier for it.",
		"material": "feather", "count": 3, "coins": 225,
	},
	"juno_onward_silas_seventh": {
		"giver": "accord-juno", "target": "accord-silas",
		"after": "juno_onward_petra_sixth",
		"name": "A Bench Note for Silas, Seventh Ask",
		"ask": "Pass one along the Accord: tell Silas the stair bench now keeps a note of who arrived asking for the copies desk, so nobody waits ungreeted. A greeting and a bench fix most things; a note fixes the rest.",
		"remind": "Silas copies both ledgers at the Accord. A bench note of arrivals seeking the copies desk, whenever you pass.",
		"target_line": "Juno notes my visitors at the stair? Then nobody waits ungreeted. Tell Juno the copies desk lamp is lit for every name on the note.",
		"done": "The bench note fills with names in the warm stair light, and every arrival finds the copies desk expected and welcoming.",
		"material": "mist", "count": 3, "coins": 226,
	},
	"cleo_onward_rhea_seventh": {
		"giver": "annex-cleo", "target": "vault-rhea",
		"after": "cleo_onward_noor_sixth",
		"name": "A Margin Handrail for Rhea, Seventh Ask",
		"ask": "Carry one to the Vault: tell Rhea I annotated the gallery sweeping order in the margin, smaller, only what the page already says. Future sweepers deserve a handrail, not a new road.",
		"remind": "Rhea sweeps the Vault gallery from the lamps inward. A margin handrail on the sweeping order, whenever you pass.",
		"target_line": "Cleo annotated my sweeping order? Then the next sweeper inherits the tidy road. Tell Cleo the gallery lamp glows warmer for it.",
		"done": "The margin note sits small and kind beside the sweeping order, readable in the warm lamplight, guiding brooms not yet arrived.",
		"material": "lantern_amber", "count": 3, "coins": 227,
	},
	"amos_onward_emrys_seventh": {
		"giver": "vault-amos", "target": "annex-emrys",
		"after": "amos_onward_basil_sixth",
		"name": "A Court Lamp for Emrys, Seventh Ask",
		"ask": "Carry one to the Annex: tell Emrys a small court lamp, burning low and steady, waits for the lens shelf, so evening polishing is never asked to work in the dim. Whoever passes deserves to see the cloth.",
		"remind": "Emrys keeps the Annex lens, cleaned every evening. A low, steady court lamp for the lens shelf, whenever your road bends there.",
		"target_line": "Amos sent a court lamp for my shelf? Then the lens gets its good light. Tell Amos every polishing will remember it.",
		"done": "The court lamp burns low and steady over the lens shelf, the clean lens bright in the warm glow, cloth folded beside it.",
		"material": "bark", "count": 3, "coins": 228,
	},
	"petra_onward_amos_eighth": {
		"giver": "accord-petra", "target": "vault-amos",
		"after": "petra_onward_juno_seventh",
		"name": "A Planter for Amos, Eighth Ask",
		"ask": "Carry one to the Vault, the last neighbour on my rounds: tell Amos a small planter of green things waits for the court lamps, silt, ash and patience in that order, so whoever passes rests beside something growing.",
		"remind": "Amos keeps the court lamps low and steady. A planter for the court, whenever your road bends to the Vault.",
		"target_line": "Petra sent a planter for the court? Then the lamps will have company. Tell Petra green things are welcome by my light.",
		"done": "The planter sits by the court lamps, green in the low steady light, silt, ash and patience already at work.",
		"material": "mist", "count": 3, "coins": 240,
	},
	"noor_onward_rhea_eighth": {
		"giver": "annex-noor", "target": "vault-rhea",
		"after": "noor_onward_cleo_seventh",
		"name": "Shelf Marks for Rhea, Eighth Ask",
		"ask": "Carry one to the Vault, the last neighbour on my rounds: ask Rhea whether shelf-end marks by the gallery stores would help, so a tired sweeper finds the brooms and cloths again without searching.",
		"remind": "Rhea sweeps the gallery from the lamps inward. Shelf marks for the stores, whenever your road bends there.",
		"target_line": "Noor marked the store shelves for me? Then nothing hides from a tired sweeper. Tell Noor the gallery thanks her.",
		"done": "The gallery store shelves carry clear end marks, and every broom and cloth is easy to find again in the warm gallery light.",
		"material": "lantern_amber", "count": 3, "coins": 241,
	},
	"basil_onward_juno_eighth": {
		"giver": "vault-basil", "target": "accord-juno",
		"after": "basil_onward_amos_seventh",
		"name": "A Trimmed Lamp for Juno, Eighth Ask",
		"ask": "Carry one to the Accord, the last neighbour on my rounds: tell Juno a small lamp with a trimmed wick waits for the trade-stair bench, so late arrivals are greeted by a steady light as well as a kind word.",
		"remind": "Juno greets everyone at the trade stair. A trimmed lamp for the bench, whenever your road bends there.",
		"target_line": "Basil sent a lamp for the bench? Then no arrival waits in the dim. Tell Basil the stair thanks him.",
		"done": "The trimmed lamp burns steady by the trade-stair bench, and every arrival is greeted in warm light.",
		"material": "bark", "count": 3, "coins": 242,
	},
	"silas_onward_basil_eighth": {
		"giver": "accord-silas", "target": "vault-basil",
		"after": "silas_onward_petra_seventh",
		"name": "A Lamp Ledger for Basil, Eighth Ask",
		"ask": "Carry one to the Vault, the last neighbour on my rounds: tell Basil I copied a lamp ledger page for page, wicks and oil in neat rows, so the lanterns keep their history even if a page is lost.",
		"remind": "Basil trims the wicks and minds the oil. A copied lamp ledger, whenever your road bends to the Vault.",
		"target_line": "Silas copied a ledger for my lamps, smudges and all? Then their history is safe twice over. Tell Silas I am grateful.",
		"done": "The copied lamp ledger rests by the lantern stores, wicks and oil recorded page for page.",
		"material": "stew", "count": 2, "coins": 243,
	},
	"emrys_onward_silas_eighth": {
		"giver": "annex-emrys", "target": "accord-silas",
		"after": "emrys_onward_noor_seventh",
		"name": "A Polished Lens for Silas, Eighth Ask",
		"ask": "Carry one to the Accord, the last neighbour on my rounds: tell Silas a small lens, cleaned and cloth-wrapped, waits for the copies desk, so the faintest smudge can be copied faithfully and never guessed at.",
		"remind": "Silas copies both ledgers and changes nothing. A polished lens for the desk, whenever your road bends there.",
		"target_line": "Emrys sent a lens for my desk? Then even the faintest smudge will be copied true. Tell Emrys the ledgers thank him.",
		"done": "The polished lens rests cloth-wrapped by the copies desk, ready for the faintest marks under the steady desk lamp.",
		"material": "wickthread", "count": 3, "coins": 244,
	},
	"rhea_onward_petra_eighth": {
		"giver": "vault-rhea", "target": "accord-petra",
		"after": "rhea_onward_basil_seventh",
		"name": "A Swept Path for Petra, Eighth Ask",
		"ask": "Carry one to the Accord, the last neighbour on my rounds: tell Petra the path to the planters is swept clean from the lamps inward, so silt and ash travel without spilling and green things are reached by a tidy road.",
		"remind": "Petra keeps the planters with silt, ash and patience. A swept path to them, whenever your road bends there.",
		"target_line": "Rhea swept the planter path for me? Then nothing spills on the way to growing things. Tell Rhea the planters thank her.",
		"done": "The path to the planters is swept clean, and silt and ash travel the tidy road without spilling, lamplight all the way.",
		"material": "feather", "count": 3, "coins": 245,
	},
	"juno_onward_noor_eighth": {
		"giver": "accord-juno", "target": "annex-noor",
		"after": "juno_onward_silas_seventh",
		"name": "A Bench Note for Noor, Eighth Ask",
		"ask": "Carry one to the Annex, the last neighbour on my rounds: tell Noor the stair bench note now names the shelf ends too, so a tired reader arriving at the Accord is pointed kindly to the right row.",
		"remind": "Noor marks the shelf ends for tired readers. A bench note naming them, whenever your road bends to the Annex.",
		"target_line": "Juno put my shelf ends in the bench note? Then tired readers are guided from the stair itself. Tell Juno I am grateful.",
		"done": "The bench note names the shelf ends, and tired readers are pointed kindly to the right row by the warm stair lamp.",
		"material": "mist", "count": 3, "coins": 246,
	},
	"cleo_onward_emrys_eighth": {
		"giver": "annex-cleo", "target": "annex-emrys",
		"after": "cleo_onward_rhea_seventh",
		"name": "A Margin Note for Emrys, Eighth Ask",
		"ask": "One Annex neighbour remains on my rounds: tell Emrys I annotated the lens-cleaning order in the margin, smaller, only what the page already says, so evening polishing has a handrail and never a new road.",
		"remind": "Emrys cleans the lens every evening. A margin note for the polishing order, whenever your road bends there.",
		"target_line": "Cleo annotated my polishing order, smaller and true? Then the lens gets its handrail. Tell Cleo I thank her.",
		"done": "The margin note rests by the lens shelf, the polishing order written smaller, exactly as the page already said, in the evening lamplight.",
		"material": "lantern_amber", "count": 3, "coins": 247,
	},
	"amos_onward_rhea_eighth": {
		"giver": "vault-amos", "target": "vault-rhea",
		"after": "amos_onward_emrys_seventh",
		"name": "A Court Lamp for Rhea, Eighth Ask",
		"ask": "One lamp-keeper to a gallery keeper, the last neighbour on my rounds: tell Rhea a small court lamp, burning low and steady, waits for the gallery stores, so sweeping never asks anyone to work in the dim.",
		"remind": "Rhea sweeps from the lamps inward. A low, steady court lamp for the stores, whenever your road bends there.",
		"target_line": "Amos sent a court lamp for my stores? Then the dust leaves by a lit road. Tell Amos the gallery thanks him.",
		"done": "The court lamp burns low and steady over the gallery stores, and the sweeping is done in warm light.",
		"material": "bark", "count": 3, "coins": 248,
	},
}

static func voice_for(source_id: String) -> String:
	return str(VOICE_BY_SOURCE.get(source_id, ""))

static func ask_key(quest_id: String) -> String:
	return "ch4ava_ask_" + quest_id

static func met_key(quest_id: String) -> String:
	return "ch4ava_met_" + quest_id

static func done_key(quest_id: String) -> String:
	return "ch4ava_done_" + quest_id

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
	group.name = "AnnexVaultAccordResidents"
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
## {line, changed, testimony}, mirroring ch4_lumen_brass_depth.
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
