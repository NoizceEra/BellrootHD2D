# Storm Crown batch 2 kit

12 low-poly GLB props in `art/models/stormcrown_batch2/` for the
Storm Crown region (lowest coverage), complementing the existing
`stormcrown_story` kit (thunder toll shrine, storm bell post,
lightning rod cluster, rain chain barrel, wind vane post, etc.)
without duplicating those kinds — the suggested rain-barrel chain
and lightning-rod garden were dropped as duplicates of
`rain_chain_barrel` and `lightning_rod_cluster`, replaced by
`rain_gauge_garden` and `boot_and_cloak_drying_rack`. Cozy
storm-weather dressing: rain chimes, a lantern tripod, kite
mending, a wind sock, puddle stepping stones, a festive thunder
drum, a cloud-watching Chorling perch, a rain gauge garden, a
storm-shutter lean-to, an umbrella stand, a boot-and-cloak drying
rack and a dawn-after-storm marker. Built by the Bellroot Asset
Foundry (autonomous asset cycle, owner-approved 2026-12-17).
Placed in `scripts/scenery.gd` (`_stormcrown_batch2`, called from
`_storm()` before the groves; ratchet placement-coverage slice,
2026-12-18). Not owner art approval.

## Lore / use served
- Storm weather as something the village dresses for, mends in and
  celebrates — cozy storybook, never grim, no species-coded
  villains. `thunder_drum_stand` drums the storm in like a guest
  (festive bunting, padded mallets), `kite_mending_bench` patches
  a teal diamond kite, `boot_and_cloak_drying_rack` hangs the
  storm up to dry afterwards.
- Every chapter ends on a light: lit lanterns run through the kit,
  heroed by `storm_lantern_tripod` (waymarker light under a rain
  hood) and `dawn_after_storm_marker` (big lit lantern under a
  rainbow bead arc, plain gold sun disc rising behind, puddle
  catching the light).
- Chorlings prominent and never caged: `cloud_watching_perch` is
  an open branch arch with cloud puffs, open swing perch and nest
  bowl with a warm song-light — no door, no bars.
- `puddle_stepping_stones` makes storm weather crossable: five
  flat stones with ripple rings, reeds, and a small frog sitting
  on the middle stone (chain of whispers, frogs first).

No open mystery is answered visually: no Bell maker/crack, no
energy source (copper is plain decoration, no charge claim), no
XII, no Listener, no wall builder, no Chorling origins. The rain
gauge's tally board is blank; nothing is written anywhere.

## Placement guidance (coordinator)
- Scale 1.1–1.3, pivot base centre, -Y faces camera; keep roads
  and the camera line clear; colliders on landmarks only
  (`storm_lantern_tripod`, `wind_sock_mast`, `cloud_watching_perch`,
  `storm_shutter_lean_to`, `dawn_after_storm_marker`).
- Cluster as a storm-dressing village edge: lean-to + umbrella
  stand + drying rack as the "coming in out of the rain" group,
  chime post / wind sock / rain gauge as weather-watching
  dressing, kite bench and thunder drum as the festive pair,
  stepping stones across a path dip, cloud perch and dawn marker
  as lit focal points. Replace/merge decor, no stacking.

## Placement (2026-12-18, foundry/stormcrown-batch2-placement)
All 12 props placed once via `STORMCROWN_BATCH2_PLAN` in
`scripts/scenery.gd`, scale 1.15–1.25, inside the Storm area
(Rect2(77,-49.5,32,99)), >=4 units from existing observatories,
`storm_rod` glow spots, float rocks, `stormcrown_story`
landmarks and the thundersnoot post, clear of the north/south
roads and the cross road (x~80-82.5); tall pieces north of the
north road or far enough south of it to never hide it, dawn
marker north of the south road. Colliders on the five landmarks
named above only; the rest is walk-through dressing. No new
lights; kit landmarks cull at 58 m and skip shadows.

| id | x | z | scale | collider |
|---|---|---|---|---|
| wind_sock_mast | 91 | -43 | 1.25 | 0.7 |
| cloud_watching_perch | 102 | -45 | 1.2 | 1.0 |
| rain_chime_post | 100 | -19 | 1.15 | — |
| rain_gauge_garden | 94 | -14 | 1.15 | — |
| thunder_drum_stand | 99 | -11 | 1.2 | — |
| kite_mending_bench | 94 | -2 | 1.15 | — |
| storm_shutter_lean_to | 100 | 3 | 1.2 | 1.0 |
| umbrella_stand_cluster | 95 | 6 | 1.15 | — |
| boot_and_cloak_drying_rack | 101 | 10 | 1.15 | — |
| storm_lantern_tripod | 88 | 18 | 1.25 | 0.8 |
| puddle_stepping_stones | 99 | 24 | 1.2 | — |
| dawn_after_storm_marker | 105 | 31 | 1.25 | 1.0 |

Verified by `tools/stormcrown_batch2_placement_smoke.gd`
(manifest coverage, footprint in area, road/camera clearance,
>=4 spacing from existing landmarks and each other, scale/yaw,
collider policy) alongside `tools/stormcrown_batch2_assets_smoke.gd`.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| rain_chime_post | 862 | 2.592 × 2.49 × 1.806 | 81380 | 40096 |
| storm_lantern_tripod | 670 | 2.717 × 2.58 × 1.923 | 67640 | 33052 |
| kite_mending_bench | 810 | 2.836 × 1.135 × 2.067 | 78768 | 38832 |
| wind_sock_mast | 778 | 2.747 × 3.01 × 1.806 | 72604 | 35752 |
| puddle_stepping_stones | 1062 | 3.047 × 0.877 × 2.186 | 115160 | 56292 |
| thunder_drum_stand | 1044 | 2.828 × 2.165 × 1.996 | 102896 | 50064 |
| cloud_watching_perch | 926 | 3.076 × 2.608 × 2.091 | 94712 | 45876 |
| rain_gauge_garden | 860 | 2.535 × 2.058 × 1.873 | 80320 | 39484 |
| storm_shutter_lean_to | 860 | 3.038 × 2.14 × 2.132 | 81380 | 39840 |
| umbrella_stand_cluster | 872 | 2.644 × 2.175 × 1.94 | 84448 | 41112 |
| boot_and_cloak_drying_rack | 1040 | 2.904 × 1.85 × 1.996 | 100424 | 49200 |
| dawn_after_storm_marker | 1132 | 2.83 × 2.48 × 2.022 | 110036 | 53832 |

## Build / verify
- Generator: `tools/build_stormcrown_batch2.py` (Blender headless,
  procedural primitives only, per-vertex colour, one mesh + ONE
  vertex-colour material `StormCrownBatch2Vertex`, tri budget 1500
  asserted, pivot base centre, metres, -Y faces camera).
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack `-vpf`,
  quantization declaration stripped after core-type verification;
  tris/bounds/`COLOR_0` asserted preserved): 1,069,768 → 523,432
  bytes total (-51.1%). Kit average 910 tris / 43,619 bytes per
  prop, under the current kit averages, so `tools/quality_ratchet.py`
  holds with no tracked metric regressed (ledger not edited).
- Smoke: `tools/stormcrown_batch2_assets_smoke.gd` loads every GLB
  in `art/models/stormcrown_batch2/MANIFEST.json` and checks
  mesh/material counts, tris vs manifest and budget, AABB vs
  manifest, base pivot. Run after import:
  `godot --headless --path . --script res://tools/stormcrown_batch2_assets_smoke.gd`
