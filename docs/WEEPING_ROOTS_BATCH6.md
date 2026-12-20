# Weeping Roots batch 6 kit (lean)

12 lean low-poly GLB props in `art/models/weeping_roots_batch6/` for
the Weeping Roots region, complementing `weeping_roots_story`,
`weeping_roots_batch2`–`weeping_roots_batch5` without duplicating
those kinds. Rain over older things under the village: the whisper
chain in new forms, cabal motifs, an open Chorling rain song ring,
a chapter-light drip arch and Morel's spore tea stand. Built by the
Bellroot Asset Foundry (autonomous asset cycle, owner-approved
2026-12-17). Placed in `scripts/scenery.gd`
(`WEEPING_ROOTS_BATCH6_PLAN`). Not owner art approval.

## Lore / use served
- Chain of whispers in the rain: `frog_puddle_chorus_log` (round
  frog on a mossy fallen log by a puddle), `owl_root_roost_ladder`
  (owl on a root roost bar over a ladder and crate of blank notes),
  `salamander_warm_root_slab` (under old root arcs),
  `fox_fern_letter_hollow` (fox delivering a blank letter),
  `rat_rain_post_bench` (post sack, rain-chain drip basin) and
  `turtle_moss_herb_spiral`.
- Cabal motifs, tastefully: moss-wrapped quiet bells over
  `moss_bell_rain_steps` with rain chains between (Quiet Chorus),
  one chalk hand on `chalk_hand_root_cairn` (Hollow Hand), and a
  ring of eight small ears above `ring_of_ears_drip_well` with a
  rain chain dripping into its blank centre (Court of Listeners
  seal mark only — no Listener shown or defined).
- Chorlings prominent and never caged: `chorling_rain_song_ring`
  is an open teal rain ring on a broad stump with a cushion and
  warm song-light — no door, no bars.
- Every chapter ends on a light: `chapter_light_drip_arch` hangs
  a big lit lantern over stepping stones, rain chains at its feet,
  and lit lanterns run through the whole kit.
  `morel_spore_tea_stand` is Morel's tea counter under a big morel
  cap canopy, rain chain dripping into a basin.
- Cozy storybook, never grim, no species-coded villains.

No open mystery is answered visually: no Bell maker/crack, no
energy source (bells, chalk, ears and brass are plain decoration,
no charge claim), no XII, no Listener, no wall builder, no
Chorling origins. Letters and notes are blank, nothing written.

## Placement (scripts/scenery.gd)
- Scale 1.15, pivot base centre, -Y faces camera; roads (cross
  road x~22, south road z~36–38.8) and the camera line clear;
  colliders on landmarks only (`moss_bell_rain_steps`,
  `ring_of_ears_drip_well`, `chorling_rain_song_ring`,
  `morel_spore_tea_stand`), arch feet only on
  `chapter_light_drip_arch` (walk-under open).
- Frog log (-17,39.5), owl roost (-11.5,32.5), salamander slab
  (7.5,39.5), fox hollow (49,44), rat bench (54.5,44.5), turtle
  spiral (43,40.5), moss-bell steps (14.5,34.5), chalk cairn
  (33.5,34.5), ring-of-ears well (51,33), Chorling ring
  (64.5,34.5), chapter-light arch (5,27), Morel tea stand
  (71.5,47.5) — clear of story/batch2–5 rows and authored points
  (placement smoke KEEP_CLEAR). Kit landmarks cull at 58 m and
  skip the shadow pass inside `landmark()`: 12 draw calls only
  near Weeping Roots, no new lights.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| frog_puddle_chorus_log | 678 | 2.41 × 1.07 × 1.9 | 71404 | 34672 |
| owl_root_roost_ladder | 650 | 2.454 × 2.66 × 1.9 | 68068 | 32944 |
| salamander_warm_root_slab | 760 | 2.534 × 0.83 × 2.05 | 80088 | 37804 |
| fox_fern_letter_hollow | 592 | 2.491 × 1.253 × 1.9 | 60492 | 29592 |
| rat_rain_post_bench | 658 | 2.44 × 1.08 × 1.9 | 67320 | 32632 |
| turtle_moss_herb_spiral | 754 | 2.563 × 1.019 × 1.9 | 77848 | 36928 |
| moss_bell_rain_steps | 826 | 2.564 × 1.95 × 1.9 | 81440 | 40120 |
| chalk_hand_root_cairn | 520 | 2.353 × 1.78 × 1.9 | 50656 | 24724 |
| ring_of_ears_drip_well | 766 | 2.534 × 1.8 × 1.9 | 70964 | 34960 |
| chorling_rain_song_ring | 632 | 2.336 × 2.322 × 1.9 | 62904 | 30316 |
| chapter_light_drip_arch | 772 | 3.402 × 1.925 × 1.9 | 74172 | 36196 |
| morel_spore_tea_stand | 684 | 2.483 × 2.095 × 2.28 | 68008 | 33148 |

## Build / verify
- Generator: `tools/build_weeping_roots_batch6.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material `WeepingRootsBatch6Vertex`,
  tri budget 1500 asserted, pivot base centre, metres, -Y
  faces camera).
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack
  `-vpf`, quantization declaration stripped after core-type
  verification; tris/bounds/`COLOR_0` asserted preserved):
  833,364 → 404,036 bytes total (-51.5%). Kit
  average 691 tris / 33,669 packed bytes per prop
  (lean targets avg ≤700 tris, ≤40 KB packed — both pull the kit
  averages down; see quality ledger).
- Preview sheet viewed before delivery (all 12 read clearly:
  whisper-chain animals, moss bells, chalk hand, ear ring, open
  Chorling ring, lantern arch, Morel cap):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/weeping-roots-batch-6-preview-sheet.png`
- Smoke: `tools/weeping_roots_batch6_assets_smoke.gd` loads every
  GLB in `art/models/weeping_roots_batch6/MANIFEST.json` and checks
  mesh/material counts, tris vs manifest and budget, AABB vs
  manifest, base pivot. Placement smoke:
  `tools/weeping_roots_batch6_placement_smoke.gd`. Run after
  import:
  `godot --headless --path . --script res://tools/weeping_roots_batch6_assets_smoke.gd`
