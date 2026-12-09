# M30.2 — Server-earned equipment and shared skill controls
Date: December 8, 2026. Integrated progression/equipment slice, not full MMO inventory certification.

## Design and scope
- Existing server-owned Sentinel Leaf inventory is the only gear entitlement source. No schema migration, new grant endpoint, or client-supplied combat statistics.
- Starting weapons/armour use existing item IDs for five callings (legacy sage uses staff/light). At 1 leaf, unlock tier-1 weapon (+10% encounter damage); at 3, unlock tier-1 armour (10% energy-pulse ward); at 5, unlock both tier-2 (+20% damage/20% ward). Unlocks are automatic, cumulative, bounded and non-consumptive.
- Verified characters derive their kit from the selected character's persisted inventory on reconnect. Guest trial rewards and gear are session-only. Equipment does not use or alter offline inventory, vanity appearance, class ranks, or offline stats. Existing cosmetic synchronization remains independent.
- Selection epoch and character ID gate the ledger, clear stale state on switch, and block shared combat until verified character progression is loaded. Reward snapshots refresh gear immediately.
- Shared Sentinel strikes and allowed skill casts apply the server-derived power modifier; pulse drain uses server-derived ward and server-positioned contributors. No client-supplied damage/ward or local checkpoint may grant shared power.
- Private resource snapshots expose the server's valid skill slots, names, costs, cooldowns. Godot adds class-specific buttons and disables them during recovery or insufficient energy; gear stats appear in the encounter card, and reward panel shows current kit and next unlock. Existing older servers do not need the new fields.

## Verification
- Full backend suite: 108/108 passed, zero failures. Focused tests: 17/17 passed, including six new M30.2 cases.
- Godot Web release export passed (exit 0).
- Local real WebSocket integration plus pg-mem repository: earned gear recovered after reconnect, second character reset to starter, fabricated cloud checkpoint could not unlock gear, and another account could not select the character.
- Godot 4.7.2 loadout UI smoke passed: gear names and bonuses, available skills, slot signal, energy and recovery gates.
- Run: node --test multiplayer/server/test/m30_loadout.test.js
- Run: godot --headless --path . --script tools/m30_loadout_ui_smoke.gd

## Remaining scope
- This is a deterministic shared gear kit, not manual equip/unequip, general persistent item ownership/trading, a shared economy, or all 220 abilities and talents.
- Shared HP/healing, regional enemy AI, full inventory/loot catalog, and full browser/mobile production certification remain open. No production database migration was needed.
