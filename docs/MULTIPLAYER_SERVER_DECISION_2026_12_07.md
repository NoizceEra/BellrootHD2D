# Bellroot Multiplayer Hosting Decision — December 7, 2026

**Implementation update:** Hosting decision enacted: the dedicated Render Free Web Service [bellroot-coop-alpha](https://dashboard.render.com/web/srv-dcbd3fk9v7es738d5e10) is live and invite-gated. See [private alpha implementation](MULTIPLAYER_PRIVATE_ALPHA.md). The initial review's “not deployed” notes below refer to the prior checkpoint and are no longer current.

**Decision:** keep the existing Node.js + `ws` prototype and Godot 4.7.2 `WebSocketPeer` client for an **invite-only training-cell alpha**. Prefer **one Render Web Service** when public hosting is authorized and the blockers below are addressed. Do **not** treat the prototype as synchronized Bellroot gameplay or a public MMO.

**Canonical branch:** `main`, starting from commit `f241847`; no parallel feature branches are needed for this planning/hardening pass.

## Proven local functionality

- Node server `multiplayer/server/index.js` runs HTTP `/health` and WebSocket `/ws` on the port provided by the host, 3000 on development Windows. Local checks bind to `127.0.0.1` via `BELLROOT_BIND`; the Render service still binds to `0.0.0.0` unless explicitly configured otherwise.
- Room identity and simulation state live inside one Node process. Each room supports **up to four concurrent players**. Separate room names are isolated.
- Native Godot clients connect to the same localhost server, receive independently assigned identities, see the other frog character proxy with cosmetic gear, exchange server-owned movement and encounter snapshots, and remove disconnected peers.
- Existing local Godot smoke tests passed for: handshake; paired frog proxies and motion; shared training-cell geometry, bell pulse and authoritative enemy HP; player/enemy attack; room/world chat and shared noticeboard contributions.
- Node's `npm ci` + `npm test` passed **18/18** automated assertions/test cases, including a new heartbeat test. The server now sends periodic WebSocket ping frames and terminates peers that fail to pong. The heartbeat is not authentication, persistence, or a full reconnection mechanism.
- Godot 4.7.2 is already the game and Web export engine. No change is made to offline game saves or world progression.

### Scope clarification

The networked training cell is deliberately separate from original Chimecross and the real world map. Server-authoritative geometry, movement and small encounter combat apply **only to this test cell**, not the full RPG physics, quests, inventory, equipment ownership, skill trees or rewards. Player appearance is cosmetic-only. Restarting the server destroys every room and all ephemeral event state.

## Hosting architecture chosen for the first private alpha

```text
Bellroot Web (Vercel, static Godot .wasm/.pck)
              |
      WSS connection (explicit alpha option, not automatically enabled)
              |
 Render Web Service: one instance, one Node process, /ws + /health
      |  room chimecross: 1–4 authenticated/invited testers
      |  room reedmarsh: 1–4 authenticated/invited testers
      +  ephemeral movement / encounter / chat, no durable rewards
```

Render supports TLS-terminated WebSockets, HTTP health checks, and running Node services with a `PORT` variable. The repository already has a **manual-only** `render.yaml`: root `multiplayer/server`, `npm ci --omit=dev`, `npm start`, `/health`, auto deployment off.

**Do not co-host inside the Vercel static build**; that build serves assets and cannot act as our persistent Node WebSocket simulation. Do not repurpose unrelated existing Render game services. Use a **new, separately named service** after confirming billing, expected testers, access policy, and GitHub integration.

**Private alpha recommendation:** start with Render Free to test basic connectivity only when approved, accepting that the instance spins down after 15 minutes without inbound traffic and a cold connection can take about a minute. For a scheduled multi-person play session, prefer a continuously running paid web-service plan (0.5 CPU/512 MB starter-equivalent, final price checked at activation). A Free prototype is not an uptime guarantee. Render WebSocket connections can drop on deploys or maintenance.

## Real blockers before anyone outside the development machine connects

1. **Private invites & authentication:** currently the server trusts an arbitrary name and room and has **no authenticated player session**, so anyone who discovers the endpoint could join/send chat. Require short-lived, server-verified invite/session tickets and private room authorization before publishing the URL. Origin checks provide defense in depth but do not authenticate native clients.
2. **Client connection experience:** existing F8/F7/F6 developer controls are for native builds. Current Web export has **no configured online endpoint** and intentionally refuses to probe visitors' localhost. Design an explicit Online Training menu, secure URL configuration, connection status, invite entry and clear offline fallback.
3. **Resilience:** server heartbeat added, but Godot client still lacks backoff/reconnect and explicit resume rules; server process restarts lose rooms. Add shutdown/drain notice and reconnection with bounded retries. A reconnect to Render may arrive at a different instance, so remain on exactly one instance for this in-memory alpha.
4. **Operational security:** per-IP/global connection limits, join-ticket throttling, message-specific limits, versioned schema, safe logs, moderation/block/report controls, and private URL handling. Existing basic input checks, 2 KB payload limit, chat sanitation and 50-message/s socket ceiling do not suffice for public service.
5. **Authoritative world gameplay:** replicate a **single existing region** with real server-owned collision, entity IDs, enemy AI, skills, damage and objectives before syncing XP or persistent inventory. Never accept client-reported currency, combat damage, loot, or quest completion.
6. **Persistence:** once rewards exist, add a database, per-account authorization, migrations and transactional/idempotent writes, backups and recovery tests. None is present now.
7. **Capacity and quality:** two actual remote machines, realistic lag/packet loss, real iOS/Android browsers, load/soak tests, metrics/alerts and a rollback drill before inviting a larger community.

## Why not Colyseus immediately?

Colyseus helps with matchmaking, room lifecycle, schema updates and reconnect APIs, but migrating the current Godot client adds a beta GDExtension SDK and Web export compatibility work. It does **not** solve authoritative Bellroot world physics or security. Keep existing `ws` until we can specify and time-box a real shared-world slice; reevaluate Colyseus before multiple server instances or more complex matchmaking.

## Next implementation milestones on main

| Step | Deliverable | Acceptance criterion |
| --- | --- | --- |
| MP-01 (now) | Audit Node + Godot pair, add dead-connection heartbeat, tests and architecture decision | Node tests green, two simultaneous Godot clients see shared state, offline untouched |
| MP-02 | Private-alpha join tickets and origin/room policy, connection & message quotas | Spoofed/uninvited joins fail; four authorized testers in one room; independent rooms stay isolated |
| MP-03 | Player-facing Online Training menu with opt-in WSS, reconnect/backoff and shutdown guidance | Desktop and Web both connect and recover, never expose private invite in logs |
| MP-04 | One shared authored Chimecross area with trusted collision, combat and interactive NPCs | Two players encounter the same real entities and identical server outcomes |
| MP-05 | Account-bound characters, validated rewards/transactions, database backups | Restart/reconnect preserves approved character data; forged client progression rejected |
| MP-06 | Deployment and private remote 2–4 player alpha | Approved Render plan, private invite flows, actual devices, load tests, cost owner, monitored and reversible |
| MP-07 | Multi-room/world scaling decision (Colyseus or bespoke) | Routing and recoverable state proven before adding second instance |

**Deployment status at writing:** not deployed. Render workspace contains other game services but no Bellroot service. Creating a public Web Service—even on a free plan—opens an unauthenticated external endpoint with the current code, so hosting remains gated.

## Local verification

```powershell
cd multiplayer/server
npm ci
npm test
# In a second terminal, run node index.js (localhost:3000).
# In the Bellroot repo:
godot_console --headless --path . --script res://tools/network_smoke.gd
godot_console --headless --path . --script res://tools/network_pair_smoke.gd
godot_console --headless --path . --script res://tools/network_cell_smoke.gd
godot_console --headless --path . --script res://tools/network_combat_smoke.gd
godot_console --headless --path . --script res://tools/network_chat_smoke.gd
```

**Repeatable local check:** `tools/qa/run_multiplayer_local.ps1 -GodotExe <path-to-Godot-4.7.2-console.exe>` starts a localhost-only server, runs the five real Godot networking smokes, then stops the server. Run `npm ci` in the server directory first. The script refuses to interfere with an already-bound port 3000.

Local evidence recorded on a connected Windows computer with Node 24.19.0 and Godot 4.7.2; full internet/browser multiplayer has **not** been established. See [original architecture](MULTIPLAYER_ARCHITECTURE.md) and [launch security checklist](MULTIPLAYER_LAUNCH_CHECKLIST.md).
