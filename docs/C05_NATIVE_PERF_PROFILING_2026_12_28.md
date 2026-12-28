# Wave 6 — Windows native performance profiling (draft evidence)

**No production change.** Exact base #840 d7db68f61a914dc89b2c54f8e84dfe0041a19bdf, private native v3 PCK SHA256 b8c53fbf3bc798aeaff32ad41e7831dfb2f7b74f80fafc30ac73e5cce51a6da3. Actual native desktop GPU measured on Intel i7-8850H (12 logical CPU cores) and NVIDIA Quadro P3200, Godot 4.7.2 Vulkan Forward+, 1280×720, full render scale and unchanged 4× MSAA. Official Intel PresentMon 2.6.1 portable console signature and release digest verified, but ETW capture denied (administrator/Performance Log Users required); no privilege change. A private instrumented derivative instead added a six-line explicit standalone diagnostic hook in main.gd plus a trace-only script. PCK parity all 10,600 unchanged payloads, only main.gdc and generated UID cache modified, two trace script records added, zero removed, unchanged art/game/HUD. Derivative SHA256 a8e47be96bdcffa1d80a8719b79f7f9f760e8623e418cc0e5e91f226b59ebd55.

## Reproduce the bounded test

Use isolated scratch app profiles (validated, previously generated starter SaveStore fixture), no owner save or connected world. On a private build, use optional standalone-only benchmark hook to record monotonic Godot Time.get_ticks_usec between RenderingServer.frame_post_draw signals, actual starter title Continue via its pressed signal, 65-second field window and D/A/W/S physical input events for two seconds each at 10/20/32/42s. Collect startup_at, cumulative startup_stages and warmup stats already reported by the engine; sample CPU GetSystemTimes/GetProcessTimes and NVIDIA SMI GPU utilisation/memory/temperature/clock at 1Hz. Record full frame interval series, first-five-second and steady metrics, movement/HP, screenshot at end. Mean FPS = 1000 / average render interval ms; 1% low = 1000 / average slowest ceil(1% of intervals), p95/p99 nearest rank. Not display scanout data. Compare default against existing --no-warmup with identical route/render settings, separate fresh app profiles, no other Godot processes (other system processes remain). Run sequentially, document warmed OS caches and thermal/clock variation. Raw traces and private diagnostic executable retained locally, not shipped.

## Measured quiet pair

| | Default | No warmup |
|---|---:|---:|
| field seconds / frames | 65.007 / 3873 | 65.034 / 3813 |
| mean FPS / 1% low FPS | 59.58 / 16.91 | 58.63 / 14.80 |
| p95 / p99 / max frame ms | 42.28 / 51.50 / 87.09 | 42.45 / 54.19 / 144.17 |
| frames >33.3 / >50 / >100ms | 579 / 50 / 0 | 582 / 73 / 3 |
| first 5s mean / 1% low FPS | 59.80 / 18.35 | 55.64 / 9.02 |
| first 5s p99 / worst ms | 45.80 / 69.84 | 74.50 / 144.17 |
| startup pre-ready / scene setup s | 5.997 / 6.954 | 8.383 / 7.987 |
| first rendered / available title / first field s | 15.031 / 16.901 / 17.206 | 18.820 / 18.820 / 19.274 |
| CPU total / game / other median % (1Hz) | 28.68 / 7.69 / 20.35 | 23.78 / 7.56 / 16.22 |
| GPU median util / temp / clock | 28% / 80°C / 1025MHz | 30% / 80°C / 847MHz |
| actual x/z movement range | 8.87 / 8.74m | 8.97 / 8.87m |

Both actual executable runs EXIT0 and preserved full HP, no script/resource errors. Raw trace hashes default 0ef23944d79c23ee547a0379a6b26fb1a4a51c5deea618688e22c5626b506649, no warmup da8eedc90f4a3d9f72be6a89bc8868117f51a92f2ea167b01f161e1b1cbda59f. Earlier CPU-contended tests ran at 17.52/39.21 mean FPS while other headless processes drained; no causal comparison claimed.

**Keep default warmup.** No measured startup improvement; no-warmup worse first-five-second pacing, including two >100ms frames versus zero. GPU clocks/thermal and pre-ready variance confound a single sequential pair. A 59.58 mean FPS is not stable 60: p95 >42ms, 1% low <17FPS. Default moving windows p95 40.99ms and stationary p95 42.35ms; long tail not restricted to input. Next target: split scenery registration (2.240/2.317s) and actors/static batching/synchronous initial patch build (1.796/1.980s), together >54% of scene setup, and pre-ready resource load (6–8.4s). Evaluate deterministic baked/cache staging with collision, movement, save and visual parity gates; profile game/render/physics cadence and verify actual display capture before proposing quality changes. No native default, art or source behavior changed.

QA-only atlas probe fix separate patch SHA256 e95b261df92aa99cae374894b66708cbd415d034212d4e2cd5ea3cf38773ab93, evidence receipt SHA256 a9160c8ad53f28321a82a771528b802d37580cd8176464b13d8b9f713668afaa; exact #840 base, scripts/tests.gd + two test tool files, not runtime art. Agent's native test 737/0 with zero blit/error/warning, targeted 48/48, actual 28×120 atlas cells, controlled false-positive fixture old pass/new fail. Hold application pending latest integration and coordinated approval.
