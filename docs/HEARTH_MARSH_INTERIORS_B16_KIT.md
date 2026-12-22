# Hearth/marsh interiors batch 16 kit

Generator: `tools/build_hearth_marsh_interiors_b16.py`
Assets: `art/models/hearth_marsh_interiors_b16/` (12 GLBs + MANIFEST.json)
Placement: `scripts/hearth_marsh_b16_interior_props.gd` (one hook line in
`scripts/interiors.gd`)
Smoke: `tools/hearth_marsh_b16_placement_smoke.gd`
Rooms shot: `tools/hearth_marsh_b16_rooms_shot.gd`

Why these rooms: `lebellia_hearth` (The Hearthroot Inn,
8 PLAN GLBs, 8-tier) and `lodge_marsh` (Reedmarsh Lodge,
10 PLAN GLBs — the b15 doc's "8-tier remainder" label
undercounted it; audit 2026-12-22 corrected), per the
b15 next-slice queue. Six new keeper-trade props each,
distinct from all existing bespoke and code furniture.
Next slice: 8-tier remainder (hinterland six / willowmere
six — willowmere is the Hermes lane per AGENTS.md, so
hinterland first unless claims say otherwise).

Palette: hearthroot hearth `688d77` / gold `efcf8e` with
cream, copper, ember and petal accents; reedmarsh marsh
`a7dd77` / deep `4a8a5e` with reed, lily, amber and
marsh-blue accents. Blank labels/tags/pages only (no
text/numerals), weather fixed per region, no player
weather bells.

| Room | Props |
|---|---|
| lebellia_hearth | lantern ladder stand, soup tureen warmer, boot warming rail, cider barrel cradle, mending basket stand, room key board cabinet |
| lodge_marsh | plank float gauge, stew spice bench, footbridge brace rack, rain barrel dipper, cattail candle stand, tide chart easel |

The inn reads as the Hearthroot's welcome made workable:
lanterns laddered for late roads (one unlit, waiting),
soup kept warm beside bowls ready, travellers' boots and
mittens drying on the rail, cider tapped from the cradle
barrel, mending basket with loose thread, and the room
key board with blank tags — one hook empty where a room
was let tonight. The lodge reads as Sedgewick's
reedkeeping: the plank float gauge with blank water
marks and the cork risen, stew spices and mortar beside
hung herb bundles, footbridge braces lashed next to bark
bundles for the Keep the Planks Dry commission, rain
barrel with dipper and a lily pad, cattail candles, and
the tide chart easel carrying three water lines, blank.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry):
hearth inner flanks (-2.7,-1.5 clear of the three beds /
2.7,-1.9 / -2.7,1.7), SE pocket (2.7,2.6 between south
bench and road-home board), west side gap (-5.3,1.75
between flowers and fern), north gap (-0.7,-3.85 between
beds and teacup shelf); marsh inner flanks (+-2.7,-1.9 /
-2.7,1.7), SE pocket (2.55,2.55 south of the table),
east side gap (5.3,1.35 between stew hearth and reed
sorter), north gap (1.7,-3.9 between keeper and root
press). Clear of beds, hospitality table/benches/
patrons, counter/keeper, innkeeper host, record stand,
fireplace, thin PLAN+PLAN2 rows, entry corridor and all
entry/rest/inspect/chest/gather/counter spots
(smoke-asserted).

Weight: avg 23.8 KB / 472 tris, max 35.6 KB / 728 tris
(budget 40 KB / 1500 tris per prop, kit avg <= 28 KB).
Streamed with the room, shared vertex-colour material,
shadow off, no new lights; the room-props join (#654)
bakes holders into the one room surface, so no net new
draws per dressed room, none outdoors (C04.7/C04.8).
2.5D set dressing inside the fixed authored camera frame.
