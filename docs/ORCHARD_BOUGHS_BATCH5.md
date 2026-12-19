# Orchard Boughs batch 5 kit (lean)

12 lean low-poly GLB props in `art/models/orchard_boughs_batch5/`
for the Orchard Boughs region, complementing
`orchard_boughs_story`, `orchard_boughs_batch2`,
`orchard_boughs_batch3` and `orchard_boughs_batch4` without
duplicating those kinds. The orchard wind made visible — chimes
and streamers blowing downwind (+X), wind-bent trees, windbreak
fences — over harvests that never rest (windfall benches, a
sorting table, baskets and crates). Built by the Bellroot Asset
Foundry (autonomous asset cycle, owner-approved 2026-12-17).
Placed in `scripts/scenery.gd` (`ORCHARD_BOUGHS_BATCH5_PLAN`).
Not owner art approval.

## Lore / use served
- Every chapter ends on a light:
  `chapter_light_wind_lantern_pole` is a wind-leaning pole
  carrying a big lit lantern downwind beside a golden wind-bent
  tree, and lit lanterns run through the whole kit.
- Chain of whispers in new forms: `frog_windfall_pool_bench`,
  `turtle_harvest_basket_rest`, `owl_wind_vane_perch` (brass
  vane pointing downwind), `rat_windfall_sorting_bench` (sorting
  windfalls red/gold/green), `salamander_cider_warmth_stone`
  and `fox_streamer_trail_shrine` are neighbourly stops for a
  whisper being passed along.
- Cabal motifs, tastefully: moss-wrapped quiet bells on
  `moss_bell_windbreak_row` (Quiet Chorus), one chalk hand
  pressed on `chalk_hand_windbreak_fence` (Hollow Hand), and a
  ring of eight small ears with a blank centre on
  `ring_of_ears_harvest_gate` (Court of Listeners seal mark
  only — no Listener shown or defined).
- Chorlings prominent and never caged: `chorling_wind_song_ring`
  is an open golden ring with a cushion and warm song-light,
  ribbons streaming downwind — no door, no bars.
- Cozy orchard everyday life, never grim, no species-coded
  villains: wind chime arch, harvest crates, cider barrel.

No open mystery is answered visually: no Bell maker/crack, no
energy source (bells, chalk, ears and brass are plain
decoration, no charge claim), no XII, no Listener, no wall
builder, no Chorling origins. The letters are blank, nothing
written.

## Placement (scripts/scenery.gd)
Orchard Boughs is saturated after story/batch2/batch3/batch4, so
batch 5 fills the last gaps: every spot keeps >3 m from story,
batch 2, batch 3 and batch 4 landmarks, Barley, the pond, the
windmill, waystones and lamps (soft points — spawns, items,
fruit trees, murmurs — >2.5 m except one fruit tree at
exactly 2.5 m from the lantern pole, still beyond the ~1.3 m footprint
half-width; asserted by the placement smoke). Scale 1.1–1.15,
pivot base centre, -Y faces camera; middle road (z~1.2 dipping
south) and cross road (x~22 bulging east) clear, tall wind
pieces north of the middle road, low windfall benches mid;
colliders on landmarks only (`chapter_light_wind_lantern_pole`,
chime arch feet only so the walk-under stays open). North:
chalk fence (9.5,-18.5), moss-bell windbreak (9.5,-13.25),
Chorling ring (12.5,-5.75), chime arch (37,-5.25), ring-of-ears
gate (39.5,-18.5). Mid: rat sorting bench (14,2.25), frog
windfall bench (36.25,3). South: owl vane perch (36.75,6.5),
salamander warmth stone (40.5,7.5), fox trail shrine (26.5,9.5),
chapter lantern pole (13,12.5), turtle basket rest
(21,15.5). Kit landmarks cull at 58 m and skip the shadow pass
inside `landmark()`: 12 draw calls only near Orchard Boughs, no
new lights. Replace/merge decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| wind_chime_harvest_arch | 620 | 3.201 × 2.005 × 1.9 | 59968 | 29644 |
| frog_windfall_pool_bench | 504 | 2.534 × 1.005 × 1.9 | 52852 | 25948 |
| turtle_harvest_basket_rest | 514 | 2.507 × 1.35 × 1.7 | 53888 | 26488 |
| owl_wind_vane_perch | 596 | 2.316 × 2.575 × 1.9 | 60968 | 29980 |
| moss_bell_windbreak_row | 700 | 2.488 × 1.823 × 1.85 | 69796 | 34340 |
| chalk_hand_windbreak_fence | 484 | 2.481 × 1.54 × 1.8 | 46924 | 23308 |
| ring_of_ears_harvest_gate | 702 | 2.902 × 1.88 × 1.9 | 64868 | 32056 |
| rat_windfall_sorting_bench | 622 | 2.483 × 1.08 × 1.9 | 68376 | 33272 |
| salamander_cider_warmth_stone | 612 | 2.44 × 0.858 × 2.03 | 64072 | 30076 |
| fox_streamer_trail_shrine | 628 | 2.561 × 1.62 × 1.9 | 65568 | 31852 |
| chorling_wind_song_ring | 560 | 2.41 × 2.132 × 1.9 | 55736 | 27604 |
| chapter_light_wind_lantern_pole | 584 | 2.652 × 2.27 × 1.9 | 57836 | 28348 |

## Build / verify
- Generator: `tools/build_orchard_boughs_batch5.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material
  `OrchardBoughsBatch5Vertex`, tri budget 1500 asserted, pivot
  base centre, metres, -Y faces camera).
- Packed with `tools/pack_kit_glbs.py` (gltfpack `-vpf`,
  quantization declaration stripped after core-type
  verification; tris/bounds/`COLOR_0` asserted preserved):
  720,852 → 352,916 bytes total (-51.0%). Kit average 594 tris /
  29,410 packed bytes per prop (lean target avg ≤700 tris;
  ratchet kit average falls — see `docs/quality-ledger.json`
  history).
- Preview sheet viewed and fixed before delivery (turtle head
  hidden, rat sorter too small/pale, moss bells behind the
  sapling canopy, chapter lantern too small):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/orchard-boughs-batch-5-preview-sheet.png`
- Smoke: `tools/orchard_boughs_batch5_assets_smoke.gd` loads
  every GLB in `art/models/orchard_boughs_batch5/MANIFEST.json`
  and checks mesh/material counts, tris vs manifest and budget,
  AABB vs manifest, base pivot. Placement smoke:
  `tools/orchard_boughs_batch5_placement_smoke.gd`. Run after
  import:
  `godot --headless --path . --script res://tools/orchard_boughs_batch5_assets_smoke.gd`
