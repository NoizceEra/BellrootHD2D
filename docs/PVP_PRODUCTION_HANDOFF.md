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


## Final gate wave — signed native identity and real PostgreSQL expedition (2026-12-13)
- Three concurrent scoped streams: two verification lanes and one isolated exterior transport writer, coordinated through SentinelX. Manifest validated; no autonomous-agent claim.
- Previously skipped native signed OIDC fixture test now passed: 18/18 native checks. Previously skipped real PostgreSQL selected-world test passed: 54/54 server/DB checks, plus three native client probes of 13/13 each. Two actual native expedition clients shared a private expedition and persisted movement; identity and mainland checkpoint isolation, reconnect and expiration verified. Existing disposable PostgreSQL 16 socket bridge, fixture accounts and cached QA project; not public admission or hosted acceptance.
- Exterior current trusted grant now rechecked for expiry, campaign eligibility, survey permission, alive and out-of-combat state; private arena authorization fails closed on expired or revoked grants. Transport 5/5; integrated PvP suite 43/43, including live localhost world sockets. No new production endpoint or grant issuer.
- Historical full-suite receipt 340 passed, 0 failed, 2 skipped at c44ea9b; both skipped cases now individually passed. Full suite not rerun as a single invocation this wave. Evidence D:/ai-studio/workspace/projects/bellroot-pvp-final-gates-20261213.
- Engineering estimate before this wave: I 98%, II 95%, III 90%, IV 95%, V 95%, VI 80% (92.17% equal-weight); estimates not formal acceptance. Formal I–VI remain open, especially public earned campaign progression, hosted staging/database, device and human combat balance. Production HOLD unchanged.


## PvP closure and PvE transition boundary — 2026-12-13
- Three parallel scripted lanes in isolated worktrees: combat isolation, private campaign progression contract, and ranked QA reproducibility. All worker commits merged at 2af0293; source parity verified (shell newline normalization only). No independent model-agent claim.
- Underroot sidecar dispatch now rejects active duel/tournament participants before entering the private adapter; admission checks exclude Underroot busy peers. Live world socket verifies four private Underroot packet types denied during duel and dispatch resumes afterwards. No changes to public feature flags.
- Private exterior story contract: seven native Outer Watch/Windgrass reports plus canonical Briarwood survey, exact request shape, ordered records, trusted committed position and predecessor, identity/instance/revision checks and repository compare-and-set contract. Three fixture tests pass including concurrent duplicate CAS. Repository adapter and public earned predecessor issuer/route integration remain unimplemented. No client-save authorization, no public routes enabled.
- Prior signed ranked rehearsal: actual two full Godot Lite clients, signed RSA fixture tokens and actual disposable PostgreSQL 16 using restricted role. 37/37 assertions, exactly one rated receipt, one win and one loss. Intermittent shutdown resource warning remains. Archived previously tested harness sources tools/pvp_signed_ranked_fixture.cjs, tools/pvp_signed_ranked_smoke.gd and tools/pvp_signed_ranked_setup.sh; source verified, not a fresh rerun of ranked acceptance. Setup shell needs LF when executed in WSL.
- New local integrated PvP/exterior suite 46/46; existing multiplayer/Underroot regressions 24/24. No skipped tests in these invocations. Evidence D:/ai-studio/workspace/projects/bellroot-pvp-pve-boundary-20261213. Prior ranked evidence D:/ai-studio/workspace/projects/bellroot-pvp-ranked-acceptance-20261213.
- Owner direction: complete PvP I–VI before expanding PvE. Then revisit existing PvE framework using shared combat contracts, with distinct PvE reward/vital authority, collision, cooldown and progression boundaries. No new PvE milestones invented. Formal PvP acceptance and production HOLD remain: public progression, real hosted staging and device/balance/cleanup.


## PvP durable progression closure wave — 2026-12-13
- Added private PostgreSQL candidate schema exterior_qa, restricted predecessor proof access and a repository compare-and-set over identity, instance, proof, position, revision and prior records. No client admission/position endpoint. Local PostgreSQL 16 rehearsal: 44 assertions, 11 committed records (7 campaign + 4 Briarwood), one write from six concurrent requests, separate repository processes, foreign owner/instance denied, runtime cannot mutate proof/position, revoked proof denied. Disposable database removed. Administrator seeded predecessor and moved fixture between sites, so this is NOT an earned shared campaign playthrough or hosted acceptance. Issuer and movement service still need integration; concurrent revocation/commit serialization has not been certified.
- Exterior private transport synchronizes newly earned trusted survey permission to persisted travel revision; returns grant_changed and requires fresh revision before movement. Tested locked Highwind, grant refresh and subsequent authorized travel. 11/11 targeted story/travel tests.
- Integrated PvP/exterior 47/47 and existing multiplayer regressions 24/24, zero skipped. Two isolated parallel implementation workers, separate release verification track; no autonomous-model-worker claim. Evidence D:/ai-studio/workspace/projects/bellroot-pvp-durable-gate-20261213.
- Vercel prior feature preview 9a4c43d BUILDING at audit; c44ea9b READY. Still not matched hosted staging. No production deploy or schema mutation. Formal acceptance HOLD: earned predecessor issuer and public exterior routing/leases, hosted database/server/client acceptance, physical-device and competitive balance checks. PvE remains deferred until PvP closure.
