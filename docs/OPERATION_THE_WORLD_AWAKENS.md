# Operation: The World Awakens ? implementation guide
Version 1.0 ? 2026-12-10. This guide complements the Master GDD, DECISIONS.md and RENAISSANCE_ROADMAP.md. Scope: certify Renaissance before adding Living World content. Public release remains HOLD. Proposed concepts are not final lore or shipped content.

## Renaissance release gates
Baseline: PR #32 fbf885f, CI 48668460507 success; f840be3 gameplay stabilization (539/539 native; 193/193 server; 20/20 save fixtures; 92.56 MiB Web package, strict desktop/mobile-emulated boot). These are historical exact-checkpoint results, not final release certification.

| ID | Priority | Acceptance contract | State |
|---|---|---|---|
| R-C01 | P0 | Real browser canvas: repeated Skills/Hero, close and resume, move, cast, no reload or stuck input; screenshots, navigation and errors | Partial desktop menu/move evidence |
| R-C02 | P0 | Start journey, move, Save using UI, read IndexedDB, close/reopen same profile, Continue, compare position/class, resave; isolated invalid-save recovery | Isolated Web 4 checkpoints verified; full game 2 saves + Continue observed, final comparison open |
| R-C03 | P0 | Physical iOS Safari/Android: cold boot, orientation, multitouch, skill/stat menus, focus, save/reconnect; record device/browser/SHA | Needs physical devices |
| R-C04 | P0 | Two authenticated matched hosted staging clients: explore, fight, trade, cottage/hall, revoke, reconnect; legacy negotiation; compare versions | Needs matched staging |
| R-C05 | P0 | Encrypted backup and isolated restore/auth recovery, least-privilege roles, checksummed migration ledger, rollback; resolve historical 001 mismatch / missing 002 ledger, owner signoff | HOLD; 001 resolved in code, 002 catalog parity verified, 007 staged |
| R-C06 | P1 | Five callings across tiers; accessible tells, stream collision, stress/frame-time/memory; investigate ObjectDB warnings | Partial native evidence |
| R-C07 | P1/P2 | Tap targets, scroll, responsive UI, audio/environment/low-spec polish; no regressions; <100 MiB export | Partial evidence |

W20 provisions: verify balance/mastery/stations, mobile counts, authoritative storage/replay. W21 cottages: verify two actual clients, furnishing revision/ownership, entry, eviction, return. W22 halls: verify officer/member roles, visible restoration, festival rollover, no reward abuse. W23 oath trials: human combat balance across callings, distinct story consequences, safe exit and persisted one-time awards. W24 Workshop: bounded copy/landmark editor verified; broader NPC placement/quest graphs require scope approval and path/ID/cycle/conflict/interruption validation with real authored play. W25 integrates these and all release gates. Open -> Implemented -> Verified -> Certified; blocked is separate. Zero unresolved P0; no data loss/duplication risk; record owner-approved P1 risk; exact matching release candidate and server. No production promotion, live migrations or spend without separate authorization and gates.

## Living World (after certification)
Gameplay loop: Explore -> Discover -> Grow stronger -> Contribute -> World evolves -> Explore. New systems must connect to existing systems. Frogs remain playable; stable IDs, current regional weather, save compatibility and mobile accessibility preserved. No client-minted shared currency, unlocks, gear or rewards.
| ID | Existing slice | Implementation / acceptance |
|---|---|---|
| LW01 | Five save-local seasonal commissions | Server restoration ledger and visible tiers, new residents/merchants, tier quests; reconnect and replay-safe contributions |
| LW02 | Bramble local goodwill discounts | Regional supply/demand, rotating merchant stock, caravans, professions/stations; bounded prices, atomic stock, no arbitrage |
| LW03 | Open | Three original regional bosses; server health/loot, discovery windows, readable tells, bounded participation, no mandatory calling |
| LW04 | Local settlement goodwill | Three lore-approved factions, rank/quest trees, reversible allegiance and sidegrades; no paid power |
| LW05 | UTC commissions, guild festival | Recurring celebrations, decoration, cooperative goals, rollover/grace, once-per-event awards |
| LW06 | Local harmonic awakening | Distinct bounded evolution paths, relationships, visual cues, owned unlocks and no stacked bonuses |
| LW07 | Existing heritage | Hidden shrines, riddles, optional routes and discovery; accessible clues, safe checkpoint, no mandatory secret |
| LW08 | Local ledger | Account/character collection registry, bestiary, titles, cosmetics, search/filter and one-time verified awards |
| LW09 | Direct trade foundations | Escrow, bounded listing lifetime/fees, cancel/refund, idempotent purchases/receipts, concurrent buyer and restart recovery tests |

Proposed bosses (GDD approval before asset work): Mossbound Colossus (Orchard Boughs, root armor and safe-lane sweeps); Skyglass Roc (Cloudgrove, wind displacement, feather markers, landing windows); Hollow Toll (Weeping Roots, resonance pulses, rotating safe zones and interrupt opportunity). Proposed factions: Lantern Concord (restoration and defense), Windwright Circle (craft/trade/discovery), Rootsong Archive (heritage, clues, collections).
Contributions consume crafted/gathered supplies; restoration unlocks better stations, recipes and faction contacts; boss materials feed bounded crafting; festivals and secrets feed collections; markets connect regional producers. Prices bounded above resale; no trust in client IDs/prices/quantities/timestamps/completion; row locks, receipts, caps, rollback and audit. Marketplace only after escrow recovery and concurrency gates.

Order: A certify Renaissance; B authoritative settlement/event contracts then presentation; C first boss/faction vertical slice then expand; D seasons/Chorlings/discoveries; E marketplace after economy/recovery; F matched-device and recovery certification.

## World Tree Chronicles
After Living World certification, expand turtle/owl civilizations, kingdoms and World Tree layers, ancient bell technology, legendary advancement stories, cooperative expeditions. Playable species require explicit scope approval plus equipment, combat, save, animation and mobile plan.

## SentinelX runbook
Inspect capabilities, host state, branch/remote heads, PRs, CI and roadmap. Preserve original worktree; only isolated checkout. Reproduce failures first; implement a coherent slice and tests. Run targeted and full regression as relevant with isolated saves/databases; real browser and device evidence separate. Inspect staged explicit files and secrets, nonforced push development branch, verify CI, record exact SHA/commands/logs/exit results and blockers. No live changes or paid resources without separately approved gates. Update RENAISSANCE_ROADMAP.md with acceptance evidence. Start R-C01/R-C02; new LW work deferred.

## Living World specification checkpoint (2026-12-10)
- Public client confirmed at 06650f6. Owner authorized next-phase specification; see [Living World expansion spec](LIVING_WORLD_EXPANSION_SPEC.md) and [asset backlog](LIVING_WORLD_ASSET_BACKLOG.json). Planning and isolated development may proceed; outstanding Renaissance production recovery, matched hosted and physical-device acceptance still gate full release. No new live deployment or schema changes.
