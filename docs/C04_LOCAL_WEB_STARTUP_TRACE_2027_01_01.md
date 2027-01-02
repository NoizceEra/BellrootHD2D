# C04: Local Web startup boundary trace (Wave 37)

This is a developer-only diagnostic, not a change to the exported game or an acceptance benchmark. The previous official Wave 36 integrated local browser measurement (runtime `876e1e0e81ccfb6a05687735e4525772581de6f0`) observed cold click-to-canvas 50.410 s, warm 16.315 s, cold post-download longest main-thread task 49.311 s, and cumulative Godot game setup 8.404 s. Host contention was substantial (62% mean, 99.745% max). Those values do not identify where the remainder is spent; shader compilation, engine initialization, WASM and synchronous filesystem work are hypotheses, not established decomposition.

`tools/web_startup_trace.py` checks explicit SHA-256 for index.js, index.html, PCK and WASM. It fails if any of 20 known Godot 4.7.2 generated source anchors are absent or ambiguous. It creates an in-memory diagnostic index.js response only on a private ephemeral loopback server, leaving the official source export untouched and checking original hashes again afterward. No product runtime changes, telemetry service, production network, personal browser profile or game save writes. The probe launches a new local Playwright context and uses the ordinary Lite Play button. Run in serial only when host load allows. No third-party request is allowed; off-origin attempts are blocked and recorded only by origin.

Boundary meanings:

- `shell:play:click` is the captured DOM click; `engine:startGame:begin` starts the generated engine API.
- `module:factory:begin/resolved`, `wasm:create:begin/end`, `wasm:browser_streaming:begin` (or arraybuffer) and `wasm:browser_api:resolved` identify module factory and actual WASM API boundaries. Streaming resolve can overlap decoding/network and compilation; it is not compile-only time. Compare against ResourceTiming responseEnd with its own common page clock. The timing after responseEnd can be small or overlap other work; do not subtract concurrent intervals as if sequential.
- `runtime:init:begin/end`, `vfs:init:begin/resolved`, and `vfs:preload:begin/end` identify Emscripten runtime, persistent filesystem callback, and the synchronous preloaded-file copy loop.
- `engine:callMain:begin/returned` measures the synchronous engine entry call; GDScript `Startup stages (ms)` log timestamps are observed synchronously and the game stage numbers remain cumulative relative to the game's own timer origin. The callMain interval may include GL creation and game setup. It is not additive with internal phases.
- `gl:context:begin/returned` covers browser GL context creation; aggregates of compileShader/linkProgram/getShaderParameter/getProgramParameter measure only synchronous **call duration**, not total background GPU shader compilation. They can overlap other instrumentation intervals and have measurement overhead.
- `gl:first_draw:begin/returned` is the first observed Emscripten draw submission, NOT a presented frame or GPU completion. `browser:raf_after_first_draw` is a callback timestamp, not presentation proof. `shell:overlay_hidden:observed` is the DOM MutationObserver observation; the game's title screenshot is the visual check. No extra GL context or blocking GPU timer queries are created.
- Long tasks, ResourceTiming, raw trace, optional Windows host-wide CPU samples, GPU/browser metadata and title screenshot are stored locally. Cold-warm mode is same isolated browser context; Playwright request routing disables normal HTTP cache, so it is not CDN or true cached warm proof. Actual browser results can be compared diagnostically, not used to assert a speedup or physical FPS.

Static checks (official Wave 36 export): index.js `33c94cb3175f3333b82e2a3be5e8e86f77986f0aa2042b1631f6367a4e5bb6ba`; HTML `d4deff754346d1608bdde631e54268b76af27d7e97eef5a697e520468f2ccf8e`; PCK `f4d2c9236ecbd5e01cd3226f492522a5e07a2fe11327d09524495172480156b6`; WASM `fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0`. All 20 anchors passed and Node accepted the generated diagnostic JavaScript. Six deterministic tests passed (includes an actual Node execution of JS helper return/throw/one-shot-draw semantics and fail-closed boundary/parity guards). No browser timing is claimed from static checks.

To validate another export, independently obtain the four hashes and use the exact paths below (the output must be outside export tree):

```
python tools/web_startup_trace.py <official-web-export> --index-sha <sha> --html-sha <sha> --pck-sha <sha> --wasm-sha <sha> --output <new-diagnostic-folder> --static-only
node --check <new-diagnostic-folder>/index.instrumented.js
python -m unittest discover -s tools -p test_web_startup_trace.py -v
```

Remove `--static-only` and optionally pass `--trial cold` for an actual diagnostic browser run; do not execute concurrently with other heavy development. If a template changes, review/revalidate the exact anchors rather than bypassing the checks. The generated diagnostic script must never replace a deployed index.js.

## Wave 38: actual cold trace and targeted next diagnostic

The exact pre-existing Wave 37 guarded script (SHA256 b3968530d4e13b00e28dc9fa37dfc6dcb5596b01d72e8db79c6589340d9c82ee) ran cold Lite only, using the frozen official Wave36 export on an isolated loopback origin. Exit 0, 25 boundary events passed validation, no browser errors or off-origin attempts. All four original SHA256 values above were unchanged before/after. Intel UHD630 D3D11/ANGLE, Edge headless, preflight host load 34/35/32%, during 42 seconds of measurements mean46.689%/max90.495%; not a controlled comparative benchmark. Source probe was 895826c928d593f4ec1035bccda16f641fb3b0c7, 20 anchors; raw trace SHA256 df928e1cf517f5043d9ac0d12e6bde16e5376f0d2db770cbc576b152e226d0b3.

Measured elapsed from DOM Play click (page clock):

| Boundary | Seconds after click |
| --- | ---: |
| Engine startGame begins | 0.4663 |
| WASM response end | 0.7296 |
| PCK response end | 0.8469 |
| WASM browser API resolves (streaming; includes overlaps) | 0.7943 |
| VFS preload copy complete / callMain begins | 0.8914 |
| GL context returned | 1.1520 |
| First Emscripten draw returns (not screen presentation) | 10.1865 |
| GDScript cumulative startup stage log observed | 16.7520 |
| callMain returns | 35.0238 |
| Overlay hidden by MutationObserver | 35.0249 |
| rAF callback after first draw | 35.0256 |

WASM create 275.0ms, Emscripten runtime init3.0ms, VFS init26.4ms, synchronous preload copy14.5ms, GL context6.8ms, synchronous callMain34.1324s. Browser long task34.149s beginning 1.5920s page time, then 3.869s following overlay hidden. GDScript's own cumulative game setup6.869s, scenery3.150s and initial patches5.161s (not additive to callMain/GL timing). Whole captured trace counts and synchronous call timing: 140 getProgramParameter calls24.6975s sum (2.3639s max); 280 getShaderParameter1.1993s sum (18.7ms max); 140 linkProgram1.8ms sum; 280 compileShader1.3ms sum. Because capture includes post-callMain work, those aggregate call times are NOT a per-callMain decomposition. They identify browser/driver synchronous status-query waits as the largest directly observed aggregate, not actual total GPU compile time, or a particular asset/material or shader type. Wrapped diagnostic overhead, browser/main-thread scheduling and host contention preclude speedup or physical FPS claims. Title screenshot captured; no game progression asserted.

Do not remove shader error/status checks, force successful return values, change shader quality or delete/retint art. No runtime improvement is yet justified by the evidence. A narrower attribution-only follow-up adds 3 validated anchors (23 total), collecting phase-binned duration counts for each numeric query enum (e.g. 0x8b82 LINK_STATUS), and 64 largest >=25ms calls with timestamps and per-session object IDs. Program link records (cap512, omitted count explicit) carry phase/timestamps, program object ID and attached shader snapshots, source length in UTF-16 code units and deterministic 32-bit FNV1a sampled at at most 1024 code units. No source text, return values, user data, extra GPU queries or telemetry. A sampled fingerprint is collision-prone/noncryptographic and cannot certify exact duplication/material identity; program IDs are session-scoped. The exact generated export has no detachShader call anchor; link snapshots reflect recorded attach calls only. link_returned indicates JavaScript function returned, not GL link success. Timing bins are deliberately separate before callMain, inside callMain on either side of first draw and the GDScript startup log, and after return. Existing totals and original timing anchors retained.

Final extension source checks: six deterministic tests, including actual Node helper return/throw identity, phase accounting, bounded largest64, stable object IDs, sampled source fingerprint grouping without source disclosure, successful/throwing link marker, stopped state. Exact original generated JS 23 anchors, Node syntax PASS, all four baseline hashes unchanged; instrumented generated JS SHA f785d0aef4b80accc8280735b50a408b5fcc59e30885a37bd8322c6bcf53fd0e. The extended INIT script is injected separately and has not been exercised in a real browser yet. Next quiet serial cold-only run using the new committed probe, then inspect phase-specific enum/linked signatures and correlate only demonstrably shared visual/shader modes before proposing any runtime optimization. No runtime/production modifications.
