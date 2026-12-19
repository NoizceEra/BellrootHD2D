# Willowmere batch 5 kit

12 lean low-poly GLB props in `art/models/willowmere_batch5/` for Willowmere/Reedmarsh (story bible digest, Ch II): the whisper chain at work — rats sort letters, a salamander tends the ember tea stove, a fox tries scarves — cabal hints only (moss bell fog chime gate = Quiet Chorus, chalk hand mudprints = Hollow Hand, ear ring whisper well = Court of Listeners), Chorlings on an open moon raft, never caged, chapter lantern causeway ends the cluster in light. Built by the Bellroot Asset Foundry (autonomous, owner-approved 2026-12-17). **Placed 2026-12-19** via `WILLOWMERE_BATCH5_PLAN` in `scripts/scenery.gd`, gaps prior kits left, replace/merge no stacking. Not owner art approval. No mystery answered; letters/boards blank.

Lean (ratchet): avg 714 tris, packed 932,944->457,868 bytes (50.9% smaller) via `tools/pack_kit_glbs.py` (gltfpack -vpf). Procedural Blender primitives only, per-vertex colour, one mesh + ONE vertex-colour material `WillowmereBatch5Vertex`, pivot base centre, metres, -Y camera, tri budget 1500.

| id | tris | bytes before | bytes packed |
|---|---|---|---|
| rat_reed_letter_sorter | 552 | 61584 | 30192 |
| salamander_ember_tea_stove | 556 | 63728 | 31296 |
| fox_scarf_marsh_stand | 600 | 61080 | 30240 |
| moss_bell_fog_chime_gate | 942 | 107124 | 52324 |
| chalk_hand_mudprint_path | 676 | 68932 | 34056 |
| ear_ring_whisper_well | 616 | 66984 | 32976 |
| chorling_moon_raft_nook | 538 | 57188 | 28188 |
| heron_lookout_perch | 512 | 57640 | 28392 |
| snail_post_box_garden | 552 | 64224 | 31512 |
| firefly_jar_library | 1328 | 139628 | 68212 |
| willow_root_footbridge | 656 | 73032 | 35736 |
| chapter_lantern_causeway | 1044 | 111800 | 54744 |

## Verify
- `tools/build_willowmere_batch5.py` (Blender headless, --sheet preview)
- `tools/willowmere_batch5_assets_smoke.gd`, `tools/willowmere_batch5_placement_smoke.gd`
- Placement: roads/waystone/door/spawns/prior kits/ponds/camera clear; colliders landmarks only, raft+gate feet only.
