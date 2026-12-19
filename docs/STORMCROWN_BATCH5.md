# Storm Crown batch 5 kit (lean)

12 lean low-poly GLB props in `art/models/stormcrown_batch5/` for
the Storm Crown region, complementing `stormcrown_story`,
`stormcrown_batch2`, `stormcrown_batch3` and `stormcrown_batch4`
without duplicating those kinds. This batch is the whisper-chain
and cabal-motif dressing: a moss-bell shelf, a chalk-hand storm
wall, a ring-of-ears seal post, a tall chapter lantern, a fox
whisper den, a turtle rain shelter, a rat post box, an open
Chorling storm ring perch, a thunder soup tripod, a wind harp
frame, a puddle boat dock and a pinwheel storm garden. Built by
the Bellroot Asset Foundry (autonomous asset cycle,
owner-approved 2026-12-17). Placed in `scripts/scenery.gd`
(`STORMCROWN_BATCH5_PLAN`). Not owner art approval.

## Lore / use served
- Every chapter ends on a light: `storm_chapter_lantern` is a
  tall lit lantern with two smaller answering lanterns, and lit
  lanterns run through the whole kit, including the puddle
  boat's own small lantern.
- Chain of whispers: `fox_whisper_den_nook` (round fox at its
  open den), `turtle_rain_shelter` (big turtle sheltering two
  stools under its shell and a leaf canopy) and
  `rat_post_storm_box` (rat postie with satchel on the post
  box) are neighbourly stops for a whisper being passed along.
- Cabal motifs, tastefully: moss-wrapped quiet bells on
  `moss_bell_storm_shelf` (Quiet Chorus), chalk hands pressed
  on `chalk_hand_storm_wall` (Hollow Hand), and a ring of
  eight small ears on `ring_of_ears_storm_post` (Court of
  Listeners seal mark only — no Listener shown or defined).
- Chorlings prominent and never caged:
  `chorling_storm_ring_perch` is an open wooden ring with a
  cushion and warm song-light — no door, no bars.
- Cozy storm-keeper everyday life, never grim, no
  species-coded villains: soup tripod, wind harp, puddle boat
  dock, pinwheel garden.

No open mystery is answered visually: no Bell maker/crack, no
energy source (bells, chalk, ears and brass are plain
decoration, no charge claim), no XII, no Listener, no wall
builder, no Chorling origins. Notice boards and letters are
blank, nothing written.

## Placement (scripts/scenery.gd)
- Scale 1.15–1.2, pivot base centre, -Y faces camera; roads
  (cross road x~80–82.5, long roads z~±36) and the camera line
  clear; colliders on landmarks only (`moss_bell_storm_shelf`,
  `chalk_hand_storm_wall`, `storm_chapter_lantern`).
- Far north: chapter lantern (90,-47), wind harp (101,-46),
  fox den (88,-41.5) — clear of the Thunder Toll shrine,
  lightning rod cluster and north storm bell post. Mid-north/
  east: chalk-hand wall (93,-24), moss-bell shelf (86,-15.5),
  ring-of-ears post (107,-8). Mid: rat post box (101,12.5),
  turtle shelter (86,17). South-east: Chorling ring (85,27),
  soup tripod (107,27.5). Far south: puddle boat dock
  (92,47.5), pinwheel garden (101,47) — clear of the batch4
  row (z~41-43) and storm rod (92,44). Kit landmarks cull at
  58 m and skip the shadow pass inside `landmark()`: 12 draw
  calls only near Storm Crown, no new lights. Replace/merge
  decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| moss_bell_storm_shelf | 926 | 2.616 × 1.9 × 1.9 | 90136 | 43840 |
| chalk_hand_storm_wall | 516 | 2.671 × 1.75 × 1.9 | 51496 | 25172 |
| ring_of_ears_storm_post | 708 | 2.223 × 2.43 × 1.9 | 67448 | 32812 |
| storm_chapter_lantern | 830 | 2.373 × 2.65 × 1.9 | 79532 | 38584 |
| fox_whisper_den_nook | 634 | 2.708 × 1.25 × 1.937 | 66668 | 32500 |
| turtle_rain_shelter | 636 | 2.647 × 1.73 × 1.968 | 65864 | 31896 |
| rat_post_storm_box | 582 | 2.336 × 2.15 × 1.9 | 59292 | 28696 |
| chorling_storm_ring_perch | 656 | 2.336 × 2.095 × 1.9 | 65296 | 31776 |
| thunder_soup_tripod | 768 | 2.474 × 2.1 × 1.9 | 77216 | 37732 |
| wind_harp_frame | 772 | 2.616 × 2.04 × 1.9 | 76440 | 37276 |
| puddle_boat_dock | 606 | 2.616 × 0.97 × 1.9 | 60400 | 29200 |
| pinwheel_storm_garden | 840 | 2.616 × 2.083 × 1.9 | 86100 | 41884 |

## Build / verify
- Generator: `tools/build_stormcrown_batch5.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material `StormCrownBatch5Vertex`,
  tri budget 1500 asserted, pivot base centre, metres, -Y
  faces camera).
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack
  `-vpf`, quantization declaration stripped after core-type
  verification; tris/bounds/`COLOR_0` asserted preserved):
  845,888 → 411,368 bytes total (-51.4%). Kit average 706
  tris / 34,281 packed bytes per prop (lean target avg ≤850
  tris).
- Preview sheet viewed and fixed before delivery (turtle head
  lost against shell, rat postie too small on the lid, soup
  steam read as cubes, puddle boat too small):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/stormcrown-batch-5-preview-sheet.png`
- Smoke: `tools/stormcrown_batch5_assets_smoke.gd` loads every
  GLB in `art/models/stormcrown_batch5/MANIFEST.json` and checks
  mesh/material counts, tris vs manifest and budget, AABB vs
  manifest, base pivot. Placement smoke:
  `tools/stormcrown_batch5_placement_smoke.gd`. Run after
  import:
  `godot --headless --path . --script res://tools/stormcrown_batch5_assets_smoke.gd`
