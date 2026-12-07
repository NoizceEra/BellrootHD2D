# Bellroot Shared World First: Entry and Presence Foundation
Date: 2026-12-07
State: Source and Render **presence backend LIVE** (commit `903b6fb`); revised website is **NOT YET DEPLOYED** due Vercel daily deployment limit. Full MMO/account/device QA **not certified**.

## Product decision
The game is designed as a shared world rather than a solo game with a private co-op button. Browser entry uses one **Enter Bellroot** CTA and optional local adventurer display name. The old visitor-facing invitation/password/room form has been removed. The name is a **guest label, not a secure account or login**.

## Actual implementation
- `web/playtest.html`: one entry path, validates 2–20-character guest name and stores it locally; sends `--world-url` and `--world-name` to Godot.
- `scripts/world_presence.gd`: when a player chooses their calling, the main game asynchronously joins the `/world` presence route, sends position, renders remote adventurer avatars at their **actual world coordinates**, and displays a clear offline fallback when unavailable.
- `scripts/game.gd`: starts presence in the original world scene after character selection. Developer training arena remains isolated behind F8 and is no longer a public landing option.
- `multiplayer/server/world_presence.js`: separate public-world WebSocket route for bounded, rate-limited guest presence (maximum 24 connections). Names and classes are validated, the origin allowlist is enforced, connection cap and movement bounds are checked. No account secrets, arbitrary filenames or trusted loot/XP accepted. The prior private training-room /ws service remains preserved.
- `BELLROOT_PUBLIC_WORLD_ENABLED=true` is required to enable public presence. It defaults **off** until the service is explicitly deployed and verified; the website can still launch the local game if the service is unavailable.

## What is NOT yet multiplayer
The local main world is not server-authoritative. Quests, enemies, combat, equipment ownership, XP, inventories, local saves and economic state are still independent per client. The presence server only syncs position / identity / cosmetic class selection in a shared scene. There is **no registered player account, password recovery, cloud save or authenticated inventory ownership**.

## Release gates
- [x] World presence integration in Godot main scene
- [x] One browser entry and guest-name onboarding (source code)
- [x] Enabled/disabled WebSocket route tests; two clients can join/move/leave
- [x] Node multiplayer server tests (24/24), including production origin allowlist protection
- [x] Godot headless 4.7.2 project parse (exit code 0)
- [ ] Browser smoke in current Chrome + local/remote live two-user session
- [x] Render service `bellroot-coop-alpha` deployed commit `903b6fb`, deploy `dep-dcbhh81ksfps73dem55g` LIVE; flag explicitly enabled; origin restriction and capacity validated locally.
- [x] Live two-client WebSocket smoke: both peers shared one world, received movement and disconnect; `LIVE_SHARED_PRESENCE_PASS` on 2026-12-07. A separate unauthorized-Origin handshake returned HTTP 403.
- [ ] Deploy updated website to Vercel and verify deployed Git SHA: Vercel API returned `402 api-deployments-free-per-day` (daily free deployment allowance exceeded).
- [ ] Run physical phone/tablet QA; monitor connection failures, client restarts and guest ID collisions
- [ ] Add authentication and database-backed player identity: registration/guest migration, account recovery, anti-impersonation, privacy/retention policies
- [ ] Synchronize world combat, enemies, interactables, inventory, quests, XP, equipment and saves server-side, with region/instance handoff
- [ ] Build persistent scaling, moderation/reporting, presence reconnection, latency/interest management and backend metrics

## Important rollout constraints
Do not announce a fully synchronized MMO or claim online progress is permanent. The landing page explicitly describes shared-world presence as an early layer. Keep old save data untouched. The public presence backend is live, but the **website is not yet running the compatible client release**, so do not claim public browser multiplayer acceptance before Vercel deploy and a real two-browser test.
