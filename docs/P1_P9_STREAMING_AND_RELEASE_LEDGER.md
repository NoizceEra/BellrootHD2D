# P1–P9 — Streaming and release readiness

Baseline: cd7bd90eed57656505ccba6bbde4c86616e8e379. First performance candidate, not public release certification. Date: 2026-12-08 Mountain time (2026-12-09 UTC).

## Milestone ledger
| ID | Implemented evidence | Remaining gates |
|---|---|---|
| P1 | Fresh exact-release audit, Render live deploy identity, read-only Supabase schema inspection, stricter capability probe | Encrypted production backup plus isolated restore and account smoke; schema 003/004 migration; matched hosted releases and rollback |
| P2 | Native startup stage instrumentation; real eager/stream comparison; local performance reports | Repeated cold/warm browser/device startup, frame timings, GPU/heap and HTTP transfer |
| P3 | Deferred scenery mesh factories, bounded hero frame cache, distant NPC sprite texture deferral/release | Unified asset dependency manager, full sheet residency/eviction, memory budget and browser decode profiling |
| P4 | Visual MultiMesh patch streaming using existing deterministic 24x25 patches, 58-unit load and 82-unit unload radius, ordinary four-patch/soft 2ms budget | Native terrain/scene streaming, interiors, asynchronous construction, larger world spatial index and pop-in testing |
| P5 | Actual 2,820,776-byte optional ambient PCK prototype mounts with four byte-identical asset hashes and valid PNG/JSON | Versioned HTTP delivery, integrity checking before mount, cache, retry/fallback and removal from base Web export; not shipped |
| P6 | Distant NPC sprite texture release, existing proximity-throttled NPC routines and enemy AI | Full entity lifecycle, safe offscreen combat/respawn, server interest management for ecology |
| P7 | Studio Performance Lab, read-only fixed QA report API, tested isolated API and Edge browser | Live authorized telemetry, historical comparisons and dependency diagnostics |
| P8 | Native campaign 515/515; Web export/entry passed; real world stream/revisit and collision parity; synthetic pack and Studio QA | Hosted/device journeys, frame-jitter tests, controlled multiclient capacity after release |
| P9 | Architecture supports additional registered scenery patches without allocating them all | New authored terrain/maps deferred until release and streaming gates pass; test scaling and spatial index |

## Implementation
WorldStream (scripts/world_stream.gd) owns visual MultiMesh instances, with deterministic registered transforms and retained mesh factory owner. It never changes terrain, static bodies, physics authority, NPC position, quest progression or save format. Nearby patches initialize immediately on arrival/teleport; ordinary movement incrementally builds closest patches, up to four per call; 2ms is a soft budget, a single allocation or teleport may exceed it. Replan after four world units. Hysteresis prevents boundary churn. Actual static geometry export still matches 228 Chimecross + 204 Cloudgrove + 53 Reedmarsh boxes; no new blockers. Ground, buildings, other scenery, NPC bodies, enemy bodies and transforms are still constructed at startup; this is NOT full regional scene streaming. Mesh resources may remain cached even after visual nodes unload. Existing full/Lite scenery placement is unchanged.

Hero atlas frame cache capped at 512 entries (FIFO; active sprite references remain valid). Distant NPCs keep nodes, labels and interaction positions, but skip their initial sprite textures and release texture references beyond 40 units; nearby animation assigns actual textures. Existing Look cache stays unchanged. No client trust or network protocol changes.

## Measured local comparison
Same project with streamed and QA-only --qa-eager-scenery modes. One headless run each; not a controlled browser benchmark. Other Godot processes were present on the workstation.
| Metric | Eager | Stream |
|---|---:|---:|
| Initial scenery patches | 496 | 125 |
| Initial scenery instances | 5600 | 2125 |
| Godot node count | 10363 | 9992 |
| Static memory monitor bytes | 364919556 | 363755576 |
| Startup through game setup (microseconds) | 1524942 | 1726500 |
Streaming reduces initial patch residency by 74.8%, instance residency by 62.1%, but this one timed startup comparison was slower. Do not claim a speed or FPS gain. Headless static memory is not GPU memory. Native return to home restored 125 active patches and 9992 nodes; 254 unloads and 379 total loads across both teleports. Profile shows startup work remains in procedural scenery registration and full game setup. Web export PCK 65,689,740 bytes, WASM 39,514,754 bytes (no significant download reduction in this slice). P5 pilot retains original assets in normal export to avoid breaking weather.

## Release gate — HOLD
Read-only audit at 2026-12-09T05:23:24Z: 1/5 pass. Frontend exact baseline cd7bd90; backend /health missing SHA. Render verified live commit 298287e7a03c86a939edf91d291cb50415152ec6 (M31), deploy dep-dccamv59fdbs73fbsg1g, free Oregon instance, auto-deploy off. Chimecross/Cloudgrove missing living_world_v1, Reedmarsh maps to Chimecross. Read-only Supabase catalog: 9 public tables, all RLS enabled; 003 social and 004 economy tables not present. No player records retrieved, production mutations, hosting purchases or manual deployment performed. No verified production database recovery artifact available. Source/vault backup is NOT DB recovery.

Follow M35_RELEASE_RUNBOOK.md: trusted local encrypted dump including auth and isolated recovery environment, test login/save and record restore evidence, additive migration and compatible deployment on both hosts, run node tools/m35_release_audit.js --expected=<sha> --profile=pseries, then actual desktop/mobile and staged load tests. No credentials in Git/chat. Railway move remains a separate hosting choice; free Render cold starts and outdated backend must not be conflated with local rendering bottlenecks. Hold new major map content until these gates.

## Reproduction
- Godot --headless --path . --script tools/pseries_stream_smoke.gd (again with -- --qa-eager-scenery). Reports under ignored build/qa/pseries.
- Godot --headless --path . --script tools/pseries_pack_smoke.gd; creates a raw PNG/JSON sidecar in ignored build/qa/pseries and validates mounted bytes. Unique resource namespace, replace_files=false. Not a runtime downloader.
- tools/export_shared_static_collision.gd; python tools/sync_shared_static_collision.py compares existing full and Lite exports.
- Godot native selftest and Web export, tools/test_web_shared_entry.js. Studio isolated node --test tools/studio/test.js and disposable Edge workbench smoke.
- Studio Performance Lab reads only four fixed local JSON snapshots, requires existing session token and same-origin checks. No personal metrics or external analytics collected.
- Candidate branch performance/pseries-streaming, not main: prevent another automatic frontend-only promotion while backend remains M31. No public deployment claimed.

### Scaling smoke
`tools/pseries_stream_budget_smoke.gd` passed with 4,096 synthetic registered patches, 8 initially active in two ordinary updates (maximum four builds each), 21 active after a distant teleport; old local patches unloaded. This tests visual residency and bounded patch count, not render FPS, real-world geometry throughput or concurrent players. Planning still scans descriptors; a spatial index is the next scaling gate.

## Wave 2
See [Interior streaming and spatial indexing](P_SERIES_WAVE2_INTERIOR_STREAMING.md). Room construction deferred, two-room cache, indexed patch and scenery placement queries, bounded VFX metadata, Studio room diagnostics. P1 remains HOLD and full regional terrain streaming remains open.

## Wave 3
See [Kingdom and dungeon scene ownership](P_SERIES_WAVE3_REGION_OWNERSHIP.md). Cloudgrove and all seven dungeon arenas now construct on demand and evict on departure; stable save/quest state, exact collision parity, local lifecycle QA. Synchronous construction and actual Web asset delivery remain open; P1 still HOLD.

## Wave 4
See [Downloadable content and predictive preparation](P_SERIES_WAVE4_DOWNLOADABLE_CONTENT.md). Two independently fetched, verified cosmetic sidecars removed from base Web PCK; native and minimal Web runtime delivery smoke passed. Staged ferry preparation verified with cancellation and instant adoption of a ready scene; peak per-step stall and full-game/device gates remain. P1 remains HOLD.

## Wave 5
See [Content registry and Cloudgrove preparation](P_SERIES_WAVE5_CONTENT_REGISTRY.md). Eight destination descriptors, shared pack catalog, exact indexed rail occupancy and smaller preparation stages; registry diagnostics in Studio. No new authored region, P1 remains HOLD.

## Wave 6 and consolidated audit
See [Region module authoring](P_SERIES_WAVE6_MODULE_AUTHORING.md) and [Cumulative engineering audit](CUMULATIVE_ENGINEERING_AUDIT_2026_12_08.md). Silverwind authored module, isolated Willowmere pilot, stale collision fingerprint fixed, fresh native/backend/Studio and package verification. Full desktop journey and production recovery remain gates.
