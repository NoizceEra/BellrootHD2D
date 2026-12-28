# Crypt/orrery interiors batch 30 kit

Generator: `tools/build_crypt_orrery_interiors_b30.py`
Assets: `art/models/crypt_orrery_interiors_b30/` (12 GLBs + MANIFEST.json)
Placement: `scripts/crypt_orrery_b30_interior_props.gd` (one hook line in
the `scripts/interiors.gd` bark branch, after the thin-room hook — bark
rooms return before the shared hook list, so the b29-style main-list hook
would never run for these rooms)
Smoke: `tools/crypt_orrery_b30_placement_smoke.gd`
Rooms shot: `tools/crypt_orrery_b30_rooms_shot.gd`

Why these rooms: b30 population audit (bespoke rows across
`scripts/*props*.gd`, 83 rooms) found the thinnest non-Willowmere rooms
are nine bark rooms at 6 each (thin PLAN/PLAN2/PLAN3 pairs only, no
bespoke kit): bramble_archive, inknewt_nest, seedroot_burrow,
shellsong_cistern, shellsong_grotto, starpip_nest, starweft_crypt,
starweft_orrery, wickbun_nest; then rootways 7, the willowmere six 8
(Hermes lane, untouched), bellkeeper/reeve/sunleaf 11. b30 takes the
linked Starweft bark pair `starweft_crypt` (Starweft Echo Vault) +
`starweft_orrery` (Starweft Sunken Orrery). Six new props each, distinct
from thin-room reused props in these rooms (star chart desk, lens
cradle, skydew still, song stones, upside-down map board, driftglass
sorter, wind-vane bench, camp log stand) and starweft b2/b5/b9/b29
kits. Placement-lane PLAN3 b33 rooms (dewdrift/cloudbell/driftglass/
moonweave/silverwind) untouched.

Palette: crypt slate indigo `616f9a` / dark `3a4468` / pale `c1c8e8`
(the rooms' bark palette) with brass, lens and driftglass accents;
orrery indigo `5a6aa8` / dark `34406e` / pale `d8dcf4` with brass,
copper and kite-silk accents. Blank labels/tags/notes/tiles only (no
text/numerals), weather fixed per region, no player weather bells, no
mystery answered — the missing star's gap in the orbit ring stays blank.

| Room | Props |
|---|---|
| starweft_crypt | echo ring stand, broken lens shard rack, driftglass echo tile board, route thread spool bench, blank route slate easel, starspool nest cradle |
| starweft_orrery | missing-star ring frame, three repair hands tool bench, kite silk sail rack, orbit bead counting frame, sunken gear cradle, blank repair note board |

The Echo Vault reads as the broken lens's echo chamber: concentric echo
rings over their bead, lens shards racked by size, driftglass tiles
pinned blank, route thread wound on spools, the blank route slate on
its easel, and silk-wound spools cradled in the starspool nest. The
Sunken Orrery reads as the repair site: the orbit ring with its one
blank gap, three repair hands' tool rolls side by side, kite-silk
sails racked, orbit beads counted blank, the half-sunken gear in its
stone cradle, and three hands' blank notes pinned on the board.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry): inner-flank
columns x -2.6/+2.6, z -0.7/0.35/1.95 in both rooms. Wall/north/south
gaps left free for the placement lane. Clear of foe spawns
(+-2.6,-1.6), cache (0,-3), exits (+-3.7,2.8)/(+-4.65,0), gather
(+-1.85,1.0), thin south/north/side rows, bark pillars (crypt),
archive shelves + centrepiece (orrery), entry corridor and all
entry/rest/inspect/chest/gather/counter spots (smoke-asserted).

Weight: avg 18.8 KB / 348 tris (budget 40 KB / 1500 tris per prop, kit
avg <= 28 KB). Streamed with the room, shared vertex-colour material,
shadow off, no new lights; the room-props join (#654) bakes holders
into the one room surface, so no net new draws per dressed room, none
outdoors (C04.7/C04.8). 2.5D set dressing inside the fixed authored
camera frame.
