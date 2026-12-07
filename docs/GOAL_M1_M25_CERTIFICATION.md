# Dedicated goal: Bellroot M1–M25 verification & hardening

**Goal ID:** BELLROOT-CERT-001
**Baseline:** GitHub `main` at `aa66afd` (audit starting point, December 6, 2026).
**State:** IN PROGRESS. [Epic issue #23](https://github.com/NoizceEra/BellrootHD2D/issues/23) is the permanent work tracker; [issue #24](https://github.com/NoizceEra/BellrootHD2D/issues/24) owns M1–M10 provenance. The first 30-script native focused sweep **passed 30/30** on the December 6 audit worktree; independent Linux CI against the final committed SHA is still pending. This is not a declaration that all 25 milestones have passed.
**Scope:** Reconstruct the original development baseline, detect/fix regressions, meet missing acceptance criteria, and certify the *solo* game through M25. M26–M32 are conditional multiplayer work and excluded.

## Success criteria

Every milestone M1–M25 must have:
- A documented source-grounded scope, original provenance or explicitly marked retrospective replacement scope, dependencies and exclusions.
- Evidence the required source/art/gameplay exists on current `main`, with commit or pull request references.
- A reproducible targeted native test and complete Godot 4.7.2 regression, including real save/load and negative cases where the milestone changes state.
- At least one relevant in-engine visual/interaction assessment (or explicit justified N/A), plus desktop WebGL checks.
- Physical device acceptance when touch/portrait/landscape/input/audio/performance is relevant, specifically iOS Safari and Android Chrome.
- Owner narrative/art/balance decision where needed.
- Verifiable release status on the exact git SHA and a rollback route.
- A status of **CERTIFIED** only after all required gates are evidenced. **IMPLEMENTED**, **TESTED**, **ACCEPTANCE OPEN** and **UNDEFINED** are different statuses.

## Workstreams

### A. Provenance and missing milestones
1. Recover M1–M10 original requirements via source history, existing Master GDD, design notes and old PRs. Do **not** silently equate historic “Implementation Milestone 1–4” with global M1–M4.
2. Store recovery records in `docs/MILESTONE_1.md`–`MILESTONE_10.md` until original identity and criteria are proven. A [bounded retrospective acceptance proposal](M1_M10_RETROSPECTIVE_CANDIDATES.md) exists only as a fallback if originals cannot be recovered; it is not adopted canon. If original documents cannot be recovered, propose bounded replacement criteria, explicitly marked retrospective and awaiting owner approval.
3. Restore a dedicated M11 record and reconcile stale milestone status lines in the roadmap with the current ledger.

### B. Automated code and gameplay audit
1. Run `tools/audit_m1_m25.ps1` against a clean GitHub-main worktree. It executes 30 focused Godot smoke scripts and optionally the full native selftest, logs positive PASS markers and failures to `build/audit/m1-m25/results.json` with exact SHA.
2. Verify representative fresh/legacy/M24 save files, corruption recovery, validation parity, finite rewards, all five callings, M11–M25 quest and profession gates, fixed weather, Cloudgrove choice, and art-only unapproved species.
3. Fix reproducible problems in isolated branches, add a regression test for each, and merge only once fixed.
4. Re-run full regression and Web export after each significant repair wave; do not assume old branch PASS transfers to current main.

### C. Hands-on quality and release readiness
1. Test the actual game Save→refresh/reopen→Continue journey on desktop, not only IndexedDB storage initialization.
2. Test native desktop, Chromium WebGL, phone emulation and at least one physical iPhone + Android device: touch accuracy, orientation, focus loss, suspend, audio resume, 30/60 FPS and low-spec modes.
3. Check in-world NPC route/camera/collision, every regional objective, companion labels and dungeon rewards, mobile storybook HUD, contrast and keyboard navigation.
4. Verify production exact SHA, CI artifact hashes and rollback plan; M25 RC1 is a prerelease, not full owner acceptance.

### D. Evidence and accountability
- Maintain a requirement/evidence/checklist matrix per milestone and link GitHub issues for bugs.
- For each unresolved blocker, assign a reproducible test, planned repair, next gate and current status.
- Update this goal and `docs/MILESTONE_LEDGER.md` whenever status materially changes. Do not overwrite history by marking a first playable slice “fully done” without evidence.
- Preserve the separate V01–V09 visual and owl/turtle species approval tracks; no playable race change is authorized.
- Stop before any destructive save operations, account migration or production rollback without explicit authorization.

## Current starting observations

1. The current canonical ledger starts at M11; M1–M10 do not yet have verified, individual original scopes. This is a **provenance gap**, not proof that ten features are absent.
2. M11 has historical shipment evidence but lacks `docs/MILESTONE_11.md`; create and document it.
3. M12–M14 were shipped historically, with platform/manual QA still separately open; M15–M24 native smoke suites are present, but several represent first slices/pilots rather than every broad future idea.
4. M25 RC1 is source-merged, independently built and Web-deployed READY; **physical devices, actual browser Save/Continue and owner sign-off remain open**.
5. Some older narrative paragraphs in `docs/ROADMAP.md` and milestone files predate the actual integration; authoritative status must use the updated ledger and contemporary evidence rather than stale prose.

## Reporting template

For every item: `M# | requirement ID | source file | expected behavior | observed result | automated test | hands-on evidence | Git SHA | reviewer approval | grade | issue`.

**Outcome definition:** the goal completes when all 25 are **CERTIFIED**, not when their implementation count reaches 25. A new issue or test is mandatory for every discovered behavioral defect.
