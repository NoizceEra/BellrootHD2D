# Storm Crown batch 8 kit (lean)

12 lean low-poly GLB props in `art/models/stormcrown_batch8/` for
the Storm Crown region, complementing `stormcrown_story`,
`stormcrown_batch2`–`stormcrown_batch7` without duplicating
those kinds. Answering-lantern dawn-after-storm dressing: the
whisper chain in new forms, cabal motifs, an open Chorling
answering-lantern perch, an answering lantern beacon and a
sunrise sundial. Built by the Bellroot Asset Foundry
(autonomous asset cycle, owner-approved 2026-12-17). Placed in
`scripts/scenery.gd` (`STORMCROWN_BATCH8_PLAN`). Not owner art
approval.

## Lore / use served
- Chain of whispers at dawn: `frog_lantern_raft` (round frog on
  a plank raft on a dawn puddle), `turtle_answering_lantern_cart`,
  `rat_morning_bakery_cart` (rat baker with morning buns),
  `fox_sunrise_scarf_line`, `owl_dawn_letter_desk` (sorting
  blank letters) and `salamander_warm_brick_kiln`.
- Cabal motifs, tastefully: five moss-wrapped quiet bells at
  answering heights on `moss_bell_answering_chime_stand` (Quiet
  Chorus), one chalk hand on each of `chalk_hand_waystone_pair`
  (Hollow Hand), and a ring of eight small ears as the back of
  `ring_of_ears_listening_bench` (Court of Listeners seal mark
  only — no Listener shown or defined).
- Chorlings prominent and never caged:
  `chorling_answering_lantern_perch` is an open arc of three
  lit lanterns over a cushioned stump perch with warm
  song-light resting open — no door, no bars.
- Every chapter ends on a light: `answering_lantern_beacon`
  stacks five lit lanterns answering each other, lit lanterns
  run through the whole kit, and `sunrise_sundial_lantern`
  catches first light on its copper gnomon.
- Cozy storybook, never grim, no species-coded villains.

No open mystery is answered visually: no Bell maker/crack, no
energy source (bells, chalk, ears and brass are plain
decoration, no charge claim), no XII, no Listener, no wall
builder, no Chorling origins. Letters are blank, nothing
written.

## Placement (scripts/scenery.gd)
- Scale 1.15, pivot base centre, -Y faces camera; roads
  (cross road x~80–82.5, long roads z~±36) and the camera line
  clear; tall pieces north; colliders on landmarks only
  (`answering_lantern_beacon`,
  `moss_bell_answering_chime_stand`,
  `ring_of_ears_listening_bench`).
- Answering lantern beacon (94,-48.5), Chorling perch
  (104.4,-48.5), moss-bell chime stand (107.6,-31), owl letter
  desk (97.6,-16.5), ring-of-ears bench (103.2,-11), frog raft
  (90.8,-8.5), rat bakery cart (99.2,-8.5), turtle lantern cart
  (94.4,-5.5), fox scarf line (104,1.5), salamander kiln
  (92,22), chalk waystone pair (96.8,27), sunrise sundial
  (96.4,48) — clear of batch2–7 rows and authored points
  (placement smoke KEEP_CLEAR, all 72 batch2–7 points). Kit
  landmarks cull at 58 m and skip the shadow pass inside
  `landmark()`: 12 draw calls only near Storm Crown, no new
  lights. Replace/merge decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| answering_lantern_beacon | 768 | 2.348 × 2.577 × 1.9 | 76612 | 36412 |
| frog_lantern_raft | 570 | 2.433 × 1.213 × 1.9 | 60008 | 29224 |
| turtle_answering_lantern_cart | 758 | 2.782 × 1.213 × 1.9 | 79908 | 37072 |
| rat_morning_bakery_cart | 644 | 2.353 × 1.855 × 1.9 | 67856 | 33028 |
| fox_sunrise_scarf_line | 660 | 2.601 × 1.72 × 1.9 | 66896 | 32760 |
| owl_dawn_letter_desk | 606 | 2.483 × 1.7 × 1.9 | 63488 | 30760 |
| salamander_warm_brick_kiln | 728 | 2.718 × 1.69 × 1.9 | 76196 | 36172 |
| moss_bell_answering_chime_stand | 844 | 2.496 × 1.82 × 1.9 | 84824 | 40108 |
| chalk_hand_waystone_pair | 612 | 2.489 × 1.5 × 1.9 | 59028 | 29108 |
| ring_of_ears_listening_bench | 674 | 2.513 × 1.981 × 1.9 | 64572 | 31168 |
| chorling_answering_lantern_perch | 796 | 2.373 × 2.02 × 1.9 | 78908 | 37660 |
| sunrise_sundial_lantern | 722 | 2.252 × 1.244 × 1.9 | 75544 | 36976 |

## Build / verify
- Generator: `tools/build_stormcrown_batch8.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material `StormCrownBatch8Vertex`,
  tri budget 1500 asserted, pivot base centre, metres, -Y
  faces camera).
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack
  `-vpf` only, never `-cc`; quantization declaration stripped
  after core-type verification; tris/bounds/`COLOR_0` asserted
  preserved): 853,840 → 410,448 bytes total
  (-51.9%). Kit average 698.5 tris /
  34,204 packed bytes per prop (lean target avg
  ≤700 tris; leaner than the kit-wide averages, so the quality
  ratchet averages improve — coordinator updates the ledger).
- Preview sheet viewed before delivery (all 12 read clearly;
  chalk hands and ear ring legible, Chorling perch open):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/stormcrown-batch-8-preview-sheet.png`
- Smoke: `tools/stormcrown_batch8_assets_smoke.gd` loads every
  GLB in `art/models/stormcrown_batch8/MANIFEST.json` and checks
  mesh/material counts, tris vs manifest and budget, AABB vs
  manifest, base pivot. Placement smoke:
  `tools/stormcrown_batch8_placement_smoke.gd`. Run after
  import:
  `godot --headless --path . --script res://tools/stormcrown_batch8_assets_smoke.gd`
