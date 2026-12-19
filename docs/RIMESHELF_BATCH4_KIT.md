# Rimeshelf batch 4 kit (lean)

12 lean low-poly GLB props in `art/models/rimeshelf_batch4/` for
the Rimeshelf region (Chapter I, Frozen Peal / Hoarwen; sounds
stay in ice), complementing `rimeshelf_story`, `rimeshelf_batch2`
and `rimeshelf_batch3` without duplicating those kinds. Built by
the Bellroot Asset Foundry (autonomous asset cycle, owner-approved
2026-12-17) and placed at build in `scripts/scenery.gd`
(`RIMESHELF_BATCH4_PLAN`, placement smoke
`tools/rimeshelf_batch4_placement_smoke.gd`). Not owner art
approval.

## Lore / use served
- Chain of whispers: `fox_snow_den_nook` (friendly fox by its snow
  den) and `owl_snow_postbox` (owl over a blank sealed letter,
  nothing written).
- Three cabals as hints only, where a player lingers:
  `moss_bell_snow_shelf` (Quiet Chorus moss bells),
  `chalk_hand_snow_wall` (Hollow Hand chalk handprints),
  `ring_of_ears_snow_post` (Court of Listeners ring of small ears
  over a blank post box).
- Chorlings prominent and never caged: `chorling_ice_ring_perch`
  is an open ice ring with two warm song-lights on an open perch
  bar — no door, no bars, no collider.
- Every chapter ends on a light: `snow_chapter_lantern` (big warm
  lantern cradled in ice, candles in snow) and lit lanterns
  through the kit. Warm-against-cold cozy: soup tripod, hot
  spring steam rocks, pinecone wreath, frozen bubbles, ice steps.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no
Chorling origins. No species-coded villains; cozy, never grim.

## Placement (at build)
- Scale 1.1–1.2, pivot base centre, -Y faces camera; placed in
  the gaps between story/batch-2/batch-3 props, clear of the
  north road, frozen discs, spawns, keep-clear points and the
  camera line (placement smoke asserts footprints, road/camera,
  keep-clear and prior-kit spacing 2.4 m for these compact
  ~2.3 m props on the densely dressed shelf, batch-4 spacing
  >=3.2 m, scale/yaw and collider rules). Tall pieces north of
  the road or west of x=-9; low pieces in the south row.
- Colliders on landmarks only: `moss_bell_snow_shelf`,
  `chalk_hand_snow_wall`, `snow_chapter_lantern`,
  `ice_shelf_stair_steps`; the rest walk-through dressing. Kit
  landmarks cull at 58 m and skip the shadow pass inside
  `landmark()`: 12 draw calls only near Rimeshelf, no new lights.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| fox_snow_den_nook | 652 | 2.321 × 1.27 × 1.8 | 65432 | 32232 |
| moss_bell_snow_shelf | 824 | 2.292 × 1.747 × 1.8 | 75708 | 37464 |
| chalk_hand_snow_wall | 652 | 2.451 × 1.23 × 1.8 | 61916 | 30672 |
| ring_of_ears_snow_post | 770 | 2.242 × 1.897 × 1.8 | 81196 | 39780 |
| chorling_ice_ring_perch | 694 | 2.292 × 2.078 × 1.8 | 67276 | 33204 |
| snow_chapter_lantern | 688 | 2.301 × 1.65 × 1.8 | 67236 | 33288 |
| owl_snow_postbox | 566 | 2.331 × 2.03 × 1.8 | 56816 | 27996 |
| ice_shelf_stair_steps | 436 | 2.275 × 2.261 × 1.9 | 42420 | 21228 |
| snow_soup_tripod | 638 | 2.283 × 1.322 × 1.8 | 65256 | 32028 |
| pinecone_wreath_stand | 844 | 2.233 × 1.99 × 1.8 | 78204 | 38664 |
| frozen_bubble_twigs | 720 | 2.253 × 1.47 × 1.8 | 74904 | 36720 |
| hot_spring_steam_rocks | 736 | 2.331 × 1.31 × 1.86 | 75360 | 37056 |

## Build / verify
- Generator: `tools/build_rimeshelf_batch4.py` (Blender headless,
  procedural primitives only, per-vertex colour, one mesh + ONE
  vertex-colour material `RimeshelfBatch4Vertex`, tri budget 1500
  asserted per prop, pivot base centre, metres, -Y faces
  camera). Lean batch: kit average 685.0 tris (target <=850), so
  the tracked kit average does not rise.
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack `-vpf`,
  quantization declaration stripped after core-type verification;
  tris/bounds/`COLOR_0` asserted preserved):
  811,724 -> 400,332 bytes total (-50.7%).
- Preview sheet viewed and fixed before delivery (moss bells
  enlarged/moved to the shelf front, chapter-lantern glass face
  enlarged): `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/rimeshelf-batch-4-preview-sheet.png`
- Smokes: `tools/rimeshelf_batch4_assets_smoke.gd` and
  `tools/rimeshelf_batch4_placement_smoke.gd`. Run after import
  with Godot 4.7.2 headless.
