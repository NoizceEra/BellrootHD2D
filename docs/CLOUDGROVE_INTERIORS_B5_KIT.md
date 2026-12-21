# Cloudgrove interiors kit, batch 5 (six owl/sky rooms)

12 props, 2 per room, built and placed in the same slice.
Generator: `tools/build_cloudgrove_interiors_b5.py`
(Blender headless; packs to the `tools/pack_kit_glbs.py` format
in-script: quantized normals/COLOR_0, no UVs). Assets:
`art/models/cloudgrove_interiors_b5/` (+ `MANIFEST.json`).
Placement: `scripts/cloudgrove_b5_interior_props.gd`, hooked
from `Interiors._room` so props stream with their room. Smoke:
`tools/cloudgrove_b5_placement_smoke.gd`. Shot:
`tools/cloudgrove_b5_rooms_shot.gd`.

Owl sky/academy identity, silhouettes distinct from the
hinterland_b2 resident-trade props (sail pattern frame, kite
silk rack, wind vane bench, spoolfin perch; lens cradle, star
chart desk, skydew still, starpip perch; upside-down map
board, driftglass sorter, camp log stand, coppercoil pack),
the cloudgrove kit (perch inn counter, roost bunk, kitefen
kite workbench + silk rack, zephyr star chart table + lens
telescope) and the thin-room pairs (owl perch cluster,
chorling perch, sail frame, vane bench, sky chart easel,
lens cradle) already in these rooms — no generic furniture
set:

| Room | Props |
|---|---|
| aether_windhouse (Aetherfern Windhouse) | aether_gust_threading_wheel, aether_spar_bending_jig |
| starweft_lens (Starweft Lens Tower) | starweft_moonphase_dial_stand, starweft_prism_spectroscope_bench |
| nimbus_camp (Nimbus Wayfarer's Camp) | nimbus_altitude_barometer_post, nimbus_waypoint_pennant_rack |
| perch (The Perch Inn) | perch_traveler_cloak_peg_rail, perch_night_sky_tea_trolley |
| kitefen (Kitefen Atelier) | kitefen_wind_knot_tying_frame, kitefen_pigment_paint_pot_shelf |
| zephyr (Zephyr Observatory) | zephyr_orbital_orrery_table, zephyr_meteor_sample_cabinet |

Story details: Cirrus threads gust-silk on a spoked wheel and
bends spars in a clamped jig; Vesper tracks moon phases on a
dial and splits starlight through a prism; Lark reads
altitude gauges under a pennant and racks waypoint flags over
chart tubes; the Perch Inn hangs traveler cloaks by the
north wall and wheels a night-sky tea trolley; Kitefen ties
wind-knots into kite tails and shelves pigment pots under
painted kite diamonds; Zephyr turns an orbital orrery and
keeps domed meteor samples. Blank labels/charts/pages only
(no text/numerals); weather fixed per region, no player
weather bells. 2.5D: props are set dressing inside the fixed
authored camera frame, silhouettes readable from the room
camera.

Placement: existing side/south props and kind furnishings
claim the side and south walls, so all twelve props take the
free north-wall band (z -3.1, scale 0.85) in each room's
gaps — atelier rooms x +-1.9 between the work tables,
observatory rooms x -0.45/1.65 between barrels and lens,
nimbus x -1.9/2.1 clear of cot and table, perch x 0.3/2.6
between inn beds and owl perch cluster — clear of the
north-wall shelves (x +-1.8, z -4.2). Entry corridor
(x -1.4..1.4, z 1.3..4.5) and entry/rest/inspect/chest/
gather/counter spots, resident spot (-3.55, 2.65) and
rootway grate (3, 2.15) stay clear (smoke-checked against
manifest footprints and existing furniture). Colliders on
all 12, sized to footprint. Shared vertex-colour material,
shadow off, no new lights: +2 draw calls per dressed room,
none outdoors (C04.7/C04.8).

Weight: lean by design — avg 27.3 KB / 520 tris per prop (max
36.4 KB / 634 tris, kit budget 1500 tris), pulling kit average
bytes/tris down for the quality ratchet.
