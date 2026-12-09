# Post-M35 performance and architecture checkpoint

Status: source optimization wave; production rollout remains gated. Baseline checkpoint is 8897aeefe2c1678b1edfef73302e23eb7489490c (December 8, 2026 Mountain time). The pre-change Obsidian note and verified archives are in the existing Bellroot-Backups snapshot 2026-12-09_025342_UTC. This is not a production player-data backup.

## Observed production conditions
- At audit, Vercel production /release.json showed M33 b335257291506bcfc04f8f476b89a72646eb11d6. Vercel deployment listing had no newer deployment record. Render remained on M31 298287e7a03c86a939edf91d291cb50415152ec6, auto-deploy disabled. M35 network changes were therefore not serving players.
- Render free instance CPU limit 0.15 vCPU, memory limit 512 MiB. Five-minute aggregate CPU samples ranged approximately 0.0034-0.0056 vCPU and memory 35-138 MB; no sustained saturation in sampled intervals. Multiple instance IDs and sparse activity observed. These data do not establish the latency of individual player sessions.
- Free Render cold starts can take about a minute after 15 minutes of no inbound HTTP or WebSocket messages. Official reference: https://render.com/docs/free
- M35 exported raw pack 79.25 MB and WASM 39.51 MB. Network transfer size may differ due to compression/caching. Do not remove art merely because its static references are indirect.
- Baseline worktree had 1,609 dirty/untracked entries, mostly generated Godot import metadata (1,573 imports, 27 UID files, 9 other). Preserve unrelated work. Do not mass stage, reset, or delete those files.

## Implemented targeted improvements
- Client movement sync in world_motion_sync.gd: direction-change sends bounded by 125 ms, 180 ms moving refresh, 500 ms idle refresh; 32-entry input history and input-ack timing. Reconcile against recorded positions instead of repeatedly dragging toward old acknowledgements. Shared authoritative displacement respects the server's current 4-unit/s ceiling; solo sprint/dodge/talent movement unchanged. Acknowledgement timing includes simulation/scheduling delay; it is not raw network ping.
- Shared client UI refresh at 10 Hz; connection pill shows acknowledgement latency and FPS; network dispatch has a 3 ms soft per-frame budget and packet-count bound (one expensive packet can exceed time budget).
- Remote avatar renderer shares static atlas frames, caches up to 640 remote composed frames separately from the local hero, allows one cold composition per process frame, uses fallback until ready, skips unchanged texture/health writes and remote avatar web shadows. Local art and owned equipment are unchanged.
- Server collision static geometry validated once; no per-substep validation allocations for trusted map rectangles. AI chooses same highest-threat contributor without array filtering/sorting or idle-party vitals reads. Transport uses static ephemeral-type set.
- Launcher offers Automatic or Performance graphics; mobile browser recognition uses existing Lite profile; authentication and game initialization run concurrently. Cached Lite detection. Web build supports BELLROOT_WORLD_URL, validates secure public endpoint, records endpoint and sizes in release manifest; backend health accepts provider Git SHA from Render or Railway. Default endpoint remains existing Render.
- Cloud save wire mismatch corrected: authenticated selected characters may send a bounded 640 KiB save envelope consistent with repository 200k-character limit; ordinary messages retain 9,216-byte cap, large packets rate-limited. Older server compatibility avoids sending oversized checkpoints; local save retained. Actual 100 KB socket round-trip plus guest/ordinary-message rejection passed. No DB schema change.

## Architecture ownership map
| Boundary | Primary source | Owner / invariant |
|---|---|---|
| Solo game and campaign | game.gd, player.gd, skills.gd, hud.gd, save_store.gd | Godot owns offline story, local controls and checkpoints; keep compatibility |
| Shared client | world_presence.gd, world_motion_sync.gd, online_visual.gd, world_*_ui.gd | Transport, prediction, render only; no authority over verified rewards |
| World server | world_presence.js, world_transport.js, world_movement.js | Session, instances, AOI, bounded messages and authoritative coordinates |
| Encounters | world_encounter.js, world_enemy_ai.js, world_combat_*.js, world_living.js, world_dungeons.js | Server timing, movement, rewards, private room membership |
| Durable authority | world_repository.js, world_progression.js, world_economy_repository.js, world_social_repository.js, schema/ | Account/character ownership, transaction receipts, gear, social; never trust client cloud-save economic claims |
| Presentation | online_visual.gd, look.gd, world_living_view.gd, art/ | Bounded caches, stable visual identity, no gameplay authority |
| Build/release | tools/build_web.py, web/, export_presets.cfg, release audit, M35 runbook | Exact source/build identity; production promotion only after recovery and matching tests |

## Prioritized remaining audit
1. Production recovery + exact frontend/server deployment. Do not equate Git push with deployment. Preserve rollback IDs; perform authenticated hosted smoke and RLS verification before activating migrations.
2. Capture real player reports with device/browser, FPS, sync ms, region, online/offline, time and duration; distinguish startup from rendering from simulation/network. No tokens, IP addresses or private save contents in reports.
3. Native/GPU browser performance traces across dense scenes and physical phones; package inventory with dependency-safe asset exclusions and optional regional loading. No claimed FPS improvement without measured comparison.
4. World presence is still a large orchestrator; extract cohesive session/movement/persistence modules incrementally with protocol regression, not wholesale rewrite. Shared and solo abilities remain separate; future server-authoritative sprint/dash/skill effects require a dedicated contract.
5. Reconcile outstanding M32/M33 schema activation and production recovery; moderate public launch with incident response and durable moderation evidence. Database pool query latency, hosted CPU throttling and long-session stability require actual hosted measurement.
6. For Railway migration, keep Supabase and Vercel initially. Deploy one always-on Node service near Supabase US West; disable Serverless/app sleep on suitable paid plan, configure health, same secure signing/OIDC/database secrets via hosting dashboard, cap initial population, test exact commit and a staging hostname, then switch BELLROOT_WORLD_URL in controlled frontend build. Process-local instances/party/trades/encounters are not safe for arbitrary multi-replica routing without a shared coordination layer. Keep old Render deployment for rollback. No new service, billing, or production credential changes made. Official references: https://docs.railway.com/platform/advanced-concepts and https://docs.railway.com/deployments/serverless

## Verification
- Dedicated Godot optimization smoke: 16 checks passed (cold 30-avatar join bounded to one composition; all resolved in subsequent frames).
- Full backend before the final wire change: 143/143; targeted final wire regression passed 5/5 including legacy clients.
- Native campaign, final build and final synthetic load evidence recorded below after verification.

- Native campaign regression: 462/462 assertions passed, zero failures. Dedicated final optimization smoke: 16/16, no failures. Final Web build and static entry syntax check passed. Browser two-player acceptance is from M35 baseline; post-change physical devices and actual browser playthrough remain open.
- Local synthetic 30-second load: 90 clients p99 29.64 ms, max 93.45 ms; 120 clients p99 36.21 ms, max 205.52 ms; zero regional leaks, zero dropped movement batches, zero slow disconnects. Native regression was running concurrently for part of the load run; these are not controlled comparisons to M35 or hosted capacity evidence. Reported p99 target passed; worst-case spikes still warrant investigation.
- Final exported raw pack 79,283,404 bytes and WASM 39,514,754 bytes; no package-size reduction claimed. Production untouched; no paid host change.
