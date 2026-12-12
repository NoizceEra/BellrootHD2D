# Underroot Wave XXIII | Durable route authority
Date: 2026-12-12. Actual baseline Wave XXII evidence commit 42c6eb5fb8409fd80580dc6b78f172563a92c16e, frozen runtime and Web c10d18573dd442a44dca7ef82861871bc973216e. Implementation a1f0fa7e2301827ee488f0d280c48fcc0c7ef8a2. Branch agent/underroot-authority-wave23-20261212.

## Implemented
- Disposable PostgreSQL 16 travel contract, separate from live migrations. Server-bound account/character/instance identity, exact request shape, protocol/revision/charter/memory/combat gates, graph adjacency, authored source and destination collision checks, row-locked transition, atomic receipt, 32-receipt horizon and current-only replay acknowledgment. RLS and no direct table writes to worker or anonymous/authenticated roles. The trusted security-definer function takes server-verified identity; it is not a public API or RLS authorization substitute. No live database.
- Actual PostgreSQL concurrency and restart, receipt rollback on injected insert failure, bounded retention, blocked geometry and no cross-character mutation. Compared 30 exact JavaScript/SQL payloads including 18 directed graph edges (two external denied), malformed memory, stale, locked, combat and out-of-range states. Fixture contracts imported from authored candidate JSON.
- Two native Godot WebSocketPeer clients, loopback-only isolated transport using the existing RS256 OIDC verifier with ephemeral generated key and injected fixture JWKS. Server-bound selected character/instance, forged/expired/wrong identity/old protocol rejection, two concurrent handoffs, reconnect, locked vault and stale receipts. Uses candidate SQLite in-memory store, not PostgreSQL or actual world_presence gameplay transport; separate PostgreSQL harness verifies database behavior. Existing account lifecycle test uses pg-mem and fixture verifier.
- Four Qwen advisory reviews dispatched and returned (travel, auth, geometry, stream); seven-task Studio Swarm DAG and scoped path verification. Coordinator wrote and tested code. No new features, maps or gameplay runtime changes.

## Verification
| Suite | Result |
|---|---:|
| PostgreSQL travel rehearsal | 33/33 reported checks |
| Exact JS/SQL payload corpus (included in travel suite) | 30/30 |
| PostgreSQL economy regression | 18/18 |
| PostgreSQL Vault regression | 37/37 |
| Node groups (travel, store, signed fixture, OIDC verifier, account lifecycle) | 18/18 |
| Native Godot socket probe (included in Node groups) | 18/18 |

88 reported PostgreSQL checks, 18 Node groups; nested fixtures not added to totals. Native full-game and Web runtime were not changed; Wave XXII native and browser evidence retained, not rerun here.

## Blockers and decisions
Windows-to-WSL loopback TCP probe refused connection; chose private Unix socket temporary database rather than opening WSL network access. PostgreSQL and native OIDC/SQLite exercises therefore remain separate. Initial Windows path conversion failed; corrected. Diff check caught trailing whitespace; corrected before commit. Actual game-client presence, real account identity/character persistence, production-safe worker adapter, continuous movement, integrated PostgreSQL travel/economy/Vault transactions, browser Underroot, physical devices, measured 20-minute soak, rights and owner/independent signoff remain. Streaming advice recorded, no speculative runtime prewarm edits. G01 LB15, G02 encrypted production backup/restore, G03 matched hosted release remain blocked. No promotion, push, live migration, or player-data mutation. Release HOLD.

## Reproduction
WSL Ubuntu PostgreSQL 16 tools, local socket-only disposable clusters: bash tools/underroot_postgres_travel_rehearsal.sh, bash tools/underroot_postgres_economy_rehearsal.sh, bash tools/underroot_postgres_vault_rehearsal.sh. Node test with GODOT_QA_BIN set to Godot 4.7.2 console executable and available ws/pg-mem dependencies: node --test multiplayer/server/test/underroot_travel_candidate.test.js multiplayer/server/test/underroot_travel_store_candidate.test.js multiplayer/server/test/underroot_authenticated_handoff.test.js multiplayer/server/test/underroot_oidc_native_handoff.test.js multiplayer/server/test/oidc_verify.test.js multiplayer/server/test/world_account_lifecycle.test.js. Exact logs archived. Independent reviewer unassigned.
