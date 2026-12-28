# C04 — Wave 14: exact small-map projection fast path

2026-12-28, private performance lane; no deployment, origin ref, player save, live server, or database mutation. Exact input #840 `c8d873a804283a300889ca11390f0ae57d0e5e8c`, tree `ebfc1021365302e49e562c83307dc7d0473cd04e`. Owner asked to keep the canonical art and improve frame pacing, not to reduce visual quality or ship a new realm prematurely.

## Problem and scope

The HUD queues a minimap redraw every 0.10 s. Every projected rectangle endpoint, NPC, creature, companion, quest and landmark previously loaded and called both `lebellia_ring.at()` (up to seven region tests) and `lebellia_outskirts.at()` (up to three), *even when the map was the small player-centred view where those results were ignored*. On a busy map this performs unnecessary script/resource lookups and boundary tests inside the draw burst. `_to_map` and `_from_map` now branch first on `not whole`; the existing player-relative equations use the live position, current size and span on every invocation. The whole chart still checks ring, outer district, realm, and capital/mainland fallback in the same order, and the whole Underroot inverse still refuses schematic pins. Realm ID is computed once where needed, not cached. No draw cadence, geometry, source assets, collision, navigation, input, save, combat, network, or content changes beyond these two mapping functions.

## Exact local verification

Pinned official Godot 4.7.2 Linux (`ed1daf0bf`); baseline and candidate real `main.tscn`, genuine live HUD map objects from `game.hud`, fresh synthetic offline starter; all saves isolated. `tools/minimap_projection_parity_smoke.gd` compares old branch ordering and equations on both live map controls against 48 actual authored region centers/boundaries plus mainland/realm samples, all 3 zoom spans, local-atlas toggle, 6 explicitly verified control sizes (portrait/landscape and regular map sizes), off-chart coordinates, forward/inverse projection and actual click/clear, including Underroot schematic refusal. No seeded progression or owner records. Exact `Vector2`/`Vector3` comparison, including `INF`; not approximate. Ordinary field and map UI still constructed by game scene.

- Source baseline and candidate: **29,669 checks, zero failures each**; exact geometry digest `239dbfa6525bf367c1829a12d07477cbf8c9c9ab5a0822edfd6e0c97d0918b11` for both. Existing `map_pin_smoke` **15/15**, `party_minimap_smoke` **44/44**. All four logs zero engine diagnostics.
- Full native actual `main.tscn --selftest`: **737/737 PASS, 0 failures, exit 0, zero engine errors/warnings**, SHA-256 `a8497a22ed98b4e77eabad75463cc776fc1d59de88d12e4066ff9fda331e1e6e`, exactly the previous integrated Wave13 full selftest log.
- Actual fresh exported Web boot PCKs run directly through the same official native headless engine from empty separate working directories, external test script. Both baseline/candidate **29,669/29,669**, same digest, no errors/warnings. This tests compiled exported resources and real game UI objects; not a Chromium/GPU or physical phone measurement.
- Controlled 5-trial benchmark, 12,800 real HUD `_to_map` method calls per trial at live starter map position, same checksum `(5514090.0, 5649708)`. Source baseline ms `[90.009,91.999,85.32,83.774,88.897]` -> candidate `[5.509,5.503,5.607,5.588,5.46]`, medians **88.897 -> 5.509 ms** (-93.80%, 16.14x, 6.945 -> 0.430 µs/call). Actual Web archives native-engine baseline `[84.637,84.116,95.749,91.619,82.634]` -> candidate `[5.365,5.698,5.6,5.656,5.379]`, medians **84.637 -> 5.600 ms** (-93.38%, 15.11x). This isolates the operation; no whole-frame or device FPS improvement is asserted. A concurrent cloud workload can affect wall times. A/B results include a separate earlier preliminary source test (before adding exact viewport assertions), medians 90.811 -> 5.785 ms; not counted in final case total.

## Web export parity

Fresh actual `tools/build_web.py` builds with official pinned Web templates, identical import cache/generation state, separate output folders; `m25_package_audit.py` strict passes **102.942/110 MiB essential; 215.917 MiB full 68 files** each. Local Linux result differs from previous Windows Wave13 export (102.990 MiB); no cross-platform transfer inference. Same `soloQA=true`/blank public world endpoint; no runtime network change. Export source-filter audit and smoke matrix PASS. Baseline boot 68,102,268 B (`9c80c65dd7ade0f01b5e3b7829e84eb9f0dcfe0e08cc21b5c9baeaa1def186be`) vs candidate 68,102,236 B (`c63e0585373ba749c3952ae9474c9f2bcf1cb4884fe96702a754139c3a51cecf`); exact 4,986 entry keys, payload SHA and directory tail flags compared, **only `scripts/minimap.gdc` changed**. Zero added/removed files. All 31 actual optional/far PCK file names and hashes identical; WASM identical SHA `fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0`. No new assets or art loss. Both actual release builds zero engine errors. Pinned engine regenerated 28 tracked GLB `.import` sidecars by dropping the same legacy unused `mesh_library/create_categories_from_hierarchy=false` field in both local imports; the generated copies are preserved in the isolated worktree, explicitly excluded from the commit, and their exact one-line differences are recorded. The identical archive art payload confirms no baseline/candidate visual asset variance. 35 MB compressed download gate and physical-device 60/30 FPS remain outstanding.

## Reproducible commands (disposable directory only)

```sh
export BELLROOT_QA_SAVE_ROOT=/absolute/disposable/saves
# use unique absolute HOME, XDG_DATA_HOME, XDG_CONFIG_HOME and XDG_CACHE_HOME per run
# run from the checked-out project:
godot --headless --path . --script res://tools/minimap_projection_parity_smoke.gd -- --world-url=off --chimecross-playtest
godot --headless --path . --script res://tools/map_pin_smoke.gd -- --world-url=off --chimecross-playtest
godot --headless --path . --script res://tools/party_minimap_smoke.gd -- --world-url=off --chimecross-playtest
# actual archive test from an empty working directory with a new save root:
godot --headless --main-pack /absolute/export/index.pck --script /absolute/source/tools/minimap_projection_parity_smoke.gd -- --world-url=off --chimecross-playtest
```

No milestone accepted or production promoted; this is a narrow, tested frame-work reduction in C04, with global device/visual/runtime acceptance still required.
