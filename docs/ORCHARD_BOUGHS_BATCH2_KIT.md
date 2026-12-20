# Orchard Boughs batch 2 kit

12 low-poly GLB props in `art/models/orchard_boughs_batch2/` for the
Orchard Boughs region (~55%/120%, lowest region tier), complementing
the existing `orchard_boughs_story` kit (Chorling blossom perch,
cider press, fruit crate cluster, grafting bench, harvest basket
cluster, harvest ladder cart, kind scarecrow, orchard bell post,
streamer pole set, wind chime post, windbent sapling) without
duplicating those kinds. Cozy orchard dressing: beehive skeps, a
blossom archway, cider barrels, cooling pies, a pruning tool post,
a fox offering stump, an apple sorting table, a windfall
wheelbarrow, an apple-bobbing tub, a harvest weigh station, a
sapling nursery row and an open Chorling song swing. Built by the
Bellroot Asset Foundry (autonomous asset cycle, owner-approved
2026-12-17). PLACED 2026-12-18 (Ember placement lane):
`ORCHARD_BOUGHS_BATCH2_PLAN` in `scripts/scenery.gd`, guarded by
`tools/orchard_boughs_batch2_placement_smoke.gd` (981/0).
Not owner art approval.

## Lore / use served
- Orchard as somewhere villagers work and celebrate well — bees,
  grafting, sorting, weighing, cider and pies, harvest-festival
  apple bobbing — cozy storybook, never grim, no species-coded
  villains.
- Chain of whispers: `fox_offering_stump` leaves apples and honey
  for a friendly sitting fox, one link in the
  frogs→turtles→owls→rats→salamanders→foxes chain.
- Chorlings prominent and never caged: `chorling_song_swing` is an
  open blossom branch arch with open swing perch and nest bowl with
  a warm song-light — no door, no bars.
- Every chapter ends on a light: lit lanterns run through the kit.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no Chorling
origins.

## Props

| id | tris | bytes before pack | bytes packed | size m (x×y×z) |
|---|---|---|---|---|
| `beehive_skep_row` | 836 | 82904 | 40660 | 2.864×1.695×2.1 |
| `blossom_archway` | 848 | 92216 | 44812 | 3.012×2.719×2.1 |
| `cider_barrel_stand` | 676 | 69540 | 34176 | 2.705×1.819×2.1 |
| `pie_cooling_rack` | 720 | 73200 | 36104 | 2.75×2.15×2.0 |
| `pruning_tool_post` | 868 | 90720 | 44432 | 2.774×2.363×2.0 |
| `fox_offering_stump` | 828 | 92276 | 44812 | 3.062×1.337×2.1 |
| `apple_sorting_table` | 872 | 101520 | 49156 | 2.747×1.613×2.1 |
| `windfall_wheelbarrow` | 918 | 100848 | 48964 | 2.965×1.375×2.1 |
| `apple_bobbing_tub` | 924 | 99448 | 48268 | 3.058×2.1×2.1 |
| `harvest_weigh_station` | 902 | 99324 | 48136 | 2.864×2.33×2.1 |
| `sapling_nursery_row` | 918 | 101264 | 49312 | 3.201×2.064×2.1 |
| `chorling_song_swing` | 850 | 90252 | 44224 | 2.856×2.612×2.2 |

Kit average 847 tris and 44421 packed bytes per prop — inside the
quality-ratchet budgets (avg ≤900 tris, avg ≤45KB packed). Total
1093512 → 533056 bytes (-51.2%) after prune + pack.

## Build / standards
- Generator: `tools/build_orchard_boughs_batch2.py` (Blender
  headless, procedural primitives only, no textures, per-vertex
  colour, one mesh + ONE vertex-colour material
  `OrchardBoughsBatch2Vertex` per prop, tri budget 1500 asserted,
  pivot base centre, metres, -Y faces camera).
- Purify: `gltf-transform prune` (drops the unused TEXCOORD_0
  accessor), then packed at build with `tools/pack_kit_glbs.py`
  (gltfpack `-vpf` only, never `-cc`/quantization — Godot 4.7.2
  rejects it); tris/bounds/COLOR_0 verified preserved by the pack
  script's asserts.
- Smoke: `tools/orchard_boughs_batch2_assets_smoke.gd` loads every
  GLB from the manifest and checks mesh/material counts, tris, AABB
  and base pivot.

## Placement (2026-12-18, Ember placement lane)
- Scale 1.1–1.2, roads and camera line clear, colliders on
  landmarks only (`blossom_archway` feet, `chorling_song_swing`,
  `harvest_weigh_station`); 58 m visibility cull + shadow off via
  `landmark()`, no new lights.
- `blossom_archway` (22.5,-18) straddles the cross road at its
  north end, walk-under. North festival/work row:
  `sapling_nursery_row` (19,-18.5), `apple_bobbing_tub` (26,-18.5).
  North-central work: `beehive_skep_row` (20,-9.5),
  `pruning_tool_post` (32.5,-9.5). East market:
  `harvest_weigh_station` (40,-2.5), `apple_sorting_table`
  (27.5,3.5). South cozy: `pie_cooling_rack` (20,8),
  `windfall_wheelbarrow` (10,11.5), `cider_barrel_stand` (15.5,18),
  `chorling_song_swing` (19.5,18.5) open south edge,
  `fox_offering_stump` (40,13) quiet SE edge near the Resting Ring.
- Smoke asserts footprints clear of both roads, pond, windmill,
  Barley, waystones, spawns, story spots and story-kit landmarks.

## Placement guidance (as built)
- `blossom_archway`: straddling an orchard path (walk-under).
  `beehive_skep_row`, `sapling_nursery_row`, `pruning_tool_post`:
  orchard work edges. `cider_barrel_stand`, `pie_cooling_rack`,
  `apple_sorting_table`, `harvest_weigh_station`: near orchard
  homes/stalls. `apple_bobbing_tub`: harvest-festival ground.
  `windfall_wheelbarrow`: under fruit trees, repeatable.
  `fox_offering_stump`: quiet orchard edge near story beats.
  `chorling_song_swing`: open ground near story beats, never
  enclosed.
