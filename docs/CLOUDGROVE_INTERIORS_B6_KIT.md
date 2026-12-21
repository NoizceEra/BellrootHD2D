# Cloudgrove interiors kit, batch 6 (perch + zephyr)

12 props, 6 per room, built and placed in the same slice.
Generator: `tools/build_cloudgrove_interiors_b6.py` (Blender
headless; packs to the `tools/pack_kit_glbs.py` format in-script:
quantized normals/COLOR_0, no UVs). Assets:
`art/models/cloudgrove_interiors_b6/` (+ `MANIFEST.json`).
Placement: `scripts/cloudgrove_b6_interior_props.gd`, hooked
from `Interiors._room` so props stream with their room. Smoke:
`tools/cloudgrove_b6_placement_smoke.gd`. Shot:
`tools/cloudgrove_b6_rooms_shot.gd`.

The two 6-GLB thinnest-tier sky rooms per the placement b15
audit (b1 pair + b5 north pair + thin-room pair each; b2/b3
placed none here). Each room distinct by keeper trade (owl
sky identity) and palette — perch warm amber `c98a5a` / pale
`f2d8a8` with kite teal, zephyr indigo `5a6ab8` / pale
`c8d4f4` with star violet — silhouettes distinct from the
existing counter/roost bunk/cloak rail/tea trolley/owl
cluster/chorling perch and chart table/telescope/orrery/
meteor cabinet/easel/lens cradle — no generic furniture set:

| Room | Keeper | Props |
|---|---|---|
| perch | Cirro | perch_sway_bed_ladder_stand, perch_breakfast_cauldron_stand, perch_wind_arrival_board, perch_luggage_saddle_rack, perch_feather_quilt_mending_bench, perch_chorling_lamp_ladder |
| zephyr | Aster | zephyr_missing_year_blank_frame, zephyr_windscript_listening_horn_stand, zephyr_star_drift_abacus_rack, zephyr_lens_frost_cover_cradle, zephyr_chart_weight_press, zephyr_night_watch_perch_rail |

Story details: Cirro hangs a sway-bed for guests who love the
sway, serves breakfast from the cauldron, pins wind pennants
for arrivals, racks traveler packs and boots, mends feather
quilts, and leaves lamps lit on a ladder for chorlings who
roost under the eaves; Aster frames the missing year as an
empty ring on the drift chart (gap left honestly blank),
listens to windscript through horns, tallies star drift on an
abacus, cradles lens frost covers, presses charts under brass
weights, and keeps a night-watch owl perch. Blank labels/
pages/charts only (no text/numerals); weather fixed per
region, no player weather bells. 2.5D: props are set dressing
inside the fixed authored camera frame, silhouettes readable
from the room camera.

Placement: perch west wall z -1.3/0.9, east wall z -2.3
(scale 0.65, between owl cluster and counter) / 1.55 (scale
0.7), south flanks (-2.3,3.75)/(2.9,3.75); zephyr north side
walls z -3.3, mid side walls z 0.78/0.85 (scale 0.6/0.7,
between thin pair and chart table/telescope), south flanks
(-2.2,3.9 scale 0.75)/(2.9,3.75). Beds, counter, hospitality
table/patrons, roost bunk, Cirro (2.4,-0.6), code lens/
barrels/chart panel, entry corridor (x -1.4..1.4) and
entry/rest/inspect/chest/gather/counter spots stay clear
(smoke-checked against manifest footprints, existing furniture
and sibling props; smoke also source-locks the
`Interiors._room` hook line). Colliders on all 12, sized to
footprint. Shared vertex-colour material, shadow off, no new
lights: +6 draw calls per dressed room, none outdoors
(C04.7/C04.8).

Weight: lean by design — avg 22.7 KB / 416 tris per prop (max
38.7 KB / 636 tris, kit budget 1500 tris), pulling kit average
bytes/tris down for the quality ratchet.
