# Festival/skyroot interiors batch 27 kit

Generator: `tools/build_festival_skyroot_interiors_b27.py`
Assets: `art/models/festival_skyroot_interiors_b27/` (12 GLBs + MANIFEST.json)
Placement: `scripts/festival_skyroot_b27_interior_props.gd` (one hook line in
`scripts/interiors.gd`, after the b26 hook)
Smoke: `tools/festival_skyroot_b27_placement_smoke.gd`
Rooms shot: `tools/festival_skyroot_b27_rooms_shot.gd`

Why these rooms: `cloudgrove_wind_festival` (Festival
of the Winds, cloudgrove_festival) and
`cloudgrove_skyroot_archive` (Skyroot Memory Archive,
cloudgrove_skyroot), the documented next slice after
b26 grandmaster/aerie (#795): the Cloudgrove art-kit
remainder pair (then citadel) with no b11–b26 6-prop
keeper kit. Six new keeper props each, distinct from
festival furnish (chimes, feast, dispatch, benches)
and skyroot furnish (resonator columns, dispatch,
survey tablet, gate) and the thin PLAN/PLAN2/PLAN3
rows (bunting, sash stand, wind chime cluster, bell
lantern, kite pole, market awning / roost shelf,
first-flight slate, scholar perch, driftglass
cabinet, bound-volume cradle, correspondence
cabinet). Willowmere six remains the Hermes lane,
untouched.

Palette: festival teal `2a8a8a` / dark `1c4a56` with
pale, coral and star-gold accents; skyroot violet
`6a5a9a` / dark `3a2e5e` with pale, bark and brass
accents. Blank labels/tags/pages only (no
text/numerals), weather fixed per region, no player
weather bells, no mystery answered.

| Room | Props |
|---|---|
| cloudgrove_wind_festival | ribbon spool rack, kite-tail bench, feast tray stand, blank songsheet stand, perch garland frame, token basket table |
| cloudgrove_skyroot_archive | root ring stand, blank survey cord table, resonator tuning bench, blank bark rubbing frame, seed vial cabinet, memory thread loom |

The Festival of the Winds reads as celebration prep:
ribbon spools racked coral, star-gold and teal with
blank ribbon tails, the kite-tail bench with its
bowed cord, feast trays stacked with covered dishes,
blank songsheets pinned over their ledge rail, the
perch garland frame sagging coral and gold, and
token baskets beside loose festival tokens. The
Skyroot Memory Archive reads as ancient memory
keeping: the root ring spoked in bark, the blank
survey sheet corded between brass pegs, resonator
bowls beside tuning forks, the blank rubbing sheet
over its bark panel, seed vials racked in glass and
violet, and the memory thread loom with its blank
woven panel.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5
entry): inner-flank columns x -2.6/+2.6 in both
rooms, z -0.85/0.2/1.9 skyroot, festival south row
nudged to z 2.15 (the wide token table at z 1.9
would clip the festival bench corner at x 4, z 1.4;
gather spots z 0.8, south thin pair z 3.7–3.95),
leaving wall/north/south gaps free for the placement
lane. Clear of chimes, feast, dispatch, benches,
resonator columns/stations, survey tablet, gate,
thin PLAN/PLAN2/PLAN3 rows, entry corridor and all
entry/rest/inspect/chest/gather/counter spots
(smoke-asserted).

Weight: avg 19.0 KB / 357 tris (budget 40 KB / 1500
tris per prop, kit avg <= 28 KB). Streamed with the
room, shared vertex-colour material, shadow off, no
new lights; the room-props join (#654) bakes holders
into the one room surface, so no net new draws per
dressed room, none outdoors (C04.7/C04.8). 2.5D set
dressing inside the fixed authored camera frame.
