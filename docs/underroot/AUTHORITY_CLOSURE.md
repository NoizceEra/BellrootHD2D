# Underroot authority closure — December 12, 2026
Baseline f613f48be682491d0151b71bba7fc8c7575247a3. Branch agent/underroot-authority-closure-20261212. Scope: existing UR00–UR07 only. No live changes.

## Delivered
- Real PostgreSQL 16 account repository and expedition storage through restricted loopback pg Pool in disposable QA cluster; ephemeral SCRAM fixture credential, never production credentials. Existing signed test OIDC identity, selected character, active-account ownership enforced at SQL boundary. Inner functions/direct expedition writes unavailable to worker. Row locks protect account status/ownership during operation. Travel receipt replay now rechecks current charter, alive/combat and geometry.
- Private shared provision merchant: original two offers, same expedition revision as travel and movement; actual WorldPresence connection, actual Tiller Moss interface. Server binds account/character/instance and validates region, proximity, revision, receipt and supply bounds; single-use offers, atomic supply/revision/receipt transaction, rollback and repeat rejection. Fixed day merchant position in private QA; no ordinary currency/inventory mutation; local-only rest/gear/stewardship/combat paths fail closed in shared QA.
- Native client applies authoritative supply balances, enables/disables existing merchant buttons, closes safely. Pooled account and receipts survive real database stop/start. No public activation, server-owned gathering/crafting or cooperative combat/reward adapter yet.
- Four actual local Qwen advisory reports, some generic and inaccurate; coordinator checked source and wrote implementation. Studio Swarm eight-task ownership manifest validated. Initial whitespace gate caught two trailing blank lines, fixed before implementation commit e8a3a36fe604ee1328a180fd2a6b7fdad212631a.

## Confirmed tests
- 78/78 pooled integration, including three 13-check native subruns and one 15-check merchant subrun (nested); separate actual database restart check passes. No double counting.
- Six native focused suites: 434 geometry, 2675 refuge services/life, 95 art/audio, 37 accessible briefing, 174 economy, 176 regional geometry; 3591 checks, zero failures.
- Full server: 271 groups, 268 passed, 2 failed, 1 skipped. The failed tests are idle-room keyframe/tick cadence and combat health/defeat/respawn, both in legacy training-room coverage. Concurrent native load is a possible confounder, not an established cause. Must isolate and reproduce before accepting release. The full-server failure prevented the subsequent separate PostgreSQL travel/economy/Vault and default socket bridge runs from executing. Previous wave evidence retained, not claimed fresh.
- Full native 542/542 and selftest failures 0 observed.
- Fresh mobile screenshot, physical-device, browser, 20-minute soak, staged 30-client and hosted tests not performed. Old desktop capture shows banner overlaps a landmark sign; no new visual signoff. Local synthetic OIDC credentials and server-seeded entitlement only; no production database or player changes.

## Closure
UR05.3 advances Local verified: original isolated PostgreSQL concurrency, forged/replayed requests, restricted roles, rollback and recovery gate now exercised through real account storage, shared expedition revision and native provision interface. This is not production readiness or approval of the remaining gathering/crafting/Vault authority. UR03.3 remains in progress until shared service scope is reviewed; UR03.1 and UR03.4 remain open. UR00.2 remains in progress pending final contract review. Original gates unchanged.
11 locally verified / 18 in progress / 6 blocked / 0 Accepted. Release HOLD. No push or deploy.

## Isolated failure follow-up
Both failed legacy tests passed individually after concurrent QA finished (1/1 each). Load sensitivity is plausible; no clean combined rerun or root-cause resolution claimed.
