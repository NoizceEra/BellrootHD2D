# M32 — Persistent friends, guilds and social progression
December 8, 2026. Initial social release candidate.

## Implemented
- Persistent account-scoped friend requests, consent, removal, blocking and opt-out presence. Maximum 50 relationships and 100 blocks. Public character handles, not account UUIDs, appear in social responses.
- Friend rendezvous: consented request expires after 30 seconds; one-use account-bound travel ticket expires after two minutes. Same-map reconnect or normal ferry to the target region; server rechecks friendship, visibility, capacity and dungeon participation. No arbitrary teleport.
- Guild creation (case-insensitive unique name), 20-member capacity, invitation expiry/decline, owner/officer/member roles, promote/demote, removal, leave and leadership transfer. Serialized social mutations enforce caps and permissions transactionally.
- Cross-instance guild chat, existing text sanitation/cooldowns, durable block filtering for authenticated world/party chat and invitations. Bounded durable guild activity (30 records retained; latest 15 shown). No persistent chat transcript or dedicated moderation-review dashboard.
- Guild renown: eligible Harmony Bell 1, Sentinel 2, Sky Warden 3, Underroot 5. Awarded in the character reward transaction under the same receipt, capped at 1,000,000; milestones every 100. No currency payout or client-controlled guild reward.
- Godot scrollable social panel and commands /friends, /guild, /social, /g message. Server feature advertises only after authenticated opt-in and successful schema readiness check.
- Additive schema 003_social_guilds.sql, eight new tables, RLS on every table, no browser policies, no existing data changes. Schema is staged, not applied to production. Backup/restore evidence remains a pre-migration gate. Older database schemas leave new features disabled; normal gameplay remains available.

## Verification
- Five focused tests passed, including real authenticated WebSockets across regions, private guild chat, blocked world messages and party invites, reconnect persistence, unauthorized ticket redemption and replay protection.
- Final full regression 128/128 passed (zero failures), including the activity feed and authenticated sockets.
- Final Godot social UI smoke and Web release export passed (exit 0). See M32_PRODUCTION_RUNBOOK.md for migration and production activation gates.

## Open gates
- Verify recoverable production backup, apply additive SQL to the actual Bellroot database, verify RLS and server capability, then deploy backend and frontend at the same commit and run authenticated production smoke. Do not enable paid services or bypass Vercel deployment quota.
- Physical device/accessibility acceptance and earlier M30–M31 visual browser/backup gates remain open. No claim of fully explorable dungeon maps or all-ability authority.
- No full guild treasury, guild currency rewards, public guild discovery or dedicated chat report dashboard. Those are future extensions, not prerequisites for initial social model.
