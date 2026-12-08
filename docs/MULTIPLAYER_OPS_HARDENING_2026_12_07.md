# Multiplayer operations hardening — resume, drain, deltas, metrics

December 7, 2026. Scope: the invite-gated `/ws` training room (`multiplayer/server/index.js`, `scripts/online.gd`). The shared `/world` channel already had resumable guest sessions and per-socket backpressure (M27); this wave brings the training room up to the same bar and adds the operational pieces both channels need. Hosting is unchanged: **no Render plan, database or DNS change was made.**

## What changed

| Area | Behaviour |
|---|---|
| Seat resume | `welcome` carries a signed `resume` token (HMAC, room + seat id, 60 s TTL, refreshed every 15 s via `resume_token`). A connection that closes abnormally keeps its seat for 20 s (`BELLROOT_RESUME_GRACE_MS`). `join` with `resume` re-attaches to that seat. Position, HP and identity are preserved; no new invite is consumed. A deliberate leave (close 1000/1005) frees the seat at once. A stale half-open socket is replaced (closed with 4001). |
| What resume is not | It is not authentication and can never create a seat: the token must verify **and** the seat must still exist. A detached seat is excluded from enemy targeting, so dropping a connection is not an exploit. Tokens use the invite signing key (or an ephemeral per-process key in local dev), so a server restart invalidates all of them. |
| Graceful drain | `SIGTERM`/`SIGINT` now call `app.drain()` first: every `/ws` and `/world` client gets `{"type":"server_draining","reconnect_after_ms","grace_ms"}`, new upgrades get HTTP 503, `/health` reports `"draining"` (still 200), and the server waits until clients leave or `BELLROOT_DRAIN_MS` (default 10 s) before closing sockets with 1012. A second signal exits immediately. |
| Snapshots | Rounded to centimetres; serialised once per room instead of once per peer; unchanged rooms send only a 1 Hz keyframe; per-socket queue above 64 KiB skips that snapshot. Clients that send `join.delta: true` receive position/HP-only deltas between keyframes; any change to names, looks, classes, enemy set, wave or noticeboard forces a **full** snapshot to everyone first. Clients that do not opt in (older cached web builds) only ever receive full snapshots. |
| Metrics | `GET /metrics` with `Authorization: Bearer $BELLROOT_METRICS_TOKEN` (token ≥ 24 chars). Without a configured token, or with a wrong one, the route is a plain 404. `?format=prometheus` gives Prometheus text. Aggregates only: connections, rooms, seats (connected/detached), tick p50/p95/p99/max and over-budget count (budget 25 ms of the 100 ms tick), event-loop delay, message/byte/snapshot/resume/drain counters, error codes, memory. No names, tickets, tokens or addresses. |
| Client | `online.gd` stores the resume token, reconnects with 1/2/4/6/8 s backoff (10 s per attempt) while keeping the scene, avatars and paused solo game intact, shows a reconnecting status, handles `server_draining` (waits at least 4 s before retrying), and merges delta snapshots onto the last full one. `resume_failed` ends the session with a clear message; leaving clears all resume state. |

## Measured

Run `node multiplayer/server/test/soak.js [seconds] [rooms] [server-module]` (manual, not part of `npm test`). 24 bots in 6 rooms, half walking, 12 s, with one random drop-and-resume every 3 s, in-process on a development laptop:

| | Before | After |
|---|---|---|
| Bandwidth per client | 70.3 kbps | 38.5 kbps (−45 %) |
| Snapshots per client per second | 9.2 | 9.3 (movement still streams every tick) |
| Resumes | n/a | 3 ok, 0 failed |
| Server tick p95 / max | not measured | 4.7 ms / 7.5 ms (budget 25 ms), 0 over budget |
| Event-loop delay p99 | not measured | 34 ms |

Snapshot *skipping* alone barely helps an active room (one mover keeps it streaming); the saving comes from deltas. Idle rooms drop from 10 Hz to 1 Hz.

## Verified

- `npm test` in `multiplayer/server`: 83 tests, 0 failures (70 existing + 13 new in `test/ops_resilience.test.js`).
- `tools/qa/run_multiplayer_local.ps1`: all six real Godot client smokes pass, including the new `network_resume_smoke.gd` (drop → reconnect → same seat and scene, solo game stays paused, leaving clears resume state).

## Not verified / still open

- The Render deployment has **not** been updated; this is source on `main` only. Deploy is manual (autoDeploy is off). After deploying, set `BELLROOT_METRICS_TOKEN` in Render (generate ≥ 32 random characters; keep it out of Git) and re-run `remote_alpha_check.js`.
- Real internet behaviour: mobile networks, Render restarts and a true `SIGTERM` drain on the hosted instance have not been exercised. `SIGTERM` handling was tested through `app.drain()`, not a signalled process (Windows does not deliver it the same way).
- Backpressure is unit-tested against a stand-in socket; a genuinely stalled TCP client cannot be staged over loopback.
- The shared `/world` client (`world_presence.gd`) does not yet react to `server_draining`; it still reconnects via its own guest-session logic after the 1012 close.
- Still single-instance and in-memory: a process restart ends all rooms (resume tokens become invalid by design). Persistence, a paid always-on plan and horizontal scale remain separate, approval-gated steps.

## Map instances (2026-12-08)

The shared `/world` pool is now sharded per map. A joining client sends `map` (`chimecross`, `cloudgrove`; anything else falls back to `chimecross`) and optionally `instance` (to join a friend). The server places the player in the fullest instance of that map with room (cap `BELLROOT_WORLD_INSTANCE_CAP`, default 30) and opens `map#n` when all are full; emptied overflow instances are retired, `map#1` always stays. Sentinel, Harmony Bell, chat, parties, progression and presence are per instance. `BELLROOT_WORLD_MAX_PLAYERS` (default 240) is the global connection ceiling. `welcome` carries `map`, `instance`, `capacity`; `/metrics` carries `world.instances`. The client rejoins the right map after the sky ferry.

Load check (`node test/soak_world.js 20 30`, clients in the same process so CPU/lag are pessimistic): 2 maps x 30 players, ~10 kbps outbound per player, loop lag p99 ~53 ms. Not measured: real network, the Render free-tier CPU share, or `input_v1` movement under load. Server-side movement bounds are still Chimecross only, so other maps use client-reported positions.
