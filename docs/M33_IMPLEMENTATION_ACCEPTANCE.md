# M33 — Authoritative economy, trading and crafting
December 8, 2026. Bounded initial economy release candidate.

## Implemented
- 37 server-defined item types (5 materials, 32 equipment variants), 24 calling-specific recipes. Apprentice/Silverpeal/Chorus/Underroot tiers grant 0/10/20/30 percent weapon power or armour pulse ward. Owned equipped items determine actual shared combat stats; offline save/cosmetic data does not.
- One-time legacy conversion grants starter and already-earned tier items under the character lock and stores explicit weapon/armour slots. Manual equip/unequip, ownership/calling checks. Legacy clients keep derived kits until schema ready; subsequent leaves are crafting materials, not automatic gear tiers. Starter gear cannot be sold/traded; last equipped copy cannot be sold/traded.
- Chimecross arrival-gate merchant/crafting range (4 units), server prices and shared global per-item stock with one-hour restock. Root Fibre and Iron Bloom are purchasable; Silverpeal gear stock is ten each. Existing combat rewards remain server-earned; economic acquisitions bounded to 60 item stacks and 999 per stack (previously earned overflow is not destroyed); no offline wallet mint.
- Server transaction for buy/sell/craft/equip/unequip with owned character row lock, bounded quantities, currency and material validation, exact request-ID replay signature, persistent mutation receipt. Legacy combat rewards use the same lock, and progression snapshots carry revisions to reject stale asynchronous refreshes.
- Private 2-player trade (same instance, 4-unit proximity, verified accounts, no active dungeon), consent, up to eight item stacks and 100,000 Bells per offer, 90-second expiry, immutable confirmed revision, both confirmations reset after edits, cancellation on disconnect/switch/range, block checks at invitation and settlement. No persistent escrow; no asset reservation until final commit. Both character rows locked in stable order and final ownership rechecked; one atomic receipt and exchange, no client price or inventory writes.
- Godot scrollable Field Satchel panel: inventory, gear, merchant, recipes, private trade offer/confirmation. Commands /inventory, /market, /craft, /trade and /trade Name.
- Additive schema 004_economy.sql (equipment and stock, RLS enabled, no browser policies). Requires M32 schema; readiness gate keeps economy disabled until both exist. Existing production schemas not changed.

## Verification
- Six focused economy tests pass, including real local authenticated WebSockets with two-party trade, outsider isolation and reconnect.
- Real disposable PostgreSQL 16.15 on local Ubuntu: all four existing/new schema migrations applied; 10 M32/M33 tables had RLS enabled. Competing stock purchases, unique receipt conflict rollback of stock/inventory/currency, overlapping trade double-spend prevention, concurrent reward and purchase all passed. No production accounts or database touched.
- Reproducible local PostgreSQL harness: tools/m33_postgres_concurrency.js (explicit localhost test database only).
- Final backend regression 134/134 passed, zero failures; Godot economy UI smoke and Web release export both passed.
- Synthetic PostgreSQL pg_dump/pg_restore rehearsal restored item ownership, equipment, currency, stock, guild renown and receipt data; all ten new tables retained RLS. See tools/m33_postgres_restore.sh. Disposable test database server stopped cleanly. This is NOT a production backup.
- Read-only live preflight: Vercel release manifest now reports M32 commit 021829b, Render reports M31 commit 298287e, and Supabase still has neither social nor economy tables. No production migration applied.

## Remaining gates
- Production backup/restore evidence, M32 and M33 additive migration, matching frontend/backend rollout, authenticated production economy/trade smoke and physical-device/accessibility testing. Vercel previously reported daily deployment cap; production remains unmodified until recovery evidence and release readiness.
- Initial bounded catalog; no complete offline inventory synchronization, auction house, persistent trade escrow, dynamic NPC economy, cross-instance trades, or advanced crafting professions. Quest/material earned overflow preserved rather than silently deleted. RLS security was checked locally, production policies still need verification.
- M34 development plan may proceed while these production gates remain explicit. Do not represent all M33 certification as complete.

## Addendum 2026-12-18 — recipe discovery (Ember multiplayer lane)
Tier>=2 gear recipes are no longer known by default. A recipe is learned
server-side by holding its tier signature material (tier 2 Driftglass,
tier 3 Vault Shard, tier 4 the regional Peal Petal / Star Silk / Fog Amber)
or by owning the finished piece; learning persists per character in the
`character_quests` ledger (`_server_recipe_<id>`, same pattern as
profession XP — no schema migration) and survives selling the last
signature material or piece. Tier 1 gear and cooking (mastery-gated) are
unchanged. Crafting an undiscovered recipe fails closed with
`economy_recipe_unknown` inside the economy transaction (after the receipt
replay check, so committed crafts still replay and a rejected attempt does
not burn its request ID). `economy_state` annotates `known` and redacts
unknown recipes' costs, sending only a signature-material `hint`; the
Field Satchel renders undiscovered recipes locked with that hint. Legacy
characters holding signature materials or tier>=2 gear learn derived
recipes on their next economy snapshot/mutation — no backfill, no
production migration, economy readiness gates unchanged.

## Addendum 2026-12-18 — batch crafting (Ember multiplayer lane)
Crafting accepts a bounded `quantity` (1–10, omitted = 1). Previously the
server silently ignored `quantity` while still including it in the receipt
signature, so a client asking for 99 crafted exactly 1 under a distinct
signature. Quantity is now validated fail-closed
(`economy_invalid_quantity` for 0, >10, non-integer or non-number) inside
the economy transaction after receipt replay; material and coin costs and
profession training scale exactly as N sequential crafts and commit
atomically under one receipt, with `crafted:{item_id,quantity}` in the
result. A batch that cannot be fully paid consumes nothing. Cooking
mastery, calling compatibility and recipe-discovery gates are unchanged.
The Field Satchel offers a 1–10 batch selector with quantity-scaled costs
and availability. No schema migration; production economy gates unchanged.

## Addendum 2026-12-18 — salvage sink (Ember multiplayer lane)
`economy_action` `salvage` dismantles spare crafted gear (tiers 1–4 with a
gear recipe) at a workshop (same location rules as craft) for a partial
material return: per unit, `floor(n/2)` of each recipe material, zeros
dropped — T1 root_fibre×1; T2 sentinel_leaf×1; T3 driftglass×1 +
iron_bloom×1; T4 signature×1 + iron_bloom×1. Never coins, never training
XP; yield is componentwise below craft cost at every tier, so
craft→salvage→recraft always loses coins and materials (no farm; yield
sell-value is also below the gear sell price, so salvage is a material
sink, not a coin path). Quantity 1–10 fail-closed
(`economy_invalid_quantity`), yield computed per unit × quantity (batching
cannot mint materials by rounding). No calling-compatibility or
recipe-known requirement — dismantling traded other-calling gear is the
main use case; returned signature materials teach recipes via the existing
hold-to-learn persistence (reverse-engineering, pinned by test). The
equipped copy is never consumed (`economy_item_equipped`); materials,
provisions, tier-0 starter gear and unknown ids fail
`economy_invalid_item`. Yield is computed only from the server catalog;
`economy_state` annotates each catalog entry with `salvage` and
`salvage_available_here` so the Field Satchel previews the return without
a client-side formula. Idempotent under the existing economy receipt;
`salvaged:{item_id,quantity,returned}` rides the result/receipt. No schema
migration, no new protocol type, production economy gates unchanged.

## Other-calling commissions (2026-12-21, Ember MP lane)

Design resolved (was "needs spec first" in AGENT_COORDINATION):
synchronous, in-person, trade-session pattern — no escrow, no schema,
nothing reserved until both confirm. Requester supplies all materials,
the recipe coins and a negotiated fee (0–100,000, trade cap precedent);
quantity 1–10 (batch precedent). Crafter must be calling-compatible AND
recipe-known (discovery gate binds the crafter, not the requester);
output to the requester (owning it teaches them the recipe), fee +
smithing/tailoring training to the crafter. Both at a base workshop
(Chimecross gate / Lebellia artisan), ≤4u, same instance, 90s TTL;
cooking and Fen tier-4 masterwork excluded in v1. Same-calling
commissions allowed (alt-training bounded by material cost). Invite
anti-grief mirrors trade/duel: mute/block/hidden either direction
refuses generically with the target unnotified; decline rests the pair
30s both directions. Server broadcasts the computed quote breakdown in
`commission_state` so both confirm informed without leaking
other-calling recipe costs through `economy_state`. Settle is atomic
(sorted row locks, block check, `validateBag` both sides) under
receipt kind `economy_commission`; replay cannot double-pay the fee.
Feature flag `commission_v1`. Client wiring (dispatch in
`scripts/world_presence.gd` + economy UI panel) follows after HUD
PR #543, which claims that file; protocol is server-tested meanwhile.
