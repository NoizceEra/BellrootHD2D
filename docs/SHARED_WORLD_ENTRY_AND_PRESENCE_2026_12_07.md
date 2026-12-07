# Bellroot Shared World First: Entry and Presence Foundation
Date: 2026-12-07
State: Public presence server **LIVE** at Render `cbc1f9d`; Vercel production at `42dce07` verified serving new Enter Bellroot UI. Permanent accounts, server-authoritative gameplay, real two-browser play and device QA **not certified**.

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
- [x] Node multiplayer server tests (26/26), including production origin allowlist and signed guest-session tests
- [x] Godot headless 4.7.2 project parse (exit code 0)
- [ ] Browser smoke in current Chrome + local/remote live two-user session
- [x] Render service `bellroot-coop-alpha` deployed commit `903b6fb`, deploy `dep-dcbhh81ksfps73dem55g` LIVE; flag explicitly enabled; origin restriction and capacity validated locally.
- [x] Live two-client WebSocket smoke: both peers shared one world, received movement and disconnect; `LIVE_SHARED_PRESENCE_PASS` on 2026-12-07. A separate unauthorized-Origin handshake returned HTTP 403.
- [x] Vercel production deployment `dpl_DDTWw8n5E7UXkZzdMyvPTSXbiwM7` at `42dce07` READY; live HTTP 200 HTML includes Enter Bellroot, player name, world URL and no private alpha form.
- [x] Later Render `cbc1f9d` (`dep-dcbhn36c6qcc73csk3fg`) LIVE, external two-client guest reconnect test passed with retained ID.
- [ ] Run physical phone/tablet QA; monitor connection failures, client restarts and guest ID collisions
- [ ] Add authentication and database-backed player identity: registration/guest migration, account recovery, anti-impersonation, privacy/retention policies
- [ ] Synchronize world combat, enemies, interactables, inventory, quests, XP, equipment and saves server-side, with region/instance handoff
- [ ] Build persistent scaling, moderation/reporting, presence reconnection, latency/interest management and backend metrics

## Important rollout constraints
Do not announce a fully synchronized MMO or claim online progress is permanent. The landing page explicitly describes shared-world presence as an early layer. Keep old save data untouched. The public presence backend and website entry are live, but **real browser two-client gameplay acceptance is still open**; no registered player identity, durable cloud characters, or synchronized combat/progression is claimed.
