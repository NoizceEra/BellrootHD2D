# Weeping Roots batch 2 kit

12 low-poly GLB props in `art/models/weeping_roots_batch2/` for the
Weeping Roots region, complementing the existing
`weeping_roots_story` kit (Chorling rain perch, drip basin cluster,
morel shelter, mushroom umbrella cluster, old root doorframe, rain
barrel set, rain chain post, root bench moss, root lantern post, sap
pool rim, wet root arch) without duplicating those kinds. Cozy
rain/root/mushroom village dressing: a root hollow reading nook, a
drip curtain arch, puddle mirror stones, a moss lantern row, a leaf
canopy bench, a root bridge mini span, a spore lamp cluster, a blank
bark message board, a rain gauge totem, a fern planter row, a root
cellar hatch and an open Chorling rain swing. Built by the Bellroot
Asset Foundry (autonomous asset cycle, owner-approved 2026-12-17).
Placed 2026-12-18 (Ember placement lane): all 12 props in
Weeping Roots via `WEEPING_ROOTS_BATCH2_PLAN` in
`scripts/scenery.gd` — tall north row (reading nook, moss lantern
row, bark message board, drip curtain arch, rain gauge totem,
root cellar hatch), cozy south row (puddle mirror stones, leaf
canopy bench, spore lamp cluster, root bridge mini span, fern
planter row, open Chorling rain swing). Roads/camera/ponds/NPCs/
Chorling spots/murmurs/story-kit props clear; colliders on
landmarks only (hatch + swing solid, arch + bridge feet only);
shared vertex-colour material, shadow off, 58 m cull, no new
lights (C04.7/C04.8). Placement smoke
`tools/weeping_roots_batch2_placement_smoke.gd` 688/0, selftest
605/0. Kit audit 461/533 -> 473/533 (89%). Not owner art approval.

## Lore / use served
- Weeping Roots as somewhere villagers live well in the rain —
  reading under roots, measuring the rainfall, leaving blank notes,
  storing preserves in a root cellar — cozy storybook, never grim,
  no species-coded villains.
- Chorlings prominent and never caged: `chorling_rain_swing` is an
  open wet root arch with open swing perch under a dripping leaf
  umbrella and a nest bowl with a warm song-light — no door, no bars.
- Every chapter ends on a light: lit lanterns run through the kit,
  plus glowing spore lamps.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no Chorling
origins. The message board and its pinned notes are blank.

## Props

| id | tris | bytes before pack | bytes packed | size m (x×y×z) |
|---|---|---|---|---|
| `root_hollow_reading_nook` | 776 | 81328 | 39460 | 3.039×2.46×2.1 |
| `drip_curtain_arch` | 984 | 100512 | 48384 | 3.081×2.54×2.1 |
| `puddle_mirror_stones` | 840 | 86720 | 42244 | 3.096×0.806×2.158 |
| `moss_lantern_row` | 928 | 100352 | 48752 | 3.296×1.348×2.0 |
| `leaf_canopy_bench` | 632 | 65092 | 31636 | 3.037×2.272×2.147 |
| `root_bridge_mini_span` | 760 | 79576 | 38896 | 3.248×1.164×2.1 |
| `spore_lamp_cluster` | 904 | 103732 | 50548 | 2.9×1.515×2.1 |
| `bark_message_board` | 744 | 77868 | 38308 | 2.895×2.452×2.1 |
| `rain_gauge_totem` | 820 | 83932 | 41152 | 2.764×2.46×2.008 |
| `fern_planter_row` | 1124 | 120644 | 58112 | 3.238×1.15×2.054 |
| `root_cellar_hatch` | 780 | 79776 | 39016 | 3.109×1.271×2.197 |
| `chorling_rain_swing` | 950 | 98420 | 47944 | 3.016×2.567×2.2 |

Kit average 854 tris and 43704 packed bytes per prop — inside the
quality-ratchet budgets (avg ≤900 tris, avg ≤45KB packed) and below
the current kit averages (969 tris / 47.8KB), so the ratchet holds.
Total 1077952 → 524452 bytes (-51.3%) after prune + pack.

## Build / standards
- Generator: `tools/build_weeping_roots_batch2.py` (Blender
  headless, procedural primitives only, no textures, per-vertex
  colour, one mesh + ONE vertex-colour material
  `WeepingRootsBatch2Vertex` per prop, tri budget 1500 asserted,
  pivot base centre, metres, -Y faces camera).
- Purify: `gltf-transform prune` (drops the unused TEXCOORD_0
  accessor), then packed at build with `tools/pack_kit_glbs.py`
  (gltfpack `-vpf` only, never `-cc`/quantization — Godot 4.7.2
  rejects it); tris/bounds/COLOR_0 verified preserved by the pack
  script's asserts.
- Smoke: `tools/weeping_roots_batch2_assets_smoke.gd` loads every
  GLB from the manifest and checks mesh/material counts, tris, AABB
  and base pivot.

## Placement guidance (followed by the placement slice)
- Scale 1.1–1.3, roads and camera line clear, colliders on
  landmarks only (`drip_curtain_arch`, `root_bridge_mini_span`,
  `chorling_rain_swing`, `root_cellar_hatch`).
- `drip_curtain_arch`: straddling a village path (walk-under, drip
  strands at the sides). `root_bridge_mini_span`: over a stream or
  drainage dip on a path. `root_hollow_reading_nook`,
  `leaf_canopy_bench`, `spore_lamp_cluster`: quiet corners near
  homes. `bark_message_board`, `rain_gauge_totem`,
  `moss_lantern_row`: village centre / path edges.
  `puddle_mirror_stones`, `fern_planter_row`: repeatable ground
  dressing. `root_cellar_hatch`: against a mound or home wall.
  `chorling_rain_swing`: open ground near story beats, never
  enclosed.
