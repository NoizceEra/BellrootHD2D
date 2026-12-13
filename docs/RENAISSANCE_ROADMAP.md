# Bellroot Renaissance ? active milestone and closure ledger

Current candidate: performance/pseries-streaming, Waves 13-15 local closure (2026-12-09). This is the active status document, not a declaration of production certification. Main remains separate until release gates pass. The full Wave 1?9 history, including original acceptance criteria, artwork links and exact test evidence, is preserved at [Wave 9 checkpoint](https://github.com/NoizceEra/BellrootHD2D/blob/be4ba94e4595b0dab3dedfe178588cd7791b1d9a/docs/RENAISSANCE_ROADMAP.md). Do not overwrite historical evidence with a retrospective completion claim.

## Milestone audit ? original architecture
| Track | Verified or recorded | Open |
|---|---|---|
| M1?M10 | Ten recovery records exist; earliest Git history is a multipart initial upload, not ten original milestone definitions | Original scope/provenance or owner-approved retrospective acceptance; do not invent definitions |
| M11?M25 | Fifteen historical records; prior campaign implementations and native evidence; fresh M15 Lite/touch, M21 professions, M25 save and graphical layout | Individual historical requirements, owner story/art approval, in-game browser Save/Continue, real phones |
| M26?M31 | Shared identity, transport, regional combat, private expedition; prior local engineering evidence | Matched hosted journey, recovery and operational tests |
| M32?M35 | Guild/social, trade/economy, living-world and engineering candidate; fresh M34 living UI | Production schemas 003/004, verified encrypted DB restore, matched deployment, physical devices, hosted capacity |
| R1?R9 | Regional gear, tactical arts, art, stewardship, Studio slices; see execution ledger | Remaining R-series acceptance, real hosted operations and original art breadth |
| P1?P9 | Modular kingdoms, indexed scenery, bounded caches, optional packs, performance diagnostics | Continuous mainland/entity streaming, browser cold/warm and GPU/frame-time measurement, release/recovery |

References: [Milestone Ledger](MILESTONE_LEDGER.md), [Refinement Ledger](R1_R9_EXECUTION_LEDGER.md), [Performance Ledger](P1_P9_STREAMING_AND_RELEASE_LEDGER.md), [Cumulative Audit](CUMULATIVE_ENGINEERING_AUDIT_2026_12_08.md), [M35 Release Runbook](M35_RELEASE_RUNBOOK.md).

## Renaissance acceptance matrix
Status refers to implemented slices, not percentages or certified completion. All 15 have work in source; none is automatically certified by a Git push.

| ID | Delivered through Waves 13-15 local closure | Closure gate |
|---|---|---|
| REN-01 Stability | Touch ownership, menu coalescing, diagnostics, Lite budgets, M25 actual graphical window test | Physical iOS/Android Automatic/Performance menu, casting, save/continue, browser navigation/context loss and matched live release |
| REN-02 Combat feedback | Bounded VFX, reaction cues, six-slot solo combat, companion skill frames | Review all callings/tiers, telegraphs, accessibility, balance and device frame-times |
| REN-03 Customization | 83 frog styles, 35 original new models, 14 ensembles, earned filters, eight optional packs, save rollback, legacy appearance protocol | Authoritative shared achievement/appearance ownership; final fit/device review |
| REN-04 Ecosystems | Bestiary/drop index, Fen solo/shared encounters, elites, nine Chorlings, original Lilychime/Fen art, quest-earned shared roster and server abilities | Shared companion selection persistence, party-vault abilities, wider combat/respawn/reward authority, ecology and hosted/device follower QA |
| REN-05 Environment | Reedgate, Fen, real interiors, garden batches, four resident circuits, traveling vendor, visible vigil lanterns | Broader distinct settlements, richer schedules and art/route/device review |
| REN-06 Audio | Five synthesized region themes, fade transitions, footsteps; Siltbound mapping corrected | Mix and ambience review, terrain variety, device and shutdown cleanup |
| REN-07 Skills | Solo six-slot loadouts, Steamveil/Cinderwind, existing tactical arts, nine shared Chorling commands and mastery | All tiers/callings balance, shared six-slot/skill and status authority, hosted tuning |
| REN-08 Professions | Rank progression, specialty recipes, Fen gathering/cooking, rollback, journeyman Lilyglass Salts and server-gated Fen masterwork crafting | Broader material sinks, profession-specific shared mastery and balance |
| REN-09 Willowmere | Level-12 ferry, Reedgate and Fen streamed separately, interiors, chapter, local/shared ecology and dungeon, safe reload, local festival | Hosted matched journey, richer districts/quests and optional art scaling |
| REN-10 Housing | Local 300-Chime deed, six furnishings, two authored positions each, storage/placement and rollback; optional shared quest-earned deeds and read-only permissioned showcases | Physical shared interiors/visits, broader art and free placement, schema/hosted acceptance |
| REN-11 Social/events | Existing guild/social infrastructure, Twin Sluices, private parties, solo Lantern Vigil, durable Fen/Reedmarsh renown and three restoration milestones | Recurring shared festivals, physical guild halls, moderation and real hosted journeys |
| REN-12 Endgame | Four solo expedition contracts, patrol, seven finite solo dungeons, two shared vaults | Broader difficulty/economy balance and hosted cooperative play |
| REN-13 Narrative | Three Testimonies, Listening Waters, permanent choice, vigil dialogue/achievement | Deeper consequences, branching quests, secrets, owner lore approval |
| REN-14 Studio | Region registry, read-only tools, isolated Willowmere pilot draft/validate/diff/save | Apply actual authored scene module with dependency checks, review and safe rollback; richer visual authoring |
| REN-15 Release | Candidate builds, regression, content compatibility, lean Web export | DB backup/isolated restore, migrations, exact client/server release, real device/browser/hosted acceptance and rollback |

## Regional bestiary preview — Dec. 12 private native wave

This is an isolated playtest, not a production update or a shared-world release. Six of the 24 exclusive concepts now have playable implementations.

| Encounter | Local pocket | Attack / first-clear material |
|---|---|---|
| Sailwhorl | Cloudgrove, Galecrest Verge west shoulder | Alternating wind spokes / Spiral Vane |
| Willowsnap Gharial | Willowmere, Lilyglass Fen southeast bank | Locked V-shaped snap / Willow Fang |
| Spoutling Gargoyle | Lebellia, southwest service yard | Narrow fountain jet / Fountain Patina |
| Rushclaw Grazer | Great Plains, Outer Watch southeast field | Rake-claw strip / Rushbarb |

Run `python tools/launch_regional_exclusive_preview.py <id>` with Godot 4.7.2 available and the project already imported. IDs: `sailwhorl`, `willowsnap_gharial`, `spoutling_gargoyle`, `rushclaw_grazer`; the original `marmot` and `choir` previews still use the same launcher. The selected fight runs solo in a disposable save. Four new material drops are registered and earnable; their future craft recipes are not wired.

The native preview verified 101 combat, tell, boundary and reward assertions; placement smokes verified 85 more. The full native game selftest passed 543 checks with zero failures after correcting the stale wardrobe count. Original atlas QA checked 480 actual cells at standard and half size. These runs do not substitute for physical device review, multiplayer authority, or release QA.

## Regional bestiary Wave 3 — private native playtest

This adds a second optional regional exclusive in each of the six regions. Six new first-clear drops are available only in the disposable previews; no crafting recipes, normal spawn-table changes, shared rewards, or deployed changes are included.

| Encounter | Pocket | Counterplay / material |
|---|---|---|
| Candlecap Mole | South gate off-road bank, Chimecross | Leave its locked burrow mark / Burrow Wax |
| Hushdraft Fennec | Nursery-side lower wild shelf, Cloudgrove | Step outside the dash stripe; the wake is harmless / Hushdown Tuft |
| Reedglass Strider | Lilyglass Fen southwest bank, Willowmere | Dodge the pinned dew globe / Amber Reedglass |
| Marchbox | Southeastern service yard, Lebellia | Read the two-count windup, cross to the silent side / Lapis Drumskin |
| Fossilfern Titan | Brass Archive southwest shelf, Underroot | Take the opening between two root lanes / Fossil Frond |
| Thistlebeard Bison | Outer Watch northwest verge, Great Plains | Take either opening in the broken stomp ring / Thistle Fleece |

Use `python tools/launch_regional_exclusive_preview.py fossilfern_titan` for the Underroot fight, or pass `candlecap_mole`, `hushdraft_fennec`, `reedglass_strider`, `marchbox` or `thistlebeard_bison`. All six earlier encounters can still be selected. The launcher uses an isolated save, with real streamed terrain and gate transitions in the relevant test routes.

Native evidence: 161 encounter checks and 119 placement checks passed. The base game native selftest passed 543 checks with zero failures. Atlas validation covered all 720 authored cells, full and half size across all eight directions. This is not hosted, multiplayer, browser or physical device verification.

## Regional bestiary Wave 4 — private native playtest

This round adds a third optional exclusive to each region in the private roster (18 of 24 authored concepts are playable). These are solo fixtures with original animated atlases and six first-clear materials, not normal spawns, shared rewards, live content, or new recipes.

| Encounter | Pocket | Counterplay / material |
|---|---|---|
| Cobblepeck | Southwest wall verge, Chimecross | Stand between three fixed falling-stone marks / Loose Slate Cog |
| Thundercomb Roc | Far northwest Galecrest shelf, Cloudgrove | Cross from the amber storm lane to the pale, labelled quiet stripe / Comb Plume |
| Lilyglass Lurker | Lilyglass Fen northeast bank, Willowmere | Step out of the two solid ripples; the pale rings fade harmlessly / Glasslily Film |
| Hedge Herald | Northwest archive service yard, Lebellia | Take an open wedge between the three hedges / Gilt Hedge Sprig |
| Veinlight Borewyrm | Southeast shelf in Silt Accord, Underroot | Sidestep the locked emergence seam; small tracing lights are harmless / Veinlight Scale |
| Prairie Dustcloak | South-central grass at Outer Watch, Great Plains | Exit the narrowing funnel, then strike the lit tuft / Sunseed Floss |

Use `python tools/launch_regional_exclusive_preview.py thundercomb_roc`, or pass `cobblepeck`, `lilyglass_lurker`, `hedge_herald`, `veinlight_borewyrm`, or `prairie_dustcloak`. The launcher uses Godot's normal terrain and route logic for the encounter but gives it a disposable solo save. All earlier preview IDs remain available.

Native evidence: 161 encounter and 124 placement assertions passed. Atlas validation covered 720 authored cells in both standard and half detail across all eight facings. Full native stock selftest passed all 543 checks, and four Lite launcher checks covered the new Cloudgrove/Silt Accord previews and earlier Lumenwater/Brass Archive routes. No hosted, multiplayer, browser or physical-device checks in this scope.

## Delivered waves
| Wave | Focus and evidence |
|---|---|
| 1 | Mobile and VFX foundation, wardrobe, first Willowmere pilot |
| 2 | Field professions mastery and regional recipes |
| 3 | Six-slot solo skills, loot and bestiary |
| 4 | Cottage, expeditions, chronicles, audio and Studio pilot editing |
| 5 | Reedgate, heritage readiness and palette wardrobe |
| 6?7 | Original Renaissance/Heritage models, optional packs, companion interface (eight original rigs refreshed), manual/auto and bonds |
| 8 | Lilyglass Fen, Listening Waters, two interiors, Lilychime placeholder, three-floor solo Siltbound Vault |
| 9 | Shared Fen, Twin Sluices, private Siltbound Vault, nine companion appearance IDs, Web 92.230 MiB; 539 native + 172 server passed |
| 10 | Scheduled residents, traveling merchant, Lantern Vigil, new original Lilychime art, three Fen creature variants, Willowmere music, milestone and storage audit |
| 11 | Quest-earned shared Chorling roster/mastery, server abilities and cooldowns, shared companion menu, Fen Masterwork Counter, solo Lilyglass Salts |
| 12 | Expanded solo cottage, move/store/place six furnishings, optional shared deeds and permissioned showcases, Bellkeeper Order restoration milestones |

## Wave 10 acceptance evidence
- Four authored 24-second local circuits, 4 Hz near-player animation, moving labels, vendor pauses near player. 192 collision samples per Lite/Full run. Merchant is proximity-gated, uses existing local transactional shop. No new shared inventory or unrestricted trade.
- Lantern Vigil after completed Listening Waters; two Wickthread and one Lantern Amber consumed, 60 Chimes and Lantern Broth granted once, persistent boolean, choice-specific dialogue and visible lantern cluster. Save rollback, invalid flags and reload/stream re-entry tested. This is a local story celebration, not recurring server festival.
- Original Lilychime water-lily model and three regional Rainwick/Echo Burl/Lantern Snail visual variants on existing rigs. 480 color frames checked for alpha/clipping; canonical species/combat/loot IDs unchanged. Older clients retain baseline art, current client applies known variants locally and to Fen remote actors. 1,080 Chorling frames passed; 360 variant frames per Lite/Full smoke. Not three new combat species.
- Willowmere gets its own synthesized theme; Siltbound Vault correctly maps to depths. Region cache remains bounded. Audio mix and shutdown leaks remain open.
- Fresh backwards audit: M15 Lite/touch, M21 professions, M25 save contract, M34 living UI, REN04 audio/journeys, REN05 Reedgate, REN08 Fen and Chorling smoke passed. REN05 still 220 root children within original 230 budget. M25 original headless test used a synthetic 64x64 viewport; graphical test originally mixed logical units with physical pixels. Corrected test requires graphical window, checks actual logical bounds and last calling scroll. Passed native windows 1280, 640 and 390 pixels; not physical-phone certification.
- Latest full regression before the last regional creature visual integration: 539/539; final combined regression 539/539, zero failures. Final loopback passed (zero failures). Final Web export 96,834,454 bytes (92.349 MiB), passed. Server code unchanged in Wave 10; 172/172 Wave 9 server baseline is historical, not a fresh full server run.
- Storage: 26 old ignored QA index.wasm files (one SHA-256 group) compressed in place on NTFS, 505,340,212 allocated bytes reclaimed; every content SHA identical before/after. No deletion or hardlinks. Current Wave 9/10 outputs untouched by compression. Source docs remain in Git. QA logs under build/qa/ren10, including archive-storage.json.
- Known warnings: Wave 10 focused Full reported 4 ObjectDB instances at shutdown; older Fen smoke 15. Deliberate failed-save warning expected; cleanup still open. No claim of live release or physical device certification.

[Original Lilychime render](images/ren10-lilychime.png) ? [Fen regional creature models](images/ren10-fen-creatures.png)

## Wave 11 acceptance evidence
- Nine server-defined shared companions. Drizzlet starter; remaining companions unlocked from existing authoritative quest-step receipts, Lilychime requires two Twin Sluices credits. Mastery 0/1/2 at 0/3/5 relevant credits, +0/10/20% ability strength (rounded). Verified quest-earned ownership persists through existing character progression; guest progress resets with the session. Selection is server-owned for the connection, not yet durable. Existing solo Dewberry/bond progression and legacy cosmetic-only clients remain separate.
- Manual shared abilities: three fixed-damage attacks, two shields, heal a nearby engaged participant, delay a real pulse, mark the next normal attack, and restore spent encounter energy. Requires server-owned entitlement, server movement/range, prior same-character damage contribution, living participant, energy/global cooldown, useful target and account/session-bound companion cooldown shared across encounters in a server process. No client-controlled strength or solo stat mutation. No companion ability in private party vaults; no automatic shared assists or solo passive parity.
- Godot negotiated roster/selection, visible selected follower, shared companion menu, cooldown feedback and T/Assist command. Real loopback verified nine entries, unearned local Lilychime rejected, starter Drizzlet equipped, solo selection unchanged and previous cosmetic client still visible. Server tests exercise receipt replay, selection epochs, type coercion rejection, cross-encounter cooldown, actual damage/heal/ward/mark/delay/energy effects. Shutdown cleanup remains open (final loopback: five ObjectDB instances).
- Fen Masterwork Counter, at the shared arrival dock, permits existing compatible tier-four recipes after two server-earned Twin Sluices credits. No buy/sell there. Existing transaction validates materials, currency, calling compatibility and replay receipt; no new item IDs, schema or production DB writes. Solo Lilyglass Salts unlocks at five Willowmere cooking practices, consumes two Lantern Amber and one Wickthread for existing Mire Salts.
- Final QA: 539/539 native checks passed; 179/179 server tests passed; final Godot loopback zero failures; fresh REN02 professions, M33 economy UI, REN08 Fen and Chorling renewal (1,080 frames) passed. Final Web export 96,837,974 bytes (92.352 MiB), passed. Logs in build/qa/ren11. No hosted or physical-device certification.
- Remaining Wave 11 acceptance: full six-slot shared skill parity, passive/automatic companion parity, durable equipped companion, private vault integration, authoritative wardrobe entitlements, broader shared profession ranks, balance and real hosted/phone testing. Implemented slices are not certification of REN-02/03/04/07/08.

## Wave 12 acceptance evidence
- Previous Wave 11 final native/server results 539/539 and 179/179, Web 92.352 MiB; pushed c0a43c01c49519a63bfc7f6a968156071cd36777.
- Solo cottage has six acquired furnishings (existing lantern/planter/relic plus rug/bookshelf/windchime), each with two fixed positions. Store/place without further payment; move only owned placed pieces. Persist ownership, stored list and layout; reject duplicate/unknown/unowned furniture and invalid slots; existing saves default to original positions. Existing transactional journey UI restores flags and scene on failed save. Decorations use small primitive meshes, no new atlases. Not freeform placement or physical multiplayer interiors.
- Optional schema 005_housing creates character-owned shared home records with private default, revision and bounded layouts. Three server-earned Grove Vigil credits unlock deed; six furnishing entitlements derived from server quests. Friends/guild modes verify current accepted friendship or membership and bidirectional blocks at read time; owner-only edits check revision. Read-only social menu showcases, no teleport or shared physical room. Missing table gracefully disables housing. Schema tested in isolated pg-mem, NOT applied to live DB.
- Guilds gain renown from Reedmarsh Vigil (2), Twin Sluices (3) and Siltbound Vault (5) via existing atomic reward receipt. Restoration thresholds 25/100/250 (Lantern Watch/Reedgate Restoration/Bellkeeper Order), crossing recorded once; no fabricated currency payouts or physical guild hall. Existing guild consent/blocks remain in force.
- Final targeted tests: 7/7 M32 server tests, including durable home, stale edits, permission revocation, replay-safe restoration; REN12 native housing (zero failures), REN04 journeys, M32 social UI, M25 save contract, editor import all pass. Raw Web export 96,842,886 bytes (92.357 MiB), passes 100 MiB budget. Full combined native/server regression not rerun for Wave 12; Wave 11 results remain historical. Known shutdown ObjectDB warnings (5 in REN12, 8 in REN04); physical phone and live hosted tests open. Logs build/qa/ren12.
- Keep production HOLD: schema 005 now joins existing 003/004 in backup/isolated restore/migration and matched deployment acceptance. No production migration, deployment or new per-wave report.

## Waves 13-15 local closure evidence
- Heritage testimony after Listening Waters, Lantern Vigil and Siltbound Vault: chosen shrine awards 120 Chimes and three choice-specific regional materials once. Persisted completion, save validation, failed-save rollback and Lite/Full gameplay verified. No new playable species, hidden dungeon or legendary equipment added in this slice.
- Studio now edits existing landmark text and positions in actual Reedgate and Lilyglass Fen source modules. Revision checks, explicit confirmation, local apply and rollback tested against isolated source copies; geometry and dependencies protected. Browser interaction and expanded NPC/quest/geometry editing remain open.
- Cumulative native 539/539, server 181/181, Studio integration 1/1, Full Fen smoke zero failures (1903 reachable cells), content catalog compatibility passed. Web export 96,844,182 bytes (92.358 MiB), below 100 MiB. Existing shutdown warning: 15 ObjectDB instances in Full Fen smoke. No claim of leak-free runtime or physical mobile acceptance.
- Release audit now probes four shared regions and Willowmere/Chorling capabilities. Runbook includes housing migration 005. Production remains HOLD; recovery/isolated restore, actual migrations, matched hosted versions, authenticated journeys, device and load tests remain open. Prior feature breadth gaps remain in this ledger. No false 100% certification.

## Ordered closure queue (proposed implementation sequence, not completed)
1. Release recovery in parallel: verified encrypted production DB backup including auth, isolated restore/login/save, schema 003/004/005/006 review, matched staging release and rollback. No production mutation before evidence and authorized controlled rollout.
2. Remaining Wave 11 ? Mastery & Companionship: Roster/abilities and regional masterwork slice implemented; close full shared skill/passive parity, durable selection, private vault integration, broader profession mastery, shared cosmetic entitlements and all callings/reward balance. REN-02/03/04/07/08.
3. Remaining Wave 12 ? Homes & Bellkeeper Orders: Six solo furnishings, shared deed/showcase permissions and guild restoration implemented; physical shared interiors/visitor lifecycle, guild halls, durable recurring festivals, moderation, schema and hosted acceptance remain. REN-10/11.
4. Remaining Wave 13 ? Heritage & Legends: quest consequences, rare relics, secrets, endgame variations; species unlock design only with owner approval and save/appearance/fit/entitlement acceptance. Frogs remain default; no monetization or playable species switch implemented. REN-03/09/12/13.
5. Remaining Wave 14 ? Creator's Workshop: actual Reedgate/Fen module authoring, validation/diff/apply/rollback, visual NPC and quest tools, dependencies. REN-14.
6. Remaining Wave 15 ? Final acceptance: close remaining REN-01/05/06/15 and earlier certification gaps, real devices/hosted multiplayer, exact release, performance and recovery. No artificial 100% target or premature production promotion.

## Documentation policy
Maintain this active ledger in place, not a new report per completed wave. Keep original GDD/decisions, schemas, test sources and historic acceptance reports; pin historical snapshots by Git SHA. Archive completed implementation checkpoint notes in the Obsidian archive, keeping original filenames and journal links. Retain QA logs and manifests; compress old generated packages without changing hashes, never delete current builds or source assets. The documentation itself is small (151 top-level docs / 719,339 bytes before consolidation); repeated build outputs are the storage issue. No claim that local source or vault copies are production DB backups.

## Release recovery preflight
- WSL PostgreSQL 16/GPG available; real disposable synthetic encrypted backup and restore passed. Migrations 003-006 tested, eleven new tables have RLS, explicit restricted bellroot_server CRUD and server_all policies, no browser grants. Actual restricted-role home/guild/economy writes and browser denial verified. New 006 required in production.
- Production 001 checksum differs from repo, and out-of-band 002 lacks custom ledger record. See M35 release runbook. Do not override checksums. Live Render M31 commit 298287e, old frontend, ten existing RLS tables; 003-006 not applied. No production backup or isolated Supabase Auth recovery, no paid cloud branch, no deployment. Production HOLD.

## W20 field provision follow-up (CI pending)
- Three culinary provisions can now be eaten from the shared Field Satchel for a bounded +1/+2/+3 material bonus on the next ordinary server-authoritative gathering reward. The character-owned pending benefit uses the existing reserved quest ledger, does not stack, is hidden from public quests, and is consumed under the reward receipt transaction. No live schema change. Regression coverage added for replay, ownership, character isolation and non-gather rewards. Native client and hosted acceptance, balance, and remaining W20–W25 features remain open.

## W21.1 physical cottage room architecture (implementation slice; CI pending)
- New isolated server-side cottage session runtime uses existing durable home records, internal stable owner character keys, room-relative 12 x 9 geometry, cot/table blockers and authoritative input movement. Public snapshots contain ephemeral room/occupant IDs, public handles and layout only; no account or character UUIDs.
- Bounded capacity, serial admission, live authorization on every snapshot, block filtering between occupants, stale character-selection cleanup, storage failure eviction and empty-room retirement. Existing public home showcase protocol preserved; no schema change.
- Repository and room simulation integration tests cover two authenticated characters, privacy/blocks, bounded movement, replayed/invalid inputs, layout updates and stale selection. This is the server architecture slice, NOT a transport-enabled physical visit. Next: authenticated WebSocket transition adapter, overworld isolation, Godot scene/collision parity, visitor return and reconnect, real two-client acceptance. Production HOLD unchanged.

## W21.1/W21.3 cottage transport (implementation slice)
- Opt-in shared_housing_v1 negotiated only with authenticated housing storage; home_enter requires the Chimecross cottage doorway and an idle selected character. Home room snapshots and movement use independent server-owned positions. World actions, trades, combat, saves and character switching are excluded during a visit. Leave or privacy revocation returns to the preserved outdoor position; disconnect retires the room.
- Local DEFIANT SentinelX regression: m32_social.test.js 10/10, including real WebSocket owner/visitor, legacy client, denied admission, movement, privacy eviction, furnishing revision, outdoor position persistence, disconnect/rejoin. No live database or deployment. Godot physical client and device acceptance remain outstanding.

## W21.2/W21.6 physical cottage client (implementation slice)
- Opt-in authenticated social UI now offers entry at the cottage doorway, including read-only visits to authorized handles. Separate 3D cottage viewport renders existing frog sprites, cot/table and six decorative furnishings in two positions. Keyboard/touch movement sends room-relative intent; exit, revocation and disconnect clean up the modal while preserving outdoor save coordinates.
- Godot 4.7.2 import exit 0; W21_HOME_UI_PASS exit 0 on DEFIANT (native smoke using synthetic server messages, not a real two-client Godot session). W21 WebSocket suite 10/10 and server CI 48607034082 success. Native/desktop browser two-client play, actual mobile devices and production certification remain outstanding.

## M25 solo release hardening follow-up
- Hardened save-failure feedback and exit behavior, interrupted backup rotation recovery and isolated browser launch verification. See [M25 engineering gate](MILESTONE_25.md). This advances release acceptance; it is not W25 multiplayer certification and does not change the production HOLD or physical-device requirements.

## W23 oath legacy and expedition seals
- Solo modified dungeon contract claims now record distinct expedition seals; repeating the same contract still awards its normal reward but does not duplicate seals. Older saves retain total completions without fabricated distinct clears.
- Chronicles now track all five original heritage landmarks and four seals. After pledging, a player can claim one existing legendary tier-four Rootborn Bell (Keepers) or Rootborn Heart (Wayfarers) once. The local journey transaction rolls back inventory and claim state on save failure. No shared account changes, species unlocks, new art or live schema.
- Save validators reject duplicate/unknown seals, counts inconsistent with earned seals and legacy claims missing the required oath/landmarks/seals. Native journey and Python regression coverage added. Initial targeted native smoke passed, including real UI reward claim, reload and deliberate save-failure rollback; 18/18 Python tests passed. Full W23 and W25 acceptance remain open.

## W24 landmark authoring safety and validated preview (CI pending)
- Existing Reedgate/Fen landmark editor rejects empty, multi-line, control or bidi override text and unsafe vertical positions; server validates changes before apply. Exact before/after landmark text and coordinates are shown in the editor and invalidated on draft changes. Existing revision checks, explicit local confirmation and rollback remain.
- Studio integration regression expanded to exercise malformed labels, unsafe heights and exact diff payload. No new region geometry, NPC/quest modules or production writes. W24 broader authoring and browser acceptance remain open.

## W25 branch integration checkpoint (not release certification)
- Integrated W20 1e0d434, W21 1d21d71, W22 94c81d0, W23 f0a160f (including M25 4785e99), and W24 fae5ec0 into isolated renaissance/w25-integration-dec10, merge head 13295ed. Preserved all append-only roadmap evidence, no production branch or schema changes. Added explicit CommonJS package scope for tools to avoid inheriting unrelated parent Node package configuration.
- SentinelX local integrated validation: content registry/history PASS, multiplayer 192/192, Studio 1/1, Web shared entry PASS, Python save fixture 18/18. Native W21 separate client smoke and M32 social smoke passed. Full exact integrated Godot/browser/real-device acceptance, broader W22-24 content and physical guild halls, recovery/migration and owner signoff remain open. Production HOLD unchanged.

## W22 physical guild halls and W24 browser acceptance
- Guild members may opt into a physical, private shared hall through Windwrights Guild in Cloudgrove. Membership derives from authenticated selected characters, not client-supplied IDs. Role and earned renown appear in the hall; restoration thresholds add furniture and weekly festival completion adds a chime that is removed on rollover. Existing housing room isolation, collision, movement, revocation and return transport reused. Nonmembers denied, membership loss evicts, no hall-only reward minting or new schema.
- SentinelX targeted social integration 12/12, including real three-socket guild admission, ID spoof rejection, shared movement, renown thresholds, festival and kick eviction. Godot 4.7.2 fresh import exit 0, native W22_HALL_UI_PASS, W21_HOME_UI_PASS and M32_SOCIAL_UI_SMOKE_PASS. Native UI uses synthetic server messages; actual multi-device acceptance remains open.
- W24_LANDMARK_BROWSER_PASS: actual headless Edge interaction on disposable local source copies of both Willowmere regions, with preview, confirmed apply, and verified rollback. Broader NPC/quest/geometry authoring remains open.
- Integrated REN04_JOURNEYS_PASS and M25_SAVE_PASS exit 0 after creating the missing disposable save root (initial test setup failed). Expected forced-save failure warnings and seven ObjectDB shutdown warnings observed; no claim of leak-free operation. Full latest regression and CI to be checked; production HOLD, actual authenticated device and recovery/schema gates unchanged.

## W23 oath-specific endgame trials and W24 narrative workshop
- After claiming the legendary oath relic, level 44 solo adventurers can start a dedicated six-floor Unrung Deep trial at its entrance from Chronicles. Keepers follow The Last Vigil, Wayfarers Beyond the Last Toll, with distinct formations and telegraphed guardian hazards. Trial state is runtime-only, and ordered clears, explicit entry and one-time completion prevent skipped-floor or repeat bonus awards. Title and 600 Chimes persist only on successful save; failed bonus save rolls back the bonus. Oath-specific NPC dialogue responds to pledge and trial completion. Reuses existing guardian and arena; no new map or species, no shared rewards or live schema.
- W24 narrative source module exposes three existing NPC greetings and two quest names/briefs in Studio. Exact stable IDs, fixed copy-only fields, bounded text validation, revision diff, confirmed local apply/rollback; native gameplay consumes validated copy and retains original quest mechanics. Export includes narrative JSON. Broader NPC placement, new quest graph authoring and content approval remain open.
- SentinelX DEFIANT: W23_TRIAL_PASS (both real journal entry buttons, ordered floors, boss telegraphs, abandonment, skipped-floor rejection, intentional failed-save rollback, saved titles), REN04_JOURNEYS_PASS, W24_NARRATIVE_NATIVE_PASS, M25_SAVE_PASS, Python 19/19; Studio integration 1/1 and W24_LANDMARK_BROWSER_PASS plus W24_NARRATIVE_BROWSER_PASS on disposable content copies. Native test fixtures simulate defeated enemies, not a human combat/balance playtest. Existing ObjectDB shutdown warnings persist. Exact latest full native selftest and GitHub CI tracked separately; production HOLD remains.

## Living World foundation: local settlement commissions, seasonal reputation, awakening and collections
- First LW01/LW02/LW04/LW05/LW06/LW08 slice: restored, fully built heritage communities offer four rotating UTC-week seasonal commission themes, real supplies consumed, capped site renown (Visitor/Friend/Ally/Steward), no same-week repeat or clock-reversal catch-up. Earned goodwill unlocks bounded Bramble discounts (5/10/15%) with buy price above resale. Existing NPC buy/sell now rolls back on save failure. No shared market, schema or new map; solo service range and combat checks.
- Kindred Chorlings may awaken once through Reed using 100 Chimes and three Mist Drops; enhanced existing passive (20% relative), subtle tint/scale, save validation and rollback. Collections journal tracks community, heritage, expeditions, companions and oath title. No new species or server-authoritative effects.
- SentinelX DEFIANT native LIVING_WORLD_PASS (actual commission/awakening buttons, five settlements, rollover, clock rollback, cap, shop inventory, resale margin, failed commission/purchase/sale/awakening save rollback, collection tab, reload). Python fixture tests 20/20. Previous exact b2405df Web export desktop 1280x720 and Chromium mobile viewport 390x844 boot PASS; WebGL2 and /userfs IndexedDB, zero browser/network errors. Physical devices and real Save/Continue remain unverified. Full latest native selftest/CI tracked separately. Production HOLD unchanged; broader shared-world economy, bosses, faction content and creation remain open.

## Renaissance stability sweep (touch, skills, exploration)
- Fresh baseline 3aaa8f7: multiplayer 193/193, Python save fixtures 20/20, Studio 1/1, content history and shared web entry PASS. Fresh native combat/skills: five callings, 220 ability icons, 45 advancements, 210 talents, 120 VFX requests capped at eight; outdated mobile nav fixture initially failed because portrait now uses a grid, corrected and passed.
- Input hardening: one gameplay modal lock for keyboard/mouse/touch, explicit companion-menu assist still supported, cancel/application focus/paused release, nearest visible touch target, cinematic opening deferred while other menus own input. New RENAISSANCE_INPUT_PASS (three logical sizes, both pages, real advanced skill casts with independent held joystick, modal transitions and focus loss). Native headless event simulation, not physical-phone evidence.
- Fixed heritage test missing preview/pack fixtures and room/patch audit missing output directories; fail cleanly rather than hanging. Fresh targeted 13 reruns exit 0: mobile icon/touch, heritage (240 composites/98 imports), 29 room collision/reload checks, 4096 patch index, Chimecross/Cloudgrove arrivals, Chorling (1080 frames), Fen (1903 reachable cells), living-world schedules, housing/halls, oath trials, settlement/awakening. Other baseline wardrobe (320 composites/122 imports), local home, journeys, economy and social native checks exit 0. Earlier batch marker false-negatives reviewed manually; interrupted heritage/room tests superseded by passing reruns. Full post-fix native 539/539, zero failures. Known ObjectDB shutdown warnings remain; actual physical iOS/Android, in-browser save/Continue and authenticated hosted journeys and release/recovery certification remain open. No production or live schema changes.

### Web verification addendum
- Gameplay stabilization commit f840be3878e33301e154740bca58bb5621f1a247: GitHub CI run 48667671730 success; exact local Web export passes four-file integrity/size audit at 92.56 MiB / 100 MiB. Browser harness now waits for explicit boot event, active game canvas and hidden landing/loading overlays; earlier portrait screenshot captured loading, not completed startup, and is superseded. Strict isolated Chromium 1280x720 and 390x844 boot passed (74.4s and 46.5s), title screenshots visually confirmed; WebGL2, /userfs IndexedDB, zero JS/network/HTTP errors and blocked external hosts. This verifies startup only, not browser skill/menu gestures, Save/Continue persistence or physical iOS/Android. Read-only public release manifest reported cd7bd90eed57656505ccba6bbde4c86616e8e379, different from tested candidate. Production HOLD remains.

## Operation: The World Awakens
- Implementation guide: [OPERATION_THE_WORLD_AWAKENS.md](OPERATION_THE_WORLD_AWAKENS.md). Renaissance gates R-C01?07 first; Living World and Chronicles expansion afterwards. Added loopback-only read-only UI observer and browser journey harness to exercise real canvas inputs and IndexedDB durability. Initial uncommitted instrumentation attempt timed out before observation; corrected QA detection; native RENAISSANCE_INPUT_PASS. Browser acceptance remains open until actual results. No production change.

### Renaissance closure checkpoint
- Candidate 05696e2: CI 48672363068 success; native input, save recovery, M25 save contract, post-M35 performance/40?400ms motion and synthetic encrypted WSL restore + migrations 003?006/11 restricted tables all passed. Actual browser title boot succeeded but the experimental UI observer did not emit data in two attempts. Removed the experimental runtime observer and replaced it with screenshot-guided real browser input and read-only IndexedDB checks. Browser gameplay/Save/Continue gates remain open until actual proof; no live or auth data touched.

### Migration history reconciliation
- Recovered exact historical 001 checksum via CRLF serialization of original Git blob 8cefe1e34ce5f13cd99094bfd4aaa0dac7ed3df0. Two tests prove exact known-pair compatibility, preservation of applied ledger, rejection/rollback of edited SQL and no compatibility for other filenames. No live schema or ledger changed. R-C05 remains HOLD pending live schema comparison, 002 ledger reconciliation, real recovery/auth and signoff.

### Real browser journey checkpoint
- Exact 15dbe9a export: 1280x720 isolated Edge, actual calling selection, Chimecross, first real Save UI persisted IndexedDB checkpoint, Skills and Hero panels visually confirmed, close and move visually confirmed. Second UI save did not produce newer IndexedDB checkpoint within 35s; no Continue claim. Added explicit post-rename Web filesystem sync request and non-sensitive save outcome markers, and better test diagnostics/time budget. Native M25_SAVE_PASS after patch; Web persistence must be retested. No production changes.

### Web checkpoint repair
- Exact 0957715 CI 48679963904 passed. Real browser second save confirmed both game-side committed events, but IndexedDB retained the first timestamp; isolated this as persistence rather than menu input. Changed Web checkpoint path to verified writes to stable filenames, preserving last valid backup; native atomic rename unchanged. WEB_STABLE_SAVE_PASS, RENAISSANCE_REPEAT_SAVE_PASS, M25_SAVE_PASS, isolated movement snapshot timing rerun passed. Disposable Godot 4.7.2 Web probe using the exact SaveStore source and actual button clicks persisted three checkpoints, closed/reopened the browser, loaded the third and persisted a fourth; zero browser errors. This proves isolated Web persistence, not full game Save/Continue. Probe export setup failures and favicon 404 were corrected. R-C02 full gameplay, R-C03 physical devices and R-C04/R-C05 hosted/recovery gates remain open.

### Recovery preflight and staged cloud-save security
- Read-only production catalog (2026-12-10): nine public RLS-enabled tables; 002 character_saves matches all columns/defaults and four constraints, server-only policy but broad anon/authenticated table grants; 001 historical ledger unchanged, 002 absent. No production data rows accessed. Staged 007_character_save_access.sql verifies schema/constraints/policies, revokes browser access, preserves server CRUD; unexpected policy or schema drift aborts and rolls back. WSL PostgreSQL synthetic encrypted restore + migrations 003-007 passed, 12 restricted tables and explicit save TRUNCATE denial, real restricted server write, rollback guards. No live mutation, backup or Auth recovery attempted; R-C05 still requires owner-controlled actual backup/restore and approval.

### Full-game Web save repair evidence
- Exact Web export d918188 passed 92.561/100 MiB package audit and CI 48682980662. Actual 1280x720 CSS viewport, half render scale, Edge Performance preset: first UI save persisted; Skills/Hero navigation and exploration; second UI save persisted a changed position; closed/reopened browser and actual Continue returned to Chimecross with Welcome back. Screenshots and logs in build/qa/renaissance-close/lite-d918188. Execution timed out before final post-Continue save comparison or complete error summary; no full R-C02 certification. Isolated Web probe did pass four checkpoints including restart with zero errors. Migration/security commit 3d85bfc CI 48684064329 passed. No production changes. Physical device, matched hosted journeys and actual recovery signoff remain open.

## Underroot foundation — Wave I (2026-12-11)
- Candidate branch agent/underroot-foundation-wave01-20261211, base a6f33481. Three scoped local Qwen worker requests returned; separate read-only model review identified no concrete issue. Coordinator rejected a suggestion to mutate story flags. Underroot design stays provisional until Master GDD review.
- docs/underroot contains the master design, 35-entry tracker (32 expansion milestones plus 3 external gates), route/authority contract, art/performance bible, briefing audit and test contract. No region registered, no new playable species, no new travel/reward authority or production flag.
- Read-only Northwatch briefing status now shows crossing and charter testimony progress; malformed/legacy states fail closed; 72/72 targeted Godot checks and settlement regression passed; Godot import zero error lines. Full native regression separately recorded in wave01-evidence.md; do not treat this slice as release certification. LB15, actual production recovery/migration, matched server/client and physical device gates remain open.

## Underroot Wave II - The Descent (2026-12-11)
- Code a7d42c5d09ce659bf3cc18dd3e42a07ad0dd3832: pure charter proposal, isolated landing blockout, procedural props and standard/Lite previews; 635/635 focused checks. See docs/underroot/wave02-evidence.md. No production or shared persistence changes.


## Underroot Wave III - The World Below (2026-12-11)
- Code 94d97fe7683a6354f5fb566749e48d115b770eb8: native QA charter UI and isolated save transaction, Rootside Refuge blockout, original Quiet Roots ambience. 1085/1085 focused checks and 539/539 full native. No public route, shared progression, production or release acceptance. See docs/underroot/wave03-evidence.md.


## Underroot Wave IV - Roads Beneath the Roads (2026-12-11)
- Code 138bf188fab0aca5195a2e9bc9d1d8a16cfcaea0: standalone three-area native preview, reciprocal routes, residents, discoveries and audio. 369/369 focused checks; 200 stress transitions, four rendered previews, copied charter unchanged. See docs/underroot/wave04-evidence.md. No production or live map changes.


## Underroot Wave V - Echoes of the Deep (2026-12-11)
- Code 0aa04973d2f11217d941d189f093a843cc6344ae: eight regional garment designs, ten creature atlases and native combat sandbox, 936/936 focused checks, two actual combat renders. See docs/underroot/wave05-evidence.md. No live region, wardrobe, spawn, inventory or release changes.


## Underroot Wave VI - Integration (2026-12-11)
- Code c257673b9a3c141150f9cabf5985fbc5edb1a191: actual native QA-only Northwatch entry, streamed Landing and Refuge, real player movement, safe mainland checkpoint, dressed residents and regional creature atlas adapter. 2402 passing checks across Standard/Lite/default/render/full-native suites. See docs/underroot/wave06-evidence.md. No public/shared or production change.


## Underroot Wave VII - Hushbell Hollow (2026-12-11)
- Code f030c28ecdc8d1de76136f9267b47c1a4bd3dd18: original haunted memorial district integrated into guarded native routes, 270/270 focused checks, two rendered views. See docs/underroot/wave07-evidence.md. No live or production changes.
- Wave VII full native regression: 539/539 passed.


## Underroot Wave VIII - Deep Accord (2026-12-11)
- Code 5478e38d494f3f5539d80e3439dfe1df82b41fba: six guarded main-game regions, reciprocal trade stair, Salamander and Rat NPCs, six temporary quests, 20 items/12 recipes, three guarded enemy archetypes, 1580 passing checks. See docs/underroot/DEEP_ACCORD_GDD.md and wave08-evidence.md. No production change.


## Underroot Wave IX ? UNAA-XII (2026-12-11)
- Code 510eacbdb3454300b114e4499c5f8bcdcf2a97e5: original friendly navigator, awakening and isolated durable archive, seventh region, local minimap and route chart. 1138 focused checks passed. Full native regression 539/539 passed; total 1677 overlapping checks. See docs/underroot/UNAA_XII_GDD.md and wave09-evidence.md. No production change.


## Underroot Wave X ? The Promise of Tomorrow (2026-12-11)
- Code 7cf5b6a27d93f54d052828a93d7c3a27e9a88610: eighth region, three-chamber Vault, Custodian encounter, durable preservation choice, 100 actual round trips, 2306 focused checks. Full native regression 539/539 passed; total 2845 overlapping checks. See docs/underroot/ACT_II_GDD.md and wave10-evidence.md. No production change.


## Underroot Wave XI - Foundations of the Deep (2026-12-11)
- Code f98acfb4168282c32ce0bb218c5810f1751cd667: centralized route policy, locked-region eviction, two walk-in refuge interiors and rest service, candidate server travel contract. 1327 native checks and five Node test groups pass. See docs/underroot/wave11-evidence.md. No live or production change.


## Underroot Wave XII - Artistic Renaissance (2026-12-11)
- Code 2918c730baaca8ebb5eb55f214825cd94e733918: eight regional dressing passes, two residents, two barter offers and four original synthesized themes. 1058 focused native checks pass; full native regression 539/539 passed; total 1597 overlapping checks. See docs/underroot/wave12-evidence.md. No production change.


## Underroot Wave XIII - Arsenal
- Code 30ea9a27740d5879317bbe8df67ef8204b12b090; 3466 passing overlapping native checks. See docs/underroot/wave13-evidence.md. No deployment.


## Underroot Wave XIV - The Roots Remember
- Code daebb9d132aeaf495f512ff6b66ed887a4ca9fb2; 2078 passing overlapping native checks and nine Node test groups. Replayable local expedition checkpoints and candidate SQLite travel transaction. See docs/underroot/wave14-evidence.md. No production change.


## Underroot Wave XV - The Navigator
- Code 8d2232c9d7ba7451a96607530a0c6c20af5d37ee; 2299 passing overlapping native checks. Guarded travelling UNAA-XII and three post-Vault discoveries. See docs/underroot/ROADS_GDD.md and wave15-evidence.md. No production change.


## Underroot Wave XVI - Closure and certification
- Code 4ec8487b64ffb8ad827686647b5b658963e2868f; 4923 focused native checks, 9 candidate Node groups, 100 actual reloads. UR02.1/UR02.2 locally verified; UR01.4 moved into development. Closure register freezes scope and preserves 35 original gates. No production change.
### Character navigation player feedback checkpoint
- Implementation 4d2b415 on agent/character-navigation-20261211, based on live a6f3348; independent of Underroot. Retains immersive parchment HUD, direct pinned character destinations, immediate stats, explicit skill/talent purchases, simplified clothing/outfits and live preview. Native desktop 71, landscape touch 76, narrow layout fixture 76, Storybook 67 checks passed; touch, combat UI, loadout, hotbar, Chorling and graphical title/layout passed. Full native 542/542 zero failures. Exact Web export passed build. Browser startup test launched against exact export; final result not yet recorded. Physical phone and real-player acceptance remain open. No production changes; existing release gates unchanged. Details: docs/CHARACTER_NAVIGATION_REWORK.md.


### Character sheet grand polish
- 5c644d449b87862045a66c320d34a22b36bcb838; width-aware landscape, prominent stat matrix, compact attribute and master-detail skill pages. Final 234 native focused checks pass; previous revision full 542/542. See docs/CHARACTER_NAVIGATION_POLISH.md. No deployment.


### Classic character navigation restoration
- cb2859cf661c9f73ec6c9cac835a8b245231cb20; pre-Storybook reference 856f75c rendered, direct menu destinations and original visual character/skill/talent structures restored without rolling back current mechanics. Final focused 258/258; prior label-only revision full 542/542. See docs/CLASSIC_CHARACTER_NAVIGATION.md. No deployment.

### Underroot Wave XVII - Foundations and Integration
- 730a133bd7448095be87050b1f098020a574fff8 on integration branch; merge c5e240d includes live classic UI. Authored collision export, conservative candidate arrival checks, bounded receipts and signed local two-client storage reopen. 2233 focused native +542 full native, 12 Node groups pass. No release acceptance or production changes. See docs/underroot/wave17-evidence.md.

### Underroot Wave XVIII - Rootside Renaissance
- 7890162be317f0480647ab8be46347c09fa77d2e; 8 residents, 3 wildlife types, deterministic walk/dwell, integrated local service journey, static collision unchanged. 5132 focused native plus 542 full native and 12 Node groups pass. UR03.2 locally verified; UR03.4 in progress. No deployment. See docs/underroot/wave18-evidence.md.

### Underroot Wave XIX - The Living Underroot
- d5e94ffa412f44640ba73a7a808b8a4bd956e892; six public POIs, four secrets, six regular combat archetypes plus boss, representative advanced calling viability, smooth cosmetic UNAA follower. 2049 focused native plus 542 full native, 12 Node groups pass. UR04.1 locally verified; UR04.4 in progress. Candidate Chorlings and shared/server acceptance remain open. No deploy. See docs/underroot/wave19-evidence.md.

### Underroot Wave XX - Progression and Economy
- 4864d038d51e6f5b987f624af297cefa385eae13; 8 existing main beats, 6 optional stewardship activities, profession milestones, isolated PostgreSQL barter CAS/receipts/restricted roles. 3841 focused native, 18 PostgreSQL, 12 Node groups pass. Full native selftest 542/542, zero failures. UR05.1 locally verified; UR05.4 in progress. No deployment. See docs/underroot/wave20-evidence.md.

### Underroot Wave XXI - Lantern Vault
- 90d7d380144d85e0db502e4fb4b25825d1e64fd1; three staged encounters, rest, physical cover, noncolor instructions, real isolated PostgreSQL cooperative payout rehearsal. 2345 focused native plus 542 full, 37 PostgreSQL and 12 Node groups pass. UR06.1 locally verified; UR06.3/06.4 in progress. No deploy. See docs/underroot/wave21-evidence.md.

### Underroot Wave XXII - Grand Certification (HOLD)
- Frozen runtime c10d18573dd442a44dca7ef82861871bc973216e; QA 64605ac4eb3f740b28942a8ceae97bb817eca323; exact Web boot, 3459 overlapping native checks, 55 PostgreSQL and 12 Node groups, 5 release audit tests. Public client/server mismatch reconfirmed. UR02.4/UR07.1 in progress, no deploy. See docs/underroot/wave22-evidence.md.

### Underroot Wave XXIII - Durable route authority
- a1f0fa7e2301827ee488f0d280c48fcc0c7ef8a2; actual PostgreSQL candidate, signed native socket fixture, 88 reported PostgreSQL checks and 18 Node groups pass. Separate harnesses; runtime unchanged and release HOLD. See docs/underroot/wave23-evidence.md.

### Underroot Wave XXIV - Shared-world integration
- ae22a2388a733b79894e8825ea3f65017364e601; existing world server private QA hook, selected identity bound to real PostgreSQL expedition state and native Godot socket, 39 integrated checks, 55 targeted Node groups and 88 prior PostgreSQL checks pass. No gameplay avatar transfer or production activation; HOLD. See docs/underroot/wave24-evidence.md.

### Underroot Wave XXV - Private expedition avatars and presence
- db4cb748cb302cd1af1e320ac786eeddf36730d9; same-region/instance proximity roster and native scratch scene avatar handoff, 47 integrated checks and 58 targeted server groups pass. Gameplay connection and production disabled; HOLD. See docs/underroot/wave25-evidence.md.

### Underroot deep closure pass (UR00?UR07)
- 8cdbe4cdab6f2661ceb448453fef1bfcf8da96db; actual guarded gameplay client and two-native-client PG integration, accessible briefing, fresh chapter-wide regression. UR01.3 and UR02.3 locally verified. 10/19/6; no accepted milestone or production launch. See docs/underroot/DEEP_CLOSURE.md.

### Underroot account and provision authority closure
- e8a3a36fe604ee1328a180fd2a6b7fdad212631a; 78 integrated checks plus restart and 3591 focused native checks pass; full server 268 pass/2 fail/1 skip. UR05.3 local verified; 11/18/6; HOLD. See docs/underroot/AUTHORITY_CLOSURE.md.

### Underroot economy closure
- fb6c0b205f67517ede16fa2ddb309493bfbfd3de; UR05.2 locally verified, 12/17/6, 156 local and 42 SQL plus 39 forge and native gather8 evidence. Broader timeouts and release HOLD retained.

## Refuge wayfinding closure
- UR03.1 local verified: b220bb5; 448/448 geometry, 34 observed headless assertions before timeout, 20/20 separate rendered mobile-sized journey and four reviewed screenshots. Final label range/occlusion fixed; physical device and independent acceptance remain. No production changes.

### Refuge services closure
- UR03.3 Local verified; 5ddd034bb8c3f6e0f1040d4b89b5c205dd317827; 2681 service, 95 art/audio, 7 pooled PG incl 24 nested native checks, restart passed. Shared healing disabled, integrated and independent acceptance remain. 14/15/6; HOLD.

### Refuge integration and original audio
- UR03.4 Local verified; 022ee9e0c1d36ccc720251847a88adb559480192; native pair 31/31 each, PG 12/12, 1123 integration, 2681 service, 101 art/audio, 20 mobile-size render; original soundtrack workflow. UR02.4 endurance/browser and independent acceptance remain; 15/14/6; HOLD.
- Original scene audio workflow: docs/underroot/AUDIO_WORKFLOW.md; consult local music generation skill before audio work.
