# Orchard Boughs batch 4 kit (lean)

12 lean low-poly GLB props in `art/models/orchard_boughs_batch4/`
for the Orchard Boughs region, complementing
`orchard_boughs_story`, `orchard_boughs_batch2` and
`orchard_boughs_batch3` without duplicating those kinds (batch 3
already has the owl perch, fox post, moss-bell corner, open
Chorling ring and chapter-light stand). This batch adds the
missing whisper-chain neighbours (frog, turtle, rat, salamander)
and new cabal-motif variants. Built by the Bellroot Asset Foundry
(autonomous asset cycle, owner-approved 2026-12-17). Placed in
`scripts/scenery.gd` (`ORCHARD_BOUGHS_BATCH4_PLAN`). Not owner art
approval.

## Lore / use served
- Every chapter ends on a light: `chapter_light_lantern_tree` is a
  blossom tree carrying a tall lit lantern with two smaller
  answering lanterns, and lit lanterns run through the whole kit.
- Chain of whispers: `frog_whisper_pond_stone`,
  `turtle_whisper_sun_stone`, `rat_whisper_message_post` (rat
  postie with satchel) and `salamander_whisper_warm_stone` are
  neighbourly stops for a whisper being passed along, joining the
  batch 3 owl perch and fox trail post.
- Cabal motifs, tastefully: moss-wrapped quiet bells on
  `quiet_chorus_moss_bell_arch` (Quiet Chorus), chalk hands
  pressed on `hollow_hand_chalk_gatepost` (Hollow Hand), and a
  ring of eight small ears on `listeners_ring_ear_post` (Court of
  Listeners seal mark only — no Listener shown or defined).
- Chorlings prominent and never caged:
  `chorling_blossom_ring_perch` is an open wooden ring with a
  cushion and warm song-light — no door, no bars.
- Cozy orchard everyday life, never grim, no species-coded
  villains: blossom tea stall, blossom sundial (hour blossoms,
  no numerals), rain barrel with watering can.

No open mystery is answered visually: no Bell maker/crack, no
energy source (bells, chalk, ears and brass are plain
decoration, no charge claim), no XII, no Listener, no wall
builder, no Chorling origins. The notice board and letters are
blank, nothing written.

## Placement (scripts/scenery.gd)
Orchard Boughs is saturated after story/batch2/batch3, so batch 4
fills the remaining gaps: every spot keeps >3 m from story,
batch 2 and batch 3 landmarks, Barley, the pond, the windmill,
waystones and lamps (soft points — spawns, items, fruit trees,
murmurs — >2.5 m, still beyond the ~1.3 m footprint
half-width; asserted by the placement smoke). Scale 1.15–1.2,
pivot base centre, -Y faces camera; middle road (z~1.2 dipping
south) and cross road (x~22 bulging east) clear, tall pieces
north of the middle road, low whisper stones mid/south;
colliders on landmarks only (`chapter_light_lantern_tree`,
`blossom_tea_stall`, moss-bell arch feet only so the walk-under
stays open). North: ring-of-ears post (15.5,-18.5), moss-bell
arch (26.5,-14.75), lantern tree (36.75,-13.5), chalk gatepost
(40.5,-15.5), Chorling ring (15,-11), tea stall (40.5,-9.5).
Mid: frog pond stone (10.25,-2.5), salamander warm stone
(29.25,-4.75). South: turtle sun stone (16.75,9), rat message
post (31.75,9), blossom sundial (25.75,18.5), rain barrel
(35.75,18.5). Kit landmarks cull at 58 m and skip the shadow
pass inside `landmark()`: 12 draw calls only near Orchard
Boughs, no new lights. Replace/merge decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| quiet_chorus_moss_bell_arch | 746 | 2.231 × 2.19 × 1.8 | 75256 | 37240 |
| hollow_hand_chalk_gatepost | 436 | 2.078 × 2.0 × 1.8 | 44332 | 22168 |
| listeners_ring_ear_post | 616 | 2.078 × 2.32 × 1.8 | 59948 | 29380 |
| chapter_light_lantern_tree | 720 | 2.078 × 2.53 × 1.8 | 76332 | 37444 |
| chorling_blossom_ring_perch | 576 | 2.132 × 1.91 × 1.8 | 58132 | 28900 |
| blossom_tea_stall | 448 | 2.078 × 1.947 × 1.8 | 44580 | 22252 |
| frog_whisper_pond_stone | 532 | 2.162 × 0.98 × 1.8 | 58476 | 28520 |
| turtle_whisper_sun_stone | 598 | 2.132 × 1.1 × 1.8 | 65476 | 32272 |
| rat_whisper_message_post | 520 | 2.19 × 1.676 × 1.8 | 54184 | 26884 |
| salamander_whisper_warm_stone | 568 | 2.162 × 0.765 × 1.8 | 61784 | 30536 |
| blossom_sundial | 564 | 2.178 × 1.264 × 1.8 | 59444 | 29428 |
| orchard_rain_barrel | 496 | 2.162 × 1.53 × 1.8 | 48572 | 23740 |

## Build / verify
- Generator: `tools/build_orchard_boughs_batch4.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material
  `OrchardBoughsBatch4Vertex`, tri budget 1500 asserted, pivot
  base centre, metres, -Y faces camera).
- Purified at build: glTF-Transform `prune`, then packed with
  `tools/pack_kit_glbs.py` (gltfpack `-vpf`, quantization
  declaration stripped after core-type verification;
  tris/bounds/`COLOR_0` asserted preserved): 706,516 → 348,764
  bytes total (-50.6%). Kit average 568 tris / 29,064 packed
  bytes per prop (lean target avg ≤750 tris; ratchet kit
  average falls — see `docs/quality-ledger.json` history).
- Preview sheet viewed and fixed before delivery (rat postie too
  small beside the post, turtle shell read as a boxy block):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/orchard-boughs-batch-4-preview-sheet.png`
- Smoke: `tools/orchard_boughs_batch4_assets_smoke.gd` loads
  every GLB in `art/models/orchard_boughs_batch4/MANIFEST.json`
  and checks mesh/material counts, tris vs manifest and budget,
  AABB vs manifest, base pivot. Placement smoke:
  `tools/orchard_boughs_batch4_placement_smoke.gd`. Run after
  import:
  `godot --headless --path . --script res://tools/orchard_boughs_batch4_assets_smoke.gd`
