# Bellroot private online alpha — hosted prototype

Date: December 7, 2026. **Development branch: main**.

## Security before deploying
- The Node server requires a strong `BELLROOT_ALPHA_SIGNING_KEY` when `NODE_ENV=production`. Missing/short keys stop boot rather than publishing an open room.
- Every `join` in the hosted instance requires a short-lived HMAC-SHA256 signed invitation ticket with the exact room ID, expiry, random nonce and version; altered, wrong-room, expired, missing or already-used tickets are rejected.
- Invite issuance is **offline only**, with `multiplayer/server/issue_invite.js`. There is intentionally no public ticket-issuing API. Invitations are bearer credentials: only share with a named tester, and don't put them into URLs, public logs, screenshots or source code.
- Tickets are single use per live process. If a tester disconnects, issue a fresh invitation; automatic reconnection/session resume is a future milestone. The Godot client allows a longer 90-second initial secure connection window because free Render services may take time to wake.
- Server caps WebSocket connections at 32 globally, joins must complete within 10 seconds, existing per-socket rate/message limits and heartbeat apply. An allowlist of known browser Origins is supported through `BELLROOT_ALLOWED_ORIGINS` (absent Origin is accepted for native clients; signed invitation remains mandatory).
- The training cell is disposable. **No account identity, inventory, XP, quests, currency, loot or production save data** is accepted or awarded. The full game is not server authoritative.

## Hosted structure
- **Vercel** serves static Godot Web content, as before.
- A dedicated **Render Node Web Service** runs `multiplayer/server/index.js`, exposing `GET /health` for liveness and `wss://…/ws` for room networking.
- **Created and verified December 7, 2026:** [Bellroot Co-op Alpha](https://dashboard.render.com/web/srv-dcbd3fk9v7es738d5e10), service `srv-dcbd3fk9v7es738d5e10`, public health origin `https://bellroot-coop-alpha.onrender.com`, WSS `wss://bellroot-coop-alpha.onrender.com/ws`, region Oregon, plan **Free**, instance count 1, autoDeploy **off**. Initial deploy `dep-dcbd3fs9v7es738d5f1g` of commit `a86d299` is **live**. The server hostname is public, but **joining a training cell requires a signed ticket**. Free services can sleep and require warm-up; upgrade only after budget approval.
- Render environment config: `NODE_ENV=production`, `BELLROOT_ALPHA_SIGNING_KEY` (secret, never commit), live `BELLROOT_ALLOWED_ORIGINS=https://www.bellroot.fun,https://bellroot.fun,https://bellroot-hd2d.vercel.app` (deployed 2026-12-07). See [DNS/SSL and branded WebSocket routing](DOMAIN_ROUTING_2026_12_07.md).
- Service root is repo root with build command `cd multiplayer/server && npm ci --omit=dev`, start command `cd multiplayer/server && node index.js`. The repository `render.yaml` is an optional manual blueprint and is not applied automatically.
- Godot 4.7.2 `scripts/online.gd` accepts native `--mp-url=wss://bellroot-coop-alpha.onrender.com/ws`, `--mp-room=chimecross`, `--mp-ticket=<issued-token>` and `--mp-auto=1` (after character selection). Native alternative uses `BELLROOT_MULTIPLAYER_URL` and `BELLROOT_MULTIPLAYER_TICKET` environment variables. Normal solo play never starts a network session.
- `web/playtest.html` adds a collapsed **Join private co-op alpha** panel below the normal Play button. A tester pastes a single-use invite and room name, clicks **Play co-op alpha**, then selects a class to join the hosted training arena. The ticket is not placed in URL or localStorage, and the input field is cleared on launch.

## Invited tester walkthrough

1. Open the **production Bellroot Web homepage** (`https://www.bellroot.fun`) **after its registrar DNS/TLS and updated Vercel deployment are verified**. While that configuration is incomplete, use the legacy verified `https://bellroot-hd2d.vercel.app` site only if the necessary co-op entry screen has deployed there. Normal **Play Bellroot** remains solo.
2. Expand **Join private co-op alpha**, paste a private invitation ticket, keep the assigned room (usually `chimecross`), and choose **Play co-op alpha**. A valid invite can be used **once**. The room name and ticket must match.
3. Start a **New Journey** or **Continue** an existing local save and choose your calling. The game starts an opt-in secure connection into a **separate training arena**—the local character save is not uploaded or synchronized.
4. An invited second player joins the **same room** with **a different ticket**. Players should see each other's frog sprite proxies and share movement, enemy encounter state, and chat. Developer shortcuts currently include **F8** disconnect, **F9** chat, **F7** start/advance wave, **F6** attack, and **F4** Bell Pulse. Some keyboard shortcuts require a desktop keyboard; mobile controls are not fully certified for this alpha.
5. If Render Free is asleep, allow for a delayed connection. If the invitation is used/expired or the service restarts, obtain a new ticket. Report unexpected disconnects and browser type to the developer. **No persistent rewards or multiplayer inventory exist yet.**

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
- **Internet smoke passed:** `multiplayer/server/test/remote_alpha_check.js` connected two distinct signed WebSocket peers with the approved production browser Origin over Render WSS and confirmed shared snapshots, movement replication, denial of an invalid ticket, **rejection of a disallowed browser Origin**, and departure cleanup. Another Godot 4.7.2 client connected to the same deployed endpoint using `tools/network_private_alpha_smoke.gd` and a private invite (no credentials printed). Tests are private/ephemeral, not actual user accounts or full multiplayer RPG.
- Browser homepage entry (desktop and phone) passed a stubbed-game-engine test validating the exact co-op argument sequence, ticket clearing, input validation and untouched solo flow. **Actual WebGL-to-Render signed co-op after selecting a class still requires browser verification on the newly exported Vercel deployment.**
- No server persistence, public matchmaking, moderation system, shared full map, real client lag reconciliation, durable account authentication, or multi-instance support. Do **not** describe the hosted test arena as multiplayer Bellroot's entire story/game.

## December 7 hardening addendum
Seat resume, graceful drain, delta snapshots and an authenticated `/metrics` route are described in [MULTIPLAYER_OPS_HARDENING_2026_12_07.md](MULTIPLAYER_OPS_HARDENING_2026_12_07.md). The "single use per live process" invite rule above still holds; a dropped client now re-attaches with a resume token instead of a second invite while its seat is held (about 20 s).
