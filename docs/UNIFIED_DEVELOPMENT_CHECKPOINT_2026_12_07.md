# Unified Development Checkpoint & Next Wave

**Domain wiring update:** [Bellroot.fun website and hosted multiplayer DNS/SSL checkpoint](DOMAIN_ROUTING_2026_12_07.md). The branded browser origins are enabled in Render; registrar DNS and certificate verification remain distinct acceptance gates.

**Updated December 7:** Owner-approved Icon Style V2 is now implemented for **all 220 abilities** (44 per calling), with source hashes and original art retained; qualitative icon refinement still open. See [ICON_STYLE_V2_IMPLEMENTATION.md](ICON_STYLE_V2_IMPLEMENTATION.md). New full combined native selftest: **462 passes, zero failures**; Web release export and native screenshot verified. Physical browsers and production SHA remain independent release gates.
**Date:** December 7, 2026 (Mountain). **Working branch:** `main` only. **Validated starting commit:** `9581843` from `origin/main`. **Purpose:** a single canonical continuation record after December 6's multiple integrated conversations.

## What we have, with evidence
| Stream | Landed / verified | Important boundary |
|---|---|---|
| Combat and progression | Five callings, 45 advancement paths, 220 actual skills, 210 calling/branch talents, expanded skill identity, status reactions and layered VFX. `COMBAT_EXPANSION_C01_C12.md`, `COMBAT_POLISH_WAVE_03.md`. | Raw static balance audit passed; dedicated encounter tuning, animation/action diversity remain open |
| Skill icons | 220 AI-generated V2 source-backed 64px icons mapped to real skills across all five callings; see `ICON_STYLE_V2_IMPLEMENTATION.md`. | Visual differentiation, icon-specific semantics and physical mobile/browser QA remain open |
| Storybook look | Briarhand and Bellstrike, parchment menus, root-and-flower HUD, refined skills/talents and narrow touch layout. | Real handset readability/contrast and accessibility owner review outstanding |
| World and narrative | Rootwild Far Reaches, Cloudgrove illustrated arrivals/tour/townsfolk and dungeons, Chimecross finite lantern crossing epilogue, regional evidence trails/Field Notes. | Optional mysteries remain intentionally unresolved; final story/owner approval outstanding |
| Creature art | Refined turtle/owl designs, creature wardrobes and weapon-layer foundations. | Species approvals staged; frogs/toads remain the playable protagonists |
| Game foundation | M15 saves/touch/lite budgets consolidated, founding playtest work, opt-in multiplayer development foundation. | Live authoritative public co-op, mobile-browser QA and security/privacy gates NOT certified |
| Automation/QA | 458 native assertions / zero failures on the illustrated-icon integration baseline; 220 image identities, HUD/touch/Save-Continue smokes and Web export passed. GitHub checks for PR #25 passed. | The full post-consolidation `9581843` production browser experience, devices, and deploy SHA require independent fresh verification |
| Historical M1–M10 | Audit placeholders and recovery plan exist in `MILESTONE_LEDGER.md` and `GOAL_M1_M25_CERTIFICATION.md`. | Definitions are UNVERIFIED; do not claim the ten milestones fully certified |

## One-branch operating protocol
1. **Canonical working directory:** `D:/relocated-from-c/Documents/BellrootHD2D` is the existing Git worktree checked out to `main`. Always `git fetch origin` then `git pull --ff-only` before work; inspect `git status`. Do not switch to earlier temporary worktrees as working baseline.
2. **No branch proliferation:** normal development, docs and approved assets are committed to `main` in small scoped commits. Use a short-lived single staging branch only for risky/untrusted experiments or a required protection policy, merge after QA and then close it. Do not create parallel milestones in independent worktrees merely because a new chat starts.
3. **No silent production deploy:** a push to `main` starts any configured CI/CD but is not proof that Vercel production is READY. Verify the exact deployed SHA and browser behavior; rate limits may block release.
4. **Unfinished experiments stay out of game assets:** prototypes, candidate art and screenshots remain non-runtime until approved; show comparative previews and capture explicit owner feedback.
5. **Progress receipts in repository:** every wave updates this checkpoint plus the master roadmap, includes exact commit SHA, test commands, pass/fail and remaining acceptance gates; a new chat begins by reading this file.
6. **Scope safety:** never quietly broaden playable species, canonize Bell lore, publish multiplayer, or weaken saves/mobile release gates.

## Next development wave — ordered deliverables
### U01 — Canonical mainline & evidence (NOW)
- Use `origin/main` as only source. Mark merged streams accurately and distinguish native pass from production/device acceptance.
- Record historical M1–M10 audit uncertainty, M15–M25 staged/merged status, PR and production SHA.
- Acceptance: clean tracked working tree, one known mainline commit, docs updated and pushed; no old branch was modified.

### U02 — Icon v2 vocabulary (APPROVED; 50 BASE ICONS INSTALLED)
- [Style specification](ICON_STYLE_V2.md): single strong subject, one effect cue, three-tone silhouette, limited color, modest border and no in-icon text.
- [Ten-icon approval batch](ICON_STYLE_V2_APPROVAL_BATCH.md): two each Bellstaff, Bow, Blades, Hammer, Windhook.
- Acceptance: owner approved the ten representative icons; the first 50 base skills now use V2 art. Review the [50-skill catalog](images/icon_v2_50_catalog.png) and [real Skills screenshot](images/icon_v2_50_in_game.png). Physical phone and future advanced-art approvals remain open.

### U03 — Icon pipeline & controlled rollout (BASE COMPLETE; ADVANCEMENTS PENDING)
- Implemented first ten owner-reviewed and forty further generated original PNGs, matched to their real skill names and IDs with SHA256 source manifests. **50/220 done**; 170 advanced images still on the old procedural pipeline.
- Implemented overwrite protection against the legacy importer and procedural generator. Native tests exercise 50 textures, hotbar, Skills, borrowed kits, mobile layout and Save/Continue; real browser/device QA still pending.
- Expand replacement in sets of 10–20, not all 220 blindly. The original 50 base skills have V2 art; continue through the remaining 170 advancement icons in controlled batches.
- Acceptance: 220 unique correct 64px icons, source manifest, full native regression, Web export, owner visual approval.

### U04 — Combat feel and mechanics
- Build signature actions and per-calling casts/impact identities instead of layering more similar VFX.
- Create explicit combo rules where gameplay actually benefits, accessible tells, bosses with resistance clarity, performance budgets in Lite mode.
- Acceptance: first two targeted encounters per calling, live telemetry for 60s sustained single target and 3-foe fight, party healing/defense resource cadence and CC boss checks; no unreviewed progression rebalances.

### U05 — UI and real-device acceptance
- Use screenshot suite at native 1280×720, compact desktop, mobile portrait/landscape and touch, disabled/pressed/focus states.
- Run physical iOS/Android browser tests for touch, persistence/reload, accessibility/contrast, FPS and battery/thermal budgets.
- Acceptance: real results captured, regressions fixed, explicit device matrix.

### U06 — World, narrative and species polish
- Improve town interaction readability, creature sprite proportions/grounding, local visual landmarks and clarity of regional quests.
- Respect established frog protagonist policy, species gate, irreversible Cloudgrove choice, and unresolved Great Bell cosmology.
- Acceptance: authored scene walkthroughs with exact quest flags and owner review, no invented lore-certification.

### U07 — Production hardening
- Re-run integrated regression, import/export, CI and build QA from the *latest* main commit. Check original game launch and save restoration in browsers and physical devices, release rollback, deployment SHA, and smoke in hosted URL.
- Never call multiplayer fully released until authority, persistence, moderation and infrastructure are in place.
- Acceptance: tests and reviews logged with timestamp, GitHub status, actual Vercel READY deploy and verified site behavior.

## Decision log
- **Accepted:** simpler midpoint between generic glyphs and elaborate miniature paintings; keep original game's simple storybook style.
- **Accepted:** prefer a single `main` development lane and written continuation receipts over frequent ad-hoc branches.
- **Integrated V2 artwork:** 220 source-backed 64px skill images across five callings are installed and mapped to stable skill IDs; full contact sheet is in `docs/images/icon_v2_220_catalog.png`.
- **Still open:** final v2 asset appearance, full 220-icon repaint order, mobile browser certification, content owner signoff.
