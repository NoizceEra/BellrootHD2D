# Storm Crown batch 3 kit (lean)

12 lean low-poly GLB props in `art/models/stormcrown_batch3/` for
the Storm Crown region, complementing `stormcrown_story` and
`stormcrown_batch2` without duplicating those kinds — rain gauge,
kite mending, rain chimes, wind sock, lightning rods, rain chain
barrel and cloud perch already exist there, so this batch is the
storm-keeper's everyday dressing instead: a storm jar shelf, a
puddle mirror basin, an anemometer cup post, a kite spool bench,
an open Chorling rain perch, a boot wash trough, a barometer
kiosk, a storm flag gate, a cloud wool cart, a hailstone sorting
table, a wind ribbon fence and a thunder tea cart. Built by the
Bellroot Asset Foundry (autonomous asset cycle, owner-approved
2026-12-17). Ships UNPLACED: coordinator places in
`scripts/scenery.gd` (this slice does not edit scenery).
Not owner art approval.

## Lore / use served
- Storm weather as something the village keeps house with, cozy
  storybook, never grim, no species-coded villains:
  `boot_wash_trough` washes the mud off, `thunder_tea_cart` serves
  tea through the thunder, `hailstone_sorting_table` sorts the
  hail by size like a harvest.
- Every chapter ends on a light: lit lanterns run through the kit,
  including the tea cart's own cart lantern.
- Chorlings prominent and never caged: `chorling_rain_perch` is
  an open branch with a leaf-umbrella canopy, open swing perch and
  nest bowl with a warm song-light — no door, no bars.
- Weather-watching dressing: `anemometer_cup_post`,
  `barometer_kiosk` and `wind_ribbon_fence` read the wind three
  neighbourly ways; dials are blank ticks only, nothing written.

No open mystery is answered visually: no Bell maker/crack, no
energy source (storm jars and copper are plain decoration, no
charge claim), no XII, no Listener, no wall builder, no Chorling
origins.

## Placement guidance (coordinator)
- Scale 1.1–1.3, pivot base centre, -Y faces camera; keep roads
  and the camera line clear; colliders on landmarks only
  (`storm_jar_shelf`, `anemometer_cup_post`, `barometer_kiosk`,
  `storm_flag_gate`, `thunder_tea_cart`).
- Cluster as storm-keeper village dressing: jar shelf + barometer
  kiosk + anemometer as the weather-watching corner, tea cart +
  flag gate + ribbon fence as the festive pair/trio, boot trough
  by a door, kite spool bench near the batch-2 kite mending bench,
  Chorling rain perch near the cloud-watching perch, cloud wool
  cart and hailstone table as market dressing, puddle mirror basin
  as a quiet focal point. Replace/merge decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| storm_jar_shelf | 960 | 2.437 × 2.125 × 1.725 | 95524 | 46564 |
| puddle_mirror_basin | 570 | 2.557 × 0.85 × 1.84 | 58344 | 28984 |
| anemometer_cup_post | 614 | 2.437 × 2.55 × 1.734 | 59484 | 29128 |
| kite_spool_bench | 696 | 2.73 × 2.4 × 1.901 | 65148 | 32368 |
| chorling_rain_perch | 662 | 2.535 × 2.17 × 1.813 | 66376 | 32536 |
| boot_wash_trough | 600 | 2.632 × 1.297 × 1.882 | 59484 | 29164 |
| barometer_kiosk | 768 | 2.437 × 2.08 × 1.905 | 72900 | 35808 |
| storm_flag_gate | 956 | 2.984 × 2.31 × 1.901 | 93720 | 45808 |
| cloud_wool_cart | 724 | 2.775 × 1.976 × 1.914 | 73764 | 36136 |
| hailstone_sorting_table | 772 | 2.646 × 1.19 × 1.9 | 84488 | 41368 |
| wind_ribbon_fence | 968 | 3.12 × 1.48 × 1.806 | 99800 | 48772 |
| thunder_tea_cart | 1014 | 2.736 × 2.17 × 1.901 | 96008 | 47116 |

## Build / verify
- Generator: `tools/build_stormcrown_batch3.py` (Blender headless,
  procedural primitives only, per-vertex colour, one mesh + ONE
  vertex-colour material `StormCrownBatch3Vertex`, tri budget 1500
  asserted, pivot base centre, metres, -Y faces camera).
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack `-vpf`,
  quantization declaration stripped after core-type verification;
  tris/bounds/`COLOR_0` asserted preserved): 925,040 → 453,752
  bytes total (-50.9%). Kit average 775 tris / 37,812
  packed bytes per prop (lean target avg ≤850 tris).
- Preview sheet viewed and fixed before delivery (jar lids through
  shelf roof, trough water covered by rim, barometer dial shaded,
  cart wheels arch-like, tea canopy flat):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/stormcrown-batch-3-preview-sheet.png`
- Smoke: `tools/stormcrown_batch3_assets_smoke.gd` loads every GLB
  in `art/models/stormcrown_batch3/MANIFEST.json` and checks
  mesh/material counts, tris vs manifest and budget, AABB vs
  manifest, base pivot. Run after import:
  `godot --headless --path . --script res://tools/stormcrown_batch3_assets_smoke.gd`
