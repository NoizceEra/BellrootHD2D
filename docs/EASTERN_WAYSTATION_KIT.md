# Eastern Waystation kit

12 low-poly GLB props in `art/models/eastern_waystation/` for Chapter V
The Open Sky (Great Plains): the eastern waystation where Sedge's
lantern is still lit beside a blank, unreadable note, and Chorlings
carry the promise home as small lights. Wind-bent lean-to shelter,
Sedge's lit lantern shrine post, blank note board under a small roof,
traveller's bench with blanket, kettle hearth ring, water trough,
windgrass streamer poles, route cairn with blank marker stones,
supply crate stack with sacks, a friendly carved fox waymarker, a
small-lights Chorling carry-home perch arch and an open Chorling
perch. Built by the Bellroot Asset Foundry (autonomous asset cycle,
owner-approved 2026-12-17). PLACED 2026-12-18 (placement lane): all 12 props in Windgrass Reach
via `scripts/underroot/story_kit_props.gd` PLAINS_PLANS["windgrass"]
(SE terrace camp south of the platform + fox totem/route cairn on the
north roadside; shrine post offset clear of the existing shrine
interact ring). Smoke: `tools/eastern_waystation_placement_smoke.gd`.
Not owner art approval.

## Lore / use served
- Sedge's lantern still lit: `sedge_lantern_shrine_post` is the hero
  piece — wind-bent post, little canvas roof, crossarm, big lit amber
  lantern, ribbons and streamers blowing east (+X), dotted small
  lights at the stone base. Sedge is alive somewhere east; the
  lantern waits, tended.
- The note is blank: `blank_note_board` carries one big blank,
  unreadable sheet pinned centre with smaller blank notes beside it;
  the shrine tag, fox tag and cairn marker stones are blank too.
  Nothing written anywhere, nothing answered.
- Chorlings carry the promise home as small lights:
  `chorling_carry_home_arch` is an open arch dotted with warm small
  lights, side perch branches with nest bowls and an open swing
  cushion; `chorling_open_perch_waystation` trails dotted small
  lights toward home. Chorlings prominent and never caged — no door,
  no bars, open perches only.
- Chain-of-whispers neighbour: `fox_waymarker_totem`, a friendly
  carved fox (ears up, cream cheeks, tail curled round the post)
  marking the route east. No species-coded villains.
- A tended traveller's stop: `waystation_shelter` (open lean-to,
  bedroll, pack, lit lantern), `traveller_bench_blanket`,
  `kettle_hearth_ring` (low embers, brass kettle), 
  `water_trough_bucket`, `supply_crate_stack` left ready for whoever
  comes next. Cozy storybook, never grim.
- The plains wind is fixed and consistent: every streamer, ribbon,
  grass tuft and reed in the kit bends/blows the same way (+X) —
  `windgrass_streamer_poles`, `route_cairn` top streamers, shelter
  and perch streamers. Every chapter ends on a light: lit lanterns
  throughout the kit.

No open mystery is answered visually: no Bell maker/crack, no energy
source, no XII, no Listener, no wall builder, no Chorling origins.
Boards, tags, markers and the note are blank.

## Placement guidance (coordinator)
- Scale 1.1–1.3, pivot base centre, -Y faces camera; keep roads and
  the camera line clear; colliders on landmarks only
  (`waystation_shelter`, `sedge_lantern_shrine_post`,
  `blank_note_board`, `route_cairn`, `supply_crate_stack`,
  `chorling_carry_home_arch`).
- Cluster as one waystation stop beside the eastern route: shelter +
  hearth + bench + trough + supplies together, shrine post and note
  board as the lit focal pair facing the road, streamer poles and
  cairn marking the route east, fox totem at the turn, Chorling arch
  and perch as the cozy lit counterpoints. Keep streamer/grass wind
  direction (+X) consistent when rotating props. Replace/merge
  decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes |
|---|---|---|---|
| waystation_shelter | 906 | 3.565 × 2.261 × 2.3 | 71720 |
| sedge_lantern_shrine_post | 1138 | 2.79 × 2.928 × 2.0 | 101356 |
| blank_note_board | 776 | 3.297 × 2.627 × 1.9 | 61076 |
| traveller_bench_blanket | 852 | 3.429 × 0.977 × 2.0 | 67344 |
| kettle_hearth_ring | 1136 | 3.137 × 1.516 × 2.1 | 99240 |
| water_trough_bucket | 806 | 3.348 × 1.1 × 2.31 | 64432 |
| windgrass_streamer_poles | 1168 | 4.071 × 2.785 × 1.9 | 99152 |
| route_cairn | 1092 | 2.69 × 2.313 × 2.0 | 106200 |
| supply_crate_stack | 1252 | 3.436 × 2.447 × 2.1 | 100080 |
| fox_waymarker_totem | 926 | 2.613 × 2.628 × 2.0 | 78796 |
| chorling_carry_home_arch | 1420 | 3.49 × 2.613 × 2.1 | 122772 |
| chorling_open_perch_waystation | 1144 | 2.846 × 2.16 × 2.0 | 99348 |

## Build / verify
- Generator: `tools/build_eastern_waystation.py` (Blender headless,
  procedural primitives only, per-vertex colour, one mesh + ONE
  vertex-colour material `EasternWaystationVertex`, tri budget 1500
  asserted, pivot base centre, metres, -Y faces camera).
- Purified with `gltf-transform prune` (gltfpack/meshopt skipped);
  trimesh verified after prune: 1 mesh, `COLOR_0` present, tris and
  AABB match MANIFEST.json, all < 1500.
- Smoke: `tools/eastern_waystation_assets_smoke.gd` loads every GLB
  in `art/models/eastern_waystation/MANIFEST.json` and checks
  mesh/material counts, tris vs manifest and budget, AABB vs
  manifest, base pivot (98 checks). Run after import:
  `godot --headless --path . --script res://tools/eastern_waystation_assets_smoke.gd`
  (Godot import/smoke run by the wave coordinator, serialized.)
