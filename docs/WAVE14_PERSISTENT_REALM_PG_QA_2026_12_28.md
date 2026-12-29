# Wave 14: persistent-realm PostgreSQL acceptance (staging only)

**Date:** 2026-12-28 MST. **Base:** `c8d873a804283a300889ca11390f0ae57d0e5e8c` (#840). This is independent database/transport QA, not a production promotion or certificate of the full MMORPG. Existing public solo preview, hosted databases, accounts and saves were not changed. All identities, saves and rewards below are synthetic local QA fixtures.

## Scope

- Migration 016 enables RLS on the seven original foundation tables, grants only existing repository operation rights to the restricted role, rejects unexpected policies/inherited browser rights, and exposes only **name and SHA-256** from the migration ledger via a SELECT-only policy. No player records mutated. The ledger must remain admin-owned; the restricted role may not read `applied_at`, write the ledger, or create schema objects.
- A schema-local Git attributes file pins SQL bytes to LF. All fifteen original historical migration blobs were checked byte-for-byte against the base commit. Windows CRLF first-foundation equivalent is the one pre-existing reviewed exception; a fixture created with other CRLF digests was rejected at 002. Do **not** normalize arbitrary historical recorded hashes or silently repair production migration history.
- All 29 application tables (28 state tables plus ledger) RLS-enabled; no browser grants. Internal server-issued receipt fixture tests are repository-level, not a claim that all client-side campaign progression is now authoritative.
- Node harness exercises the actual repository and actual `/world` socket transport with two separately signed RSA OIDC subjects and the real verifier, role credentials, authoritative movement, peer visibility, party consent, disconnect/reconnect, guest and forged-token rejection, cross-account ownership, save separation, concurrent receipt idempotency, plus real migration readiness mutation/recovery.
- No browser/native client changes here. Persistent realm requires `realm_mode: "persistent_realm_v1"`; the existing client was deliberately not switched. Consumer UI, archive choice, live device/latency/performance, additional regions and authoritative campaign/economy remain separate release gates.

## Verified local evidence

PostgreSQL 16.16 in a new WSL Ubuntu cluster, unique loopback-only port 55491. The database server was restarted using its own fixture path, and actual `pg_dump -Fc` / `pg_restore --exit-on-error` recovered each independent database. No external or hosted connections.

| Check | Result |
|---|---:|
| Canonical 001–016 migration, repeat with exact ledger | PASS, 16/16 |
| Original historical SQL blob mismatch | 0/15 |
| Unexpected foundation policy / 016 transaction rollback | 3/3 |
| Legacy compatibility actual signed sockets and role/repository | 37/37 |
| Legacy actual PG restart and new Node server | 26/26 |
| Legacy actual backup restore and new Node server | 26/26 |
| Persistent mode with final A1 runtime patch v2 | 58/58 |
| Persistent actual PG restart and new Node server | 26/26 |
| Persistent actual backup restore and new Node server | 26/26 |
| Original legacy checkpoint still separate after persistent dataset restore | 26/26 |

The persistent exercise included an actual /ready 200, deliberately corrupted migration digest -> /ready 503, active sockets disconnected, signed new join refused, precise digest repaired -> 200, ledger SHA column privilege revoked -> 503, denied signed join, grant restored -> 200, and lawful prior character recovered. Four additional actual catalog drifts (public schema CREATE, browser role membership, browser column SELECT, server ledger column UPDATE) each produced 503 and refused signed joins; each exact rollback restored 200. In legacy mode an intentionally edited high-level first checkpoint was stored solely as a separate character JSON blob; no authoritative XP, currency, item or quest state changed. In persistent mode the same class of forged save was refused with `legacy_save_unavailable`, with no checkpoint written and no ledger state change. Concurrent duplicate server receipts applied once. Actual authoritative movement survived disconnect, process restart, and restore. The original legacy archive was recovered separately without being imported into the persistent character state.

The final tested A1 v2 runtime patch was SHA-256 `bc496c812b2c06dd04666de7c8ba79c4322f24372c2396e8fc8cac6cdaf3c6a6`. A1 final commit `9fddd41d8dfdada0d42c59b253f09f7e133e223b` adds one further test only (runtime unchanged). Verify the final combined candidate again before staging or promotion. Migration 016 exact content SHA-256 `c3c4bf1d2469fe9469486f756b6132da2dea8da38d216920aa75e51bf8ff74c4`. Fixture-only backup SHA-256 compatibility `0b13ddd63f76ec5fc6bc61c372060966cd71da6b8ab7960798fef62c29e0fa5b`; final v2 persistent dataset `59d910b4a4f825ca60d59368763a4f21d1b02ba5de0b9197e638aeaa2ad8aded`. Backup hashes are evidence of those specific synthetic archives, not production backups.

## Reproduce, isolated

Install existing lockfile dependencies in multiplayer/server with `npm ci --ignore-scripts`. Use the **Linux** shell for the fixture; use Windows Node or Linux Node for test execution, with only loopback access to this cluster. Create a clean isolated checkout with schema EOL LF and ensure the configured port is free. Never reuse a live or populated database.

1. In WSL/Linux, `BELLROOT_PERSISTENT_REALM_QA=1 sh tools/online_test/realmqa_pg_fixture.sh start`. The fixture script refuses an existing directory and never deletes a cluster. It creates explicit database markers, which the Node harness requires. Its local trust authentication is strictly experimental; not suitable for hosting.
2. Set `BELLROOT_PERSISTENT_REALM_QA=1`, `BELLROOT_REALMQA_MODE=compatibility`, and a **new local** `BELLROOT_REALMQA_RECEIPT` file. Run `node tools/online_test/persistent_realm_pg_qa.js exercise`, then restart the local database with the fixture script's `restart`, and run `node tools/online_test/persistent_realm_pg_qa.js verify realmqa_lf`. Run `restore` to create the distinct restore database, then `verify realmqa_restore`. Run `negative` once in the fresh negative database.
3. Apply the reviewed isolated A1 runtime candidate separately if not already present. Set `BELLROOT_REALMQA_MODE=persistent` and a **different** local synthetic receipt file; run `exercise`, restart and verify `realmqa_lf`, then `persistent_restore` and verify `realmqa_restore_persistent`. Re-verify the original compatibility receipt against that restore in compatibility mode. Never submit real credentials/saves to these fixtures.
4. Stop the owned local cluster using the fixture script, retain or separately review the synthetic test files. No deploy, no database mutation outside this fixture, and no low-level game-client test is implied by transport tests.

**Remaining:** independently re-run final combined exact SHA across all compatible suites, full Godot/native/public browser smoke; persistent client handshake, explicit separate archive workflow, physical-device measurements, core campaign server authority, load, abuse/privacy and release gates; no production realm switch or schema apply without owner approval.
