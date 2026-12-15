# Bellroot | Development Journal
A content-ready index of verified work, not a release announcement. Source of truth: [Master GDD and Roadmap](BELLROOT_MASTER_GDD_ROADMAP.md). Dates follow the engineering checkpoint records.

| Sprint | Player-facing story | Evidence and production status | Content hook |
|---|---|---|---|
| Dec 12 - Great Plains I | First fox contact and a seven-report main-story finale | Local campaign tests; finite ending | The world beyond the roots |
| Dec 12 - Great Plains II | Watch settlements, hearths, residents, original ambient music | Local movement and interaction tests; audio listening review pending | A lantern-lit home on the frontier |
| Dec 12 - Great Plains III | Optional watch encounters, road inspections and three crafting recipes | 56 roadwork + 70 joined finale checks; all five callings 330 checks | Every creature has a purpose |
| Dec 12 - Earned expedition | Six Underroot surveys, awakening UNAA-XII, memories, Vault and finale | 100 earned-checkpoint checks, 291 independent regression checks | From the roots to the open sky |
| Dec 12 - Grand finale | Storybook illustration, five chapter reflections and Beyond the Last Bell | 360 selected checks; rendered desktop and portrait captures; audio listening approval pending | The last bell is not the last adventure |
| Dec 12 - Opening stabilization | Elder Wren interaction priority and ordinary level-one combat | 52 selected checks; earned level-two save | Small beginnings |
| Dec 12-13 - Bellsmithing | Save-safe crafting, gathering and guidance for cold roads | 28 then 58 checks; earned level-four Rain Bell; checkpoint retries | Forging the first bell |
| Dec 13 - Water Routes | Two sluices, Warden defeat and Homecoming | 94 selected checks; earned level-eleven save; boss reward ordering repaired | Rain returns to Chimecross |
| Dec 13 - Four Bells | Three guardian battles, Chorus and saved XP | 135 selected checks; earned level-twenty checkpoint; retry after Storm Crown defeat | Four bells ring together |
| Dec 13 - Road to Lebellia | Mina's Last Lantern Watch, crossing restored, capital testimonies and survey charter | 118 selected final checks; earned level-22 charter across checkpoint retries; c9262cf and 5c5b023 | The road beneath the roots |
| Dec 13 - Joined earned campaign | The same character's journey from Chimecross through the capital, Underroot and the Great Plains finale | 108 joined + 136 independent checks; level-22 earned checkpoint, chained runs, not uninterrupted; c8a6eb7 | From the first bell to the last lantern |
| Dec 13 - Grand Audit I | More readable Vault combat warnings and real dodge validation | 258 selected final checks; legacy timed out at 463 passes; four GPU screenshots; eee0f36 | Read the rhythm of the Vault |
| Dec 13 - Grand Audit II continuation | Five-calling combat certification: compare range, damage and chamber access before live balance tuning | 76/76 independent static candidate checks across 15 combinations; native runtime matrix incomplete because of execution timeouts | Five callings, one Vault |

## Content workflow
For each subsequent sprint append: date, player-facing changes, engineering evidence, exact commit, limitations, suggested capture list, and a short spoiler-safe hook. Keep internal fixture details out of promotional copy, but do not call a local checkpoint a shipped release. Separate story spoilers from public posts. Use original footage/music, avoid promising unavailable features, and verify the public deployment before using present-tense launch claims.

## Media inventory and planned captures
- Existing: wave IV desktop and portrait epilogue screenshots; original 48-second closing theme (art/ambience/campaign_finale.ogg) and original Outer Watch theme (art/ambience/plains_outer_watch.ogg). These are source assets, not full edited videos.
- Capture on demand: Wren introduction, gathering and Rain Bell forge, opened sluices, Warden and three guardian encounters, Mina crossing, Lebellia witnesses, Underroot survey and UNAA-XII, fox contact, final lantern and epilogue. Record clean actual gameplay at normal speed; separate portrait short and landscape trailer edits. No continuous sprint recordings currently verified.
- Public copy starter: "Every bell has a story. We're tightening the journey from Chimecross's first rain to the lantern roads beyond the World Tree, making each chapter more coherent and reliable."
- Release status: work in integration, not promoted. The World Tree Saga is finite; Outer Realms is the separate post-campaign expansion. No new Outer Realms work during closure.

## Dec 13 Vault capture inventory
- vault_custodian.png — 517400 bytes; SHA-256 98714030f867d908e7277a683397ce3512022041cbe901f86400b2b22cab6444
- vault_custodian_phase2.png — 595921 bytes; SHA-256 8c63d0ca6feef7f5fc6073885d035758684264bab6249153738da41441ea52d5
- vault_listener.png — 552578 bytes; SHA-256 05f06efcbadf748aa00bff9f73351233458b245fa5d060cd0e5675e021d0ef66
- vault_relay.png — 460081 bytes; SHA-256 b8cb008589e9666565937c826b00cc3aec6782ef777d31e8251a5ba52466f2d4
Stored on DEFIANT in SentinelX workspace bellroot-world-tree-wave05i-20261213/captures-final. Controlled gameplay fixture captures; not an unassisted playthrough or release footage.

## Dec 13 certification continuation and PvP decision
- Owner direction: finish World Tree Saga campaign certification first; integrate PvP afterward. No PvP work or new campaign milestones in this pass. Proposed first competitive feature remains opt-in duels, subject to post-certification design and authoritative multiplayer checks.
- Audited exact code revision `9381683e6f6974bbc80f5b8a2f7c00d500cfcf73`. Independent static calculations from `scripts/underroot/next_act.gd`, `multiplayer/server/candidates/underroot_bound_vault.sql` and `multiplayer/server/content/underroot_collision_candidate.json`: 76/76 passed. All 15 calling/chamber pairs have finite damage model, in-range approach and collision-clear sampled segment. Native and candidate SQL spawn coordinates match; cooldown, zero-HP and stage-advance source checks pass. Candidate SQL strike totals (48/60/80 HP): Bow 19, Bellstaff 16, Hammer 12, Blades 14, Windhook 16. These are source-contract results only, not executed SQL, native combat clears or production balance.
- Native level-16 starter-equipment matrix: Bow Listening Sentinel and Hammer Listening Sentinel/Relay Keeper observed defeated; all remaining pairings unverified. Hammer serial attempt exit 124 at Custodian; prior Node test process timed out, fixed-step retry did not start. New `tools/vault_callings_smoke.gd` remains uncommitted on DEFIANT. TRIGGERcmd confirmed branch and working-tree preservation; SentinelX ping works but script calls intermittently time out. No balance changes, no certification or deployment claims. Resume runtime trials sequentially on a responsive host, then remaining performance, art/audio and release gates. This journal-only update was made via GitHub; fast-forward DEFIANT safely when available, preserving the local harness.

## Dec 13 Grand Audit II — runtime checkpoint
- Actual server 10/10; Hammer and Blades encounter matrices 42/42; nine of fifteen native combinations verified across controlled and walked trials. Bellstaff and Windhook Listener victories newly observed. Host overload diagnostic medium confidence; remaining native and broader regression not certified. Benchmark 142bc42. Campaign before PvP; no new features or production changes. Content hook: Five callings, one Vault (development evidence, not release footage).

- Owner direction: retain Render for now. Railway and Colyseus evaluation deferred until campaign certification; no hosting migration. Local Godot timeouts are independent of Render.

## Dec 13 Grand Audit II follow-through
- 13/15 native calling/chamber combinations; 84 completed fixture checks, full Vault and durable choice for hammer, blades, windhook, bow. No balance tuning or release claim. Content hook: Five callings, one Vault.

## Dec 13 Grand Audit II — five callings verified
- All 15 native Vault encounter combinations complete, 105/105 assertions, five clean exits and durable choices. Bellstaff final isolated retry passed. Controlled fixture evidence, not a normal-speed player balance study or released feature. Future content hook: Five callings, one Vault. Hosting unchanged; campaign certification before PvP.

## Dec 13 Grand Audit III — From the first bell to the last lantern
- Finale illustration: new lantern path, lit waystation, sky and layered landscape, desktop and portrait captures. 118/118 rendered regression checks. Implementation 83b23d7. Preserve and Share both verified. Owner art/listening approval pending.
- Original cinematic cue, 36.0 seconds, 72 BPM, stereo 32 kHz, -20.0 dBFS RMS, -5.41 dBFS peak. Composition source: tools/compose_campaign_teaser.py; SHA-256 ed946e8ddee3e3c0fe70120b221bfa2274e4bed50f3d83e815c39b8f0156c7b0. MP3 SHA-256 6f6c8da49934f168d6de0573e3be1f6d58bbc0a69e9f67ee6585301f058bf5f5; WAV master SHA-256 37336c83195c91fe7c06d8a40b6ec093ff02add93a1e4b90a7ac0f02ce939599. MP3 and generator archived on DEFIANT under SentinelX workspace bellroot-grand-audit-art-20261213. WAV provided to owner in chat, not transferred to DEFIANT. No third-party samples or music-model output; marketing cue only.
- Captures (controlled fixture, not release footage): desktop.png SHA-256 27cdd42e77e88957c74cd41fc8f62e91911afccdb6e75fdb7c4061238bc878a6; portrait.png SHA-256 046d5f0233d9871b124a2352df15cd22edbdc4822c389f1fbe35d3fde1898d96; same workspace.

### 36-second spoiler-light teaser edit plan
| Time | Intended shot / title | Capture status |
|---|---|---|
| 0–5 s | Chimecross morning and Wren; "Every bell has a story" | Capture actual normal-speed travel |
| 5–10 s | Bellsmithing and lit village | Capture earned gathering and crafting |
| 10–16 s | Regional landscape and one guardian warning / dodge | Vault stills archived; capture actual combat motion |
| 16–22 s | Lebellia roads, lantern and Underroot silhouettes | Capture normal-speed route; avoid revealing UNAA memories |
| 22–30 s | Great Plains lantern road and watch settlement | Capture landscape; avoid revealing finale choice |
| 30–36 s | Storybook landscape crop (no ending text), Bellroot title, bellroot.fun | New plate captures available; title card to edit |
Use actual gameplay capture only, no invented release features. Original score ends naturally; do not loop it. Produce a landscape master and portrait recut after footage capture and owner listening/art review. Not a completed video or scheduled public post.


## December 13 — Release polish and version identity
Original saga content frozen; deep polish and certification continue. See [status report](WORLD_TREE_SAGA_POLISH_STATUS_2026_12_13.md) and [development release notes](WORLD_TREE_SAGA_RC1_RELEASE_NOTES.md). Website metadata and build labels implemented locally; no production announcement.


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


## Dec 14 — Landscape-only loading atlas production release
Owner selected the original scenery-only illustrations, no characters or lore panels. Six original 960x540 Standard and 640x360 Performance WebP paintings; one selected during startup, Lebellia selected during existing staged city travel. Minimal live region title and gold progress indicator; engine download callback reports bytes, existing capital builder reports completed construction stages every five and at final stage. No synthetic percentages, forced delay, video, sprite downloads, gameplay or save changes. Browser shell stub-engine acceptance 39/39 desktop and both mobile orientations, including failure and recovery cleanup. Native/mobile travel issue not newly certified. Scoped release based directly on production fdbce67; pending development branch changes remain separate.

## Dec 15 - Selective Cloudgrove release integration
Ported only the scenery and civic-art delta from 96d14e5 through fd61b42 onto current production main 11831e2. Includes storybook courts and retreats, Heartroot canopy, Cloudfall hanging gardens and floating islands, animated waterfalls, celestial architecture and ambience, and Citadel of Wisdom sculpted foundations and terraces. Source candidate recorded 545/545 native Performance regression and focused citadel 198/198, celestial 131/131, flow 80/80; these are source receipts, not a new main certification. Existing production loading screens and travel logic preserved. Scholarly wardrobe and new academy held on feature/cloudgrove-scholarly-wardrobe-20261215 for full-world integration verification.


## Dec 15 - Cloudgrove scholarly wardrobe and Grand Academy annex
Eight original Blender owl models, each rigged with six expected joints, eight 800x640 Godot pixel atlases, all 640 cells populated and all 64 model/direction combinations with three or more distinct sampled stride frames. Eight named interactable NPCs, four short roaming routes; sky atlas and dialogue portrait support. New 16x12 Academy island connected south of Larkglass by 4x6 bridge, using existing deck, rail and cliff construction. Append-only enterable 12x9 Grand Academy room, lecture slate lore and Cloudgrove audio routing; atlas updated. Five original one-surface Blender models (lectern, bench, orrery, cabinet, roof crown), 4304 triangles, 416984 bytes; seven furnished instances with seven colliders and open aisle. Isolated actual Godot asset/room smoke 37/37; static route sample and GLB check passed. Full-world import timed out on prior attempt; full regression, actual world traversal, dialogue and visual acceptance remain outstanding. TRIGGERcmd Status 6b20e57c6feda80014c1f7f9 points to separate dirty integration branch; left untouched. No independent writing agents or production promotion. This is a development candidate, not a certified release.

## Dec 15 - Cloudgrove Academy curriculum and scholarly wings
Added two connected 12x12 walkable annex islands, Lenswright Laboratory and Windscript Scriptorium, with append-only room IDs, two 6x4 bridge decks, updated atlas and regional ambience routing. Six original Blender props (astrolabe, alchemy bench, scrollrack, writing table, planter, banner), 4,972 triangles / 499,640 GLB bytes, 19 new furnishing/courtyard instances. Three optional location-taught arts for all five callings: Skyward Aegis (level 8, spirit shield), Aether Lens (level 12, spirit slow blast), Quillwind Step (level 16, agility dash). Each costs one existing skill point, supports regular ranks/modifiers and six-slot loadout; reread historical lessons freely. Explicit study prompts and room labels, Skills catalogue and institution hints; duplicate learning and combat blocked, failed-save grant rollback, respec forgets lessons and refunds points, no shared-session training or casting until server support. Existing combat kinds and icon assets reused. No new quest or authoritative history revelation. Actual Godot focused tests: room action and save fixture 33/33, all-five-calling skill integration 230/230, realm atlas 320/320, depth prop/collider and grant checks 59/59, all four changed major scripts compile without reported errors. Total 642 checks, zero failures. No full live campaign, real combat playthrough, device visuals or production certification yet; dedicated feature checkpoint only.

## Dec 15 - Faculty dissertations and the Missing Year research trail
Five calling-specific faculty specializations at level 24: Bellstaff Celestial Arcanist (Astral Concord), Bow Astral Ranger (Starline Shot), Blades Windblade Scholar (Quillstorm Cut), Hammer Astral Knight (Citadel Vow), Windhook Skywarden (Rootwind Convergence). Each requires its faculty foundation lesson, four physical research records, and one available skill point. Faculty correspondence desk and existing named scholar NPC guidance, plus skill-panel progress and missing-location hints. Research trail visits Driftglass Archive, Zephyr Observatory (forbidden appendix), Moonweave Reading Room and existing Suspended Root Gallery; competing records remain uncertain lore. Per-calling research persists through respec while paid techniques are forgotten. Research and original root-gallery resident record saved together with rollback; no duplicate rewards, no menu shortcut, and solo-only training/casting. Reuses current combat kinds, icon assets and writing table; no new dungeon, equipment, class change or independent professor quest UI. Godot dissertation fixture 215/215, foundation skills 230/230, room lessons 33/33, depth props 59/59; 537 focused checks total, zero failures. Five affected scripts checked with no reported errors. Full real campaign/combat playthrough, device visual QA and production integration remain outstanding.

## Dec 15 - Hall of the Five Orders and ceremonial commissions
Added a connected 16x10 floating convocation island and 4x6 skybridge, enterable faculty hall with reused authored manuscript racks, banners, writing table, garden courtyard and roof crown. Atlas and ambience routing updated. Level 40 faculty certification requires dissertation learned, rank 2, valid modifier, equipped dissertation art and three additional records at Dewdrift Conservatory, Cloudbell Bellhouse and Silverwind Herbarium. Per-calling advanced records and certification persist through respec. Commission five distinct armor items using local materials and 250 Chimes, with one owned set at a time. Research, certification and commissions roll back on failed save; interactions are solo-only. New regalia palettes reuse existing original Bellroot animated silhouettes and depth masks, not new Blender sculpts: 40 color/depth layer pairs across four pose families plus five inventory icons, all imported in Godot. Skills detail displays certification, research gaps and recipe. Godot order fixture 262/262, atlas 326/326 and dissertation 215/215, totaling 803 focused checks; all checked scripts reported no parse errors. Broader citadel smoke did not return a completion receipt; real combat trials, visual QA, full campaign and production integration remain outstanding. This is a faculty build review, not an enemy encounter.

## Dec 15 - Astral Proving Grounds and level 60 mastery
New 12x10 floating proving island, 6x4 bridge west of Convocation Hall, append-only enterable arena, atlas and Cloudgrove ambience routing. Blender 5.2.1 generated four original vertex-colored one-surface GLBs: celestial arch, beacon, sigil and reliquary (2208 triangles, 216156 bytes total); seven interior models, five colliders and three exterior models. Five calling-dependent trial variants in one arena, each using two existing enemies at levels 58 and 60. Level 60 and faculty certification required; solo-only. Room-stream ownership and isolated defeat handling, no ordinary campaign kill reward, persistent per-calling victory records; no class change in arena. First completion awards one named weapon (existing sky weapon art); one skill point unlocks the calling mastery skill, which supports existing rank/modifier/loadout mechanics. Failed saves roll back defeat and reward; respec may relearn without duplicating weapon. Actual Godot asset/logic fixture 225/225, atlas 332/332, orders 262/262, dissertation 215/215, skills 230/230, room study 33/33, depth 59/59; total 1356 focused checks, zero failures. Simulated enemy fixture tests actual spawn/defeat/reward functions but not live enemy AI, combat balance or full campaign. Visual inspection, full-world regression and production integration outstanding. No new enemy meshes or weapon silhouettes.

## Dec 15 - Grandmaster Ascension
New 12x10 island and 6x4 bridge east of Convocation Hall, with Grandmaster Sanctum room and atlas/ambience integration. Level 80 requires faculty certification, both Astral victories and learned Astral mastery. Three sequential constructs per calling at levels 78, 80 and 82, with altar advancement, persistent defeat records and one-time weapon reward, skill point purchase and respec relearning. Three original Blender guardian meshes and five ceremonial weapon display meshes, 2704 triangles total; Godot GPU baked three 1440x768 directional atlases (360 bounded nonempty cells). Guardian variants use existing enemy AI; reward items retain existing equipped weapon art. Focused Godot suite 311/311 including real Enemy initialization with physics disabled, geometry, reward rollback and progression. Changed core scripts parsed without reported errors. Broader regression invocation blocked; live combat balance, device visuals, multiplayer and production integration not certified.

## Dec 15 - Eternal Scholars and the Final Accord
Added two floating islands and two connecting bridges east of Grandmaster Sanctum, Palace of the Eternal Scholars and Forbidden Library (append-only room IDs, atlas and ambience routing). Original Blender palace, archive shelves, resonance lens, and two guardian models: 4020 triangles, 414068 GLB bytes; two directional 1440x768 guardian atlases with 240 bounded nonempty frames. Level 100 requires learned Grandmaster art and three Grandmaster victories plus guarded discoveries in Starweft Echo Vault and Starweft Sunken Orrery; read suppressed folio to open the palace. Lore compares the existing sky-root discoveries with a lower-root survey, without asserting an answer to the missing year or opening a direct Underroot route. Two sequential level 98/100 guardian encounters, per-calling permanent records, five Eternal arts and five first-completion weapon rewards. Existing weapon animation layers and enemy AI reused. Solo-only; rewards and folio save rollback, no duplicate weapons, paid relearning after respec. Skill detail displays outstanding guarded records and guardian progress. Actual Godot tests Eternal 346/346 and realm atlas 350/350, 696 focused checks total; eight affected scripts parsed with no reported errors. Real Enemy initialization with physics disabled, not live combat balancing. Full-world regression, device visual inspection, shared-session support, main merge and production deployment outstanding.

## Dec 15 - Cloudgrove civic expansion: Aerie Commons and Windwright Exchange
Added two public 16-unit-wide floating islands east of the Forbidden Library and Eternal Palace, with three connecting skybridges, two append-only enterable civic rooms, expanded atlas bounds, and ambience routing. Five original Blender 5.2.1 vertex-colored GLB props (pavilion, crystal fountain, striped market stall, dispatch counter, bench), 2684 combined triangles and 261460 bytes, imported through Godot. Eight exterior and nine interior prop instances, with collision footprints. Four new named residents Maris, Vey, Orrin and Nella reuse existing original owl scholar sprite sheets; Maris and Nella have authored short walk routes. Public bridge maintenance courier errand: collect dispatch at Commons, deliver to Exchange, return for 150 Chimes and two Kitefen Silk; unlock repeatable supply purchase at 42 Chimes per silk. Persistent phase markers and atomic save rollback; no duplicate quest payout; solo-only interactions. No new level requirement beyond access to Cloudgrove. Resident import issue fixed in candidate resource cache; all eight existing scholar sheets imported, generated import files excluded from commit. Civic fixture 186/186, atlas 362/362, Eternal 346/346, Grandmaster 311/311, Astral 225/225, orders 262/262, dissertation 215/215, skills 230/230, study 33/33, depth 59/59; 2229 focused checks total, zero failures. Eight affected scripts checked without reported parse errors. Full-world traversal, device visual inspection, multiplayer and production release remain outstanding.

## Dec 15 - Celestial Harbor and Hanging Gardens
Two new 24x12 settled islands and three bridges extend eastern Cloudgrove. Expanded atlas to 28 districts and updated room and ambience routing. Seven original Blender 5.2.1 single-surface GLBs: skyship, mooring, cargo, trellis, hanging planter, root suspension, cascade; 5416 triangles and 588424 bytes total. Two animated scenic sailships in standard mode, one static ship in lite mode; animated cascade shader respects reduced motion and lite mode, alongside off-deck suspended root structures and hanging planters. Two enterable service rooms; 20 exterior model placements at standard detail and 10 interior furnishings. Four named residents reuse original owl sheets, two have short walk routes. Cargo of the Clouds quest carries nursery manifest between harbor and gardens, returning for 180 Chimes and three Dewdrift Seeds. Permanent phase records, atomic save rollback, no duplicate reward, solo-only services. 289/289 harbor tests (geometry, actual GLB import, shader motion state, residents and quest), 374/374 atlas, 186/186 civic, 346/346 Eternal, 311/311 Grandmaster, 225/225 Astral, 262/262 orders, 215/215 dissertation, 230/230 skills, 33/33 study, 59/59 depth: 2530 total focused checks, zero failures. Nine affected scripts parsed without reported errors. No player airship travel, new character meshes, original audio, rendered visual inspection or full-world production certification yet. Main and other development lanes unchanged.

## Dec 15 - Royal Aerie and kingdom-wide atmospheric polish
Added Royal Aerie 20x12 island and 6x4 bridge east of Celestial Harbor, enterable salon, 29 mapped districts and expanded atlas bounds. Extended the cloud sea platform from 250 to 450 units and added a separately seeded eastern cloud field (36 puffs standard, 16 lite) without changing the original western seed. Six original Blender 5.2.1 single-surface GLBs: villa, spire, lantern, bridge brace, tapestry and divan; 4272 triangles and 441084 bytes after visual refinement. Royal exterior has seven solid props plus hanging root/planter decorations, eight salon furnishings; under-deck braces on 14 eastern bridges, 28 standard and five lite placements without new colliders. Actual isolated GPU-rendered model arrangement inspected; corrected inverted roof caps, added pilasters, golden window arches, foliage and medallion, reimported and visually checked revised render. This is an asset preview, not full in-game screenshot. Two named residents reuse existing owl sprites, one walking route. Royal service register recognizes both previous civic and harbor errands and awards 300 Chimes and three Driftglass Fragments once; save rollback and solo-only service. Royal fixture 188/188 including sampled grid traversal around villa, resident clearance, collision and bridge budgets; atlas 380/380, harbor 289/289, civic 186/186, Eternal 346/346, Grandmaster 311/311, Astral 225/225, orders 262/262, dissertation 215/215, skills 230/230, study 33/33, depth 59/59: 2724 focused checks, zero failures. Eight changed-script checks without reported errors. Full-world live traversal, original music, new resident outfits, multiplayer and production certification remain outstanding.
