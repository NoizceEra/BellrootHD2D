# M30.4–M30.5 — Regional enemy intelligence and persistent loot
December 8, 2026. First regional combat and inventory slice.

## Regional combat
- Cloudgrove Sky Warden: 240 HP, existing wisp art, server-owned patrol on verified walkable ground around (30,-197), 1.5 units/s, 5.5-unit leash, threat from damage and weighted support, retargeting, movement freeze during telegraphed pulse, full reset on abandonment, timed respawn.
- Same authoritative energy, calling-specific skill and support, health, shield, revival, and earned loadout rules as the Sentinel. Chimecross remains unchanged. Separate per-instance state and backwards-compatible Cloudgrove opt-in (regional_combat=true).
- Corrected map-specific initial guest spawn. Older Cloudgrove clients retain presence-only mode.
- Godot handles the regional enemy ID, visual art, position snapshots, combat name and HUD.

## Loot and inventory
- Server chooses source-specific payout: Sky Warden 48 XP, 10 Bells, Driftglass and Sky Warden Vigil stage; Sentinel remains 30 XP, 6 Bells, Sentinel Leaf and Grove Vigil.
- Existing transactional inventory and quest schema, server-generated source-separated receipt IDs; no migration. Durable owner-only verified reward ledger; guest session ledger remains ephemeral.
- Shared /gear and /loot chat commands toggle the local server-backed ledger, including Sky Vigil and both materials, without accepting client inventory writes. Reward panel timer honors pinned ledger.
- Offline RPG inventory remains independent; automatic Sentinel-earned equipment tiers remain as before. General manual gear selection, trading, consumable inventory and arbitrary item drops are NOT complete.

## Verification
- Four new regional tests passed: AI patrol/threat/leash/geometry, opt-in and invalid target, durable source-separated receipt/replay/ownership using pg-mem, live local sockets with instance isolation.
- Native Godot regional UI smoke and Web export passed; shared entry check passed.
- Full regression initially exposed a flaky legacy room attack test during parallel export (simulation cooldowns depend on ticks); bounded retry now checks actual enemy disappearance rather than assuming every wall-time attack succeeds. No combat rule changed.
- Production acceptance tracked separately in M30_6_RELEASE_GATE.md; not equivalent to physical browser/mobile certification.
