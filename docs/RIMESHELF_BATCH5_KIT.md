# Rimeshelf batch 5 kit (lean)

12 lean low-poly GLB props in `art/models/rimeshelf_batch5/` for
the Rimeshelf region (Chapter I, Frozen Peal / Hoarwen; sounds
stay in ice), complementing `rimeshelf_story`, `rimeshelf_batch2`,
`rimeshelf_batch3` and `rimeshelf_batch4` without duplicating
those kinds. Built by the Bellroot Asset Foundry (autonomous
asset cycle, owner-approved 2026-12-17) and placed at build in
`scripts/scenery.gd` (`RIMESHELF_BATCH5_PLAN`, placement smoke
`tools/rimeshelf_batch5_placement_smoke.gd`). Not owner art
approval.

## Lore / use served
- Chain of whispers: `rat_snow_tunnel_gate` (friendly rat at a
  snow tunnel mouth with a blank sealed scroll tube),
  `salamander_ember_rock_nook` (spotted salamander basking on a
  warm ember rock), `owl_letter_snow_desk` (owl over a blank
  sealed letter, nothing written) and `fox_scarf_snow_stand`
  (russet fox-tail scarf with cream tip).
- Three cabals as hints only, where a player lingers:
  `moss_bell_snow_chime_frame` (Quiet Chorus moss bells),
  `chalk_hand_snowman_pair` (Hollow Hand chalk-white hands),
  `ear_ring_snow_bench` (Court of Listeners ring of small ears
  over a bench).
- Chorlings prominent and never caged: `chorling_snow_arch_perch`
  is an open walk-under ice arch with two warm song-lights on an
  open perch bar on top — no door, no bars, no collider.
- Every chapter ends on a light: `snow_light_beacon_cairn` (big
  warm lantern on a stacked-stone cairn, candles in snow) and
  lit lanterns through the kit. Warm-against-cold cozy: aurora
  ice mirror, snowball bunting stack, frozen berry bush.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no
Chorling origins. No species-coded villains; cozy, never grim.

## Placement (at build)
- Scale 1.15–1.2, pivot base centre, -Y faces camera; placed in
  the remaining gaps between story/batch-2/batch-3/batch-4
  props, clear of the north road, frozen discs, spawns,
  keep-clear points and the camera line (placement smoke asserts
  footprints, road/camera, keep-clear and prior-kit spacing
  2.4 m for these compact ~2.3 m props on the densely dressed
  shelf, batch-5 spacing >=3.2 m, scale/yaw and collider
  rules). Tall pieces north of the road or west of x=-9; low
  pieces in the south row.
- Colliders on landmarks only: `moss_bell_snow_chime_frame`,
  `ear_ring_snow_bench`, `snow_light_beacon_cairn`,
  `ice_mirror_aurora_panel`; the rest walk-through dressing.
  Kit landmarks cull at 58 m and skip the shadow pass inside
  `landmark()`: 12 draw calls only near Rimeshelf, no new
  lights.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| rat_snow_tunnel_gate | 728 | 2.283 × 1.143 × 1.8 | 74164 | 36408 |
| salamander_ember_rock_nook | 630 | 2.283 × 0.86 × 1.8 | 64436 | 31624 |
| moss_bell_snow_chime_frame | 726 | 2.283 × 1.89 × 1.8 | 66684 | 33036 |
| chalk_hand_snowman_pair | 996 | 2.361 × 1.66 × 1.8 | 97536 | 47872 |
| ear_ring_snow_bench | 900 | 2.324 × 1.705 × 1.8 | 95260 | 45600 |
| chorling_snow_arch_perch | 624 | 2.283 × 2.025 × 1.8 | 61052 | 30144 |
| snow_light_beacon_cairn | 514 | 2.301 × 2.28 × 1.8 | 51324 | 25284 |
| owl_letter_snow_desk | 574 | 2.319 × 1.975 × 1.8 | 58016 | 28404 |
| fox_scarf_snow_stand | 526 | 2.233 × 1.498 × 1.8 | 50684 | 25116 |
| ice_mirror_aurora_panel | 412 | 2.283 × 1.73 × 1.8 | 40500 | 20108 |
| snowball_bunting_stack | 986 | 2.361 × 2.01 × 1.8 | 101500 | 49716 |
| frozen_berry_bush_lantern | 972 | 2.233 × 1.42 × 1.8 | 102476 | 50232 |

## Build / verify
- Generator: `tools/build_rimeshelf_batch5.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material `RimeshelfBatch5Vertex`,
  tri budget 1500 asserted per prop, pivot base centre, metres,
  -Y faces camera). Lean batch: kit average 715.7 tris (target
  <=750), so the tracked kit average does not rise.
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack
  `-vpf`, quantization declaration stripped after core-type
  verification; tris/bounds/`COLOR_0` asserted preserved):
  863,632 -> 423,544 bytes total (-51.0%).
- Preview sheet viewed before delivery:
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/rimeshelf-batch-5-preview-sheet.png`
- Smokes: `tools/rimeshelf_batch5_assets_smoke.gd` and
  `tools/rimeshelf_batch5_placement_smoke.gd`. Run after import
  with Godot 4.7.2 headless.
