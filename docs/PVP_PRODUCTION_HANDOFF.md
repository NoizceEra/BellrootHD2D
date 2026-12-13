# PvP production release handoff
Date: 2026-12-13. Status: HOLD (local candidate passed; hosted prerequisites open).
## Verified production baseline
- Vercel www.bellroot.fun alias: dpl_9RgJTsukFm8vehAQmcZ1fVuTqw3T, Git 3b871854a1a888b70c60520f3023f1b8bc0dd8cb.
- Render bellroot-coop-alpha srv-dcbd3fk9v7es738d5e10, live deploy dep-dccamv59fdbs73fbsg1g, Git 298287e7a03c86a939edf91d291cb50415152ec6; autodeploy off.
- GitHub main b4219e7c018b4daf6634b1122e0dc5cdf40b70b3. Candidate includes campaign work beyond PvP; review the entire release delta rather than treating it as a narrow patch.
- Supabase bellroot: PostgreSQL 17.12. Ledger contains 001 only. Existing character_saves matches the observed migration-002 constraints; later social/economy/housing/settlement/market/festival/boss/PvP tables absent. Restricted bellroot_server exists. No credentials copied or logged.
## Local evidence
- Responsive UI 50/50; full Lite pair 34/34; prior Standard pair 34/34 (headless fixture clients and copied imported asset cache).
- Private exterior transport 4/4. Single-process identity leases, not distributed admission.
- Complete server suite: 340 pass, 0 fail, 2 skipped across 86 files. Skips retained, not accepted as passes.
- Real PostgreSQL 16: 003–012 upgrade from disposable 001/002, core data preservation, restricted role checks, upgraded backup/restore. Earlier standalone season concurrency and receipt rehearsal also passed.
- Evidence: D:/ai-studio/workspace/projects/bellroot-pvp-production-readiness-20261213.
## Ordered release gate checklist
1. Review exact integrated source, campaign delta, dependency/Node compatibility, clean export and production release scope. Keep live aliases and Render deploy unchanged during staging.
2. Verify hosted administrator migration ledger/checksums, actual schema/roles/default privileges and backup/restore in a disposable staging copy. Reconcile 002 without assuming ledger entry. Apply missing migrations in reviewed order, not as a blind batch against production. No hosted schema changes in this wave.
3. Stage matched client and server artifacts against isolated staging storage; exercise real auth, two full clients, all ranked/team/guild/tournament modes, reconnect, recovery, abuse and device/arena checks. Retain existing feature flags off until corresponding acceptance.
4. PvP VI requires actual server-owned earned campaign completion, public route/transport integration, and production lease/revocation. Never trust client campaign flags; no public exterior activation as a workaround.
5. Only after release gates pass, explicitly approve exact production commit, backup/restore receipt, flags and promotion plan; enable approved scope, observe health/errors, smoke test. Keep prior Vercel alias and Render live deploy as rollback targets. Additive schema rollback must be evaluated separately; never drop player data to revert a client.
## Current decision
No production promotion or database mutation performed. Formal PvP I–VI closure remains open. A limited Chimecross beta would be a separate scope decision, not completion of all six milestones.
