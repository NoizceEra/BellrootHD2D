# Underroot | Live milestone tracker

**Active finish-line direction (2026-12-12):** [Three objectives and one release gate](UNDERROOT_FINISHLINE.md) replaces 35 separate development targets. Original IDs and requirements remain in the evidence tracker. Freeze core at first fox contact; new exterior content is expansion work.

Baseline: `a6f33481c67fe0400bbf22a9d61fd55df782f412` · December 11, 2026 · Planning candidate only.

**32 expansion milestones + 3 external gates.** No milestone is marked accepted. UR00.1–UR00.4 in progress; UR01.1 locally verified focused slice; no release acceptance. G01–03 are release dependencies, not new feature work. Status changes must update the JSON tracker and regenerate this view. Only accepted milestones count toward completion. Record exact candidate SHA, test command, exit code, report path, reviewer and date. Do not count duplicate tests or preview as live.

| ID | Milestone | Owner role | Dependencies | Status | Deliverable / acceptance |
|---|---|---|---|---|---|
| UR00.1 | Canon and source audit | Narrative | — | In progress | Reconcile Master GDD, DECISIONS, M24 and Lebellia testimony; list conflicts and approved facts. **Gate:** Trace every story claim; no Great Bell origin resolution or Silent Root retcon. |
| UR00.2 | Route and content contracts | Architecture | UR00.1 | In progress | Freeze region IDs, entry predicates, route graph, save version, shared protocol and authority boundaries. **Gate:** Review registry and old-save fixtures; no existing IDs changed. |
| UR00.3 | Art, audio and performance bible | Art | UR00.1 | In progress | Approve three mood boards, palette, asset manifest, lighting tiers, original audio brief and baseline measurement. **Gate:** Desktop/mobile mockups, rights ledger, per-region memory/download budgets. |
| UR00.4 | Vertical-slice plan and test harness | QA | UR00.2, UR00.3 | In progress | Define fixtures, test accounts, feature flags, release/rollback matrix, scope lock and swarm worktrees. **Gate:** Independent review of dependency graph and negative cases; owner canon sign-off. |
| UR01.1 | Northwatch expedition briefing | Narrative | UR00.1 | Local verified | Reuse existing read-only briefing; audit M24 + three charter testimonies predicate and missing-state copy. **Gate:** New/legacy/eligible saves show correct copy; no unlock, currency or reward mutations. |
| UR01.2 | Expedition charter and quest journal | Gameplay | UR00.2, UR01.1 | Local verified | Implement bounded opt-in survey quest, clear checklist and consent to travel; no auto-completion. **Gate:** Legacy migration, repeat interaction and failed-save rollback; journal readable on touch. |
| UR01.3 | Route preparation and onboarding | UX | UR01.2, UR00.3 | Local verified | Add optional tutorial for light, safe refuges, return route and party requirements; accessible skip. **Gate:** Keyboard/touch, large-text, reduced-motion, no forced tutorial loops. |
| UR01.4 | Briefing vertical-slice gate | QA | UR00.4, UR01.3 | In progress | Complete local native journey from eligible and ineligible saves with independent review. **Gate:** All prerequisites tested, no phantom travel; authoring approval before opening route. |
| UR02.1 | Lower Survey Landing geometry | World | UR00.2, UR00.3 | Local verified | Author one distinct regional module with safe spawn, traversable paths, landmarks and fixed cave conditions. **Gate:** Collision, nav, bounds and spawn parity; no overlap with existing maps. |
| UR02.2 | Bidirectional travel and checkpoint | Architecture | UR01.4, UR02.1 | Local verified | Register landing and return routes; preserve save revision and safe fallback on missing packs. **Gate:** 100 repeated round trips/reloads on synthetic fixtures; no stuck or lost character. |
| UR02.3 | Shared region authority and handoff | Multiplayer | UR02.2 | Local verified | Server validates eligibility, spawn, instance, movement, reconnect and protocol negotiation. **Gate:** Two local clients; spoofed coordinates, map ID, eligibility and stale packets rejected. |
| UR02.4 | Streaming and entry slice gate | QA | UR02.3 | In progress | Real native and browser boot/travel with Lite profile; compare transfer/frame/memory against baseline. **Gate:** 20 minute loop, no monotonic residency growth; missing pack recovery; screenshots. |
| UR03.1 | Rootside Refuge blockout and interiors | World | UR02.1, UR00.3 | Local verified | Build refuge, 3 service landmarks and two enterable interiors with reciprocal exits. **Gate:** No clipping or save traps; mobile wayfinding and readable silhouettes. |
| UR03.2 | Residents, wildlife and local culture | Art | UR03.1, UR00.1 | Local verified | Author 8 named residents, 3 wildlife types, bounded schedules and three disputed accounts. **Gate:** Idle/walk/dwell review, deterministic routes, no obstruction or species-wide stereotypes. |
| UR03.3 | Community services and ambient life | Gameplay | UR03.1, UR01.2 | Local verified | Rest, provision merchant, expedition desk and non-reward civic interactions; add original ambient loops. **Gate:** No duplication, time abuse or solo/shared authority leakage; mute/transition works. |
| UR03.4 | Refuge integration gate | QA | UR03.2, UR03.3, UR02.4 | Local verified | Complete travel-rest-resupply-return journey with two clients where shared support exists. **Gate:** Visual captures, accessibility pass, route replay and NPC lifecycle tests. |
| UR04.1 | Lumenwater trail and landmarks | World | UR03.4 | Local verified | Build second traversable field module with underground stream, fungi, vistas and 6 points of interest. **Gate:** Path readability, collisions, map markers, safe optional routes, no mandatory darkness. |
| UR04.2 | Creature roster and encounter patterns | Combat | UR04.1 | In progress | Create 6 enemy archetypes with readable tells, counters and bounded server AI. **Gate:** All five starting kits and both advancement tiers; no unavoidable damage or farming exploit. |
| UR04.3 | Field notes, secrets and companion discovery | Gameplay | UR04.1, UR03.2 | In progress | Add 6 discoveries, 4 secrets, 2 candidate Chorlings using existing ownership contracts. **Gate:** Account/character scope explicit; replay-safe; local history never grants shared entitlement. |
| UR04.4 | Exploration and encounter gate | QA | UR04.2, UR04.3 | In progress | Independent native, browser and local two-client field expedition with performance capture. **Gate:** No path trap, offscreen runaway, forged reward or regional weather switch. |
| UR05.1 | Quest chain and optional stewardship | Narrative | UR03.4, UR04.1 | Local verified | Author 8 main beats and 6 optional quests with disputed testimony and practical community stakes. **Gate:** Branch flags validated; no lore contradiction, repeat reward or mandatory grind. |
| UR05.2 | Gathering, recipes and equipment | Economy | UR04.2, UR05.1 | Local verified | 8 materials, 12 recipes, 2 sidegrade equipment families, profession milestones and vendor sinks. **Gate:** Resource/coin conservation, drop rates, craft requirements and class viability audited. |
| UR05.3 | Durable authority and recovery | Multiplayer | UR05.2, UR04.3 | Local verified | Transactional mutations, idempotency receipts, restricted DB roles, reconnect and scoped persistence. **Gate:** Real isolated PostgreSQL concurrency, forged/replayed requests and failure rollback. |
| UR05.4 | Progression balance and economy gate | QA | UR05.3, UR04.4 | In progress | Measure full quest/profession path and solo/shared parity without mixing economies. **Gate:** No infinite loop or dominant mandatory gear; owner balance review; ledger evidence. |
| UR06.1 | Dungeon: The Lantern Vault | World | UR04.4, UR05.1 | Local verified | Author one dungeon with entrance, three distinct encounters, rest/rejoin anchor and exit. **Gate:** Party/solo route clarity, collision parity, no sealed exit, independent art review. |
| UR06.2 | Boss and encounter telegraphs | Combat | UR06.1, UR04.2 | In progress | Implement proposed Rootglass Warden with phase transitions, cover and non-color telegraphs. **Gate:** All callings viable; keyboard/touch; reduced-motion; deterministic phase and reset tests. |
| UR06.3 | Cooperative expedition and rewards | Multiplayer | UR06.2, UR05.3 | In progress | Private instance, party consent, reconnect/expiry, contribution eligibility and durable payout. **Gate:** Two authenticated clients, restart recovery, duplicate claim rejection and no cross-instance leakage. |
| UR06.4 | Dungeon certification gate | QA | UR06.3, UR05.4 | In progress | Complete dungeon from entry to return with full solo and shared journeys. **Gate:** No double payout, grief lockout, checkpoint regression or inaccessible telegraph. |
| UR07.1 | Cross-system regression and content freeze | Integration | UR06.4 | In progress | Exact SHA integration, full native/server/content/web tests, asset license and save contract audit. **Gate:** Zero unresolved critical/high defects; no unreviewed changes; evidence per test. |
| UR07.2 | Device, performance and hosted certification | QA | UR07.1, G03 | Blocked | Actual iOS Safari/Android Chrome, desktop browsers, real two-client multiplayer, bounded load. **Gate:** Physical phones pass; hosted exact build IDs; agreed budgets and 30-client staged cap. |
| UR07.3 | Recovery, promotion and rollback | Release | UR07.2, G02 | Blocked | Verify encrypted prod restore, migrations/RLS, feature flags, matched deployment and rollback. **Gate:** Owner-approved window; no data loss; successful rollback rehearsal; exact live manifest/health. |
| UR07.4 | 120% polish and launch decision | Integration | UR07.3, G01 | Blocked | Visual/audio finish, accessibility and player feedback; publish only after required evidence. **Gate:** All core and agreed polish checks accepted; post-release monitoring and release notes. |
| G01 | Lebellia LB15 closure | Release | — | Blocked | Close LB15 with compatible shared features and evidence; preserve existing flags. **Gate:** Final native/Web/hosted/physical checks; not presumed from local implementation. |
| G02 | Production recovery and database gate | Release | — | Blocked | Verified encrypted production archive + isolated restore including Auth, role checks, ledger 002–011. **Gate:** Owner-controlled credential and recovery tooling; exact ledger, restricted grants; no stale restore. |
| G03 | Matched multiplayer baseline | Release | G02 | Blocked | Synchronize verified client/server after safe migrations; M35 audit and authenticated journey. **Gate:** Render/Vercel exact reviewed commit, 4 region probes, save/reconnect and no errors. Revalidate current state. |

## Evidence log template

- ID / candidate SHA / source branch / build IDs:
- Changed paths / dependency review:
- Command / environment / date / exit code / report location:
- Native, Web, server, SQL, physical-device and hosted coverage as applicable:
- Failures / remaining gaps / rollback impact:
- Independent verifier / decision / owner approval if required:

## Status rules
- Planned: design only
- In progress: work underway
- Partial: pre-existing slice, not accepted
- Blocked: prerequisite unmet
- Implemented: reviewed code, not tested
- Local verified: exact candidate tests passed
- Hosted verified: live staging/production evidence
- Accepted: all required evidence and independent sign-off

**Release rule:** G01–G03 and all 32 core milestones must be accepted before expansion promotion. No data migration, production flag or paid service can be inferred from this plan.

## Wave I focused evidence — 2026-12-11
- UR00.1: Pinned source and M24/charter prerequisite audit completed; external Master GDD still unavailable.
- UR00.2: Reviewed regional route and authority contract in docs/underroot/route-contract.md; canon and implementation pending.
- UR00.3: Art/performance bible draft and live manifest byte baseline verified; device measurements and owner art review pending.
- UR00.4: Scoped swarm manifest, fixture contract and focused native checks; full native regression 539/539 passed; broader fixture gates pending.
- UR01.1: Godot 4.7.2: 72/72 focused checks; settlement rhythm PASS; read-only independent model review; no route entitlement. Full native regression 539/539; 0 failures.

## Wave II evidence - The Descent (2026-12-11)
- UR01.2: Pure charter proposal locally verified 133/133; UI, actual save writer and quest journal integration pending. Synthetic discarded proposals preserve input; actual failed-save rollback pending.
- UR02.1: Isolated 40 x 22 landing blockout: 430/430 geometry checks including swept capsule forward/return and boundary collision. 188 meshes, 12/0 lights, two 1280x720 renders. Live registry, world-coordinate allocation and server collision parity pending.
- UR00.3: Original procedural kit: lanterns, glowcaps, root arches, stone, water glints. Desktop-rendered standard/Lite; physical-device performance and final art/audio review pending.
- UR00.4: Wave I full native 539/539; Wave II focused 635/635 and two renders. Final integration gates remain open.

## Wave III evidence - The World Below (2026-12-11)
- UR00.1: Vault Narrative GDD and World and Multiplayer GDD reconciled against existing chapter constraints; external Google Drive Master GDD still not reviewed. No new canon locked.
- UR00.3: Rootside Refuge standard/Lite rendered blockouts and original Quiet Roots 16-second stereo OGG verified by FFmpeg; decoded peak 0.16918, loop boundary delta 0.00204. Human art/audio review and physical-device measurements remain pending.
- UR00.4: Wave III: 1085 focused checks and full native 539/539 passed. Default feature gate, actual native UI, save rollback, validation, reload, and standalone refuge geometry tested. External release tests pending.
- UR01.2: Native QA-only real charter UI and journal, actual save and reload, actual file-write failure rollback and prior checkpoint preserved. Enabled 23/23 and default-disabled 5/5. No shared authority or public release.
- UR03.1: Rootside Refuge standalone 40 x 26 blockout with Rest Hall, Provisions and Archive, 422/422 geometry checks; two 1280x720 renders, 101 meshes, 6 standard/0 Lite point lights. Interiors, gameplay region and server parity pending.
- UR03.3: Quiet Roots original ambient prototype generated and decoded; not connected to regional playback. Functional services, audio transitions, mute and human listening pending.

## Wave IV evidence - Roads Beneath the Roads (2026-12-11)
- UR00.3: Additional original procedural cave dressing and four rendered journey views; still early art, physical-device performance and final visual approval pending.
- UR00.4: Wave IV isolated journey 369/369 and four rendered playback/mute checks. Wave III full native 539/539 remains the latest full suite; Wave IV did not modify existing game modules.
- UR01.3: Separate native playable preview reads verified synthetic charter; three connected areas and discovery journal. Actual Lebellia onboarding and save integration pending.
- UR02.2: Reciprocal landing-refuge-trail transitions with proximity, revision, source and adjacency checks; 200 repeated transitions across two profiles. No live region registry or main game integration.
- UR03.2: Three provisional Rootside residents with visible figures, two manually selectable shift positions, proximity and original dialogue. No autonomous schedules or final canon approval.
- UR03.3: Quiet Roots audio loops across preview regions, graphical playback and mute verified, explicit cleanup. No main-game routing or functional merchant/rest services.
- UR04.1: Standalone Lumenwater Trail blockout, water and luminous vegetation, collision boundaries and four rendered journey views. No live map or encounters.
- UR04.3: Three optional field markers with unique session-only notes; repeated and remote interaction checks. No actual game save or companions.

## Wave V evidence - Echoes of the Deep (2026-12-11)
- UR00.3: Wave V: eight original surface-design garments on reused rig silhouettes, 64 color/depth sheets, 3840 paired frame positions; ten original projected pixel creature atlases, 1200 frames. Existing Blender rig source module missing; new geometry and final aesthetic approval pending.
- UR00.4: Wave V: 567 encounter + 369 journey checks, 936/936, two engine-rendered combat captures. Asset hashes, dimensions, clipping, alpha and depth independently validated. Latest full native remains Wave III.
- UR04.2: Six Underroot creature archetype atlases plus boss and three other-region creatures. Three field foes have session-only combat, telegraphs and temporary drops. Existing class kits, live spawns and server authority not integrated.
- UR05.2: Eight regional cosmetic concepts and four session-only material drops. No real crafting, item catalog, ownership, market or save grants.
- UR06.1: Separate native combat sandbox with field completion and proximity-gated Vault transition. Not a connected main-game dungeon or authored multi-room geometry.
- UR06.2: Rootglass Warden original atlas, three health-threshold phases, windup/recovery, dodgeable warning rings, cooldowns and single temporary reward; 567/567 combat checks. Five callings/two tiers, authored boss abilities, shared combat and balancing remain pending.

## Wave VI evidence - Integration (2026-12-11)
- UR00.2: Native QA route allocation and allowlisted registry registration for Landing and Refuge; guarded Northwatch charter entry, fixed weather and safe mainland save fallback. Shared protocol and coordinate agreement remain pending.
- UR00.3: Eight regional garments available to actual compositor through non-persistent preview API; three dressed frog NPCs in streamed Refuge. Ten new enemy atlases exposed via guarded Standard/Lite adapter. Final art and public catalog ownership pending.
- UR00.4: Wave VI final Standard and Lite each 923/923; default gate 5/5; main-game graphical capture 12/12; native full 539/539. Total 2402 checks, zero failures, no claim of independent unique cases. Physical devices and server certification pending.
- UR01.3: Real Northwatch expedition button and actual player movement in native QA world; mainland checkpoint and safe return. Tutorial, touch and accessibility review pending.
- UR02.1: Lower Survey Landing built through existing RegionStream at reserved native QA coordinates with real player movement and marked gates. Full authored geometry and server collision parity pending.
- UR02.2: Actual bidirectional Landing/Refuge travel via main game, 25 repeated round trips per graphics profile; proximity, default deny, shared gate loss, safe save/reload and no inventory change tested. Production registry remains unchanged; 100 round trips/reloads per final acceptance not yet demonstrated.
- UR03.1: Rootside Refuge streamed in actual main game with 3 dressed residents and interactable dialogue; main-game 1280x720 capture. Interior services, final environment art and regional minimap remain pending.
- UR03.2: Three provisional residents now display original patterned regional garments via real depth compositor. Full movement schedules, 8 residents, wildlife and canon sign-off pending.
- UR04.2: Actual enemy module exposes guarded atlas adapter for 10 new creatures in Standard/Lite with sampled atlas regions tested; no new main-game enemy spawn/AI or rewards. Existing combat sandbox retained.

## Wave VII - Hushbell Hollow (2026-12-11)
- UR00.3: Hushbell Hollow original haunted memorial district; three original surface textures and one spectral pixel sprite with three color variants; 350 meshes, 7 Standard/0 Lite lights, two actual renders. Niflheim mood reference only; no imported assets. Final organic art, device performance and human art review pending.
- UR00.4: Wave VII 270/270 focused checks including Standard, Lite, default and graphical integration; 40 round trips total, safe mainland saves and fixed fog. Full native 539/539 passed; total 809 checks across suites.
- UR02.2: Native guarded route chain now includes Hushbell Hollow beyond Refuge. Adjacency, skip denial, arrival direction, unload, actual movement, save fallback and shared gate verified. Public/shared travel not enabled.
- UR03.2: Three new provisional spectral residents with folklore dialogue and original sprite color variants. Hushbell is optional memorial district, not confirmation of afterlife canon. Full NPC schedules, new silhouettes and owner approval pending.

## Wave VIII - Deep Accord (2026-12-11)
- UR00.2: Six native QA regions with explicit reciprocal port graph and alternate Lebellia trade stair unlocked by temporary six-beat quest. Two sealed future links. Shared authority and durable unlock pending.
- UR00.3: Wave VIII: existing R1 Salamander sprite used for Marl; original Rat NPC, three creature atlases with 360 unclipped cells, 20 prototype item icons. Two main-game captures. New art is rough and needs full rigs, distinct silhouettes and environmental detail.
- UR00.4: Wave VIII 1041 focused checks across six native suites, full regression 539/539; total 1580 overlapping checks zero failures. Existing audio teardown warning corrected in fixture. Browser/device/shared certification pending.
- UR01.3: Actual native HUD objective points to next Deep Accord quest; cross-region text shown but distance currently zero when target is outside current map. Regional minimap and onboarding incomplete.
- UR02.2: Six streamed regions in loop; reciprocal proximity checks, locked shortcut denial and verified alternate Lebellia return at (401,0,18), actual walking and safe reload. No shared shortcuts.
- UR03.2: Marl Salamander springkeeper and Rook Rat surveyor now present in Silt Accord with distinct individual testimony. User approved species introduction, detailed canon/art still candidate; frog/toad remain playable.
- UR04.1: Lumenwater, Silt Accord and Brass Archive main-game guarded blockouts; branch graph, material sites, dormant machine and sealed links to Willowmere and Cloudgrove. Final nonlinear geometry and authored minimap pending.
- UR04.2: Bonewatch skeleton, Root Husk and Brass Revenant actual native enemy spawns behind additional combat flag; existing Enemy base/class damage and delayed circle attacks. Temporary material rewards once, unload removes actors. Boss candidate only, unique attacks and all-class/server testing pending.
- UR05.1: Six interlinked Deep Accord survey beats, two witnesses, gathering, lantern craft, unknown machine investigation and report. Actual native interactions and HUD; temporary, no durable journal or shared entitlement. Broader quest chain pending.
- UR05.2: 20 candidate items, 12 recipes, five weapon sidegrades, three armor pieces, eight materials; actual workbench UI and Rootglass Sabre craft verified, all recipes tested in fixture. No equipped stats, permanent grants, wearable models or shared economy.
- UR06.1: Brass Archive archaeological gallery added; Lantern Vault remains prior standalone prototype. Vault Custodian automaton catalog candidate, no new boss or multi-room dungeon implementation.


## Wave IX ? UNAA-XII (2026-12-11)
- UR00.2: Seven native QA regions, awakening-locked Mnemonic Annex, reciprocal graph and tested shortest-hop guidance; existing trade stair retained. No new public/shared shortcuts.
- UR00.3: Original four-frame UNAA-XII candidate sprite, distinct non-hostile compass chest and archival design. Actual game and chart screenshots; new archive chamber blockout. Full rig, audio, device art polish pending.
- UR00.4: Wave IX 1138 focused checks across seven suites, zero failures. Full native regression 539/539 passed; total 1677 overlapping checks.
- UR01.3: Actual Underroot minimap and seven-node route chart, objective points to reachable gate; locked annex shown. Chart is schematic, external exits and filters need further integration; device review pending.
- UR02.2: Seven guarded native regions including awakened-only annex; no off-graph route, reciprocal travel, old six-map quest and Hushbell regressions pass.
- UR03.2: Owner-approved UNAA-XII identity, friendly distinct from hostile automata. Rook repair-key dialogue, awakening, original animated sprite and four sourced memories; travelling follower not yet implemented.
- UR04.1: Mnemonic Annex quiet library chamber, actual native streamed route and guarded access; blockout only, broader network and final environmental art pending.
- UR05.1: UNAA-XII optional awakening after original six beats, four bounded archive records via physical interactions, save/reload in isolated QA save and archive UI verified. No global progression or shared entitlement.
- UR06.1: UNAA-XII awakens at Brass Archive; damaged index in new annex provides future plot clue without resolving old civilization or Bell origins. Actual Lantern Vault dungeon still outstanding.


## Wave X ? The Promise of Tomorrow (2026-12-11)
- UR00.1: Act II GDD establishes preservation dilemma and future Roads That Remember leads; no maker/age/Bell origin claim. Final source and owner canon review remain.
- UR00.2: Eight native QA regions, Vault requires four memory records, legacy region IDs unchanged, dependency-validated act save schema and gate-aware routing; shared authority pending.
- UR00.4: Wave X 2306 focused checks across nine suites, zero final failures; full native regression 539/539 passed; total 2845 overlapping checks.
- UR01.3: Updated regional objective and travel chart for eighth region and locked Vault; physical touch, large-text and reduced-motion certification outstanding.
- UR02.2: 100 actual Annex/Vault round trips, each with safe mainland checkpoint write/read; final game reload, no boss respawn after completion. Not 100 actual full reloads or all-route/device coverage; shared authority pending.
- UR04.3: Four-record gate, preservation choice, archive and act failed-write fault injection verified with intact prior checkpoint and retry. Isolated native scope only.
- UR05.1: Act II four sequential steps and two preservation choices implemented and verified; durable isolated save, no gear/coin/XP grant. Future dialogue effects planned.
- UR05.3: Native archive, act advancement and final choice failed-write rollback tested by blocking .tmp path; actual previous checkpoint retained and retry successful. PostgreSQL, concurrent replay and production recovery remain planned.
- UR06.1: Actual streamed Lantern Vault with three contiguous chambers, partitions, walkability and reciprocal entrance, locked until four records. Noncombat and separately gated combat paths. Visual blockout, no party/shared parity or independent final art review.
- UR06.2: Vault Custodian actual enemy spawn, provisional two-phase ring telegraph, existing Bellstaff ability damage and defeat signal verified. Fixture finishing damage used; not all-class balance or full encounter playthrough.
- UR07.1: Previous UNAA, Deep Accord and Hushbell focused regressions passed; full native regression 539/539 passed; total 2845 overlapping checks. No content freeze or shared/Web certification yet.

## Wave XI - Foundations of the Deep (2026-12-11)
- UR00.2: Wave XI unified native region eligibility for travel, scene construction and occupancy; explicit candidate JSON graph checked against native constants. Server-side travel validator is not connected to live presence or database.
- UR00.4: Wave XI: 788 focused native checks plus 539 full native checks, 1327 total overlapping checks; five separate Node test groups including two real loopback sockets with synthetic identities. Zero final failures.
- UR02.2: Wave XI hardened direct locked destination builds, revoked-region eviction even in eager mode, invalid port handling and safe fallback. Prior Wave X 100 round trips/checkpoints retained; full 100 reload and device acceptance still pending.
- UR02.3: Candidate server travel module uses trusted server state, exact request fields, protocol/revision, proximity, adjacency, charter/records and server-owned spawn. Five test groups including independent loopback sockets and reconnect with synthetic in-memory identity. No game-client handoff, authenticated production adapter, movement parity or durable transaction; external routes intentionally denied.
- UR03.1: Two physical walk-in cutaway interiors in Rootside Refuge: Rest Hall and Survey Archive. Solid walls/open doors, furniture, local minimap markers, actual player walks in and out in Standard and Lite; actual desktop render. Final organic architecture and collision/furniture polish pending.
- UR03.3: Rest Hall proximity-gated health/mana recovery, no coin/bag/gear mutation, dead/shared denied; combat guarded in code. Survey Archive offers local dialogue or UNAA archive after awakening. Merchant, original audio and shared services remain outstanding.


## Wave XII - Artistic Renaissance (2026-12-11)
- UR00.3: Wave XII: eight regional palettes and deterministic decorative dressing, reused original stone/wood/slate textures, four 9.6-second original synthesized looping themes and UNAA awakening cue. Measured 29 extra meshes Standard/16 Lite, no extra dynamic lights or collision. Final hand-authored art, longer soundtracks and physical device budgets pending.
- UR00.4: Wave XII nine focused native suites 1058 checks, zero failures. Full native regression 539/539 passed; total 1597 overlapping checks.
- UR03.1: Refuge textured architecture and surface materials, revised labels, existing two walk-in rooms retained; actual desktop screenshot. Organic architecture, furniture details and composition remain preliminary.
- UR03.2: Five named Refuge residents, two new NPCs Pip Reedstep and Jun Mossthread; ten named NPCs across Refuge/Hushbell/Accord. Two alternating positional schedules use matching dialogue locations and survive region rebuild; instant repositioning not walking animation. Existing regional garments reused, unique new species outfits pending.
- UR03.3: Actual Tiller Moss provisions window, two one-use temporary exchange offers; material conservation, repeated/remote/insufficient rejection and changed NPC location tested. Four regional synthesized loop families with mute/cache/transition checks. No permanent economy or shared services.
- UR04.1: Eight regions receive noncolliding visual dressing with distinct color palettes; Lumenwater and Accord surface textures improved. No extra dynamic lights. Actual detailed organic layout and more POIs still pending.
- UR05.2: Two temporary resource barter offers complement existing recipes and equipment catalog. Actual UI and conservation tested; permanent equipment stats and ownership remain unimplemented.


## Wave XIII - Arsenal
- UR00.4: Wave XIII 2927 focused checks plus 539 full native checks; 3466 total overlapping checks, zero final failures. Hushbell test teardown fixed and rerun clean.
- UR04.2: Distinct Bonewatch line, Root Husk disc, Brass Revenant ring and two-phase Custodian telegraphs; actual ring band/center and dead-source cancellation tested. All five starting kits damage real Revenant. Advanced-tier balance outstanding.
- UR05.2: 10 equippable regional items, 13 recipes, class eligibility, temporary ownership and stat modifiers, layered tint/armor visuals and actual workbench buttons/icons. All five starting kits tested. No permanent ownership or shared economy.
- UR06.2: Custodian variant atlas 120 cells and two distinct warning geometries. Actual Act II boss regression passes; fixture-assisted finish, final balance/rig outstanding.

## Wave XIV - The Roots Remember
- UR00.4: Wave XIV 1539 focused +539 full native =2078 overlapping checks; nine separate Node test groups, zero failures. Initial test fixture type error corrected; deliberate save failure warning expected.
- UR02.3: Candidate SQLite storage adapter with atomic server-state revision and request receipt, reopen, stale replay and injected rollback. Existing loopback socket contract separately tested. No authenticated game client or production connection.
- UR05.1: Six existing survey beats now persist in opt-in native QA journal; safe mainland checkpoint and re-entry preserve progress. Additional optional quests still outstanding.
- UR05.2: Crafted equipment, material gathering, barter, defeat IDs and equipped slots reconstructed from bounded local event journal, not serialized balances. Actual staff craft/equip/checkpoint/reload verified; no normal or shared economy writes.
- UR05.3: Opt-in native checkpoint persists replayable journal, rejects inconsistent balances and malformed/duplicate events; UNAA awakening and key use atomic, fault rollback tested. Candidate SQLite travel CAS and receipts proven in isolated tests, not actual PostgreSQL, production auth or economy integration. Journal is local validation, not authenticated proof; explicit checkpoints/normal saves, not automatic persistence of every interaction.


## Wave XV - The Navigator
- UR00.4: Wave XV 1760 focused +539 full native =2299 overlapping checks, zero final failures. Initial fixture node lookup and shared-transition scheduling check corrected. Deliberate save failure warning expected.
- UR04.3: Guarded UNAA-XII travelling companion and three separate discovery records across Willowmere, Cloudgrove and Lebellia; real interaction and archive UI, duplicate rejection, save rollback, no rewards. Eight-frame travel atlas derived from original asset. Candidate Chorlings, remaining secrets, final movement and shared scope still outstanding.
- UR05.1: The Roads That Remember playable native follow-up: three existing kingdom locations, either preservation choice, distinct dialogue and bounded observation/uncertainty. No new ferry/lift routes or ancient-origin reveal; optional stewardship and full quest chain remain outstanding.
- UR05.3: Three post-Vault discovery IDs validated against completed Act II and original memory, save rollback/reload and disabled/shared guard exercised. Companion runtime mode resets on reload. No live account entitlement, authenticated PostgreSQL or shared progression.

## Wave XVI - Closure and certification
- UR00.2: Wave XVI native graph frozen: eight existing IDs, all authored gate geometry and reciprocity checked in Standard/Lite. Nine isolated server candidate tests passed; production collision export, authenticated handoff and protocol integration remain.
- UR00.4: Wave XVI closure-only scope, four advisory reviews and 7-task ownership DAG; 4923 focused native checks and nine isolated Node test groups passed. Full 539 native suite last passed Wave XV; not rerun in XVI. Owner and independent signoff remain.
- UR01.1: Briefing rerun 72/72; original read-only predicate and eligible/ineligible cases preserved.
- UR01.2: 133 pure charter, 28 actual desk/journal and 5 default-disabled checks passed. Failed write rollback and actual reload exercised. Physical touch remains outstanding.
- UR01.3: Corrected conflicting closed-route instructions, added optional field advice for gates, rest, provisions and solo return; actual desk/journal text and entry button asserted. Touch, large text and reduced-motion review outstanding.
- UR01.4: Native ineligible and eligible entry exercised in certification and existing charter/integration suites; remaining onboarding accessibility, independent review and owner approval required.
- UR02.1: 430 standalone geometry checks plus integrated 176-check geometry suite across all 8 regions and both profiles; Landing swept capsule both directions, port floor/clearance, unique map centers, weather, graph reciprocity. Native scope only; server collision parity and owner acceptance remain.
- UR02.2: 1653-check certification passed 100 actual save/load_game cycles, mainland fallback and re-entry; charter, four memories and economy retained, all internal directed edges exercised with fixture-assisted positions. 1048-check legacy integration also passed. No optional pack dependency in native candidate; browser missing-pack recovery and shared save revision remain outstanding.
- UR03.1: 434-check Refuge geometry regression passes updated walk-in room expectations and solid side/back walls, 159 meshes and 8 Standard/0 Lite lights. Physical mobile and final art review remain.
- UR02.3: Nine isolated Node travel/store groups passed again. Synthetic SQLite receipts and loopback tests are not authenticated clients or production PostgreSQL.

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
- 5 locally verified, 18 in progress, 6 planned, 6 blocked; 0 Accepted. Original acceptance gates preserved.

## Wave XIX - The Living Underroot
- UR04.1: Wave XIX six labelled public POIs including spring, four hidden records, actual interaction prompts and map markers. Native Standard/Lite sampled capsule clearance and floor support, byte-identical static collision; native capture. Final art/mobile review pending.
- UR04.2: Wave XIX six regular actual candidate archetypes plus existing boss, distinct telegraph parameters, no silent basic strikes, safe counter and actual hit/cancel tests. All five kits and representative first/second paths tested via real advancement API and base casts. Three new foes no material reward; full signature balance and server AI outstanding.
- UR04.3: Wave XIX six public and four hidden observations in actual journal, bounded unique observe replay events with save/load, no normal rewards or ownership. UNAA smooth bounded breadcrumb following, no obstacle-aware pathfinding. Two candidate Chorlings and shared ownership contracts outstanding.
- UR04.4: Wave XIX native actual field expedition, geometry, encounter/replay and graphical capture; 811 field, 233 deep, 615 arsenal, 87 navigator, 63 persistence, 240 collision, 542 full native and 12 Node groups pass. Browser, independent reviewer, performance and two game clients remain pending.
- 6 locally verified, 18 in progress, 5 planned, 6 blocked; 0 Accepted. Original gates preserved.

## Wave XX - Progression and Economy
- UR05.1: Wave XX eight main beats tracked and actual native noncombat full chain completed, six optional stewardship activities with actual journal buttons, unique replay and save-fault rollback. No mandatory grind added; owner canon and independent review outstanding.
- UR05.2: Wave XX eight materials/13 recipes preserved, one/three/five craft profession milestones, four one-shot supply grants and two optional material donations. Individual recipe and five-craft route tested on cloned synthetic ledger; timing, vendor balance and full class viability remain.
- UR05.3: Wave XX real isolated PostgreSQL 16: 18 checks pass for two barter offers with synthetic identities, locked CAS, current/stale receipt, rollback, cross-account mismatch and restricted roles. No login adapter, live eligibility, comprehensive shared mutation contracts or hosted data.
- UR05.4: Wave XX native quest/profession conservation, 3841 focused native checks, 18 PostgreSQL checks and 12 Node groups; Full native selftest 542/542, zero failures. Shared parity, timed balance and independent owner review pending.
- 7 locally verified, 18 in progress, 4 planned, 6 blocked; 0 Accepted. Original gates preserved.

## Wave XXI - Lantern Vault
- UR06.1: Wave XXI three staged actual encounters in existing Vault chambers, rest shelter, return signage, reciprocal retreat/re-entry preserving stage, native collision byte-identical. Local verified; independent art and party route parity pending.
- UR06.2: Wave XXI actual static partition cover, noncolor counter text, both boss attack geometries and damage/counter tests, all five starting calling base casts against real boss. Fixture-assisted phase/finishing damage; full signature/advanced balance and physical touch pending.
- UR06.3: Wave XXI real isolated PostgreSQL 16 private-run membership, mutual consent, contribution bits, expiry, locked advance, restart recovery, rollback, restricted role, one-time candidate payout ledger. 37 checks pass; trusted synthetic identity/events, no real game client or live reward adapter.
- UR06.4: Wave XXI combat 176 and noncombat share 153 checks, five exit/re-entry roundtrips each, save faults/reload, geometry, economy/field/arsenal regression. 2345 focused native +542 full, 37 PostgreSQL and 12 Node groups. Real shared journey, physical device, independent balance and owner review remain.
- 8 locally verified, 19 in progress, 2 planned, 6 blocked; 0 Accepted. Original gates preserved.

## Wave XXII - Grand Certification (HOLD)
- UR00.3: Wave XXII verified hashes for 74 regional asset files and all 10 optional sidecars, measured short native Standard/Lite residency. Source declarations only; full license/art/audio and 20-minute device approval outstanding.
- UR02.4: Wave XXII 256 actual regional transitions in Standard/Lite, stable sampled node/resource counts and balanced region ownership; 100 actual reloads and 10 native optional-pack recovery checks. Actual 20-minute soak, browser Underroot and physical devices outstanding.
- UR07.1: Wave XXII frozen runtime c10d185 exact Web manifest, 3459 native checks, 55 PostgreSQL checks, 12 Node groups, desktop/mobile-emulated browser boot, asset/package hashes and release hold tests. No runtime edits. Full rights and independent review remain.
- UR07.2: Wave XXII exact local browser boot and short native memory/transition measurements. No actual physical phones, browser Underroot, hosted two-client or 30-client load evidence; blocked remains.
- UR07.3: Wave XXII disposable PostgreSQL economy/Vault rehearsals pass again and read-only artifact/acceptance audit returns HOLD. Real encrypted production restore, owner-approved window, migration ledger and matched rollback not done.
- G03: Wave XXII current public client 3b87185 and Render live 298287e confirmed, neither matches frozen runtime c10d185; public health request unavailable. Matched hosted authenticated journey remains blocked.
- 8 locally verified, 21 in progress, 6 blocked, 0 Accepted. Original acceptance gates preserved.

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
- Local verification advanced UR01.3 and UR02.3. 10 local verified / 19 in progress / 6 blocked / 0 Accepted. See DEEP_CLOSURE.md for fresh chapter evidence and residual gates. Original scope unchanged.

## Account and provision authority closure (HOLD)
- UR05.3 locally verified; 11 local verified / 18 in progress / 6 blocked / 0 Accepted. Real pooled account and native barter integration passed. Full server has two unresolved legacy timing failures; no release. See AUTHORITY_CLOSURE.md.

## Economy closure (HOLD)
- UR05.2 local verified; 12 local verified / 17 in progress / 6 blocked / 0 Accepted. Original scope unchanged; shared combat/economy balance and release gates remain. See ECONOMY_CLOSURE.md.

## Refuge wayfinding closure
- UR03.1 local verified: b220bb5; 448/448 geometry, 34 observed headless assertions before timeout, 20/20 separate rendered mobile-sized journey and four reviewed screenshots. Final label range/occlusion fixed; physical device and independent acceptance remain. No production changes.

## Refuge services closure
- UR03.3 Local verified; 5ddd034bb8c3f6e0f1040d4b89b5c205dd317827; 2681 service, 95 art/audio, 7 pooled PG incl 24 nested native checks, restart passed. Shared healing disabled, integrated and independent acceptance remain. 14/15/6; HOLD.

## Refuge integration closure
- UR03.4 Local verified; 022ee9e0c1d36ccc720251847a88adb559480192; native pair 31/31 each, PG 12/12, 1123 integration, 2681 service, 101 art/audio, 20 mobile-size render; original soundtrack workflow. UR02.4 endurance/browser and independent acceptance remain; 15/14/6; HOLD.

## Combat continuation (2026-12-12)
- UR04.2: implementation 466cdfe9230f41357ff535b6407f030edd002d0d. Live AI ring telegraphs now center on their source, not the player. 817/817 field and 1311/1311 arsenal checks pass; all 45 advancement branches and 180 granted art equip/resolution checks exercised, each branch lands a base attack on a real Brass Revenant. Node candidate 19 passed, 1 native fixture skipped, after offline lockfile dependency restoration. No shared server combat AI, complete signature/foe matchup balance or independent acceptance. Status remains In progress; 15 local verified / 14 in progress / 6 blocked / 0 Accepted. No new milestones or production changes.

## Combat and audio continuation II (2026-12-12)
- UR04.2 candidate 2404884fa9f00419eba1de97c174a57f762f97b3: authored Lanterns Over Lumenwater loop and three shape cues, fixed fade-out, 109/109 art/audio and 817/817 field; all 45 advancement branches x six archetypes = 270 real base-cast fixture matchups, 180 granted art loadout resolutions, 1537/1537 arsenal. Bounded server AI with parity checks, collision/leash, frozen warnings and server hit events; opt-in controller reads committed snapshots and isolates instances. 26 Node pass, one native OIDC skipped; real shared combat HP, defeat/rewards, client presentation and complete signature balance remain open. Seven-task Studio Swarm manifest validated; coordinator executed work, no independent agent invocation. Production untouched; no new milestone. Count remains 15 local verified / 14 in progress / 6 blocked / 0 Accepted.

## Breadth-first sprint (2026-12-12)
- Candidate aad70a4a8ab72a2194dc61ee562c110b9097d74b: four original regional tracks cover eight regions; 115 art/audio checks passed. Private server session health, hit resolution, downed mutations and recovery: 8 focused encounter tests, 27 Node regressions passed, one native OIDC fixture skipped. No persistent HP/reward writes or production changes. Four actual independent Codex sessions launched in detached worktrees at 4c2f972, all exceeded their 145s execution cap during inspection and delivered no changes; receipts preserved in underroot-breadth-20261212. No independent QA signoff. All milestone IDs and statuses preserved: 15 locally verified, 14 in progress, 6 blocked, 0 accepted. Next breadth pass should use narrowly scoped patch-first workers and separate local regression lanes, not count timeouts as delivery.

## Breadth-first swarm II (2026-12-12)
- Candidate f96ae54505ed20f8322a4dbc37a57ef058fac39e: three actual patch-first Codex workers delivered scoped files in 55-69s, no timeouts or out-of-scope files; worker Godot launcher failed, coordinator corrected economy test type inference and verified both Godot suites. Private server basic attacks, enemy HP, cooldown/range/revision/collision checks, native sprite/telegraph/HP view and attack input. Gleamcoil and Wayroot field-note discovery leads, no ownership or payouts. New read-only tracker audit validates canonical 35 IDs and flags G01/G02/UR07.4 missing evidence. 28 Node passed/1 skipped native OIDC, 9 focused encounter tests included; 817 field, 115 art/audio, 43 economy, 19 native view, seven discovery cases and six audit selftests passed. No combined authenticated shared combat journey or independent acceptance. Preserve production gates and count 15 local verified / 14 in progress / 6 blocked / 0 Accepted. Receipts and logs in underroot-breadth02-20261212.

## Breadth-first swarm III (2026-12-12)
- Candidate ba9d4bc08809796b1f933c53e631416554a20b89: three patch-first workers delivered scoped code in 82-144s; coordinator verified worker Godot tests using working executable, corrected initial integration type-inference error and reran. Original Gleamcoil/Wayroot bounded decorative models now stream with local field-note discovery and never grant ownership. Session-only actual damage contributions, hard 30-participant cap and duplicate socket replacement; five starting calling matrix across six field enemies. 31 Node tests pass, one native OIDC skipped; 820 field, 19 native view, 73 Vault contract, companion model smoke, six audit selftests pass. No durable payouts or complete authenticated shared Vault. Seven existing milestone evidence rows advanced, no status changes. Canonical totals 15 local verified / 14 in progress / 6 blocked / 0 Accepted. Production unchanged; no public promotion or release certification. Logs/receipts under underroot-breadth03-20261212.

## Sixteenth local verification — UR04.3 (2026-12-12)
- Candidate 6e37ffdd599ba976e21b7413595d180e0f60658b: private authenticated field-note and companion ownership receipts; both original Chorlings reachable through server-authoritative notes, position, account/character scope and revision checks. 57 disposable PostgreSQL checks plus database restart; two actual native signed clients each 12 checks and 5 enclosing database checks, one eligible claim and one forged local journal denied. 820 native field checks, companion smoke, 33 Node tests passed (one pre-existing native OIDC test skipped; separate signed pair passed). Normal inventory and quest ownership untouched. UR04.3 now Local verified, dependent UR03.2 and UR04.1 already Local verified. Totals 16 local verified / 13 in progress / 6 blocked / 0 Accepted. Production and independent acceptance gates unchanged. Other shared combat/durable cooperative rewards and Vault journeys remain outstanding. Logs under underroot-m16-20261212.

## UR04.3 deep closure pass (2026-12-12)
- Candidate dfa1a3b793c1c55e3e0323b73372435cb3ce39a4: replaced seeded eligibility fixture with actual walked journey from an empty server journal. Both native clients have intentionally forged local notes; eligible player walks all ten sites, sees field descriptions, earns both Chorlings, checks unique owned models and reconnects with exact state (83/83); second player cannot forge ownership and reconnects (16/16). Server pair 9/9 checks, exact 12 vs 1 mutation receipts; mainland inventory and quests unchanged. Database 57/57 plus two-session CAS and restart recovery, native/SQL parity, 820 field checks, two companion smoke suites, 34 Node passes/1 legacy native OIDC skipped. Readable dialog and owned labels integrated, stale state explicitly rejected. Local verified remains 16/35, independent acceptance and production migration/normal roster equip-assist not authorized by private candidate. Evidence logs under underroot-m16-deep-20261212.

## Milestone 17 accelerated swarm (2026-12-12)
- Base 916ff4a; three isolated Codex workers via SentinelX/Studio Swarm (ledger 178.4 s, view 164.3 s, tests 91.8 s), all exit 0 and scoped. Go provider not available in CLI; no Go worker used. Candidate 4df7fc48b1bcb21606a022ef45716c8ccb907142. Coordinator corrected worker target mismatch, stale replay, revision CAS, locking, and validated strict state shapes. 29/29 real signed WebSocket/PG checks with two participants and outsider; three durable stages, two unique private reward receipts, replay, reconnect, expiry, denied forged damage; actual PostgreSQL restart and privilege gate passed. Native view smoke and 73 Vault contract checks passed, 38 Node passes/1 legacy OIDC skipped. Broader native field run timed out after 80s and was not counted. Fixture positions staged, not a walked native journey. No shared boss AI/telegraphs/vitals, production migration, inventory grant or external acceptance. UR06.2 prerequisite still open; UR06.3 remains In progress, 16/35 locally verified. Evidence under underroot-m17-swarm-20261212.

## Milestones 17 and 18 accelerated combat and certification wave (2026-12-12)
- Base d82a0e5. Three isolated Codex workers via SentinelX/Studio Swarm returned scoped patches: native pair (175.4 s), boss view (180.9 s), balance source tests (109.9 s). No OpenCode Go worker invoked. Candidate 495f20bd8f5ec14e99e7a20d435d521dde822fab. Coordinator implemented durable per-run clock/cast geometry, member HP/recovery, serialized private movement/travel, read-only actor and health projection. 325 controlled runtime PostgreSQL calling checks over all 15 kit/stage matchups, 20 hazard checks, 29 authenticated WebSocket checks and actual PG restart/permission checks passed; 42 Node passes/1 legacy OIDC skipped; 73 native Vault contracts and actor/state smokes passed. Native pair harness added; initial compile errors in actor and return assertion corrected, final compile check passed. Full authenticated walked pair completion not yet confirmed. No fresh complete solo journey, final field regression, normal inventory grant, production migration, physical device or external approval. UR06.2 and UR05.4 dependency gates remain; UR06.3 and UR06.4 In progress; 16/35 locally verified. Logs under underroot-m17-m18-swarm-20261212.

## Cooperative closure and capital handoff (2026-12-12)
- Vault candidate 315d57cee333b92455f39fcd5d9a0b16d2d57324: 45/45 checks for each native client, 10/10 PG, restart, 7/7 pacing, 325 calling and 20 hazard checks. UR06.3 now Local verified; production acceptance and upstream dependencies remain. Two 176-check controlled solo runs are not unassisted journeys. Capital candidate c66b236484e50afdfe0fd5526f82f519fcf47230 saved separately; defer wider city work until Underroot closes.

## Underroot-only closure sweep (2026-12-12)
Fresh native charter 37, geometry 176, field 820, economy 174 checks passed. Initial economy fixture mismatch corrected without game rule changes. UR06.2 local combat verification recorded from real PG and native pair plus solo cover/phase evidence. All six release blockers retained with explicit evidence gaps; no production activation. Candidate 3409ed65a56f091faa122356bf652bd1e1c73a2a.

## Exterior narrative handoff (2026-12-12)
Owner directed development toward Great Plains and beyond, leaving remaining Underroot certification tracked without artificial closure. Candidate 6c14d996ec7a62f56e5eb3acbe53c9a5e6771cd4 adds Outer Watch and Windgrass Reach, seven ordered witnesses, actual reciprocal gates, original music and bounded native save records. 100 story +31 frontier +98 exterior contract +57 integrated native journey checks passed. See GREAT_PLAINS_GDD.md. No new Underroot milestones; 18 local verified, 11 in progress, six blocked.
