# Hollow Hand kit

12 low-poly GLB props in `art/models/hollow_hand/` for Chapter IV
(Hollow Hand / Hob Wickerby, story beat #36): chalk hands pressed on
dark switches, machines switched off so the truth can be heard, Hob's
workbench, unlit lamps, a hand-shaped hollow, a lever row, chalking
tools, a cable spool, a salamander warming stone, a lamp-tender's
rest, a blank OFF notice board and an open Chorling perch dusted with
chalk. Built by the Bellroot Asset Foundry (autonomous asset cycle,
owner-approved 2026-12-17). Placed 2026-12-18 (Ember assets lane) via
`scripts/underroot/story_kit_props.gd` UNDERROOT_PLANS across six
Chapter IV regions; placement smoke
`tools/hollow_hand_placement_smoke.gd` (360/0). Not owner art
approval.

## Lore / use served
- The Hollow Hand's mark: a white chalk hand print (palm, four
  fingers, thumb, smudge) on `chalk_hand_switch_post`,
  `dark_switch_machine`, `chalk_hand_lamp_unlit`, `switch_lever_row`
  (under the OFF lever), `chalk_bucket_tools`, `blank_off_notice_board`
  (corner), `chorling_open_perch_chalk` (post tag + switch box) and
  smaller prints on `hand_hollow_wall_panel`, `hob_wickerby_workbench`,
  `lamp_tender_stool_lantern`, `coiled_cable_spool` (slate tag) and
  `salamander_warming_stone` (stone edge).
- Switch machines off to learn truth: levers thrown down/OFF with red
  knobs, dark unlit amber lamp glass, blank dials with needles at
  rest, one cable unplugged and coiled (`dark_switch_machine`,
  `switch_lever_row`, `coiled_cable_spool` with unplugged brass plug).
  What the machines powered is not shown and not answered.
- Hob Wickerby, lamp-tender not villain: `hob_wickerby_workbench`
  (hammer, wrench, rope, blank notebook, chalk sticks, mug, stool)
  and `lamp_tender_stool_lantern` (dark lantern resting on a stool,
  blank notebook, spare unlit lantern) are a working tender's rest.
  Cozy storybook, never grim, no species-coded villains.
- `hand_hollow_wall_panel`: root-and-stone panel with a hand-shaped
  hollow (dark hand silhouette, chalk-dusted rim) and small chalk
  prints either side, as if visitors tried the fit.
- Chain-of-whispers neighbours: `salamander_warming_stone` (flat warm
  stone, cushion ring, moss, dishes, small unlit lamp; no animal
  figure) for salamander guests.
- Chorlings prominent and never caged: `chorling_open_perch_chalk`
  is an open branch + swing + nest bowl, chalk-dusted, warm lamp lit
  (every chapter ends on a light), dark switch box OFF behind it.
- `blank_off_notice_board`: big blank sheet and pinned blank notes,
  nothing written anywhere.

No open mystery is answered visually: no energy-source explanation,
no Bell maker/crack, no XII, no Listener, no wall builder, no
Chorling origins. Boards and notebooks are blank.

## Placement (2026-12-18)
- Scale 1.1–1.2, pivot base centre, -Y faces camera; roads, ports,
  houses, sites and NPC spots kept clear (smoke-asserted); colliders
  on landmarks only (`dark_switch_machine`, `hand_hollow_wall_panel`,
  `switch_lever_row`, `coiled_cable_spool`); shared vertex-colour
  material, shadow off, no new lights, max 3 props streamed/region.
- Refuge: Hob's workbench NW of the rest hall, lamp-tender's stool
  between rest hall and provisions, warming stone SE rest stop.
  Hushbell: chalk switch post + unlit lamp at the dark ends of the
  house row, blank OFF board SW. Accord: OFF lever row NW, chalk
  bucket SE. Archive: dark switch machine NE, hand hollow panel SW.
  Annex: coiled cable spool SE. Vault: open chalk Chorling perch NW.

## Props
| id | tris | size m (x,y,z) | bytes |
|---|---|---|---|
| chalk_hand_switch_post | 844 | 2.568 × 2.469 × 1.9 | 74664 |
| dark_switch_machine | 1114 | 3.155 × 2.28 × 2.0 | 92048 |
| hob_wickerby_workbench | 1236 | 3.138 × 2.15 × 2.1 | 100848 |
| chalk_hand_lamp_unlit | 812 | 2.378 × 2.93 × 1.8 | 70600 |
| hand_hollow_wall_panel | 1388 | 3.348 × 2.75 × 1.7 | 126244 |
| switch_lever_row | 1034 | 3.3 × 1.95 × 1.9 | 88320 |
| chalk_bucket_tools | 1164 | 2.608 × 1.482 × 1.9 | 93532 |
| coiled_cable_spool | 1284 | 2.744 × 1.834 × 2.232 | 102644 |
| salamander_warming_stone | 974 | 2.758 × 1.208 × 2.0 | 91412 |
| lamp_tender_stool_lantern | 942 | 2.552 × 2.028 × 1.903 | 79652 |
| blank_off_notice_board | 1170 | 3.248 × 2.75 × 1.7 | 95484 |
| chorling_open_perch_chalk | 1460 | 2.706 × 2.1 × 1.91 | 131564 |

## Build / verify
- Generator: `tools/build_hollow_hand.py` (Blender headless,
  procedural primitives only, per-vertex colour, one mesh + ONE
  vertex-colour material `HollowHandVertex`, tri budget 1500
  asserted, pivot base centre, metres, -Y faces camera).
- Purified with `gltf-transform prune` (gltfpack skipped); trimesh
  verified after prune: 1 mesh, `COLOR_0` present with 14–26 unique
  colours per prop, tris and AABB match MANIFEST.json, all < 1500.
- Smoke: `tools/hollow_hand_assets_smoke.gd` loads every GLB in
  `art/models/hollow_hand/MANIFEST.json` and checks mesh/material
  counts, tris vs manifest and budget, AABB vs manifest, base pivot.
  Run after import:
  `godot --headless --path . --script res://tools/hollow_hand_assets_smoke.gd`
  (Godot import/smoke run by the wave coordinator, serialized.)
