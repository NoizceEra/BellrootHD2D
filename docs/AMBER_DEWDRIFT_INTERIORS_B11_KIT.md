# Amber/dewdrift interiors batch 11 kit

Generator: `tools/build_amber_dewdrift_interiors_b11.py`
Assets: `art/models/amber_dewdrift_interiors_b11/` (12 GLBs + MANIFEST.json)
Placement: `scripts/amber_dewdrift_b11_interior_props.gd` (one hook line in
`scripts/interiors.gd`)
Smoke: `tools/amber_dewdrift_b11_placement_smoke.gd`
Rooms shot: `tools/amber_dewdrift_b11_rooms_shot.gd`

Why these rooms: `amber_seedbank` (Amber Seedbank) and `dewdrift`
(Dewdrift Conservatory) are the next pair in the 7-PLAN-GLB tier
queued by cloudgrove b10 (#653), per the 2026-12-21 interior audit.
Six new keeper-trade props each, distinct from all existing bespoke
and code furniture.

Palette: seedbank amber `c98a3a` / deep `7a4a22` with cream label and
saffron accents; dewdrift dew `5ea8a0` / deep `2e6a6a` with mist,
lily and sky-dew glass accents. Blank labels/log pages only (no
text/numerals), weather fixed per region, no player weather bells.

| Room | Props |
|---|---|
| amber_seedbank | possible-season log stand, seed drawer label press, chorling seed tray, latecomer lamp shelf, seed packet sealing bench, sprout counting frame |
| dewdrift | spring-count bead frame, sky-dew jar shelf, seedling shade frame, bell-chime garden rail, root basket hanger, watering can stand |

The seedbank reads as Saffron's archive: the possible-season log open
under its lamp (chorling-hidden single seeds logged beside it), drawer
labels pressed blank-ready, the chorling seed tray with its nest,
latecomer lamps shelved so no late seed lands in the dark, seed
packets sealed with coloured wax, sprouts counted on the bead frame.
The conservatory reads as Luma's dew garden: springs counted on beads
(not bells), sky-dew jarred on the shelf, seedlings shaded, garden
bells chiming on the rail the gardens follow, roots suspended in
baskets, watering cans ready on the stand.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry): amber
north centre between seed sorting/vault (0,-3.95), north side gaps
between the greenhouse beds (+-5.2,-1.15), inner flanks (-2.7,-1.9 /
+-2.7,1.7); dewdrift south corners (+-4.85,3.9), north side gaps
between the greenhouse beds (+-5.2,-1.15), inner north flanks
(+-2.7,-1.9). Clear of sunleaf/thin PLAN+PLAN2 rows,
cloudgrove b1 nursery tray + b3 pair, greenhouse beds, entry corridor
and all entry/rest/inspect/chest/gather/counter/resident spots
(smoke-asserted).

Weight: avg 26.2 KB / 495 tris, max 35.9 KB / 660 tris (budget
40 KB / 1500 tris per prop, kit avg <= 28 KB). Streamed with the
room, shared vertex-colour material, shadow off, no new lights; the
room-props join (#654) bakes holders into the one room surface, so
no net new draws per dressed room, none outdoors (C04.7/C04.8).
2.5D set dressing inside the fixed authored camera frame.
