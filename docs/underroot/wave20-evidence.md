# Underroot Wave XX | Progression and Economy
Date 2026-12-12. Implementation 4864d038d51e6f5b987f624af297cefa385eae13; base 74745dc. Native opt-in and isolated SQL candidate only; no production changes.

## Implemented
- Journal exposes eight existing story beats (six Accord beats, real UNAA awakening and Vault transcription choice). No new mandatory flags or grind. Six optional stewardship tasks on existing residents and observations, explicit Journal > Expeditions buttons, proximity/alive/solo/combat guards, unique replay events. Four one-shot supply grants and two one-shot material donations; donations require the lantern craft, never block its prerequisites. Persistence-enabled action rolls back ledger after injected save failure. Existing schema-1 history yields unchanged. No normal Chimes, inventory, XP or account entitlement changes.
- Profession display derives one/three/five unique crafts from replayable craft history. Eight materials and 13 existing recipes unchanged. Actual native journey through all eight beats and all six optional activities, actual journal buttons. Individual recipe affordability and conservation plus five-craft profession route verified on cloned synthetic ledger with once-only defeat events. Not evidence of all equipment simultaneously attainable, complete drop-rate timing, live profession ownership, or vendor balance signoff.
- Actual PostgreSQL 16 disposable Unix-socket cluster in Ubuntu WSL, synthetic A/B account/character rows, separate candidate SQL not in production migration directory. Two existing barter offers implemented as a locked transaction, revision CAS, one-time offers and request receipts; direct table writes denied even to worker. Restricted NOLOGIN worker can execute SECURITY DEFINER function with explicit server-bound identity parameters; anon/authenticated denied. Concurrent requests on separate sessions, cross-account mismatch, altered payload, current replay, stale replay, rollback of row and receipt, retry, isolation and conservation tested. Function trusts worker-provided identity; not proof of actual login or server-side spatial eligibility. Fixture bootstrap inserts synthetic balances; no live migration, real account data, crafting/quest transactions or game transport adapter. Cluster cleanup trap stops and removes scratch.
- Four concurrent local advisory reviews, coordinator implementation, eight scoped DAG tasks. Independent acceptance not claimed.

## Verification
| Suite | Passed |
|---|---:|
| Progression/economy | 172 |
| Persistence | 63 |
| Refuge services | 2675 |
| Vault act | 142 |
| Field exploration (no combat flag) | 789 |
| Isolated PostgreSQL checks | 18 |
| Node travel candidate groups | 12 |

3841 overlapping focused native checks. Full native selftest 542/542, zero failures. Native fixtures use gate/service position placement and noncombat Vault path; combat verification remains in earlier waves. Deliberate save-fault warnings expected. No physical device, browser, independent review, shared expedition or hosted acceptance. Full shared economy, authenticated server adapter, measured balance and vendor sinks beyond local donations still outstanding. Original gates preserved.
