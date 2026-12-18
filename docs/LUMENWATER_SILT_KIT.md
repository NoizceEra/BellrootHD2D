# Lumenwater Silt kit

12 low-poly GLB props in `art/models/lumenwater_silt/` for Chapter IV:
Lumenwater, the Silt Accord and the two-schools energy argument
(story #37 next). Built by the Bellroot Asset Foundry (autonomous
asset cycle, owner-approved 2026-12-17). PLACED 2026-12-18 (Ember placement lane): all 12 props in
Underroot Lumenwater via `story_kit_props.gd`
UNDERROOT_PLANS["underroot_lumenwater"] — accord table/bench/
blank board NW, channel west from the spring, bucket row north,
lectern pair east of the spring, sample shelves + jar rack NE,
Chorling perch + root pipe SW south strip, pool rim + waterwheel
SE. Roads/ports/spring/field notes/enemy spots/sealed exit kept
clear; colliders on board/shelves/pipe/pool/wheel only; shared
vertex-colour material, shadow off, no new lights (12 draw calls
only while Lumenwater streams). Smoke:
`tools/lumenwater_silt_placement_smoke.gd` (484/0); QA shot
`tools/lumenwater_silt_shot.gd`. Not owner art approval.

## Lore / use served
- The argument, never settled: `two_schools_lectern_pair` (brass/root
  lectern vs stone/moss lectern facing across a lumen channel strip,
  same height, same blank books, neither raised above the other) and
  `blank_argument_board` (two equal blank columns split by a brass
  divider, chalk stubs and erasers on both sides equally, nothing
  written). Both schools are presented even-handedly; no winner is
  staged and no energy-source explanation is shown anywhere.
- The Silt Accord: `silt_accord_table` (long table, two facing
  benches, blank accord scroll open under a central lumen jar, equal
  blank books and mugs both sides) and `accord_bench_row` (curved
  bench row for listeners, cushions alternating both schools'
  colours, lumen jars on plinths at both ends).
- Lumenwater work: `lumenwater_channel_segment` (stone channel,
  glowing teal water strip, root banks — tiles end to end),
  `lumen_pool_rim` (stone-rimmed glowing pool, stepping stones),
  `underroot_waterwheel_small` (small wheel in a channel frame,
  lumen drips), `root_pipe_valve` (root pipe over a drip basin,
  brass valve wheel, blank gauge with needle and no markings),
  `lumen_jar_rack` (three tiers of glowing jars).
- Silt keeping: `silt_sample_shelves` (layered-silt jars with blank
  labels, core-sample tubes, blank ledger) and `silt_bucket_row`
  (buckets heaped with layered silt, shovel, sieve, sample jars).
- Chorlings prominent and never caged: `chorling_open_perch_lumen`
  is an open branch + swing + nest bowl over a lumen basin.

No open mystery is answered visually: no energy-source explanation,
blank boards/labels/books/scrolls only, glow shown but never sourced.

## Placement guidance (as placed)
- Suggested cluster: channel segments leading to `lumen_pool_rim`,
  with `underroot_waterwheel_small` and `root_pipe_valve` on the
  channel run; accord cluster (`silt_accord_table`,
  `two_schools_lectern_pair`, `blank_argument_board`,
  `accord_bench_row`) facing the water; shelves/buckets/rack as the
  work edge; perch overhanging the pool or basin.
- Scale 1.1–1.3 per foundry convention; keep roads and the camera
  line clear; colliders on landmarks only (pool rim, shelves, board,
  waterwheel frame, pipe). Channel segments tile along local X.
- Fronts face -Y (game camera): blank labels, board columns, bench
  row opening and lectern books read from the camera side.

## Props
| id | tris | size m (x,y,z) | bytes |
|---|---|---|---|
| lumenwater_channel_segment | 968 | 3.44 × 0.955 × 2.2 | 86004 |
| silt_accord_table | 980 | 3.329 × 1.399 × 2.34 | 77420 |
| two_schools_lectern_pair | 776 | 3.234 × 1.626 × 2.1 | 60584 |
| lumen_jar_rack | 1020 | 2.853 × 2.245 × 1.8 | 73764 |
| silt_sample_shelves | 1440 | 2.948 × 2.65 × 1.9 | 104804 |
| underroot_waterwheel_small | 1208 | 3.113 × 2.492 × 2.2 | 96372 |
| accord_bench_row | 752 | 3.62 × 1.174 × 1.9 | 56608 |
| lumen_pool_rim | 1232 | 3.138 × 1.195 × 2.9 | 105420 |
| silt_bucket_row | 1198 | 3.203 × 1.79 × 1.9 | 92276 |
| root_pipe_valve | 1154 | 3.31 × 2.35 × 2.0 | 88720 |
| blank_argument_board | 692 | 3.043 × 2.595 × 1.8 | 53232 |
| chorling_open_perch_lumen | 1244 | 2.895 × 2.26 × 2.2 | 104540 |

## Build / verify
- Generator: `tools/build_lumenwater_silt.py` (Blender headless,
  procedural primitives only, per-vertex colour, one mesh + ONE
  vertex-colour material `LumenwaterSiltVertex`, tri budget 1500
  asserted, pivot base centre, metres, -Y faces camera).
- Purified with `gltf-transform prune` (gltfpack skipped per slice
  instructions); trimesh-verified: tris match manifest, all < 1500,
  AABB matches manifest, base pivot, COLOR_0 present, 1 mesh /
  1 material per GLB.
- Smoke: `tools/lumenwater_silt_assets_smoke.gd` loads every GLB in
  `art/models/lumenwater_silt/MANIFEST.json` and checks mesh/material
  counts, tris vs manifest and budget, AABB vs manifest, base pivot.
  Run after import:
  `godot --headless --path . --script res://tools/lumenwater_silt_assets_smoke.gd`
  (Godot verification pending coordinator — serialized to avoid
  import contention.)
