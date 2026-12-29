# Wave 17: real PostgreSQL Sentinel completion authority (2026-12-28 MST)

**Exact source base:** `1082723d2812bf8b4f0543e49a6970065cff3c62` (draft #840, Wave 16 recovery). This lane adds **QA fixtures and evidence only**; no runtime, art, schema, deployment, hosted authentication, production, or user-save change. The earlier Wave 16 `pg-mem` signed transport test is distinct.

## Runtime evidence

- DEFIANT Ubuntu WSL PostgreSQL **16.16**; a unique disposable cluster `$HOME/bellroot-wave17-realpg-authority-20261228`, owned marker `wave17_realpg_authority_55496`, loopback-only port 55496. Test application used Node 22.24.0, actual `pg` and `ws` lockfile dependencies. The server's `bellroot_server` role was nonsuperuser, non-bypass-RLS, non-role-creating, non-database-creating; `probePostgres` passed exact access/schema readiness. Applied and reverified all 16 canonical LF migrations. Initial account, character, receipt and legacy-save counts were zero. All identity tokens were synthetic RS256 with a fixture-only issuer/audience; no live credential or account was used.
- **18/18 explicit checks passed, process exit 0**, using the actual game server WebSocket endpoint. A legitimate signed Hammer and Bow joined, selected characters, formed a party, and moved Hammer into real strike range at x=1.804, z=1.8 (distance≈3.88 m). Actual server-timed damage was 17 × 10 + 10 = 180; forged extra damage, out-of-range, cooldown and resting replay all refused. Invalid audience/origin, cross-account character selection and forged legacy save also refused.
- On the last strike, an independent fixture migration-admin transaction held the original Hammer character row lock. This was **not** an artificial promise-based reward delay: `pg_stat_activity` showed the live restricted reward query waiting on a PostgreSQL **Lock / transactionid** blocked by the fixture transaction's PID. While it waited, the original Bow switched to an alternate and disconnected; a third signed account joined and selected a late character. No partial receipt existed before release.
- The actual immutable completion-time roster committed exactly two server-reward receipts: original Hammer and Bow each got level 1, XP 30, coins 6, one `sentinel_leaf`, and `grove_vigil` stage 1. Switched alternate and late character remained XP 0 / coins 0 / no leaf or quest / no receipts. No stale reward packet went to either. Four concurrent internal same-receipt replays returned duplicate, cross-character mutation conflict and cross-account ownership mismatch failed, and exact receipt rows remained unchanged. This internal repository idempotency check is not an exposed client operation.
- Original Bow rejoined and restored its original character. Actual owned PostgreSQL process restarted, then a fresh server application and both synthetic identities rejoined; original position, both earned profiles and exact receipt contents persisted. No legacy-save rows. Separate read-only SQL assertions independently checked all four stored profiles, exact recipient receipt projections, position, migrations and 29 RLS-protected tables; again exit 0. The cluster was safely stopped and port 55496 confirmed closed. The fixture directory is retained for diagnostics, not reused as a fresh run and not committed.

Raw evidence SHA256 (unmodified receipts; exact source isolated):
- `realpg-authority-run1.log`: `42e3d8749e5522feeb528da7857e8fcf8e780a528916cd4c0551933b3316a595` (3,338 bytes; 18 PASS lines and terminal PASS marker, no failure/error/warning lines).
- `independent-sql.log`: `19d4b3a87c92817c1acc9e44e13a7a34acca02c1f3938d4ba3d15a21eeb8ee8b` (1,355 bytes; independent SQL marker and synthetic rows).
- `fixture-stop.log`: `492ad5acce816dcf2b59bbfd8194143be2828968f946f25813e62f06e48d9af8` (112 bytes; owned server stopped).

## Reproduction (fresh isolated WSL/Linux checkout only)

Run `npm ci --ignore-scripts --no-audit --no-fund` under `multiplayer/server`. In Ubuntu WSL with PostgreSQL 16 and a free local port 55496:

```sh
bash tools/qa/wave17_realpg_authority_fixture.sh start
bash tools/qa/wave17_realpg_authority_fixture.sh run
bash tools/qa/wave17_realpg_authority_fixture.sh verify
bash tools/qa/wave17_realpg_authority_fixture.sh stop
```

The helper refuses an existing directory at start, verifies the exact owner marker and PostgreSQL major version before resume/run/verify/stop, binds only loopback, locally creates random synthetic passwords under mode 0700, and never reads deployment DATABASE_URL. The runner requires an empty realm; do not reset or delete another fixture to rerun. The host-only marker, role and port are hard-coded to this QA lane. The final two steps are a fixture-only readback/stop; run stop even on a test failure after preserving evidence. Do not execute these commands on a hosted database. This fixture is outside the default `test/*.test.js` suite and never runs in deployment startup.

**Scope limit:** real PostgreSQL + actual signed WebSocket protocol, not browser UI gameplay, hosted authentication, load/stress, or production evidence. No claim of hosted readiness, real-device performance, or full saga completion.
