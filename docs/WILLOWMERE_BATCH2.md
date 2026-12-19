# Willowmere batch 2 kit

12 low-poly GLB props in `art/models/willowmere_batch2/` for
Willowmere/Reedmarsh (story bible digest, Ch II): the chain of
whispers passes through here — frogs sing, turtles carry
tide-letters, owls pass overhead — and the Quiet Chorus marks its
places with small moss bells. Reed ferry dock post, frog choir lily
pads, turtle basking stones, owl roost arch, moss bell buoy, reed
weaver frame, marsh lantern row, willow root bench, dew net gate,
open heron fishing perch, peat tea table and open Chorling reed
swing. Built by the Bellroot Asset Foundry (autonomous asset cycle,
owner-approved 2026-12-17). **Placed 2026-12-18** (Ember placement lane) in Reedmarsh via
`scripts/scenery.gd` `WILLOWMERE_BATCH2_PLAN`; see Placement
below. Not owner art approval.

## Lore / use served
- Chain of whispers: `frog_choir_lily_pads` (six frogs around a
  Quiet Chorus moss bell, blank sheet music — the dusk choir),
  `turtle_basking_stones` + `reed_ferry_dock_post` (turtles,
  tide-letter bottles, blank tide-letters drying / in the satchel),
  `owl_roost_arch` (nest bowls, feather tokens, blank letter drop
  box — owls passing through).
- Quiet Chorus: `moss_bell_buoy` carries three small local moss
  bells on a floating reed buoy. Local bells only, not the Great
  Bell.
- Marsh life: `reed_weaver_frame` (half-woven mat), `marsh_lantern_row`
  (rising posts, festoon lights, frog guide — the chapter ends on a
  light), `willow_root_bench`, `dew_net_gate` (gate swung OPEN, dew
  jars), `heron_fishing_perch` (open snag, nest platform, blank
  tally board), `peat_tea_table` (steaming kettle, frog guest).
- Chorlings prominent and never caged: `chorling_reed_swing` is an
  open cushion swing under a willow arch — no door, no bars, berry
  and water dishes beside it.
- Willowmere decor rule honoured in design: each prop is a
  self-contained replace/merge cluster on its own marsh clearing
  disc; place as replacements, do not stack on existing decor.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no Chorling
origins. Letters, sheet music and the tally board are blank.

## Placement (2026-12-18, Ember placement lane)
South marsh (the willowmere_story set holds the north strip):
turtle basking stones / frog choir lily pads / reed ferry dock
post on the west pond (125,-14) shores, moss bell buoy floating
on the middle pond (146,-17), heron fishing perch on the east
pond (162,-15) west shore, open Chorling reed swing on the east
bank, willow root bench + reed weaver frame + peat tea table as
the west-bank neighbourly group, marsh lantern row east of the
cross road, dew net gate (swung open, feet colliders only) at
the west threshold, owl roost arch (feet only) at the east
threshold. Roads, waystone, Sunken Hollow door, all creature
spawns, story set and camera line clear (2.5D); landmark
colliders only, 58 m cull, shadow off, no new lights.
Smoke: `tools/willowmere_batch2_placement_smoke.gd` 597/0;
shot: `tools/willowmere_batch2_shot.gd`. Kit audit
521/557 -> 533/557 (96%); remaining unplaced vfx +
fogwood_batch3 (claimed). Inside stays 83/83.

## Placement guidance (coordinator, as built)
- Scale 1.1–1.3, pivot base centre, -Y faces camera; keep roads and
  the camera line clear; colliders on landmarks only
  (`owl_roost_arch`, `dew_net_gate`, `chorling_reed_swing`,
  `willow_root_bench`, `reed_weaver_frame`, `heron_fishing_perch`).
- Cluster: dock post + basking stones + moss bell buoy on the water
  edge; frog choir at a mirror pool; lantern row along the marsh
  path; weaver frame, root bench, peat tea table and Chorling swing
  as the neighbourly bank-side group; owl arch and dew gate as
  pass-through markers. Replace/merge decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes (packed) |
|---|---|---|---|
| reed_ferry_dock_post | 1052 | 3.328 × 1.89 × 2.2 | 53352 |
| frog_choir_lily_pads | 1458 | 3.286 × 1.358 × 2.3 | 83628 |
| turtle_basking_stones | 1396 | 3.457 × 1.3 × 2.567 | 75332 |
| owl_roost_arch | 1198 | 3.371 × 3.03 × 2.1 | 59868 |
| moss_bell_buoy | 1490 | 3.309 × 2.147 × 2.2 | 76264 |
| reed_weaver_frame | 1498 | 3.241 × 1.95 × 2.109 | 68144 |
| marsh_lantern_row | 1472 | 3.612 × 2.385 × 2.15 | 75424 |
| willow_root_bench | 910 | 3.29 × 2.8 × 2.2 | 46500 |
| dew_net_gate | 1424 | 3.47 × 2.39 × 2.1 | 75148 |
| heron_fishing_perch | 1034 | 3.165 × 2.44 × 2.27 | 53124 |
| peat_tea_table | 1498 | 3.39 × 1.56 × 2.51 | 73432 |
| chorling_reed_swing | 1436 | 3.32 × 3.08 × 2.216 | 76420 |

## Build / verify
- Generator: `tools/build_willowmere_batch2.py` (Blender headless,
  procedural primitives only, per-vertex colour, one mesh + ONE
  vertex-colour material `WillowmereBatch2Vertex`, tri budget 1500
  asserted, pivot base centre, metres, -Y faces camera).
- Packed with `tools/pack_kit_glbs.py` (gltfpack `-vpf` + KHR
  declaration strip, verified tris/bounds/COLOR_0 preserved):
  1,677,928 → 816,636 bytes (−51.3%).
- Smoke: `tools/willowmere_batch2_assets_smoke.gd` loads every GLB
  in `art/models/willowmere_batch2/MANIFEST.json` and checks
  mesh/material counts, tris vs manifest and budget, AABB vs
  manifest, base pivot. Run after import:
  `godot --headless --path . --script res://tools/willowmere_batch2_assets_smoke.gd`
