# Weeping Roots batch 5 kit (lean)

12 lean low-poly GLB props in `art/models/weeping_roots_batch5/` for
the Weeping Roots region, complementing `weeping_roots_story`,
`weeping_roots_batch2`, `weeping_roots_batch3` and
`weeping_roots_batch4` without duplicating those kinds. This batch
is whisper-chain and cabal-clue dressing in the remaining
clearings: frog rain steps, owl roost post, moss-bell rain chain
frame, chalk-hand rain shelter, ring-of-ears rain shrine, open
Chorling dew ring stand, chapter-light rain lantern tree, turtle
rain shelter bench, fox fern nook, rain chain drip basin, root tea
rain cart and glowcap rain library. Built by the Bellroot Asset
Foundry (autonomous asset cycle, owner-approved 2026-12-17).
Placed in `scripts/scenery.gd` (`WEEPING_ROOTS_BATCH5_PLAN`).
Not owner art approval.

## Lore / use served
- Every chapter ends on a light: `chapter_light_rain_lantern_tree`
  is one large lit lantern over two small ones, and lit lanterns
  run through the whole kit.
- Chain of whispers (frogs → turtles → owls → rats →
  salamanders → foxes): `frog_whisper_rain_steps`,
  `turtle_rain_shelter_bench`, `owl_whisper_roost_post` (blank
  letter tube) and `fox_whisper_fern_nook` are neighbourly stops
  for a whisper being passed along.
- Quiet Chorus: `moss_bell_rain_chain_frame` is two moss-wrapped
  bells hanging still either side of a rain chain of cups — a
  small oddity, not an ambush.
- Hollow Hand: `chalk_hand_rain_shelter` is a leaf lean-to over a
  slate with one chalk handprint — a clue only.
- Court of Listeners: `ring_of_ears_rain_shrine` is a brass ring
  of eight small ears over a warm centre — a seal only, nothing
  answered.
- Chorlings prominent and never caged: `chorling_dew_ring_stand`
  is an open dew-drop ring stand with warm song-light, cushion
  stones and a dew bowl offered — no door, no bars.
- Cozy rain-village everyday life, never grim, no species-coded
  villains: rain chain drip basin, tea cart, glowcap library.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no Chorling
origins. Books and letters are blank, nothing written.

## Placement (scripts/scenery.gd)
- Scale 1.15–1.2, pivot base centre, -Y faces camera; south road
  (z~36–38.8), cross road (x~22), ponds, waystone, gateways,
  rainwick NPCs, Chorling spots, murmurs, sluice/cache/tablet and
  story/batch2/batch3/batch4 landmarks kept clear; colliders on
  landmarks only (`chapter_light_rain_lantern_tree`,
  `turtle_rain_shelter_bench`, `chorling_dew_ring_stand`,
  `root_tea_rain_cart` solid; moss bell frame feet only so the
  walk-through stays open).
- North: frog steps (-6,27.5), owl roost (29,28.5), moss bell
  frame (-20,32.5), chalk shelter (1,32.5), ring-of-ears shrine
  (10.5,32.5), Chorling dew ring (56,32.5), chapter-light tree
  (72,32.5). South: turtle bench (33,42.5), fox nook (48,40.5),
  drip basin (73,42.5), tea cart (-10,47.5), glowcap library
  (67,47.5). Kit landmarks cull at 58 m and skip the shadow pass
  inside `landmark()`: 12 draw calls only near Weeping Roots, no
  new lights.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| frog_whisper_rain_steps | 680 | 2.679 × 1.33 × 2.0 | 67076 | 32624 |
| owl_whisper_roost_post | 684 | 2.576 × 2.56 × 2.0 | 67800 | 33128 |
| moss_bell_rain_chain_frame | 916 | 3.042 × 2.13 × 2.0 | 85480 | 41840 |
| chalk_hand_rain_shelter | 592 | 2.837 × 1.997 × 2.0 | 56864 | 27768 |
| ring_of_ears_rain_shrine | 808 | 2.497 × 2.055 × 2.03 | 76572 | 37480 |
| chorling_dew_ring_stand | 636 | 2.726 × 2.18 × 2.0 | 61616 | 30200 |
| chapter_light_rain_lantern_tree | 736 | 2.425 × 2.37 × 2.0 | 71124 | 34160 |
| turtle_rain_shelter_bench | 676 | 2.891 × 1.92 × 2.0 | 67496 | 32840 |
| fox_whisper_fern_nook | 852 | 2.898 × 0.85 × 2.0 | 82888 | 40616 |
| rain_chain_drip_basin | 796 | 2.756 × 2.11 × 2.0 | 75332 | 36560 |
| root_tea_rain_cart | 792 | 2.726 × 1.851 × 2.0 | 75148 | 36788 |
| glowcap_rain_library | 784 | 2.826 × 1.902 × 2.0 | 74200 | 36608 |

## Build / verify
- Generator: `tools/build_weeping_roots_batch5.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material `WeepingRootsBatch5Vertex`,
  tri budget 1500 asserted, pivot base centre, metres, -Y
  faces camera).
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack
  `-vpf`, quantization declaration stripped after core-type
  verification; tris/bounds/`COLOR_0` asserted preserved):
  861,596 → 420,612 bytes total (-51.2%). Kit average
  746 tris / 35,051 packed bytes per prop (lean
  target avg ≤800 tris and ≤40 KB packed, pulling kit averages
  down for the quality ratchet).
- Preview sheet viewed before delivery (frog, owl, bells, chalk
  hand, ring of ears, open Chorling ring, lantern tree, turtle
  bench, fox, drip basin, tea cart and library all read as
  intended):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/weeping-roots-batch-5-preview-sheet.png`
- Smokes: `tools/weeping_roots_batch5_assets_smoke.gd` loads
  every GLB in the manifest and checks mesh/material counts,
  tris vs manifest and budget, AABB vs manifest, base pivot;
  `tools/weeping_roots_batch5_placement_smoke.gd` checks all 12
  placed once, clear of roads/keep-clear points/each other,
  scale/yaw guidance and collider policy. Run after import:
  `godot --headless --path . --script res://tools/weeping_roots_batch5_assets_smoke.gd`
