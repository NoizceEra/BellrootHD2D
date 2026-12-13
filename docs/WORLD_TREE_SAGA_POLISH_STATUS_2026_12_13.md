# World Tree Saga — Release-polish status
**As of:** 2026-12-13. **Proposed release:** 2026.12.13-rc.1. **Production:** HOLD; no public deployment verified.
**Runtime baseline:** local candidate 73f3b8e; active integration HEAD f39a82c with matching runtime source and subsequent documented closure. This report is an assessment, not an acceptance certificate.

## Progress estimates
Ranges are coordinator estimates of implementation and local verification coverage, not percentages of formal acceptance or elapsed time. No milestone status is promoted solely by a score.

| Milestone | Estimate | Evidence | Remaining closure |
|---|---:|---|---|
| C01 Narrative/continuity | 90–95% | Five-chapter content frozen; both finale paths 118/118 | Canon/owner review, copy consistency |
| C02 Earned campaign | 80–85% | Genuine Bow checkpoints from level one to finale; joined 108/108 | Continuous fresh run, normal-speed human journey |
| C03 Combat/progression | 75–85% | Five calling Vault and watch encounter coverage; normal casts; earned equipment | Natural pacing, difficulty and full route by calling, level curve |
| C04 Technical/world stabilization | 65–75% | 207/207 Lite traversal, 194 Standard geometry checks, save recovery and startup optimizations | Standard extended traversal timeout; clean import, sustained soak, physical/browser/mobile |
| C05 Shared-world integration | 60–70% | Local shared contracts and historical server tests | Matched authenticated hosted client/server, authority, persistence, capacity |
| C06 Grand polish/release | 60–70% | Original finale art/music, choice and save recovery, candidate release identity | Exact export, physical checks, owner art/audio, attribution, backup and rollback, verified production |

Equal-weight midpoint of these six estimates is about 76%; it is an indicative engineering dashboard, not a certified completion ratio. Story scope is authored complete, separate from release acceptance.

## Ledger reconciliation
- M1–M10: original definitions unverified; no invented progress score.
- M11–M25: historical implementation evidence; formal integrated device/browser/provenance acceptance open.
- M26–M35: shared-world and expansion evidence exists; do not infer production acceptance from implementation.
- Living World, Renaissance and Lebellia: implemented campaign content in integrated narrative; exact accepted percentages not supported by current cross-ledger evidence.
- Underroot tracker: 35 entries, 19 locally verified (54.3%), 10 in progress (28.6%), 6 blocked (17.1%); 0 Accepted in current tracker. No status changes.
- Outer Realms and PvP: outside current polish scope, no implementation authorized by this wave.

## Polish/QC queue (in order)
1. Release identity on home and loading screens; matching release notes and release.json; test responsive layout and exact Web export.
2. Narrative and journal: all five chapter summaries, report order, optional route signposting, both ending choices, no duplicate rewards.
3. Combat and gear: all five callings, telegraphs, natural difficulty and equipment pacing; do not rebalance from fixture results alone.
4. World, NPCs and presentation: collision/doors/portals, dialogue prompts, idle life, regional atmosphere, art/audio consistency.
5. UX/accessibility: controller/keyboard/touch, small screen, readable text, reduced motion, save/continue.
6. Reliability: fresh import, Standard/Lite, extended soak, offline/online boundary, recovery, browser/real devices.
7. Release gate: exact artifact hashes, current hosted SHA, named contributor/license review, staged deployment and rollback; do not expose native-only story content by toggling QA flags on public web.

## This wave
Version metadata, landing/loading display, linked release notes, safe build-time stamping and short-screen CSS; 3 Python identity tests, existing web shared-entry check and Python compile passed. No claim of full game export or production deployment. Prior candidate remains intact. Source docs and vault records updated; backup remains separate from source commit.

## Fresh native QC
- Save recovery: exit 0; round trip, backup, interrupted-write fallback and invalid payload refusal.
- Region gate contract: 225/225, exit 0.
- Arrival lazy contract: 19/19, exit 0.
- Campaign guidance: timed out at 40.13s; no final marker. No new gameplay regression or full export acceptance claimed.
