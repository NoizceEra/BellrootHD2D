# Citadel/aether interiors batch 28 kit

Generator: `tools/build_citadel_aether_interiors_b28.py`
Assets: `art/models/citadel_aether_interiors_b28/` (12 GLBs + MANIFEST.json)
Placement: `scripts/citadel_aether_b28_interior_props.gd` (one hook line in
`scripts/interiors.gd`, after the b27 hook)
Smoke: `tools/citadel_aether_b28_placement_smoke.gd`
Rooms shot: `tools/citadel_aether_b28_rooms_shot.gd`

Why these rooms: `cloudgrove_forgotten_citadel` (Forgotten
Citadel, cloudgrove_forgotten), the last Cloudgrove art-kit
remainder room after b27 festival/skyroot (#848), paired with
`aether_windhouse` (Aetherfern Windhouse, hinterland atelier),
the thinnest non-Willowmere room by keeper-kit audit (3 kit
mentions vs 6-7 typical; the willowmere six remains the Hermes
lane, untouched). Six new keeper props each, distinct from
citadel furnish (anchor engine, guardian wardens, label) and
thin PLAN/PLAN2/PLAN3 rows (cloud anchor rock, driftglass
shard cabinet, ledger sorting desk, seal stamp desk,
rope-bridge anchor, sky lantern post) and aether wall/north/
south kits (sail pattern frame, kite silk rack, wind vane
bench, spoolfin perch, gust threading wheel, spar bending
jig, bridle line tension rack, current return chart easel,
gust ribbon dye vat, spar steam box, tail feather sorting
tray, anchor knot practice post).

Palette: citadel slate `3a4468` / dark `232a44` with brass,
driftglass and moss accents; aether teal `2a7a6a` / dark
`1c4a44` with fern, cream sail and copper accents. Blank
labels/tags/pages only (no text/numerals), weather fixed per
region, no player weather bells, no mystery answered.

| Room | Props |
|---|---|
| cloudgrove_forgotten_citadel | anchor chain winch, blank warden roster stand, driftglass sorting tray, rope-bridge splice bench, sky-anchor counterweight rack, blank survey seal cabinet |
| aether_windhouse | fern frond press, blank gust log desk, sail patch stitching frame, copper vane blade rack, seed-pod sorting bench, chime-tube tuning stand |

The Forgotten Citadel reads as a sky-anchor ruin kept by
wardens: the chain winch wound with iron links, the blank
roster slate over its peg tags, driftglass shards sorted in
trays, rope coils beside the splice spike, counterweights
hanging at staggered heights, and seal jars with blank seal
discs. The Aetherfern Windhouse reads as a fern-and-sail
atelier: fronds under the press sheet, the blank gust log
beside its feather and ribbons, patched sail cloth on the
stitching frame, copper vane blades racked, seed pods in
baskets, and chime tubes graded along the tuning bar.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5
entry): inner-flank columns x -2.6/+2.6 in both rooms,
z -0.85/0.2/1.9, leaving wall/north/south gaps free for the
placement lane. Clear of engine, wardens, thin rows, aether
wall kits, entry corridor and all entry/rest/inspect/chest/
gather/counter spots (smoke-asserted).

Weight: avg 18.6 KB / 360 tris (budget 40 KB / 1500
tris per prop, kit avg <= 28 KB). Streamed with the
room, shared vertex-colour material, shadow off, no
new lights; the room-props join (#654) bakes holders
into the one room surface, so no net new draws per
dressed room, none outdoors (C04.7/C04.8). 2.5D set
dressing inside the fixed authored camera frame.
