# Weeping Roots batch 4 kit (lean)

12 lean low-poly GLB props in `art/models/weeping_roots_batch4/` for
the Weeping Roots region, complementing `weeping_roots_story`,
`weeping_roots_batch2` and `weeping_roots_batch3` without duplicating
those kinds — rain chain/basin, morel shelter, wet arch, lantern
post, sap pool, mushroom umbrellas, root bench, rain barrels,
Chorling rain perch/swing/perch-swing, doorframe, reading nook, drip
curtain, puddle mirrors, moss lantern row, leaf bench, root bridge,
spore lamps, message board, rain gauge, fern planters, cellar hatch,
tea nook, salamander basking stones, rat burrow mouth, hollow
lantern row, moss bell shrine, dew basin, cushion bench, whisper
reed hollow, blank signpost, glowcap cluster and plank gate already
exist there, so this batch is the whisper-chain and cabal-clue
dressing instead: a turtle tide-letter nook, rat post sorting table,
salamander steam bath, moss bell root bower, chalk hand root board,
ring-of-ears seal stone, open Chorling berry ring perch,
chapter-light root stand, whisper listening bench, drip harp root
frame, glowcap market stall and dewberry root trellis. Built by the
Bellroot Asset Foundry (autonomous asset cycle, owner-approved
2026-12-17). Placed in `scripts/scenery.gd`
(`WEEPING_ROOTS_BATCH4_PLAN`). Not owner art approval.

## Lore / use served
- Every chapter ends on a light: `chapter_light_root_stand` is one
  large lit lantern over two small ones, and lit lanterns run
  through the whole kit.
- Chain of whispers: `turtle_tide_letter_nook` (friendly moss-backed
  turtle, blank tide-letter bottle), `rat_post_sorting_table`
  (blank letters pegged to dry, sorted blank piles, rat courier
  with post satchel) and `salamander_steam_bath` (salamander
  soaking in a warm stone bath) are neighbourly stops for a whisper
  being passed along.
- Quiet Chorus: `moss_bell_root_bower` is three moss-wrapped bells
  hanging still in a bent root arch over cushion stones — a small
  oddity, not an ambush.
- Hollow Hand: `chalk_hand_root_board` is a slate board with two
  chalk handprints — a clue only.
- Court of Listeners: `ring_of_ears_seal_stone` is a brass ring of
  eight small ears over a warm centre on a stone plinth — a seal
  only, nothing answered.
- Chorlings prominent and never caged: `chorling_berry_ring_perch`
  is an open ring perch with warm song-light, dewberry bowl offered
  and resting cushion — no door, no bars.
- Cozy rain-village everyday life, never grim, no species-coded
  villains: listening bench, drip harp, glowcap market stall,
  dewberry trellis.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no Chorling
origins. Letters, piles and book pages are blank, nothing written.

## Placement (scripts/scenery.gd)
- Scale 1.15–1.2, pivot base centre, -Y faces camera; south road
  (z~36–38.8), cross road (x~22), ponds, waystone, gateways,
  rainwick NPCs, Chorling spots, murmurs, sluice/cache/tablet and
  story/batch2/batch3 landmarks kept clear; colliders on landmarks
  only (`chapter_light_root_stand`, `whisper_listening_bench`,
  `chorling_berry_ring_perch`, `glowcap_market_stall` solid; moss
  bell bower + drip harp feet only so the walk-through stays open).
- North: moss bell bower (-15.5,27.5), turtle nook (-4.5,32.5),
  chapter-light stand (5.5,32), rat sorting table (36,32.5), chalk
  hand board (69,27.5). South: salamander bath (0,43), ring-of-ears
  stone (66,43.5), glowcap stall (-19,47), drip harp (24,47.5),
  Chorling ring (42,47.5), listening bench (51,47.5), dewberry
  trellis (60,47.5). Kit landmarks cull at 58 m and skip the shadow
  pass inside `landmark()`: 12 draw calls only near Weeping Roots,
  no new lights.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| turtle_tide_letter_nook | 776 | 2.72 × 1.646 × 2.0 | 76580 | 37160 |
| rat_post_sorting_table | 744 | 2.818 × 1.68 × 2.0 | 72296 | 35648 |
| salamander_steam_bath | 696 | 2.799 × 1.33 × 2.0 | 70424 | 34520 |
| moss_bell_root_bower | 880 | 3.102 × 2.46 × 2.0 | 82524 | 40544 |
| chalk_hand_root_board | 672 | 2.676 × 2.096 × 2.0 | 64296 | 31256 |
| ring_of_ears_seal_stone | 788 | 2.62 × 2.23 × 2.02 | 73812 | 36400 |
| chorling_berry_ring_perch | 572 | 2.746 × 2.2 × 2.0 | 55604 | 27416 |
| chapter_light_root_stand | 772 | 2.778 × 2.589 × 1.9 | 74876 | 36196 |
| whisper_listening_bench | 524 | 2.648 × 1.76 × 2.0 | 50388 | 24608 |
| drip_harp_root_frame | 872 | 2.886 × 2.13 × 2.0 | 83440 | 40376 |
| glowcap_market_stall | 884 | 2.909 × 1.901 × 2.0 | 81932 | 40328 |
| dewberry_root_trellis | 924 | 2.746 × 1.98 × 2.0 | 87368 | 42848 |

## Build / verify
- Generator: `tools/build_weeping_roots_batch4.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material `WeepingRootsBatch4Vertex`,
  tri budget 1500 asserted, pivot base centre, metres, -Y
  faces camera).
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack
  `-vpf`, quantization declaration stripped after core-type
  verification; tris/bounds/`COLOR_0` asserted preserved):
  873,540 → 427,300 bytes total (-51.1%). Kit average 759
  tris / 35,608 packed bytes per prop (lean target avg ≤850
  tris).
- Preview sheet viewed and fixed before delivery (turtle head
  hidden, moss boxes hid the bells, Chorling ring read flat —
  head moved camera-facing, moss moved behind the bells, ring
  turned to face the camera):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/weeping-roots-batch-4-preview-sheet.png`
- Smokes: `tools/weeping_roots_batch4_assets_smoke.gd` loads
  every GLB in the manifest and checks mesh/material counts,
  tris vs manifest and budget, AABB vs manifest, base pivot;
  `tools/weeping_roots_batch4_placement_smoke.gd` checks all 12
  placed once, clear of roads/keep-clear points/each other,
  scale/yaw guidance and collider policy. Run after import:
  `godot --headless --path . --script res://tools/weeping_roots_batch4_assets_smoke.gd`
