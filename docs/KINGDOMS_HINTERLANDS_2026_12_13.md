# Kingdoms & Hinterlands — open exploration implementation slice
Date: 2026-12-13
Base: a9597fb2ef85b3f03faf6e4a1d91f23a3de032f0
Owner: build wide and deep, avoid hallway exploration, populate with original monsters; work alongside existing development without interfering.

## New territory
- Chimecross: Bramblebrook Woods, Cloverbell Meadow, Oldroot Commons. 2,640 square units directly west of mainland, two 15-unit openings in old western wall, continuous interior, exterior collision boundary. Existing mainland baked textures and coordinates preserved; separate new ground meshes. Optional homeland chart includes all three.
- Cloudgrove: Aetherfern Basin, Starweft Wilds, Nimbus Crown. 2,536 square units, 80-square-unit north bridge from Larkglass Reach, broad contiguous shared edges and an east approach. Existing canonical island, rail and ground builders own geometry.
- Willowmere: Moonreed Pools, Shellsong Marsh, Tideglass Grove. 1,368 square units, 36-square-unit second boardwalk from Lilyglass Fen, expanded existing Sedgewater circuit. Data-only RegionModule layout, outer fences only and two approaches. Fen hold/stream classification extended.
- Total 6,544 square units + 116 connectors, nine districts. Original procedural peripheral scenery and varied center landmarks, original local materials, Lite reductions. Actual navigation/collision and camera inspection not performed. Existing kingdom soundscapes inherited; per-district recordings not created.

## Ecology and discovery
- 18 normal enemy placements, six per kingdom, bounded local_pocket behavior. Eight verified existing native species and sheets: pealbud, rainwick, rimehare, echoburl, cloudray, starspool, lanternsnail, hushbloom. No new models claimed; other concurrent monster work not imported. Fen uses separate hinterland_* metadata, no additional chapter-required foes; streaming and shared suspension reuse existing cleanup path. Actual spawn/kill/respawn and combat balance not tested.
- Nine optional sites: three Chimecross heritage testimonies with materials; three Cloudgrove echoes with existing item/XP claims; three Fen one-time gather spots. Existing inventory IDs, story gates and save APIs retained. Discovery helper claims verified, not end-to-end inventory/save reload or actual player earning.
- New terrain and prior unsupported extensions are local-only in shared map selection until server bounds/authority are upgraded. Existing server unchanged. Full shared transition acceptance open.

## Verification
- 3,131 topology, map projection, bounded scenery, layout validation, broad interior and alternative route samples, encounter-home and local-only guard checks. Actual shared data/scenery scripts plus original layout validator; Cloud geometry and Fen hold fixture excerpts copied verbatim. Not actual live walking tests.
- 25 discovery assertions (site lookup, first sky claims, repeat rejection, positions), exact source catalogue checks for eight enemy species/sheets and seven reward IDs. Two isolated Godot processes ran concurrently; both exit zero.
- TRIGGERcmd Bellroot Status run 6b1f037b11635900135abac7: unrelated active checkout dirty 2464 paths. No modifications to that checkout. SentinelX coordinated sequential implementation in five independent path lanes; Studio Swarm manifest validates five implementation tasks and verify/integrate. Native independent coding agent launch unavailable. No background or deploy promise.
- Open: exact combined full-game compile/selftest, actual walking and streaming, collision/camera review, earned combat and rewards, save reload, balancing, NPC and local quest expansion, per-district ambiance, network authority, long-session performance. Prior audio cleanup warnings remain. No remote push or production change.
