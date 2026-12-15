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

## Dec 15 - Astral Proving Grounds and level 60 mastery
New 12x10 floating proving island, 6x4 bridge west of Convocation Hall, append-only enterable arena, atlas and Cloudgrove ambience routing. Blender 5.2.1 generated four original vertex-colored one-surface GLBs: celestial arch, beacon, sigil and reliquary (2208 triangles, 216156 bytes total); seven interior models, five colliders and three exterior models. Five calling-dependent trial variants in one arena, each using two existing enemies at levels 58 and 60. Level 60 and faculty certification required; solo-only. Room-stream ownership and isolated defeat handling, no ordinary campaign kill reward, persistent per-calling victory records; no class change in arena. First completion awards one named weapon (existing sky weapon art); one skill point unlocks the calling mastery skill, which supports existing rank/modifier/loadout mechanics. Failed saves roll back defeat and reward; respec may relearn without duplicating weapon. Actual Godot asset/logic fixture 225/225, atlas 332/332, orders 262/262, dissertation 215/215, skills 230/230, room study 33/33, depth 59/59; total 1356 focused checks, zero failures. Simulated enemy fixture tests actual spawn/defeat/reward functions but not live enemy AI, combat balance or full campaign. Visual inspection, full-world regression and production integration outstanding. No new enemy meshes or weapon silhouettes.
