# Bellroot private online alpha — hosted prototype

Date: December 7, 2026. **Development branch: main**.

## Security before deploying
- The Node server requires a strong `BELLROOT_ALPHA_SIGNING_KEY` when `NODE_ENV=production`. Missing/short keys stop boot rather than publishing an open room.
- Every `join` in the hosted instance requires a short-lived HMAC-SHA256 signed invitation ticket with the exact room ID, expiry, random nonce and version; altered, wrong-room, expired, missing or already-used tickets are rejected.
- Invite issuance is **offline only**, with `multiplayer/server/issue_invite.js`. There is intentionally no public ticket-issuing API. Invitations are bearer credentials: only share with a named tester, and don't put them into URLs, public logs, screenshots or source code.
- Tickets are single use per live process. If a tester disconnects, issue a fresh invitation; automatic reconnection/session resume is a future milestone.
- Server caps WebSocket connections at 32 globally, joins must complete within 10 seconds, existing per-socket rate/message limits and heartbeat apply. An allowlist of known browser Origins is supported through `BELLROOT_ALLOWED_ORIGINS` (absent Origin is accepted for native clients; signed invitation remains mandatory).
- The training cell is disposable. **No account identity, inventory, XP, quests, currency, loot or production save data** is accepted or awarded. The full game is not server authoritative.

## Hosted structure
- **Vercel** serves static Godot Web content, as before.
- A dedicated **Render Node Web Service** runs `multiplayer/server/index.js`, exposing `GET /health` for liveness and `wss://…/ws` for room networking.
- Use a single Render instance and **free plan for an initial limited invitation smoke**, with auto-deploy off. Free services can sleep and require warm-up; a plan upgrade is a separate cost decision. The hostname is public but **joining a training cell requires a signed ticket**.
- Render environment config: `NODE_ENV=production`, `BELLROOT_ALPHA_SIGNING_KEY` (secret, never commit), `BELLROOT_ALLOWED_ORIGINS=https://bellroot-hd2d.vercel.app`.
- Service root is repo root with build command `cd multiplayer/server && npm ci --omit=dev`, start command `cd multiplayer/server && node index.js`. The repository `render.yaml` is an optional manual blueprint and is not applied automatically.
- Godot 4.7.2 `scripts/online.gd` accepts native `--mp-url=wss://.../ws`, `--mp-room=chimecross`, `--mp-ticket=<issued-token>` and `--mp-auto=1` (after character selection). Native alternative uses `BELLROOT_MULTIPLAYER_URL` and `BELLROOT_MULTIPLAYER_TICKET` environment variables. Normal solo play never starts a network session.

## Operator ticket issuance
On the development Windows machine, keep a 48-byte random secret outside Git (for example under `%LOCALAPPDATA%\Bellroot\private-alpha-signing-key.txt`, user-readable only). Use the same secret stored in Render as `BELLROOT_ALPHA_SIGNING_KEY`. In an authorized local shell:

```powershell
$env:BELLROOT_ALPHA_SIGNING_KEY = Get-Content "$env:LOCALAPPDATA\Bellroot\private-alpha-signing-key.txt" -Raw
node multiplayer/server/issue_invite.js chimecross 3600
Remove-Item Env:BELLROOT_ALPHA_SIGNING_KEY
```

Issue **one different ticket per tester**. Each token expires after one hour by default (configurable between 60 and 86400 seconds). Share the ticket through a private channel; don't save it in browser localStorage or URLs.

## Test and release evidence
- `npm test`: protocol suite including ticket tamper/expiry/wrong room/replay, forced production secret, HTTP and WebSocket tests.
- `tools/qa/run_multiplayer_local.ps1`: localhost-only native Godot handshake, two simultaneous frogs, server ticks and movement, combat, chat. This runs with no signing key for backwards-compatible local smoke only.
- Desktop/Web public session tests require actual WSS endpoint reachability and browser Godot export separately.
- No server persistence, public matchmaking, moderation system, shared full map, real client lag reconciliation, durable account authentication, or multi-instance support. Do **not** describe the hosted test arena as multiplayer Bellroot's entire story/game.
