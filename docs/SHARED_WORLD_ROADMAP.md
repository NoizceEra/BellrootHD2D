# Bellroot Shared-World Roadmap (SW01–SW08)

**Owner mandate, December 7, 2026:** Bellroot is one shared world by default, not a solo game with an optional private co-op button. This supersedes the old *player-facing* solo-first mode order; it does not magically certify existing prototypes as a persistent MMO. Advance by verified gates and small production-safe releases.

## Definition of a real shared world
Players enter one seamless journey, establish a durable authenticated player identity, see and interact with each other at common coordinates, and share **server-owned** combats, NPCs, interactables, economy, quest/public events, parties and persistent progression. Local solo-only simulation must stop claiming authority once joined online. A network outage must not corrupt stored characters.

## Milestones
| ID | Focus | Status at creation | Exit proof |
|---|---|---|---|
| SW01 | Unified website entry, guest name, real overworld avatar presence | **Backend LIVE; website production READY at 42dce07; browser two-client QA open** | Two remote browsers see each other in the actual map, origin/security check, source SHA matches web+server |
| SW02 | Real player account/login, guest migration, secure sessions | **IN PROGRESS: signed guests, verified OIDC, optional PostgreSQL account/character repository and ownership checks built; public provider/DB still OPEN** | Authenticated and unique identity, token expiration, recovery flow, abuse controls, privacy and deletion rules |
| SW03 | Server-authoritative movement, regions and AOI | **IN PROGRESS: opt-in input-v1 movement and nearby AOI built; authored collisions, real region transfers and browser QA OPEN** | Two clients share exact server-owned coordinates/collisions, cross-region interest management and anti-teleport checks |
| SW04 | Shared combat, NPCs, enemies, drops and interactions | **PARTIAL: one server-owned Grove Sentinel encounter prototype, no real progression/loot; full combat OPEN** | Concurrent players see consistent enemies/HP, cannot forge attacks, shared event and loot rules tested |
| SW05 | Persistent characters and save authority | PLANNED | Resilient database, atomic inventory/currency/quest writes, reconnect, backups and migration tests |
| SW06 | Community layer | **PARTIAL: ephemeral parties, chat, self-mute and bounded session-only reports; persistent moderation and co-op quests OPEN** | Moderated global/nearby chat, groups, player report/mute/block, party state and basic discovery UX |
| SW07 | Public readiness and cross-device QA | PLANNED | Browser, iOS/Android, load/security, accessibility, rate limit, observability, incident and rollback runbooks |
| SW08 | World growth | CONDITIONAL | Horizontal region instances, reliable handoff, capacity budgeting and persistent world events |

## M26 Living Grove integration increment
- [x] Initial bridge from local starting-kit damaging spell casts to server-validated shared Sentinel skill slots
- [x] Server-defined per-class slot allowance, cooldown, damage, source ability names and visual boss phases
- [x] Smooth client reconciliation for small input_v1 position errors, remote idle animation correction and quest-progress bar
- [ ] Browser-to-browser Godot acceptance, full mana/loadout/talent authority and all-regions movement still **OPEN**
- [ ] Production front-end delivery must be verified by matching Vercel SHA; previous quota failure remains unresolved

See [M26 Living Grove integration checkpoint](M26_LIVING_GROVE_INTEGRATION_2026_12_07.md).

## SW04/SW05 shared Grove progression and polish
- [x] Server-owned Grove Sentinel defeat/contributor reward: 30 XP, 6 Bells, 1 Sentinel Leaf, +1 Grove Vigil objective (maximum 5)
- [x] Account repository updates character XP/level, currency, inventory and quest in a transaction with idempotent server-minted receipt
- [x] Guest shared trial rewards are session-only, explicitly distinguished from local story saves and durable account rewards
- [x] Experimental server-controlled input path exposed as an **opt-in** on the unified website; default shared world unaffected
- [x] New parchment-inspired HUD shows shared reward, inventory leaf, quest count and persistence scope
- [ ] Real public OIDC sign-in, backed-up permanent database, recovery, account migration/deletion and full synchronized RPG quests/inventory/gear are open
- [ ] Real simultaneous two-browser Godot movement and mobile acceptance remain open

See [Shared Grove progression checkpoint](SHARED_WORLD_PROGRESSION_WAVE_2026_12_07.md).

## SW02 authenticated character ownership hardening
- [x] Optional verified account sessions are forcibly input_v1 and cannot move, attack or chat until choosing an owned character
- [x] Unselected account names stay invisible in nearby world roster; selected characters appear once without duplicate avatars
- [x] Server rejects blocked/out-of-bounds/unsupported saved locations, preserving the previously active character
- [ ] Public OIDC login, recovery, guest migration and durable backed-up Postgres are **NOT** configured

See [authenticated authority hardening](SHARED_WORLD_AUTHORITY_BOUNDARY_2026_12_07.md).

## SW03 authored Chimecross wall collision increment
- [x] Extract 16 **actual** Chimecross stone-wall and gate-pillar colliders from `scripts/chimecross_walls.gd`; generated manifest is SHA-256-linked and regression checked
- [x] Opt-in input_v1 movement now enforces these authored solids; four existing gates remain open in movement tests
- [ ] Other world geometry, full movement ability modifiers, all-region collision and real-browser reconciliation remain open

See [Chimecross wall collision checkpoint](SHARED_WORLD_CHIMECROSS_COLLISION_2026_12_07.md).

## SW03 connection and collision reliability increment
- [x] Server-owned AABB collision kernel with anti-tunneling, wall sliding, diagonal speed normalization and stale-input checks (54/54 tests on this wave)
- [x] Godot connection status overlay for connecting, connected, reconnecting and offline states
- [ ] Export and verify **actual** Godot authored blockers; server production blocker list remains empty until map authority is grounded
- [ ] Complete real two-browser movement collision, server transition and reconciliation QA

See [connection and collision checkpoint](SHARED_WORLD_CONNECTION_AND_COLLISION_2026_12_07.md).

## Latest multiplayer UX wave — party privacy and combat feedback
- [x] Server-owned party chat routing with no cross-party delivery or join-history leakage; tested across independent WebSocket clients
- [x] Shared Sentinel hit notifications with server-computed damage, remaining health, attacker and defeat flag
- [x] Godot hit-bar flash and readable event log, nearby-player count and party-size status in chat
- [ ] Full account persistence, shared quest/loot authority and two-browser in-game acceptance remain open

See [party chat and combat feedback](SHARED_WORLD_PARTY_CHAT_AND_COMBAT_FEEDBACK_2026_12_07.md).

## Latest combat/social wave
- [x] Server-owned Grove Sentinel public encounter slice, input-v1-only strikes, bounded class damage/cooldown/range, shared HP/respawn and no rewards
- [x] Invitation-only four-player ephemeral parties with owner-bound acceptance and disconnection cleanup
- [x] Chat self-mute and rate-limited in-memory report receipt; no durable moderation evidence
- [x] Focused /world integration tests for two-peer party membership and one shared enemy
- [ ] Real two-browser game QA, production commit health/rollback and full authoritative systems still require acceptance

See [[SHARED_WORLD_COMBAT_SOCIAL_WAVE_2026_12_07]].

## Architecture principle
- **Continuous delivery:** Vercel auto-deploys GitHub `main`; Render has autoDeploy **OFF** and still needs an explicit, tested backend release.
- Account persistence requires a managed auth provider and durable DB, with rollback and privacy gates; guest tokens are not accounts.
- Separate **authoritative online state** from cosmetic rendering and offline/legacy save data. Clients submit intent, servers validate state changes.
- Maintain existing solo local saves as migratable legacy data; do not silently merge client-supplied wealth/XP into shared authority.
- Use a durable player ID from real auth; a display nickname or unverified browser UUID is not an account.
- Keep experimental /ws training arena available only for dedicated regressions; public player-facing default is /world, graduating into a real authoritative service.
- Preserve Godot 4.7.2/Web client compatibility and signed releases. Avoid committing access tokens.
- No feature is considered complete solely because its code is merged or a Render deploy says LIVE: require genuine two-browser player evidence, release SHA, and owner acceptance.

## Immediate release gating (SW01)
- [x] Remove “Join private co-op alpha” from source landing, replace with “Enter Bellroot” and guest display-name field
- [x] Main Godot world can render other real player coordinates without pausing story
- [x] Origin-bound /world WebSocket server with connection and message caps
- [x] Backend local tests and two remote WebSocket peers pass
- [x] Render deploy of compatible backend commit 903b6fb live
- [x] Updated website deployed to bellroot.fun at `42dce07`, Vercel production `dpl_DDTWw8n5E7UXkZzdMyvPTSXbiwM7` READY; GET HTML confirmed new Enter Bellroot and no private co-op prompt.
- [ ] Two real browser clients see each other's avatars while playing Chimecross/Cloudgrove
- [ ] Mobile browser input and cross-device acceptance
- [ ] Owner accepts that SW01 is only presence and approves SW02–SW05 implementation roadmap

## SW02 precursor: guest continuity
- [x] Signed, 24-hour guest session protocol written with domain-separated HMAC and no server-side client-ID trust.
- [x] Browser-Godot user-file session retention, expired/invalid session recovery, bounded retry/backoff implemented in source.
- [x] PostgreSQL migration proposal written without applying it to production.
- [x] Deploy guest-session protocol to Render at `cbc1f9d` (`dep-dcbhn36c6qcc73csk3fg`, LIVE); verify a live WebSocket disconnect/reconnect retaining the same temporary player ID. No permanent auth claim.
- [ ] Verify browser-game guest-session reuse in two separate real Web browsers and a full server restart.
- [x] Optional RS256 OIDC verifier and WebSocket join integration built with issuer/audience/JWKS pinning; stays disabled until a real provider is configured.
- [x] Experimental 20 Hz server-input movement and 28/34-unit AOI filtering implemented; public client stays legacy until QA gate.
- [ ] Choose and configure verified auth provider, account recovery and permanent database hosting before marking SW02 complete.
- [ ] Release the opt-in movement backend, verify remote clients, then conduct two real browser tests before migrating public input.
- [ ] Authoritative map collisions, multi-zone handoff, database-backed characters and shared quest/combat semantics remain open.

## New verified foundation (December 7, 2026)
- [x] Godot world chat UI, server-side sender identity, nearby/world channels, spam limits and ephemeral history implemented.
- [x] Server-only, transactional account/character and idempotent reward repository with ownership tests in a PostgreSQL-compatible test harness.
- [x] Created a Render Free **development-only** PostgreSQL instance, expiring January 6, 2027. No real player data or applied remote migrations.
- [ ] Configure trusted OIDC provider and durable PostgreSQL with backups, run audited migrations, and verify actual persistent character login and rejoin.
- [ ] Add chat moderation tools and end-to-end two-browser play QA.

Canonical evidence: [shared entry and presence checkpoint](SHARED_WORLD_ENTRY_AND_PRESENCE_2026_12_07.md), [architecture](SHARED_WORLD_ARCHITECTURE_NEXT_STAGES.md), [SW02/SW03 checkpoint](SHARED_WORLD_SW02_SW03_CHECKPOINT_2026_12_07.md), [chat and database checkpoint](SHARED_WORLD_CHAT_AND_DATABASE_FOUNDATION_2026_12_07.md).

## M30 authoritative combat increment (December 8)
- [x] Server-owned shared energy, slot cooldowns, Sentinel resonance pulse and participant-only energy drain; no offline RPG HP mutation.
- [x] Nearby world appearance updates use the same allowlisted layers as the training room, isolated by map instance; cosmetic only.
- [x] Receipt IDs and selection epochs harden shared reward delivery; Chimecross-only events cannot be invoked from Cloudgrove.
- [x] 102/102 backend tests and Godot M30 combat HUD/actor smoke passed locally.
- [ ] Full authoritative loadout, all skills, player HP, NPC/enemy AI and persistent loot/economy are open. Real Godot browser and physical device acceptance remain open.
See [M30 implementation checkpoint](M30_AUTHORITATIVE_COMBAT.md).

### M30.2 — Shared equipment progression
- [x] Automatically derive shared weapon/armour entitlements from the server inventory ledger, not the offline checkpoint or appearance.
- [x] Apply bounded damage and resonance-pulse ward modifiers in the authoritative encounter.
- [x] Publish private class-appropriate skill controls and equipment progress, with server cooldowns and energy gates.
- [x] Verify cross-character isolation, forged-save resistance and reconnect with local database emulator and real WebSockets.
- [ ] General item inventory/equip selection, shared HP/support skills, region-wide enemy AI, and production browser acceptance.
See [M30.2 implementation checkpoint](M30_2_SHARED_LOADOUT.md).

### M30.3 — Cooperative encounter vitals
- [x] Server-owned encounter HP, shields, downed state, timed recovery and resurrection.
- [x] Calling-specific healing/guard plus shared revival with energy, range and cooldown validation.
- [x] Real support contributions eligible for existing server reward receipts; no self-support or prebuff reward farming.
- [x] Private vitals and action state displayed in Godot shared encounter HUD.
- [ ] General targeting, status/ability catalog, regional enemy intelligence and production browser/device certification.
See [M30.3 implementation checkpoint](M30_3_SHARED_VITALS.md).

### M30.4–M30.6 — Regional enemy intelligence, loot and release gates
- [x] Collision-aware Cloudgrove Sky Warden AI and regional instance isolation.
- [x] Durable source-specific loot and quest receipts; shared inventory ledger with /gear and /loot.
- [x] Native Godot regional UI smoke and local Web export.
- [ ] Exact production release + live protocol audit; full visual browser/mobile and operational backup gates remain independent.
- [ ] General manual equipment selection, all 220 abilities, region-wide enemy groups, complete item economy and player trading remain future scope.
See [regional implementation](M30_4_5_REGIONAL_COMBAT.md), [release gate](M30_6_RELEASE_GATE.md), [M31 plan](M31_REGIONAL_QUESTS_AND_DUNGEONS.md).

### M31 — Regional quest and private cooperative expedition
- [x] Server-derived objective journal and durable Harmony Bell progress.
- [x] Consent-based private 2–4 player expedition, bounded lifecycle, same-instance identity rejoin.
- [x] Two rune attunements, two waves, shared vitals and support, checkpoint and timed dodge.
- [x] Atomic first/repeat clear loot, XP, currency and quest receipt.
- [x] Native Godot overlay/journal smoke and Web export.
- [ ] Full production acceptance, physical browser/mobile and backup/restore, navigable 3D dungeon content.
See [M31 implementation](M31_IMPLEMENTATION_ACCEPTANCE.md), [M32 plan](M32_FRIENDS_GUILDS_SOCIAL.md).

### M32 — Persistent social systems
- [x] Server-owned friend graph, consent, blocking and visibility.
- [x] Expiring friend rendezvous invitation and one-use travel ticket.
- [x] Guild membership, permissions, consent, activity, private cross-region chat and renown receipts.
- [x] Scrollable Godot social panel and chat commands; local authenticated socket tests.
- [ ] Production backup/restore, additive schema activation, matched deployments and physical-device acceptance.
See [M32 implementation](M32_IMPLEMENTATION_ACCEPTANCE.md), [M33 plan](M33_ECONOMY_TRADING_CRAFTING.md).

### M33 — Initial economy and trading
- [x] Owned explicit weapon/armour and legacy tier conversion; server catalog and recipes.
- [x] Transactional merchant stock, prices, crafting, currency and receipts.
- [x] Consent-based private trade, revision confirmation, atomic settlement and cancellation.
- [x] Real local PostgreSQL concurrent stock, receipt rollback, trade and reward/purchase checks.
- [x] Godot field satchel and authenticated local multi-peer trade tests.
- [ ] Production backup/restore, M32/M33 additive migration, matching release and device acceptance.
See [M33 implementation](M33_IMPLEMENTATION_ACCEPTANCE.md), [M34 plan](M34_LIVING_WORLD_AND_REGIONAL_EXPANSION.md).

### M34 — Initial living-world expansion
- [x] Reedmarsh shared region, native static collider export and opt-in route.
- [x] Six regional creatures, behavior profiles, six harvest sites and three scheduled cooperative events.
- [x] Private spatial Underroot grid arena, actor art, range, walls, gate and pulse escape.
- [x] Field HUD, visual markers, Godot smoke, local backend regression and synthetic multi-region load.
- [ ] Production schema/backup and release matching, physical devices, controlled latency/capacity, full dungeon content.
See [M34 acceptance](M34_IMPLEMENTATION_ACCEPTANCE.md) and [M35 plan](M35_PUBLIC_ALPHA_AND_STRESS_TESTING.md).

### M35 — Public alpha engineering hardening
- [x] Negotiated movement batching, bounded queues, heartbeat and identity/persistence hardening.
- [x] Controlled local multi-region stress tests and two independent actual Web clients.
- [x] Integrated actual PostgreSQL journey and synthetic restore rehearsal.
- [x] Native campaign regression, Field Notes responsive controls and release audit tooling.
- [ ] Recoverable production backup and restore, M32/M33 migrations, matched deployments, real production accounts, physical-device and hosted acceptance, incident operations.
See [M35 acceptance](M35_IMPLEMENTATION_ACCEPTANCE.md) and [release runbook](M35_RELEASE_RUNBOOK.md).
