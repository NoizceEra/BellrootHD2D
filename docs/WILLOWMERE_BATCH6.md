# Willowmere batch 6 kit

12 lean low-poly GLB props in `art/models/willowmere_batch6/` for Willowmere/Reedmarsh (story bible digest, Ch II): tide-letter / kettle-landing / reedmarsh dressing — tide gauge with ring float, blank tide letters drying on a rack, reed harvest rick, kettle tripod over the landing fire, lily lantern floats, stilt boardwalk, dew collector funnel, three voice choir stones (Three Reflections hint only), turtle basking log and frog chorus stones (chain of whispers), ferry rope coil bollard, Chorlings on an open reed perch arch, never caged, lantern light ends every cluster. Built by the Bellroot Asset Foundry (autonomous, owner-approved 2026-12-17). **Placed 2026-12-19** via `WILLOWMERE_BATCH6_PLAN` in `scripts/scenery.gd`, gaps story/batches 2-5 left, replace/merge no stacking. Not owner art approval. No mystery answered; letters/boards blank.

Lean (ratchet): avg 647 tris, packed 839,244->412,840 bytes (50.8% smaller) via gltf-transform prune + `tools/pack_kit_glbs.py` (gltfpack -vpf). Procedural Blender primitives only, per-vertex colour, one mesh + ONE vertex-colour material `WillowmereBatch6Vertex`, pivot base centre, metres, -Y camera, tri budget 1500.

| id | tris | bytes before | bytes packed |
|---|---|---|---|
| tide_gauge_float_post | 462 | 49248 | 24484 |
| tide_letter_drying_rack | 608 | 61660 | 30528 |
| reed_harvest_rick | 720 | 71296 | 35280 |
| ferry_kettle_tripod | 692 | 81252 | 39672 |
| lily_lantern_float_trio | 806 | 89072 | 43476 |
| stilt_boardwalk_segment | 540 | 55528 | 27600 |
| dew_collector_funnel | 586 | 63368 | 31236 |
| three_voice_choir_stones | 664 | 73788 | 36144 |
| turtle_basking_log_ramp | 508 | 58148 | 28608 |
| frog_chorus_stepping_stones | 732 | 84496 | 41232 |
| ferry_rope_coil_bollard | 610 | 63256 | 31260 |
| chorling_reed_perch_arch | 840 | 88132 | 43320 |

## Verify
- `tools/build_willowmere_batch6.py` (Blender headless, --sheet preview)
- `tools/willowmere_batch6_assets_smoke.gd`, `tools/willowmere_batch6_placement_smoke.gd`
- Placement: roads/waystone/door/spawns/prior kits/ponds/camera clear; colliders landmarks only, boardwalk+perch arch feet only.
