# M26 — Living Grove Integration (partial verified increment)

**Date:** 2026-12-07. **Scope:** connect real class casting to the experimental shared Sentinel, smooth server movement feedback, improve remote avatars, quest and boss feedback, and try browser QA and release.

## Implemented, subject to build/regression gates
- A successful local **starting-kit damaging cast** in one of the four bound slots now sends `encounter_skill` in the opt-in input_v1 shared world. Heals, shields, movement-only abilities and later custom loadouts deliberately do **not** generate shared damage.
- The server does not trust client attack damage/ability names, rejects unsupported class/slot combos, validates active encounter and position, and imposes fixed starting-kit per-slot cooldowns and damage tiers. **Important:** character mana, modifier ranks, full loadout, true local targeting and advancement talents are NOT yet server-authoritative, so this is a limited experimental bridge and still vulnerable to scripts that issue otherwise legal slot requests on cooldown.
- The shared hit packet includes server-derived ability name, action and calling for visible skill feedback. Godot renders the shared impact ring and names the spell. Shared Sentinel health broadcasts a purely visual steady/stirring/rumbling phase with a parchment HUD warning; no new boss attack mechanic is claimed.
- Small discrepancy to the authoritative position is corrected smoothly rather than only teleporting when the gap exceeds 1.75 units; major deviations still hard-correct. Position is reset on reconnection. Full latency compensation and map traversal certification remain OPEN.
- Read-only remote avatars stop running when updates cease, and jump to obviously teleported positions rather than sliding across the map.
- Grove Vigil now has an explicit five-step quest progress bar and completion color; no public cross-device save claim is made.

## Verification / blockers
- Existing source HEAD before this milestone was `7625d37`.
- A real dual-Chromium attempt against `www.bellroot.fun` could not reach the expected Godot canvas before a Playwright timeout. **Do not mark real two-browser game acceptance passed.** Diagnose public page routing, deployment protection and browser loading.
- Full multiplayer suite launched simultaneously with two full Godot browsers and an export had intermittent slow/failing timing tests. Rerun serially without resource contention before claiming a green suite.
- Vercel production previously served `0a020b2`; the prior frontend source release `7625d37` and all new M26 interface work require a new production deployment. Vercel API 402 quota remains a known possible blocker. Never claim the website is updated until exact SHA is READY and aliases are verified.
- The Render production backend cannot be treated as newly deployed until its exact SHA is verified live. Standalone external WebSocket movement, skill, party and reward tests remain required.
- Permanent identity, backed-up cloud database, full multiplayer skills/talents, quest and equipment authority, scalability and full-region collision remain open.

## Verified local result before source push
- **62/62** full serial multiplayer Node tests passed after stopping resource-heavy dual-browser load (the previous concurrent runs had timing failures).
- Godot 4.7.2 Web export completed with **WEB_EXPORT_EXIT=0** after setting the correct WinGet Godot executable. No prior user saves were overwritten.
- Static website entry and Chimecross authored geometry sync checks passed.
- Focused skill-cast test: forged damage/slots rejected; correct starting-kit slot, class, cooldown and server-derived ability name verified.
- Public HTTPS GET returns 200 with expected original canvas; real two-browser startup automation timed out and **does not establish a successful multiplayer playtest**.
- Render and Vercel exact-commit statuses must be recorded separately after the deployment attempt.
