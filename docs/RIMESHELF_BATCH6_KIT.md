# Rimeshelf batch 6 kit (lean, compact)

12 lean compact low-poly GLB props in
`art/models/rimeshelf_batch6/` for the Rimeshelf region
(Chapter I, Frozen Peal / Hoarwen; sounds stay in ice),
complementing `rimeshelf_story`, `rimeshelf_batch2`,
`rimeshelf_batch3`, `rimeshelf_batch4` and `rimeshelf_batch5`
without duplicating those kinds. Built by the Bellroot Asset
Foundry (autonomous asset cycle, owner-approved 2026-12-17)
and placed at build in `scripts/scenery.gd`
(`RIMESHELF_BATCH6_PLAN`, placement smoke
`tools/rimeshelf_batch6_placement_smoke.gd`). Not owner art
approval.

## Lore / use served
- Frozen Peal, sound stays in ice: `frozen_sound_arc_sculpture`
  (concentric ice arcs holding a small bell and held light),
  `icicle_organ_pipe_frame` (graduated icicle pipes),
  `thaw_drip_bell_basin` (bells dripping meltwater).
- Chain of whispers completed: `frog_frozen_pond_choir`
  (first voice, singing on a frozen pond) and
  `turtle_lantern_sled` (scarfed turtle hauling lanterns);
  rat/salamander/owl/fox came in batch 5.
  `whisper_trail_signpost` carries blank arrow signs and
  pawprints (nothing written).
- Three cabals as hints only, where a player lingers:
  `moss_bell_thaw_cradle` (Quiet Chorus moss bells),
  `chalk_hand_ice_window` (Hollow Hand chalk-white handprints
  in frost), `ear_ring_thaw_wreath` (Court of Listeners ring
  of small ears).
- Chorlings prominent and never caged:
  `chorling_thaw_bough_perch` is an open leaning bough with
  two warm song-lights resting on top — no door, no bars, no
  collider.
- Every chapter ends on a light: `lantern_meltpond_raft` and
  lit lanterns through the kit. Thaw-and-lantern warmth:
  `snowmelt_bridgelet` over a melt stream.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no
Chorling origins. No species-coded villains; cozy, never grim.

## Placement (at build)
- Scale 1.1–1.15, pivot base centre, -Y faces camera; placed
  in the last gaps between story/batch-2..5 props, clear of
  the north road, frozen discs, spawns, keep-clear points and
  the camera line (placement smoke asserts footprints,
  road/camera, keep-clear and prior-kit spacing 2.4 m — the
  batch-5 precedent for this densely dressed shelf; only 8
  spots in the region clear 2.5 m from all 48 prior-kit props
  plus keep-clear points, so 2.5 m for all 12 is geometrically
  impossible here — batch-6 spacing >=3.2 m, scale/yaw and
  collider rules). Tall pieces north of the road or west of
  x=-9; low pieces south of it.
- Colliders on landmarks only: `frozen_sound_arc_sculpture`,
  `icicle_organ_pipe_frame`, `chalk_hand_ice_window`,
  `thaw_drip_bell_basin`; the rest walk-through dressing.
  Kit landmarks cull at 58 m and skip the shadow pass inside
  `landmark()`: 12 draw calls only near Rimeshelf, no new
  lights.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| frog_frozen_pond_choir | 672 | 1.797 × 1.16 × 1.6 | 69784 | 34276 |
| turtle_lantern_sled | 700 | 2.014 × 0.748 × 1.6 | 69240 | 34084 |
| frozen_sound_arc_sculpture | 622 | 1.873 × 1.652 × 1.6 | 58840 | 29176 |
| icicle_organ_pipe_frame | 590 | 1.864 × 1.66 × 1.6 | 54156 | 26944 |
| thaw_drip_bell_basin | 932 | 1.817 × 1.415 × 1.6 | 91580 | 45196 |
| moss_bell_thaw_cradle | 722 | 1.884 × 0.923 × 1.6 | 68056 | 33616 |
| chalk_hand_ice_window | 464 | 1.817 × 1.72 × 1.6 | 45736 | 22704 |
| ear_ring_thaw_wreath | 962 | 1.864 × 1.632 × 1.6 | 102760 | 49816 |
| chorling_thaw_bough_perch | 644 | 1.895 × 1.73 × 1.6 | 65836 | 32428 |
| lantern_meltpond_raft | 558 | 1.767 × 1.082 × 1.62 | 53168 | 26392 |
| snowmelt_bridgelet | 564 | 1.941 × 0.896 × 1.6 | 55044 | 27148 |
| whisper_trail_signpost | 692 | 1.884 × 1.565 × 1.6 | 69548 | 34276 |

## Build / verify
- Generator: `tools/build_rimeshelf_batch6.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material `RimeshelfBatch6Vertex`,
  tri budget 1500 asserted per prop, pivot base centre, metres,
  -Y faces camera). Lean batch: kit average 676.8 tris (target
  <=700) and 33,005 packed bytes/prop, so the tracked kit
  averages do not rise.
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack
  `-vpf`, quantization declaration stripped after core-type
  verification; tris/bounds/`COLOR_0` asserted preserved):
  803,748 -> 396,056 bytes total (-50.7%).
- Preview sheet viewed before delivery:
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/rimeshelf-batch-6-preview-sheet.png`
- Smokes: `tools/rimeshelf_batch6_assets_smoke.gd` and
  `tools/rimeshelf_batch6_placement_smoke.gd`. Run after import
  with Godot 4.7.2 headless.
