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
