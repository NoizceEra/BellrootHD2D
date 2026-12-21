# Netmender/reedwatch interiors batch 13 kit

Generator: `tools/build_netmender_reedwatch_interiors_b13.py`
Assets: `art/models/netmender_reedwatch_interiors_b13/` (12 GLBs + MANIFEST.json)
Placement: `scripts/netmender_reedwatch_b13_interior_props.gd` (one hook line in
`scripts/interiors.gd`)
Smoke: `tools/netmender_reedwatch_b13_placement_smoke.gd`
Rooms shot: `tools/netmender_reedwatch_b13_rooms_shot.gd`

Why these rooms: `netmender` (Netmender's Cottage) and
`reedwatch_house` (Reedwatch House) are the next pair in the
7-PLAN-GLB tier queued by amber/dewdrift b11 (#662) and
driftglass/moonweave b12 (#668), per the 2026-12-21 interior
audit. Six new keeper-trade props each, distinct from all
existing bespoke and code furniture.

Palette: netmender net `5a9a8a` / deep `2e5a52` with sail,
sky and cloud-catch accents; reedwatch `6a9a5e` / deep
`3a5e3e` with reed, lily and lantern-amber accents. Blank
labels/ledger pages only (no text/numerals), weather fixed
per region, no player weather bells.

| Room | Props |
|---|---|
| netmender | cloud-catch sorting trays, chorling nap hammock, still-deciding throw-back chute, float and sinker cabinet, knot practice board, straw-hat peg rail |
| reedwatch_house | fourth bell cradle, runner path board, runner gear stand, shallows splash basin, reed-rattle listener, traveller home board |

The cottage reads as Tassel's cloud-catch sorted by what it
can become: trays for the becoming, the still-deciding and
the thrown-back, a spare-net hammock where a chorling naps
while mending goes on around it, the throw-back chute with
one undecided puff still at its lip, floats and sinkers
cabineted by size, knots practised on the board, and the
straw hat hung by the door. The watch house reads as
Pondlet and Rill's vigil: the fourth bell cradled silent
under its cloth beside three rung tallies, the runner's
path board with twice-daily beads, gear and wet boots ready
by the reed mat, the shallows basin where chorlings splash,
reed rattles hung to listen for the first rattle, and the
home board with one peg still empty and its lantern lit.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry):
netmender inner flanks (-2.7,-1.9 / 2.7,-2.15 / +-2.7,1.7)
and narrow side-gap frames (-5.3,-1.45 / 5.3,-0.75);
reedwatch_house inner flanks (-2.45,-2.2 / 2.45,-2.2 /
+-2.7,1.7) and side-gap frames (-5.3,-0.75 / 5.3,-1.9).
Clear of cloudgrove b2/sunleaf rows, thin PLAN+PLAN2 rows,
cot/table/bell posts/plinth/shelves, entry corridor and all
entry/rest/inspect/chest/gather/counter/resident spots
(smoke-asserted).

Weight: avg 22.6 KB / 435 tris, max 31.3 KB / 650 tris
(budget 40 KB / 1500 tris per prop, kit avg <= 28 KB).
Streamed with the room, shared vertex-colour material,
shadow off, no new lights; the room-props join (#654)
bakes holders into the one room surface, so no net new
draws per dressed room, none outdoors (C04.7/C04.8).
2.5D set dressing inside the fixed authored camera frame.
