# Oldroot/moonreed interiors batch 18 kit

Generator: `tools/build_oldroot_moonreed_interiors_b18.py`
Assets: `art/models/oldroot_moonreed_interiors_b18/` (12 GLBs + MANIFEST.json)
Placement: `scripts/oldroot_moonreed_b18_interior_props.gd` (one hook line in
`scripts/interiors.gd`)
Smoke: `tools/oldroot_moonreed_b18_placement_smoke.gd`
Rooms shot: `tools/oldroot_moonreed_b18_rooms_shot.gd`

Why these rooms: `oldroot_shrine` (Oldroot Wayside
Shrine, Burdock the wayside keeper, 8 PLAN GLBs) and
`moonreed_hut` (Moonreed Reedweaver's Hut, Nerin the
reedweaver, 8 PLAN GLBs), next two of the hinterland
four queued by b17 #732 (each holds 2+2 bespoke + thin
PLAN 2 + PLAN2 2 = 8). Six new keeper-trade props
each, distinct from all existing bespoke and code
furniture. Next slice: hinterland two remainder
(shellsong_vault / tideglass_lodge; willowmere six is
the Hermes lane per AGENTS.md).

Palette: oldroot keeper `6a7a52` / deep `42502e` with
bark-brown, stone, mist and bell-gold accents;
moonreed weaver `7a9a6a` / deep `46604a` with tide
`3a7a8a`, reed-tan and moon-cream accents. Blank
labels/tags/pages only (no text/numerals), weather
fixed per region, no player weather bells.

| Room | Props |
|---|---|
| oldroot_shrine | twin-root bell arch, departure/reunion token board, mist offering bowls, pilgrim staff rack, pebblebeak nest shelf, wayside ledger stand |
| moonreed_hut | tide-door sample frame, two-dates weaving bench, wickthread dye crocks, moonreed tie bundle stand, siltwhisk reed perch, crescent reed screen |

The shrine reads as Burdock's keeping: two carved
roots touching beneath a still bell, departure and
reunion token rows — one token taken onward — mist
gathered in offering bowls, pilgrim staffs resting,
a pebblebeak nest with gathered pebbles, and two
blank ledgers side by side, neither corrected. The
hut reads as Nerin's weaving: a tide-door sample with
its mark kept high as memory, two dates woven into
separate bands on one bench, dye crocks under hanging
skeins, moonreed ties bundled high-water strong for
the next traveler, a siltwhisk perch among marsh
reeds, and a crescent woven into a reed screen.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry):
oldroot inner flanks (-2.7,-1.9 / 2.7,-1.75 clear of
the globe / -2.7,1.7), west side gap (-5.3,0.2 between
archive shelves), east side gap (5.35,1.55 between
shelf and offering shelf), north gap (1.75,-3.9
between picture book and globe); moonreed inner
flanks (+-2.45,-1.9 clear of atelier tables /
-2.7,1.7), SE pocket (2.1,1.55 clear of the rootway
grate), west side gap (-5.3,-2.2 between reed baskets
and loom), north gap (0,-3.9 between basket stack and
bundle sorter). Clear of archive shelves/globe,
atelier tables, resident spot, rootway grate, inspect
pedestal, thin PLAN+PLAN2 rows, entry corridor and
all entry/rest/inspect/chest/gather/counter spots
(smoke-asserted).

Weight: avg 20.6 KB / 396 tris, max 28.3 KB / 536 tris
(budget 40 KB / 1500 tris per prop, kit avg <= 28 KB).
Streamed with the room, shared vertex-colour material,
shadow off, no new lights; the room-props join (#654)
bakes holders into the one room surface, so no net new
draws per dressed room, none outdoors (C04.7/C04.8).
2.5D set dressing inside the fixed authored camera frame.
