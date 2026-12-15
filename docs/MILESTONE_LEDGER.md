# Bellroot: Milestone Ledger and Release Gates

**Continuation marker — 2026-12-07:** Mainline merged progress, updated scope/acceptance distinctions and the next U01–U07 implementation queue are recorded in [UNIFIED_DEVELOPMENT_CHECKPOINT_2026_12_07.md](UNIFIED_DEVELOPMENT_CHECKPOINT_2026_12_07.md). Icon Style v2 is a proposal awaiting owner approval, **not a finished milestone**. The single-branch rule is to continue from the latest `origin/main`; this marker does not certify unresolved M1–M10 provenance or mobile/browser gates.
Version 1.1 | December 6, 2026 | Engineering status reconciled with main, not automatic canon approval
**Dedicated audit goal ACTIVE:** [Bellroot M1–M25 verification and hardening](GOAL_M1_M25_CERTIFICATION.md), [GitHub issue #23](https://github.com/NoizceEra/BellrootHD2D/issues/23). Milestone-level **CERTIFIED** means all relevant requirements, current-main native regression, playable interaction, applicable browser/physical-device tests, and owner signoff have evidence. Historical SHIPPED does not automatically imply this deeper certification.

**M1–M10 original provenance:** individual [M1](MILESTONE_1.md) through [M10](MILESTONE_10.md) recovery records have been created, explicitly **UNDEFINED** until original scope is verified or a retrospective replacement is approved. Do not count these placeholders as completed features.

**M11 evidence report:** [M11 reconstruction](MILESTONE_11.md), Cloudgrove and historical event gates; fresh focused native audit underway.

Current **pre-M24 engineering checkpoint**: [PRE_M24_GATE_REPORT.md](PRE_M24_GATE_REPORT.md) records targeted M15–M23 tests, the native regression and Web export, plus remaining hardware/approval gates.

Historical checkpoint: [ROADMAP_STATUS_AUDIT_2026_12_06.md](ROADMAP_STATUS_AUDIT_2026_12_06.md). Historical native test counts are not fresh combined-main validation.

Canonical forward-looking queue. Read with ROADMAP.md, NARRATIVE_GDD.md, WORLD_AND_MULTIPLAYER_GDD.md, DECISIONS.md, and the Master GDD when available. Established frog/toad protagonists, Cloudgrove choice, local quest gates, and fixed regional weather remain unchanged.

## Status meanings
- SHIPPED: merged to main and production Vercel READY, not merely a successful PR.
- READY: code and core automated tests pass, release checks pending.
- MERGED / QA OPEN: source landed on main; combined native, browser, and physical device gates are still unverified.
- ACTIVE: work underway on a feature branch.
- PLANNED: proposed sequential scope, not a release-date or lore commitment.
- CONDITIONAL: owner decision, server operations and budget required.
Track every milestone via docs/MILESTONE_NN.md, linked PR, tests, deferred items, production SHA, and dated status changes.

## Sequencing
M11 -> M12 -> M13 -> M14 -> M15 (platform gate) -> M16-M24 (solo content/story) -> M25 (solo release candidate). M26-M32 are conditional online expansion, not a promised MMO launch. Parallel art/narrative/test work is allowed; merge feature branches sequentially when dependency checks pass.

## Historical baseline recovery — M1–M10

| ID range | Certification status | Next action |
|---|---|---|
| M1–M10 | **ORIGINAL DEFINITIONS UNVERIFIED**; audit placeholders now exist | Recover original scope and link to real implementation/test/owner evidence; do not equate separate historical implementation numbering with global M1–M10 |

## Main solo-game milestone queue
| ID | Status | Deliverable | Must pass before merge |
|---|---|---|---|
| M11 | SHIPPED | Cloudgrove routines, 5 Sky Echoes, Fogwood/Roots clues, gatherings | Saved evidence, one-time rewards, tested and deployed |
| M12 | SHIPPED | Wick/Morel dialogue, recollections, regional stewardship | 437 regressions; production READY at 5543fc2 |
| M13 | SHIPPED | Reedmarsh three-stage contact, Orra/Hesh NPCs, three outfits each | PR #6 merged; included in production, native QA passed; physical mobile WebGL still unverified |
| M14 | SHIPPED | Three-step safe-passage restoration, real materials and ribbons | PR #8 merged, live with visual and environmental releases; native tests passed |
| M15 | MERGED / NATIVE PASS; DEVICE QA OPEN | Validated save backups, touch focus/joystick safety, lite particle budgets | Source merged and native gate PASS; IndexedDB/context-loss and physical iOS/Android touch QA remain |
| M16 | MERGED FIRST SLICE / NATIVE PASS; DEVICE QA OPEN | Amber Fields: The Kept Seed; three records, Ilex/Bram disagreement | Native story/NPC tests PASS; visual walkthrough and physical mobile QA pending |
| M17 | MERGED FIRST SLICE / NATIVE PASS; DEVICE QA OPEN | Glasswater Shore: The Shore That Keeps Two Faces | Native story/NPC tests PASS; shore visual walkthrough and mobile QA pending |
| M18 | MERGED FIRST SLICE / NATIVE PASS; DEVICE QA OPEN | Emberdeep: The Furnace Ledger and finite kiln upkeep | Paid commission and full native regression PASS; balancing and mobile QA pending |
| M19 | MERGED FIRST SLICE / NATIVE PASS; DEVICE QA OPEN | Starfall Heights: The Falling Measure and survey commission | One-time rewards and native regression PASS; visual route review and mobile QA pending |
| M20 | MERGED FIRST SLICE / NATIVE PASS; DEVICE QA OPEN | Silent Root: The Interval Without an Echo and quiet ledger | Native narrative and regression PASS; late-game visual route and mobile QA pending |
| M21 | MERGED PILOT / NATIVE PASS; DEVICE QA OPEN | Four resource-funded region-locked Field Journal professions | Save/serialization, economy, native journal and mobile UI acceptance pending |
| M22 | MERGED FIRST SLICE / NATIVE PASS; DEVICE QA OPEN | First-clear finite dungeon biome caches preserving repeatable drops | Duplicate/first-clear logic and native regression PASS; balancing and mobile QA pending |
| M23 | MERGED FIRST SLICE / NATIVE PASS; DEVICE QA OPEN | Companion HP-ratio preservation, overhead health and downed state | Five-callings native regression PASS; overhead accessibility and mobile party QA pending |
| M24 | FIRST PLAYABLE SLICE / NATIVE PASS; DEVICE QA OPEN | Chimecross lantern-crossing climax, three-Discord watch, four-Rootbark repair, visible braces, finite rewards and saved Cloudgrove callback | [Milestone 24](MILESTONE_24.md); focused smoke and Godot regression passed; final Web, device and owner story/visual approval tracked separately |
| M25 | RC1 DEPLOYED READY / CERTIFICATION STILL OPEN | Stronger Godot/Python matching save contract, actual current/legacy/M24 fixtures, portable save/recovery smoke, desktop/mobile-viewport QA, responsive menus, SHA-256 package audit and manual CI workflow | [M25 release gate](MILESTONE_25.md): native tests, Linux CI and exact production SHA `b3428f9` VERIFIED; isolated browser-origin storage retained across refresh/reopen; **in-game** Save/Continue, physical iPhone/Android and owner acceptance remain open |

## Conditional hosted multiplayer, not currently public MMO
| ID | Status | Objective and gate |
|---|---|---|
| M26 | CONDITIONAL | Owner approves co-op scope, cost, identity/privacy model and threat assessment after M25 |
| M27 | CONDITIONAL | Server-authoritative room/session transport, validated identity, reconnect and termination |
| M28 | CONDITIONAL | Server-validated combat, inventories, reward provenance and anti-dupe / lag testing |
| M29 | CONDITIONAL | Bounded replicated Resonance Events, global stewardship without weather control or griefing |
| M30 (historical proposal) | CONDITIONAL | Bellkeeper Orders/Bellhalls, moderation, reports, mute, safe chat and privacy |
| M31 (historical proposal) | CONDITIONAL | Private multiplayer alpha, load tests, operational dashboards and rollback drills |
| M32 (historical proposal) | CONDITIONAL | Owner-gated wider online release, operations budget and launch criteria |

## Optional independent backlog, NOT authorized
Additional playable races or turtle unlocks, account-wide species unlocks, player housing ownership, unrestricted trading, future kingdoms, additional protagonist campaigns, definitive answers to Great Bell cosmology, live raid schedules, or monetization. Approval requires separate GDD decisions and tests. Turtles are NPCs; frog/toad protagonists only for now.

## Parallel responsibilities (not a claim of spawned agents)
Gameplay/world: quest gates, rewards, items, collision, save migrations.
Narrative/art: individual cultural voices, ambiguity, animation and wardrobe, owner lore review.
QA/platform: dedicated scripts, 439+ regression, native capture, physical mobile WebGL, performance.
Release/infrastructure: PR graph, preview build, production readiness, rollback, server security.
This chat has no confirmed actual subagent-spawn tool. These are parallel workstreams for a future agent runtime or collaborators.

## Definition of done on every milestone
1. Update ROADMAP.md and the relevant GDD, with scope, dependencies, risks, and owner decision points.
2. Pass dedicated new-game/save/reload/duplicate-reward tests and complete Godot regression (zero failures).
3. Check fresh assets/import, scene geometry/interactions, HUD/mobile view and story correctness.
4. Stage only intentional source/assets/docs, check git whitespace, link PR and verified preview.
5. Merge in order after requirements pass. Confirm production deployment READY and record commit SHA.
6. Do not call an untested platform supported or a local multiplayer prototype a public MMO.

## December 8 multiplayer implementation continuation (current numbering)
The conditional M26–M32 proposal above is retained as historical scope, not a completion claim. The historical M30–M32 labels are qualified above so the current implementation rows below are the unique canonical IDs. The subsequently authorized engineering sequence uses these implementation slices; production and owner certification are still separate. See the linked dedicated reports and current ROADMAP.md entries.

| Current milestone | Implementation | Remaining certification |
|---|---|---|
| M30 | Shared combat/gear/support, regional boss and loot | Full ability catalog, device and operational gates |
| M31 | Private quests/expedition and rewards | Full browser/device, broader dungeon content |
| M32 | Persistent social/guild release candidate | Production migration and matched release |
| M33 | Authority/economy/crafting/trade release candidate | Production migration and matched release |
| M34 | Living world, Reedmarsh, ecology, events and spatial Vault first slice | Final physical player journey, controlled performance and release |
| M35 | [Engineering acceptance](M35_IMPLEMENTATION_ACCEPTANCE.md) and [release runbook](M35_RELEASE_RUNBOOK.md) | Local release candidate; production recovery, migration, deployment, physical devices and hosted operations remain HOLD |

[M34 acceptance](M34_IMPLEMENTATION_ACCEPTANCE.md) documents the exact implemented scope and measured latency. This update does not certify earlier undefined or pending milestones.
