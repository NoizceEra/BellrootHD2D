# Smithy/throne interiors batch 14 kit

Generator: `tools/build_smithy_throne_interiors_b14.py`
Assets: `art/models/smithy_throne_interiors_b14/` (12 GLBs + MANIFEST.json)
Placement: `scripts/smithy_throne_b14_interior_props.gd` (one hook line in
`scripts/interiors.gd`)
Smoke: `tools/smithy_throne_b14_placement_smoke.gd`
Rooms shot: `tools/smithy_throne_b14_rooms_shot.gd`

Why these rooms: `smithy` (Tansy's Smithy) and `throne`
(The Skyhall) are the remaining pair in the 7-PLAN-GLB
tier queued by netmender/reedwatch b13 (#675), per the
2026-12-21 interior audit. Six new keeper-trade props
each, distinct from all existing bespoke and code
furniture. This exhausts the 7-tier; next slice is a
re-audit for the next thinnest tier pair.

Palette: smithy ember `a85a34` / deep `5e3420` with iron,
bronze, lily and quench-sky accents; skyhall `5a7ab8` /
deep `2e4470` with regent gold, owl-pale and seal-red
accents. Blank labels/tags/pages only (no text/numerals),
weather fixed per region, no player weather bells.

| Room | Props |
|---|---|
| smithy | tuning fork bench, quench trough with lilies, hammer and tong rack, bell pattern board, apron and glove rail, order tag board |
| throne | petition scroll table, decree seal press, regional gift table, year bead counter, regent cloak rail, audience request board |

The smithy reads as Tansy's bell-work tuned by ear: forks
shrinking by pitch beside a test bell, quench water kept
lily-cool with one still-warm blank cooling under the
tongs chain, hammers and tongs racked big to small, bell
patterns chalked on the board, apron and gloves hung
where the rain can't reach, and order tags waiting with
one slot empty where a finished bell was collected. The
Skyhall reads as Regent Aurel's audience: petitions
scroll-tabled with a feather quill, decrees under the
seal press, gifts from every region (Chimecross lily,
Willowmere shell, lodge amber, Underroot gear), the
Missing Year counted bead by bead with one bead gone,
the regent's cloak beside a guest stole, and audience
requests tagged with one slot still open.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry):
smithy inner flanks (-2.7,-1.9 / 1.9,-2.3 / +-2.7,1.7)
and narrow side-gap frames (-5.3,-2.6 / 5.3,-2.2);
throne inner flanks (-2.45/2.45,-2.2 / +-2.7,1.7) and
side-gap frames (+-5.3,1.05). Clear of chimecross/
cloudgrove bespoke, thin PLAN+PLAN2 rows, forge/anvil/
table, dais/pillars/banners/shelves, entry corridor and
all entry/rest/inspect/chest/gather/counter spots
(smoke-asserted).

Weight: avg 21.9 KB / 417 tris, max 38.3 KB / 620 tris
(budget 40 KB / 1500 tris per prop, kit avg <= 28 KB).
Streamed with the room, shared vertex-colour material,
shadow off, no new lights; the room-props join (#654)
bakes holders into the one room surface, so no net new
draws per dressed room, none outdoors (C04.7/C04.8).
2.5D set dressing inside the fixed authored camera frame.
