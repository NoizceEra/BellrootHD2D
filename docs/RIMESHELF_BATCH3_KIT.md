# Rimeshelf batch 3 kit (lean)

12 lean low-poly GLB props in `art/models/rimeshelf_batch3/` for
the Rimeshelf region (Chapter I, Frozen Peal / Hoarwen; sounds
stay in ice), complementing `rimeshelf_story` and
`rimeshelf_batch2` without duplicating those kinds — frost bell
post, ice lantern, snow cairn, chime frame, sled bench, snowshoe
rack, wool line, kettle hearth and Chorling snow perch already
exist there, so this batch is snow-day village dressing instead:
a snow-figure pair, a mitten drying tree, a frost-bell garland
arch, a whisper jar shelf, an owl whisper roost, a cocoa sled
cart, an ice-skate bench, a path-sand barrel set, an aurora
lookout stand, an icicle harvest ladder, a seed-bell feeder post
and an open Chorling snow swing. Built by the Bellroot Asset
Foundry (autonomous asset cycle, owner-approved 2026-12-17) and
placed at build in `scripts/scenery.gd`
(`RIMESHELF_BATCH3_PLAN`, placement smoke
`tools/rimeshelf_batch3_placement_smoke.gd`). Not owner art
approval.

## Lore / use served
- Sounds stay in ice: `whisper_jar_shelf` holds sealed keepsake
  jars of plain coloured glass (no claim about contents) and
  `frost_bell_garland_arch` hangs frost bells over the north
  trail; `owl_whisper_roost` puts two owls on an open branch,
  ready to pass a whisper along the chain of whispers.
- Cozy storybook, never grim: snow figures, drying mittens, a
  cocoa sled, skates lined up on a bench, seed bells for winter
  birds, sanded paths so nobody slips.
- Every chapter ends on a light: lit lanterns run through the
  kit. Chorlings prominent and never caged:
  `chorling_snow_swing` is an open rope swing with a warm
  song-light resting on the seat — no door, no bars.
- `aurora_lookout_stand` is plain sky-watching: brass telescope
  and a blank star-chart board with dot stars only, nothing
  written.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no
Chorling origins.

## Placement (at build)
- Scale 1.15–1.2, pivot base centre, -Y faces camera; roads,
  frozen discs, spawns, story/batch-2 props and the camera line
  kept clear (placement smoke asserts footprints, keep-clear
  points, batch-2 spacing, disc clearance, scale/yaw and
  collider rules). Tall pieces sit north of the road, far south
  of it, or west of x=-9.
- Colliders on landmarks only: `owl_whisper_roost`,
  `whisper_jar_shelf`, `aurora_lookout_stand`, `cocoa_sled_cart`;
  `frost_bell_garland_arch` feet only (walk-under open); the
  rest walk-through dressing. Kit landmarks cull at 58 m and
  skip the shadow pass inside `landmark()`: 12 draw calls only
  near Rimeshelf, no new lights. Replace/merge decor, no
  stacking.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| snow_figure_pair | 1002 | 2.451 × 2.02 × 1.9 | 100748 | 49332 |
| mitten_drying_tree | 820 | 2.262 × 1.891 × 1.8 | 81312 | 39360 |
| frost_bell_garland_arch | 1302 | 2.941 × 2.185 × 1.9 | 120820 | 59416 |
| whisper_jar_shelf | 934 | 2.312 × 2.217 × 1.8 | 89476 | 44124 |
| owl_whisper_roost | 860 | 2.351 × 2.33 × 1.9 | 87360 | 42720 |
| cocoa_sled_cart | 766 | 2.484 × 1.435 × 2.022 | 71812 | 35304 |
| ice_skate_bench | 520 | 2.491 × 1.12 × 1.9 | 50812 | 25080 |
| path_sand_barrel_set | 696 | 2.463 × 1.198 × 1.93 | 67900 | 33456 |
| aurora_lookout_stand | 598 | 2.492 × 2.234 × 1.9 | 55516 | 27468 |
| icicle_harvest_ladder | 604 | 2.501 × 2.098 × 1.9 | 55608 | 27512 |
| seed_bell_feeder_post | 762 | 2.292 × 2.091 × 1.8 | 73668 | 36252 |
| chorling_snow_swing | 614 | 2.512 × 2.091 × 1.9 | 58604 | 29004 |

## Build / verify
- Generator: `tools/build_rimeshelf_batch3.py` (Blender headless,
  procedural primitives only, per-vertex colour, one mesh + ONE
  vertex-colour material `RimeshelfBatch3Vertex`, tri budget 1500
  asserted per prop, pivot base centre, metres, -Y faces
  camera). Lean batch: kit average 789.8
  tris (target ≤850), so the tracked kit average does not rise.
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack `-vpf`,
  quantization declaration stripped after core-type verification;
  tris/bounds/`COLOR_0` asserted preserved):
  913,636 → 449,028 bytes total
  (-50.9%). `gltf-transform inspect` run on
  `snow_figure_pair` before packing; trimesh re-verified tris
  and bounds for all 12 after packing.
- Preview sheet viewed and fixed before delivery (oversized
  snow caps on arch/shelf/cocoa sled/swing shrunk, snow-figure
  and owl bodies given rounder spheres):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/rimeshelf-batch-3-preview-sheet.png`
- Smokes: `tools/rimeshelf_batch3_assets_smoke.gd` (mesh/material
  counts, tris vs manifest and budget, AABB vs manifest, base
  pivot) and `tools/rimeshelf_batch3_placement_smoke.gd` (all 12
  placed once, footprints clear of roads/keep-clear/batch-2/
  discs/each other, scale/yaw, collider rules). Run after
  import with Godot 4.7.2 headless.
