# Lebellia civic interiors batch 7 kit

Generator: `tools/build_lebellia_civic_interiors_b7.py`
Assets: `art/models/lebellia_civic_interiors_b7/` (12 GLBs + MANIFEST.json)
Placement: `scripts/lebellia_civic_b7_props.gd` (one hook line in
`scripts/interiors.gd`)
Smoke: `tools/lebellia_civic_b7_placement_smoke.gd`
Rooms shot: `tools/lebellia_civic_b7_rooms_shot.gd`

Why these rooms: the b4-trio rooms queued next after cloudgrove b8
(#630) — `lebellia_guildhall` (Charter Hall) and `lebellia_archive`
(Rootsong Reading Hall) each held only 4 bespoke b4 props plus thin
PLAN/PLAN2 pairs, thinner than the civic six at 6 bespoke each
(b2+b3+b5) and observatory/posthouse at 6 each (b6). Six new
keeper-trade props each, distinct from all existing bespoke,
thin-room and code furniture.

Palette: guildhall teal `557f8b` / pale gold `e8d9a8` with seal-red
and amber accents; archive violet `8b729e` / pale lilac `e6d3f2`
with ink, brass and glassdeep accents. Blank labels/charts/pages
only (no text/numerals), weather fixed per region, no player
weather bells.

| Room | Props |
|---|---|
| lebellia_guildhall | charter ribbon bench, road repair model table, visitor cloak peg rail, expedition ration crate stack, charter amendment slate stand, neighbor bell rope frame |
| lebellia_archive | two-witness binding press, doubt margin note board, rootsong listening horn stand, fragile page drying rack, owl perch reading ladder, blank shelf promise cabinet |

Charter Hall reads as a working charter house: ribbons tied for new
signatories, road repairs modelled before neighbors decide, visitor
cloaks pegged (no oath required), expedition rations crated,
amendments slated in blank, neighbor bells roped. Rootsong reads as
the owl archivist's hall: two witnesses bound side by side, doubt
kept in the margins, rootsong listened for, fragile pages dried,
the owl perched over its ladder, one shelf left blank on purpose.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry):
guildhall north/south corners (+-4.9,+-3.85, scale 0.6-0.65) + west
wall z -2.7/1.15 (east wall already notice board/queue rope/chest/
fern); archive north row x -5.0/3.35/4.95 z -3.85, side walls
z -1.95/-2.3, SW corner. Clear of b4 south/north props, thin
PLAN/PLAN2 pairs, record stand, host, code tables/benches/
bookshelves/ferns/lanterns, entry corridor and all
entry/rest/inspect/chest/gather/counter spots (smoke-asserted).

Weight: avg 22.8 KB / 435 tris, max 30.7 KB / 596 tris (budget
45 KB / 1500 tris per prop, kit avg <= 30 KB). Streamed with the
room, shared vertex-colour material, shadow off, no new lights:
+6 draw calls per dressed room, none outdoors (C04.7/C04.8). 2.5D
set dressing inside the fixed authored camera frame.
