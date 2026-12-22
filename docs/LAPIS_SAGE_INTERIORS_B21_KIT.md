# Lapis/sage interiors batch 21 kit

Generator: `tools/build_lapis_sage_interiors_b21.py`
Assets: `art/models/lapis_sage_interiors_b21/` (12 GLBs + MANIFEST.json)
Placement: `scripts/lapis_sage_b21_interior_props.gd` (one hook line in
`scripts/interiors.gd`, after the b20 hook)
Smoke: `tools/lapis_sage_b21_placement_smoke.gd`
Rooms shot: `tools/lapis_sage_b21_rooms_shot.gd`

Why these rooms: `cloudgrove_lapis_hearth` (Lapis
Hearth, the hearthkeeper) and `cloudgrove_sage_house`
(Sage House, the storm-curtain weaver), the Cloudgrove
residential pair. Audit 2026-12-22 (PLAN-dict GLB
census over all 83 rooms): thinnest tier is the
Cloudgrove art-kit rooms at 4 PLAN GLBs each (thin
PLAN south pair + PLAN2 side-wall pair, no b11–b20
6-prop keeper kit); lapis/sage is the same-region
pairing next after b20 perch/zephyr. Six new
keeper-trade props each, distinct from residential
furnish (bed, stove/loom, table, benches) and the thin
pairs (laundry line, tea trolley, cloak peg rail,
reading nook / silk rack, loom frame, curtain drying
rack, dye-pot shelf). Willowmere six remains the
Hermes lane, untouched; observatory/posthouse/lodges
left for the placement lane's PLAN3.

Palette: lapis hearthkeeper `3a5a9a` / deep `24365e`
with cream, amber-lamp and sky-curtain accents; sage
weaver `6a9a72` / deep `3f6a4a` with silk sky, violet
and gold accents. Blank labels/tags/pages only (no
text/numerals), weather fixed per region, no player
weather bells.

| Room | Props |
|---|---|
| cloudgrove_lapis_hearth | supper place setting stand, storm curtain measure board, hearth kettle trivet stand, neighbor supper basket shelf, window latch tool rack, welcome lamp niche stand |
| cloudgrove_sage_house | Kitefen Silk bolt stand, storm curtain patch frame, thread spool sorting stand, curtain hem weight bench, needle pin cushion stand, finished curtain roll shelf |

Lapis Hearth reads as the hearthkeeper's keeping: a
supper place always set for the neighbor, window
widths measured on a blank-marked board while the
curtain fabric waits for Sage House, the kettle kept
warm, preserves and baskets ready for neighbor
suppers, storm-window latches oiled, and the welcome
lamp lit over guest slippers. Sage House reads as the
weaver's mending: Kitefen Silk bolts with blank tags,
the storm curtain on its patch frame (each patch a
different season's cloth), thread spools sorted by
season, hem weights in a row beside the blank work
order, needles in the pin cushion, and finished
curtains rolled and tagged for the walk back next
door.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5
entry): inner-flank columns x -2.6/+2.6 at
z -1.5/0.15/1.85 in both rooms, leaving wall/north/
south gaps free for the placement lane. Clear of bed,
stove/loom, table, benches, thin PLAN+PLAN2 rows,
entry corridor and all entry/rest/inspect/chest/
gather/counter spots (smoke-asserted).

Weight: avg 18.6 KB / 367 tris (budget 40 KB / 1500
tris per prop, kit avg <= 28 KB). Streamed with the
room, shared vertex-colour material, shadow off, no
new lights; the room-props join (#654) bakes holders
into the one room surface, so no net new draws per
dressed room, none outdoors (C04.7/C04.8). 2.5D set
dressing inside the fixed authored camera frame.
