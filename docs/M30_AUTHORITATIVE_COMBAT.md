# M30 — Authoritative Multiplayer & Combat Synchronization
Date: December 8, 2026. First integrated slice; not full MMO combat certification.

## Implemented
- Shared world uses the existing server-owned Sentinel HP, class damage, attack range, skill-slot cooldowns, respawn and transactional reward repository. The new resource budget is private to the server and per identity within an instance: 100 energy, 5/s regeneration, damage-slot costs 8/26/32, 1.1s global recovery; basic strike is free. Reconnecting or changing characters in the same live instance does not reset the budget. A new/retired instance is a separate scope.
- The Sentinel now telegraphs resonance pulses below 120 HP: 2-second windup, 2.8-unit radius/20 shared energy drain; below 60 HP, 3.8 units/35 energy. Only server-positioned active contributors inside the radius are affected, with six seconds between resolution and next windup. This does not damage offline RPG HP.
- Godot renders an actual shared Sentinel actor using existing golem art and server HP; death hides the actor, respawn restores it. Shared energy/recovery is displayed in the encounter HUD, with resonance warnings and visual rings. Older backends remain compatible.
- Nearby players in the same map instance receive validated appearance updates and late-join snapshots for weapon/armor/head layers. Shared allowlist reused from the training room. Appearance remains cosmetic, not proof of gear ownership or damage authority.
- Chimecross Sentinel and Harmony Bell features are advertised and callable only in Chimecross; Cloudgrove does not expose these events. Unselected accounts do not receive encounter broadcasts.
- Reward events use server receipt UUIDs for client deduplication. Guest callbacks reject replay per source. Durable reward snapshots check the same socket, character, and selection epoch after asynchronous reads. Defeat snapshots capture the correct revision. Actual database reward persistence remains transaction-based.

## Local QA
- Full backend suite: 102/102 passed, zero failures. Focused suite: 21/21 passed (including six new M30 cases).
- Godot 4.7.2 M30 combat UI smoke passed; visible Sentinel HP, defeat hiding, private energy HUD, pulse warning, remote gear update tested headlessly.
- Run: node --test multiplayer/server/test/m30_authority.test.js
- Run: npm test --prefix multiplayer/server
- Run: godot --headless --path . --script tools/m30_combat_ui_smoke.gd

## Explicit remaining gates
- Full authoritative inventory, equipped item ownership/stats, ranks, talent effects, all 220 abilities, healing, player HP, enemy AI across all maps, and loot/economy authority are future slices; no client-owned local save is trusted as a shared loot ledger.
- Godot Web release export passed locally (exit 0). Real full-browser multiplayer, mobile controls and exact production SHA acceptance remain independent release gates. M29 physical-device and backup/recovery gates remain open.
- No database migration or production service restart required for this slice. Release frontend and compatible backend only after tests and explicit production verification.
