# Shared-World Wave: Sentinel, Parties and Chat Safeguards

**Development checkpoint:** December 7, 2026. **Scope:** incremental SW04/SW06/SW07 foundation, **NOT completion of the full MMO milestones**.

## SW04 — Shared encounter
- `multiplayer/server/world_encounter.js`: one server-owned Grove Sentinel at local coordinates x=5,z=4, max HP 180, bounded class damage, 4.5-unit attack radius, 1.1-second attack cooldown and 25-second shared respawn.
- Only clients explicitly using server-validated `input_v1` movement can attack. Legacy clients cannot forge a position and then strike. Forged damage and ability parameters are ignored/rejected.
- All connected clients receive a versioned `encounter_state` snapshot; no XP, coins, loot, inventory, quests or character levels are awarded. The encounter resets on Render restart and is not a permanent shared NPC.
- `scripts/world_encounter_ui.gd` displays health and an optional challenge button in the Godot overworld. **Public browser client still joins with legacy movement**, so combat is not enabled there. This is intentionally an opt-in, separately tested server interaction—not a claim that the original enemies/combat are synchronized.
- Tests cover server damage, range, cooldown, respawn, legacy rejection and two independent clients observing consistent HP.

## SW06 — Social systems
- `multiplayer/server/world_parties.js`: ephemeral invitations requiring the intended recipient to accept, 4-player maximum, 20-unit invite proximity, 30-second expiry, 3-second send cooldown, bounded pending invitations. Leader controls invitations; disconnect promotes a remaining member. Parties do not grant rewards or shared quest state.
- `multiplayer/server/world_social.js`: world/nearby chat, server-bound sender name/ID, links/control sanitization, cooldown, in-memory history and self-mute filtering.
- In-memory abuse reports accept a limited reason vocabulary, verify the reported peer exists, and limit submissions to 5 per ten-minute window. Reports are NOT stored across restarts or delivered to a reviewer. Public launch still requires durable moderation reports, player reporting UI, mute persistence, data-retention/privacy handling and moderation staff process.
- `scripts/world_presence.gd`: Godot chat commands `/invite Name`, `/accept`, `/leave`, `/mute Name`, `/unmute Name`, and `/report Name spam|harassment|abuse|other`. Names must match a unique known peer; no arbitrary user ID or server impersonation is accepted. Parties vanish on reconnect.

## SW07 — Engineering proof
- Focused encounter, party, moderation and WebSocket integration tests pass; `node --test --test-concurrency=1 test/*.test.js` passed **48/48** on local Windows at this checkpoint.
- Local two-browser Chrome/Edge QA was NOT certified: headless Godot sessions overloaded the machine; a browser loaded the game but there was no confirmed simultaneous in-game avatar/chat acceptance.
- The default Node test script is now serial to prevent resource-related failures in server tests; CI must still pass on GitHub.
- Before release: verify Godot headless project parse, web export, Vercel exact commit/build, Render exact commit/health and external WebSocket transport against new backend.

## Explicit remaining milestone gates
- SW01: actual two-browser and mobile in-game acceptance
- SW02: real OAuth/passkey provider, signup/recovery, secure token/session lifecycle, guest migration and account deletion/privacy
- SW03: authored collision against the true maps, region/zone ownership and validated map handoff, full server-control over player movement
- SW04: all combat/enemies/NPCs/abilities and shared loot/rewards with anti-cheat and persistent state
- SW05: **durable** database, backup/restore validation, migration and all server-owned character inventory/quest/XP/currency state
- SW06: durable chat moderation/reporting, block/mute persistence, parties surviving reconnect and shared party quest/reward semantics
- SW07: real browser/mobile concurrency, load/security/a11y testing, metrics, operations, incident/rollback and privacy
- SW08: multi-zone horizontal scaling, instance handoff, cost models, world events and persistent world migrations

## Production/environment boundaries
- Render multiplayer backend auto-deploy is OFF and requires manual deployment per source commit; Vercel follows GitHub `main` automatically but a push is not proof of a production release.
- Render Free dev PostgreSQL is **not** connected to public players and expires January 6, 2027. It is not eligible to become durable production source of truth.
- Signed 24-hour guests remain transient. Local Godot saves remain unchanged. No real money or paid infrastructure actions authorized by this milestone work.
- Rollback public world via `BELLROOT_PUBLIC_WORLD_ENABLED=false` or return to prior stable Render deployment. Avoid overwriting local save data.
