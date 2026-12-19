# Wren Epilogue kit

12 low-poly GLB props in `art/models/wren_epilogue/` for the Epilogue:
Wren reads the hero's letter at the mended crossing and lights a
second lantern (story bible digest, epilogue beat). Twin lantern
post (one lit, second unlit-ready), mended crossing rail, Wren's
letter-reading desk, picture-book frame stand, hero letter tray,
small local crossing bell, low garden wall with open mended gate,
dewberry bowl table, companion-swap bench, open Chorling carry-home
perch, dawn horizon marker and Wren's garden bench. Built by the
Bellroot Asset Foundry (autonomous asset cycle, owner-approved
2026-12-17). Placed in `scripts/scenery.gd` (`WREN_EPILOGUE_PLAN` /
`_chimecross_wren_epilogue`) as an epilogue garden nook in a
west/south crescent around the Chimecross story circle; the second
lantern post is placed glowing, the Chorling perch feet-only (open,
never caged). Placement smoke:
`tools/wren_epilogue_placement_smoke.gd`. Not owner art approval.

## Lore / use served
- The epilogue beat: `second_lantern_post` is the hero piece — tall
  crossing post, twin lanterns on a crossarm, one lit amber and the
  second cool pale and unlit-ready beside it, waiting for Wren's
  hand; dotted small lights at the stone base. The story ends on a
  light. `wren_letter_reading_desk` carries the hero's letter as a
  BLANK sheet with spectacles, teacup and a lit candle lantern.
- Letters and pages are blank: `hero_letter_tray` tiers of blank
  envelopes with blank wax seals, `picture_book_frame_stand` a
  framed blank picture-book page (no image shown), the desk letter
  and bench letter blank. Nothing written anywhere, nothing answered.
- The mended crossing: `mended_crossing_rail` (weathered rails
  spliced with fresh pale mending planks, rope lashings),
  `crossing_bell_post` (small LOCAL brass crossing bell with rope
  pull — not the Great Bell), `garden_wall_mended_gate` (low
  friendly wall, hedge on top, mended gate swung OPEN — the garden
  wall as welcome, never a barrier).
- Home and neighbours: `dewberry_bowl_table`, `companion_swap_bench`
  (cloak hooks, satchels, cushions — the companion-swap spot),
  `wren_garden_bench` (cushion, watering can, potted seedlings),
  `dawn_horizon_marker` (blank sun-disc carving, plain ray ticks,
  dawn streamers blowing +X). Cozy storybook, never grim.
- Chorlings carry the promise home: `chorling_carry_home_perch` is
  an open arch with five small lit hanging lanterns, nest bowls and
  an open swing cushion. Chorlings prominent and never caged — no
  door, no bars, open perches only.

No open mystery is answered visually: no Bell maker/crack, no energy
source, no XII, no Listener, no wall builder, no Chorling origins.
Letters, pages, envelopes, seals and the sun disc are blank.

## Placement guidance (coordinator)
- Scale 1.1–1.3, pivot base centre, -Y faces camera; keep roads and
  the camera line clear; colliders on landmarks only
  (`second_lantern_post`, `mended_crossing_rail`,
  `crossing_bell_post`, `garden_wall_mended_gate`,
  `chorling_carry_home_perch`, `dawn_horizon_marker`).
- Cluster at the mended crossing / Chimecross garden edge: second
  lantern post + reading desk + letter tray as the lit epilogue
  focal group facing the road, mended rail and crossing bell along
  the crossing, garden wall gate and garden bench on the home side,
  dewberry table and companion-swap bench as neighbourly pauses,
  Chorling arch and dawn marker as the cozy lit counterpoints.
  Keep streamer wind direction (+X) consistent when rotating props.
  Replace/merge decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes |
|---|---|---|---|
| second_lantern_post | 1352 | 2.852 × 3.108 × 2.0 | 124116 |
| mended_crossing_rail | 1232 | 3.69 × 1.252 × 1.9 | 100320 |
| wren_letter_reading_desk | 962 | 2.827 × 1.531 × 2.17 | 78268 |
| picture_book_frame_stand | 848 | 2.757 × 2.16 × 2.0 | 72284 |
| hero_letter_tray | 1290 | 2.587 × 2.15 × 2.0 | 101776 |
| crossing_bell_post | 964 | 2.694 × 2.237 × 2.0 | 78440 |
| garden_wall_mended_gate | 1192 | 3.98 × 1.41 × 2.246 | 104892 |
| dewberry_bowl_table | 1430 | 2.973 × 1.56 × 2.2 | 120512 |
| companion_swap_bench | 1254 | 3.383 × 2.092 × 2.0 | 100668 |
| chorling_carry_home_perch | 1396 | 3.328 × 2.58 × 2.1 | 115788 |
| dawn_horizon_marker | 1276 | 3.749 × 2.63 × 2.0 | 118116 |
| wren_garden_bench | 1358 | 3.193 × 1.302 × 2.1 | 107120 |

## Build / verify
- Generator: `tools/build_wren_epilogue.py` (Blender headless,
  procedural primitives only, per-vertex colour, one mesh + ONE
  vertex-colour material `WrenEpilogueVertex`, tri budget 1500
  asserted, pivot base centre, metres, -Y faces camera).
- Purified with `gltf-transform prune` (gltfpack/meshopt skipped);
  pygltflib verified after prune: 1 mesh, 1 primitive, 1 material,
  `COLOR_0` present, tris match MANIFEST.json, all < 1500.
- Smoke: `tools/wren_epilogue_assets_smoke.gd` loads every GLB in
  `art/models/wren_epilogue/MANIFEST.json` and checks
  mesh/material counts, tris vs manifest and budget, AABB vs
  manifest, base pivot (98 checks). Run after import:
  `godot --headless --path . --script res://tools/wren_epilogue_assets_smoke.gd`
  (Godot import/smoke run by the wave coordinator, serialized —
  verification pending coordinator.)
