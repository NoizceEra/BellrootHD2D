# M30.3 — Shared encounter health and cooperative support
Date: December 8, 2026. First cooperative support slice, not full RPG combat certification.

## Implemented
- Encounter-only server-owned 100 HP, 25-point shields (8-second expiry), incapacitation, and 20-second automatic recovery. Identity-scoped in a live instance; no offline HP or save modification. Participants recover at boss respawn.
- Grove Sentinel resonance pulses now damage active contributors inside server-validated radius: 30 HP in stirring phase, 45 HP in rumbling phase, alongside existing shared energy drain. Shield absorption applies before HP loss. Downed players cannot attack or support; local movement remains available.
- Bellstaff/legacy sage Grove Mend and bow/windhook Field Mend restore up to 30 HP for 24 energy and 8.5s cooldown. Hammer/blades Rootguard provides up to 25 shield for 20 energy and 10s cooldown. All callings Rally Ally revives at 50 HP for 35 energy and 15s cooldown. Shared 1.1s global recovery applies.
- Support is restricted to Chimecross active input_v1 participants near the Sentinel, with server-chosen nearby eligible targets. No client target, amount or class overrides. Full-health heals, full shields and invalid revives cannot spend energy or mint rewards.
- Genuine other-player healing/revival or shielding injured allies counts as a contribution; self-support and full-health prebuffs do not earn eligibility. Existing server reward receipts and ownership checks remain unchanged.
- Private resource packets include HP, shield, downed/recovery state, calling-specific support actions and cooldowns. Godot combat card renders shared HP, shield, available support buttons, downed timer, support feedback. Old servers omit the new optional fields.
- Disconnected idle resource/vitals caches are pruned periodically.

## Local verification
- Full backend suite: 113/113 passed, zero failures. Focused backend suite: 26/26 passed including five new M30.3 cases.
- Godot 4.7.2 vitals UI smoke and Web release export both passed (exit 0). Tests cover health, shield, expiry, recovery, healing, guard, revival, support reward eligibility, no-target/forged action rejection, and live local WebSocket region gates.
- Run: node --test multiplayer/server/test/m30_vitals.test.js
- Run: godot --headless --path . --script tools/m30_vitals_ui_smoke.gd

## Remaining gates
- No all-220-ability implementation, persistent HP, general party-target selector, full status effect system or regional enemy AI in this slice. Support uses nearby eligible encounter participants ranked by need, not unrestricted party/global healing.
- Physical browser/mobile multiplayer, full release certification and database backup/restore gates remain open. No schema migration or production data mutation required.
