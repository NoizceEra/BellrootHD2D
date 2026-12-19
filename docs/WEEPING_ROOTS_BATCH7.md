# Weeping Roots batch 7 kit (lean)

12 lean low-poly GLB props in `art/models/weeping_roots_batch7/` for
the Weeping Roots region, complementing `weeping_roots_story`,
`weeping_roots_batch2`–`weeping_roots_batch6` without duplicating
those kinds. Rain-soaked rootside depth: drip chimes, a rain
mirror, moss bells, an ember shelf, barrels, a plank span, fern
crowns, a hollow-log shelter, stepping discs, a lantern cradle,
an open Chorling perch and a blank waymarker. Built by the
Bellroot Asset Foundry (autonomous asset cycle, owner-approved
2026-12-17). Placed in `scripts/scenery.gd`
(`WEEPING_ROOTS_BATCH7_PLAN`). Not owner art approval.

## Lore / use served
- Quiet Chorus hint, no reveal: `moss_bell_post_pair` hangs two
  moss-wrapped quiet bells over a shared drip basin.
- Whisper chain warm link: `salamander_ember_rain_shelf`.
- Chorlings prominent and never caged:
  `chorling_rain_bough_perch` is an open leaning bough with a
  cushion and warm song-light — no door, no bars.
- Every chapter ends on a light: `lantern_root_cradle` cradles a
  big lit lantern in root arms, and lit lanterns run through
  the whole kit.
- Rain-soaked depth: `root_arch_drip_chimes`,
  `rain_mirror_stone_circle`, `root_gutter_barrel_row`,
  `root_bridge_plank_span`, `dripping_fern_crown_cluster`,
  `hollow_log_rain_shelter`, `stepping_root_disc_path`,
  `blank_root_waymarker` (boards blank, nothing written).
- Cozy storybook, never grim, no species-coded villains.

No open mystery is answered visually: no Bell maker/crack, no
energy source (bells, brass and ember stones are plain
decoration, no charge claim), no XII, no Listener, no wall
builder, no Chorling origins.

## Placement (scripts/scenery.gd)
- Scale 1.15, pivot base centre, -Y faces camera; roads (cross
  road x~22, south road z~36–38.8) and the camera line clear;
  colliders on landmarks only (`moss_bell_post_pair`,
  `root_gutter_barrel_row`, `hollow_log_rain_shelter`,
  `lantern_root_cradle`, `chorling_rain_bough_perch`), feet
  only on `root_arch_drip_chimes` and `root_bridge_plank_span`
  (walk-through open).
- Root arch (40.5,27), rain mirror (-6,39.5), moss bell pair
  (45.5,33.5), salamander shelf (22.5,39.5), barrel row
  (30,41.5), bridge span (12,47.5), fern crowns (7.5,44), hollow
  log (58,44.5), stepping discs (61.5,41.5), lantern cradle
  (39,35), Chorling perch (58.5,34.5), waymarker (-15.5,47.5)
  — clear of story/batch2–6 rows and authored points
  (placement smoke KEEP_CLEAR). Kit landmarks cull at 58 m and
  skip the shadow pass inside `landmark()`: 12 draw calls only
  near Weeping Roots, no new lights.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| root_arch_drip_chimes | 668 | 3.195 × 1.98 × 1.9 | 62104 | 30772 |
| rain_mirror_stone_circle | 562 | 2.44 × 0.744 × 1.9 | 55312 | 27256 |
| moss_bell_post_pair | 724 | 2.534 × 1.885 × 1.9 | 70092 | 34468 |
| salamander_ember_rain_shelf | 680 | 2.44 × 1.055 × 1.9 | 73272 | 34444 |
| root_gutter_barrel_row | 820 | 2.674 × 1.76 × 1.9 | 76480 | 37804 |
| root_bridge_plank_span | 540 | 2.954 × 1.0 × 2.3 | 52860 | 26148 |
| dripping_fern_crown_cluster | 936 | 2.853 × 1.028 × 1.975 | 95228 | 46060 |
| hollow_log_rain_shelter | 540 | 2.754 × 1.503 × 1.9 | 51836 | 25684 |
| stepping_root_disc_path | 680 | 2.603 × 0.744 × 1.9 | 65260 | 31444 |
| lantern_root_cradle | 602 | 2.316 × 1.842 × 1.9 | 58052 | 28576 |
| chorling_rain_bough_perch | 492 | 2.316 × 2.13 × 1.9 | 50144 | 24316 |
| blank_root_waymarker | 504 | 2.304 × 1.9 × 1.9 | 49236 | 24024 |

## Build / verify
- Generator: `tools/build_weeping_roots_batch7.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material `WeepingRootsBatch7Vertex`,
  tri budget 1500 asserted, pivot base centre, metres, -Y
  faces camera).
- Purified at build: glTF-Transform `prune` (drops unused
  TEXCOORD_0), then `tools/pack_kit_glbs.py` (gltfpack
  `-vpf` only, never `-cc`/quantization; quantization
  declaration stripped after core-type verification;
  tris/bounds/`COLOR_0` asserted preserved):
  759,876 → 370,996 bytes total
  (-51.2%). Kit average
  646 tris / 30,916 packed bytes per prop
  (lean targets avg ≤750 tris, ≤40 KB packed — both pull the
  kit averages down; see quality ledger).
- Preview sheet viewed before delivery (all 12 read clearly:
  chime arch, rain mirror, moss bells, salamander shelf,
  barrels, plank span, fern crowns, hollow log, stepping
  discs, lantern cradle, open perch, blank waymarker):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/weeping-roots-batch-7-preview-sheet.png`
- Smoke: `tools/weeping_roots_batch7_assets_smoke.gd` loads
  every GLB in `art/models/weeping_roots_batch7/MANIFEST.json`
  and checks mesh/material counts, tris vs manifest and
  budget, AABB vs manifest, base pivot. Placement smoke:
  `tools/weeping_roots_batch7_placement_smoke.gd`. Run after
  import:
  `godot --headless --path . --script res://tools/weeping_roots_batch7_assets_smoke.gd`
