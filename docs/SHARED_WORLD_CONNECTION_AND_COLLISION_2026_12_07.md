# Bellroot SW03 Reliability Increment — Collision Kernel and Connection State

Date: December 7, 2026

## Implemented directly with Remote Desktop Commander
- `multiplayer/server/world_movement.js`: server-side axis-aligned blocker validation and swept step movement for experimental input_v1 peers. Prevents tunneling through thin blockers, slides along walls, normalizes diagonal input, bounds maximum time step, ignores invalid or stale input and retains previous spawn/region limits.
- **Critical limitation:** `WORLD_BLOCKERS=[]` in production intentionally. The actual Godot maps do not yet have a reviewed, synchronized server-exported collision dataset. Test-injected fixtures demonstrate the algorithm, NOT completed map collision. No invisible speculative obstacles have been added to the live game.
- `scripts/world_connection_ui.gd`: compact connection status (connecting, connected, reconnecting, offline) with descriptive text. The status tracks nearby shared-world presence and does not touch player progression.
- `scripts/world_presence.gd`: initializes the overlay only on a configured shared world, shows retry states and offline feedback, updates nearby counts and frees the overlay on tree exit. Legacy server position messages and guest session continuation remain unchanged.
- Public site remains legacy movement until real two-browser collision and reconciliation acceptance. `input_v1` is opt-in.
- No Codex agents or other coding agents are used after the user's instruction to stop Codex. All new edits and tests are executed directly through Remote Desktop Commander.

## Verification and release gates
- [x] Eight focused movement/collision and WebSocket tests passed
- [x] Godot 4.7.2 project parsed with exit 0
- [x] Full Node suite **54/54 passed**, including legacy arena and all WebSocket integration tests
- [x] Godot web export **exit 0**
- [ ] GitHub Actions success after push
- [ ] Render and Vercel production SHA verified
- [ ] Real-world authored blockers supplied by validated export
- [ ] End-to-end game movement/collision confirmed in two actual browsers

## Remaining roadmap
SW02 remains unconfigured for production identity and durable backups. SW03 is not complete until collision geometry, level transitions, server-driven spawn/teleport authority, and reconciled browser movement are all verified. SW04 still only has a server-owned Sentinel encounter prototype and not full shared game ability/quest/loot state. The temporary development PostgreSQL is not production-safe.

Rollback: redeploy previous Render commit `594347d` if server regressions occur; do not alter user saves.
