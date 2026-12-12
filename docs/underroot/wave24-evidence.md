# Underroot Wave XXIV | Shared-world integration (private QA)
Date: 2026-12-12. Parent b8c5c9accfb4316f613eb39c3788bedf2d23ae0a. Implementation ae22a2388a733b79894e8825ea3f65017364e601. Branch agent/underroot-shared-integration-wave24-20261212.

## Delivered
- Existing world_presence.js gains an explicitly injected, default-absent Underroot QA controller and capability negotiation. No index.js or environment activation path. Actual signed RS256 OIDC fixture authentication and existing selected-character/account binding used. Account repository in pg-mem, expedition data in actual PostgreSQL 16, seeded exclusively by trusted test harness.
- Parameterized candidate adapter snapshot/travel/step, strict message shape, selected account/character, server-derived expedition instance, epoch and expiry guards. Guest, unselected, wrong-owner, malformed, forged and expired requests denied. No coordinates or account/instance IDs accepted from travel/motion payloads. In-flight process-local character fence blocks replacement socket until predecessor transaction finishes; failure releases fence; stale response suppressed. Distributed session leases not implemented.
- Private SQL snapshot and row-locked movement step: trusted worker only, normalized input, elapsed server-time cap 50-200ms, 4 world units/second, axis-separated <=.18 unit substeps and authored static capsule clearance. Revision increases only on movement, stale travel receipts denied. No actual 20 Hz server loop, avatar transfer or dynamic combat collision. This is isolated persistent expedition sidecar state; mainland coordinates remain unchanged.
- WSL PostgreSQL private Unix socket bridged by fixed-query, hex-encoded test-only psql subprocess calls, not a network DB listener. Production adapter uses ordinary parameterized query interface. No production database, credentials or schema mutation.
- Four parallel local Qwen advisory workers completed (account, database, movement, recovery); eight scoped DAG tasks; coordinator implemented and tested. No new regions, rewards, or story scope.

## Tests
| Suite | Result |
|---|---:|
| Existing world server + real PostgreSQL integrated test | 39/39 |
| Native Godot WebSocketPeer within integrated test (nested) | 6/6 |
| Targeted Node server regression (16 test files, includes 4 controller groups) | 55/55 |
| Existing disposable PostgreSQL travel | 33/33 |
| Existing disposable PostgreSQL economy | 18/18 |
| Existing disposable PostgreSQL Vault | 37/37 |

All final runs pass; no skipped groups in targeted Node run. Two simultaneous signed sockets share actual world server and persist independent expedition transitions; native Godot fixture joins same server using actual selection messages and persists travel and bounded motion to same PostgreSQL store. Tests cover reconnect/revision/expiry, sequence reset denial, role permissions, wall and spoof rejection, server process-local disconnect fence. Initial wall fixture was already overlapping by 0.15 units; adjusted x=969.45 to valid clearance and reran successfully. Full server suite, native full-game regression and browser export not rerun this wave. Client runtime unchanged from Wave XXII; world server source changed and candidate is not a matched hosted release.

## Remaining work
Real gameplay client world_presence.gd application and avatar/AOI handoff into Underroot, real persistent account repository/eligibility, production PostgreSQL pool wiring, multi-process session fencing, server-tick continuous movement, actual party/encounter/dungeon and economy adapters are NOT finished. Existing separate economy/Vault rehearsals are not unified with travel transactions. Streaming performance work deferred pending comparable instrumentation; browser Underroot remains guarded; physical device, 20-minute soak, 30-client capacity, art/rights and owner-independent signoff outstanding. G01 LB15, G02 encrypted production backup/restore, G03 matched hosted release blocked. No push/deploy or live player change. Release HOLD.

## Reproduction
On DEFIANT set NODE_PATH to existing isolated dependency cache and GODOT_QA_BIN to Godot 4.7.2 console executable; pass both in WSLENV. Run WSL bash tools/underroot_pg_presence_rehearsal.sh; it creates/deletes socket-only temporary cluster. Run targeted Node tests with --test-concurrency=1; exact filenames in scope manifest and logs. Run WSL bash tools/underroot_postgres_{travel,economy,vault}_rehearsal.sh independently. Logs archived; no independent acceptance.
