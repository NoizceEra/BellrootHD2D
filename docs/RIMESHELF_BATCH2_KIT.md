# Rimeshelf batch 2 kit

12 low-poly GLB props in `art/models/rimeshelf_batch2/` for the
Rimeshelf region (lowest coverage ~50%), complementing the existing
`rimeshelf_story` kit (frozen peal shrine, frost bell post, snow
cairn, ice sound shard, hoarwen marker, frozen pool rim, rime pine
sapling, snowdrift mound, ice lantern, glacier waystone) without
duplicating those kinds. Cozy snow dressing: a lantern post, ice
chimes, a sled bench, a snowshoe rack, an icicle arch, a kettle
hearth, snow pines, an ice-fishing hole, a wool blanket line, rime
crystals and an open Chorling perch. Built by the Bellroot Asset
Foundry (autonomous asset cycle, owner-approved 2026-12-17).
Ships UNPLACED: placement in `scripts/scenery.gd` is a later
serialized slice (no scenery edits in this change).
Not owner art approval.

## Lore / use served
- Snow as somewhere villagers live well — sledding, fishing,
  drying wool, warming kettles — cozy storybook, never grim, no
  species-coded villains.
- Every chapter ends on a light: lit lanterns run through the kit,
  heroed by `snow_lantern_post` (big lantern on a trail-post arm).
- Chorlings prominent and never caged: `chorling_snow_perch` is an
  open branch arch with snow puffs, open swing perch and nest bowl
  with a warm song-light — no door, no bars.
- Frozen Peal as hint only: `frozen_peal_echo_stone` rests a small
  plain silver bell in snow with still ice echo rings around it.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no Chorling
origins.

## Props

| id | tris | bytes before pack | bytes packed | size m (x×y×z) |
|---|---|---|---|---|
| `snow_lantern_post` | 794 | 65308 | 38860 | 2.592×2.46×1.81 |
| `ice_chime_frame` | 888 | 73120 | 43492 | 2.913×2.089×1.901 |
| `frozen_peal_echo_stone` | 794 | 70072 | 41496 | 2.838×2.519×1.996 |
| `sled_bench` | 830 | 67164 | 39912 | 3.14×1.389×1.996 |
| `snowshoe_rack` | 948 | 76288 | 45412 | 2.749×1.629×1.901 |
| `icicle_arch_small` | 824 | 69376 | 41316 | 3.028×2.56×1.996 |
| `frost_kettle_hearth` | 844 | 71444 | 42396 | 2.855×2.194×1.996 |
| `pine_snow_cluster` | 1080 | 87688 | 52092 | 3.034×2.296×2.091 |
| `ice_fishing_hole` | 786 | 65616 | 39048 | 2.934×1.047×2.091 |
| `wool_blanket_line` | 956 | 80748 | 47620 | 3.087×2.059×1.901 |
| `rime_crystal_cluster` | 854 | 70352 | 41736 | 2.859×1.874×1.92 |
| `chorling_snow_perch` | 1110 | 98348 | 57916 | 3.052×2.588×2.091 |

Kit average 892 tris and
44275 packed bytes per prop —
inside the quality-ratchet budgets (kit avg tris max 974).

## Build / standards
- Generator: `tools/build_rimeshelf_batch2.py` (Blender headless,
  procedural primitives only, no textures, per-vertex colour, one
  mesh + ONE vertex-colour material `RimeshelfBatch2Vertex` per
  prop, tri budget 1500 asserted, pivot base centre, metres,
  -Y faces camera).
- Purify: `gltf-transform inspect` + `prune`, then packed at build
  with `tools/pack_kit_glbs.py` (gltfpack `-vpf` only, never
  `-cc`/quantization — Godot 4.7.2 rejects it).
- Smoke: `tools/rimeshelf_batch2_assets_smoke.gd` loads every GLB
  from the manifest and checks mesh/material counts, tris, AABB
  and base pivot.

## Placement guidance (later serialized slice)
- Scale 1.1–1.3, roads and camera line clear, colliders on
  landmarks only (`icicle_arch_small`, `frozen_peal_echo_stone`,
  `pine_snow_cluster`).
- `snow_lantern_post` / `ice_chime_frame`: trail edges and village
  entries. `sled_bench`, `snowshoe_rack`, `wool_blanket_line`,
  `frost_kettle_hearth`: near Rimeshelf homes/rest spots.
  `ice_fishing_hole`: on frozen water only, flat. `icicle_arch_small`:
  straddling a path (walk-under). `chorling_snow_perch`: open
  ground near story beats, never enclosed. `rime_crystal_cluster`
  and `pine_snow_cluster`: region-edge dressing, repeatable.
  `frozen_peal_echo_stone`: near the Frozen Peal shrine approach.
