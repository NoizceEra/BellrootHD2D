# M25 — Solo release-candidate engineering gate

**Baseline:** GitHub main `8ebc090` (M24 finale).
**Status:** M25 RC1 is published, independently CI-tested and Vercel production READY at `b3428f9`; **final milestone certification is still OPEN** for in-game Save→refresh/reopen→Continue, real iOS/Android gameplay and owner sign-off. See [M1–M25 certification goal](GOAL_M1_M25_CERTIFICATION.md) and [issue #22](https://github.com/NoizceEra/BellrootHD2D/issues/22).
**Scope:** Complete *solo RPG* through M24; M26–M32 multiplayer remains a conditional, separate project.

## Release-candidate outcomes

### Save integrity and backward compatibility
- Godot `scripts/save_store.gd` and independent Python `tools/check_save_fixtures.py` enforce a common conservative contract: five supported current classes plus mapped legacy classes, required class/level/xp/position/flags, finite integral experience and counters, correct optional containers, valid quest records and current character roster.
- Save validation preserves `flags.look.field_wardrobe` nested art preferences. A flat string-only appearance validator would reject genuine game saves.
- The known M24 finale quest state, Cloudgrove tied/free/undecided state, regional progress and existing frog/toad gameplay remain in the existing save format; no account login or new race is introduced.
- `tools/m25_save_contract_smoke.gd` tests real Godot save writes and reloads, older class migration, corrupt-primary backup recovery, invalid-write refusal, and completed M24 quest persistence.
- `tools/fixtures/m25_current.json`, `m25_legacy.json` and `m25_m24_finale.json` are synthetic, project-generated test saves with **no private user saves**. Both validators and the actual Godot loader are exercised.
- A player save exists in local `user://` storage; Godot Web maps the user filesystem to browser storage. No cross-origin migration guarantee exists.

### Build and platform
- `tools/m25_package_audit.py`: verifies nonempty entry point, JS, valid WebAssembly magic, Godot PCK magic, SHA-256 per file and a **110 MiB** raw essential-bundle budget. The final responsive-layout Web candidate passed at **85.847 MiB** across four essential files (uncompressed).
- `tools/m25_browser_smoke.py` starts the exported site on a localhost HTTP server and opens it in Edge Chromium, checks WebGL2/IndexedDB and captures desktop and mobile-sized screenshots; the final build passed at both 1280×720 and 390×844, with no console/network failures and the `/userfs` IndexedDB database initialized.
- M25's responsive title and calling selection use a narrow-screen logical UI canvas, a full-width title overlay and horizontally scrollable starting-class cards; desktop layout remains unchanged. Portrait play shows landscape guidance *after* starting a journey.
- A phone-emulated browser viewport is **not a physical iOS or Android phone**, so touchscreen precision, rotation, performance, browser suspension, WebGL context loss and storage persistence across separate sessions must still be checked in reality.

### Browser startup review images
- [Desktop Edge WebGL rendering](images/m25_browser_desktop.png): the exported Godot game's parchment title and village.
- [390-pixel Edge mobile viewport](images/m25_browser_mobile.png): the same actual browser export after responsive sizing, with Continue/New Journey accessible.
- Both browser tests initialized `/userfs` IndexedDB with **zero JavaScript console errors and zero failed requests**. They do not prove game-save persistence across browser restarts.

### Real renderer review images
- [Portrait title](images/m25_portrait_title.png): original parchment layout, readable at a 390×844 viewport.
- [Portrait calling selection](images/m25_portrait_callings.png): swipeable five-class carousel using original frog sprites, no new playable species.
- [Rotate to landscape prompt](images/m25_portrait_turn.png): visible only after starting a portrait session, without clipped words.
- [Landscape touch HUD](images/m25_landscape_hud.png): joystick, combat actions, target and quest labels on 844×390.
- These are actual local Godot Compatibility-renderer captures, not device photographs. Human/physical device acceptance is still open.

### CI and release gating
- `.github/workflows/m25-solo-release-candidate.yml` adds a manual `workflow_dispatch` pipeline, not a forced production deploy: checks Python validation, generated fixtures, Godot real-save smoke, native selftest, Web export size/integrity, and publishes a time-limited artifact for inspection.
- `tools/build_web.py` already pins Godot 4.7.2 and verifies downloaded toolchain hashes. This minimizes accidental engine-version drift.
- The authenticated Vercel deployment history last observed the project `bellroot-hd2d` READY for an **older main SHA** than M24, so GitHub `main` ≠ verified live production. Verify target project/team/SHA and available quota **before** any production promotion.

## Verification checklist

| Check | Required interpretation |
|---|---|
| Python save checker | **PASS:** 17 unit tests and all three actual generated fixtures |
| Native save contract | **PASS:** current, legacy, nested corruption/backup recovery, and M24 save/load |
| Full Godot 4.7.2 selftest | **PASS:** zero failures on final source |
| Fresh engine import | **PASS:** zero script errors |
| Web export | **PASS:** complete four-file release package |
| Package budget | **PASS:** 85.847 MiB and four SHA-256 digests |
| Desktop Edge launch | **PASS:** 1280×720, WebGL2, IndexedDB, 0 JS/request errors |
| Narrow viewport launch | **PASS:** 390×844 Edge and native responsive UI/rotation capture |
| Production deploy | **OPEN until READY on exact release commit** |
| Browser persistence/reopen | **OPEN until interactive save/reload verified** |
| Actual phones/tablets | **OPEN until direct iOS and Android QA, touch and rotation** |
| Accessibility/comfort | **OPEN owner checks** for legibility, controls, audio/reduced motion |
| Release approval | **OPEN** until owner accepts art, narrative, gameplay/balance |

## Suggested owner/device acceptance walkthrough

1. On desktop load the exact release-candidate URL, choose a calling, use combat, save, refresh, continue and confirm the save recovered. Repeat with a session-close/reopen.
2. On an iPhone Safari and Android Chrome (preferably at least one slower device), open title and class selection in portrait, check rotate guidance in gameplay, then rotate to landscape. Test movement, attack, targeting, dodge, menu scrolling and text legibility without accidental world casts.
3. Suspend/return a browser tab mid-game, reload and verify the last completed checkpoint. Change screen orientation during a menu and while a virtual stick is held; controls should release cleanly.
4. Finish or load existing M24 campaign, complete Mina's final watch and repair, verify the restored marker and journal epilogue, refresh and confirm Cloudgrove tie/free persists and rewards do not duplicate.
5. Verify the release's browser console, WebGL context recovery, fullscreen/zoom, audio resume, frame pacing and memory use. Use the lite-mode option on low-spec devices.
6. Only after manual acceptance, create a versioned release tag and release manifest with source SHA, package hashes and deployment URL. Verify production READY for that SHA and keep the previous READY deployment ID for rollback.

## Rollback and reporting

The Web app is a static Godot export: retain an earlier known-good release artifact and Vercel production deployment ID for rollback. Do not replace the player's saved browser storage as part of a rollback. Because `user://` lives per browser origin, changing domains/origins can make saved progress appear missing even though it remains in the old origin. Never claim saves migrate between unrelated origins.

If deployment quota blocks promotion, distribute the tested artifact (for example GitHub Actions output) for manual review rather than bypassing gates with an untested public URL. Do not call multiplayer public, M25 fully shipped, or a release candidate production-ready on the basis of native tests alone.

## Repeat tests (Windows local)

```powershell
python -m unittest discover -s tools -p test_check_save_fixtures.py -v
python tools/check_save_fixtures.py tools/fixtures/m25_current.json tools/fixtures/m25_legacy.json tools/fixtures/m25_m24_finale.json
$godot='D:/tmp/bellroot-godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe'
& $godot --headless --path . --script res://tools/m25_save_contract_smoke.gd
& $godot --headless --path . -- --selftest
& $godot --headless --path . --export-release Web build/web/index.html
python tools/m25_package_audit.py --web build/web
python tools/m25_browser_smoke.py --web build/web --out build/qa
```


## December 10 M25 closure engineering follow-up
- Pause and Options save controls report failed writes rather than unconditional success; Save and quit exits only on a committed checkpoint.
- The validated backup staging file can recover an interrupted backup rotation if primary and regular backup are unavailable. An uncommitted new-save temporary file is never selected. Native save smoke covers both cases and actual failed pause-menu Save / Save and quit callbacks.
- Local Web boot smoke now uses the current launch page, waits for the engine loading overlay to disappear, checks IndexedDB user filesystem, and fails on errors, unsuccessful requests or external network attempts. The loopback-only solo QA entry does not start public auth or multiplayer. Physical mobile and interactive browser Save/Continue/reopen remain separate gates.
- Fresh local verification: 17/17 Python save tests, all three synthetic fixture checks, Godot 4.7.2 import and native M25 save-contract smoke passed. Expected deliberately failed writes emit warnings; two ObjectDB instances reported at shutdown. Further regression and packaged browser evidence must be recorded separately against the exact commit.
