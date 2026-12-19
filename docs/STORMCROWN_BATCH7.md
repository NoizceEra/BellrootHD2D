# Storm Crown batch 7 kit (lean)

12 lean low-poly GLB props in `art/models/stormcrown_batch7/` for
the Storm Crown region, complementing `stormcrown_story`,
`stormcrown_batch2`–`stormcrown_batch6` without duplicating
those kinds. Dawn-after-storm dressing: the whisper chain in new
forms, cabal motifs, an open Chorling dawn sun ring, a dawn
chapter lantern arch and the storm bell resting in its cradle.
Built by the Bellroot Asset Foundry (autonomous asset cycle,
owner-approved 2026-12-17). Placed in `scripts/scenery.gd`
(`STORMCROWN_BATCH7_PLAN`). Not owner art approval.

## Lore / use served
- Chain of whispers at dawn: `frog_dawn_chorus_log` (round frog
  on a mossy fallen log), `owl_dawn_roost_ladder` (owl coming
  off night watch), `salamander_sunbasking_slab`,
  `fox_dawn_letter_cache` (fox delivering a blank letter to a
  hollow stump), `rat_dawn_post_sack_bench` and
  `turtle_dawn_herb_spiral`.
- Cabal motifs, tastefully: moss-wrapped quiet bells over
  `moss_bell_dawn_shrine_steps` (Quiet Chorus), one chalk hand
  on `chalk_hand_dawn_milestone` (Hollow Hand), and a ring of
  eight small ears above `ring_of_ears_dawn_well` (Court of
  Listeners seal mark only — no Listener shown or defined).
- Chorlings prominent and never caged: `chorling_dawn_sun_ring`
  is an open golden sun ring on a stump with a cushion and warm
  song-light — no door, no bars.
- Every chapter ends on a light: `dawn_chapter_lantern_arch`
  hangs a big lit lantern over stepping stones, and lit
  lanterns run through the whole kit. `storm_dawn_bell_cradle`
  is the storm bell resting quiet after the storm.
- Cozy storybook, never grim, no species-coded villains.

No open mystery is answered visually: no Bell maker/crack, no
energy source (bells, chalk, ears and brass are plain
decoration, no charge claim), no XII, no Listener, no wall
builder, no Chorling origins. Letters and notes are blank,
nothing written.

## Placement (scripts/scenery.gd)
- Scale 1.15, pivot base centre, -Y faces camera; roads
  (cross road x~80–82.5, long roads z~±36) and the camera line
  clear; colliders on landmarks only
  (`moss_bell_dawn_shrine_steps`, `ring_of_ears_dawn_well`,
  `storm_dawn_bell_cradle`), arch feet only on
  `dawn_chapter_lantern_arch` (walk-under open).
- Frog chorus log (86,-47.5), owl roost ladder (104,-43),
  salamander slab (84.9,-27.5), fox letter cache (99.5,-22.5),
  rat post bench (108,-26), turtle herb spiral (84.9,-12),
  moss-bell shrine steps (103.5,-4.5), chalk milestone
  (102.5,9), ring-of-ears dawn well (89.5,15.5), Chorling dawn
  sun ring (108,20.5), dawn lantern arch (85.3,23.5), storm
  bell cradle (104,44.5) — clear of batch2–6 rows and authored
  points (placement smoke KEEP_CLEAR). Kit landmarks cull at
  58 m and skip the shadow pass inside `landmark()`: 12 draw
  calls only near Storm Crown, no new lights. Replace/merge
  decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| frog_dawn_chorus_log | 666 | 2.41 × 1.07 × 1.9 | 70268 | 34240 |
| owl_dawn_roost_ladder | 674 | 2.438 × 2.66 × 1.9 | 70324 | 34048 |
| salamander_sunbasking_slab | 776 | 2.518 × 0.83 × 2.05 | 82560 | 38980 |
| fox_dawn_letter_cache | 604 | 2.491 × 1.23 × 1.9 | 61704 | 30140 |
| rat_dawn_post_sack_bench | 602 | 2.44 × 1.08 × 1.9 | 62592 | 30256 |
| turtle_dawn_herb_spiral | 798 | 2.616 × 1.019 × 1.9 | 82508 | 39232 |
| moss_bell_dawn_shrine_steps | 730 | 2.543 × 1.95 × 1.9 | 72956 | 35944 |
| chalk_hand_dawn_milestone | 504 | 2.353 × 1.78 × 1.9 | 49244 | 24020 |
| ring_of_ears_dawn_well | 756 | 2.513 × 1.8 × 1.9 | 70112 | 34540 |
| chorling_dawn_sun_ring | 644 | 2.316 × 2.322 × 1.9 | 64292 | 30988 |
| dawn_chapter_lantern_arch | 808 | 2.812 × 1.925 × 1.9 | 78616 | 38212 |
| storm_dawn_bell_cradle | 540 | 2.56 × 1.39 × 1.9 | 52884 | 25800 |

## Build / verify
- Generator: `tools/build_stormcrown_batch7.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material `StormCrownBatch7Vertex`,
  tri budget 1500 asserted, pivot base centre, metres, -Y
  faces camera).
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack
  `-vpf`, quantization declaration stripped after core-type
  verification; tris/bounds/`COLOR_0` asserted preserved):
  818,060 → 396,400 bytes total (-51.5%). Kit average
  675 tris / 33,033 packed bytes per prop (lean
  targets avg ≤800 tris, ≤40 KB packed — both pull the kit
  averages down; see quality ledger history).
- Preview sheet viewed and fixed before delivery (rat enlarged
  on the bench, milestone darkened so the chalk hand reads):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/stormcrown-batch-7-preview-sheet.png`
- Smoke: `tools/stormcrown_batch7_assets_smoke.gd` loads every
  GLB in `art/models/stormcrown_batch7/MANIFEST.json` and checks
  mesh/material counts, tris vs manifest and budget, AABB vs
  manifest, base pivot. Placement smoke:
  `tools/stormcrown_batch7_placement_smoke.gd`. Run after
  import:
  `godot --headless --path . --script res://tools/stormcrown_batch7_assets_smoke.gd`
