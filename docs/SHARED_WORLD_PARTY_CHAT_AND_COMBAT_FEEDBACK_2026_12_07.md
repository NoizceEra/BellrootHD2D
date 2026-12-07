# Bellroot Shared World — Party Chat and Combat Feedback

**Checkpoint:** December 7, 2026. **Scope:** an incremental multiplayer/UX wave, not completion of SW01–SW08.

## Party chat
- The server now supports a third social channel, `party`, alongside `world` and `nearby`.
- Party delivery is strictly based on **server-owned** `peer.partyId`. Client-provided party IDs, membership claims and locations cannot broaden delivery.
- A sender without a party receives `party_required`; members receive messages across distances. Party chat has the same profanity-neutral text normalization, link restriction, 180-character limit, report/mute filtering, and 1.8-second chat cooldown as existing channels.
- Party messages are **ephemeral and excluded from join history**. They are not recorded in account storage or served to newly connected guests.
- The Godot chat panel has a Party channel selection, in addition to World and Nearby.

## Shared encounter feedback
- Every accepted Grove Sentinel strike now produces an authoritative `encounter_hit` event with server-derived attacker ID/name, class-based damage, revision, remaining HP and defeated flag.
- The Godot shared-encounter panel pulses on hit and displays its attacker/damage; the chat log receives a corresponding system event. **No XP, loot, equipment, currency or quest credit is awarded.**
- The current public client remains legacy movement and cannot attack this encounter unless explicitly launched with the tested `input_v1` experimental option. Full Godot ability sync and all enemy AI are still open.

## Multiplayer HUD
- The expandable chat panel displays nearby player count and current party size; its collapsed toggle shows a nearby count.
- Counts reflect **currently visible nearby peers**, not a global population count. Party count reflects the latest party-state event for this session and clears on disconnect.
- This is a client UX refinement, not a scalable global-online status or durable party system.

## Evidence and deployment rules
- Initial targeted party-channel isolation test passed, and first combined local Node regression passed **49/49**, with Godot 4.7.2 headless parse exit 0.
- Re-run full Godot parse **after** the final HUD edits, then web export and Node tests before release. CI, GitHub SHA, Render SHA and Vercel production SHA must be separately verified.
- Protected side projects' untracked files are intentionally excluded from this release; only multiplayer and related documentation files should be staged.
- Preserve all legacy local save files and do not enable persistent accounts on the expiring Render Free development database.

## Still open
- Real two-browser Godot avatar/chat/party/encounter acceptance
- Production provider-backed account authentication, backup-capable database, guest migration and durable characters
- Server-authoritative player collision, authored world navigation and region transfers
- Full synchronized enemies/abilities/quests/XP/inventory/economy
- Moderation dashboard, persistent abuse evidence, accessibility/mobile/input QA and scaling/restart tests

See `SHARED_WORLD_ROADMAP.md` and `SHARED_WORLD_COMBAT_SOCIAL_WAVE_2026_12_07.md`.

## Final local release validation
- `npm test` **49/49 passing**, serial full suite, including party chat confidentiality across three independent WebSocket connections.
- Godot 4.7.2 headless project load passed without script/parser errors; browser-entry check passed; `tools/build_web.py` exported successfully (`WEB_EXPORT_EXIT=0`).
- These tests do **not** certify real two-browser Godot gameplay or permanent account progression.
