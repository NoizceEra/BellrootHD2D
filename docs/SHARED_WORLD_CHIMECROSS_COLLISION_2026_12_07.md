# Bellroot Shared-World Increment: Authored Chimecross Wall Collision

**Development checkpoint:** December 7, 2026
**Scope:** SW03 experimental server-owned movement collision, limited to actual Chimecross town walls and gate pillars.

## Source of truth and generation
- Original authored source: `scripts/chimecross_walls.gd`, specifically four `_side(world, mesh_batches, ...)` calls, the `GATES` coordinates, `EAST` and `THICKNESS` constants.
- Export tool: `node tools/export_chimecross_collision.js` parses these source declarations and projects the physical wall spans and pillar colliders onto X/Z rectangles (16 exact rectangular colliders).
- Fixture: `multiplayer/server/chimecross_collision.json` contains the source path, SHA-256 digest, version and collision list. `node tools/export_chimecross_collision.js --check` exits nonzero if the authored source or generated fixture drift. This check runs in the normal `npm test` suite and GitHub Actions.
- Experimental `input_v1` server movement uses this fixture by default. It already checks time, speed, bounded vectors, swept AABB collision and wall sliding.
- **Important distinction:** This collision matches these authored stone walls/pillars only, not all of Chimecross or Bellroot. Decorative world structures, waterways, cliffs, buildings, trees, and all other regions need separate exported geometry and gameplay QA. No region transitions, XP, inventories or quests are server-authoritative yet.

## Behavior and acceptance
- The four gate centers are verified open: Orchard (4.1, 0.75), Westbank (-20.7, 1.2), Rimeshelf (-8.1, -16.4), Roots (-8.1, 14.0).
- Adjacent wall centers are blocked with server avatar radius 0.25. The Orchard Gate can be crossed using input-only movement while the solid eastern stone span cannot be crossed.
- The initial server spawn (0.6, 1.8) is tested free of collision.
- Because public Godot browser players still use the legacy protocol, this improves **only the opt-in server-owned input_v1 path**. The original client's physical collision remains handled in Godot. Do not enable input_v1 by default until a two-browser in-game acceptance run checks local/remote reconciliation and all movement modifiers.

## Build and release safety
- The standard full Node test suite, Godot source checks and generated geometry sync gate are mandatory before the release.
- Unrelated user work, local saves, and existing game art are untouched.
- No new hosting subscription or identity provider is configured.
- If issues arise, Render rollback to `5d7074b` is available.
- The main SW03 milestone remains **in progress** until all authored obstacles, regions, portals, and two-browser anti-cheat acceptance are certified.

## Evidence
- `multiplayer/server/test/world_collision.test.js`: import sanity, sync verification, four open gates, solid wall denial, swept movement, corner sliding, expiry, bounds.
- `tools/export_chimecross_collision.js` and `multiplayer/server/chimecross_collision.json`: reproducible authored geometry.

## Verified local release gates
- **57/57** full Node server tests passed on December 7, 2026 (includes original training arena, auth, chat, party, movement, encounter and new collision tests).
- `node tools/export_chimecross_collision.js --check` returned `CHIMECROSS_COLLISION_SYNC_OK`.
- Browser entry smoke check returned `WEB_SHARED_ENTRY_CHECK_OK`.
- Added `multiplayer/server/test/remote_chimecross_check.js` to test a real opt-in two-client gate/wall path against Render; results must be recorded separately after deploy.
- No Godot asset or map script was changed by this wave; the existing Godot web build remains unchanged.
