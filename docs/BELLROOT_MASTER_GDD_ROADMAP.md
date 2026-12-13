# Bellroot — Master GDD, Roadmap & Milestone Tracker
**Revision 2.0 | 2026-12-12 | Owner-directed canon and integration baseline**

> This is the active project control document. Historical ledgers retain detailed requirements and evidence; do not maintain competing active completion totals. Supersedes the reconstructed December 12 Revision 1.0 where scope differs. The original Google Drive GDD has not been independently reconciled; unresolved historical canon remains open.

## 1. Vision and product architecture
**Every world has a song. Every age has an echo.** Bellroot is a cozy, mysterious HD-2.5D fantasy action RPG: small heroes in a vast lived-in universe, exploring, fighting, crafting, helping communities and recovering history. The Great Tree concerns the architecture of existence; the Great Bell concerns chronology and succession. Local civic bells are not the Great Bell. Regional weather is fixed, not player-switchable. Keep mysteries of the maker, Fracture, Unrung, XII and Beyond unresolved unless the owner approves an answer.

There are TWO product tracks, not three independent games:
| Track | Definition | Boundary |
|---|---|---|
| A — Main story: The World Tree Saga | Finite narrative RPG, Chimecross through the Great Plains | Great Plains is the final chapter; first fox contact begins it, not ends it. |
| B — Outer Realms | The persistent MMORPG aspect of Bellroot: ongoing stories, cooperative exploration, living economy, world events and new destinations | Continues after the Great Plains finale. Living World is a system layer of Outer Realms, not a separate third product. |

A player should retain their character and meaningful choices through the handoff, subject to authoritative identity and progression rules. Never import arbitrary client-owned XP, inventory, receipts or story flags into shared authority. Core campaign completion is finite; the MMORPG is an evolving world with its own continuing stories and release gates.

## 2. Main story — The World Tree Saga
| Chapter | Story purpose | Current scope |
|---|---|---|
| I — Chimecross | Awakening, Wren, Rain Bell, sluices, Warden, homecoming | Existing playable foundation |
| II — Inner Realms | Cloudgrove, Reedmarsh, Willowmere, Amber Fields, Glasswater Shore, Emberdeep, Starfall Heights, Silent Root; bells, witnesses, cultures | Existing regional arcs and stewardship; optional paths remain optional |
| III — Lebellia | Crossing convergence, capital, three charter testimonies, Northwatch | Existing capital and charter candidate |
| IV — Underroot | Lower Survey Landing, Rootside Refuge, Lumenwater, buried Accord routes, UNAA-XII, Lantern Vault | Six survey beats, crafting, four records, Preserve/Share choice |
| V — Great Plains | First contact with Rowan, revelation of exterior watch, lantern-road survey | Outer Watch (four contacts) and Windgrass Reach (three contacts). Proposed exact ending: durable final waystation report, then choice-aware epilogue and credits. |

Owner-approved boundary: Great Plains is the final main-story chapter. The precise existing waystation ending is the implementation interpretation for this revision; deepen its presentation or encounters without moving the boundary. Rowan opens the chapter. The validated complete Windgrass record depends on the ordered Outer Watch record and prior Vault/charter prerequisites. First-contact-only preview saves retain records and continue the chapter; do not revoke valid XP, inventory, services or travel. Preserve and Share keep equivalent knowledge and eligibility. Optional commissions and level-100 progression never gate the campaign. The epilogue is replayable after a successful checkpoint, with no extra reward or forced replay.

Canon: owls knew about the exterior; turtles and owls protect the interior, while owls, foxes and automatons cooperate outside. Do not imply universal betrayal or species-wide morality. Frogfolk/toads are starting playable anchors. UNAA-XII is a knowledge keeper and navigator, not a conventional combat pet.

## 3. Outer Realms — MMORPG and continuing story
Briarwood Commons (squirrels) and Highwind Ridge (ravens/falcons) are the first post-campaign territories. Native prototypes already provide ordered contacts, provisions, commissions, reputation and safe checkpoints. They are NOT a certified persistent MMORPG. The Great Plains remains accessible as a transition region and revisitable social/economic hub.

Future story hooks are approved as possibilities, not established facts: other UNAA-XII-like entities or related automatons may be found on distant lands, islands or off-world locations. Their designation, relationship, origin and capabilities remain to be authored and approved; never canonize the existence of copies, a universal network, their maker or the meaning of XII just from the hook. New realms can introduce distinct communities, cultures, travel modes, discoveries, story arcs, gear, enemies and cooperative adventures. No automatic flight or playable species unlock. Off-world areas require independent route, lore and technical design.

Living World systems belong here: settlements, faction reputation, festivals, caravans, world bosses, professions, banks, marketplace, housing, guild halls, social systems, companion evolution, collections and cooperative expeditions. Main story remains completable without participating in repeatable online events, trading or guild obligations.

## 4. Gameplay and artistic contracts
- Explore → discover → fight/assist → gather/craft → improve calling/companions → restore community → unlock journeys.
- Five starting callings: Bellstaff, Bow, Blades, Hammer, Windhook. Level 100 is the target unified ceiling; preserve existing early XP curve and power. Frozen core uses 50, expanded candidate 100. 255 authored class-local actions (40 foundational, 180 signatures across 45 branches, 25 Outer Mastery, 10 Frontier techniques) are portfolio counts; not all equipped simultaneously. Cross-training and talents remain bounded; balance actual equipment and content across levels 1–100.
- Readable windups, dodges, damage geometry, role-specific cast/impact cues, five calling visual identities, ultimate effects, short weapon trails and reduced-motion alternatives; never sacrifice authoritative hit timing for art. Standard/Lite budgets and non-color warnings.
- Chorlings, tamers, awakening, gear, region-specific crafting, stewardship, finite rewards and repeatable expeditions. Keep currencies/items conserved, one-time receipts idempotent, economic authority server-owned. Cosmetic gear grants no hidden power.
- HD-2.5D pixel actors in 3D environments, original or cleared assets, storybook parchment/Briarhand direction, unique regional silhouettes, cozy original lo-fi music. Review actual eight-direction motion, facing, atlas alpha, collisions, audio mix, rights and accessibility. Maintain original asset and music-generation source manifests.
- Lebellia: 12 wards, 39 existing architectural shells, three enterable civic interiors; deepen building purposes, functional shops, barrels, stalls, furnishings, NPCs, schedules and quests without discarding existing work. LB16 not yet authorized/started in inspected ledger.
- Regional wildlife: native isolated exclusive waves for Chimecross, Cloudgrove, Willowmere, Lebellia, Underroot and Great Plains. Merge actual tested sprites, encounter definitions, loot and dodge cues; no claims based on concept art alone.

## 5. Technical architecture and release contracts
Godot 4.7.2 client; GitHub source; Vercel web; Node multiplayer on Render; PostgreSQL/Supabase persistent authority. Bellroot.fun is the public entry. Native QA mode is isolated; explicit flags and disposable saves are not public launch configuration. Shared-world release requires authenticated character ownership, validated movement and collision, proximity, combat, rewards, receipts, rate/quantity bounds, reconnect/restart, role isolation and secure recovery. Optional packs, streaming and Lite rendering preserve gameplay and accessibility.

No production migration or feature activation before encrypted backup, isolated restore with Auth/roles, schema compatibility, matched client/server content/protocol and verified rollback. Promotion requires exact build SHA and artifact hashes, native/server/content tests, staging browser journey and actual supported device acceptance, measured performance/capacity, credits/licensing and owner sign-off. Do not bypass feature gates or represent staged deployment as public availability.

## 6. Active closure tracker — use these existing IDs, not new milestone families
| ID | Requirement | Status at this revision | Evidence / next acceptance |
|---|---|---|---|
| C01 | Narrative and campaign continuity | Revised boundary locally verified | 70 epilogue checks across both choices, 23 guidance and 102 Windgrass contract checks. Full unassisted campaign remains C02. |
| C02 | Complete campaign journey | Partial | 23 early chapter-chain checks using controlled positions/defeat signals; 76 walked Underroot checks from level-24 fixture; join earned character to complete Great Plains with ordinary play |
| C03 | Combat and progression balance | Partial | 255 action VFX census, 180 signatures, mastery/borrowed casts; verify all five callings, earned gear, bosses and level 1–100 curve |
| C04 | World/technical stabilization | Partial | Streaming, touch, save, collision evidence; exact integrated candidate, actual 20-minute soak and physical/browser QA open |
| C05 | Multiplayer integration | Partial / hosted gate open | Authenticated local transport and cooperative/DB tests; match live client/server, test real accounts, field authority, persistence and capacity |
| C06 | Grand polish and release | Revised epilogue locally verified; production open | 70 revised epilogue/recovery checks, prior 200 C06 historical checks; real device, attribution, recovery, staging and deployment |

Completion vocabulary: Planned; Implemented; Local verified (relevant exact-scope local evidence); In progress; Blocked (named dependency); Accepted (all applicable original requirements, dependencies and independent/owner review); Released (exact deployment verified). Acceptance and release are distinct. Do not sum overlapping roadmap families or use test assertion totals as completion percentages.

## 7. Portfolio milestone crosswalk (historical IDs remain stable)
| Family | ID | Recorded implementation / status |
|---|---|---|
| Original | M01–M10 (each) | Original definitions unverified; recover scope or approve retrospective criteria |
| Original | M11 / M12 / M13 / M14 | Cloudgrove history / witnesses / Reedmarsh / safe passage: historically shipped |
| Original | M15 | Save/touch/Lite native evidence; devices open |
| Original | M16 / M17 / M18 / M19 / M20 | Amber / Glasswater / Emberdeep / Starfall / Silent Root: implemented first slices |
| Original | M21 / M22 / M23 | Professions / first-clear dungeons / companion accessibility: implemented pilots, balance/acceptance open |
| Original | M24 | Crossing climax locally verified; no longer final campaign chapter |
| Original | M25 | Historical RC1 deployment, full certification open |
| Shared | M26 / M27 / M28 / M29 | Living Grove / resilience / cooperative harmony / connected readiness: engineering slices |
| Shared | M30 / M31 | Authoritative combat / private expeditions: substantial engineering, M31 live server deployment historically recorded |
| Shared | M32 / M33 / M34 / M35 | Social / economy / living world / alpha: candidates; hosted release HOLD |
| Renaissance | REN01–REN05 | Stability / combat / customization / ecology / environments: implemented slices |
| Renaissance | REN06–REN10 | Audio / skills / professions / Willowmere / housing: implemented slices |
| Renaissance | REN11–REN15 | Social events / endgame / narrative / Studio / release: implementation evidence, acceptance open |
| Living World | LW00 | Release boundary and contracts established |
| Living World | LW01 / LW02 / LW03 / LW04 / LW05 | Resting Garden / merchant economy / boss kernel / recognition / calendar: candidates, full shared loops open |
| Living World | LW06 / LW07 / LW08 / LW09 / LW10 | Forms / secrets / collections / escrow / hardening: local and staged engineering evidence; marketplace default-off |
| Living World | LW11 / LW12 / LW13 / LW14 / LW15 | Caravan / festival / Colossus / collections / release: partial candidates; full authority/hosted acceptance open |
| Capital | LB00 / LB01 / LB02 / LB03 / LB04 | Governance / streaming / wards / charter / routes: candidate; canon, device and shared acceptance open |
| Capital | LB05 / LB06 / LB07 / LB08 / LB09 | Species art / interiors / streets / guild / services: local slices; review, shared interiors and role gates open |
| Capital | LB10 / LB11 / LB12 / LB13 / LB14 / LB15 | Festivals / caravans / boss / archive / onboarding / release: candidate systems; actual authority, approved canon and production open |
| Capital | LB16 | Deferred; not started in inspected ledger |
| Shared World | SW01 / SW02 / SW03 / SW04 | Presence / accounts / movement / combat: deployed or local slices; matched journey open |
| Shared World | SW05 / SW06 / SW07 / SW08 | Persistence / community / readiness / scaling: foundations, acceptance and future capacity open |
| Visual | V01–V09 | Palette / environment / wardrobe / UI / VFX / architecture / arrivals / cartography / QA: implemented slices, exact device/visual acceptance open |
| Refinement | R1–R9 | Reliability / identity / gear / rhythms / lore / community / collection / Studio / operations: candidate slices, final acceptance open |
| Performance | P1–P9 | Release audit / startup / assets / streaming / packs / entities / diagnostics / QA / scaling: candidate architecture, recovery/endurance/device gates open |

The source ledgers retain each original ID's full acceptance criteria. This crosswalk groups identical maturity levels rather than inventing missing definitions. Track A primarily uses M01–M25, relevant Renaissance/Underroot and C01–C06. Track B primarily uses M26–M35, SW, LW and expansion content; capital, visual, refinement and performance serve both.

## 8. Underroot formal evidence tracker
The original 35 gates are preserved; earlier first-contact tests do not automatically certify the revised Great Plains ending. The exact statuses below are copied from the tracked JSON, not promoted merely because development continued.

Counts: 10 In progress, 19 Local verified, 6 Blocked. None Accepted.

| ID | Original requirement | Status |
|---|---|---|
| UR00.1 | Canon and source audit | In progress |
| UR00.2 | Route and content contracts | In progress |
| UR00.3 | Art, audio and performance bible | In progress |
| UR00.4 | Vertical-slice plan and test harness | In progress |
| UR01.1 | Northwatch expedition briefing | Local verified |
| UR01.2 | Expedition charter and quest journal | Local verified |
| UR01.3 | Route preparation and onboarding | Local verified |
| UR01.4 | Briefing vertical-slice gate | In progress |
| UR02.1 | Lower Survey Landing geometry | Local verified |
| UR02.2 | Bidirectional travel and checkpoint | Local verified |
| UR02.3 | Shared region authority and handoff | Local verified |
| UR02.4 | Streaming and entry slice gate | In progress |
| UR03.1 | Rootside Refuge blockout and interiors | Local verified |
| UR03.2 | Residents, wildlife and local culture | Local verified |
| UR03.3 | Community services and ambient life | Local verified |
| UR03.4 | Refuge integration gate | Local verified |
| UR04.1 | Lumenwater trail and landmarks | Local verified |
| UR04.2 | Creature roster and encounter patterns | In progress |
| UR04.3 | Field notes, secrets and companion discovery | Local verified |
| UR04.4 | Exploration and encounter gate | In progress |
| UR05.1 | Quest chain and optional stewardship | Local verified |
| UR05.2 | Gathering, recipes and equipment | Local verified |
| UR05.3 | Durable authority and recovery | Local verified |
| UR05.4 | Progression balance and economy gate | In progress |
| UR06.1 | Dungeon: The Lantern Vault | Local verified |
| UR06.2 | Boss and encounter telegraphs | Local verified |
| UR06.3 | Cooperative expedition and rewards | Local verified |
| UR06.4 | Dungeon certification gate | Local verified |
| UR07.1 | Cross-system regression and content freeze | In progress |
| UR07.2 | Device, performance and hosted certification | Blocked |
| UR07.3 | Recovery, promotion and rollback | Blocked |
| UR07.4 | 120% polish and launch decision | Blocked |
| G01 | Lebellia LB15 closure | Blocked |
| G02 | Production recovery and database gate | Blocked |
| G03 | Matched multiplayer baseline | Blocked |

## 9. Release baseline and branch convergence
Audit on December 12: public web manifest 3b87185 (HTTP 200); remote GitHub main b4219e7; Render service live deployment record 298287e (health request timed out). These are different revisions. Core candidate c64e96f; expanded combat/Outer Realms cc3486a; regional bestiary Wave IV snapshot a95dc0c. Integration merges 88c8db4 and 2d1606a preserve those three source histories. Fresh Godot import and 195 focused checks passed: 35 Preserve, 35 Share, 23 guidance, 102 Windgrass. These use eligible prior-Vault fixtures and controlled contact positions; they are not full natural-level playthroughs, physical devices or hosted acceptance. The exact integration candidate still requires broader validation; later independent commits must be reviewed rather than silently assumed included. Original branches and unrelated generated working-tree changes remain preserved.

Production target is an exact compatible release, not merely the newest timestamp. Do not push native-only features as publicly playable. Record GitHub push, Vercel actual manifest, Render deployment and health, migration and rollback evidence separately. A candidate upload does not equal production promotion.

## 10. Successive updates: one operating roadmap

**Owner direction — campaign first (2026-12-12):** Pause new Outer Realms feature work until the World Tree Saga, including the full Great Plains chapter, is properly finished. Existing MMORPG prototypes remain preserved and optional; work only on shared dependencies necessary to finish the campaign. Great Plains must receive the same deliberate authored-content, gameplay, environmental, accessibility and verification treatment as Underroot. It is not merely a lobby, first-contact cinematic or a handful of conversations.

### Great Plains closure work packages (existing C01–C06, not new milestone IDs)
| Successive work package | Existing closure IDs | Definition of done |
|---|---|---|
| Foxes, first contact and chapter coherence | C01, C04 | Named distinct fox roles, meaningful owl/automaton cooperation, correct story ordering, quest journal, safe resume, both ending choices; no premature credits |
| Authored places and living culture | C01, C04 | Outer Watch and Windgrass feel like lived-in settlements: functional buildings/services, readable paths, purposeful residents, original or cleared art/audio; collision and Standard/Lite checks |
| Chapter gameplay and encounters | C02, C03 | Meaningful lantern-road tasks and region-specific combat/exploration, earned supplies and gear appropriate to ordinary campaign characters; no grind-to-100 or optional commission requirement; preserve legacy completion records and equivalent ending choices |
| Climax and transition | C01, C06 | A satisfying concluding survey and epilogue, credible continuation hooks without revealing unresolved lore, intentional postgame exploration; no forced online join or automatic transfer of client-owned progression into shared authority |
| Whole-saga regression and release | C02–C06 | Audit earlier regional story, quests, loot, companions, NPCs, traversal and UI; actual fresh-character campaign journey, all five callings, persistence/recovery, physical devices, prolonged soak, release evidence and compatible hosted baseline where applicable |

These work packages are execution priorities, not promises of new regions, new bosses or a third product. Do not mark the Great Plains finished solely because its seven existing reports and epilogue pass contracts. The owner must review depth, pacing, first contact and the ending before acceptance. Do not move the finish line into the Outer Realms. Use the integrated baseline and preserve old evidence in Git.

### Latest World Tree Saga checkpoint — Great Plains closure wave 1 (2026-12-12)
- Base b5b53e6; implementation 265b05b8fc01f976bac7cdf0e8af4472233ab2e6. C01/C04 focused progress, C06 ending regression. Existing first-contact, Outer Watch, Windgrass and completion records retained; no new reward, travel dependency, save key or milestone IDs. No new Outer Realms content.
- Rowan introduces the outside perspective and fox watch; Sable (lantern keeper) and Aster (road courier) use distinct existing wardrobe sheets and named roles. Seven conversations expanded, including choice-specific UNAA-XII record reflection; no new cosmological revelations. Names are authored defaults pending owner review. Final epilogue recalls Chimecross, Lebellia, Underroot and the surveyed road.
- Chapter V journal tracks seven ordered reports; out-of-order contacts give next-step guidance rather than advance records. Eligible native isolated profile can save and resume at a bounded Outer Watch arrival pad before first contact. Existing fixed pads, prerequisites and legacy Lebellia fallback remain; do not downgrade isolated pre-contact camp saves to old preview builds.
- 522 fresh checks, zero failures: 81 walked Preserve (Standard, keyboard input), 81 walked Share (Lite, simulated touch/portrait), 100 Outer Watch story, 102 Windgrass, 123 existing shop/camp contracts, 35 epilogue/recovery. Walked from prior completed Vault fixture, including real movement, pre-contact and Windgrass safe reload, out-of-order contact denial, final epilogue and return travel; verified post-campaign eligibility without traveling into Outer Realms. One expected injected save failure in epilogue regression. No complete level-one campaign, physical device, regional combat balance, shared-world authority or live release certification. Narrative and UI text review still needed. No new sprites/audio produced; existing original art reused.
- Next campaign work package: author functional fox settlement and route landmarks, practical watch duties and meaningful encounters at natural campaign levels. Then connect earlier earned character to final chapter and finish C02–C06. Master roadmap is active; no separate new tracker.
- Production not promoted: level-100 candidate and current level-50 hosted server differ. Preserve existing live environment until applicable compatibility and acceptance gates are resolved.

### Latest World Tree Saga checkpoint — Great Plains closure wave 2 (2026-12-12)
- Base 57bc3cd; implementation 2bed1d0f3ee77e8a9c443b228e8f17474f2d921d. C01/C04 focused progress. Four roof-free walk-in buildings across Outer Watch and Windgrass: two hearth halls and two read-only archives, solid wall and furniture collision, clear entrances, lamps and route markers. Six civic residents with individual conversation, existing sprite/wardrobe variants, bounded cached idle/facing animation; no schedules or pathfinding claimed. Turtle quartermaster is now interactive rather than duplicated.
- Optional native hearths restore HP/MP only when alive, eligible, out of combat, outside dungeon and within interaction radius. Archives show existing ordered reports and next objective, no reward or mutation. Existing merchants, commission economy, chapter order and saves remain intact. No Outer Realms feature additions.
- Original procedural composition Hearths of the Outer Watch: 32 seconds, 60 BPM authored score, 32 kHz, -23 dBFS RMS, -9.33 dBFS peak, 189649 bytes; loopify master, no external samples/model outputs. SHA-256 448b708ee7c58ca31deb4cdd88e789c7f64073405bb5b4c0480cbb69c1681782. Source tools/compose_outer_watch_theme.py. Separate imported region track; Windgrass retains existing theme. Owner listening/art review pending; no claimed listening test.
- Three parallel local-model advisory workers returned; coordinator selected layout suggestions, rejected incompatible dialogue/reward suggestions, implemented and ran concurrent QA through SentinelX. 534 fresh checks: 145 walked Standard Preserve, 145 walked Lite Share/touch, 100 Plains story, 112 Windgrass, 32 civic/audio/denial checks. Both journeys enter and exit all rooms and interact with all residents/services from a prior completed Vault fixture, then finish the chapter and return. Simulated portrait/touch not physical device. No fresh level-one combat journey, actual rendering inspection, resident schedule system, shared authority, long soak or production certification. Local presentation improvements are not completion of C01/C04 or formal acceptance.
- Next: Wave III, meaningful campaign-level gameplay and encounters, earned progression and route duties within the Great Plains, preserving existing saves; no new MMORPG expansion until World Tree Saga acceptance. Continue wave IV finale and whole-saga verification thereafter.

### Latest World Tree Saga checkpoint — Great Plains closure wave 3, encounter slice (2026-12-12)
- Base a774a0c; implementation b8b764eecda0abba0db6eb2e79c940be9e65f598. Three existing authored exclusive foes become optional campaign-native watch duties after first fox contact: Rushclaw Grazer (Lv24, 340 HP, 22 damage, rake strip) and Thistlebeard Bison (Lv26, 395 HP, 23 damage, broken ring) in Outer Watch, Prairie Dustcloak (Lv25, 365 HP, 22 damage, dust funnel) in Windgrass after all four western contacts. Dustcloak campaign anchor moved to Windgrass; original isolated developer preview untouched. Existing sprite atlases and exact warning/damage patterns reused. Visible off-road markers and journal tips. No new enemy art.
- Native isolated World Tree Saga profile only: bounded per-region actors (two west/one east), cleared on new/load, removed when region left or first-clear committed. Player must be within encounter pocket; leaving resets active foe. Existing shared/preview separation retained. Durable schema-1 plains_watch receipts strictly validate unique eligible IDs. Atomic first clear awards one existing material, 45/60/50 Chimes and 180/240/210 XP respectively; no repeat rewards, no new equipment grant, no mandatory encounter or chapter gate. Failed commits roll back ledger, bag, coins, XP and level; retry after death animation. Existing valid story records and seven-report conclusion unchanged. Older saves without receipts remain valid. Local-only rewards are not server authority.
- Three parallel local advisory workers returned; coordinator reviewed and rejected generic/incompatible suggestions, implemented and verified through SentinelX. 383 targeted checks across five suites: 66 actual combat/retreat/reentry/loot checks for three encounters from a level-24 geared Bow prior-Vault fixture (HP/MP restored between fights in test); 24 injected-write-failure/level-up/receipt recovery checks using deterministic lethal-hit fixture; 100 Plains story, 112 Windgrass, 81 walked Lite chapter regression skipping duties. One expected save-failure warning; initial rollback assertion raced streamed actor creation, corrected wait and final passed. No physical devices, ordinary level-16 progression or all-five-calling balance claim. Native profile only, not live or shared.
- C02/C03 implementation progress, not acceptance. Next finish Wave III: earned gear and supply pacing, ordinary campaign-level balance across all five callings, meaningful authored road task gameplay and actual playthrough. Then grand finale and whole-saga verification. Outer Realms feature freeze remains. No production promotion or new milestone IDs.

### World Tree Saga checkpoint — Great Plains roadwork and joined finale (2026-12-12)
- Base 8ea6692, roadwork implementation 88d4aa0. Native campaign-only optional inspections: two circuits, each bench acceptance, lantern glass, route marker, report and one-time two teas/one broth. Three one-time recipes exchange earned Rushbarb/Thistle Fleece/Sunseed Floss plus 45/60/50 Chimes for existing Silverpeal Striders/Mistwarden Cloak/Gale-Thread Charm. No new shared item IDs, chapter requirements, Outer Realms features or milestones.
- Initial roadwork regression 41/56: JSON round-trip converted numeric stages to floats and strict array membership rejected whole-number values. Fixed finite integer validation and range check. Final 56/56, including actual interaction and button callbacks, five injected save failures, supply and crafting rollback, exact receipts, no repeats, real equip and reload. Test uses controlled position and deterministic lethal hits for reward setup, not ordinary combat or walked roadwork acceptance.
- Joined Vault-to-finale regression 70/70: existing level-24 Bow loadout and eligible charter/memory fixture at Annex; actual Vault entry, three combat encounters via normal casts, Share choice, exit/reentry, Great Plains emergence, first fox contact, six remaining reports on foot, epilogue and final save/reload. First test invocation rejected unsupported --share by strict isolated profile; corrected harness uses environment BELLROOT_QA_CHOICE=share and preserves profile restrictions. Keyboard/touch exercised in Lite with reduced motion. No first-contact premature completion, no mandatory optional duties. Does not prove full charter expedition, Preserve joined route or natural level-one journey.
- 126 freshly verified checks across these two suites; three earlier parallel local advisory worker receipts exit zero. TRIGGERcmd Status verified and QA invocation accepted; output not yet retrieved at this checkpoint. Remote Desktop Commander quota reached; SentinelX recovered. C02/C03/C04/C06 progress only, no full milestone acceptance. Remaining: joined charter-to-final-report with earned equipment and level, five-calling balance, actual walked roadwork, finale presentation and whole-saga physical/hosted verification. Production HOLD remains.

### World Tree Saga checkpoint — earned charter-to-finale continuation (2026-12-12)
- Base 2fbbf2b; verified harness 5224d595fa3de16f0b15f3b8c4788e06c95163c3. TRIGGERcmd Bellroot QA run 6b1df4509b27be00140e47ce independently returned four successful processes: Plains story 100, Windgrass 112, guidance 23, roadwork 56 (291/291, intentional write-failure warnings only). Confirms fixed roadwork and operational remote QA.
- Reused original earned Bow charter checkpoint (level 16, XP 749, 2009 Chimes, original medium armour and bow). SHA-256 37bc2aea19ea8066cebdf3c9b3b5ac06d70cc7cc821a1b0d04333e5010afee53. Copied only to disposable isolated profile. Equipped existing earned Silverpeal Bow, Striders, Grips and Pendant through normal town.use; no level, gear, memory or story grant. Positioned at previously visited Northwatch desk to resume; original early chapter-chain uses deterministic defeat and position fixtures, not a continuous normal-play test.
- JOINED_EARNED_EXPEDITION 100/100, exit 0. Actual six survey quests, gathering, Accord Lantern craft, repair key, UNAA-XII awakening, four memories, field combat, three Vault fights, Preserve choice, exit/reentry, first contact and all remaining reports, ending and durable reload. Lite, both input modes, reduced motion, accelerated simulation. Final saved level 16, XP 749. Existing joined Share fixture 70/70 remains historical evidence. No forced combat defeat or gifted loadout within this continuation; no claims of unassisted early combat, actual devices or telegraph visibility (warning observer did not detect labels). Optional watch duties skipped.
- C02 materially advanced: earned checkpoint can finish the entire remaining campaign. Need ordinary fresh-character opening combat and travel, all five calling viability, final artistic review, physical-device/soak and applicable shared release gates. No Outer Realms development, no production promotion. Comparative level-16 starter-gear calling test completed in subsequent checkpoint below; no formal acceptance claimed.

### Great Plains comparative calling regression (2026-12-12)
- All five callings cleared all three existing Great Plains watch encounters with actual normal casts, starting from a level-16 starter-equipment fixture: Bellstaff 66, Bow 66, Blades 66, Hammer 66, Windhook 66 (330/330). Verified real warnings, retreat reset, return, durable first-clear XP/material/Chimes, no duplicate rewards, region cleanup and reload. Test restores HP/MP between fights, uses controlled positioning for prior chapter contacts, and runs at 3x simulation speed. No artificial damage within fights. This establishes solo viability of these three optional encounters, not challenge quality, all-class whole-saga balance or a natural fresh-character journey. No changes to foe stats or loot were made solely on this result.
- Combined current closure evidence: 100 earned charter-to-finale, 291 TRIGGERcmd regressions and 330 calling checks = 721 fresh verified checks. Existing Wave III gameplay slice locally verified; C03 full-campaign balance and C02 ordinary early combat remain open. Continue grand finale artistic polish and actual fresh-character opening tests before whole-saga acceptance. No Outer Realms scope or production promotion.

### World Tree Saga checkpoint — Great Plains wave 4 finale presentation (2026-12-12)
- Base 0e5de9a; implementation 24b0c8abdd2bc53d9200757f54b9241ebf15e43e. Static original illustrated horizon (distant tree, lantern road, hills and golden sky), five-chapter recap, Preserve/Share reflection, waystation farewell, credits, early return control and journal replay. No forced cinematic, new quest, reward, progression schema, multiplayer transfer or Outer Realms feature. Completion still requires durable seven-report Great Plains record.
- Beyond the Last Bell: original 12-bar 48-second composition, 60 BPM, 32 kHz, -23 dBFS RMS, -9.30 dBFS peak, 284966 bytes; reprise of Outer Watch motif, loopify master; no third-party samples/model outputs. SHA-256 93943372867f9cf02791a6e5578cec9ae751c54c2a4a9f7f3e46c99b7e3bb44b. Source tools/compose_campaign_finale.py. Temporary regional music override respects mute and latest region request; restore on exit, escape, switching windows and invalid completion. Owner listening and attribution review pending.
- Three local-model advisory workers returned; coordinator implemented after rejecting unsupported canon. 247 initial headless checks (56 Preserve, 56 Share portrait Lite, 112 Windgrass, 23 guidance). GPU desktop 56/56 and initial GPU portrait 56/56. Visual inspection found pre-existing rotate-to-landscape overlay obscuring finale despite passing logical tests. Fixed narrowly for visible campaign epilogue, leaving normal gameplay orientation restriction unchanged; final GPU portrait 57/57, captured and visually inspected. Two rendered screenshots in SentinelX wave04 workspace. Expected injected save warning and Compatibility depth-of-field warning only. 360 passing checks counting headless and the two selected rendered runs (247+56+57), not counting superseded portrait run. Simulated viewport, not actual phone; initial desktop/headless tests predate the narrow orientation fix.
- Wave IV local presentation checkpoint complete; C01/C06 acceptance still needs owner story/art/audio review, accurate contributor/license credits and production gates. Next Wave V: ordinary fresh-character early combat and travel, joined earned progression, integrated soak, actual devices and release readiness. No production promotion. Outer Realms frozen.

### World Tree Saga checkpoint — Wave V opening stabilization (2026-12-12)
- Base e6756d1; implementation cd09490567338556c87e4d0ef8fd800f0c1ec5d4. Active Wren quest conversations now use the same priority predicate in prompt and interaction, respecting range and closer town residents/recruitable allies; preserves existing quest dialogue, rewards and flags. Initial opening regression failed near Wren, and previous rerun timed out. Refined real walking approach and verified explicit overlapping NPC fixtures separately.
- 52/52 fresh checks, all exit zero: Chimecross earned opening 18, Wren priority 11, earned chapter chain 23. Fresh level-one Bow walked from village spawn to Wren, accepted quest, walked east using keyboard/simulated touch, defeated five ordinary foes via 12 actual casts, reached level 2 XP30 with starter bow/medium armour, gathered first wood, saved/reloaded. No positional fixtures, gifted equipment, forced damage, refills or resurrection in opening route; opening presentation dismissed by harness and simulation accelerated. Wren priority fixture intentionally repositions NPC/player and seeds later quest stages to isolate selection; verifies closer Mina, active story, durable opening, completed and out-of-range behavior. Earlier chapter-chain uses controlled positions and deterministic defeats, not ordinary playthrough.
- Three parallel local-model advisory workers returned. Coordinator performed source audit, patch and verification. Legacy selftest still contains stale 30-path, regalia and companion assumptions; audit identified but not altered or certified. Next: ordinary movement/real combat through remaining gathering, Rain Bell, sluices, Warden, guardians and crossing to earned charter, join with established full Underroot/Great Plains continuation. C02/C04 progress, no formal acceptance, no physical devices or production promotion; Outer Realms freeze retained.

### World Tree Saga checkpoint — Wave V Bellsmithing save reliability (2026-12-12)
- Base 33b0a0c; implementation 3b162ad5692b7179b0861ba52910c55b0ee0f54a. Rain Bell crafting now commits before displaying success or updating the world; an unavailable checkpoint restores all wood/silver and clears the tentative bell flag. Existing crafting requirements and gate progression unchanged.
- EARNED_CHAPTER_CHAIN 28/28, exit 0, including five added assertions around prior checkpoint, injected save failure, material retention, retry and single consumption. Expected save warning only. Existing fixture verifies gathering, crafting, sluices, Warden, guardians, crossing and charter through actual callbacks with controlled movement and deterministic enemy defeats. This is not a new ordinary-combat campaign run.
- Verified prior level-two earned opening checkpoint remains available. Longer input-driven gathering continuation was not executed; remains outstanding. No additional content, level grants, or Outer Realms work. Production promotion remains on HOLD pending matched client/server and remaining release gates.

### World Tree Saga checkpoint — Wave V earned Bellsmithing and gathering persistence (2026-12-13)
- Base 5989d04; implementation b3865f1ae02a8a00502cd214adc56477534ce768. Ordinary non-XP material gathering, sluices and winch interactions now commit before announcing success or updating the world. Failed saves restore flags and allow retry. Existing companion cache XP path unchanged. Added cold-road preparation hint to Wren and Bellsmithing objective, no change to enemy stats or requirements.
- The previous verified level-two Bow checkpoint was copied into isolated test saves. First continuation earned remaining wood and Fogwood silver but died at the northern Rimeshelf approach. Second earned the same materials, returned through Chimecross, purchased tonics from Bramble and recovered naturally, then hit the treehouse collision on the northbound test route. Resumed the actual earned village save (level 3, 3 wood/1 silver, 7 purchased or retained tonics), walked around the treehouse via the western route, gathered final Cloudsilver, returned and crafted the Rain Bell. Final level 4 XP42, 14 actual casts in western leg, starting bow/armour unchanged. Normal load restores health per existing game behavior; no forced damage, flags, equipment or arbitrary repositioning in this input-driven route. Three attempts are not one uninterrupted playthrough. Full corrected from-level-two route not rerun.
- Exact final revision verification: EARNED_CHAPTER_CHAIN 36/36 (controlled fixtures; three intentional save failures covering gathering, Rain Bell and sluice); CHIMECROSS_EARNED_BELLSMITH western prepared resume 22/22 (actual movement, combat, gathering, workbench and reload). Both exit zero, 58/58 fresh checks. Final disposable save SHA-256 1d6ee5ea10bf643eba7f1a6a807f53818b8c00819ae653e7c146e0d5278602c2. Next use verified crafted-bell checkpoint for actual sluices, Warden and homecoming. Continue ordinary guardian and charter progression thereafter. No new Outer Realms features, no production promotion. Previous Vercel deployment quota remains unresolved, not retried.

### World Tree Saga checkpoint — Wave V Water Routes and Homecoming (2026-12-13)
- Base b3a71d7; implementation 93292ea28b0ff48ea391ca5886a38ff0da5aa51d. Resumed verified level-four crafted Rain Bell save, starter bow/armour unchanged. Ordinary movement/combat reached level 6 in Weeping Roots; straight-line route obstructed. Resumed earned save, walked detour, opened south sluice and verified one sluice alone cannot open tower. Reached level 7 before second obstruction; resumed that earned checkpoint and detoured to Storm Crown, opened north sluice, entered gate, defeated Warden via normal casts, walked home to Wren, completed Homecoming and saved/reloaded level 11 XP227. Final continuation 38/38, 112 actual casts including regular foes, exit 0. Earlier two attempts each 11 passing/one failing route check; no geometry changes, forced defeats, gifted equipment or level/flag grants. Normal load restores health under existing game behavior. Not uninterrupted, and full corrected route not rerun.
- Story Warden and regional guardian defeat checkpoints previously wrote story flags before XP, Chimes, loot and mastery. Moved explicit checkpoint after all reward application; existing level-up autosave remains. Does not add failed-boss-save rollback. Exact revised code EARNED_CHAPTER_CHAIN 56/56, exit 0, including 20 immediate disk reward/flag comparisons across four story bosses, and prior intentional gathering/craft/sluice failures. Controlled deterministic defeat fixtures, not ordinary boss combat. Actual Water Routes run preceded this narrow ordering change; final code's chapter-chain verified. 94/94 checks across selected successful suites.
- Earned Homecoming disposable checkpoint SHA-256 8bac81c8cab32df3c67b5edd4a8a0064818d1fc775b73bb4b6e732ead74ee31f. Next ordinary guardian combat and Chorus, followed by crossing/charter and connection to established Underroot/Great Plains journey. SentinelX initially offline; TRIGGERcmd recovery reported task already running, connection subsequently restored without restart. Outer Realms remains frozen, physical/hosted acceptance open, no production promotion or Vercel retry.

### Overall execution order
1. Converge on a pinned integration branch. Review overlapping code, preserve prior refs, test exact candidate. Resolve Great Plains ending and legacy records first.
2. Finish C02/C03: one actual fresh-character journey through the Great Plains; all five callings viable; no seeded flags, forced defeats or gifted gear in acceptance run.
3. Finish C04: exact integrated native/standard/Lite, save recovery, long soak, real desktop/browser/phones, accessible visuals and art/audio review.
4. Finish C05/C06 applicable release scope: authenticated shared tests, durable recovery, matched staging, physical devices, final attribution and rollback. Release the main story without requiring unfinished MMORPG content.
5. Continue Outer Realms successive waves from the same integrated baseline: deepen Briarwood/Highwind, high-level gear and regional bestiaries, then coherent shared travel/quests, bosses, economy and new lands/islands/off-world stories. Use existing LW/SW/REN/LB gates, not unbounded milestone proliferation.

Each wave records: date; owner decision; track A/B/shared; milestone IDs; base SHA; changed paths; worker and integration evidence; exact test results and limitations; current status; next acceptance action; deployment SHA if actually promoted. Parallel workers own disjoint paths and pinned bases; independent verification precedes integration. No automatic status promotions. Maintain this one master document at each verified checkpoint; update relevant machine-readable tracker and preserve old evidence in Git. Do not overwrite historical GDD notes.

## 11. Source registry and decision authority
Latest explicit owner direction controls; this master consolidates current policy. See docs/DECISIONS.md, docs/NARRATIVE_GDD.md, docs/WORLD_AND_MULTIPLAYER_GDD.md, docs/MILESTONE_LEDGER.md, docs/ROADMAP.md, docs/RENAISSANCE_ROADMAP.md, docs/LIVING_WORLD_EXPANSION_SPEC.md, docs/LEBELLIA_CAPITAL_GDD_AND_ROADMAP.md, docs/SHARED_WORLD_ROADMAP.md, docs/VISUAL_BEAUTIFICATION_ROADMAP.md, docs/R1_R9_EXECUTION_LEDGER.md, docs/P1_P9_STREAMING_AND_RELEASE_LEDGER.md, docs/underroot/UNDERROOT_TRACKER.json, docs/underroot/UNDERROOT_FINISHLINE.md, docs/underroot/UNDERROOT_GDD.md, docs/underroot/GREAT_PLAINS_GDD.md, docs/underroot/CAMPAIGN_C06_RELEASE.md and docs/outer_realms/OUTER_REALMS_SAGA.md. Historical first-contact-as-ending language is superseded by this revision, not deleted from evidence. Original Drive GDD reconciliation and owner approval of exact finale presentation remain open.
