# M33 — Economy, Trading & Crafting
Next implementation plan. Do not expose untrusted client inventory writes.

1. M33.1 — Server item catalog, explicit item ownership and equip/unequip rules, inventory capacity and inventory/gear reconciliation. Separate cosmetic and combat effects. No offline-save minting.
2. M33.2 — Currency ledger and merchant buy/sell, server prices, deterministic receipts, bounded stock, audit trail and rollback tests.
3. M33.3 — Crafting recipes and material consumption, server transaction with item and currency validation; Sentinel Leaves, Driftglass, Vault Shards as starting ingredients.
4. M33.4 — Consent-based player trading and escrow/atomic settlement, two-party confirmation, expiration, blocking, disconnect cancellation, anti-duplication and race tests.
5. M33.5 — Economy and crafting UX, merchant interaction, trade window and item tooltips, accessibility and mobile.
6. M33.6 — Concurrency and abuse testing, production backup/restore, migration readiness, exact client/backend release, authenticated multi-peer acceptance.

Dependencies: M32 durable social migration and live certification, existing M31 reward receipts, general authoritative inventory still outstanding from M30, and verified backup/restore. M33 implementation not started.
