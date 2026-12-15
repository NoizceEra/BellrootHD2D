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

### World Tree Saga checkpoint — Wave V Four Bells and Chorus (2026-12-13)
- Base ade6254; quest persistence 6cd4b2f; continuation harness 0a9baf664209998cc1f33105c276590c7fd2014e. Wren opening, Homecoming and Chorus stage flags plus exact XP now commit together via Skills.advance_xp, with rollback on failure before level-up presentation. Controlled chapter-chain 80/80, exit zero, including 24 new prior-save, fault, rollback, retry and no-repeat checks. No boss-save rollback added.
- Resumed actual level-11 Homecoming Bow save. Purchased supplies and equipped earned head/ring. Defeated Rime guardian through normal casts and checked immediate disk rewards. Fog guardian also defeated during ordinary approach/recovery; initial test failed because its fight-only cast counter was zero after prior damage, not because the bell was missing. Saved level 15 XP262 with both bells. Revised harness tracks guardian-targeted approach casts too. First Storm attempt died during stationary recovery; retried from preserved two-bell checkpoint, walked back to Bramble, bought supplies with earned Chimes, equipped earned gloves/pendant, returned via southern road, fought with continuous movement and 30 actual casts in designated encounter. No enemy nerfs or gifted gear. Restored third bell, verified immediate rewards, walked to Wren, completed Chorus, confirmed The Last Lantern Watch handoff and durable reload at level 20 XP1047. Final prepared continuation 55/55, exit zero, 113 casts including normal enemies; initial failed attempts excluded from passing count. Split earned checkpoints, normal load healing, not uninterrupted. Corrected full from-Homecoming harness not rerun. 135 selected passing assertions (80+55); fixture chapter-chain covers patched Wren failure behavior; final prepared continuation runs revised Wren code.
- Earned Chorus checkpoint SHA-256 3a3d134173c3a952bd177c00a5a959d0189aec09d80e5c9b5b7143b3f6d9c2c5. Next use this save for ordinary Last Lantern Watch Discord combat, earned Rootbark, crossing, gate, testimonies and charter. Join actual earned charter to prior full Underroot/Great Plains route. Physical/hosted checks and formal acceptance open. No production deployment or Outer Realms additions.

### World Tree Saga checkpoint — Wave V Road to Lebellia (2026-12-13)
- Base dd0e8c9; quest transaction and journal c9262cf; continuation harness 5c5b023d543a8957f1e0f33774c83cd9542e9e34. Mina's two crossing quests now commit acceptance and completion before publishing success, with full flag/XP rollback on write failure. Controlled chapter chain 100/100, exit zero, including 20 additional fault checks. Other quests unchanged.
- Actual level-20 Chorus save: accepted Last Lantern Watch through real button, ordinary movement/casts defeated three Discords, earned fourth Rootbark, turned in both quests, saved/restored crossing at level 22 XP599. First attempt passed 29 checks before gate obstruction; corrected gate-side approach and entered Lebellia. Second attempt passed 9 checks before Heartroot plaza obstruction. Resumed genuine capital checkpoint, traversed perimeter, witnessed all three testimonies and accepted survey charter via actual button; durable reload level 22 XP689. Final capital 18/18, exit zero. Earlier failed attempts excluded from passing totals. No seeded flags/level, forced defeats or collision removal. Selected successful suites 118 checks. Full corrected route not rerun; ordinary earned checkpoints span multiple runs and normal load healing.
- Earned charter checkpoint SHA-256 ec9308b057b454c44b84ab924a4b6acb802e510aebfa59ddd64c6ab9344797a1. Next join this exact checkpoint to Underroot/Great Plains, then integrated regression and physical/hosted acceptance. New DEV_SPRINT_JOURNAL.md records content hooks, retrospective sprint index and media capture plan; no continuous video recording claimed. No Outer Realms additions or production promotion.

### World Tree Saga checkpoint — Wave V joined earned campaign finale (2026-12-13)
- Base 2ae1d30; harness c8a6eb71a187b74c98bdf4b5ac7883b9d9dd7c2c. Strict BELLROOT_QA_WALKED_CHARTER mode loads actual earned level-22 XP689 charter checkpoint from the ordinary opening/crossing test lineage, equips previously earned Rootbark Jerkin and Silverpeal Striders through normal item use, re-enters Lebellia by actual wayfarer gate, walks city streets to Scout Mica and presses the actual survey entry button. No desk reposition, seeded progress, level or equipment grant in this continuation. Earlier controlled fixture mode retained for compatibility.
- JOINED_EARNED_EXPEDITION 108/108 exit zero: all six survey quests, repair key, actual UNAA-XII awakening, four memories, real field combat, all three Vault defeats, Preserve choice, actual exit/reentry, seven Great Plains reports, grand finale and durable reload. Final level 22 XP689 and 2637 Chimes; original weapon retained, earned accessories/armour equipped. Underroot uses its separate expedition ledger rather than ordinary XP/loot. Native Lite, keyboard/simulated touch and reduced motion, 3x simulation. Optional watch duties skipped. Warning-label observer did not detect Vault warnings, so no claim of telegraph visibility. Complete earned Bow campaign evidence now spans chained checkpoints from level one, including ordinary movement and combat, earlier retries and normal load healing; not uninterrupted or all-callings certification.
- Input save SHA-256 ec9308b057b454c44b84ab924a4b6acb802e510aebfa59ddd64c6ab9344797a1; final save SHA-256 0b47751782b577997c9bb906358d55c58ca6b4161ed6e1987294324a5357e01a. Independent current revision: Share portrait headless epilogue 57/57, guidance 23/23, roadwork 56/56 (expected injected save failures only); total 244 selected passing checks. No production gameplay change in this wave, harness and evidence only.
- C02 earned-route evidence advanced substantially; do not mark whole-saga formal acceptance complete. Legacy monolithic selftest still has stale class/companion assumptions; physical device and hosted soak, broader calling balance, artistic/listening review and matched deployment/database recovery gates remain. Next prioritize exact-revision integrated regression, replayable final presentation media capture, and owner-approved release readiness. Outer Realms remains frozen, no production promotion.

### World Tree Saga checkpoint — Grand Audit Pass I, Vault readability (2026-12-13)
- Base 3ff13cc; implementation eee0f362d559228e05bd9a5fcda5574d711cb579. Earlier joined Bow fights did not observe labels: stand-off combat can kill before the four-unit AI wind-up and observer omitted STEP OUT. Dedicated controlled fixture triggers real AI attacks from close range for Listening burst, Relay sweep, Custodian sweep and Archive pulse. Tests stationary hits, walking out of disc/line/ring, readable label and expiry. Uses isolated level-22 seeded charter/memory, controlled positions/health, freezes attacker after genuine tell to isolate damage, and deterministic defeats to progress chamber fixtures. Not an earned playthrough or all-class balance proof.
- Initial native headless and rendered runs 53/53 each. Actual GPU screenshot of Custodian phase II exposed warning overlap with boss sprite/nameplate. Raised only Vault labels to 2.8 world units, font 42, outline 10, depth-test bypass and render priority 2; damage geometry/timing unchanged. Text may appear through nearby geometry during brief local wind-up; hazard floor geometry retains depth. Final GPU 1280x720 Compatibility/Lite reduced-motion run 61/61, exit zero; inspected repaired phase-II screenshot, text clearly above sprite. No physical phone or browser claim. Four final captures stored in SentinelX wave05i captures-final, not continuous video.
- Final candidate tests: 61 Vault warning, 73 Vault contract, 100 earned chapter-chain (controlled fixture), 24 watch rollback = 258/258. Intentional save-failure warnings only in fault fixtures. Independent legacy --selftest Lite (started before scoped warning change) timed out after 463 passing assertions, zero reported FAIL, during Field Styles weapon tests; no final selftest marker. Previously stalled Cog reachability passed. Source audit confirms 15 first-tier plus 30 second-tier paths (45 total); original 30 complete-path assertion is appropriate, and eighth base companion count excludes ninth region-locked Lilychime. Do not change these just to inflate counts. Remaining legacy tests not certified.
- Next: bounded standalone catalog/wardrobe tests and full legacy completion with suitable budget, five-calling Vault/whole-campaign balance, hosted/physical-device and recovery gates. No production promotion or Outer Realms additions.

### World Tree Saga checkpoint — Grand Audit II runtime continuation (2026-12-13)
- Base 109420a (documentation-only campaign-first PvP decision); runtime code baseline 9381683; harness 142bc42c2682a7a86309979149ddf374e215307b. Actual Node local server suite 10/10 passed: five-calling direct-attack model, static candidate Vault contract/geometry, authoritative damage, cooldown, forged request and contributor checks. No production database exercised.
- Level-16 starter-kit native walked benchmark again timed out; actual Bellstaff and Windhook Listener victories join Bow Listener and Hammer Listener/Relay observed clears. All retained full health at those defeats. New bounded encounter-only harness prepares positions before combat, uses real targeting, casts, movement and chamber/choice transactions, no in-fight HP/mana/foe fixtures. Hammer completed all three encounters, Preserve and reload, 21/21 exit zero; actual casts 3/1/3 with 471/471 HP. Blades also completed all three encounters, Share and reload, 21/21 exit zero; actual casts 2/2/3 with 380/380 HP. Nine distinct native calling/chamber pairs verified across runs; six outstanding. Controlled chamber fixture does not establish full walked campaign or challenge balance. Bellstaff encounter-only trial timed out at startup. Windhook and Bow encounter-only trials not yet verified at checkpoint. Broader 11-suite Node regression timed out after six reported passing tests, not certified.
- SentinelX diagnostic host_overloaded, medium confidence; timeouts recur even outside combat. Remote journal-only update safely fast-forwarded locally. Keep heavy runs serial; do not claim full certification. No production gameplay change, no PvP implementation, no deployment. PvP follows completed campaign certification.

### World Tree Saga checkpoint — Grand Audit II follow-through (2026-12-13)
- Base 0750519; exact committed harness 142bc42. Bounded native encounter-only matrix: 84/84 completed assertions, 13/15 unique calling/chamber pairs observed across the trials. Full runs for hammer, blades, windhook, bow. Each uses level-16 starter gear, controlled pre-fight positions, real casts and movement, no manual in-fight recovery, actual chamber/choice transactions and durable reload. Bow/Hammer Preserve; Blades/Windhook/Bellstaff Share.
- hammer: vault_listener casts=3, HP 471.0/471.0; vault_relay casts=1, HP 471.0/471.0; vault_custodian casts=3, HP 471.0/471.0.
- blades: vault_listener casts=2, HP 380.0/380.0; vault_relay casts=2, HP 380.0/380.0; vault_custodian casts=3, HP 380.0/380.0.
- windhook: vault_listener casts=3, HP 380.0/380.0; vault_relay casts=1, HP 380.0/380.0; vault_custodian casts=2, HP 380.0/380.0.
- bow: vault_listener casts=3, HP 395.0/395.0; vault_relay casts=2, HP 395.0/395.0; vault_custodian casts=4, HP 395.0/395.0.
- Encounter viability only: successful runs retained full health and cleared quickly under accelerated simulation. This raises a challenge-tuning question, not proof of equivalent calling balance. Dedicated warning trials validate avoidable damage, but these matrix trials do not test normal-speed human skill, all advancement builds, full walked runs or two-player hosted combat. No stat changes. Bellstaff Listener cleared in earlier walked trial; remaining two combinations unverified, isolated retry results not yet available.
- Owner direction: retain Render; defer Railway/Colyseus evaluation and PvP until campaign certification. Local Godot load is independent of hosting. No production changes.

### World Tree Saga checkpoint — Grand Audit II encounter matrix complete (2026-12-13)
- Exact harness 142bc42: all five native level-16 starter-kit calling fixtures completed all three Vault chambers, 105/105 checks, all five exit receipts zero, 15/15 distinct calling/chamber combinations. Bellstaff isolated retry 21/21: 2/2/4 casts, 359/359 HP throughout, Share choice and durable reload. Earlier timeout excluded; no combat failures in completed fixtures.
- All five successful runs used controlled starting positions, actual movement, targeting and casts, no manual in-combat restoration or forced defeats. Both choices covered. Full health in every successful encounter warrants future challenge-balance review; not proof of equal difficulty or full campaign viability for each calling. Five-calling Vault encounter viability gate locally verified; broader human normal-speed balance, performance, hosted/physical-device and formal release gates remain. No production change. Retain Render, defer hosting architecture and PvP until campaign certification.

### World Tree Saga checkpoint — Grand Audit III, storybook and cinematic media (2026-12-13)
- Base ceed0db; implementation 83b23d7546ec4a0f1a29ebcca3e16271a02ece4a. Refined the existing deterministic finale plate with layered ridges, a soft sun halo, canopy highlights, winding lantern road, lit waystation and foreground grass. Uniform scaling retains the original aspect ratio; no animation or new progression state. Desktop Preserve 59/59 and simulated portrait Share 59/59 (118 total), both GPU Compatibility/Lite, both exit zero. Intentional final-save failure warning only. Inspected both rendered captures: title, illustration, and early exit are visible, no horizontal overflow or orientation overlay. Not physical-device or hosted evidence.
- Original 36-second stereo marketing cue 'From the First Bell to the Last Lantern' rendered using the existing Bellroot motif, new deterministic synthesis, no third-party samples or model outputs. 72 BPM score, 32 kHz, RMS -20.0 dBFS, peak -5.41 dBFS, no nonfinite samples. WAV and MP3 generated and checked; exact source and MP3 transferred and hash-verified on DEFIANT. Teaser cue, not a new in-game loop; listening/owner review pending. Existing game music unchanged. Source tools/compose_campaign_teaser.py.
- Work lanes: art/capture and audio/content completed by coordinator; studio swarm plan saved locally, Node validator timed out, no independent agent completions claimed. Native renders run serially due to host overload. Remaining Pass III: owner review of art/audio and normal-speed gameplay footage, then performance and release gates. Retain Render, no PvP or Outer Realms additions, no production promotion.

### World Tree Saga checkpoint — Grand Audit IV, streaming gate contract (2026-12-13)
- Pinned integration HEAD f39a82cd9361580512a7a0e62a24a8ab58fe2ae2. Prior completed classification benchmark 619/619 and scenery budget 4096 patches; previous full route and new one-tour Lite probe timed out (no metrics). Save recovery re-run exit 0, 14.62s.
- Existing uncommitted region_stream.gd authorization deduplication and configurable underroot_stream_probe.gd retained. New tools/region_gate_contract_smoke.gd runs actual update/discard/ensure with mock gate state, seeded lightweight nodes and stubbed destination. Native headless 225/225, exit 0, 3.38s. Both eager and ordinary paths, revocation, lamp ownership, direct ensure denial, denied nonresident destinations, ungated residency with missing game. Earlier 211/211 superseded by expanded run. Initial harness parse error (seed name colliding with built-in) corrected. Abstract model 3072 parity cases from prior continuation, not runtime evidence.
- Studio Swarm manifest validated. Two local model review calls (heretic-qwen3-4b and llama3.2:1b retry) completed; first Llama call timed out. Coordinator implemented and executed the test, with read-only model advice; no independent agent edits or clean checkout certification. Source and test hashes, logs, model handoffs and manifest under D:/ai-studio/workspace/projects/bellroot-cert-wave-20261213b.
- No staging or release; existing generated import metadata and prior work preserved. Remaining: exact clean candidate test, real region transition/long soak, full unassisted campaign, normal-speed balance, physical devices and hosted release. PvP/hosting migration deferred.

### World Tree Saga checkpoint — Grand Audit IV, actual region lifecycle and Refuge optimization (2026-12-13)
- Pinned integration HEAD f39a82c. Added tools/underroot_stream_geometry_smoke.gd: actual eight authored Underroot builders, registry classification, reciprocal ports, eviction, freed nodes, mock foe and lamp ownership. Mock permissions and mock foe callbacks; no player traversal or combat claims. Lite baseline 97/97, 12 builds; three tours 277/277, 34 builds. Baseline three-tour loop 6236ms, warm Refuge median 454ms, static memory 97844146 bytes, 264 nodes, 571 resources, zero orphans on each landing revisit.
- Optimized scripts/underroot/refuge_life.gd: cache only five fixed immutable idle outfit textures, shared by eight residents; separate per-actor animated poses retained. Three-tour Lite 428/428 exit 0, 34 builds, 4017ms loop, warm Refuge median 104ms (4.37x observed, 77.1% less time), 35.6% less total loop time. Three landing samples identical: 264 nodes, 571 resources, zero orphans, 98020250 static bytes (+176104 vs baseline). Timing comparison is one paired headless run, not a device benchmark or proof of long soak. Standard mode plus actual moving/idle restoration contract 194/194 exit 0, 12 builds, all 8 regions. No visual pixel comparison performed.
- Full world probe: corrected required preview flags, added explicit preflight errors and phase logs, then changed eager Main preload to measured dynamic load. Full game still timed out: dynamic run reached STREAM_PHASE 9682 load main scene, exit 124 at 32.12s, no traversal metrics. Next narrow investigation: Main dependency loading and import/cache health, followed by actual earned traversal and full campaign. Do not classify this as a traversal failure or pass.
- Studio Swarm manifest and per-path ownership checked; coordinator executed sequential heavyweight native tests, no additional model/subagent runs in this wave. Receipts and logs under D:/ai-studio/workspace/projects/bellroot-cert-wave-20261213c. Existing unrelated imports and prior work preserved. Candidate uncommitted; clean-candidate, physical-device and release gates remain open. No push or deployment; PvP and hosting migration deferred.

### World Tree Saga checkpoint — Grand Audit IV, startup deferral and actual route probe (2026-12-13)
- Integration base f39a82c, uncommitted candidate retains previous gate and Refuge improvements. Static preload dependency scan from main.gd found 189 reachable resources; QA harness (85KB script) and two arrival plates (7,127,986 source bytes) deferred. Native Web preset exports all resources and does not exclude arrival assets; no actual exported browser run performed. Main loads tests.gd only for --selftest / --field-wardrobe-test. Town arrival loads the active plate on demand, preserves legacy texture accessors, tolerates resize before loading. New arrival_lazy_load_smoke.gd actual arrival layer with mock camera/player/HUD: 19/19, exit 0, 7.01s. No visual capture or full tour save proof.
- Main resource-only probe: verbose baseline exit 124 at 35.61s; candidate exit 0, 18.03s process, 16116ms scene load, tests_cached=false, chime_cached=false, sky_cached=false. Host load variable; no controlled speedup multiplier claimed. Native route probe after change exit 0, 38.92s, 105/105, 16 warm-up +16 measured actual game-route transitions; 3009ms measured loop. One landing sample: 7303 nodes, 1964 resources, 0 orphans, 327178437 static bytes, 34 loads/33 unloads, one resident. Main load phase 5408->23610ms, world add 23611->28930ms. Controlled progression flags and gate-position fixture, no fresh earned campaign or long soak certification.
- Swarm manifest validated; local Qwen and Llama review requests timed out; coordinator implemented and ran all tests, no autonomous agent completion claimed. Evidence under D:/ai-studio/workspace/projects/bellroot-cert-wave-20261213d. No production deployment; exact clean candidate, extended route soak, QA branch verification and campaign acceptance remain. PvP and migration deferred.

- Extended full-world Lite run: exit 0, 44.87s, 207/207, 16 warm-up and 48 measured actual route transitions, 11562ms measured loop. Three landing samples 7303 nodes, 1964 resources, zero orphans each; static bytes 327180469, 327182445, 327184341 (+3872); loads/unloads 34/33, 50/49, 66/65. Same fixture limitations as one-tour run. Short-run stability, not a long soak or proof of no leaks.

### World Tree Saga checkpoint — story-content closure and expansion boundary (2026-12-13)
- Owner direction: expedite story certification; stop expanding optional performance work and prepare the next expansion. Story-content freeze: existing five-chapter narrative, seven final reports, both choice outcomes and durable completion are the baseline. No additional main-story quests, scope or polish work unless it fixes an actual story blocker. This is a content-scope decision, not formal C02-C06 production acceptance.
- Previously recorded genuine Bow checkpoints from level one through earned level-22 charter and joined finale (108/108); retries and normal load healing mean not uninterrupted. Previous all-five-calling Vault and optional watch tests demonstrate encounter viability only. Fresh current source-parity active checkout Preserve epilogue fixture: 59/59, zero failures, exit 0, 37.3s; expected injected save failure recovered. Existing asset cache; no device or clean export claim. Evidence D:/ai-studio/workspace/projects/bellroot-story-close-20261213/finale.receipt.json.
- Remaining certification focus: confirm both ending choices and persistent completion/continue, identify and fix only actual story blockers, retain earned checkpoint lineage and candidate 73f3b8e. Full uninterrupted route and broader calling balance remain explicit open gates. Optional startup tuning, import acceleration and extended performance work go to release-readiness backlog, not new story content. Standard-mode timeout remains unresolved; physical device/hosted QA, credits, backup/rollback and exact export remain release HOLD.
- Next development: use existing Outer Realms plan in separate branch from reviewed baseline; preserve completed World Tree Saga story and save compatibility. No expansion feature or production promotion performed in this wave. Do not silently waive applicable release gates or mark full certification passed.

### World Tree Saga checkpoint — narrative finish-line acceptance (2026-12-13)
- Story-content closure: the authored World Tree Saga is complete and frozen at its existing endpoint. Fresh final-choice regression: Preserve desktop Lite 59/59, Share simulated portrait Lite 59/59, 118/118 total. Both exercise completion-before-presentation, failed-save rollback, reload, chapter recap, original finale theme, choice reflection, return to exploration and replay. Controlled prerequisite fixtures; no physical-device or uninterrupted-playthrough claim.
- Earned lineage reconciled with existing Wave V record: ordinary level-one Bow through linked genuine saves to level-22 charter, then joined expedition 108/108 and durable finale. Final recorded SHA-256 0b47751782b577997c9bb906358d55c58ca6b4161ed6e1987294324a5357e01a. This is previously documented evidence, not a fresh replay or independently rehashed save. Completion predicate audited: valid ordered four Outer Watch plus three Windgrass reports, charter, briefing and completed Vault; no new save schema or reward.
- Closure swarm manifest validated; local Llama advisory returned, Qwen timed out. Coordinator executed runtime regression and source/evidence audit. No autonomous coding-agent completion claimed. Evidence D:/ai-studio/workspace/projects/bellroot-story-close-20261213. No gameplay edits required by these checks.
- Narrative content complete; formal uninterrupted/all-calling campaign acceptance and C04-C06 release readiness remain OPEN, production HOLD. Separate expansion planning may proceed under owner direction without rewriting the original ending. Do not imply public release certification or silently change earlier acceptance requirements. Preserve candidate 73f3b8e, existing saves and all prior receipts.

### World Tree Saga checkpoint — release identity and deep polish control (2026-12-13)
- Owner requests deep original-saga polish, milestone estimates, professional release identification and knowledge vault synchronization before Outer Realms/PvP. See [polish status](WORLD_TREE_SAGA_POLISH_STATUS_2026_12_13.md) and [release candidate notes](WORLD_TREE_SAGA_RC1_RELEASE_NOTES.md). Proposed 2026.12.13-rc.1, build-time identity tied to actual revision; local builds explicitly marked. Tests and remaining release gates tracked separately. No production promotion.

### Overall execution order
1. Converge on a pinned integration branch. Review overlapping code, preserve prior refs, test exact candidate. Resolve Great Plains ending and legacy records first.
2. Finish C02/C03: one actual fresh-character journey through the Great Plains; all five callings viable; no seeded flags, forced defeats or gifted gear in acceptance run.
3. Finish C04: exact integrated native/standard/Lite, save recovery, long soak, real desktop/browser/phones, accessible visuals and art/audio review.
4. Finish C05/C06 applicable release scope: authenticated shared tests, durable recovery, matched staging, physical devices, final attribution and rollback. Release the main story without requiring unfinished MMORPG content.
5. Continue Outer Realms successive waves from the same integrated baseline: deepen Briarwood/Highwind, high-level gear and regional bestiaries, then coherent shared travel/quests, bosses, economy and new lands/islands/off-world stories. Use existing LW/SW/REN/LB gates, not unbounded milestone proliferation.

Each wave records: date; owner decision; track A/B/shared; milestone IDs; base SHA; changed paths; worker and integration evidence; exact test results and limitations; current status; next acceptance action; deployment SHA if actually promoted. Parallel workers own disjoint paths and pinned bases; independent verification precedes integration. No automatic status promotions. Maintain this one master document at each verified checkpoint; update relevant machine-readable tracker and preserve old evidence in Git. Do not overwrite historical GDD notes.

## 11. Source registry and decision authority
Latest explicit owner direction controls; this master consolidates current policy. See docs/DECISIONS.md, docs/NARRATIVE_GDD.md, docs/WORLD_AND_MULTIPLAYER_GDD.md, docs/MILESTONE_LEDGER.md, docs/ROADMAP.md, docs/RENAISSANCE_ROADMAP.md, docs/LIVING_WORLD_EXPANSION_SPEC.md, docs/LEBELLIA_CAPITAL_GDD_AND_ROADMAP.md, docs/SHARED_WORLD_ROADMAP.md, docs/VISUAL_BEAUTIFICATION_ROADMAP.md, docs/R1_R9_EXECUTION_LEDGER.md, docs/P1_P9_STREAMING_AND_RELEASE_LEDGER.md, docs/underroot/UNDERROOT_TRACKER.json, docs/underroot/UNDERROOT_FINISHLINE.md, docs/underroot/UNDERROOT_GDD.md, docs/underroot/GREAT_PLAINS_GDD.md, docs/underroot/CAMPAIGN_C06_RELEASE.md and docs/outer_realms/OUTER_REALMS_SAGA.md. Historical first-contact-as-ending language is superseded by this revision, not deleted from evidence. Original Drive GDD reconciliation and owner approval of exact finale presentation remain open.

## 2026-12-13 - Secrets of the World Tree

Implementation slice: nine regional buildings, twelve rooms, three two-way root passages, 24 one-time discoveries and nine updated Chorling wildlife sightings. See docs/SECRETS_WORLD_TREE_2026_12_13.md. Isolated 472/472; full acceptance and C01-C06 release certification remain open.

## 2026-12-13 - Voices of the Hinterlands

Nine residents with optional record-discovery requests, 19 material units and 416 Chimes in total, nine profession displays and reduced-motion idle sprites. See docs/VOICES_HINTERLANDS_2026_12_13.md. 181 new + 472 regression assertions passed in isolation; C01-C06 acceptance remains open.

## 2026-12-13 - Beneath the Bark

Three optional combat chambers, six regional encounters and three guarded caches connected to the root network. See docs/BENEATH_BARK_2026_12_13.md. 121 new isolated assertions, 653 earlier regressions; C01-C06 acceptance remains open.

## 2026-12-13 - Roots Beneath Roots

Six new cavern/sanctuary rooms, nine additional bidirectional edges, six encounters, three wildlife nests and three fixed traders. See docs/ROOTS_BENEATH_ROOTS_2026_12_13.md. 259 new isolated assertions, 774 regression assertions. Release acceptance remains open.

## 2026-12-13 - Living Roots

Nine underground ecology profiles, 18 one-time material nodes, three original 40-second environmental loops. See docs/LIVING_ROOTS_ECOLOGY_2026_12_13.md. 1682 isolated assertions; production HOLD until full release gates pass.

## 2026-12-13 - Living World native stabilization

891 generated asset imports restored in isolated QA checkout. Main/game compile clean, 53-room walkthrough Standard/Lite, 3131 hinterland and 226 audio checks, 217 native interaction/save assertions per mode. See docs/LIVING_WORLD_NATIVE_QA_2026_12_13.md. Full selftest and hosted/device certification open; production HOLD.

## 2026-12-13 - Town Daily Life

Fifteen cosmetic occupational scenes and 15 Standard / 10 Lite background workers across five settlements. 328 Lite and 338 Standard native checks; 53-room Lite regression. See docs/TOWN_DAILY_LIFE_2026_12_13.md. Isolated development only; release candidate unchanged.

## 2026-12-13 - Town Commons

Ten decorative gathering places, 20 Standard/10 Lite citizens and 94 Standard/76 Lite props. Combined daily-life and commons passes: 25 scenes, 35 Standard/20 Lite citizens, 227 Standard/179 Lite props. 1186 native assertions and 53-room regression passed. See docs/TOWN_COMMONS_2026_12_13.md. Isolated development; no hosting change.

## 2026-12-13 - Wayside Life

Nine roadside shelters and background residents in all nine hinterland districts. 4227 native assertions and 53-room regression passed. Full selftest exit 0; 545 PASS lines; 0 FAIL lines; 62.14 seconds. See docs/WAYSIDE_LIFE_2026_12_13.md. Isolated development; production unchanged.

## 2026-12-13 - Wayside Voices

Nine named interactive residents and errands, three limited stock supply baskets, 19 materials/426 Chimes in one-time rewards. 3640 native assertions and 53-room regression passed. Full selftest in progress at checkpoint; not certified. See docs/WAYSIDE_VOICES_2026_12_13.md. Local-only, development branch, release unchanged.

## 2026-12-13 - Domestic Courts

Five public residential garden scenes; ten Standard/five Lite background residents; 128 Standard/94 Lite props. 2756 native assertions and 53-room regression passed. Full selftest result pending at checkpoint; not certified. See docs/DOMESTIC_COURTS_2026_12_13.md. Development branch only.

## 2026-12-13 - Roaming Merchants

Three local moving merchants with six stops, finite save-backed supplies and 100-second scenic route cycles. 33130 native assertions and 53-room regression passed. Full selftest result pending at checkpoint; not certified. See docs/ROAMING_MERCHANTS_2026_12_13.md. Development branch only.

## 2026-12-13 - Festival Culture

Five regional cultural scenes, ten distinct original festival garments and five original 16-second instrumental loops. 2214 native assertions and 53-room regression passed; standalone audio exit cleanup warning remains. Full selftest result pending at checkpoint; not certified. See docs/FESTIVAL_CULTURE_2026_12_13.md. Isolated development.

## 2026-12-13 - Hamlet Gardens

Nine inhabited cultivation pockets, nine unique NPC garments, 201 Standard/143 Lite props, nine one-time gifts. 1875 native assertions and 53-room regression passed. See docs/HAMLET_GARDENS_2026_12_13.md. Local development only.

## 2026-12-13 - Capital Ward Life

All twelve Lebellia wards gain distinct civic pockets, named residents and unique NPC outfits. 173 Standard/145 Lite prop instances. 3566 numeric native assertions, civic contract and 53-room regression passed. See docs/CAPITAL_WARD_LIFE_2026_12_13.md. Isolated development.

## 2026-12-13 - The Living Capital

Twelve landmark exterior designs, enlarged Heartroot, eight high roots/eight ground inlays, vines on 39 facades. Three connected local-only outer maps, three halls and named citizens with bespoke garments, 5184 square world units. 2807 numeric native assertions plus regional save recovery and 53-room regression passed. See docs/LIVING_CAPITAL_EXPANSION_2026_12_13.md. Local development only.

## 2026-12-13 - Crownlands Expansion

Seven new outdoor maps complete an eight-direction capital ring. Four themed solo dungeons (14 combat floors), seven exterior halls and residents with original wardrobes, four capital canopy gateways. Severed Root links to Lower Survey Landing only through existing native charter authorization. 3388 numeric native assertions and 53-room regression pass. See docs/CROWNLANDS_EXPANSION_2026_12_13.md. Local-only; production unchanged.


### Crownlands community follow-through (2026-12-13)
- Isolated candidate after ae512fc: 20 additional named residents with unique costumes and dialogue across ten outer districts, 12 civic pocket pennant pairs and four dungeon emblem sets. See docs/CROWNLANDS_COMMUNITY_POLISH_2026_12_13.md. Runtime acceptance pending full asset import; no production promotion or change to milestone totals.


### Grand Capital civic identity (2026-12-13)
- 39 named building facades, four newly enterable civic interiors (seven capital total), four original costume overlays, twelve readable ward notices. Native 7476 selected checks passed and 57 room traversal; one Standard outskirts cleanup warning open. Prior Crownlands community runtime now checked in both modes. See docs/LEBELLIA_GRAND_CAPITAL_2026_12_13.md. No release acceptance or milestone promotion.


### Grand Capital final civic wave (2026-12-13)
- Four more enterable institutions (11 capital total), unique residents and records; 261 civic checks and 61-room traversal passed. See docs/LEBELLIA_GRAND_CAPITAL_FINAL_2026_12_13.md. Full campaign and matched hosting release gates remain open.


### Lebellia species 3D pilot
- 33 Blender-built models for stationary civic residents, verified Standard and Lite ward contracts; walking rigs and mobile art parity open. See docs/LEBELLIA_SPECIES_3D_PILOT.md.


### Lebellia complete NPC 3D roster
- 127/127 Standard NPCs across capital, interiors, Crownlands, 61 skeletal actor instances; 587 Standard + 130 Lite strict checks passed. See docs/LEBELLIA_ALL_NPCS_3D.md. Browser/device and multiplayer release gates remain.


### Lebellia HD2.5D style restoration
- 84 Blender-sourced eight-direction atlases replace smooth live meshes across both profiles; 3197 strict roster and facing checks passed. See docs/LEBELLIA_PIXEL_SPECIES.md.


### Lebellia armory and population
- 24 diverse civilian appearances and circuits, 12 fitted military uniforms, 4 Inkscribe appearances, 5 local forge weapons. 151 Standard / 132 Lite actors verified. 4388 targeted checks passed. See docs/LEBELLIA_ARMORY_AND_POPULATION.md. Shared economy/browser/campaign certification remains open.


## Dec 14 — Living Universe wave 1
25 Blender meshes, 114 instances, 11 maps, 6667 targeted checks passed. Full selftest open. See docs/LIVING_WORLD_HOURLY_2026_12_14.md.


## Dec 14 — Living Universe wave 2
21 Blender heritage assets at nine districts, nine waysides and three merchant wagons; 18,636 targeted checks passed. Full selftest timeout after 72 passes; full art density and release acceptance open. See docs/LIVING_WORLD_HOURLY_2026_12_14.md.


## Dec 14 — Living Universe wave 3
18 Blender assets; 144/72 streamed biome clusters and 24 arena wall reliefs; 10,471 targeted checks passed. Full campaign and production acceptance open. See docs/LIVING_WORLD_HOURLY_2026_12_14.md.


## Dec 14 — Living Universe wave 4
15 Blender models; 39/23 native-preview prop instances across 12 Underroot and exterior regions; 1308 targeted checks passed. Exterior density and full campaign acceptance remain open. See docs/LIVING_WORLD_HOURLY_2026_12_14.md.


## Dec 14 — Living Universe wave 5
23 Blender environment models, five terrain textures, 384/192 batched frontier clusters, twelve capital ward emblems, three original audio loops, 3738 targeted passes. Full campaign and browser/mobile certification remain open. See docs/LIVING_WORLD_HOURLY_2026_12_14.md.


## Dec 14 — Royal architecture and regional music refinement
12 Blender facade models applied to all 39 buildings; two new musical arrangements and two ambient beds; 2770 targeted checks passed. See docs/LIVING_WORLD_HOURLY_2026_12_14.md.


## Dec 14 — Royal interiors and woodland/marsh scores
19 Blender furnishings, 11 unique room textiles, 22 reused heraldic decorations, two original scores; 844 final targeted checks passed. See docs/LIVING_WORLD_HOURLY_2026_12_14.md. Full campaign and browser acceptance open.


## Dec 14 — Civic performance refinement
Ten commons, fifteen work scenes and twelve Lebellia ward workers gain directional activity and social pose cycles; 7806 targeted checks passed. See docs/LIVING_WORLD_HOURLY_2026_12_14.md. Full campaign certification open.


## Dec 14 — Occupational workshops and spatial sound
10 Blender models, 15 refined workstations, six original cues and one pooled spatial voice; 1040 targeted passes. Worksite mesh budgets improved. See docs/LIVING_WORLD_HOURLY_2026_12_14.md; campaign/browser acceptance remains a separate gate.


## Dec 14 — Songs of the kingdoms
Five regional instruments and original short phrases in existing commons; 580 targeted passes. Previous 7d9005b completed 545/545 native Lite selftest. New checkpoint campaign and hosted acceptance distinct. See docs/LIVING_WORLD_HOURLY_2026_12_14.md.


## Dec 14 — Living commerce and interface audio
Five original merchandise models and five new UI cues; three existing caravan displays reflect saved stock. 29963 targeted passes, previous 0d784cb native Lite selftest 545/545. New campaign/browser acceptance remains distinct. See docs/LIVING_WORLD_HOURLY_2026_12_14.md.


## Dec 14 — Adventure audio palette
28 original combat, reward, crafting and regional footstep cues; 552 targeted assertions and regional/loot contract suites passed. Previous f8e4c08 native Lite selftest 545/545. See docs/LIVING_WORLD_HOURLY_2026_12_14.md for current checkpoint regression status and open audio/browser acceptance.


## Dec 14 — Regional hospitality and furnished lodgings
31 original Blender assets, eight original woven rugs, ten commons and ten inns/lodges decorated; one pooled dining cue, loot/treasure interaction feedback. 767 targeted assertions passed; 61-room walkthrough passed. Previous 9cae440 full native Lite selftest 545/545. See docs/LIVING_WORLD_HOURLY_2026_12_14.md for release limitations.


## Dec 14 — Inhabited lodging and commons lanterns
Candidate based on df86af3, includes pending 27-model architectural integration. New lodging_patrons.gd adds ten room-owned cosmetic patron groups (20 Standard, 10 Lite); existing regional character sheets and directional turn-taking, distance-throttled 4Hz updates, reduced-motion support, no quest/shop/network authority or collisions. Ten existing commons gain rear-margin decorative lantern displays using existing model, no lights or new geometry imports. Expanded real scene-builder fixture with minimal world host, both profiles, actor clearance via native physics point queries, animation and reduced-motion checks: 634/634, zero failures, no script/engine errors (job_25f363e9eb48, arch-populated-scenes-gte1_llr). Full-world boot probe timed out (124) after BOOT_STAGE instantiated, before root.add_child returned; scene load and instantiation succeeded, exact ready-phase bottleneck not confirmed. No new maps, full-world visual/campaign acceptance, commit, push or deployment. Preserve candidate and test evidence; investigate ready-phase startup before widening scope.


## Dec 14 — Lebellia browser refresh stabilization
Owner reports page reload upon capital travel on production 56ab889. Isolated remote browser also stalled at entry to game, could not reach travel; exact client crash cause unconfirmed. Existing shell does not automatically reload on WebGL context loss. Lite capital civilians share four species atlases instead of 24 unique 800x640 RGBA textures (20 fewer, about 39 MiB raw pixel storage), preserving all distinct resident IDs and routines. Standard appearance unchanged. Lite frame cache capped at 128, released when capital stream is discarded, Lite capital character shadows disabled. Base owl_wayfinder sprite restored to Web export, variants remain excluded. Browser-local travel stage markers distinguish entry begin, loaded, save success and save failure; interrupted capital transition selects Performance on next launch. No progression, fees, save migration or shared endpoint changes. Native actual capital builder + atlas test 4679 checks, 0 failures; full native Lite gate/Willowmere/return/save smoke 48 checks, 0 failures. Mobile browser retest required; not a proven browser crash fix.


## Dec 14 — Emergency staged capital travel and compact mobile budget
Owner confirmed browser still refreshes on production f096ecf. Previous texture-only patch did not resolve observed client issue. Root browser crash cause still unproven. TRIGGERcmd advisory swarm 6b204abe4efa2a0015c8b9ea all three timed out; direct SentinelX implementation. Preserve complete native builder and split same city construction into 53 callable stages; web capital gate entry pauses travel at origin, blocks duplicate interactions, yields one stage per rendered frame, groups nodes and commits original movement/save transaction only when destination ready. Failed save returns to origin and unloads city. Loading overlay and durable browser-local stage marker; no automatic reload or progression changes. Browser Performance profile removes repetitive side trim, half facade vines and some redundant street ornament; 39 buildings, Heartroot, routes, services, 24 civilian IDs retained; viewport scale .55 vs .7. Actual minimal native capital construction fixture 808 direct children vs prior 1414 (42.9% reduction); 4679/4679 asset/build checks and 55/55 staged travel checks, including Willowmere return and deliberate failed-save rollback, native QA flags emulate browser branch. JS syntax passed. Full campaign regression started separately; real iOS WebKit travel remains unverified. No new content changes or auth/network changes.


## Dec 14 — Capital memory handoff and browser travel qualification
Production fdbce67 verified READY; local exact Web export compiled (96,614,872-byte PCK), actual isolated Chromium desktop and mobile-viewport startup both passed WebGL2, IndexedDB, render variance, zero page/request errors (capital-web-boot-qa-lm0q7ojt). This wave evicts disposable source visual patches and inactive rooms, drops animation-cache references and yields two frames before city construction; freezes unrelated game processing, aborts incomplete scene if source changes or player dies, releases partial lamps and restores source visual batches without committing a save. Loading progress reports stage count, first actual draw gets a separate browser diagnostic, and landing animation backing canvas is released after launch. Native dispatcher travel smoke 66/66 with source-cache eviction, duplicate entry, Willowmere, save rollback, partial cleanup and checkpoint preservation; Godot shutdown reports four ObjectDB instances and two retained resources, not runtime test failures. JS syntax passed; new loopback-only browser travel test uses a generated disposable QA checkpoint, actual UI input and read-only post-travel IndexedDB inspection. Browser and physical iOS travel not yet certified for this candidate. No player save migrations, story expansion, credentials or endpoint changes.


## Dec 14 — Illustrated regional loading atlas
Implemented six original 960x540 vector illustrations (Chimecross, Cloudgrove, Lebellia, Willowmere, Underroot, Great Plains) with distinct landscape silhouettes, regional epithets, spoiler-light lore and wayfarer tips. Browser-only loading atlas: existing staged Lebellia travel selects its own card, Standard initial boot cycles the six cards only while genuinely loading, constrained or reduced-motion profiles use a still. A subtle optional CSS illumination loop replaces video decoding; no forced delay, no audio, no new gameplay scene resources. UI preserves actual progress and hides artwork on boot completion, save, failure or context loss. The export copy list includes atlas assets; total SVG+controller bytes 62678. Reproducible original artwork generator and actual-shell stub-engine Playwright fixture, 42/42 checks on 1280x720 desktop, 844x390 landscape and 390x844 portrait. Preview JPGs under docs/reviews/loading-lore; not game payload. Other destinations do not yet have staged map loading callbacks; no new travel mechanics or physical iOS certification. Existing capital browser test remains outstanding (reached 25/53 before 45s budget). Preserve previous uncommitted tools/capital_browser_travel.py fixture. No main or production promotion.


## Dec 14 — Painted Atlas and living sprite vignettes
Six original generated painterly region masters transferred to Defiant and retained at workspace/bellroot-loading-atlas-masters-20261214 (SHA-256 receipt in cinematics.json). Browser assets: six 960x540 WebP Standard landscapes, six 640x360 Lite landscapes, six 20-frame lossless WebP actor strips cropped from genuine 80x80 directional game sprites, 12 sprite characters. Standard mode animates walking and sparring through CSS steps; no second Godot scene, audio or video. Lite/reduced-motion downloads no sprite strip; WebP failure falls back to the original vector cards. Return-visit tips rotate only after successful staged Lebellia save; no character save changes, forced viewing delay or map travel changes. Six region cards rotate during Standard boot; dedicated staged region travel remains Lebellia only. Maximum Standard art+strip under 160 KB, Lite art under 60 KB. Actual-shell isolated Chromium stub-engine fixture 63/63 checks across desktop and both phone orientations; confirmed moving frames, reduced profile request avoidance, real progress, return notes, completion and error cleanup. Verified asset sizes, frame variation and original image SHA hashes. Review captures and animated GIF are docs-only, not served at runtime. Full exported Web gameplay and physical iOS travel still outstanding; no main/production promotion. Preserve separate local capital browser test fixture edit.


## Dec 14 - Storybook courtyard depth pass
Owner wants worlds to approach the landscape loading-art mood. Added five one-surface Blender garden compositions (woodland, royal, sky, marsh, root), 12,780 triangles, 1,461,364 GLB bytes total, within existing rear court footprints. Root court uses glowcap shapes and a small brass condenser as hybrid-technology environmental storytelling; no added real-time lights or colliders. Replaced primitive rear trellises and planters and redundant front pots; reused 3D-derived character atlases for all five courts, improved scale, visitor conversations and reduced-motion behavior. Added one Standard visitor per court (five total); Lite remains one resident per court. Four existing Refuge residents now use existing baked sheets instead of simplified fallback models. Native focused final 357/357 both profiles, real-world Lite 1043/1043 including path/platform/door clearance and stream cleanup, five isolated actual-renderer preview captures. Shutdown still reports four ObjectDB instances and two resources retained; no leak-free or browser performance certification. Full Standard world and mobile browser acceptance pending. No new maps, quest/save changes, or production promotion. Candidate retains earlier unresolved travel branch divergence and does not include separate UNAA lore branch.


## Dec 14 - Storybook retreats and public gathering art pass
Configured TRIGGERcmd Bellroot Swarm run 6b2090134efa2a0015c8cf92 returned three advisory worker timeouts (exit 124 each); no edits attributed to it. Direct SentinelX candidate delivered five original single-surface retreat compositions (tea, reading, lily basin, wind bells, root condenser-lantern), 9,552 triangles, 999,356 GLB bytes, replacing primitive furniture within existing footprints. Animated motes remain bounded, one in Lite and two Standard. Ten existing commons use actual Blender-derived directional citizen atlases for their existing 20 Standard/10 Lite residents, smaller visual scale, no extra shadows. No new colliders, dynamic lights, population count, quest or save changes. Godot import exit 0, focused both-profile 535/535, integrated Lite commons 242/242, five isolated renderer previews. Full Standard world and physical mobile performance still outstanding. No main promotion; other lanes, pending travel fixture and lore branch unchanged.


## Dec 14 - Living Heartroot canopy
Replaced eight elevated primitive capital branches with shared one-surface Blender canopy meshes. Standard variant 1,208 triangles, Performance variant 388 triangles; both combined GLBs 193,364 bytes. Sculpted bark facets, forked limbs, foliage and Standard-only hanging vines, all above 10m local clearance; unchanged branch count, ground inlays, facade vines, collision, lighting, weather, gameplay and save authority. Focused native test 120/120 both profiles and actual Standard capital overview capture passed; Compatibility renderer reported existing depth-of-field warning. Full native regression still requires completed receipt before release acceptance. No production promotion or other lane changes.


## Dec 14 - Cloudgrove hanging gardens and cloudfall vistas
Three original Blender one-surface cliff compositions (long cascade, short rill, suspended flowering planters), 4164 triangles and 510020 bytes total. Standard places six at landing, Dewdrift, wind garden, Cloudbell, Silverwind and Larkglass; Performance places three representing all three compositions. All geometry below walkable ground; bounded cloud-rim viewing gaps reveal the features, no added colliders, lights, new map regions, quest or save changes. Water is static sculpted scenery, not fluid simulation. Native focused final 82/82 both profiles; actual Standard Cloudgrove landing screenshot inspected and saved. Updated obsolete Cloudgrove world-expansion fixture mock world property and moved old open-sky probe away from existing Silverwind bridge; corrected fixture passes five room checks plus bridge and open-sky tests. Earlier Heartroot full regression timed out at 440 PASS, zero FAIL lines, no completed certification. Both waves remain local candidate work, not committed or promoted. Full regression and browser/device verification outstanding.


## Dec 14 - Cloudgrove floating kingdom / consolidated checkpoint
Four original single-surface Blender models: garden, shrine, waterfall, bridge swag. Five scenic nonwalkable satellites plus six bridge ornaments in Standard, two plus two in Performance. Bounded cloud gaps, no new collisions or lights. Godot import, final 351/351 and earlier Cloudfall 82/82, existing five room and bridge fixture, two actual world screenshots passed. Full native Performance selftest 545 PASS, selftest failures: 0, exit 0; this supersedes the earlier timeout for the combined Heartroot/Cloudfall candidate. Native Standard full regression and physical mobile/browser verification remain outstanding. TRIGGERcmd status used read-only; SentinelX generated and wired assets. Dedicated candidate only, no production deployment.


## Dec 14 - Cloudgrove living waterfalls and gilded garden details
Previous combined scenery checkpoint 4077e2e316888c88308913c6e2cbb26a135f9ebb pushed after 545/545 native Performance selftest. New flow wave: explicit per-face binary UV mask on cascade, rill and satellite waterfall GLBs, verified glTF accessors and imported mesh arrays. Shader animates downward highlights on water only; one mesh per composition remains, no screen/depth sampling or new colliders/lights. Stream-owned per-waterfall driver reads live reduced-motion option, freezes phase and removes shimmer when enabled. Standard five animated falls at 20 Hz update cap, Performance three at 8 Hz, lower intensity. Hanging garden gains gilded chain rings and pendants; existing footprint preserved. Import exit 0, flow 80/80, Cloudfall 82/82, satellite/bridge 351/351. Actual Godot 12-phase render and world visual pass, 2947-7102 changed pixels vs phase zero at threshold 3. Screenshots and rendered GIF saved in docs/reviews/cloudfall-flow. Full new native regression started, no final receipt yet; uncommitted candidate, no production change. No new inhabitants or walkable islands. Full Standard and browser/device verification remain outstanding.

Follow-up: full native Performance regression completed 545 PASS, selftest failures: 0, exit 0; development checkpoint approved, no main promotion.


## Dec 14 - Cloudgrove celestial kingdom architecture, citizens and soundscape
Prior animated waterfall wave committed/pushed at 48a8014989228fbd6b290f2480bc9dd613443088 after 545/545 native Performance selftest. New original Blender celestial kit: normalized ivory/lapis curved-roof house, ornate tower crown, bell arch, flowering urn, rooftop observatory lens; 5754 triangles and 596892 GLB bytes combined, single mesh/surface each. Existing Cloudgrove house/tower visual replacement with fallback, unchanged door/collider locations; Cloudbell shrine, Dewdrift nursery four planters and Zephyr observatory upgraded. Six new cosmetic directional-atlas residents in Standard, three in Performance, bounded fixed-site work poses and reduced-motion behavior. Original 48-second stereo wind/water/bell sound bed synthesized locally with NumPy and encoded via FFmpeg; 273071 bytes, peak .24, RMS -27.53 dBFS, seam step 0; no third-party samples or model weights. Existing musical score/routing preserved, regional environmental bed switched to new track. Godot import passed; focused native 113/113, settlement audio 33/33, existing waterfall motion 80/80, bridge/door/open-sky fixture passed. Five actual world render captures saved in docs/reviews/celestial-kingdom; image retrieval connector failed, human visual acceptance pending. Audio test emitted 12 ObjectDB and six resource shutdown retention warnings; Compatibility renderer depth-of-field warning. Studio toolbox and Blender/environment/audio skills consulted. TRIGGERcmd advisory swarm run 6b20d8bb6feda80014c1f586 timed out on all three tasks; no edits attributed to workers. Full new regression and browser/device verification outstanding; candidate local, no production change.

Follow-up native Performance regression: 545 PASS, selftest failures: 0, exit 0. Visual inspection and physical mobile remain outstanding. Development checkpoint only.


## Dec 14 - Cloudgrove Citadel of Wisdom sculpted foundation pass
Previous celestial checkpoint daa0c7d879066bad85a25d0a3bbb86164717621c committed and pushed after 545/545 native Performance selftest. New six original Blender kit assets: crown and garden cliff strata, roof-mounted archive spire, engraved tablet, scholar desk, formal wisdom terrace. 10536 triangles and 1105688 GLB bytes combined. Replaced foundations under all 12 inhabited islands using authored irregular faceted rings, reliefs and masonry ribs; no walkability, bridge, collision or save changes. Added one roof spire, two scholar desk replacements, one tablet and two landscaped reading terraces at Larkglass; 18 authored new/replacement instances verified in actual world. Two added scholars: turtle sage and owl chart apprentice; existing regional citizens now 8 Standard/4 Performance. Final Godot import exit 0; citadel 198/198, celestial 131/131, flow 80/80; existing bridge, room access and open-sky checks passed. Actual archive, fortress and wisdom screenshots saved and visually inspected; Compatibility depth-of-field warning remains. Sculpting is authored procedural mesh geometry rather than manual high-poly sculpt; cliff/deck continuity and path authority preserved. TRIGGERcmd configured Bellroot Swarm run 6b20dbbf4bf64200137fcf8f returned three advisory timeouts; no worker edits attributed. SentinelX directly produced and integrated assets. Full new regression pending; no new commit/push or production promotion. Major palace interior, expanded traversable terraces, bespoke outfits, broader terrain silhouettes and device certification remain outstanding.

Follow-up native Performance regression: 545 PASS, selftest failures: 0, exit 0. Development checkpoint only.

## Dec 15 - Cloudgrove scholarly wardrobe and Grand Academy annex
Eight original Blender owl models, each rigged with six expected joints, eight 800x640 Godot pixel atlases, all 640 cells populated and all 64 model/direction combinations with three or more distinct sampled stride frames. Eight named interactable NPCs, four short roaming routes; sky atlas and dialogue portrait support. New 16x12 Academy island connected south of Larkglass by 4x6 bridge, using existing deck, rail and cliff construction. Append-only enterable 12x9 Grand Academy room, lecture slate lore and Cloudgrove audio routing; atlas updated. Five original one-surface Blender models (lectern, bench, orrery, cabinet, roof crown), 4304 triangles, 416984 bytes; seven furnished instances with seven colliders and open aisle. Isolated actual Godot asset/room smoke 37/37; static route sample and GLB check passed. Full-world import timed out on prior attempt; full regression, actual world traversal, dialogue and visual acceptance remain outstanding. TRIGGERcmd Status 6b20e57c6feda80014c1f7f9 points to separate dirty integration branch; left untouched. No independent writing agents or production promotion. This is a development candidate, not a certified release.

## Dec 15 - Cloudgrove Academy curriculum and scholarly wings
Added two connected 12x12 walkable annex islands, Lenswright Laboratory and Windscript Scriptorium, with append-only room IDs, two 6x4 bridge decks, updated atlas and regional ambience routing. Six original Blender props (astrolabe, alchemy bench, scrollrack, writing table, planter, banner), 4,972 triangles / 499,640 GLB bytes, 19 new furnishing/courtyard instances. Three optional location-taught arts for all five callings: Skyward Aegis (level 8, spirit shield), Aether Lens (level 12, spirit slow blast), Quillwind Step (level 16, agility dash). Each costs one existing skill point, supports regular ranks/modifiers and six-slot loadout; reread historical lessons freely. Explicit study prompts and room labels, Skills catalogue and institution hints; duplicate learning and combat blocked, failed-save grant rollback, respec forgets lessons and refunds points, no shared-session training or casting until server support. Existing combat kinds and icon assets reused. No new quest or authoritative history revelation. Actual Godot focused tests: room action and save fixture 33/33, all-five-calling skill integration 230/230, realm atlas 320/320, depth prop/collider and grant checks 59/59, all four changed major scripts compile without reported errors. Total 642 checks, zero failures. No full live campaign, real combat playthrough, device visuals or production certification yet; dedicated feature checkpoint only.

## Dec 15 - Faculty dissertations and the Missing Year research trail
Five calling-specific faculty specializations at level 24: Bellstaff Celestial Arcanist (Astral Concord), Bow Astral Ranger (Starline Shot), Blades Windblade Scholar (Quillstorm Cut), Hammer Astral Knight (Citadel Vow), Windhook Skywarden (Rootwind Convergence). Each requires its faculty foundation lesson, four physical research records, and one available skill point. Faculty correspondence desk and existing named scholar NPC guidance, plus skill-panel progress and missing-location hints. Research trail visits Driftglass Archive, Zephyr Observatory (forbidden appendix), Moonweave Reading Room and existing Suspended Root Gallery; competing records remain uncertain lore. Per-calling research persists through respec while paid techniques are forgotten. Research and original root-gallery resident record saved together with rollback; no duplicate rewards, no menu shortcut, and solo-only training/casting. Reuses current combat kinds, icon assets and writing table; no new dungeon, equipment, class change or independent professor quest UI. Godot dissertation fixture 215/215, foundation skills 230/230, room lessons 33/33, depth props 59/59; 537 focused checks total, zero failures. Five affected scripts checked with no reported errors. Full real campaign/combat playthrough, device visual QA and production integration remain outstanding.

## Dec 15 - Hall of the Five Orders and ceremonial commissions
Added a connected 16x10 floating convocation island and 4x6 skybridge, enterable faculty hall with reused authored manuscript racks, banners, writing table, garden courtyard and roof crown. Atlas and ambience routing updated. Level 40 faculty certification requires dissertation learned, rank 2, valid modifier, equipped dissertation art and three additional records at Dewdrift Conservatory, Cloudbell Bellhouse and Silverwind Herbarium. Per-calling advanced records and certification persist through respec. Commission five distinct armor items using local materials and 250 Chimes, with one owned set at a time. Research, certification and commissions roll back on failed save; interactions are solo-only. New regalia palettes reuse existing original Bellroot animated silhouettes and depth masks, not new Blender sculpts: 40 color/depth layer pairs across four pose families plus five inventory icons, all imported in Godot. Skills detail displays certification, research gaps and recipe. Godot order fixture 262/262, atlas 326/326 and dissertation 215/215, totaling 803 focused checks; all checked scripts reported no parse errors. Broader citadel smoke did not return a completion receipt; real combat trials, visual QA, full campaign and production integration remain outstanding. This is a faculty build review, not an enemy encounter.
