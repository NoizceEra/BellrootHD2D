# Storm Crown batch 9 kit (lean)

12 lean low-poly GLB props in `art/models/stormcrown_batch9/` for
the Storm Crown region, complementing `stormcrown_story`,
`stormcrown_batch2`–`stormcrown_batch8` without duplicating
those kinds. Thunder-toll reply / dawn-after-storm dressing:
the whisper chain in reply forms, cabal reply marks, an open
Chorling dawn blanket nest, a lantern reply mirror and a
rainbow ribbon archlet. Built by the Bellroot Asset Foundry
(autonomous asset cycle, owner-approved 2026-12-17). Placed in
`scripts/scenery.gd` (`STORMCROWN_BATCH9_PLAN`). Not owner art
approval.

## Lore / use served
- Chain of whispers replying at dawn: `frog_dawn_dew_cup_stand`,
  `turtle_sunrise_tea_stone`, `owl_reply_scroll_rack` (blank
  tied scrolls), `fox_dawn_map_table` (blank map, plain pins)
  and `salamander_ember_keeper_brazier`.
- Cabal reply marks, tastefully: eight moss-wrapped quiet bells
  in reply pairs on `moss_bell_reply_chime_ladder` (Quiet
  Chorus), one chalk hand on `chalk_hand_dawn_notice_easel`
  (Hollow Hand), and a ring of eight small ears with hanging
  answer tokens on `ring_of_ears_answer_token_wreath_post`
  (Court of Listeners seal mark only — no Listener shown).
- Chorlings prominent and never caged:
  `chorling_dawn_blanket_nest` is folded blankets on a broad
  open stump with warm song-light resting open — no door, no
  bars, no roof.
- Every chapter ends on a light: lit lanterns run through the
  whole kit and `lantern_reply_mirror_post` catches first light.
- Cozy storybook, never grim, no species-coded villains.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no
Chorling origins. Scrolls, map and ledger are blank.

## Placement (scripts/scenery.gd)
- Scale 1.15, pivot base centre, -Y faces camera; roads
  (cross road x~80–82.5, long roads z~±36) and the camera line
  clear; tall pieces north; colliders on landmarks only
  (`lantern_reply_mirror_post`,
  `moss_bell_reply_chime_ladder`,
  `ring_of_ears_answer_token_wreath_post`).
- Mirror post (89,-50), rainbow archlet (96.5,-50), moss-bell
  ladder (106.5,-50), owl scroll rack (98.5,-29), ring-of-ears
  wreath (105.5,-29), frog dew stand (90,-27), turtle tea
  stone (96,-23.5), fox map table (102,-21.5), token tray
  table (96,-7.5), salamander brazier (98,9.5), chalk easel
  (96,17.5), Chorling blanket nest (94,28). Region saturated
  after batches 2–8: spacing vs prior-kit rows ≥2.4 m
  (rimeshelf batch6 precedent, documented in the placement
  smoke); authored keep-clear radii unchanged. Kit landmarks
  cull at 58 m and skip the shadow pass inside `landmark()`:
  12 draw calls only near Storm Crown, no new lights.
  Replace/merge decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| lantern_reply_mirror_post | 678 | 2.331 × 2.238 × 1.9 | 66396 | 32148 |
| thunder_toll_token_tray_table | 476 | 2.504 × 0.98 × 1.9 | 46000 | 22656 |
| dawn_rainbow_ribbon_archlet | 852 | 2.541 × 2.236 × 1.9 | 81520 | 39916 |
| chorling_dawn_blanket_nest | 560 | 2.373 × 1.298 × 1.9 | 55480 | 26884 |
| owl_reply_scroll_rack | 920 | 2.426 × 1.7 × 1.9 | 88872 | 43564 |
| frog_dawn_dew_cup_stand | 654 | 2.513 × 1.405 × 1.9 | 68360 | 33084 |
| turtle_sunrise_tea_stone | 622 | 2.44 × 0.948 × 1.9 | 62800 | 29776 |
| fox_dawn_map_table | 544 | 2.703 × 1.16 × 1.9 | 57036 | 27988 |
| salamander_ember_keeper_brazier | 700 | 2.636 × 1.15 × 1.9 | 73224 | 34684 |
| moss_bell_reply_chime_ladder | 1036 | 2.373 × 2.052 × 1.9 | 104632 | 49420 |
| chalk_hand_dawn_notice_easel | 436 | 2.398 × 1.784 × 1.9 | 42768 | 21096 |
| ring_of_ears_answer_token_wreath_post | 754 | 2.348 × 2.162 × 1.9 | 71276 | 34528 |

## Build / verify
- Generator: `tools/build_stormcrown_batch9.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material `StormCrownBatch9Vertex`,
  tri budget 1500 asserted, pivot base centre, metres, -Y
  faces camera).
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack
  `-vpf` only, never `-cc`; tris/bounds/`COLOR_0` asserted
  preserved): 818,364 → 395,744 bytes total (-51.6%).
  Kit average 686.0 tris / 32,979 packed bytes per prop
  (lean; leaner than kit-wide averages, so the quality
  ratchet averages improve — coordinator updates the ledger).
- Preview sheet viewed before delivery (all 12 read clearly;
  rainbow archlet, chalk hand and ear wreath legible, Chorling
  nest open):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/stormcrown-batch-9-preview-sheet.png`
- Smokes: `tools/stormcrown_batch9_assets_smoke.gd` and
  `tools/stormcrown_batch9_placement_smoke.gd`. Run after
  import:
  `godot --headless --path . --script res://tools/stormcrown_batch9_assets_smoke.gd`
