# Celestial/gardens interiors batch 23 kit

Generator: `tools/build_celestial_gardens_interiors_b23.py`
Assets: `art/models/celestial_gardens_interiors_b23/` (12 GLBs + MANIFEST.json)
Placement: `scripts/celestial_gardens_b23_interior_props.gd` (one hook line in
`scripts/interiors.gd`, after the b22 hook)
Smoke: `tools/celestial_gardens_b23_placement_smoke.gd`
Rooms shot: `tools/celestial_gardens_b23_rooms_shot.gd`

Why these rooms: `cloudgrove_celestial_harbor` (Celestial
Harbor, the sky-owl skyport) and
`cloudgrove_hanging_gardens` (Hanging Gardens, the sky
gardens), the documented next slice after b22
aerie/windwright (#765): thinnest tier is the Cloudgrove
art-kit rooms at 4 PLAN GLBs each (thin PLAN south pair +
PLAN2 side-wall pair, no b11–b22 6-prop keeper kit). Six
new keeper-trade props each, distinct from harbor furnish
(cargo/planter north pair, dispatch desk, benches) and
the thin pairs (sky lantern post, rope spool rack, rope
crates, tether winch / nursery tray, dew funnel rack,
hanging planter, cloud moss). Willowmere six remains the
Hermes lane, untouched.

Palette: celestial navy `2a4a7a` / deep `16283f` with
pale, brass and star-gold accents; gardens leaf
`4a7a4a` / deep `2a4a2e` with pale, bloom and soil
accents. Blank labels/tags/pages only (no
text/numerals), weather fixed per region, no player
weather bells.

| Room | Props |
|---|---|
| cloudgrove_celestial_harbor | blank star chart table, mooring cleat stand, signal lantern rack, blank cargo manifest shelf, keeper perch stand, docking fender stand |
| cloudgrove_hanging_gardens | blank seed packet cabinet, vine training frame, watering can stand, harvest basket shelf, pruning tool board, compost-tea barrel |

Celestial Harbor reads as the skyport keeping itself:
the blank star chart pinned for the next departure,
mooring cleats with dressed rope coils and blank berth
tags, signal lanterns racked with spare glass and oil,
blank cargo manifests tied and tagged over the harbor
log, the keeper's perch with watch lantern lit, and
docking fenders hung ready for the next skyship.
Hanging Gardens reads as the gardens at work: blank
seed packets filed on the cabinet, vines trained up the
twine frame over dark soil, watering cans filled for
the rounds, harvest baskets shelved by crop, pruning
tools hung with twine and ties, and the compost-tea
barrel steeping with its draw cup ready.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5
entry): inner-flank columns x -2.6/+2.6 at
z -1.35/0.0/2.15 in both rooms (rows nudged from b22's
-1.5/0.0/2.05 so footprints clear the gardens north
planters and the benches at z 1.4), leaving
wall/north/south gaps free for the placement lane.
Clear of dispatch desk, cargo/planters, benches, thin
PLAN+PLAN2 rows, entry corridor and all
entry/rest/inspect/chest/gather/counter/supply spots
(smoke-asserted).

Weight: avg 21.6 KB / 411 tris (budget 40 KB / 1500
tris per prop, kit avg <= 28 KB). Streamed with the
room, shared vertex-colour material, shadow off, no
new lights; the room-props join (#654) bakes holders
into the one room surface, so no net new draws per
dressed room, none outdoors (C04.7/C04.8). 2.5D set
dressing inside the fixed authored camera frame.
