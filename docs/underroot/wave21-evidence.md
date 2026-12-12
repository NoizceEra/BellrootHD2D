# Underroot Wave XXI | Lantern Vault
Date 2026-12-12. Implementation 90d7d380144d85e0db502e4fb4b25825d1e64fd1; base aa0ae74. Native opt-in only, isolated SQL candidate, no production deployment.

## Implemented
- Three staged encounters in existing chambers: Listening Sentinel (55 HP, disc), Relay Keeper (85 HP, line), existing Vault Custodian (180 HP, line/ring phases). Reused authored sprites, no new room or atlas, no extra rewards for first two foes. Combat flag requires current-stage defeat before interacting with the existing story site. Noncombat survey route unchanged. Existing Act state schema and story choice preserved.
- Entrance rest shelter with alive/solo/nearby/noncombat guards; restores bounded health/mana. Existing partitions provide actual raycast cover against Vault tells. Static text labels indicate SIDESTEP, STEP OUT, CENTER / OUT. Existing collision export byte-identical. Return signage, existing reciprocal Annex exit. Actual retreat/re-entry at stage one tested, both final choices and save-fault rollback/reload tested. No claim of actual recovery to exact chamber coordinates after reconnect; safe mainland save still applies.
- Native fixture calls actual class base abilities against each encounter, all five starting callings against Custodian; actual cover/no-cover damage and phase-two ring hit/safe center, reduced-motion warning label. Boss phase attack specs called directly for deterministic tests, health set for second phase, fixture-assisted finishing damage; not full manual combat or all advancement/signature balance. Gate/service positioning assisted. Combat tests use persistence flag. Noncombat choice share separately tested.
- PostgreSQL 16 disposable private Unix socket candidate, dedicated NOLOGIN non-superuser owner and worker; synthetic membership, mutual consent, expiry, stage locks, trusted-worker contribution bitmask and staged progress; one brass_fragment payout ledger row per character across runs. 37 actual checks for cross-account/run denial, no early/idle reward, concurrent advance and claim, database stop/start and resume, rollback, restricted writes/execute and exact payout count. Worker-supplied identities and encounter events are trusted fixtures, not a real game/account adapter, no live payout or actual inventory integration. SQL is outside production migration directory; scratch cluster removed by trap.
- Four concurrent local advisory reviews; coordinator implementation, nine scoped DAG tasks. Independent reviewer unassigned.

## Verification
| Suite | Passed |
|---|---:|
| Vault combat | 176 |
| Vault noncombat / share | 153 |
| Economy integration | 174 |
| Arsenal | 615 |
| Field combat | 811 |
| Geometry | 176 |
| Authored collision export | 240 |
| Full native selftest | 542 |
| PostgreSQL Vault checks | 37 |
| Node travel candidate groups | 12 |

2345 overlapping focused native plus 542 full = 2887. Separate native graphical survey capture 102 checks, not included in total. Zero final failures. Expected deliberate save-fault and compatibility renderer warnings. Full native and noncombat/field/arsenal/geometry/capture executed before last test-only and SQL changes; final combat and PostgreSQL rerun exact implementation. No physical device/browser, measured difficulty, real authenticated cooperative journey, server combat authority or production database change. No formal acceptance.
