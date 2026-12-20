# Storm Crown batch 6 kit (lean)

12 lean low-poly GLB props in `art/models/stormcrown_batch6/` for
the Storm Crown region, complementing `stormcrown_story`,
`stormcrown_batch2`, `stormcrown_batch3`, `stormcrown_batch4` and
`stormcrown_batch5` without duplicating those kinds. Thunderstorm
dressing in new forms: lightning rod garden post, Cog tool cart,
Thunder Toll bowl stand, storm bell rope pulley, charged stones,
plus whisper-chain and cabal motifs (below) and dawn lantern
gateposts. Built by the Bellroot Asset Foundry (autonomous asset
cycle, owner-approved 2026-12-17). Placed in `scripts/scenery.gd`
(`STORMCROWN_BATCH6_PLAN`). Not owner art approval.

## Lore / use served
- Storm Crown thunderstorm: `lightning_rod_garden_post` (copper
  rod, insulator rings, charged stones, keeper bench),
  `storm_bell_rope_pulley`, `thunder_toll_bowl_stand` (plain
  neighbourly toll bowl between two small storm bells) and
  `cog_tool_cart` (Cog the Storm Tinker's gear-wheeled cart).
- Every chapter ends on a light: `dawn_lantern_gateposts` is a
  pair of answering lit gatepost lanterns, and lit lanterns run
  through the whole kit.
- Chain of whispers: `fox_whisper_signpost` (round fox at blank
  direction boards), `turtle_whisper_pond_stones` (turtle
  basking in a shallow pond) and `rat_whisper_tunnel_door`
  (little rat carrying a letter to a round tunnel door).
- Cabal motifs, tastefully: moss-wrapped quiet bells hanging in
  `moss_bell_wind_frame` (Quiet Chorus), one chalk hand on
  `chalk_hand_storm_cairn` (Hollow Hand), and a ring of eight
  small ears on `ring_of_ears_notice_ring` (Court of Listeners
  seal mark only — no Listener shown or defined).
- Chorlings prominent and never caged:
  `chorling_open_song_ring` is an open wooden ring on a stump
  with a cushion and warm song-light — no door, no bars.
- Cozy storybook, never grim, no species-coded villains.

No open mystery is answered visually: no Bell maker/crack, no
energy source (rods, bells, chalk, ears and brass are plain
decoration, no charge claim), no XII, no Listener, no wall
builder, no Chorling origins. Boards, notices and letters are
blank, nothing written.

## Placement (scripts/scenery.gd)
- Scale 1.15–1.2, pivot base centre, -Y faces camera; roads
  (cross road x~80–82.5, long roads z~±36) and the camera line
  clear; colliders on landmarks only
  (`lightning_rod_garden_post`, `storm_bell_rope_pulley`,
  `thunder_toll_bowl_stand`, `moss_bell_wind_frame`,
  `cog_tool_cart`).
- Far north: lightning rod post (94,-41), bell rope pulley
  (99,-41), Thunder Toll bowl (108,-40), fox signpost
  (84.8,-39) — clear of the Thunder Toll shrine, observatory,
  rod cluster and long road. West/east mid-north: chalk cairn
  (85.6,-20.5), moss-bell wind frame (107,-20). Mid: rat tunnel
  door (86,-1.5), Cog tool cart (86,12.5), ring-of-ears notice
  ring (108,3), turtle pond stones (93,25.5). Far south:
  Chorling open song ring (85,46.5), dawn lantern gateposts
  (107,46.5) — clear of the batch4/5 rows and storm rod (92,44).
  Kit landmarks cull at 58 m and skip the shadow pass inside
  `landmark()`: 12 draw calls only near Storm Crown, no new
  lights. Replace/merge decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| lightning_rod_garden_post | 670 | 2.488 × 2.59 × 1.9 | 66612 | 32584 |
| cog_tool_cart | 636 | 2.543 × 1.63 × 1.9 | 62004 | 30592 |
| thunder_toll_bowl_stand | 776 | 2.296 × 1.54 × 1.9 | 76216 | 37420 |
| fox_whisper_signpost | 612 | 2.75 × 2.439 × 1.9 | 63700 | 31032 |
| turtle_whisper_pond_stones | 744 | 2.506 × 1.261 × 1.9 | 76648 | 37588 |
| rat_whisper_tunnel_door | 676 | 2.657 × 1.06 × 1.92 | 69040 | 33832 |
| moss_bell_wind_frame | 826 | 2.616 × 1.95 × 1.9 | 82492 | 40120 |
| chalk_hand_storm_cairn | 532 | 2.513 × 1.45 × 1.9 | 52400 | 25636 |
| ring_of_ears_notice_ring | 744 | 2.296 × 2.259 × 1.9 | 70836 | 34464 |
| chorling_open_song_ring | 680 | 2.336 × 2.175 × 1.9 | 69836 | 33844 |
| dawn_lantern_gateposts | 768 | 2.606 × 2.344 × 1.9 | 73352 | 35812 |
| storm_bell_rope_pulley | 614 | 2.616 × 2.03 × 1.9 | 59664 | 29124 |

## Build / verify
- Generator: `tools/build_stormcrown_batch6.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material `StormCrownBatch6Vertex`,
  tri budget 1500 asserted, pivot base centre, metres, -Y
  faces camera).
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack
  `-vpf`, quantization declaration stripped after core-type
  verification; tris/bounds/`COLOR_0` asserted preserved):
  822,800 → 402,048 bytes total (-51.1%). Kit average
  690 tris / 33,504 packed bytes per prop (lean
  targets avg ≤800 tris, ≤40 KB packed — both pull the kit
  averages down; see quality ledger history).
- Preview sheet viewed and fixed before delivery (turtle head
  lost against shell, rat too small at the tunnel door):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/stormcrown-batch-6-preview-sheet.png`
- Smoke: `tools/stormcrown_batch6_assets_smoke.gd` loads every
  GLB in `art/models/stormcrown_batch6/MANIFEST.json` and checks
  mesh/material counts, tris vs manifest and budget, AABB vs
  manifest, base pivot. Placement smoke:
  `tools/stormcrown_batch6_placement_smoke.gd`. Run after
  import:
  `godot --headless --path . --script res://tools/stormcrown_batch6_assets_smoke.gd`
