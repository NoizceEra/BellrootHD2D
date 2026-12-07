# Bellroot Shared World: Practical Scale-Up Architecture

Date: 2026-12-07. **Working design; not an announcement of shipped multiplayer gameplay.**
Evidence: [[SHARED_WORLD_ROADMAP]], [SW01 checkpoint](SHARED_WORLD_ENTRY_AND_PRESENCE_2026_12_07.md).
Source baseline: Git `main`. Hosting: browser on Vercel, presence gateway on Render.
The existing app is a Godot browser game with local-save authority, not a secure account MMO.

## Verified workflow and deployment
- Vercel **does** watch GitHub `main`: commit `42dce07` produced production deployment `dpl_DDTWw8n5E7UXkZzdMyvPTSXbiwM7` and became READY.
- Public `https://www.bellroot.fun/` returned the new **Enter Bellroot** screen with no private-alpha form (HTTP 200) on 2026-12-07.
- Render multiplayer service `bellroot-coop-alpha` has **autoDeploy=off**: Git pushes alone do **not** roll out backend changes. Publish backend changes with an explicitly verified Render deploy and compatible browser version. The `/world` route is LIVE and has passed a remote two-peer presence smoke and 403 cross-origin test.

## Solution: grow one shared world in backward-compatible layers
### Layer A — Entrance + resumable pseudonymous guests (SW01 / SW02 precursor)
One entry; guest nickname and world presence. Temporary HMAC-signed continuity tokens keep the same **visual player ID** across reconnects and Render restarts while a configured signing secret remains constant. The token is client-stored as a local user file, transmitted only over WSS and never broadcast to peers. Lifetime 24 hours, no passwords or cloud data. This is not an account; someone who obtains a guest token can impersonate that temporary identity. Full account signup should not inherit client-provided XP or items.
**Implemented and live in backend:** `guest_identity.js`, `world_presence.js`, `world_presence.gd`. Backoff reconnect attempts max 3. Render deploy `cbc1f9d` LIVE; remote WSS disconnect/reconnect preserved the same guest ID. Real browser-game reconnection and restart acceptance are still open.

### Layer B — Verified account + characters (SW02)
Choose a managed authentication provider offering passkey or OAuth/OIDC, recovery, MFA options and session revocation; never build bespoke password storage. The server verifies issuer, audience, expiry, nonce and signature before deriving an internal account UUID; no browser-supplied account IDs are trusted. Use short-lived access and rotation-capable refresh sessions; force HTTPS/WSS.
Guest-to-account conversion requires explicit consent, ownership of guest session, and verified server-history; guest visuals alone confer no XP/wealth. Add privacy and deletion workflows before registering real users.
A reviewed PostgreSQL schema proposal is in `multiplayer/server/schema/001_world_foundation.sql`. **It is NOT applied to a database.**

### Layer C — Authoritative world simulation (SW03–SW04)
The Godot client submits **movement inputs** and action intents, not coordinates, HP, loot or quest completions. A deterministic 10–20 Hz zone simulation validates speed, collision, cooldown, proximity, line-of-sight and entity ownership; server emits versioned snapshots, ACKs and interest-filtered updates. Network clients interpolate between snapshots and predict their own movement with correction. Never accept client-reported item rewards.
Start with Chimecross as one controlled region; add Cloudgrove as a region transition after a dual-client test. Zone sharding and transfer will come only once this succeeds.

### Layer D — Durable server-owned state (SW05)
Use PostgreSQL with ACID transactions, separate least-privilege runtime and migrator roles, encrypted backups and restore drills. The migration proposal covers player account/character, inventory, quests, world objects and mutation receipts. Every reward mutation has a server-issued idempotency key and optimistic revision; use `SELECT ... FOR UPDATE` or equivalent. Rejected/duplicate events never change stored state. Game items and abilities are resolved from server-maintained definitions.
Do not naively import mutable legacy JSON or let user-edited local saves mint online assets. Plan an explicit migration with conservative defaults and user consent.

### Layer E — Social, safety and operations (SW06–SW08)
Nearby/world chat with moderation, mute/block/report and logging/retention boundaries; parties with server-known membership, no client-forged invitations; community events. Add connection/session metrics, 95th percentile RTT, server tick lag, memory/CPU, save transaction failures, player concurrency, and incident rollback logs before scale. Rate-limit by multiple dimensions; origin allowlisting alone is not authentication. Load-test concurrent users and real mobile browsers. Restrict network activity based on visible region (AOI).

## Deployment sequence
1. **Build**: Node focused/full tests, Godot 4.7.2 parser, desktop Web export, basic client browser smoke.
2. **Push**: Git source to `main`; observe exact Vercel deployment SHA and state, then GET `www.bellroot.fun/` to confirm expected HTML.
3. **Deploy backend** only when protocol is backward compatible, check Render commit and health and 2-client external WSS smoke. Keep old /ws training-room regression working.
4. **QA**: two browsers on distinct devices, first-join and resume, disconnected service fallback, no duplicated player names/IDs, player join/leave/movement, regional snapshots.
5. **Archive**: update change journal, milestones SW02–SW08, artifact hashes, production SHA, and verified backup.
6. **Rollback**: turn off public feature flag if exploit/instability, roll Render to prior known stable deploy, retain user saves and recover via Git history. Never disable client-side save without a verified server migration.

## Hard launch gates
- No claiming player accounts until signup, recovery and authorization work end-to-end.
- No claiming persistent shared game until server-owned XP/items/quests survive process restarts with tests.
- No claiming 24/7 production operations without deployment monitoring and support responsibilities.
- No silent player-save migration or exposing tokens in URLs, chat, dashboards or source.
