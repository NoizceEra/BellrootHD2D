# Bellroot — Pre-M24 Engineering Acceptance Checkpoint

**Baseline:** origin/main at `b86188b` at start of December 6, 2026 clean-worktree audit.
**Objective:** verify and stabilize the merged M15–M23 first implementations before beginning the M24 final-game climax.
**Scope limit:** engineering/native checks are NOT a substitute for owner narrative approval, physical iOS/Android/WebGL playtests, browser storage persistence, or a confirmed live-site deployment.

## Actual native results

- Godot 4.7.2 fresh editor project import: **PASS, exit 0**.
- M15 native tests: `save_recovery`, `m15_touch`, `m15_lite` — **PASS** (validated .bak recovery; focus, pause, modal input release and 640px touch targets; correct lite particle budgets).
- M16: `m16_amber`, `m16_npc` — **PASS** (three clues, two witnesses, staged NPC access and finite resource commission).
- M17: `m17_glasswater`, `m17_npc` — **PASS** (sequential clues, opposing witness statements and paid chart quest).
- M18: `m18` — **PASS** (three clues, two voices, five-Pith commission, one-time reward, saved state).
- M19: `m19` — **PASS** (three clues, two voices, five-Spark commission, one-time reward, saved state).
- M20: `m20` — **PASS** (three clues, two voices, five-Mist commission, one-time reward, saved state).
- M21: `m21_professions`, `m21_journal` — **PASS** (four real-cost region-locked actions, inventory payment, disabled Journal state, JSON recovery).
- M22: `m22_dungeon` — **PASS** (six one-time material caches, repeated clears and old save counters).
- M23: `m23_ally` — **PASS** (injury-preserving level changes, downed state, explicit refill across five callings). Its smoke fixture had unparented test-only Sprite3D/Label3D/player mock allocations; explicit freeing removed the shutdown warning in the focused rerun.
- Existing Reedmarsh NPC, Converging Accounts, visual UI, Field Journal UI targeted tests: **PASS**.
- Targeted suite: **18/18 native checks passed across the original run and the resumed test-runner run**; process-exit checks were used rather than mistaking harmless renderer shutdown warnings for gameplay errors. The replay script is `tools/run_pre_m24_gate.ps1`.
- Python asset/static checks: six save-fixture unit cases, turtle R1, Orra/Hesh candidate, owl R2, visual wave, and field-journal UI source checks **PASS**.

## Web build / broad regression
- Full native Godot 4.7.2 `-- --selftest` on the current clean checkout: **PASS, exit 0, `selftest failures: 0`**. All regression sections completed.
- Fresh Godot 4.7.2 Web release export: **PASS, exit 0**, generated `index.html`, `index.js`, `index.wasm` (~39.5 MB) and `index.pck` (~49.4 MB). The Web export log included existing Orra/Hesh game sheets and no unapproved Bracken, Talla, owl or Orra/Hesh candidate sheet names. This verifies packaging and export-filter selection, not gameplay inside a browser.
- Local static HTTP server returned **HTTP 200** for `index.html`; Microsoft Edge headless loaded the actual Godot Web game and produced a **1280×720 title-screen screenshot** (see [browser title evidence](images/pre_m24_web_title.png)). This verifies visual startup on desktop Edge, NOT in-game interaction, mobile input, persistence or complete browser stability.
- Browser game-play session, IndexedDB durability across tabs, input after browser focus loss, actual mobile device performance, screenshots, accessibility review: **NOT VERIFIED** by these tests.

## Release-art boundary
- Existing Orra/Hesh turtle NPCs and all quests stay in the world, unchanged.
- New Blender candidate replacements are **art-only** with different identifiers; neither current Orra/Hesh sheet IDs nor character records are altered.
- Bracken, Talla and owls remain **art-only**, absent from NPC registrations and playable-class selection.
- The Web export excludes unintroduced species' PNGs and their art-review galleries. No physical species/culture debut is authorized.

## Definition of ready for M24
1. Keep completed M15–M23 code and NPC/reward/save contracts intact; track enhancements to professions, dungeon balance and optional region environments as separate backlog.
2. The engineering baseline must pass a fresh native regression and relevant focused tests without gameplay failures.
3. Verify a buildable Web export and capture desktop gameplay/UI evidence.
4. The M24 climax still needs approval of a concrete Chimecross crisis, finale resource requirements, saved Cloudgrove tie/free callback and final unanswered hook before coding narrative resolution.
5. Do not claim production/mobile readiness until physical devices and persistence/cross-origin checks are complete. M24 engineering can begin while these are tracked explicitly, but those gates block describing M15/M25 as fully shipped.

## How to re-run

From Windows PowerShell:
```powershell
& './tools/run_pre_m24_gate.ps1' -ProjectPath (Get-Location).Path
& 'D:/tmp/bellroot-godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe' --headless --path . -- --selftest
```

Imported Godot `.import` cache churn, generated `.godot` files, Python `__pycache__`, local test logs and exported release bundles are **not** committed as source.
