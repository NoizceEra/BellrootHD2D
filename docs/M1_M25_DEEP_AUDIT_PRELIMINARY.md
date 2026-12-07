# Bellroot M1–M25 — preliminary forensic audit
Baseline: GitHub main b3428f9, December 6, 2026. This is a source-and-evidence review, **not** final hardware acceptance.

## Findings
- **M1–M10: UNDEFINED IN CURRENT M-SERIES.** No individual entries in docs/MILESTONE_LEDGER.md, and no dedicated docs/MILESTONE_1.md through MILESTONE_10.md. docs/LIVING_WORLD_IMPLEMENTATION.md has a *different*, historical series of numbered implementation milestones 1–4; mapping those to the global sequence would be speculation. Recover original definitions from Master GDD and Git history.
- **M11: HISTORICALLY SHIPPED.** Ledger/ROADMAP record Cloudgrove routines, Sky Echoes and gatherings; dedicated M11 document missing. Recover current focused-test evidence and PR #4.
- **M12: HISTORICALLY SHIPPED.** PR #5, Wick/Morel histories, world_moments_smoke.gd and fieldwork_smoke.gd. Documentation retains stale "development branch" language; mobile/owner review unresolved.
- **M13: HISTORICALLY SHIPPED.** PR #6, Reedmarsh Orra/Hesh; dedicated tests. Physical mobile WebGL review unverified.
- **M14: HISTORICALLY SHIPPED.** PR #8, Reedmarsh finite material passage restoration. Physical mobile and owner visual review unverified.
- **M15: MERGED / NATIVE TESTED / ACCEPTANCE OPEN.** Save backups, touch, lite budgets. In-game browser Save→refresh→Continue and iOS/Android touch still open.
- **M16: FIRST SLICE / NATIVE TESTED / ACCEPTANCE OPEN.** Amber evidence/NPC; actual player route/story/mobile review.
- **M17: FIRST SLICE / NATIVE TESTED / ACCEPTANCE OPEN.** Glasswater evidence/NPC; actual player route/story/mobile review.
- **M18: FIRST SLICE / NATIVE TESTED / ACCEPTANCE OPEN.** Emberdeep finite upkeep; gameplay balance and device review.
- **M19: FIRST SLICE / NATIVE TESTED / ACCEPTANCE OPEN.** Starfall finite survey; route/visual/mobile review.
- **M20: FIRST SLICE / NATIVE TESTED / ACCEPTANCE OPEN.** Silent Root records; late-game route/visual/mobile review.
- **M21: MERGED PILOT / NATIVE TESTED / SCOPE & DEVICE QA OPEN.** Four professions and Field Journal; wider profession features and economics remain open.
- **M22: FIRST SLICE / NATIVE TESTED / BALANCE & DEVICE QA OPEN.** One-time dungeon caches.
- **M23: FIRST SLICE / NATIVE TESTED / ACCESSIBILITY & DEVICE QA OPEN.** Ally HP retention, overhead indicators.
- **M24: PLAYABLE FINALE / NATIVE TESTED / OWNER & DEVICE QA OPEN.** Chimecross watch/repair and Cloudgrove callback.
- **M25: RELEASE-CANDIDATE ENGINEERING / FINAL ACCEPTANCE OPEN.** Independent GitHub Actions 47735299803 SUCCESS, Vercel production READY on exact b3428f9, prerelease m25-rc1 with ZIP, desktop and mobile-viewport Web boot and isolated IndexedDB origin persistence across browser reopen PASS. In-game Save/Continue browser flow NOT confirmed; physical iPhone/Android and owner acceptance OPEN. See GitHub issue #22.

## Audit procedure to certify M1–M25
1. Recover M1–M10 original scope from Git history/Master GDD; do not silently map historical "implementation milestone" numbering.
2. Build a requirement→source file→merged commit→current focused smoke→save migration→native screenshot→browser/device→owner signoff matrix for **each** milestone.
3. Run every M11–M25 focused Godot smoke in a clean worktree at the exact GitHub main SHA, full native self-test, new Web export and error checks; retain logs.
4. Walk all five callings, major quest gates, regional records, repeat-reward protections, companion/dungeon/profession paths, M24 finale and all UI at desktop and real iPhone/Android.
5. Verify real in-game Save→refresh/reopen→Continue on the same browser origin (not just IndexedDB marker), focus loss, orientation, context recovery, audio resume, lite-mode FPS and accessibility.
6. Resolve old ROADMAP sections that conflict with the current ledger. Reconcile incomplete acceptance checkboxes in milestone documents (notably M12 and M21).
7. Grade each milestone PASS / PARTIAL / BLOCKED / UNDEFINED with evidence; only say all 25 DONE when all required acceptance gates pass.

## Roadmap remaining
The current master ledger extends through M32: **7 further milestones, M26–M32, all CONDITIONAL multiplayer expansion**. They are not required for the solo RPG. V01–V09 visual beautification milestones are separate and must not be counted as M-series.

Conclusion: M25 reached and shipped as a prerelease; **there is insufficient evidence to certify all M1–M25 fully accepted**. This report is an initial evidence audit, not a complete fresh test execution.
