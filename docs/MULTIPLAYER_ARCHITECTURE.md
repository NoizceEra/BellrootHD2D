# Bellroot: Multiplayer Networking Foundation (experimental)

This is an isolated networking **prototype**, not online Bellroot gameplay or an MMO launch. It does not change the offline combat, quest system, local weather or save logic.

## Architecture

- **Client:** Godot 4.7.2 GDScript `WebSocketPeer` (`scripts/online.gd`). Offline gameplay is default. Press F8 in-game to connect/disconnect the developer preview. F7 starts/advances a network Chorus encounter; F6 sends a network attack against the nearest server echo. The URL defaults to `ws://127.0.0.1:3000/ws`; override with `BELLROOT_MULTIPLAYER_URL` or `--mp-url=wss://...` after Godot's `--` argument separator. Online figures are **non-colliding preview markers**; local player position, damage, progression and inventory are *not* replicated.
- **Server:** Node.js + `ws` (`multiplayer/server`), HTTP health endpoint at `/health`, WebSocket at `/ws`. In-memory room registry; up to 4 clients per room, 100-ms authoritative simulation loop. A movement input is a *direction*, never client-provided position. A separate server encounter tracks echo HP, attack cooldown/distance and permitted wave advance.
- **Hosting:** `render.yaml` configures one Render Node web service with automatic deployment disabled. It is source code only; no service has been created. Deploy only after a security and cost review.

## V1 protocol (JSON messages)

Client:
- `{"type":"join","room":"chimecross","name":"Bellkeeper","class_id":"bellstaff"}`
- `{"type":"input","seq":1,"dx":1.0,"dz":0.0}`
- `{"type":"action","name":"start"}` or `{"type":"action","name":"next"}`
- `{"type":"attack","target_id":"<server-created-enemy-id>"}`

Server:
- `{"type":"welcome","id":"<generated>","room":"chimecross","tick_ms":100}`
- `{"type":"snapshot","players":[{"id":"...","x":0,"z":0,"name":"Bellkeeper","class_id":"bellstaff"}],"event":{"status":"idle","phase":-1,"enemies":[]}}`
- `{"type":"event","name":"wave","phase":0}`, `{"type":"event","name":"wave_clear","phase":0}`, or `{"type":"event","name":"complete","phase":2}`
- `{"type":"error","code":"invalid_input"}` (and other bounded error codes)

A room starts with no encounter. Only the server can create enemy IDs, modify enemy HP, determine whether all enemies are defeated, advance a wave or mark completion. A completed room may start again. The server prototype does **not** award actual Bellroot inventory or XP or persist character state.

## Local test

1. Install Node.js 20+, then `cd multiplayer/server && npm install && npm test`.
2. Run `npm start`. Verify `http://127.0.0.1:3000/health`.
3. Launch two copies of the Godot game, choose characters, then press **F8** on both. Remote players appear as colored markers. Press **F7** to start/advance and **F6** to attack a network echo when in server range.
4. Disconnect one player; verify the marker disappears. Restart the server and confirm offline play still works with F8 disabled.
5. Run the existing Godot `-- --selftest` suite; no networking should start by default.

## Limitations before real multiplayer

This is a single-process, in-memory prototype. No authentication, account binding, authoritative Bellroot map collision, latency compensation, interpolation, enemy navigation/AI, world progression, real damage, network-safe inventory/economy, reconnection tokens, persistent player state, moderation, load testing or durable room state. Trust only server results, and do not expose this as a public production game yet. Basic message length, join validation and request throttling are *not substitutes* for security hardening.

Render WebSockets are supported, but independent instances do **not** automatically share memory or give sticky routing. For a larger deployment, plan sticky session routing/room matchmaking, persistence, health monitoring, rate limits, instrumentation, abuse controls and a managed database. Hosting costs and plan choice are unspecified until deployment review.

**Colyseus:** a framework for server-authoritative rooms and replication, distinct from hosting. Its current Godot SDK can be evaluated later for room matchmaking and reconnection. This raw-WebSocket vertical slice deliberately avoids requiring a native SDK or migrating the existing Godot player/controller yet. A production architecture can use Colyseus hosted on Render or another Node-compatible provider.

## Acceptance criteria

- Two independent Godot clients connect and see each other in the same room.
- Another room remains isolated.
- Server bounds movement and rejects client-supplied coordinates and malformed inputs.
- Combat phases cannot advance before enemy HP reaches zero.
- Disconnect cleanup and room capacity enforcement work.
- No network connection occurs during regular single-player startup or Godot selftests.
- No claim of multiplayer persistence or server-hosted inventory until implemented and verified.
