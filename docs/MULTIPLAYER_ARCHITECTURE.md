# Bellroot multiplayer networking foundation (experimental)

**Hosted alpha update — December 7, 2026:** An invitation-gated isolated training-room service is deployed on Render at `wss://bellroot-coop-alpha.onrender.com/ws`. Consult [private alpha operation and boundaries](MULTIPLAYER_PRIVATE_ALPHA.md). Older text below documenting that the historical foundation branch was not publicly deployed is contextual, not the current hosting status; **full Bellroot world multiplayer remains unimplemented**.

**December 7, 2026 verified checkpoint:** [Server hosting decision and repeatable local two-client evidence](MULTIPLAYER_SERVER_DECISION_2026_12_07.md). The server has a transport-level ping/pong heartbeat to remove silent peers; **18 Node tests** and local native Godot paired-client tests pass. The authoritative scene remains an isolated training cell, and no public Bellroot service has been deployed.

## Status and nonproduction boundary

This branch contains an isolated networking **prototype**, not online Bellroot gameplay, a multiplayer vertical slice, or MMO infrastructure. Offline play remains the product behavior and networking is opt-in with F8.

The strongest accurate claim is: two native Godot clients can join an in-memory Node room, display Bellroot frog sprites, and exchange server-fed movement snapshots. The prototype does **not** replicate Bellroot's actual game simulation.

In particular:

- Remote players and Chorus enemies are non-colliding Bellroot pixel-sprite proxies (frog class sheets and existing enemy sheets). They are not replicated `Player`, `Unit`, or `Enemy` game objects.
- The server advances points inside a square abstract arena. It does not run Bellroot map geometry, collision, navigation, physics, dodge, skills, status effects, weather, or enemy AI.
- The prototype server owns temporary player HP, encounter enemy HP, pursuit, class-specific basic attack damage/range/cooldowns, death and respawn. This is isolated arena combat, not Bellroot's full gameplay combat/ability/weather formulas.
- Levels, callings/builds, equipment, Chorlings, quests, story flags, inventory, currency, loot, XP, saves, and world progression remain local and untrusted. The server neither reads nor awards them.
- A successful room or encounter has no durable game consequence. Restarting or redeploying the process destroys every room.

Do not expose this service as a public game, connect production saves/economy to it, describe it as replicated game physics or progression, or use its health response as evidence of multiplayer readiness.

## Implemented architecture

### Client

Godot 4.7.2 GDScript uses `WebSocketPeer` in `scripts/online.gd`.

- F8 connects or disconnects the developer preview.
- F7 requests encounter start/advance.
- F6 attacks the nearest server echo.
- The URL defaults to `ws://127.0.0.1:3000/ws` and can be overridden with `BELLROOT_MULTIPLAYER_URL` or with `--mp-url=wss://...` after Godot's `--` separator.
- The client polls the socket, sends normalized input direction every 100 ms, and renders/interpolates Bellroot class sprites from server snapshots. While connected, the local offline character is hidden and its solo simulation is frozen; the server-driven avatar remains a visual proxy, not a reconciled CharacterBody3D.
- Normal single-player startup and `--selftest` do not open a network connection.

### Server

`multiplayer/server/index.js` is a single Node.js process using `ws`.

- `GET /health` returns process liveness. `WS /ws` carries the prototype protocol.
- Rooms and players are process-local `Map` objects, capped at four connected players per room.
- A 100 ms loop integrates normalized direction at a fixed speed and clamps the result to `[-30, 30]` on each axis.
- The server creates enemy IDs and owns ephemeral player/enemy HP, AI pursuit, attack cooldown/range, defeat/respawn, wave state, and completion.
- The implementation bounds WebSocket payloads to 2 KiB, disables per-message compression, validates join fields, rejects stale/invalid movement sequence numbers, and closes a connection after more than 50 received messages in one one-second window.

Calling this loop "authoritative" applies only to the prototype's abstract positions, basic combat and encounter counters. It does not make the existing Bellroot simulation server-authoritative.

### V1 JSON protocol

Client messages:

```json
{"type":"join","room":"chimecross","name":"Bellkeeper","class_id":"bellstaff"}
{"type":"input","seq":1,"dx":1.0,"dz":0.0}
{"type":"action","name":"start"}
{"type":"action","name":"next"}
{"type":"attack","target_id":"<server-created-enemy-id>"}
```

Server messages:

```json
{"type":"welcome","id":"<generated>","room":"chimecross","tick_ms":100}
{"type":"snapshot","players":[{"id":"...","x":0,"z":0,"name":"Bellkeeper","class_id":"bellstaff"}],"event":{"status":"idle","phase":-1,"enemies":[]}}
{"type":"event","name":"wave","phase":0}
{"type":"event","name":"wave_clear","phase":0}
{"type":"event","name":"complete","phase":2}
{"type":"error","code":"invalid_input"}
```

This is an unversioned, JSON-only prototype contract. There is no negotiated protocol version, acknowledgement/reconciliation stream, resume token, clock synchronization, or compatibility policy.

## Trust boundaries and threat model

Assume every client, room/name/class value, message, sequence number, target ID, timing claim, and reconnect is hostile. TLS terminates outside the Node process when hosted. The public health endpoint and WebSocket upgrade are unauthenticated.

| Threat | Current mitigation | Production gap / required control |
|---|---|---|
| Client sends position, speed, impossible direction, stale input, or fake enemy ID | Server ignores client coordinates, normalizes direction, bounds the arena, requires increasing safe-integer sequences, and resolves server-created enemy IDs | Run the real movement/collision/combat simulation on the server; define input cadence, acknowledgement, reconciliation, lag policy, and cheat telemetry |
| Message flood or oversized/compression bomb | 2 KiB `maxPayload`, compression off, coarse 50-message/s connection close | Add edge/IP and account quotas, burst/token-bucket limits per message class, connection caps, metrics, alerts, and load/soak tests. A reconnect currently resets the counter |
| Unauthorized room access or impersonation | Room/name/class syntax validation only | Authenticated account/session tokens, authorization, invite/privacy policy, unique display identity, bans, and token expiry/revocation. Room names are not secrets |
| Cross-site or unapproved client connections | None; WebSocket Origin is not checked | Explicit Origin/host policy where applicable, signed short-lived join tickets, and environment-specific endpoint allowlists. Origin checks alone do not authenticate native clients |
| Malformed or semantically unknown input | JSON parse guard and selected field validation | A schema for every message, reject unknown message types/fields consistently, protocol versioning, structured audit counters, and fuzz/property tests |
| Slow, dead, or half-open peers | Socket library defaults only | Ping/pong liveness, idle timeouts, graceful shutdown notification, exponential-backoff reconnect with jitter, and bounded resume semantics |
| Process crash, deploy, or instance replacement | Offline game remains usable | Durable/shared room or session strategy, recovery rules, observability, incident response, and explicit data-loss semantics |
| Multiple service instances split one room | None; state is in one process and Render can route connections to different instances | Keep the prototype at exactly one instance. Before horizontal scale, add shared matchmaking/room ownership and a routing design; never assume reconnect reaches the old instance |
| Progression/economy forgery or replay | Prototype does not award progression | Server-owned inventory, rewards, quest transitions and idempotency keys; transactional persistence; replay protection; audit log; migration and rollback plan |
| Dependency or deploy-chain compromise | Lockfile plus `npm ci --omit=dev`; auto-deploy disabled | CI dependency/license/vulnerability review, supported Node pin/range policy, artifact provenance, protected branch/manual approval, secret rotation, and rollback drill |
| Privacy/moderation abuse | Names are restricted to 20 simple characters | Data classification/retention policy, reporting/blocking/moderation, safe logs, deletion process, terms/privacy review, and never log credentials/tokens |

The health response currently includes a room count. It is acceptable for a private prototype but is unnecessary public operational metadata; remove or protect it before a public launch. Health proves only that one process can answer HTTP, not that matchmaking, storage, or a room simulation is healthy.

## Render blueprint review

`render.yaml` is a syntactically plausible manual-deployment blueprint for one Node web service:

- `rootDir: multiplayer/server` scopes build/start commands to the server package.
- `npm ci --omit=dev` uses the committed lockfile and installs production dependencies only.
- `npm start` listens on `0.0.0.0` and uses Render's `PORT` environment variable.
- `/health` is suitable as a process-liveness check.
- `autoDeployTrigger: off` prevents pushes from automatically deploying the linked service.

These properties do **not** make deployment approved or production-ready. The blueprint intentionally omits a plan, region, branch, instance count, domains, secrets, previews, and persistent/shared data. Render will choose defaults or retain existing service settings, so the operator must review the generated plan and cost before creating anything. Blueprint creation itself can create a billable public resource; it is not a dry run.

Keep the prototype at one service instance. Render WebSocket connections can be interrupted during deploys/platform maintenance, and reconnects are not guaranteed to reach the same instance. The current client has no automatic reconnect and the server has no application ping/pong policy or deploy drain message. Public clients must use `wss://`; `ws://` is only acceptable on local trusted development.

Before any deployment, validate the Blueprint with Render's current schema/CLI, pin the intended branch and region, select and approve a plan, decide whether the default public subdomain is acceptable, and satisfy every blocking item in `docs/MULTIPLAYER_LAUNCH_CHECKLIST.md`. No deployment has been performed by this review.

## Colyseus migration tradeoff

Colyseus is a Node multiplayer framework, not a host and not a substitute for Bellroot server simulation. It can provide room lifecycle, matchmaking APIs, reconnection primitives, typed/schema-based state synchronization, and framework conventions. Bellroot would still need to port its actual collision, combat, AI, progression, persistence, authorization, abuse controls, and operational design to trusted server code.

| Decision area | Keep raw `ws` briefly | Migrate to Colyseus |
|---|---|---|
| Best fit | Small disposable protocol spike and dependency-light Godot experiment | Multiple durable room types, matchmaking/reconnect workflows, schema replication, and a team willing to adopt the framework model |
| Cost now | Existing code stays small and transparent | Rewrite server room/message lifecycle, replace/adapt Godot client transport/state handling, change tests and deployment assumptions |
| Long-term burden | Bellroot owns protocol evolution, matchmaking, reconnection, serialization, discovery, and room lifecycle | Bellroot owns framework upgrades, SDK compatibility, schema design, hosting/operations, and all game-specific authority |
| Godot risk | Built-in `WebSocketPeer` works across current targets | The official Godot GDExtension SDK is documented as beta/under active development with possible breaking changes; exported Web builds require extension support |
| Security | Easy to audit because it is tiny, but every feature is bespoke | Useful structure, but no automatic authentication, authorization, rate limiting, cheat prevention, moderation, or secure economy |

Recommendation: do not migrate this sprite-proxy prototype merely to make it look more production-like. First define the authoritative gameplay slice and persistence/auth boundary. Then run a time-boxed Colyseus spike on a separate branch with these exit gates:

1. Godot 4.7.2 desktop and Web exports connect using a pinned SDK release and license review.
2. Two rooms isolate state; disconnect/reconnect behavior is deterministic and tested through a server restart.
3. The same movement/encounter abuse tests pass, plus protocol/schema compatibility tests.
4. Headless CI can build and test the native extension on every shipping platform.
5. A measured comparison records implementation size, bandwidth, CPU/memory, upgrade surface, and operational complexity.

Choose Colyseus only if those results reduce total delivery risk. A migration changes room/replication plumbing; it does not upgrade proxy movement into replicated Bellroot physics or character progression.

## Production architecture gates

A real multiplayer milestone needs, at minimum:

1. A narrowly defined server-authoritative gameplay slice and deterministic/shared simulation boundaries.
2. Authentication, account-to-character authorization, signed short-lived sessions, and moderation policy.
3. Server-owned map collision, combat, AI, rewards, inventory and progression for anything with durable value.
4. Durable persistence with idempotent writes, migrations, backup/restore, audit records, and rollback.
5. Matchmaking/room ownership and reconnect design that works across instance replacement and scale.
6. Versioned schemas, compatibility/upgrade policy, metrics, structured safe logs, traces, alerts, and runbooks.
7. Load, soak, fuzz, adversarial, packet-loss/latency, restart, deploy-drain, and recovery testing.
8. Security/privacy review and explicit hosting/cost approval.

Until all applicable gates are met, label every build and endpoint **private experimental prototype; no persistent rewards or production saves**.

## Verification contract

The exact local commands, manual two-client checks, Blueprint review gates, and launch blockers are in `docs/MULTIPLAYER_LAUNCH_CHECKLIST.md`. Passing the npm suite proves the small Node protocol behaviors under test. Passing the Godot selftest proves offline regressions were not detected. Passing the headless handshake proves one Godot client can join and receive state. None of these proves Internet security, production scale, replicated Bellroot gameplay, or durable progression.
