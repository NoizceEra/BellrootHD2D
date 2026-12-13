# Regional identity and living settlements — first implementation wave
Date: 2026-12-13
Base: c54ba7f94c5e29620cef5f832614756a4cbff6e7
Owner requested original NPC clothing and fuller Lebellia, Willowmere, Cloudgrove and Underroot. Preserve original specialized species outfits, quest IDs, routes, shops, navigation and economy. No stock clothing reused for new costume geometry; stock frog anatomy and rig retained.

## NPC production
21 newly authored costume designs and 21 complete 1200x640 full character atlases. Eight directions x 15 frames each, 2,520 animation cells; rendered original color/depth clothing passes separately and baked onto native anatomy. 14 named main-catalogue assignments, three Lebellia civic occupations, four Underroot refuge residents. Existing role, dialogue, service, and patrol data unchanged; removed old generic sprite tints for replaced characters to retain the new palette. Original full-body render timed out; smaller clothing-layer render and offline bake completed. Original layer intermediates remain in art-lane/full-sheets; regenerate using tools/render_original_npcs.py (cast, --collection calling-sets-original, --batch-frames 8, isolated --out-dir), place the layers in isolated bake project's art/field_wardrobe alongside stock body color/depth, run tools/bake_original_npcs.gd. Production uses only the baked art/heroes sheets. NPC regression 5,142/5,142: atlas dimensions, frame content, unique front costume, named assignments, four actual refuge actor textures, shift animation and bounded pose cache. Main/civic actor assignments source-checked; full live spawn not yet reviewed.

## Settlement dressing
54 authored decorative pockets across four town centers. Procedural original geometry grouped in bounded MultiMesh batches, no new collision bodies, lights, quest markers, interaction or loot authority. Existing residents, routes, sound and ambient movement retained.
| Region | Pockets | Standard instances | Lite instances | New scenery |
|---|---:|---:|---:|---|
| Lebellia | 16 | 156 | 92 | civic urns, market provision tables, mosaics, brass markers |
| Willowmere | 12 | 88 | 56 | floating lily beds, reed baskets |
| Cloudgrove | 16 | 124 | 88 | windflower pedestals, moored supply crates, folded sails |
| Underroot refuge | 10 | 98 | 64 | glowcap beds, mineral specimen racks, amber stones |
| Total | 54 | 466 | 300 | 27 mesh batches per profile across four regions |

Actual decoration builder smoke: 1,762/1,762 passed. Tests instantiate all four groups in both profiles; authored transform bounds, island ground, refuge road clearance, idempotency, render-only node types, batch and instance limits, Lite reduction. First headless readback failure was diagnosed as unreliable MultiMesh GPU transform retrieval; validation now checks the same authored transform arrays supplied to the renderer, not GPU readback. No actual gameplay-camera review, full world-stream run, device/visual or shared compatibility certification.

## Swarm and status
TRIGGERcmd Bellroot Status run 6b1ef8f1281fc80013fd20f4 confirmed dirty active integration checkout; did not modify that checkout. Studio Swarm manifest validated five tasks with separated ownership. Sequential execution through SentinelX; no independent worker completion claimed. Existing fixed TRIGGERcmd Swarm prompts not used as development. Local isolated Git candidate only; no production changes. Remaining: Willowmere species-specific NPC redesign, additional role/rank outfits and Great Plains coverage, richer variety and ambient audio, actual new population and harvestable resources, whole-town navigation and performance checks. Do not claim complete settlement expansion or new gameplay resource nodes.
