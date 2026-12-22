# Bramble/clover interiors batch 17 kit

Generator: `tools/build_bramble_clover_interiors_b17.py`
Assets: `art/models/bramble_clover_interiors_b17/` (12 GLBs + MANIFEST.json)
Placement: `scripts/bramble_clover_b17_interior_props.gd` (one hook line in
`scripts/interiors.gd`)
Smoke: `tools/bramble_clover_b17_placement_smoke.gd`
Rooms shot: `tools/bramble_clover_b17_rooms_shot.gd`

Why these rooms: `bramble_cabin` (Bramblebrook Keeper's
Cabin, Alder the woodland keeper, 8 PLAN GLBs) and
`clover_pavilion` (Cloverbell Seed Pavilion, Pippa the
seed gardener, 8 PLAN GLBs), first two of the hinterland
six 8-tier queue from b16 #724 (audit 2026-12-22: each of
the six holds 2+2 bespoke + thin PLAN 2 + PLAN2 2 = 8).
Six new keeper-trade props each, distinct from all
existing bespoke and code furniture. Next slice:
hinterland six remainder (oldroot_shrine / moonreed_hut /
shellsong_vault / tideglass_lodge; willowmere six is the
Hermes lane per AGENTS.md).

Palette: bramble keeper `5a7a4a` / deep `38502e` with
berry, bark-brown, seed-tan and cream accents; clover
gardener `6ec98a` / deep `3a8a5a` with clover-pink,
seed-gold and soil accents. Blank labels/tags/pages only
(no text/numerals), weather fixed per region, no player
weather bells.

| Room | Props |
|---|---|
| bramble_cabin | fallen branch rack, wickthread spool bench, seed pouch cabinet, keeper cloak stand, acorn lantern stand, promise scroll shelf |
| clover_pavilion | thirteenth season calendar, seed vault drawers, clover pollinator perch, watering can stand, bark label drying rack, seedling shade frame |

The cabin reads as Alder's keeping: fallen branches
lashed for the next traveler who needs shelter,
wickthread spools with one thread loose toward the dye
jar, seed pouches with blank tags — one hook empty where
a pouch went out with a traveler — keeper and spare
cloaks side by side, acorn lanterns, and the promise
scroll kept blank-side out beside a carved bird. The
pavilion reads as Pippa's gardening: twelve season pegs
around a thirteenth left blank for the unexpected, seed
vault drawers with blank labels, clover heads at
pollinator perch height, watering can ready, bark labels
drying — one already planted — and seedlings shaded
under tilted cloth.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry):
bramble inner flanks (-2.7,-1.9 / 2.7,-2.4 clear of the
table / -2.7,1.7), west side gap (-5.3,-1.35 between cot
and seed tally), east side gap (5.3,1.6 between tool wall
and weighing scale), north gap (0.35,-3.9 between kettle
stove and boot display); clover inner flanks (+-2.7,-1.9
/ -2.7,1.7), SE pocket (2.1,1.55 clear of the rootway
grate), east side gap (5.3,1.3 between greenhouse beds),
north gap (0,-3.9 between sorting table and petal
planters). Clear of cot/table, greenhouse beds, resident
spot, rootway grate, inspect pedestal, thin PLAN+PLAN2
rows, entry corridor and all entry/rest/inspect/chest/
gather/counter spots (smoke-asserted).

Weight: avg 23.6 KB / 436 tris, max 32.8 KB / 612 tris
(budget 40 KB / 1500 tris per prop, kit avg <= 28 KB).
Streamed with the room, shared vertex-colour material,
shadow off, no new lights; the room-props join (#654)
bakes holders into the one room surface, so no net new
draws per dressed room, none outdoors (C04.7/C04.8).
2.5D set dressing inside the fixed authored camera frame.
