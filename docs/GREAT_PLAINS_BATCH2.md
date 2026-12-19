# Great Plains batch 2 kit (lean)

12 lean low-poly GLB props in `art/models/great_plains_batch2/` for
the Great Plains / Windgrass Reach road, complementing
`great_plains_story`, `plains_outerwatch` and `eastern_waystation`
without duplicating those kinds. This batch is the whisper-chain
and cabal-motif dressing: a moss-bell roadside shrine, a chalk-hand
road marker, a ring-of-ears milestone, a tall chapter lantern, the
whole chain of whispers as roadside neighbours (frog, turtle, owl,
rat, salamander, fox), an open Chorling wind ring and a waystation
bread oven. Built by the Bellroot Asset Foundry (autonomous asset
cycle, owner-approved 2026-12-17). Placed in
`scripts/underroot/story_kit_props.gd` (`PLAINS_PLANS`, the plains
placement mechanism: 58 m cull, shadow off, shared vertex-colour
material, no new lights). Not owner art approval.

## Lore / use served
- Every chapter ends on a light: `plains_chapter_lantern` is a
  tall lit lantern with two smaller answering lanterns, and lit
  lanterns run through the whole kit.
- Chain of whispers, whole: `frog_whisper_pond_stones` ->
  `turtle_waystation_shade` -> `owl_whisper_lookout_perch` ->
  `rat_courier_cart` -> `salamander_warm_stone_bench` ->
  `fox_roadside_picnic` are neighbourly stops for a whisper being
  passed along the road.
- Cabal motifs, tastefully: moss-wrapped quiet bells on
  `moss_bell_roadside_shrine` (Quiet Chorus), chalk hands pressed
  on `chalk_hand_road_marker` (Hollow Hand), and a ring of eight
  small ears on `ring_of_ears_milestone` (Court of Listeners seal
  mark only — no Listener shown or defined).
- Chorlings prominent and never caged:
  `chorling_open_wind_ring` is an open wooden ring with a cushion
  and warm song-light — no door, no bars. Its streamers, and every
  streamer/pennant in the kit, blow +X with the Windgrass wind.
- Cozy waystation everyday life, never grim, no species-coded
  villains: bread oven with loaves cooling for travellers.

No open mystery is answered visually: no Bell maker/crack, no
energy source (bells, chalk, ears and brass are plain decoration,
no charge claim), no XII, no Listener, no wall builder, no
Chorling origins. Boards and parcel labels are blank, nothing
written.

## Placement (scripts/underroot/story_kit_props.gd)
- Scale 1.15-1.2, pivot base centre, -Y faces camera, yaw ~0 so
  streamers blow +X; both road polylines and the camera line
  clear; colliders on landmarks only (`plains_chapter_lantern`,
  `moss_bell_roadside_shrine`, `chalk_hand_road_marker`,
  `waystation_bread_oven`, `ring_of_ears_milestone`), whisper-chain
  props and the Chorling ring walk-through.
- Great Plains half: chapter lantern (4,-11) tall on the north
  verge east of the owl lookout; moss-bell shrine (-34,22.5),
  chalk-hand marker (-24,23), bread oven (-14,23.5), Chorling
  ring (2,23.5) and ring-of-ears milestone (18,23.5) along the
  quiet south perimeter row — fox camp, SW rest camp, ally
  standards, rooms and hills clear.
- Windgrass half: frog pond (-28,-12.5), turtle shade (-4,-13.5)
  and owl perch (18,-14.5) on the north verge; rat courier cart
  (-36,13), salamander bench (-12,17) and fox picnic (6,19.5) on
  the south-west/central grass — courier station, eastern
  terrace, shrine ring and road band clear.
- Kit landmarks cull at 58 m and skip the shadow pass in
  `story_kit_props._dress()`: 6 draw calls only while each region
  is streamed, no new lights. Replace/merge decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes built | bytes packed |
|---|---|---|---|---|
| moss_bell_roadside_shrine | 830 | 2.828 × 1.865 × 1.9 | 81032 | 39664 |
| chalk_hand_road_marker | 484 | 2.758 × 1.63 × 1.9 | 48328 | 23784 |
| ring_of_ears_milestone | 708 | 2.253 × 2.28 × 1.9 | 66480 | 32812 |
| plains_chapter_lantern | 786 | 2.627 × 2.71 × 1.9 | 75484 | 36640 |
| frog_whisper_pond_stones | 670 | 2.503 × 0.945 × 1.9 | 70748 | 34624 |
| turtle_waystation_shade | 740 | 2.658 × 1.48 × 1.906 | 77852 | 37804 |
| owl_whisper_lookout_perch | 688 | 2.296 × 2.7 × 1.9 | 71824 | 35212 |
| rat_courier_cart | 824 | 2.83 × 1.49 × 1.9 | 85820 | 41668 |
| salamander_warm_stone_bench | 812 | 2.48 × 1.01 × 1.9 | 83216 | 39436 |
| fox_roadside_picnic | 702 | 2.78 × 1.25 × 1.9 | 73128 | 35656 |
| chorling_open_wind_ring | 588 | 2.336 × 2.095 × 1.9 | 58548 | 28732 |
| waystation_bread_oven | 658 | 2.611 × 2.09 × 1.9 | 67256 | 33124 |

## Build / verify
- Generator: `tools/build_great_plains_batch2.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material `GreatPlainsBatch2Vertex`,
  tri budget 1500 asserted, pivot base centre, metres, -Y faces
  camera).
- Purified: gltf-transform `prune`, then packed at build with
  `tools/pack_kit_glbs.py` (gltfpack `-vpf`, quantization
  declaration stripped after core-type verification;
  tris/bounds/`COLOR_0` asserted preserved): 713,172 pruned ->
  419,156 packed bytes (-41.2%; 859,716 built -> 419,156,
  -51.2% overall). Kit average 708 tris / 34,930 packed bytes
  per prop (lean target avg <=750 tris), pulling the kit-average
  ratchet dimensions down.
- Preview sheet viewed and fixed before delivery (turtle head
  hidden behind its lantern, cart bed floating, oven smoke
  detached, chapter pennant read as a spike):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/great-plains-batch-2-preview-sheet.png`
- Smoke: `tools/great_plains_batch2_assets_smoke.gd` loads every
  GLB in `art/models/great_plains_batch2/MANIFEST.json` and checks
  mesh/material counts, tris vs manifest and budget, AABB vs
  manifest, base pivot. Placement smoke:
  `tools/great_plains_batch2_placement_smoke.gd`. Run after
  import:
  `godot --headless --path . --script res://tools/great_plains_batch2_assets_smoke.gd`
