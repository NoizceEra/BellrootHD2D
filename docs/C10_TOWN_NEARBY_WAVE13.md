# C10 Wave 13 — live town interaction selector

Exact #840 base `10ec620236da41fc50a902f8c2b991984ebfd2f7`; scoped source commit `82819708dbca3edf6d639d262fcd054bc40a1f06`, tree `b4e7d5051a3cea8ec6dbe1a81022ce9b6f5580ae`; patch SHA-256 `a0311ba6372166e014db89cab96b6230d8044d767cc6151b1763b2d43eb6979d`. This private lane changes one function, `Town.nearby`, plus its exact regression and UID. No production, art, audio, movement, prompt polling or save-schema change.

## Diagnosis and exact contract

A source probe instrumented the whole existing HUD prompt cascade and its delegates. In 900 fixed-60 frames, 130 nearby prompt polls took 171.927 ms; the town selector was the largest measured delegate: 135 scans / 33.785 ms (~0.250 ms/scan), more than chapter legwork 11.350 ms, interior prompt 9.736 ms, city prompt 8.678 ms or ring prompt 7.807 ms. The 80+ authored NPC entries were checked for quest availability before measuring distance, including distant, clearly non-competing residents. The availability helper only reads flags; its dozen witness-specific gates do not mutate state. The candidate reads the current live sprite transform or exact authored fallback if absent, performs the same squared-distance comparison, and evaluates availability only when the candidate can actually beat the current best. If an actor entry is invalid, preserve the old gated order so an unavailable null/freed actor is not read. No persistent spatial index, position cache, visibility filtering, or changed reach/tie rule.

The actual 900-frame source candidate completed the same final position and HP as its instrumented baseline. Town scans 33.785→12.272 ms (-63.7%, 0.250→0.091 ms/scan), total game nearby prompt 171.927→162.149 ms (-5.7%). Other agent headless workload varied; these are localized diagnostic measurements, not general FPS.

The durable `tools/town_nearby_parity_smoke.gd` independently computes the exact previous full ordered NPC scan against an actual loaded game scene. It tests every authored resident both before and after gate unlock, full 3D reach boundaries, 1,600 reproducible randomized queries, same-frame live actor movement, exact tie order, hidden actor behavior, missing sprite authored fallback, unavailable null actor safety, immediate quest flag unlock, and the actual full game and HUD prompt chain. The final expanded baseline native PCK and candidate clean source each passed 4,453/4,453; 184 exact snapshot rows include actual gatherable precedence over a colocated resident and immediate claimed-state change, input keyboard/pad/touch glyphs, menu blocking, quest-gated witness and original prompt behavior. Initial diagnostic candidate PCK also passed all 4,436 earlier checks and 179 earlier snapshots byte-exact. The diagnostic A/B PCKs had 10,605 identical entries and only `scripts/town.gdc` changed.

## Actual quiet 65-second native comparison

Both real diagnostic Windows executables used exact pinned Godot 4.7.2 release template, actual canonical Continue, identical saved input bytes, Standard 1280×720 full scale with MSAA4x, all 526 warmup items, four identical physical directional holds, and completed 65 seconds with EXIT0. Both traversals reached zero HP and recovered 125; range/endpoint variation indicates live simulation paths are not bit-identical. Other team engine jobs paused during pair. Raw per-frame instrumentation is private and not in the shipping build.

| Measure | Baseline | Candidate |
| --- | ---: | ---: |
| Town.nearby calls | 651 | 675 |
| Town.nearby total ms | 130.372 | 45.453 |
| Town.nearby mean ms/scan | 0.200 | 0.067 |
| Town.nearby mean ms/frame | 0.0337 | 0.0117 |
| Town.nearby slowest 5% frames mean ms | 0.268 | 0.087 |
| Whole game.nearby_prompt calls | 563 | 574 |
| Whole game.nearby_prompt total ms | 697.301 | 604.942 |
| HUD prompt p95 ms/frame | 1.244 | 1.093 |
| HUD prompt slowest 5% frame mean ms | 1.437 | 1.184 |
| Rendered frames | 3869 | 3893 |
| Average FPS | 59.51 | 59.89 |
| Slowest 1% average FPS | 16.37 | 18.31 |
| p95 wall frame ms | 36.381 | 36.200 |
| p99 wall frame ms | 45.503 | 44.471 |
| Frames >33.3 ms | 498 | 506 |
| Frames >50 ms | 27 | 20 |
| Frames >100 ms | 0 | 1 |

The actual local selector cost fell around 66% per call. Whole prompt cost fell about 13% (more calls in candidate), and HUD prompt p95 reduced 12%. The total average frame savings are small, not a cure for stutter. Baseline GPU median clock 1328 MHz and 78 C vs candidate 898 MHz and 79 C; median system background CPU 16.15% vs 15.57%, with a baseline spike 64.62% vs candidate max 33.59%. Traversal slight divergence, diagnostic instrumentation, and cooling differences prevent causal whole-frame certification. Sustained frame pacing and physical low-end device gates remain open. Prompt cascade still correlates with slow wall frames (.880/.872); step timings suggest chapter legwork and repeated combat/region queries remain candidates for independent proof, not grounds to reduce prompt refresh or change precedence.

Private raw trace SHA-256: baseline `8eb723ff31c73d591e1b0445911baade7b4ed32a8bac53b24d62e3e3d308206b` / candidate `7193d2b9c9c6488e9e04fa1a1ee60b68df0a2615c0fbece1d2c634981d8931bd`. Raw traces, diagnostic PCKs and screenshots are not committed.

## Provenance

External main `1fa82ca74059b7802c0cdc4b1ebf349f8f2f72ae` has separately merged verified Wave11 production ancestry `b004f361cacecbe66a92b15750595d8c9b054c73` into prior main `74d9aad339fdd99a4fabbe26cb23d6c0160f0f44`. That separate production release does not contain this Wave13 candidate. Town baseline source is identical; current main and #840 differ elsewhere (including game/item data). Reconciliation and actual later release testing remain open, and no current-main parity or production clearance is claimed.

## Actual clean native package and targeted gates

Pinned actual release export completed 47.36 seconds. Windows EXE unchanged 109,158,912 B SHA-256 `6b59c4630d6a6fd2b1251e7e84a36e06b7572c41f219b05f4efdb5f66530a878`; PCK 323,359,220 B SHA-256 `4653a26eab53de8b941d28c6c06511038dce013cb23fc9281e6d48b5982128d6`; 10,601/10,602 unchanged entries from Wave12, only compiled Town changed, identical UID mapping, no missing/added/stale/development paths. The final baseline PCK, clean candidate source and actual exported Windows PCK logs are byte-identical SHA-256 `244d714d365656c51c3aadd4692dd320f75f05e387b8a06f90c6b4217ee18e77`: each actual 4,453/4,453 and 184 exact full game/HUD snapshots. Seven existing targeted actual NPC interaction/gating smokes all exited zero: Wren priority 12/12; Reedmarsh Turtle; Amber and Glasswater residents; Ember, Starfall and Silent Root staged clues, dialogue, one-time quest materials and persistence. Standard and Lite malformed saves each 116/116. Five normal actual native launches (first boot, real Storybook save/UI, graphical title, graphical field, canonical relaunch Continue) all exit0 with no warnings/errors. Isolated canonical save SHA-256 `a43d907749d3878cc0b903074b46b6843eb958faadca8e8f6e90c1e75912c4bc` unchanged.
Full actual native source selftest: 737 PASS, 0 failures, 0 errors/warnings, exit0. Log SHA-256 a8497a22ed98b4e77eabad75463cc776fc1d59de88d12e4066ff9fda331e1e6e.
