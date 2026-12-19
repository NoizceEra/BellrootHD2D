# Orchard Boughs batch 3 kit (lean)

12 lean low-poly GLB props in `art/models/orchard_boughs_batch3/` for
the Orchard Boughs region, complementing `orchard_boughs_story` and
`orchard_boughs_batch2` without duplicating those kinds — streamer
poles, bell post, windbent sapling, scarecrow, blossom perch, wind
chime, ladder cart, cider press, fruit crates, grafting bench,
harvest baskets, blossom archway, sapling nursery, apple bobbing
tub, beehive skeps, pruning post, weigh station, sorting table,
pie rack, wheelbarrow, cider barrel stand, Chorling song swing and
fox offering stump already exist there, so this batch is the
harvest/festival dressing instead: a festival arch, owl whisper
perch, fox whisper trail post, moss bell quiet corner, open
Chorling perch ring, chapter-light lantern stand, picnic blanket,
fruit drying rack, seed packet exchange, pollinator flower steps,
ribbon dance pole and apple shade hammock. Built by the Bellroot
Asset Foundry (autonomous asset cycle, owner-approved 2026-12-17).
Placed in `scripts/scenery.gd` (`ORCHARD_BOUGHS_BATCH3_PLAN`).
Not owner art approval.

## Lore / use served
- Every chapter ends on a light: `chapter_light_lantern_stand` is
  one large lit lantern over two small ones, and lit lanterns run
  through the whole kit.
- Chain of whispers: `owl_whisper_perch` (two round owls on an
  open branch, blank message leaf) and `fox_whisper_trail_post`
  (friendly fox by a blank-board trail post, paw-print stones)
  are neighbourly stops for a whisper being passed along.
- Quiet Chorus: `moss_bell_quiet_corner` is three moss-wrapped
  bells with moss clappers hanging still over cushion stones —
  a small oddity, not an ambush.
- Chorlings prominent and never caged: `chorling_open_perch_ring`
  is an open ring perch with warm song-light, dewberry bowl
  offered and resting cushion — no door, no bars.
- Cozy perpetual-harvest everyday life, never grim, no
  species-coded villains: festival arch, picnic blanket, fruit
  slices drying in the wind, blank seed packets to swap, flower
  steps for pollinators, ribbon dance pole, hammock in apple shade.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no Chorling
origins. Boards, packets, message leaf and book pages are blank,
nothing written.

## Placement (scripts/scenery.gd)
- Scale 1.15–1.2, pivot base centre, -Y faces camera; middle road
  (z~1.2 dipping south), cross road (x~22 bulging east), pond,
  windmill, Barley, waystones, spawns and story/batch2 landmarks
  kept clear; colliders on landmarks only (`chapter_light_lantern_stand`,
  `apple_shade_hammock`, festival arch feet only so the walk-under
  stays open).
- North: moss bells (9.5,-10), fox post (9.5,-5.5), festival arch
  (20,-15), owl perch (30,-18.5), chapter-light stand (33.5,-6),
  ribbon pole (40.5,-6). South: picnic (10,8), seed exchange
  (19,5), Chorling perch ring (20.5,12), drying rack (27,12.5),
  flower steps (31,14), hammock (37,14). Kit landmarks cull at
  58 m and skip the shadow pass inside `landmark()`: 12 draw
  calls only near Orchard Boughs, no new lights. Replace/merge
  decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| harvest_festival_arch | 1012 | 2.981 × 2.531 × 1.9 | 106320 | 51436 |
| owl_whisper_perch | 876 | 2.296 × 2.37 × 1.9 | 92340 | 45100 |
| fox_whisper_trail_post | 792 | 2.444 × 1.913 × 1.9 | 81508 | 39676 |
| moss_bell_quiet_corner | 704 | 2.501 × 1.7 × 1.9 | 72004 | 35428 |
| chorling_open_perch_ring | 634 | 2.41 × 1.82 × 1.9 | 66216 | 32608 |
| chapter_light_lantern_stand | 888 | 2.165 × 2.551 × 1.8 | 93624 | 45052 |
| harvest_picnic_blanket | 716 | 2.741 × 0.704 × 2.0 | 72392 | 35000 |
| fruit_garland_drying_rack | 1024 | 2.526 × 1.712 × 1.9 | 100856 | 48988 |
| seed_packet_exchange_stand | 780 | 2.552 × 1.662 × 1.9 | 80472 | 39244 |
| pollinator_flower_steps | 984 | 2.696 × 1.6 × 2.0 | 107532 | 52208 |
| ribbon_dance_pole | 836 | 2.567 × 2.57 × 2.063 | 83080 | 40300 |
| apple_shade_hammock | 848 | 2.876 × 2.21 × 1.9 | 87028 | 42292 |

## Build / verify
- Generator: `tools/build_orchard_boughs_batch3.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material `OrchardBoughsBatch3Vertex`,
  tri budget 1500 asserted, pivot base centre, metres, -Y
  faces camera).
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack
  `-vpf`, quantization declaration stripped after core-type
  verification; tris/bounds/`COLOR_0` asserted preserved):
  1,043,372 → 507,332 bytes total (-51.4%). Kit average 841
  tris / 42,277 packed bytes per prop (lean target avg ≤850
  tris).
- Preview sheet viewed and fixed before delivery (flower steps
  read as a brown wall — tallest step was in front; arch garland
  too sparse; ribbons too thin):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/orchard-boughs-batch-3-preview-sheet.png`
- Smokes: `tools/orchard_boughs_batch3_assets_smoke.gd` loads
  every GLB in the manifest and checks mesh/material counts,
  tris vs manifest and budget, AABB vs manifest, base pivot;
  `tools/orchard_boughs_batch3_placement_smoke.gd` checks all 12
  placed once, clear of roads/keep-clear points/each other,
  scale/yaw guidance and collider policy. Run after import:
  `godot --headless --path . --script res://tools/orchard_boughs_batch3_assets_smoke.gd`
