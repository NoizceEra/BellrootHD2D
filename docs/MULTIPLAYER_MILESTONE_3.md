# Bellroot Multiplayer Milestone 3 — Versioned Training Cell

This milestone introduces a **small, server-simulated training cell** for two-to-four Bellkeepers, not the full Chimecross geometry. It is an experimental offline-independent multiplayer prototype.

## Implemented

- The Node server owns a bounded 24×24-unit training cell identified as `chimecross-training-v1` with three solid rectangular obstacles, perimeter blocking and a basic swept/substepped actor collision solver.
- Players send only directional input. The server integrates movement at a 100-ms fixed tick; clients see server-owned positions, tick numbers and their latest acknowledged input sequence.
- The `join` handshake supports an optional `cell` version. An explicit mismatched version returns `content_mismatch` and cannot create a room. Legacy V1 joins without a cell remain supported for test compatibility.
- Godot builds a render-only training ground and walls from the **server-provided** bounds/obstacles, preserving synchronized arena visuals. These meshes are not the existing Bellroot offline region terrain.
- New online-only `bell_pulse` ability: F4 sends an intent to the server. The server alone determines whether the player is alive, the encounter is active, the 3,000-ms cooldown has elapsed, which nearby enemies are within 4.5 units and whether to deal 14 damage. Forged client damage, HP, target selection, or cooldown values do not grant power.
- Existing F8 connect/disconnect, F7 wave start/advance, F6 class basic attack and F5 network respawn remain available. The online preview continues to freeze/hide the offline player and restores solo play on disconnect.

## Local QA

Run the server:
```sh
cd multiplayer/server
npm ci
npm test
npm start
```

In another terminal with Godot 4.7.2:
```sh
godot --headless --path . --script res://tools/network_pair_smoke.gd
godot --headless --path . --script res://tools/network_combat_smoke.gd
godot --headless --path . --script res://tools/network_lifecycle_smoke.gd
godot --headless --path . --script res://tools/network_cell_smoke.gd
godot --headless --path . -- --selftest
```

Node test coverage includes collision boundaries, spoofed position/HP rejection, simulation ticks, input acknowledgement, version mismatch and Bell Pulse damage/cooldown, alongside all previous health, respawn, wave, capacity and rate-limit checks. Godot cell smoke verifies wall meshes, tick/ack reception and Bell Pulse on a real network peer.

## What this does *not* implement

This is a training cell with simplified rectangular obstacles, not a port of Bellroot's actual Chimecross map collision/navmesh, movement speed modifiers, stamina, full class skills, terrain height, weather or enemy collision. The network avatar still renders as a proxy, without prediction/reconciliation or a full synchronized CharacterBody3D. Map state and event HP are ephemeral and reset when the server restarts. No accounts, permanent progress, loot, currency, inventory, marketplace, saved parties, guilds, persistence, Colyseus migration or public deployment.

**Next milestone:** export a content-hashed real Chimecross subarea from Godot and verify client/server collisions on the same authored geometry; then implement deterministic server skill simulation and input prediction/reconciliation with bounded latency correction. Do not award durable progression until authenticated accounts and transactional saves are in place.

No Render resources should be provisioned or production services opened based on this prototype alone.
