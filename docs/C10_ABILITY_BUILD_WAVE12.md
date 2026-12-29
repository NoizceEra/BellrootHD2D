# C10 Wave 12 — synchronous ability/build evaluation

Private staged desktop candidate only. Base #840 `671256e6919be2c907612a78f5b1294ce76e7a2c`; exact scoped source commit `996810c2f7f5b1e2988661221882dd00f4139ae0`, tree `6b865edec7fcc8b54a6c01439d5b377dd0670268`. Patch SHA-256 `9d012dcf055b0c37d07a7de0dd56accd554ea358efe4d35f2afa99de3cff6a5b`. No main or production changes.

## Profiling rationale and exact behavior

A private 900-frame native source probe isolated HUD refresh segments. Ability slots were 929.905 ms total (1.033 ms/frame), and Player.build ran 35,133 times (503.175 ms). Other HUD segments included prompts 197.771 ms, vitals 91.484 ms and weather 70.316 ms. The independent production change is limited to `scripts/player.gd`: share a freshly sanitized build dictionary within one synchronous skill evaluation. No persistent cache, polling delay, changed formula, altered gear or talent effect, reduced rendering, asset or save-schema change.

The sanitizer has a deliberately preserved non-idempotent corner: an all-invalid nonempty attributes dictionary becomes empty on its first read; the next read seeds calling attributes. Empty/out-of-range slots retain their earlier return behavior, locked Outer/Academy slots preserve their earlier second read/availability checks, direct scaled reads preserve repair order, and plain bonus calls still skip build reads without a game. Gear, companion, dungeon/Underroot and path bonus inputs are taken from the current game, not cached across calls.

The durable `tools/ability_build_parity_smoke.gd` computes the earlier calculation with the same actual game APIs in independent player instances. It compares full output dictionaries and repaired build state across all five callings, each valid native/cross-training catalogue ability, ranks, legal modifiers, talents, branch paths, same-frame changes, output mutation, level/learning gates, and malformed slots, attrs, mods, ranks, grants, and type failures. It also checks direct public bonus/scaled calls with and without a game. Actual baseline native PCK, final source, and diagnostic candidate PCK each passed 20,750/20,750. The baseline and diagnostic candidate native PCKs had 10,605 byte-identical entries, no missing/added paths, and only the compiled player script changed. The regression oracle is not a replacement for earned combat/story playthroughs.

## Quiet actual native 65-second A/B

Both diagnostic executables used the same official pinned Godot 4.7.2 Windows release template, actual Continue into the same isolated saved field, four identical physical direction-key holds, standard full graphics at 1280x720, scale 1.0, unchanged MSAA 4x, and completed all 526 warmup items. Each completed 65 seconds, reported no >100 ms wall-frame samples, and exited normally. Both traversals reached zero HP and recovered to 125; x movement ranges matched (13.887), with small z timing/endpoint variation. Other campaign/performance engine processes were held during this pair. CPU background median was about 15.26%/15.51% of total.

| Metric | Baseline | Candidate |
| --- | ---: | ---: |
| HUD ability-slot mean ms/frame | 0.886 | 0.530 |
| HUD ability-slot p95 ms/frame | 1.419 | 0.859 |
| Player.build calls | 151,305 | 42,052 |
| Player.build mean ms/frame | 0.477 | 0.180 |
| Player.scaled mean ms/frame | 0.745 | 0.370 |
| Rendered frames | 3,896 | 3,873 |
| Average FPS | 59.94 | 59.57 |
| Slowest 1% average FPS | 18.32 | 17.23 |
| p95 wall frame ms | 36.462 | 36.227 |
| p99 wall frame ms | 46.403 | 46.846 |
| Wall frames >33.3 ms | 539 | 493 |
| Wall frames >50 ms | 24 | 28 |

Targeted inclusive ability slot work reduced 40.1%, and repeated build calls reduced 72.2%. These are diagnostic CPU timings, not FPS certification. Candidate GPU median graphics clock was substantially lower (1328 to 885 MHz) with temperature 77 to 79 C, and the live route was not bit-identical. Mean FPS and 1% low did not improve. The system remains above the 16.67/33.33-ms pacing targets on the worst frames. No asset, shader, quality, warmup or movement settings changed; the diagnostic profiler itself is not shipped.

Next evidence: the separately measured HUD prompt segment correlated with wall-frame duration +0.877/+0.876 (baseline/candidate); slowest 5% HUD prompt mean was 1.164/1.300 ms compared with 0.121/0.125 ms on other frames. This is not yet a causal finding; isolate the periodic nearby interaction/route scan before optimizing, preserving prompt freshness and ordering.

Private raw trace SHA-256 (baseline/candidate): `7eb64a55eb596a9460d687b4767d95c0029afd44ff07d4e8b1871628eae64c32` / `4f6347b12377e425f33ed721790c23a32ca656b0e7f9a5c63a138476ca5f5a63`. Raw traces and diagnostic packs remain private. The exact parity log hash is `86418b1df71490151b6a1ae7cbbe3560c4fc4e12dd7700ec95c8fe059701b549`.

## Scope and remaining gates

Independent external main `bf66ab2d0c02da063e228670e8af97df80958127` advanced through #865 UI QA and #866 multiplayer shield view after previous main `361ea5b95a9ebe712b6476585fdac9cc08c5e243`. Those changes were not merged into this #840 lineage; they remain an explicit cumulative reconciliation prerequisite for any owner-approved promotion. No declaration of main parity, complete five-chapter qualification, physical device pacing, rights clearance or public Steam release is implied.

## Exact clean Windows package

Actual release export completed in 52.38 seconds on the pinned template. The final PCK is 323,358,756 bytes, SHA-256 `498a05a5eb218130174ae69f8cf79267491c52026722953cd7021fd023a70914`; 10,601/10,602 entries match the preceding integrated candidate byte-for-byte, with only `scripts/player.gdc` changed. No missing, added, development, stale or diagnostic paths; UID mapping identical. Actual EXE 109,158,912 bytes and SHA-256 `6b59c4630d6a6fd2b1251e7e84a36e06b7572c41f219b05f4efdb5f66530a878` unchanged. The clean PCK independently passed the 20,750-check external oracle, as did clean source.

Actual previously repaired malformed saves remained valid in Standard and Lite: 116/116 each. Five clean actual executable processes (first boot, Storybook real save/UI, graphical title, graphical field, graphical relaunch with canonical Continue) exited 0 without script/resource errors or warnings. Relaunch preserved the disposable canonical save SHA-256 `65824b4d069346716fa465e3e5a414611346357745c96a0a9135df39cb1f40f7`. The graphics captures are smoke evidence only, not FPS measurements.
Full actual native source selftest: 737 PASS, 0 failures, 0 errors/warnings; process exit 0. Log SHA-256 a8497a22ed98b4e77eabad75463cc776fc1d59de88d12e4066ff9fda331e1e6e.
