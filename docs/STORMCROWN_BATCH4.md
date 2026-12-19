# Storm Crown batch 4 kit (lean)

12 lean low-poly GLB props in `art/models/stormcrown_batch4/` for
the Storm Crown region, complementing `stormcrown_story`,
`stormcrown_batch2` and `stormcrown_batch3` without duplicating
those kinds — drying rack, cloud perch, dawn marker, kite
bench/spool, puddle stones/basin, rain chime/gauge, storm
lantern/shutter/flag gate/jar shelf, thunder drum/tea cart,
umbrella stand, wind sock/ribbon fence, anemometer, barometer
kiosk, boot wash, Chorling rain perch, cloud wool cart and
hailstone table already exist there, so this batch is the
after-storm dressing instead: a rainbow prism arch, an open owl
whisper roost, a salamander warm-stone nook, storm-story circle
stools, a canvas sail shade, a rain-barrel planter row, a
bell-rope drying frame, cloud-seed nursery beds, a kite-tail
repair table, an open Chorling storm swing, lantern-lit lookout
steps and frog whisper stones. Built by the Bellroot Asset
Foundry (autonomous asset cycle, owner-approved 2026-12-17).
Placed in `scripts/scenery.gd` (`STORMCROWN_BATCH4_PLAN`).
Not owner art approval.

## Lore / use served
- Every chapter ends on a light: `rainbow_prism_arch` is the
  light after the storm (glass prisms catching it, walk-under
  open), and lit lanterns run through the whole kit, including
  the lookout steps and the story circle's centre stone.
- Chain of whispers: `frog_whisper_stones` (three round frogs
  on pond stones) and `storm_owl_whisper_roost` (two round owls
  on an open branch) are neighbourly stops for a whisper being
  passed along; `salamander_warm_stone_nook` is two basking
  salamanders on plain sun-warmed rock, no energy claim.
- Chorlings prominent and never caged: `chorling_storm_swing`
  is an open branch frame with a cushioned rope swing and warm
  song-light — no door, no bars.
- Cozy storm-keeper everyday life, never grim, no
  species-coded villains: story stools, sail shade, barrel
  planters, plain bell ropes drying, nursery beds of plain
  sprouts under cotton-wool cloud shade, kite tails re-tied.

No open mystery is answered visually: no Bell maker/crack, no
energy source (prisms, warm stone and copper/brass are plain
decoration, no charge claim), no XII, no Listener, no wall
builder, no Chorling origins. Marker stakes and the story book
are blank, nothing written.

## Placement (scripts/scenery.gd)
- Scale 1.15–1.2, pivot base centre, -Y faces camera; roads
  (cross road x~80–82.5, long roads z~±36) and the camera line
  clear; colliders on landmarks only (`canvas_sail_shade`,
  `bell_rope_drying_frame`, `lantern_lookout_steps`, rainbow
  arch feet only so the walk-under stays open).
- North: rainbow arch (96,-20), owl roost (102,-18),
  salamander nook (87,-24), frog stones (85,-31.5). South
  village edge: barrel planters (88,33), story stools (92,32),
  sail shade (96,31.5), bell-rope frame (106,32) — clear of
  the stormwarden (101,33). Far south: nursery beds (89,41),
  kite-tail table (96,43), Chorling swing (100.5,41), lookout
  steps (106,41) — clear of the storm rod (92,44). Kit
  landmarks cull at 58 m and skip the shadow pass inside
  `landmark()`: 12 draw calls only near Storm Crown, no new
  lights. Replace/merge decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| rainbow_prism_arch | 988 | 2.941 × 1.586 × 1.9 | 94288 | 46012 |
| storm_owl_whisper_roost | 824 | 2.266 × 2.33 × 1.9 | 85748 | 41668 |
| salamander_warm_stone_nook | 860 | 2.419 × 0.744 × 1.9 | 91512 | 44284 |
| storm_story_circle_stools | 612 | 2.609 × 0.948 × 2.082 | 57092 | 28384 |
| canvas_sail_shade | 712 | 2.603 × 2.26 × 2.0 | 68660 | 33776 |
| rain_barrel_planter_row | 1180 | 2.798 × 1.28 × 1.9 | 124052 | 58200 |
| bell_rope_drying_frame | 864 | 2.424 × 1.935 × 1.9 | 84660 | 39988 |
| cloud_seed_nursery_beds | 868 | 2.865 × 1.57 × 2.0 | 89924 | 44064 |
| kite_tail_repair_table | 612 | 2.641 × 1.38 × 1.9 | 58688 | 28872 |
| chorling_storm_swing | 628 | 2.424 × 2.1 × 1.9 | 62388 | 30412 |
| lantern_lookout_steps | 700 | 2.503 × 2.091 × 2.261 | 67380 | 32872 |
| frog_whisper_stones | 1090 | 2.454 × 0.94 × 1.9 | 119368 | 57304 |

## Build / verify
- Generator: `tools/build_stormcrown_batch4.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material `StormCrownBatch4Vertex`,
  tri budget 1500 asserted, pivot base centre, metres, -Y
  faces camera).
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack
  `-vpf`, quantization declaration stripped after core-type
  verification; tris/bounds/`COLOR_0` asserted preserved):
  1,003,760 → 485,836 bytes total (-51.6%). Kit average 828
  tris / 40,486 packed bytes per prop (lean target avg ≤850
  tris).
- Preview sheet viewed and fixed before delivery (sail shade
  read as laundry, bell-rope coils too small, barrel flowers
  tiny, nursery cloud puffs lamp-like, lookout steps read as a
  ramp, salamanders lost on the warm patch):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/stormcrown-batch-4-preview-sheet.png`
- Smoke: `tools/stormcrown_batch4_assets_smoke.gd` loads every
  GLB in `art/models/stormcrown_batch4/MANIFEST.json` and checks
  mesh/material counts, tris vs manifest and budget, AABB vs
  manifest, base pivot. Run after import:
  `godot --headless --path . --script res://tools/stormcrown_batch4_assets_smoke.gd`
