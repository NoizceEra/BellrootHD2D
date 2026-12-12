# Lebellia — The City of a Thousand Chimes
## Capital worldbuilding guide and production roadmap (LB00–LB15)
**Date:** December 11, 2026 • Wave VI • Development branch / owner review
**Dependencies:** [Narrative GDD](NARRATIVE_GDD.md), [M24 convergence](M24_STORY_CONVERGENCE_TREATMENT.md), [Living World specification](LIVING_WORLD_EXPANSION_SPEC.md), [city implementation contract](LEBELLIA_CITY_SPEC.md), [species approval gate](SPECIES_ART_APPROVAL_GATE.md).
**Decision boundary:** The owner chose Lebellia as the capital-scale hub and asked for retroactive narrative integration and another species. The charter, age-related details, proposed native mouse homeland and names in this guide are working creative proposals. Existing game mechanics and established canon take precedence. No new playable species, universal monarchy, final cosmological explanation, paid feature, or production enablement is authorized by this guide.

## 1. Role in the universe
Lebellia is the **capital of the known road network**, not the capital of existence. It occupies a broad inhabited junction of the Living Realms, where roads through the trunk and neighboring branches converge. A large bell in its plaza calls travelers and announces civic gatherings. It is an ordinary civic instrument, not the Great Bell. Local bells can preserve or restore a regional song without settling the origin or nature of chronology.
The Great Tree is existence; the Great Bell orders the succession of moments and ages. The Fracture allows uncertain echoes and misplaced evidence to appear. Lebellia is valuable because its people cooperate while disagreeing, not because it knows the true history of the universe. Its archives cannot resolve the age count, Great Bell creator, Fracture cause, the Unrung, or Beyond. Kingdoms and their peoples are not subjects of the capital merely because they use its roads. Cloudgrove's tie/free decision remains entirely its own.

### Player promise
A familiar place to return to after unfamiliar places. Meet friends, consult an atlas, assemble parties, prepare gear and provisions, compare recovered witness accounts, bank or trade when the actual services are available, and depart on your own terms. No mandatory capital tutorial that supplants Chimecross, no capital-exclusive power grind, no globally centralizing every regional profession, and no teleport that trivializes first exploration.

## 2. Proposed history — three layers of evidence
| Period | Writer-side proposal | What a player may hear |
|---|---|---|
| Before the civic charter | Old crossings served local travelers. Their precise dates are unknown. | A weathered marker predates the present gate, according to one surveyor. Another disputes the reading. |
| Charter of Open Roads | Independent settlements agreed to maintain a safe road home; the central plaza grew into a council and market. | Warden Bellin quotes the charter's promise. Steward Talla describes a seat for visitors without allegiance. |
| Growth of the city | Embassies, workshops, inns and archive grew around roads and trade. | A repaired wall overlays older masonry. Ledgers have incompatible calendars. |
| Present / Fracture | Routes are interrupted and contradictory records are accumulating. The council needs Bellkeepers to observe and help, not impose a single timeline. | After the Chimecross rain returns or four bells ring, Wren can direct the hero to the archive. After M24 the repaired crossing is acknowledged. |
| Future | New branches may become accessible after their own regional discovery stories. | A frontier scout lists unverified reports, not confirmed new maps or portal destinations. |

The city's founding date is deliberately unresolved, and the charter is a local political tradition. No absolute ages are assigned; NPCs' claims remain attributed testimony. The current campaign's first resolution is still Chimecross's restored crossing. Lebellia is the launch point for later stories, not a retcon that makes Wren's original goal irrelevant.

## 3. People and cultures
| Population | Current role | Design guardrail |
|---|---|---|
| Frogs/toads | Existing playable Bellkeepers; established frog residents also staff the four outer wards and streets. | Many occupations and beliefs; not inherently orthodox or heroic. |
| Turtles | Current development city stewards and visiting Reedgate culture; established Orra/Hesh continue their own regional roles. | Long-cycle testimony is an individual's view, not biological destiny. |
| Owls | Current development archivist/guide visitors; Cloudgrove remains independent. | A scholar can be wrong or disagree; preserve the tie/free decision. |
| Mice (candidate) | Proposed engineers, surveyors, bakers, couriers and traders. Tuck, Penny and Mallow are art-review candidates, not live NPCs. | Existing species approval gate applies; no unlock or species-wide assigned class. |
| Others | Fox, salamander, beetle and future peoples may arrive through distinct homelands and stories. | Art-only until separate review; do not list speculative populations as established canon. |

Mouse concept: **the Brassleaf Warrens** (working name), a network of root-side tunnels and small workshops that developed measuring instruments, route markers and durable ledger cases. Some families moved to Lebellia to repair and run instruments; others stayed in their own communities. Tuck is a surveyor who trusts measured distances but cannot date every relic. Penny is a baker interested in hospitality, not politics. Mallow is a courier who prefers oral route knowledge to a perfect chart. These three individuals have different goals and disagreements. Proposed future reveal: an envoy finds two incompatible versions of a passage manifest; players restore a route instrument, then compare the records without declaring either age definitive. Do not introduce these names into runtime dialogue until owner art and world-introduction approval.

Art pipeline: reuse the actual Blender mouse rig and Bellroot 15×8, 80-pixel cell contract. Wave VI R2 surveyor has distinct modeled tunic, brass lens, belt, satchel and compass; six distinct walk frames per direction. Additional candidate baker/courier use independently modeled clothing and carried tools. Store review assets under art/reviews/lebellia_mouse (excluded from Web export); no registration. Review native-scale front/back/profile, walk/action/hurt, portrait and engine appearance before explicit sign-off. Record silhouette/wardrobe changes and approval separately.

## 4. Physical city and services
Current map 144×132 world units (19,008 square units), center (420,0), x=348..492, z=-66..66. Twelve wards plus Grand Bell Plaza. 39 architectural shells, 13 service NPCs, four ambient frog residents on short authored circuits. The 46.7% footprint increase preserves the old center and access points. Ring road, outer towers and public pavilions are scenic geometry; all building footprints match the server. Atlas generated from content/regions/lebellia.json, not manually maintained coordinates. Existing shared city capability stays default off.
| District | Current slice | Planned full experience |
|---|---|---|
| Grand Bell Plaza | Guide, charter, atlas, civic bell | Event stage, gathering seats, party recruiting, return point |
| Crown Bastion | Council steward, saved political callbacks | Court/assembly interior, independent embassies, chapter quests |
| Rootsong Archive | Charter testimony, journal and recovered evidence count | Readable archive interior, historical collections, optional discoveries |
| Guild Quarter | Existing verified guild UI | Physical guild hall, public guild finder, party formation |
| Bellmarket | Existing server merchant, optional marketplace | Auction hall, central bank service, receipts/recovery, stall art |
| Artisan Row | Existing verified cooking/crafting | Distinct workshops, profession commissions, no Fen bypass |
| Lantern Gardens | Calendar and physical season props | Rotating activities and bounded rewards, gardens and stage |
| Wayfarer Gate | NPC travel, timetable, parked caravan | Boarding platforms, traveling caravan animation, reciprocal transit |
| Hearth Quarter | Existing companion UI | Inns, lodges, tamer/evolution services and companion art |
| Embassy Walk | Envoy and outer ward | Delegations, culture-specific quests, actual visitable embassies |
| Caravan Exchange | Quartermaster and outer ward | Manifests, staging, future regional supply jobs |
| Northwatch Terrace | Scout and outer ward | Expedition notices, boss reports, frontier unlocks |
| South Commons | Host, two public pavilions, outer ward | Social seating, newcomers' help, festivals and low-cost respite |

## 5. Story journey and retroactive integration
- Act I: Chimecross remains home, existing Wren objectives/rewards unchanged. Wayfarer gate is optional level-one access; guide explicitly sends newcomers back to finish local duties when ready.
- Rain returned: Wren's existing success dialogue adds a capital invitation. Guide recognizes the existing done flag, not a second quest completion.
- Four bells: Wren invites the player to bring observed accounts. Guide recognizes chorus; the Great Bell is still unresolved.
- After M24: capital recognizes the repaired crossing using the original finale completion predicate. The capital does not grant the old XP or change the ending.
- Optional city chapter **The Charter of Open Roads**: visit Guide, Crown, Archive in any order. Each records one testimony through existing local save flags with failure rollback and duplicate guard. 3/3 marks completion; no rewards, no currency, no compulsory gate. Archive exposes only discovered evidence; Council uses actual saved tie/free acknowledgment.
- Later chapters: help a visiting envoy solve a concrete route problem, compare a region's two accounts, repair local instruments, then open a future route through its own acceptance contract. No locked cosmic resolution in the city.

## 6. Connections and growth
### Current network
Chimecross gate and Skipper Lotte, Cloudgrove ferry steward, Willowmere charter marker give free inward capital passage. Outbound NPC route checks retain attuned mainland waystones and the existing fare, Cloudgrove level 8 / 40 Chimes, Willowmere level 12 / free, Chimecross free. Routes are local travel; compatible shared servers reconnect using existing region/character rules. No server-side travel entitlement claim. Old-client checkpoint returns to Chimecross. Lantern Caravan's *actual* route remains Chimecross ↔ Reedmarsh; the capital's exchange yard is staging, not a new timed route.
### Future route contract
Every new regional link needs: unique stable region ID, lore classification, geographic/chronological distinction, discovery prerequisite, explicit fare and source, arrival coordinates and return route, collision parity, client/server capability, compatible save mapping, region-specific quest identity, social instance and access rules, readable map icon/route label, rollback/reconnect/old-client tests, mobile/desktop acceptance. Public social spaces and private instanced dungeons remain separate. Do not authorize a destination merely because an NPC mentions it or because an illustration exists.
Proposed regional bands: Living Realms (settlements and guild routes), Upper Realms (Cloudgrove and future branch kingdoms), Root Realms (expedition routes after discovery), disputed echoes (investigation-first, no actual portal until owner approves cosmology and implementation). No fast travel to unknown places; future distant realms can have their own smaller hubs with reciprocal access.

## 7. Dedicated milestone ledger
Statuses are evidence-based, not percentages.
| ID | Deliverable | Current state / acceptance |
|---|---|---|
| LB00 | Charter, history, species and route governance | Guide written; owner canon review |
| LB01 | Capital foundation and streaming | Wave V implemented; local smoke and server sockets |
| LB02 | Expanded outer wards, atlas, ring road | Wave VI implemented; layout parity + reachability + native scene |
| LB03 | Retroactive story and local charter chapter | Wave VI implemented; save, idempotence, prior quest/choice tests |
| LB04 | Reciprocal established-world connections | Chimecross/Cloudgrove/Willowmere inward and established outward routes implemented; rendered device and actual shared journey acceptance open |
| LB05 | Species production and owner approval | Mouse R2 assets + portraits; full review and owner sign-off outstanding |
| LB06 | City interiors and skyline polish | Architecture shells + pavilions; enterable rooms, accessibility and visual acceptance open |
| LB07 | Living streets | Four ambient circuits; more residents, schedules, seating, lighting and audio |
| LB08 | Guild/social center | Existing service panels; actual guild hall, party board and moderation/capacity |
| LB09 | Market, bank and workshops | Existing authoritative merchant/craft and optional escrow UI; physical counters, bank, live escrow recovery and role checks |
| LB10 | Festival and factions | Calendar/props; server-validated activity loop and faction missions |
| LB11 | Caravans and regional supply | Existing timetable/prop and exchange; actual boarding, moving models and bounded supply economy |
| LB12 | Boss expedition board | Preview-only Colossus; actual encounter/vitals/replay-safe payout required |
| LB13 | Historical archive and discovery network | Personal recovered observations; historical ownership ledger, shared secrets, achievements and privacy |
| LB14 | New branch/kingdom onboarding | Registry contract, proposed Brassleaf Warrens; art and canon approval, authored map and QA required |
| LB15 | Release candidate | Full native/server/web, two rendered clients, physical phones, hosting migrations/backups/RLS and explicit promotion |

## 8. Living World dependency matrix
LW10: expanded geometry, save/scene/compatibility and export evidence; physical mobile and hosted acceptance outstanding. LW11: reciprocal established kingdom travel, ring road and exchange staging; actual animated regional caravan and supply economy outstanding. LW12: charter chapter and seasonal garden; actual repeatable server festival activity and additional faction quests outstanding. LW13: separate tested boss kernel and capital noticeboard remain unplayable; do not award combat rewards until authoritative combat integration, telemetry and idempotent payouts pass. LW14: archive links only actual recovered observations plus existing searchable collection; historical ledger and shared mysteries outstanding. LW15: marketplace expiry maintenance worker, explicit independent default-off flag, bounded batch and drain; hosted escrow/account retention and two-client marketplace UI/restore acceptance outstanding. No claim of total LW completion or production deployment.

## 9. Acceptance and operations
Preserve the frog campaign, Cloudgrove politics, Willowmere level gate, solo/shared currency separation, save compatibility and server authority. No new paid infrastructure. Run content and Web checks; native test on isolated scratch saves, server socket tests with disposable repository, actual rendered PC/mobile playtest and Web export below 100 MiB. Use the same isolated development branch; no force pushes. Record observed evidence and unresolved failures. Production remains unchanged until explicit approval.

## 10. Wave VI evidence (2026-12-11)
- City scene 33/33, final after facade and mosaic refinements; geometry test validates all 13 service locations and >13,000 connected walkable integer cells. Focused server 12/12, including authenticated position/merchant and expiry maintenance tests.
- Native full 539/539 before final cosmetic-only refinements; rendered native city five locations plus overview at 1280×720 before final mosaic/material changes. Compatibility renderer reported unsupported depth-of-field warning (existing engine behavior); final scene smoke and Web export passed.
- Three independently modeled Blender 5.2.1 R2 costumes rendered, 360 populated 80×80 cells, six distinct walking frames in all directions for each, three 48×48 portraits and review board. Older R1 gait had only three distinct frames; R2 corrects it. No species registration/approval.
- Web package 97,514,050 bytes (93.00 MiB), below 100 MiB. Full server first run 218/219 due to existing timing-sensitive 10 Hz snapshot test (observed seven moving snapshots in one second during concurrent rendering); isolated rerun of exact assertion passed without threshold modification. Fresh isolated full rerun pending.
- Maintenance worker flag BELLROOT_MARKET_MAINTENANCE_ENABLED=1 requires shared world and marketplace enabled; one batch of up to 20 every 60 seconds per process, no overlap, safe counters and shutdown drain. Uses existing transactional expiry path; no hosted enablement.

## Wave VII — living settlements and Heartroot visual direction

Owner requested multiple visual/ambience refinement passes and replacement of the oversized central bell with a living tree. The Heartroot is the local civic landmark, not the literal Great Bell or a resolved claim about the World Tree's origin. Small civic bells remain. Client and server reserve the same 12-by-12 central footprint; district layout, travel, stewards and existing stories remain intact.

Four implemented passes: (1) monumental Heartroot with roots, canopy, civic bells and social seating, revised atlas/minimap and lore; (2) historic facade textures, window mullions, timber bands, awnings, stone footings, taller crown towers, lanterns, arches and planted streets; (3) 16 additional capital, 4 Chimecross, 6 Cloudgrove and 4 Willowmere cosmetic pedestrian circuits with staggered phase, regional garden details and lightweight motes; (4) five original 48-second stereo soundscapes with fades, followed by rendered comparison against Chimecross and a further bark, mosaic, flower-batch, planter and side-elevation refinement. Regional scene-owned props unload with their respective destinations. Existing named NPCs and authoritative economy unaffected; ambient people are not new quest or trade authorities. Reedmarsh/wetland uses its own soundtrack, not a newly authored settlement crowd.

Evidence: final native city/settlement smoke 40/40; dedicated server tests 4/4; regional audio smoke passes (exit-time resource warnings remain); final rendered captures include Chimecross, Willowmere, Cloudgrove, six capital street locations and overview at 1280x720. Earlier Wave VII Web export 99,066,706 bytes; final cosmetic revision requires its own export confirmation. Original synthesized Ogg soundscapes are reproducible from tools/build_settlement_soundscapes.py (NumPy and ffmpeg), no third-party audio samples. Original art props reused from the Bellroot pipeline. No new paid services or hosted changes.

Open gates: physical mobile/render performance, true positional audio and persistent profession/day-night schedules, custom arrival illustration, interactive city interiors, full LW quest/boss/caravan acceptance and release promotion. Decorative pass is an art-direction checkpoint, not final capital parity certification.

## Wave VIII — expansion handoff
See [Lebellia and Underroot expansion ledger](LEBELLIA_UNDERROOT_EXPANSIONS.md). Cozy original audio R2, smoother staggered resident cadence, and gated read-only Northwatch expedition briefing extend LB07/LB14 without adding new travel or reward authority. Completion and deployment remain evidence-based.

## Wave IX — civic gameplay
LB06/LE04: three enterable local rooms (Hearthroot Inn, Charter Hall, Rootsong Reading Hall), stable door and return positions, readable records and local residents. LB10/LW12: optional seasonal three-station civic trails and a persistent four-season journal album; no shared rewards. LB13/LW14: local historical gear album, actual held versus previously recorded designs, save rollback and filtering. See [Lebellia and Underroot expansion ledger](LEBELLIA_UNDERROOT_EXPANSIONS.md) for verified evidence and remaining shared release gates.


## 11. Wave XI LB00-LB15 evidence matrix (2026-12-11; isolated candidate)
This ledger distinguishes *implemented*, *tested locally*, and *accepted for production*; the owner's 120% target is a quality aspiration, **not** a certification percentage. Base: `502a3a1` (Wave IX `856f75c` plus Wave X escrow audit), development branch `agent/lebellia-lb00-lb15-20261211`. Original integration and production branches remain untouched. Master GDD and species owner sign-off were not available for this run. Do not claim LB16 readiness until LB15 closes.

| ID | Observed state and engineering evidence | Remaining hard acceptance |
|---|---|---|
| LB00 | Capital governance/uncertain histories and charter guide written, preserves Great Bell ambiguity and independent kingdoms. | Cross-check Master GDD and explicit owner canon/species sign-off. |
| LB01 | Streamed capital and unload lifecycle implemented; historical city smoke. | Full current native and device acceptance; perf profiling. |
| LB02 | Twelve wards, 39 shells, Heartroot atlas and ring-road geometry; historical parity/smoke. | Physical mobile reachability, accessibility, collision parity on actual final candidate. |
| LB03 | Local Charter of Open Roads testimony, saved flags, rollback and existing story decisions; historical checks. | Cross-save migration and branch replay on final release build. |
| LB04 | Established Chimecross/Cloudgrove/Willowmere reciprocal travel in local client. | Actual authenticated shared journeys, old-client, reconnect and rendered mobile. |
| LB05 | Three mouse review costumes/portraits, six-direction? Rig contract uses **eight** directions with 15 frames. Review only; not registered. | Visual owner approval, species rights/canon and runtime sprite/playback testing. |
| LB06 | Three entered capital-local rooms, guild/inn/archive furniture and exit/streaming smoke from Wave IX. | Shared interior authority, accessibility and real-device acceptance. |
| LB07 | Sixteen civic resident circuits and original 48s stereo soundscapes, regional unload. | Local listening, audio mix/loop, physical-device FPS and actual occupational/daypart scheduling. |
| LB08 | Guild services exist, Charter Hall is local-only; server social modules separate. | Real shared guild hall with verified membership, safe cap/moderation and two-client tests. |
| LB09 | Existing merchant/crafting/bank interfaces; LW09 default-off marketplace and `502a3a1` escrow **read-only** consistency audit. | Hosted escrow recovery, database restore, restricted roles, two-client transaction conservation and actual physical counters. |
| LB10 | Four seasonal physical displays and saved local three-station civic trails; shared calendar read-only. | Server-issued optional festival/faction activity receipts and anti-replay, guild/non-guild tests. |
| LB11 | Existing two-stop read-only Chimecross/Reedmarsh caravan timetable and static capital staging. | Moving vehicle/boarding, participant authority, route combat disconnects, economy/conservation and phone tests. |
| LB12 | Preview-only Mossbound Colossus schedule and in-memory encounter; Wave XI exposes bounded internal eligibility and explicit reward authority denial with regression tests. | Real combat adapter, telegraph UI, payouts under durable receipt transaction, two-client and restart acceptance. |
| LB13 | Local archive, personal equipment album in Wave IX. | Shared historical ownership ledger, privacy and reconnection tests; never backfill unknown ownership. |
| LB14 | Northwatch read-only Underroot survey and proposed Brassleaf. | Approved canon, complete map/route/collision/save/shared contracts; no phantom travel. |
| LB15 | Previous Wave IX native 539/539, server 219/219, Web 94.30MiB are *historical*; Wave X fresh server 222/222. | **HOLD**: full final candidate native/server/Web/mobile, matched live client/server, authenticated two clients, migration/backup/restore, restricted RLS, rollback, actual physical phone tests. |

### Wave XI implementation and release discipline
- `multiplayer/server/world_lw_boss_lifecycle.js`: added internal `proof()` and `creditSummary()` development inspection, consistent bounded participant counts and *explicit* `reward_available:false`, `receipt_authority:false`. Does not create any endpoint, grant loot, or enable encounters. `test/lb12_boss_readiness.test.js` validates defeat and epoch reset, participant copy isolation and reward nonauthority; focused subset 13/13 passed locally.
- No live schema changed, no production feature flags, no production route added; all acceptance gaps above stay open until demonstrated.
- Saved work is a discrete isolated commit and may be reviewed/merged only after appropriate final regression evidence. The owner's later LB16 work is deferred until LB00-LB15 have evidence-based approval.

- Wave XI **full server regression** passed 224/224, exit code 0, 117627 ms. Content validator: CONTENT_CHECK_PASS revision 521b2c56e4cbddfb (51 items, 35 recipes, four shared regions). City native smoke was separately launched; record actual outcome before claiming native acceptance. No hosted launch or production schema migration.

- Native capital civic smoke after importing Godot 4.7.2 resources: normal on-demand streaming **75/75 PASS**, exit 0 (9s). Earlier run with `--qa-eager-rooms` failed four room cache/streaming assertions because eager QA mode retains streamed rooms; that flag is not the standard production configuration. First run before import timed out with missing generated `.godot/imported` resources; fresh Godot headless `--import` completed with exit 0. The two expected negative save rollback tests emit warnings by design. These checks do not substitute for physical phone testing or Web export certification.

- LB06 boundary hardening: `scripts/interiors.gd::at()` now restricts room identity to the actual finite 12x9 room footprint rather than treating every coordinate on an unbounded southern strip as a room. `tools/capital_civic_smoke.gd` adds three regression assertions (valid room, far-away south, outside width). Final headless Godot civic smoke **78/78 passing**, normal on-demand streaming, exit code 0. Two deliberate save-failure rollback checks emit warnings as expected; no changes to stable room IDs or doors. Shared interior instances and physical-device acceptance remain open.


## Wave XII — shared civic vertical slices, 2026-12-11 (isolated branch)
Source: `agent/lebellia-shared-civic-wave12-20261211` from `d01a641`. This is **tested development**, not proof that LB00-LB15 are complete or release-ready. No production flags, schema migration or monetization changed.

- **LB10 / LW12 shared civic activity:** `world_lw_festival_activity.js`, `world_living.js`, `world_presence.js` and `scripts/world_living_view.gd` implement the first authenticated server-observed, three-station seasonal trail on the existing **Chimecross** shared map. Checks proximity, stage order, strict message keys, UUID account and selected character, week boundary, cooldowns and a 512-account cap. The Field Notes UI displays progress and offers an in-range activity button. Server controls reward status: none. Flag: `BELLROOT_SHARED_FESTIVAL_ENABLED=1`; default **OFF**. Progress is per-server-instance and is erased on restart or UTC season change; this is NOT durable cross-server Lebellia festival completion.
- **LB11 / LW11 caravan:** deterministic 3D lantern cart rendered from a server-validated short scenic path on the two existing Chimecross/Reedmarsh maps. Client estimates progress using server timestamps. Optional station-proximity, open-window, cooldown-gated `living_caravan_board` reuses the existing reciprocal region transition without trusting client coordinates. Flag: `BELLROOT_CARAVAN_BOARDING_ENABLED=1`; default **OFF**. Scenic cart cannot provide unstated transport or rewards. Outstanding: broader route economy, crash/reconnect, moving NPC/baggage authority and actual device playtest.
- **LB12 / LW13 Colossus:** `world_lw_boss_bridge.js` uses the pre-existing authoritative shared combat engine, known 600 HP arena and scheduled windows, validates selected character and target schema, server-owned hit/vitals, and fixed repeat-safe `boss:mossbound_colossus:<epoch>` reward key through existing verified-character reward service. Flag: `BELLROOT_SHARED_COLOSSUS_ENABLED=1`; default **OFF**. Simulated three-character defeat and one-payout-key tests pass. The reward adapter currently uses best-effort settled callbacks and does **not** yet provide a recovery queue after database errors; do not enable in production before persistent receipt, failure/retry and two-client tests. Future boss-specific telegraph art remains open.
- **LB13:** existing private snapshot reflects *currently held* gear/companions, not permanent ownership history. No new lifetime collection migration or misleading backfill; still OPEN.
- **LB15:** targeted server tests, Godot client Field Notes checks, capital civic smoke and headless native selftest passed; see current run logs. Fresh full import on an isolated checkout first crashed with Windows access violation `3221225477` after large asset reimport under concurrent workload; serialized retry passed, and native smoke passed. Hosted authentication/DB backup and RLS, two physically rendered live clients, actual phone touch, Web package size and rollback gates remain OPEN. No live deployment.

### Wave XII hold points
Do not identify this as a complete **Lebellia capital** multiplayer festival: only Chimecross shared-world region is in the active server content catalog. A capital-specific authoritative service still requires matching client/server region contracts, independent map and world-state gates. Keep `BELLROOT_SHARED_FESTIVAL_ENABLED`, `BELLROOT_CARAVAN_BOARDING_ENABLED` and `BELLROOT_SHARED_COLOSSUS_ENABLED` disabled in production. Verify failure/retry, migration/restore, two-client and cross-platform synchronization before release; do not advance to LB16 solely from these slices.

### Verified Wave XII test and artifact checkpoint
- Focused LB10/11/12 tests: shared civic trail, server protocol, collision-safe moving caravan, boarding, and three-player Colossus simulation passed. Boss receipt keys use existing `awardLiving` / PostgreSQL mutation receipt handling for verified characters, but a hosted restart/retry test was **not** performed.
- Godot 4.7.2 asset import recovered on serialized second run after initial access violation. New native client scene smoke **8/8 PASS**, capital civic smoke **78/78 PASS**, full headless native `--selftest` returned **0 failures** (exit code 0, 133 seconds). Both intentionally failed-save rollback checks emit warnings as expected.
- Web export using local cached templates returned exit 0 and `build/qa/wave12-web` package totals **98,882,402 bytes (~94.30 MiB)**, below 100 MiB. No actual browser, touch device, hosted database or authenticated two-live-client certification performed.
- Content manifest validation returned `CONTENT_CHECK_PASS` revision `521b2c56e4cbddfb`. Complete Node regression final recount is recorded separately after the last LB11 boarding addition.
- No production flags were switched on and no new SQL migrations were applied; live client/server compatibility has not been established. LB00-LB15 remain under acceptance review; LB16 is not started.

- **Final combined server regression after boarding and boss changes:** 235/235 PASS, exit code 0, 111361 ms. New Godot client interactive smoke 8/8, capital civic 78/78, native comprehensive selftest 0 failures, content manifest PASS, and Web local export 98,882,402 bytes. This is a safe local development checkpoint, **not** hosted multiplayer/physical mobile certification. The three new server feature flags remain default-off.

## Wave XIII — Lebellia capital authority and durable release closure (2026-12-11, isolated candidate)

**Scope:** branch `agent/lebellia-closure-wave13-20261211` derived from Wave XII `a669546`. The source is candidate-only; no live server migrations, production environment variables, Web promotion, or canon/species sign-off were performed.

### Implemented and tested development slices
- **LB10 — actual shared Lebellia festival:** `multiplayer/server/world_capital_civic.js` replaces the default-off capital civic socket stub only when `BELLROOT_CAPITAL_FESTIVAL_ENABLED=1`. Its three server-side stations correspond exactly to the existing Godot `capital_festival.gd` markers at (382,32), (420,14) and (420,52), verified with authoritative collision. Uses `living_state`/existing Field Notes interface; no shared ecology, enemy, harvest, coin or XP. An authenticated two-socket local integration verifies independent account progress, reconnect restoration and forged-field denial. The existing old-client capital fallback and noncombat guarantees remain in place.
- **LB10 — durable three-step shared festival progress:** new `world_lw_festival_repository.js`, migration `schema/010_festival_discoveries.sql`, `world_lw_festival_activity.js` hydration/atomic advances and `world_living.js` persistence wiring. Transactions check ownership, active account, exact festival week and selected character. Invalid/replayed/out-of-order calls cannot mint progress. Storage failures leave the client reward-free; server cache is bounded without blocking visitor 513 from using durable storage. Existing Chimecross shared trail uses the same backend. Flags default OFF.
- **LB12 — persistent boss obligations and replay-safe reconciliation:** new `world_lw_boss_claim_repository.js`, `schema/011_boss_reward_claims.sql` and `world_lw_boss_bridge.js` recovery. On server-owned defeat, eligible selected-character claims are stored first; the previously existing deterministic reward receipt is committed before the claim is marked paid. On reconnect or retry a pending claim can be settled without a second payout. Tests simulate failed reward callbacks and a restarted server. Production boss remains OFF. Full proof of a host crash occurring *before* claim insertion, real Render restart, RLS and backup/restore awaits a hosted stage; do not claim end-to-end durability without that.
- **LB13 — permanent first-discovery gear archive:** `world_lw_discovery_repository.js`, schema 010 and guarded mutations to the existing economy. First legitimate new gear acquisition is inserted transactionally on purchase, craft or trade. Sales do not erase history; repeat acquisitions do not duplicate. It does not guess past ownership, grant items, award currencies or backfill existing starter kits. Verified-character collection state shows history vs current holdings when `BELLROOT_DISCOVERY_HISTORY_ENABLED=1` and schema is migrated. Flag default OFF.
- **LB15 — local tests:** the new two-socket capital integration, real pg-mem SQL stage and boss claim flows, sale/rebuy collection conservation and predecessor Lebellia socket tests passed in focused runs. Fresh whole Node regression and release Web/native evidence should be recorded below on completion. Historical Wave XII Web and native successes are not automatically Wave XIII release certification.

### Release gating and recovery procedure
- **Before any promotion:** receive LB00 canon and LB05 art/species approval; verify authorized backup restore against disposable PostgreSQL; check the restricted `bellroot_server` role is non-superuser and lacks BYPASSRLS; verify `anon` and `authenticated` have no privileges on the new tables. Neither SQL script has been applied by this wave.
- **Candidate staging:** apply schema 010 then 011 to a disposable staging database only, audit their grant/RLS policy results, and verify full server database tests, authenticated two-client flow, account switching, crash after payout before mark-paid, expired festival week, private access, legacy clients and regional collision. No downtime on main without completed acceptance.
- **Candidate flags, all OFF by default:** `BELLROOT_DISCOVERY_HISTORY_ENABLED`, `BELLROOT_CAPITAL_FESTIVAL_ENABLED`, `BELLROOT_SHARED_FESTIVAL_ENABLED`, `BELLROOT_SHARED_COLOSSUS_ENABLED` and `BELLROOT_CARAVAN_BOARDING_ENABLED`. Do not enable any against an unmigrated database; do not enable the boss without documented payout/retry and audited observed operator controls. LB09 market escrow remains its own independently gated subsystem.
- **Pre-release:** run same-commit Godot 4.7.2 headless selftest, capital/native smoke, server regression, signed Web export under 100 MiB, real rendered desktop and mobile touch QA, server/client version matching, confirmed Render health and Supabase restricted-role/backup/restore. Validate Vercel deployment and rollback before toggling any traffic.
- **Rollback:** disable flags immediately before reverting client/server. Preserve schema and pending boss receipts (never delete unredeemed obligations to conceal a failure). Re-run legacy gameplay and document exact failed gate. Any suspected duplicate or insufficient reward settlement must be reconciled from immutable mutation receipts, not client-supplied balances.

### Open acceptance; LB16 trigger
LB14 still needs the canon-approved Underroot/Brassleaf branch and its matching local and shared map/travel contracts. LB06/LB08 require shared interior/guild hall and real social-capacity acceptance; LB09 requires hosted escrow migration/restore and market conservation; LB00/LB05 require owner approval. LB15 remains **HOLD** until actual live-host and physical-device evidence is supplied. **LB16 has not started** and must not be marked started just because LB10–LB13 code passes local tests.

### Verified Wave XIII checkpoint — final native and server candidate evidence
- Before the final UI polish/additional crash-acknowledgment case, full server regression **249/249 passed**, exit 0, 118101ms. Afterward, the latest targeted final tests for crash-between-reward-and-ack, capital festival, real local two authenticated sockets, transactional purchase/sale discovery and restart hydration passed **13/13**, exit 0. A final complete rerun should be used for final release certification if code changes again.
- Fresh isolated Godot 4.7.2 import **succeeded**, exit 0. New capital Field Notes smoke **8/8 PASS**, original Wave XII Field Notes caravan/festival smoke **8/8 PASS**, capital civic story/room/festival smoke **78/78 PASS**. The two deliberately forced-save failure cases emit expected rollback warnings and still pass.
- The full native `--selftest` and Web export are separately launched and must have their actual outcomes recorded; do not promote until verified.
- This wave is a **GitHub candidate checkpoint only**. No migrations were applied to production; no paid resources or live changes. LB16 **has not started**.

### Wave XIII completed local verification (2026-12-11)
- Fresh Godot 4.7.2 import exit 0 (166.53s); native full `--selftest` exit 0 (133.38s), **zero failures**. This is not physical phone certification.
- New native Lebellia capital Field Notes smoke **8/8**, pre-existing caravan/festival Field Notes smoke **8/8**, city civic festival/interiors smoke **78/78**; all exit 0. The civic suite intentionally exercises two save-failure rollback warnings and confirms no state loss.
- Full authoritative Node server suite **249/249 PASS** (first Wave XIII complete run, exit 0). The final appended boss lost-acknowledgment scenario plus festival/collection/socket-focused tests passed **13/13** after this run; a full fresh rerun after that test addition remains optional for further staging.
- Content catalog validation `CONTENT_CHECK_PASS`, revision `521b2c56e4cbddfb`.
- Local Web release export succeeded, exit 0. Files in `build/qa/wave13-web` total **98,882,594 bytes (~94.30 MiB)**, below the 100 MiB budget. Actual device/browser interaction and production deployment remain unverified.
- Implementation/verification evidence demonstrates LB10–LB13 candidate systems, but **does not certify LB00–LB15 complete**. Explicit remaining release blockers: hosted Supabase restricted-role/migration + backup/restore, real Render/Vercel matched deployment, browser/physical mobile and rollback tests, guild/interior/marketplace and LB14 canon approval, owner's LB00/LB05 art decisions. Flags OFF and no production changes. **LB16 not started.**


## Wave XIV — capital occupational rhythms and room conversations (2026-12-11)
- Candidate branch `agent/lebellia-wave14-rhythm-20261211` is based on published Wave XIII `346ef63`. The original checkout and Wave XIII worktree are untouched.
- **LB07:** sixteen existing capital ambient residents now use role-specific duty, outbound walk, rest and return cycles (56–96 seconds), phase-staggered by resident index, driven by a monotonic local session clock. On scene reload they resume the session phase rather than resetting the circuit. Routes remain the authored two-point segments and non-capital residents keep the existing rhythm. No persistent calendar, new weather, server state, collision, or service authority.
- **LB06/LB08 local flavor:** Hearthroot Inn, Charter Hall and Rootsong Reading Hall hosts now offer optional proximity-based conversations. Each is distinct and reinforces existing hospitality, independent kingdoms and uncertain history. No save mutation, faction enrollment, quest, item, XP or currency reward; shared interior membership and real multiplayer acceptance remain open.
- **Verified:** fresh Godot 4.7.2 import exit 0; post-integration settlement rhythm smoke PASS (eight role profiles, 240 samples each, continuity/segment bounds, negative time and phase checks); native capital civic smoke **100/100**, exit 0 (16 occupation checks plus three prompt and no-save-change conversation pairs). Expected negative save warnings and existing resource cleanup warnings were observed at exit. Full native selftest was launched separately; its result must be recorded before claiming final regression acceptance.
- No production flag, schema, currency or deployment changes. Physical mobile, hosted multiplayer, owner canon/species approval and LB15 release gates remain open. LB16 has not started.


## Deferred capital deepening (owner direction, 2026-12-12)
Underroot closure takes priority. Resume Lebellia after Underroot, not as new Underroot milestones. Build wide and deep: expand the city footprint where useful; give each building a distinct purpose, silhouette, interior, occupants and appropriate services; add district NPCs, quests and connected civic stories; build authored stalls, vendors, barrels, crates, signage, shop displays, seating and street details. Integrate all four species and official armor without bypassing playable-species gates. Preserve existing routes, charter testimony, economy authority and Lite budgets. Start with a building-by-building inventory of all 39 existing buildings, identify shared assets vs bespoke interiors, and require real interactions and district walkthroughs before claiming closure. Current population/armor candidate c66b236484e50afdfe0fd5526f82f519fcf47230; 674 wardrobe checks, 48 streamed Lite-city checks, route catalog 24 Standard/12 Lite passed. Standard-mode scene and owner art review remain.
