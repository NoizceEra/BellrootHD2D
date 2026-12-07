# Bellroot Multiplayer Milestone 4 — Cover-Aware Chorus Combat

The multiplayer prototype now has **tactical line-of-sight combat** in its versioned Chimecross training cell. This is an incremental encounter improvement, not a replacement for the actual authored Chimecross terrain or Bellroot's local RPG system.

## Implemented

- The Node server computes wall intersection for a line segment using the existing authored rectangular training-cell blockers. Class basic attacks **cannot hit through solid training-cell cover** even when a target is within attack range.
- The `bell_pulse` area ability checks **line of sight for each enemy**, so a Pulse cannot damage Discords standing on the other side of a solid obstacle. Damage and cooldown decisions remain server-authoritative.
- Simulated Discords make a deterministic lateral-slide movement attempt when straight pursuit is blocked. They cannot damage a player across a wall, but this is not full navigation/pathfinding and enemies may still struggle with elaborate geometry.
- Godot now renders a short golden expanding **Bell Pulse ring** from the network caster's position when the server broadcasts the accepted ability event. The ring is temporary and cleans itself up.
- Offline saves, weather, Chorlings, quests and solo combat remain untouched.

## Verification

- Node test suite: **11 PASS / 0 FAIL**, including two deterministic geometry tests for wall cover, open lanes and swept movement.
- Godot network cell smoke: verifies versioned walls, tick/ack reception, server-owned Bell Pulse damage and an actual temporary pulse ring in the scene.
- Existing Godot pair, combat and offline lifecycle smoke tests continue to pass.
- Full solo Godot 4.7.2 selftest run at final commit is checked separately before promoting this branch.

## Remaining work

The online cell is still a separate fixed arena. Its geometry is **not** automatically exported from `scripts/main.gd` houses, river colliders, bridges and scenery. To move into real Chimecross, author one collision/landmark data manifest that Godot and the server load from the same versioned source, with stable hashes and reproducible export tests. After that: server skill simulation, client prediction/reconciliation, online quests/loot/inventory transactions, accounts, reliable persistence and production security.

These changes are **not deployed** to Render and are not ready for public MMO traffic. Review the multiplayer draft PR before merging.
