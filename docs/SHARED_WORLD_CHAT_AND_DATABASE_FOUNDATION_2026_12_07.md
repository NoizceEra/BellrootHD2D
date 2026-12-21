# Bellroot Shared-World Wave: Social Chat and Database Foundation

**Work started:** December 7, 2026
**Branch:** main
**Scope:** SW02 account persistence adapter + SW06 live world chat, with SW03 movement backward compatibility.

## Added to the actual Godot game
- A small collapsible **World chat** HUD with World and Nearby channels, send box and recent messages. Chat appears after successful public-world connection; offline game still works.
- The server assigns sender ID/name and time. No guest can provide the sender identity for an outgoing message.
- World chat keeps the latest 30 messages **only in RAM** and returns the most recent 15 to a joining player. Nearby chat is sent to players within 22 world units. Nearby, party, guild and delivered whisper lines are retained in RAM only (bounded ring, 10 minutes) solely as report-moderation context, attachable only by a player the line was actually delivered to — for a whisper that is its recipient alone, and a mute/block-filtered whisper is never retained. Nothing is persisted. Message length is capped at 180 characters, links/control characters are rejected, rate is limited to 1 message per 1.8 seconds. The UI has no rich text/HTML parsing. These safeguards do not replace moderation, reporting or data-retention policies.
- Existing /world presence, guest reconnect, opt-in server-controlled movement and old /ws training area remain in place.

## Database-backed character authority (requires verified OIDC and DB)
- `world_repository.js`: transaction-bound account records keyed solely to signed OIDC `issuer + subject` (no client-supplied account ID), up to 3 owned characters, globally unique handles, server-owned location updates and server-only, idempotent XP/coin reward receipts.
- `world_presence.js`: when a verified OIDC token and a configured repository are present, returns the owner's private character list. The client can create or select a character; another authenticated account or guest cannot select it. No client message awards XP, coins or items.
- `migrate_world.js`: explicit migration command with recorded SHA-256 migration checksums, transactional migration lock and dry-run listing. The web server **does not apply migrations automatically**.
- Production backend uses the database adapter only when `BELLROOT_DATABASE_URL` is configured **and** a fully configured OIDC issuer, audience and JWKS URL exist. Neither option is configured for public traffic as of this checkpoint. No registration or cloud-save UI is shown.
- The existing local save data is never read into or overwritten by the new repository.

## Render developer database, not production
- Name: `bellroot-dev-world-db`, PostgreSQL 18, Render Free plan, Oregon.
- ID: `dpg-dcbi38e1egvs7395cg1g-a`; developer dashboard: https://dashboard.render.com/d/dpg-dcbi38e1egvs7395cg1g-a
- **Explicit expiration: January 6, 2027 at 21:14 UTC.** Free Render Postgres has a 30-day lifetime and **no managed backups**. DO NOT hold real customer/player account details or production game progress in this temporary instance.
- Created as a no-cost **development database only**. No credentials or connection strings are included in Git or the Obsidian mirror. The database schema has NOT been migrated to this remote instance; credentials are not connected to the runtime. Local PostgreSQL emulation tests have been run successfully.
- Before enabling persistent production accounts, provide durable DB hosting with backups, a restore drill, least-privilege roles, privacy/retention and user deletion controls, an actual OIDC provider and account signup/recovery user interface.

## Verified technical tests
- Godot 4.7.2 headless project parse and web export.
- Chat: two live WebSocket peers exchange messages; server identity binding, cooldown, history, and channel limits tested.
- Account repository: OIDC subject stability, account ownership, character creation/selection, position validation and idempotent server-only reward receipts tested using a PostgreSQL-compatible test environment (pg-mem).
- Full multiplayer regression suite, GitHub Actions and live Render & Vercel deploy checks must be explicitly verified per release. Never equate source commit with production.
- Public player-account registration and real in-game two-browser acceptance remain OPEN.

## Safety and rollback
Chat is ephemeral and intentionally does not change save files. If the new public WebSocket protocol regresses, use Render rollback or `BELLROOT_PUBLIC_WORLD_ENABLED=false` while leaving local browser saves intact. Postgres adapter is disabled until explicitly configured. Do not attempt to rebrand local solo combat/progression as shared server-authoritative gameplay.

## Next gates
- [ ] Test real Godot chat HUD end-to-end on two browsers
- [ ] Add moderation (mute/block/report) and privacy policy before broad audience release
- [ ] Connect real managed auth provider with signup/login and recovery
- [ ] Migrate schema and test restore against durable PostgreSQL, with encryption and backup
- [ ] Release server-owned character save and region/collision reconciliation
- [ ] Move combat, NPCs, inventory, quests, loot and economy to server authority

See `SHARED_WORLD_ROADMAP.md` and `SHARED_WORLD_SW02_SW03_CHECKPOINT_2026_12_07.md`.

## Live rollout evidence
- Source wave `c87b183` passed **40/40** local server regression tests and the GitHub multiplayer CI; Godot web export exit 0.
- Render deploy `dep-dcbi6ueq1p3s73did2ng` became **LIVE** with server commit `c87b183`. External live WSS two-client chat test passed: a message from `QA_ChatA` was received by another client with the server-assigned sender name; spoofed sender text was ignored. Guest reconnect and shared-position smoke tests still passed.
- Follow-up hardening: reserved role names (Admin, System, Moderator, etc.) rejected for guest names and new character handles. The source contains a repeatable `test/remote_world_chat_check.js` external smoke test.
- The browser Web export passed locally, but an actual in-game two-browser chat HUD QA session is **still open**. Vercel production deployment state and exact SHA must be verified independently before describing the HUD as live at `bellroot.fun`.
