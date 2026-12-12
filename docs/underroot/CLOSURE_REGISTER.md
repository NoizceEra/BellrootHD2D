# Underroot closure register

Scope freeze: no new regions, classes, features or narrative arcs until original milestones are reviewed. Finish already-promised deliverables only. Do not equate local verification with release acceptance.

Baseline candidate 4ec8487b64ffb8ad827686647b5b658963e2868f

## Dependency order and original gates

### UR00.1 - Canon and source audit

Status: In progress | Owner: Narrative

Dependencies: none

Closure focus: P0: external Master GDD and owner canon signoff

Deliverable: Reconcile Master GDD, DECISIONS, M24 and Lebellia testimony; list conflicts and approved facts.

Original acceptance: Trace every story claim; no Great Bell origin resolution or Silent Root retcon.

Current evidence: Act II GDD establishes preservation dilemma and future Roads That Remember leads; no maker/age/Bell origin claim. Final source and owner canon review remain.



### UR00.2 - Route and content contracts

Status: In progress | Owner: Architecture

Dependencies: UR00.1

Closure focus: P0: freeze native contract; export collision, real server adapter

Deliverable: Freeze region IDs, entry predicates, route graph, save version, shared protocol and authority boundaries.

Original acceptance: Review registry and old-save fixtures; no existing IDs changed.

Current evidence: Wave XVI native graph frozen: eight existing IDs, all authored gate geometry and reciprocity checked in Standard/Lite. Nine isolated server candidate tests passed; production collision export, authenticated handoff and protocol integration remain.



### UR00.3 - Art, audio and performance bible

Status: In progress | Owner: Art

Dependencies: UR00.1

Closure focus: P0: rights ledger, measured budgets and art/audio review

Deliverable: Approve three mood boards, palette, asset manifest, lighting tiers, original audio brief and baseline measurement.

Original acceptance: Desktop/mobile mockups, rights ledger, per-region memory/download budgets.

Current evidence: Wave XII: eight regional palettes and deterministic decorative dressing, reused original stone/wood/slate textures, four 9.6-second original synthesized looping themes and UNAA awakening cue. Measured 29 extra meshes Standard/16 Lite, no extra dynamic lights or collision. Final hand-authored art, longer soundtracks and physical device budgets pending.



### UR00.4 - Vertical-slice plan and test harness

Status: In progress | Owner: QA

Dependencies: UR00.2, UR00.3

Closure focus: P0: test accounts, release matrix and independent signoff

Deliverable: Define fixtures, test accounts, feature flags, release/rollback matrix, scope lock and swarm worktrees.

Original acceptance: Independent review of dependency graph and negative cases; owner canon sign-off.

Current evidence: Wave XVI closure-only scope, four advisory reviews and 7-task ownership DAG; 4923 focused native checks and nine isolated Node test groups passed. Full 539 native suite last passed Wave XV; not rerun in XVI. Owner and independent signoff remain.



### UR01.1 - Northwatch expedition briefing

Status: Local verified | Owner: Narrative

Dependencies: UR00.1

Closure focus: P0: preserve verified briefing; canon signoff

Deliverable: Reuse existing read-only briefing; audit M24 + three charter testimonies predicate and missing-state copy.

Original acceptance: New/legacy/eligible saves show correct copy; no unlock, currency or reward mutations.

Current evidence: Briefing rerun 72/72; original read-only predicate and eligible/ineligible cases preserved.



### UR01.2 - Expedition charter and quest journal

Status: Local verified | Owner: Gameplay

Dependencies: UR00.2, UR01.1

Closure focus: P0: physical touch review and acceptance

Deliverable: Implement bounded opt-in survey quest, clear checklist and consent to travel; no auto-completion.

Original acceptance: Legacy migration, repeat interaction and failed-save rollback; journal readable on touch.

Current evidence: 133 pure charter, 28 actual desk/journal and 5 default-disabled checks passed. Failed write rollback and actual reload exercised. Physical touch remains outstanding.



### UR01.3 - Route preparation and onboarding

Status: Local verified | Owner: UX

Dependencies: UR01.2, UR00.3

Closure focus: P0: accessibility and physical-device onboarding

Deliverable: Add optional tutorial for light, safe refuges, return route and party requirements; accessible skip.

Original acceptance: Keyboard/touch, large-text, reduced-motion, no forced tutorial loops.

Current evidence: Corrected conflicting closed-route instructions, added optional field advice for gates, rest, provisions and solo return; actual desk/journal text and entry button asserted. Touch, large text and reduced-motion review outstanding.



### UR01.4 - Briefing vertical-slice gate

Status: In progress | Owner: QA

Dependencies: UR00.4, UR01.3

Closure focus: P0: close first vertical slice after dependencies

Deliverable: Complete local native journey from eligible and ineligible saves with independent review.

Original acceptance: All prerequisites tested, no phantom travel; authoring approval before opening route.

Current evidence: Native ineligible and eligible entry exercised in certification and existing charter/integration suites; remaining onboarding accessibility, independent review and owner approval required.



### UR02.1 - Lower Survey Landing geometry

Status: Local verified | Owner: World

Dependencies: UR00.2, UR00.3

Closure focus: P0: native verified; server parity and acceptance

Deliverable: Author one distinct regional module with safe spawn, traversable paths, landmarks and fixed cave conditions.

Original acceptance: Collision, nav, bounds and spawn parity; no overlap with existing maps.

Current evidence: 430 standalone geometry checks plus integrated 176-check geometry suite across all 8 regions and both profiles; Landing swept capsule both directions, port floor/clearance, unique map centers, weather, graph reciprocity. Native scope only; server collision parity and owner acceptance remain.



### UR02.2 - Bidirectional travel and checkpoint

Status: Local verified | Owner: Architecture

Dependencies: UR01.4, UR02.1

Closure focus: P0: native verified; browser and shared recovery

Deliverable: Register landing and return routes; preserve save revision and safe fallback on missing packs.

Original acceptance: 100 repeated round trips/reloads on synthetic fixtures; no stuck or lost character.

Current evidence: 1653-check certification passed 100 actual save/load_game cycles, mainland fallback and re-entry; charter, four memories and economy retained, all internal directed edges exercised with fixture-assisted positions. 1048-check legacy integration also passed. No optional pack dependency in native candidate; browser missing-pack recovery and shared save revision remain outstanding.



### UR02.3 - Shared region authority and handoff

Status: Local verified | Owner: Multiplayer

Dependencies: UR02.2

Closure focus: P0: actual authenticated two-client handoff

Deliverable: Server validates eligibility, spawn, instance, movement, reconnect and protocol negotiation.

Original acceptance: Two local clients; spoofed coordinates, map ID, eligibility and stale packets rejected.

Current evidence: Nine isolated Node travel/store groups passed again. Synthetic SQLite receipts and loopback tests are not authenticated clients or production PostgreSQL.



### UR02.4 - Streaming and entry slice gate

Status: In progress | Owner: QA

Dependencies: UR02.3

Closure focus: P0: browser and 20-minute residency/performance test

Deliverable: Real native and browser boot/travel with Lite profile; compare transfer/frame/memory against baseline.

Original acceptance: 20 minute loop, no monotonic residency growth; missing pack recovery; screenshots.

Current evidence: None recorded



### UR03.1 - Rootside Refuge blockout and interiors

Status: Local verified | Owner: World

Dependencies: UR02.1, UR00.3

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Build refuge, 3 service landmarks and two enterable interiors with reciprocal exits.

Original acceptance: No clipping or save traps; mobile wayfinding and readable silhouettes.

Current evidence: 434-check Refuge geometry regression passes updated walk-in room expectations and solid side/back walls, 159 meshes and 8 Standard/0 Lite lights. Physical mobile and final art review remain.



### UR03.2 - Residents, wildlife and local culture

Status: Local verified | Owner: Art

Dependencies: UR03.1, UR00.1

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Author 8 named residents, 3 wildlife types, bounded schedules and three disputed accounts.

Original acceptance: Idle/walk/dwell review, deterministic routes, no obstruction or species-wide stereotypes.

Current evidence: Five named Refuge residents, two new NPCs Pip Reedstep and Jun Mossthread; ten named NPCs across Refuge/Hushbell/Accord. Two alternating positional schedules use matching dialogue locations and survive region rebuild; instant repositioning not walking animation. Existing regional garments reused, unique new species outfits pending.



### UR03.3 - Community services and ambient life

Status: Local verified | Owner: Gameplay

Dependencies: UR03.1, UR01.2

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Rest, provision merchant, expedition desk and non-reward civic interactions; add original ambient loops.

Original acceptance: No duplication, time abuse or solo/shared authority leakage; mute/transition works.

Current evidence: Actual Tiller Moss provisions window, two one-use temporary exchange offers; material conservation, repeated/remote/insufficient rejection and changed NPC location tested. Four regional synthesized loop families with mute/cache/transition checks. No permanent economy or shared services.



### UR03.4 - Refuge integration gate

Status: Local verified | Owner: QA

Dependencies: UR03.2, UR03.3, UR02.4

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Complete travel-rest-resupply-return journey with two clients where shared support exists.

Original acceptance: Visual captures, accessibility pass, route replay and NPC lifecycle tests.

Current evidence: None recorded



### UR04.1 - Lumenwater trail and landmarks

Status: Local verified | Owner: World

Dependencies: UR03.4

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Build second traversable field module with underground stream, fungi, vistas and 6 points of interest.

Original acceptance: Path readability, collisions, map markers, safe optional routes, no mandatory darkness.

Current evidence: Eight regions receive noncolliding visual dressing with distinct color palettes; Lumenwater and Accord surface textures improved. No extra dynamic lights. Actual detailed organic layout and more POIs still pending.



### UR04.2 - Creature roster and encounter patterns

Status: In progress | Owner: Combat

Dependencies: UR04.1

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Create 6 enemy archetypes with readable tells, counters and bounded server AI.

Original acceptance: All five starting kits and both advancement tiers; no unavoidable damage or farming exploit.

Current evidence: Distinct Bonewatch line, Root Husk disc, Brass Revenant ring and two-phase Custodian telegraphs; actual ring band/center and dead-source cancellation tested. All five starting kits damage real Revenant. Advanced-tier balance outstanding.



### UR04.3 - Field notes, secrets and companion discovery

Status: In progress | Owner: Gameplay

Dependencies: UR04.1, UR03.2

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Add 6 discoveries, 4 secrets, 2 candidate Chorlings using existing ownership contracts.

Original acceptance: Account/character scope explicit; replay-safe; local history never grants shared entitlement.

Current evidence: Guarded UNAA-XII travelling companion and three separate discovery records across Willowmere, Cloudgrove and Lebellia; real interaction and archive UI, duplicate rejection, save rollback, no rewards. Eight-frame travel atlas derived from original asset. Candidate Chorlings, remaining secrets, final movement and shared scope still outstanding.



### UR04.4 - Exploration and encounter gate

Status: In progress | Owner: QA

Dependencies: UR04.2, UR04.3

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Independent native, browser and local two-client field expedition with performance capture.

Original acceptance: No path trap, offscreen runaway, forged reward or regional weather switch.

Current evidence: None recorded



### UR05.1 - Quest chain and optional stewardship

Status: Local verified | Owner: Narrative

Dependencies: UR03.4, UR04.1

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Author 8 main beats and 6 optional quests with disputed testimony and practical community stakes.

Original acceptance: Branch flags validated; no lore contradiction, repeat reward or mandatory grind.

Current evidence: The Roads That Remember playable native follow-up: three existing kingdom locations, either preservation choice, distinct dialogue and bounded observation/uncertainty. No new ferry/lift routes or ancient-origin reveal; optional stewardship and full quest chain remain outstanding.



### UR05.2 - Gathering, recipes and equipment

Status: Local verified | Owner: Economy

Dependencies: UR04.2, UR05.1

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: 8 materials, 12 recipes, 2 sidegrade equipment families, profession milestones and vendor sinks.

Original acceptance: Resource/coin conservation, drop rates, craft requirements and class viability audited.

Current evidence: Crafted equipment, material gathering, barter, defeat IDs and equipped slots reconstructed from bounded local event journal, not serialized balances. Actual staff craft/equip/checkpoint/reload verified; no normal or shared economy writes.



### UR05.3 - Durable authority and recovery

Status: Local verified | Owner: Multiplayer

Dependencies: UR05.2, UR04.3

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Transactional mutations, idempotency receipts, restricted DB roles, reconnect and scoped persistence.

Original acceptance: Real isolated PostgreSQL concurrency, forged/replayed requests and failure rollback.

Current evidence: Three post-Vault discovery IDs validated against completed Act II and original memory, save rollback/reload and disabled/shared guard exercised. Companion runtime mode resets on reload. No live account entitlement, authenticated PostgreSQL or shared progression.



### UR05.4 - Progression balance and economy gate

Status: In progress | Owner: QA

Dependencies: UR05.3, UR04.4

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Measure full quest/profession path and solo/shared parity without mixing economies.

Original acceptance: No infinite loop or dominant mandatory gear; owner balance review; ledger evidence.

Current evidence: None recorded



### UR06.1 - Dungeon: The Lantern Vault

Status: Local verified | Owner: World

Dependencies: UR04.4, UR05.1

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Author one dungeon with entrance, three distinct encounters, rest/rejoin anchor and exit.

Original acceptance: Party/solo route clarity, collision parity, no sealed exit, independent art review.

Current evidence: Actual streamed Lantern Vault with three contiguous chambers, partitions, walkability and reciprocal entrance, locked until four records. Noncombat and separately gated combat paths. Visual blockout, no party/shared parity or independent final art review.



### UR06.2 - Boss and encounter telegraphs

Status: In progress | Owner: Combat

Dependencies: UR06.1, UR04.2

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Implement proposed Rootglass Warden with phase transitions, cover and non-color telegraphs.

Original acceptance: All callings viable; keyboard/touch; reduced-motion; deterministic phase and reset tests.

Current evidence: Custodian variant atlas 120 cells and two distinct warning geometries. Actual Act II boss regression passes; fixture-assisted finish, final balance/rig outstanding.



### UR06.3 - Cooperative expedition and rewards

Status: In progress | Owner: Multiplayer

Dependencies: UR06.2, UR05.3

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Private instance, party consent, reconnect/expiry, contribution eligibility and durable payout.

Original acceptance: Two authenticated clients, restart recovery, duplicate claim rejection and no cross-instance leakage.

Current evidence: None recorded



### UR06.4 - Dungeon certification gate

Status: In progress | Owner: QA

Dependencies: UR06.3, UR05.4

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Complete dungeon from entry to return with full solo and shared journeys.

Original acceptance: No double payout, grief lockout, checkpoint regression or inaccessible telegraph.

Current evidence: None recorded



### UR07.1 - Cross-system regression and content freeze

Status: In progress | Owner: Integration

Dependencies: UR06.4

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Exact SHA integration, full native/server/content/web tests, asset license and save contract audit.

Original acceptance: Zero unresolved critical/high defects; no unreviewed changes; evidence per test.

Current evidence: Previous UNAA, Deep Accord and Hushbell focused regressions passed; full native regression 539/539 passed; total 2845 overlapping checks. No content freeze or shared/Web certification yet.



### UR07.2 - Device, performance and hosted certification

Status: Blocked | Owner: QA

Dependencies: UR07.1, G03

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Actual iOS Safari/Android Chrome, desktop browsers, real two-client multiplayer, bounded load.

Original acceptance: Physical phones pass; hosted exact build IDs; agreed budgets and 30-client staged cap.

Current evidence: None recorded



### UR07.3 - Recovery, promotion and rollback

Status: Blocked | Owner: Release

Dependencies: UR07.2, G02

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Verify encrypted prod restore, migrations/RLS, feature flags, matched deployment and rollback.

Original acceptance: Owner-approved window; no data loss; successful rollback rehearsal; exact live manifest/health.

Current evidence: None recorded



### UR07.4 - 120% polish and launch decision

Status: Blocked | Owner: Integration

Dependencies: UR07.3, G01

Closure focus: P1: finish original deliverable and pass original gate after dependencies; no scope additions

Deliverable: Visual/audio finish, accessibility and player feedback; publish only after required evidence.

Original acceptance: All core and agreed polish checks accepted; post-release monitoring and release notes.

Current evidence: None recorded



### G01 - Lebellia LB15 closure

Status: Blocked | Owner: Release

Dependencies: none

Closure focus: External: compatible LB15 final certification

Deliverable: Close LB15 with compatible shared features and evidence; preserve existing flags.

Original acceptance: Final native/Web/hosted/physical checks; not presumed from local implementation.

Current evidence: None recorded



### G02 - Production recovery and database gate

Status: Blocked | Owner: Release

Dependencies: none

Closure focus: External: owner-approved encrypted production backup/restore and migration audit

Deliverable: Verified encrypted production archive + isolated restore including Auth, role checks, ledger 002â€“011.

Original acceptance: Owner-controlled credential and recovery tooling; exact ledger, restricted grants; no stale restore.

Current evidence: None recorded



### G03 - Matched multiplayer baseline

Status: Blocked | Owner: Release

Dependencies: G02

Closure focus: External: matched hosted client/server and authenticated probes

Deliverable: Synchronize verified client/server after safe migrations; M35 audit and authenticated journey.

Original acceptance: Render/Vercel exact reviewed commit, 4 region probes, save/reconnect and no errors. Revalidate current state.

Current evidence: None recorded

## Wave XVII - Foundations and Integration
- UR00.1: Wave XVII repository claim-to-source matrix written; historical teaser and current guarded route distinguished, M24 and Silent Root continuity preserved. External Master GDD and owner review outstanding.
- UR00.2: Wave XVII actual authored 75 static box export across eight regions, identical Standard/Lite; 18 capsule-clear portals and conservative candidate server geometry checks. No live protocol adapter, continuous movement or optional pack parity.
- UR00.4: Wave XVII merge exact live UI 3b87185 into Underroot; 2233 focused native +542 full native, 12 Node groups passed. Four advisory reviewers, eight scoped tasks. Independent and owner review still pending.
- UR01.2: Wave XVII 28 real desk/journal checks and failed-write rollback on merged classic UI; 11 default guard checks. Touch character navigation tested separately, not physical charter onboarding.
- UR02.1: Wave XVII actual static authored geometry export Standard/Lite identical, 240 checks; all 18 port capsules clear and floors supported. Server candidate uses conservative static geometry, no live movement authority.
- UR02.2: Wave XVII 1653-check certification rerun on merged UI, 100 actual reloads. Native only; shared save revision and browser missing-pack recovery outstanding.
- UR02.3: Wave XVII 12 Node groups: signed fixture tickets and server-bound identities on two real loopback WebSockets, durable SQLite reopen, spoof/expiry/replay rejection, static collision checks; real game clients/account auth/presence and PostgreSQL still missing.
- UR05.3: Wave XVII isolated SQLite receipt horizon 32 and stale-receipt rejection after subsequent transitions; signed fixture handoff and rollback tests. Real PostgreSQL roles/concurrency and shared economy remain outstanding.
- All original gates/statuses unchanged: 4 local verified, 18 in progress, 7 planned, 6 blocked; no Accepted. See wave17-evidence.md and canon-source-matrix.md.

## Wave XVIII - Rootside Renaissance
- UR00.4: Wave XVIII 5132 focused and 542 full native checks, 12 Node groups pass; graphical repeat 2676 checks with capture separately. Four advisory reviews and seven scoped tasks; independent review pending.
- UR03.1: Wave XVIII three service inlays and swept capsule entry/exit for both rooms in Standard/Lite. 434 geometry checks, 168 blockout meshes, 8/0 lights. Static collision export unchanged byte-for-byte; mobile wayfinding/art review remains.
- UR03.2: Wave XVIII eight named residents, three disputed accounts, three decorative wildlife types; sampled deterministic walk/dwell, nearest visible interaction, bounded pose cache and nonblocking wildlife verified in both profiles. Native locally verified; final art/canon approval and independent review remain.
- UR03.3: Wave XVIII real survey desk journal, rest, moving merchant, Lumenwater gathering and both actual barter offers with repeat/remote/shared guards, conservation and reload. Schedule no longer freezes after closed shop. Four audio loops regression passes. Permanent/shared authority not implemented.
- UR03.4: Wave XVIII actual native travel-rest-gather-resupply-return and save/reload, 25-region rebuild regression, reduced-motion wildlife check and native capture. Fixture-assisted coordinates; UR02.4 and shared client/physical device certification pending.

## Wave XIX - The Living Underroot
- UR04.1: Wave XIX six labelled public POIs including spring, four hidden records, actual interaction prompts and map markers. Native Standard/Lite sampled capsule clearance and floor support, byte-identical static collision; native capture. Final art/mobile review pending.
- UR04.2: Wave XIX six regular actual candidate archetypes plus existing boss, distinct telegraph parameters, no silent basic strikes, safe counter and actual hit/cancel tests. All five kits and representative first/second paths tested via real advancement API and base casts. Three new foes no material reward; full signature balance and server AI outstanding.
- UR04.3: Wave XIX six public and four hidden observations in actual journal, bounded unique observe replay events with save/load, no normal rewards or ownership. UNAA smooth bounded breadcrumb following, no obstacle-aware pathfinding. Two candidate Chorlings and shared ownership contracts outstanding.
- UR04.4: Wave XIX native actual field expedition, geometry, encounter/replay and graphical capture; 811 field, 233 deep, 615 arsenal, 87 navigator, 63 persistence, 240 collision, 542 full native and 12 Node groups pass. Browser, independent reviewer, performance and two game clients remain pending.

## Wave XX - Progression and Economy
- UR05.1: Wave XX eight main beats tracked and actual native noncombat full chain completed, six optional stewardship activities with actual journal buttons, unique replay and save-fault rollback. No mandatory grind added; owner canon and independent review outstanding.
- UR05.2: Wave XX eight materials/13 recipes preserved, one/three/five craft profession milestones, four one-shot supply grants and two optional material donations. Individual recipe and five-craft route tested on cloned synthetic ledger; timing, vendor balance and full class viability remain.
- UR05.3: Wave XX real isolated PostgreSQL 16: 18 checks pass for two barter offers with synthetic identities, locked CAS, current/stale receipt, rollback, cross-account mismatch and restricted roles. No login adapter, live eligibility, comprehensive shared mutation contracts or hosted data.
- UR05.4: Wave XX native quest/profession conservation, 3841 focused native checks, 18 PostgreSQL checks and 12 Node groups; Full native selftest 542/542, zero failures. Shared parity, timed balance and independent owner review pending.

## Wave XXI - Lantern Vault
- UR06.1: Wave XXI three staged actual encounters in existing Vault chambers, rest shelter, return signage, reciprocal retreat/re-entry preserving stage, native collision byte-identical. Local verified; independent art and party route parity pending.
- UR06.2: Wave XXI actual static partition cover, noncolor counter text, both boss attack geometries and damage/counter tests, all five starting calling base casts against real boss. Fixture-assisted phase/finishing damage; full signature/advanced balance and physical touch pending.
- UR06.3: Wave XXI real isolated PostgreSQL 16 private-run membership, mutual consent, contribution bits, expiry, locked advance, restart recovery, rollback, restricted role, one-time candidate payout ledger. 37 checks pass; trusted synthetic identity/events, no real game client or live reward adapter.
- UR06.4: Wave XXI combat 176 and noncombat share 153 checks, five exit/re-entry roundtrips each, save faults/reload, geometry, economy/field/arsenal regression. 2345 focused native +542 full, 37 PostgreSQL and 12 Node groups. Real shared journey, physical device, independent balance and owner review remain.

## Wave XXII - Grand Certification
- UR00.3: Wave XXII verified hashes for 74 regional asset files and all 10 optional sidecars, measured short native Standard/Lite residency. Source declarations only; full license/art/audio and 20-minute device approval outstanding.
- UR02.4: Wave XXII 256 actual regional transitions in Standard/Lite, stable sampled node/resource counts and balanced region ownership; 100 actual reloads and 10 native optional-pack recovery checks. Actual 20-minute soak, browser Underroot and physical devices outstanding.
- UR07.1: Wave XXII frozen runtime c10d185 exact Web manifest, 3459 native checks, 55 PostgreSQL checks, 12 Node groups, desktop/mobile-emulated browser boot, asset/package hashes and release hold tests. No runtime edits. Full rights and independent review remain.
- UR07.2: Wave XXII exact local browser boot and short native memory/transition measurements. No actual physical phones, browser Underroot, hosted two-client or 30-client load evidence; blocked remains.
- UR07.3: Wave XXII disposable PostgreSQL economy/Vault rehearsals pass again and read-only artifact/acceptance audit returns HOLD. Real encrypted production restore, owner-approved window, migration ledger and matched rollback not done.
- G03: Wave XXII current public client 3b87185 and Render live 298287e confirmed, neither matches frozen runtime c10d185; public health request unavailable. Matched hosted authenticated journey remains blocked.

## Wave XXIII - Durable route authority (HOLD)
- UR02.3: Wave XXIII isolated real PostgreSQL travel contract and 30 exact JS/SQL fixtures, two real native Godot socket peers using signed OIDC fixture claims and server-bound character/instance. Separate SQLite transport; actual game presence/account and integrated PostgreSQL adapters still missing.
- UR05.3: Wave XXIII PostgreSQL travel 33 checks: account/instance denial, concurrent CAS, injected rollback, restart/replay, 32 receipts, collision and role checks. Existing economy18/Vault37 regressions pass. Trusted synthetic identity, no integrated live economy or account adapter.
- UR07.1: Wave XXIII 88 reported PostgreSQL checks and 18 Node groups, including native OIDC socket probe. Runtime and Web freeze preserved; Wave XXII runtime evidence retained. Independent and owner acceptance pending.
- 8 locally verified, 21 in progress, 6 blocked, 0 Accepted. See wave23-evidence.md.

## Wave XXIV - Shared-world integration (private QA, HOLD)
- UR02.3: Wave XXIV existing world_presence explicit QA injection: signed OIDC fixture and actual character selection, real PostgreSQL expedition state, two concurrent sockets, native Godot transport, bounded motion and reconnect; 39 checks. pg-mem account repository and sidecar only; no gameplay avatar/AOI or live authority.
- UR05.3: Wave XXIV parameterized snapshot/travel/step adapter, restricted PostgreSQL functions, epoch/expiry and process-local in-flight character fence; separate travel33/economy18/Vault37 regressions pass. Actual persistent account storage, unified mutations and distributed leases remain.
- UR07.1: Wave XXIV 55 targeted Node groups, 39 integrated world-server/PostgreSQL checks (6 native socket checks nested), 88 existing PostgreSQL checks. Client runtime unchanged; server QA hook default absent. Full server/native/web regression, independent approval and matched hosted release outstanding.
- 8 locally verified, 21 in progress, 6 blocked, 0 Accepted. See wave24-evidence.md.

## Wave XXV - Private expedition avatars and presence (HOLD)
- UR02.3: Wave XXV private server expedition visibility from committed PostgreSQL state, same-region/instance/radius filtering, remote motion and cleanup; native scratch main scene applies confirmed Archive/Annex positions to actual player and existing remote sprite. 47 checks incl 13 native. Gameplay connection/avatar migration and distributed authority still missing.
- UR07.1: Wave XXV 58 targeted Node groups incl visibility negatives, 47 integrated world/PG checks (13 native scene checks nested), all pass. Client gameplay runtime unchanged; server candidate modified. No fresh full server/native/web, live deployment or independent approval.
- 8 locally verified, 21 in progress, 6 blocked, 0 Accepted. See wave25-evidence.md.

## Deep closure pass ? UR00?UR07 (HOLD)
- UR00.2: Deep closure: existing region IDs and graph unchanged, native geometry and 100 actual reloads pass; private negotiated exclusive actual gameplay path verified. Complete shared production contract and independent review remain.
- UR00.3: Deep closure: 95 regional art/audio and 176 geometry checks rerun; measured per-device budget and independent art/rights review remain.
- UR00.4: Deep closure: eight advisory chapter reviews and scoped integration, 7061 overlapping native checks, 53 integrated and 58 Node plus 88 PG reported checks. Independent graph/canon signoff remains.
- UR01.1: Deep closure: 28 real charter/desk plus 37 accessible briefing checks; preserve read-only prerequisite predicate and separate consent.
- UR01.2: Deep closure: real desk/journal, rollback, actual reload, accessible entry and no forced tutorial loop verified; physical touch and acceptance pending.
- UR01.3: Deep closure: 37/37 accessible landscape fixture; larger readable advice, reduced motion, keyboard focus, touch-sized entry, no horizontal overflow, optional skip/reopen and real entry. Physical touch and independent acceptance pending.
- UR01.4: Deep closure: eligible and ineligible charter, actual entry and 100 reload journeys; independent review and owner authoring approval remain.
- UR02.1: Deep closure: 176 native geometry and actual Archive/Annex stream transfers pass; final acceptance pending.
- UR02.2: Deep closure: 1653 checks and 100 actual reloads, plus private shared reconnect; browser/missing-pack and hosted certification remain.
- UR02.3: Deep closure: existing WorldPresence socket and actual input/stream path, signed fixture selected character, two simultaneous native clients sharing Annex and persistent PostgreSQL movement, mainland exclusion, identity/eligibility/revision/geometry negatives, reconnect. 53 integrated checks incl three 13-check native subruns. Local QA verified; pg-mem accounts, seeded entitlement, hosted and distributed authority remain.
- UR03.1: Deep closure: 2675 refuge schedule/service/room checks rerun on candidate; mobile wayfinding and final art review remain.
- UR03.2: Deep closure: 2675 refuge suite verifies eight residents and three wildlife types, bounded schedule/clearance/reduced motion; acceptance pending.
- UR03.3: Deep closure: 2675 native refuge service journey and 95 art/audio checks; no new services, final shared/time abuse and independent acceptance remain.
- UR03.4: Deep closure: refuge real journey and reload suite rerun; final mobile/shared integration review remains.
- UR04.1: Deep closure: 811 field exploration/combat and 176 geometry checks; acceptance pending.
- UR04.2: Deep closure: 811 field and 615 arsenal checks including real attacks; full advanced matchup and independent balance remain.
- UR04.3: Deep closure: field/arsenal and native movement checks pass; two promised Chorlings and shared ownership remain.
- UR04.4: Deep closure: field, geometry and actual player streaming rerun; complete shared encounter/companion gate remains.
- UR05.1: Deep closure: 174 native progression/economy checks pass; acceptance pending.
- UR05.2: Deep closure: 174 economy and 615 arsenal checks; full recipe economy balance and shared crafting remain.
- UR05.3: Deep closure: existing private PG travel33/economy18/Vault37 checks pass, plus 53 integrated world/PG; shared account storage and unified mutations remain.
- UR05.4: Deep closure: native progression/economy and representative combat rerun; full balance and independent economy gate remain.
- UR06.1: Deep closure: 176 native Vault combat, five round trips, geometry, no new chambers; acceptance pending.
- UR06.2: Deep closure: Vault combat, 811 field and 615 arsenal checks pass; all signatures, full balance and physical device acceptance remain.
- UR06.3: Deep closure: 37 private PG Vault checks rerun and actual two native clients now share expedition region; no shared combat contribution/reward adapter yet.
- UR06.4: Deep closure: 176 combat checks and five actual round trips, 37 PG Vault; cooperative shared gameplay and independent certification remain.
- UR07.1: Deep closure: 7061 overlapping native checks, 53 integrated world/PG checks (three 13-check native subruns), 58 targeted Node and 88 separate PG checks all pass. Exact final readable briefing tested; full native before last font-only tweak. Fresh full server/Web and independent review remain.
- 10 local verified / 19 in progress / 6 blocked / 0 Accepted. Original gates preserved. See DEEP_CLOSURE.md.

## Account and provision authority closure (HOLD)
- UR05.3: Authority closure: 78 real pooled PostgreSQL/world-server checks incl 15 native merchant checks, separate actual PG restart, real account ownership/status/row locks, atomic shared-revision supplies and receipts, concurrency, replay, forgery, rollback and restricted roles pass. Local verified; remaining gathering/crafting/Vault and hosted/independent authority acceptance not implied.
- UR00.2: Authority closure: same route IDs, persistent real-account SQL binding, active account and replay eligibility validation, private negotiated provision protocol. Independent production contract review remains.
- UR03.3: Authority closure: 2675 native service/life and 95 art/audio checks, 434 Refuge geometry; real shared provision window and both atomic offers, no normal economy change; shared rest/civic/health authority deliberately unavailable. Final shared-service and independent review remains.
- UR03.4: Authority closure: native service/route/NPC lifecycle and actual private shared barter pass; fresh mobile capture, shared rest-resupply-return and visual review outstanding.
- UR05.2: Authority closure: 174 native economy checks pass; original two barter offers now persistent via real native client. Shared gathering/crafting and class/economy balance remain.
- UR07.1: Authority closure: 3591 focused native checks, 78 pooled checks plus database restart pass. Full server 268 pass/2 legacy timing-related failures/1 skip; isolate and diagnose, no clean full-server gate. Fresh full Web, independent review remain. Full native 542/542 observed.
- 11 Local verified / 18 In progress / 6 Blocked / 0 Accepted. See AUTHORITY_CLOSURE.md.
- UR07.1 follow-up: Both failed legacy tests passed individually after concurrent QA finished (1/1 each). Load sensitivity is plausible; no clean combined rerun or root-cause resolution claimed.

## Economy closure (HOLD)
- UR05.2: Economy closure: all 13 authored recipes/8 materials/10 gear exported from Godot; 156/156 local finite source and five calling weapon viability checks, 42/42 pooled SQL and 39/39 forge-only incl 14 native workbench checks; separate native gathering 8/8. Actual shared supply/visit/craft/equip/unequip and six survey steps with shared revision, exact deductions and rollback. Local verified; shared combat drops/stewardship/key awakening and full balance UR05.4 remain.
- UR05.4: Economy closure: exact finite source/recipe audit and native private workbench pass. Optional resource sinks intentionally constrain choices; no economy changes. Full walked shared expedition, combat-derived drops, stewardship, awakening and owner balance review remain.
- UR07.1: Economy closure: 156 source audit, 42 SQL, 39 forge incl 14 native, separate native gather8 pass. Full native-pair rehearsal and combined focus timed out; root cause unproven, broad regression and hosted/device acceptance remain HOLD.

## Refuge wayfinding closure
- UR03.1 local verified: b220bb5; 448/448 geometry, 34 observed headless assertions before timeout, 20/20 separate rendered mobile-sized journey and four reviewed screenshots. Final label range/occlusion fixed; physical device and independent acceptance remain. No production changes.

## Refuge services closure
- UR03.3 Local verified; 5ddd034bb8c3f6e0f1040d4b89b5c205dd317827; 2681 service, 95 art/audio, 7 pooled PG incl 24 nested native checks, restart passed. Shared healing disabled, integrated and independent acceptance remain. 14/15/6; HOLD.

## Refuge integration closure
- UR03.4 Local verified; 022ee9e0c1d36ccc720251847a88adb559480192; native pair 31/31 each, PG 12/12, 1123 integration, 2681 service, 101 art/audio, 20 mobile-size render; original soundtrack workflow. UR02.4 endurance/browser and independent acceptance remain; 15/14/6; HOLD.
