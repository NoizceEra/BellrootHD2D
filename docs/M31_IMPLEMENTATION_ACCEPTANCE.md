# M31 — Regional quests and cooperative dungeon implementation
December 8, 2026. Initial bounded expedition release candidate; not full 3D dungeon certification.

## Implemented
- M31.1: three automatic, server-derived quest journals (Echoes of Chimecross, Above the Canopy, Underroot Vault). Existing Sentinel/Sky Warden victories and new Harmony Bell objective are recorded transactionally; verified character reconnect reads durable ledger. No client objective-write endpoint.
- M31.2: Underroot Vault private 2–4-person expedition at Chimecross spawn gate. All nearby opted-in party members explicitly consent; fixed roster and character ownership, bounded invite/run lifetimes, same-instance signed identity resume, exit/timeout cleanup. Server locks outdoor input and encounter/party actions during the run. This is a private overlay expedition, not a separate navigable 3D map. Process restart loses active runs; completed durable rewards survive.
- M31.3: two unique rune attunements with calling preference (fallback permits any two callings), Rootbound Guardian (90 HP), checkpoint and Vault Keeper (150 HP). Server-owned strikes, energy, HP, support, timed dodge, shield, revive, wipe/checkpoint reset. Only genuine contributors eligible for rewards. Party pauses when fewer than two members online.
- M31.4: atomic first-clear bonus (total 140 XP, 35 Bells, 1 Vault Shard), repeat clear 80 XP/15 Bells/1 shard, quest stage. First-clear eligibility evaluated under character row lock; per-run replay receipt, XP, currency, loot and objective all commit in one transaction. No database schema change. Guest rewards session-only; verified durable receipt is owner-bound. Reward retry within completed run remains bounded by run expiry; no durable pending queue across restart.
- M31.5: Godot dungeon overlay with consent/party readiness, runes, enemy HP, private player HP/shield/energy, telegraph countdown, calling support buttons, checkpoint, leave, refresh. /vault starts near the gate; /quests, /gear, /loot open journal/ledger. Existing campaign and regional enemies preserved.
- M31.6: local six focused tests passed, native Godot dungeon UI smoke passed and web export passed. Full backend regression 123/123 passed, zero failures. Production evidence tracked separately.

## Open certification
- Full traversable 3D dungeon levels, additional authored chains/NPC quest acceptance, hand-crafted dungeon maps and broader ability catalog are not implemented by this slice.
- Resume requires original live instance (signed identity/character); no cross-instance migration or restart resume. Physical browser/mobile playthrough, accessibility audit and database backup/restore still outstanding, carried forward from M30.
- Public smoke: node tools/m31_live_dungeon_qa.js (ephemeral guest private run only).
- Do not mark entire M31 complete merely from this local implementation. M32 can be designed while remaining certification and content gates are addressed.
