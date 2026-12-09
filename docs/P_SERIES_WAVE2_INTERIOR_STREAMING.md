# P-series wave 2 — interior scene ownership and spatial indexing

Baseline ac130859a0cc5f332515a18dce9f2447432b14d7, candidate branch performance/pseries-streaming. Production main unchanged.

## Changes
- RoomStream registers all 26 existing room IDs through Interiors.LIST. Exterior houses and door markers remain resident; room geometry, colliders, room lights, furnishings and lodge keeper scene are created when entering. Newly constructed room nodes are grouped under a named scene owner; eviction detaches that group and queues it for freeing. Two most recently visited rooms retained. NPC and interaction definitions and stable save coordinates remain unchanged; the existing policy saves at exterior doors, not inside. Teleport, save restoration, scripted room interaction and player update paths prepare rooms. No shared indoor multiplayer authority added.
- WorldStream uses a 24-unit cell index for descriptor candidates; exact radius filtering and original load/unload hysteresis remain. Procedural scenery's keep-out point check uses 8-unit spatial buckets with the same distance predicate and seeded generation sequence. All 485 existing shared static collision boxes match server export in both full and Lite modes.
- PixelFX caches at most 32 recently used parsed sheet definitions, LRU metadata only. Each instance copies frame array and maintains its own FPS override; active GPU textures are not forced into a new permanent cache.
- Studio Performance Lab reads fixed local QA report paths for room residency, node counts, peak construction and indexed query counts. No public telemetry, no player data.

## Actual local QA
Room walkthrough checked all 26 room groups, solid back walls and clear entry points with actual physics queries; revisited evicted inn. 27 loads, 25 evictions, 2 cached rooms (90 direct room nodes). Eager QA comparator constructed 26 rooms and 1,156 room children. Stream startup room count 0. Total initial nodes 10,018 eager vs 8,664 streamed; static memory monitor 364,090,409 vs 354,420,005 bytes. Single headless runs under workstation contention: interior stage delta 160,699 vs 16,795 microseconds; game setup cumulative 1,974,100 vs 1,911,481 microseconds. Peak lazy room build 5,730 microseconds. These are local diagnostic samples, not controlled browser startup, GPU memory or FPS claims. Eager comparator emitted two ObjectDB leak warnings at exit; streamed smoke did not.
Spatial QA: 35 exact radius queries against brute force over 4,096 synthetic descriptors; max 36 candidates. Initial 8 active patches in two incremental updates; 21 at distant destination. No extrapolated hosted capacity claim.
VFX: 18 sheets plus live elemental spawns and metadata isolation/reuse passed. Studio isolated API and Edge workbench smoke passed including new interior metrics. Full and Lite shared geometry parity passed.

## Remaining gates
Read-only live release audit still 1/5: frontend main cd7bd90, backend SHA missing, Chimecross/Cloudgrove missing living_world_v1, Reedmarsh falls back to Chimecross. Production recovery/restore evidence remains absent; no migrations, production mutations or manual deploy. P1 remains HOLD. P2/P3/P4/P6/P7/P8/P9 advanced, not fully certified. P5 downloadable browser packs remain a prototype. Terrain, exterior buildings, enemy/actor nodes and procedural descriptors still initialize at startup. Next: isolate terrain and regional scene ownership with destination collision prepared before movement; profile actual browser cold/warm entry; implement versioned asset downloads and fallback; retain save/recovery gates before public promotion.

## Reproduction
Run tools/pseries_room_smoke.gd, again with -- --qa-eager-rooms; tools/pseries_stream_budget_smoke.gd; tools/test_pixelfx.gd; tools/export_shared_static_collision.gd in both quality modes then tools/sync_shared_static_collision.py. Reports under build/qa/pseries2. Use isolated QA saves, never existing player saves. Studio uses existing local token/origin protections.

## Final acceptance
Native campaign 515/515 assertions, zero failures; Web export 65,694,016-byte PCK and 39,514,754-byte WASM. Shared entry check passed. No measurable base-download improvement claimed. Candidate remains separate from main; no manual production deployment.
