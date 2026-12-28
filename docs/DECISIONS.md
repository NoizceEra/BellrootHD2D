# Bellroot decision log (supplements the Master GDD in Google Drive)

## 6 December 2026 — Visual beauty direction
Owner requested an expanded storybook/HD-2D visual overhaul with atmospheric region identity, lush environmental motion, crafted equipment artwork, refined parchment interface, punchy readable combat, cultural architecture, cinematic discovery and illustrated cartography. Track the nine scoped visual milestones V01–V09 in [VISUAL_BEAUTIFICATION_ROADMAP.md](VISUAL_BEAUTIFICATION_ROADMAP.md). This approval is **art direction**, not authorization to canonize mysteries, add playable turtles or release untested WebGL changes.

| Date | Decision | Supersedes (GDD 13 Nov 2026) | Reason |
|---|---|---|---|
| 4 Dec 2026 | Bellroot grows out of the Frog Diorama codebase and art pipeline | "Clean-slate: no code or content from earlier games" | Owner choice: keep the HD-2D look and working combat |
| 4 Dec 2026 | Client is Godot 4.7, desktop first | TypeScript + Phaser, web first | The chosen visual style is built in Godot |
| 4 Dec 2026 | Presentation is HD-2D (pixel sprites in a 3D world) | Top-down layered 2D | Owner choice |
| 4 Dec 2026 | Bellkeepers are frogs | Customizable humanoid-style character | Owner choice; customization options still to be designed |

Unchanged: weather is the defining mechanic; modes (solo, co-op, MMO) and their order; MMO work waits for
the solo slice; server authority when online play begins. Online play is NOT built.
| 4 Dec 2026 | Weather is fixed per region of a larger map | Player-switched weather via bell chords | Owner disliked a switching system |

Correction to the note above: weather stays central, but it is now a property of places. Bell chords are not planned.

## 2026-12-04: lush regions, callings, creatures, fantasy UI
- Each region has its own flora, landmarks, ground colours and drifting motes (`scripts/scenery.gd`).
- Seven classic classes replaced by five callings, one per GDD weapon family. Old saves migrate.
- Murmurs are not in the GDD. Defined here as fragments of the broken weather-song: 24 hidden collectibles with passive rewards.
- Discords follow the GDD description (distorted creatures with unstable rules).
- All eight GDD Chorlings are in.

## 2026-12-04: MMO-style systems, still single-player
- Owner asked to treat the game as an MMORPG: NPCs, shops, crafting, inventory.
- Built locally: townsfolk, shops, two crafting stations, gear in three slots, loot, Chimes, quests and bounties.
- Online play is still not built; it needs a server (GDD: server authority) and stays after the solo slice.
- NPC names, items, prices and quests are our additions, not from the GDD.

## 2026-12-04: modular avatars and free-mix builds
- Owner wants visible equipment and builds mixed freely (for example a healer with melee stats and light clothes).
- Direction: any skill with any weapon, matching pairs get a bonus; attributes and armour weight; classes become starting kits.
- Step 1 built: layered avatar prototype (appearance only). Steps 2 (build rework) and 3 (gear content and balance) are not built.

## 2026-12-04: free-mix builds implemented
- Classes became starting kits; weapon, armour weight, attributes and learned skills are free.
- Flat base health for all callings; the old per-calling health now applies only to companions.
- Existing saves load unchanged in skill ids; they get unspent attribute points.
- Not built: weapon and armour items in loot or shops, hammer and hook weapon art, balance.

## 2026-12-04: weapons and armour are items
- 5 weapon types and 3 armour weights, 3 tiers each, all with their own avatar layers.
- Bought, forged or dropped; the old free weapon and armour choice is gone. Older saves receive their set.
- Layer sheets from the prototype are archived in 50-archive/2026-12-04-bellroot-layers-v1.
- Prices, drop rates and stats are untuned.

## 2026-12-04: touch layout, tabbed menu, ten slots
- Touch controls read fingers directly (scripts/touch.gd) so moving and casting work together.
- Interface scales 1.2x in touch mode; menu pages scroll when the screen is too small.
- Five stat-only slots added. Prices and stats untuned.
- Not built: phone export, real-device testing, notch safe areas, controller support.

## 2026-12-04: web first, then stores
- Owner: deploy to Vercel for now; later Steam, the Apple App Store or a downloadable app. Android build deferred.
- Web export uses the Compatibility renderer (no volumetric fog or depth blur); lighting is scaled down for it. Not yet exported: needs Godot web export templates. System serif fonts will not be available in a browser.

## 2026-12-04: the Hollow Belfry
- Repeatable scaling dungeon as the first endgame loop. Rewards and scaling untuned.

## 2026-12-04: balance pass, proficiency, graphical stat pages

- Foes grow faster per level (health +32%, damage +14%) and stacked bonuses are capped, because late gear made fights trivial. The numbers come from a simulation table, not from hand play.
- Late overworld zones are still easy: zone levels stop at 8.
- Proficiency belongs to the weapon type, never to a calling, so free build mixing stays intact.
- Charts are drawn in code (`scripts/graphs.gd`); no special glyphs, so the web build renders them.

## 2026-12-04: advanced classes

- Fifteen paths, three per calling, at level 8 with 12 points in the path's attribute (`scripts/paths.gd`).
- The path follows the stats: its bonuses sleep if the attribute drops, and switching is free out of combat.
- Signature skills stay learned after switching, so builds can mix a calling's three signatures.
- No change to looks yet, and companions do not take paths. Numbers are untuned by hand play.

## 2026-12-04: two permanent advancement tiers (replaces the level 8 paths)

- Owner's call: first advancement at 16, second at 40 with two choices each; picks are final; a paid reclass restarts progress and keeps the old class; frogs must look different.
- Chosen here, open to change: fee 1000 Chimes, four saved places, free return to a saved class, level cap 50, attribute needs 20 and 45, skill respec stays free.
- Overworld zones still top out around level 9, so the climb to 40 is mostly the Hollow Belfry. New higher zones are needed.

## 2026-12-05: Far Reaches, dungeons, companion levels

- Owner's call: a larger map with more zones and dungeons to grind and explore; companions scale with the player who recruited them.
- Chosen here, open to change: six zones (levels 12 to 42), five finite dungeons, levels and rewards in `scripts/zones.gd` and `scripts/dungeon.gd`.
- All dungeons reuse the Belfry's room. No new gear tier above tier 2. Looks are deferred by the owner.
- Untuned by hand play. The balance table says fights get easier from 14 to 44.

## 2026-12-05: organic land, first slice

- Owner asked for a less blocky map and approved a slice: Reedmarsh and the Amber Fields.
- `scripts/biome.gd` holds border, roads, ponds; ground shader, scenery, weather and map read from it. No new dependencies.
- Ground stays flat; ponds are walkable. Neighbouring regions are still rectangles until the owner approves the look.

## 2026-12-05: organic land everywhere, fast travel removed

- Owner's calls: apply the organic style to the whole map with a winding river; remove fast travel, which will later come from an NPC or a bought/held item.
- `scripts/biome.gd` now covers the whole overworld and the painted map (coast, mountains, curved names).
- Waystones stay in the world and are still remembered when touched, so the future travel feature can use them.
- Still straight: the walled Bell Tower yard, the village cobbles, Rimeshelf's round frozen pools.
- Not measured on web: map textures are generated at run time (about 1.4 s on this desktop).

## 2026-12-05: travel NPC

- Owner approved a Chimecross NPC who charges Chimes to reach visited waystones.
- Chosen here, open to change: name Skipper Lotte, fee 10 + 3 x region level, one way, reuses the lamplighter sprite.

## 2026-12-05: light graphics for phones

- Owner report: "WebGL context lost" on mobile, even after reload.
- Measured (desktop, web renderer, starting view): 414 MB texture memory and about 3,300 to 3,500 draw calls. With `--lite`: 141 MB, 241 to 666 draw calls.
- Phones now get: no MSAA, shadows, glow, depth blur or weather sheets; 70% 3D resolution; nearby lights only; fewer plants; half-size monster sheets.
- Map textures are baked into `art/baked` (`-- --bake`). Plants are batched in patches for every platform.
- Not yet verified on a real phone.

## Interiors, density and tuning

- Interiors are rooms placed off the map (z = 170), the same trick the dungeons use, so there is no scene loading. Saving indoors stores the door position.
- Past level 10, foe health and damage bend upward (hp +4% and damage +3% per level on top of the linear curve). Guardians get only +1% health so boss fights do not drag.

## Cloudgrove, step 1

- User chose Cloudgrove (the doc's drifted branch) as the second kingdom.
- Built as islands off the map (z = -170), reached by seed-pod, so it adds nothing to the ground map. Edges are invisible walls generated from the island rects.
- Step 2 built: quests, choice, reputation, wild islands, dungeon. Local looks are dyes (tints of existing layers); new cloaks and hats would need new art.

## Skyguard and Skywrought gear

- "Appropriate level range" was read as Cloudgrove's: level 8 and up. Other level bands have no new sets yet.
- Shop only: no `tier` key, so these never drop at random. Level is enforced on wearing, not buying.
- Art is five outfit and five hat layers plus five third-tier weapons, rendered by `tools/render_layers.py` (`POSE=<name>` renders one pose).

## 2026-12-06 — playable perspectives held at frog/toad
- Owner decision: do not expand playable species during Reedmarsh development. Frog and toad Bellkeepers remain the only implemented player origins. Turtle cultures enter first as NPCs, correspondence and optional local tasks. No race-select UI, alternate save fields, racial stat bonuses or server entitlement rules.
- Future playable races remain a separate, unapproved possibility. Keep new species' visual language compatible with the game's existing animation framework where feasible, without allowing optional future MMORPG scope to derail the frog-centered main campaign.
- Reedmarsh introduces Orra and Hesh as independent turtle NPCs with opposing practical interpretations of old flood records. The three-stage investigation can be finished solo and does not settle the Fracture's origin.

## Cloudgrove townsfolk and dungeon interiors

- The nine Cloudgrove townsfolk (Gale, Brisa, Pip, Osier, Aurel, Zephyra, Cirro, Tamsin, Sedge) no longer reuse recoloured frog sheets. Each has its own coat, headwear and carried tool, rendered by `townsfolk()` in `tools/render_layers.py` (cast pose only; `POSE=cast ... -- <layer names>`).
- Their outfit and hat ids are NPC-only: not in `Look.OUTFITS` or `Look.SET_HATS`, so they never reach the wardrobe or the "every outfit draws" test. Their tools are `folk0` to `folk8` (an earlier draft called them `staff4` to `staff12`, which collided with the existing `staff4` layer; the unknown token falls back to the cast pose).
- Each dungeon arena has its own wall and floor texture and props from `scripts/dungeon_art.gd`. Props hug the walls or sit beyond them so the fighting floor stays clear; phone "lite" mode halves the repeated props. Screenshot one with `-- --shot x.png --dungeon=<id>`.

## 2026-12-07 — Shared-world-first entry and identity

Owner direction: Bellroot is **inherently a shared world**. The browser's prior invitation-only “Join private co-op alpha” panel is rejected as the game's primary access model. The website shall have one main Play/Enter flow. Guest names are permitted during early development, but real account identity, privacy, saved characters and authoritative simulation are separate required milestones—not cosmetic labels.

Implementation checkpoint: `docs/SHARED_WORLD_ENTRY_AND_PRESENCE_2026_12_07.md`. Initial code connects new or resumed players to shared *overworld presence* when the public server feature flag is enabled, with visible remote avatars in the actual game map. Existing private training-room prototype is retained only for developer regression, not promoted as the product experience.

**Hard distinction:** this presence MVP is not shared combat, world state, party progression, economy or secure user login. Completing multiplayer requires server authority over actual gameplay plus durable persistence and tested public browser/device access.

## 2026-12-07 — SW02/SW03 security and migration boundary

Owner mandate: continue implementing the shared world while preserving player data, honest feature status and recoverable releases. New experimental server-controlled movement operates through `input_v1`, which submits directional intent, not client coordinates; production browser entry remains on backward-compatible legacy movement until two-browser and device acceptance. New near-player updates are AOI filtered. This is **not** authority over quests, items or combat.

For identity, provider-neutral RS256 JWT verification and an optional OIDC-backed presence identity are implemented, but **no authentication provider is connected and no persistent character database is provisioned**. Do not offer a registration or cloud-save UI before those prerequisites and privacy/recovery behavior are verified. No paid database resources are to be created implicitly. Never import local save currency, loot or XP into an authoritative shared account without validated migration and owner acceptance.

Release evidence and rollback: `docs/SHARED_WORLD_SW02_SW03_CHECKPOINT_2026_12_07.md`; prior working server deploy `cbc1f9d`, changed backend commit `2d51bf9`; `BELLROOT_PUBLIC_WORLD_ENABLED` provides a server fallback. Keep all legacy local saves intact.

## 2026-12-07 — Shared public chat and account database boundary
Implemented a collapsible World/Nearby chat widget in the Godot overworld and its WebSocket server transport; content is ephemeral, server-identified and throttled. This is not moderation-complete and should remain labeled early alpha. Account/character authority now has a PostgreSQL repository adapter: records are owned by a verified OIDC subject, reward receipts are server-only and idempotent, and guest local saves cannot grant new online wealth.

Created a **free, developer-only** Render PostgreSQL instance `bellroot-dev-world-db` expiring **2027-01-06 at 21:14 UTC**. Because free instances expire and have no backups, this database must never be the source of truth for real users. No paid plan was purchased. Production database integration and registration remain disabled until a real OIDC provider, long-lived storage, backups, privacy workflows and QA exist. Record in `docs/SHARED_WORLD_CHAT_AND_DATABASE_FOUNDATION_2026_12_07.md`.

## 2026-12-07 — Party-chat privacy, Sentinel combat feedback and nearby multiplayer HUD
The owner requested a new game/multiplayer improvement wave using available agentic development and Remote Desktop Commander. This release increment adds server-scoped **party** chat without cross-party delivery or join history, authoritative Grove Sentinel hit broadcasts, client-side hit feedback, and an in-game nearby/party count. Verified hit events do not grant XP, items, currency or quests. The full persistent MMO, provider-backed accounts, authored collision and two-browser gameplay acceptance remain open.

The local project is compiled and tested before publishing. Preserve unrelated untracked Discord/media tools and Godot import sidecars; stage only reviewed multiplayer, Godot UX and documentation paths. The public Godot client remains on legacy movement until input-v1 movement acceptance, so the shared Sentinel attack button stays disabled in normal public play. Full evidence: `docs/SHARED_WORLD_PARTY_CHAT_AND_COMBAT_FEEDBACK_2026_12_07.md`.

## 2026-12-07 — SW03 collision and link-state reliability (direct Remote Desktop Commander)
The owner explicitly requested **no Codex**. Three Codex execution sessions launched during discovery were terminated before any files were changed. Process enumeration found no remaining `codex exec` process. All subsequent code and test actions were performed directly through Remote Desktop Commander.

Added a server collision/sweep algorithm with injected blocker tests, but `WORLD_BLOCKERS` remains empty in production because authored Godot collision rectangles have not been exported and audited. Added compact Godot connection state UI for connecting, connected, reconnecting and offline; no save files modified. Local verification: **54/54** multiplayer Node tests passed, Godot 4.7.2 headless exit 0, Godot web export exit 0. Keep legacy browser movement on until real two-browser acceptance. See `docs/SHARED_WORLD_CONNECTION_AND_COLLISION_2026_12_07.md`.

## 2026-12-07 — Ground-truth Chimecross wall collision in server-only locomotion
Implemented deterministic geometry export from four exact Godot `scripts/chimecross_walls.gd` wall/gate building calls using `tools/export_chimecross_collision.js`. The generated 16 colliders enforce wall and pillar obstacles in experimental input_v1 shared-world movement while preserving all four gates. SHA-256-linked fixture check fails closed in CI if wall declarations change without regeneration. Local `npm test`: **57/57 PASS**. Other map scenery/river/buildings and authored regions are NOT covered; public legacy protocol is unchanged. No local saves or paid infrastructure modified. See `docs/SHARED_WORLD_CHIMECROSS_COLLISION_2026_12_07.md`.

## 2026-12-07 — Verified-character world authority boundary
The optional OIDC+Postgres-backed shared-world account path now requires character selection before presence, movement, chat, and combat. Account-controlled movement is forcibly server-authoritative `input_v1`, even when a client requests legacy mode; client position packets cannot teleport stored characters. The server validates selected saved locations against Chimecross bounds, supported region, and exported wall blockers, and rejects invalid positions without losing the current character. First character selection only broadcasts a single remote actor creation. Guest-world compatibility is preserved; there is still no public provider, durable production database, account recovery or verified browser login. Evidence: `docs/SHARED_WORLD_AUTHORITY_BOUNDARY_2026_12_07.md`.

## 2026-12-07 — Server-issued Grove Vigil reward pipeline + experimental player-facing trial
The next SW04/SW05 progression slice uses the already-authoritative Grove Sentinel encounter as the **only** public shared combat reward source. The server tracks each valid damage contributor and on defeat alone grants 30 XP, 6 Bells, one Sentinel Leaf and one stage of the five-victory Grove Vigil trial. Client damage, XP, item or quest claims are ignored. For verified characters backed by an actual configured repository, rewards commit atomically with owned character level/XP, currency, allowlisted inventory, allowlisted quest progression and unique server-issued mutation receipt. Duplicate receipts cannot award twice. Server errors never fallback to "guest" rewards. Public guest trial rewards remain in-memory only per WebSocket session and never alter local Godot saves. No paid backup-capable database, public OIDC registration or guest migration was set up.
The website remains shared by default and now offers a clearly labeled, **unchecked** opt-in to experimental input_v1 Sentinel trial combat because full browser movement reconciliation is not yet certified. A parchment-styled shared progression panel and boss panel communicate server-derived rewards and temporary versus backed-up scope; mobile positioning is adjusted. See `docs/SHARED_WORLD_PROGRESSION_WAVE_2026_12_07.md`. Full public MMORPG storage, quest/loot syncing, recovery and multi-browser client acceptance remain open.

## 2026-12-12 — Level 100 and Outer Mastery
Owner direction: raise Bellroot's eventual cap to 100; enrich skills and talents, keep the World Tree Saga's narrative finish at first fox contact, and finish Underroot and the Great Plains before geographical expansion. Native and server candidate cap 100. Original levels 1–50 preserve XP threshold, stat formula, skill IDs and attribute point budget; above 50 each level adds one attribute point (instead of two), half-rate direct stat growth, one skill point, and XP threshold = 60 + 60*level + 60*max(0,level-50). Five class-local optional arts per calling unlock at 55/65/75/85/95; six two-rank talents at 60/80, with existing tree prerequisites. No cross-learning the new arts; existing six-slot loadouts and rank/modifier rules retained. Four existing exterior commissions award local XP only when successfully closed, 15% of next-level XP on first completion and 5% on subsequent completions, with cap and rollback. These are supplemental, not the entire 50–100 content ladder. Existing art-kind icons are reused for this slice; unique mastery art and complete encounter/balance work remain. No new Underroot milestones or story gates. The original frozen core release refs remain untouched, pending exact candidate and shared/hosted certification. Do not open a level-100 save using an old level-50 build without a pre-upgrade backup; it can clamp progression.
Candidate 96f4ccb1f9c1e62a2a1f6c2d55440f66d07d0cf6.

## 2026-12-12 — Frontier cross-training and calling depth
Owner requests both depth and breadth of calling design; keep 100 cap and existing branch identities. Candidate 9a1a092fd5eead64c00a8c1e418a0850f6718c5d adds two class-local techniques per calling at levels 70/90 (IDs 49/50) and two class-specific two-rank traits at those levels, after both selected advancements. All ten techniques may be learned by other callings at unlock level for one skill point, with maximum two such foreign techniques in any build and +10% base adjusted cost/+20% cooldown for borrowing. Original IDs 44–48 and advancement signatures remain exclusive. Respec refunds learned techniques and removes them from slots while preserving advancement selections. Six-slot action bar unchanged. Existing icons reused; no server-authoritative foreign combat protocol, new story gates or new maps.

## 2026-12-12 — Combat motion visual language
Owner requests animations and effects throughout all skills and moves. Use calling-specific and role-specific phase-aligned procedural effects plus existing pixel sheets, with retimed original character frames, bounded allocations and static reduced-motion cues. Preserve all gameplay clocks and authored encounter warnings. Candidate ab4db268eaf08eb6a117d0b6cea7274674179cb5; 255 ability coverage, native render gallery, 4474 targeted checks. No individual sprite-sheet redraw or production acceptance claimed.

## 2026-12-12 — Canonical product boundary and master control document
Owner clarification: the Great Plains is the FINAL main-story chapter of the World Tree Saga. The Outer Realms is the MMORPG aspect and continuing story, with potential other UNAA-XII-related entities on lands, islands or off-world areas (possibilities, not established cosmology). Living World is a systems layer of Outer Realms, not a third game. First fox contact opens the final chapter; implementation uses complete existing Windgrass waystation survey as the proposed durable ending. Preserve old valid contact records, services and entitlements. See docs/BELLROOT_MASTER_GDD_ROADMAP.md for active scope, closure and status. Earlier first-contact-as-finale notes are historical. No release gate waived.

## 2026-12-12 — World Tree Saga first, Great Plains depth
Owner directs successive chapter-finishing waves of comparable depth to Underroot, before new Outer Realms work. Preserve all existing expansion prototypes. Prioritize original story, fox culture, Great Plains gameplay, finale, whole-saga balance and stabilization; use C01–C06 only. No new Outer Realms content or premature production acceptance.

## 2026-12-16 — Story and production direction (owner)
- Sedge, Elder Wren's lost road partner, stays as the thread through the saga. Individual scenes are still drafts.
- Several forces are at work: nature, cosmic, individual, and organisations or species. There are factions and villains inside the World Tree, and others outside it that its people do not know about. Named factions and villains are not yet approved.
- Underroot and the Great Plains should open to web players as the next major goal. This is not a release authorisation.
- Too much stacked decoration is a concern. Turn built-up model assemblies into lightweight single assets that look the same, instead of adding more on top.
- Tone: light, cozy, storybook and fun; warm and enjoyable throughout.

## 2026-12-16 — The heart of the story (owner)
Recorded in story bible section 1b: frogs sheltered in a beautiful enclosure; the chain of whispers from frogs to turtles to owls and rats to salamanders to foxes; the energy that feeds the World Tree as an unresolved mystery; robots from a long-gone civilisation; multi-species cabals and factions within species; one companion per species with its own class, joining after its story, carefully balanced; the prologue and five chapters must be polished before expanding beyond the Great Plains.

## 2026-12-16 — Party size, Chorlings and the owls (owner)
- Limit the party to two (recorded as the hero plus one companion). Not yet changed in the game.
- Chorlings are to have a much more prominent role in the story.
- Cloudgrove is where the owls reside. They communicate with the turtles, know of the World Tree and the Great Plains, and know the foxes.

## 2026-12-16 — Cabals chosen (owner)
Keep the Quiet Chorus, the Hollow Hand and the Court of Listeners. Magpie Company and Plumb Line are set aside. Leader names and details are drafts.

## 2026-12-16 Sedge name clash
- Owner: rename the Cloudgrove netmender. Display name is now Tassel (items.gd; id sedge and quest cg_seed unchanged). Wren partner stays Sedge. Oldroot wayside keeper also renamed to Burdock.

## 2026-12-16 Willowmere design wave
- Region design drafted in docs/story/WILLOWMERE_DESIGN.md (all PROPOSED). Questions for owner in its section 7.

## 2026-12-16 Willowmere questionnaire round 1
- Rename Willowmere Talla -> Cowrie (done). Keep Cantor Lull. Approve Moss (kettle-keeper) and Pebble (hatchling): placed as residents in willowmere.gd. Tide-letter system skipped for now.
- Round 2: walk or ferry in; kettle optional; turtles very long-lived; Orra defensive reed-wall kit. Moss/Pebble/Bracken/Cowrie now speak (willowmere.gd TALK table).
- Round 3: Quiet Chorus scene (no choice), Lilychime memory hazy, ending = bottle at Pell pier; bake Lilygate Row cottages as the pilot. Built: willowmere_story.gd. Orra join and bake still to do.
- Round 4: party cap = one companion + the walking Chorling (Chorling not in the slot). Frogs to be replaced by species companions as built. Data.PARTY_SIZE=1; old saves load with extras waiting; Wren line says "a companion".
- Round 5: Orra kit and numbers drafted in COMPANIONS.md (ward = new kind, separate Data.COMPANIONS table, do not add to CLASSES). Frogs retire once all five species companions exist. Orra build = checklist C03.9.
- Round 6 (Chapter 0): Wren recognises the seal; prologue = skippable storybook pages (built, prologue_book.gd); calling chosen at end of prologue; Drizzlet joins on the dewberry (copy built; walking-from-start not yet).
- Round 7: Drizzlet walks with the new hero from the start (new_game sets companion). Chapter I opens with free exploring; Wren calls once after 60 s unless already talked to. Prologue pages to be rebuilt in papercraft (storybook pop-up look, game assets in paper).

## 2026-12-16 Prologue art and voice
- Owner: the prologue must read as a real story-time book and open with "Once upon a time...". Page 1 is now titled "Once upon a time" and narrated in storybook voice ("One morning...", "Just then...", "And so our story begins").
- Owner: pages use papercraft pop-up scenes with paper versions of the game's characters (frogs, Wren, Bracken, a Chorling) in cozy Chimecross settings. Six renders in art/prologue/page_1..6.jpg, made with the papercraft skill (three.js, rendered with capture.py); the scene source lives at D:\ai-studio\bellroot-work\prologue-papercraft\templates\popup-3d\scene.js (?page=1..6). The book shows the picture full-bleed with a parchment text panel.

## 2026-12-16 Chapter I questionnaire (round 8)
- Hedge gap (I-06): a look-through peek spot. A visible gap in the hedge with a viewpoint showing a glimpse beyond. No leaving yet; nobody explains it.
- Tansy's crooked Rain Bell (I-04): its own slightly crooked ring, reused in the rain-return scene and later in Chimecross. Not a game-wide motif.
- Wren's drawer choice (I-10): saved as a flag; Wren and Sedge's later scenes each add one line that remembers it. Nothing branches.
- Drizzlet Chapter I beats: owner skipped the question (no beats chosen). Not built; ask again later.
- Status: all four are decisions only. None is built yet.

## 2026-12-17 Chapter I built; picture book system
- Owner: build the Chapter I items and carry players between chapters with a 3D papercraft picture book (pop-up animation, narration, key scenes).
- Built: `storybook.gd` (reusable book: stop-motion pop-up rise from a 30-frame flipbook sheet, springing parchment panel, typewriter narration, tap-to-finish, optional end choices, always skippable), `story_pages.gd` (six Chapter I interludes, each shown once, remembered as `story_<id>` in flags.chests): the stopped wheel (first Wren talk), a crooked bell (Rain Bell crafted), the rain returns (Warden defeated), a gap in the hedge, Wren's drawer (with the three-way answer), and a light across the water.
- Built: `chapter_one.gd`: the look-through hedge gap (north wall, appears once the rain has returned; "[E] Look through the gap"), Wren's drawer choice saved as `wren_drawer_walk|sorry|sit` with one remembering line from Wren, the crooked Rain Bell sound (`rain_bell`, played when crafted and when the rain returns).
- Page art: 12 papercraft renders (6 prologue, 6 Chapter I) from D:\ai-studio\bellroot-work\prologue-papercraft (scene.js, ?page=1..12). Theora video was tried and dropped (ffmpeg's encoder wrote broken streams); flipbook sheets are used instead.
- Not done: Sedge's later scene does not exist yet, so only Wren echoes the drawer answer. Narration is on-screen text only; spoken narration is not built (needs an owner decision on a voice).

## 2026-12-17 Narration, ambience and polish pass (owner: "use ElevenLabs for a soft smooth voice"; polish = labels, first-visit freeze, full Chapter I playthrough, phone test; populated, decorated places; ambience for everything)
- Voice: ElevenLabs `eleven_v4`, voice "Mira" (gentle British storyteller), 14 takes (6 prologue pages, 8 Chapter I pages), about $0.35 in total. Stored as mono ogg in `art/narration/` (1.8 MB); mp3 originals kept outside the repo in `D:\ai-studio\bellroot-work\narration-src`. The book plays each page's voice as the panel rises and paces the typewriter to it. Story text was sent to ElevenLabs on the owner's explicit instruction; no personal data was included.
- Ambience: five generated looping beds (garden, forge, rain, hush, dusk) under the picture book, quiet (-17 dB), assigned per page. Region ambience for the game world already existed (30+ beds).
- Label clutter: villager name tags only show within 9 m and fade over the last 3 m (quest markers within 16 m); name font 42 to 32; Chimecross gate badge and all Cloudgrove/Lebellia/Willowmere landmark labels shrunk and range-limited; Chorling plates 25 m to 11 m.
- Not done / needs a device: C04.3 first-visit shader freeze (cannot be reproduced without Windows Chromium on the owner's hardware; the fix is an in-engine warm-up with honest progress), C04.5 phone pass (needs a real Android and iPhone).

## 2026-12-17 Shader warm-up screen and Willowmere polish (owner: build the warm-up blind; tour, decorate and populate the areas that lead to the next chapter)
- Warm-up (`scripts/warmup.gd`, started from `main.gd`): a storybook loading card with an honest progress bar. It shows one representative of every distinct mesh+material, sprite, label and particle (498 in Chimecross) in front of the camera, a few per frame, shrinking to one when a frame is slow, capped at 45 s. Skipped in headless/QA unless `--force-warmup`; `--no-warmup` disables it. Built BLIND: on this machine it takes 4.3 s; whether it removes the 90 s first-visit freeze on Windows Chromium (C04.3) is UNVERIFIED and needs a first-visit timing on the owner's hardware.
- Willowmere (Chapter II-A): lighter, warmer fog look (still thicker than Fogwood, so the fog test and mechanic hold); `willowmere_storybook.gd` adds pastel wildflower drifts, toadstools and paper-lantern posts along the inner edges (4 MultiMeshes, no colliders, no lights); resident name tags smaller and range-limited.
- Not toured: Cloudgrove (Chapter II-B) and the routes between.

## 2026-12-17 Blender-built Willowmere props (owner: use Blender to generate the assets and populate the maps)
- Blender MCP was not connected, so the props were built headless: `python tools/run_blender.py tools/build_willowmere_props.py -- <repo> <repo>/art/willowmere_props` (Blender 5.2.1). Eight baked single-mesh props, 264-1324 triangles, 290 KB total: reed clump, toadstools, glowing mushroom lamp, skiff, net rack, barrels, flower tub, shell chime. `scripts/willowmere_props.gd` places 38 (32 in Lite) in the inner edge bands, with small colliders only on the solid pieces; `tools/willowmere_props_smoke.gd` checks loading and bounds.
- Willowmere only so far. Cloudgrove (Chapter II-B) and the routes between are not yet populated.

## 2026-12-17 Cloudgrove props, local ambience, brighter Willowmere, landings (follow-up to the Blender pass)
- Cloudgrove (Chapter II-B): `tools/build_cloudgrove_props.py` builds nine sky-garden props (puff bush, planter, windmill, wind spinner, bunting, kite stand, cloud lantern, picnic, seed pods; 148-472 tris, 300 KB). `scripts/cloudgrove_props.gd` places 54 (47 in Lite) on the landing, market, wind garden, palace court and Netters' Rest, scaled 1.3x, as a final Cloudgrove build step. Windmills and planters have small colliders.
- Local ambience: `scripts/prop_sound.gd` attaches quiet positional loops (chimes, crickets, windmill creak; `art/ambience/props_*_loop.ogg`, 215 KB, numpy-made) to chime/lamp/windmill props, max 8 voices a zone, skipped in headless/QA. NEVER HEARD by the author: levels (-17 to -20 dB) are a guess; needs an ear.
- Willowmere fog look made warmer and brighter (ambient 1.28, sun 1.0); density stays 0.047 so it is still thicker than Fogwood and the swamp smoke test holds. Willowmere arrival landing dressed (8 more props, 46 total).
- The Chimecross ferry "quay" is just a label in the dense village centre (no water), so it was left alone.

## 2026-12-17 Cloudgrove majesty pass: islands in the branches (owner: populate the other islands, make it organic and majestic)
- Kept the walkable rectangles (collision, quests and streaming depend on them) and made the SILHOUETTE organic instead: `cloudgrove_canopy.gd` adds, all visual-only and batched into 16 MultiMeshes (874 instances; 606 in Lite): grass-and-rock edge lobes breaking every straight edge, vines over the lips, crystal clusters on corners, canopy foliage peeking over rims, 30 giant bark limbs plus foliage masses in the empty band under the islands (y -13..-6.5, above the cloud sea at -16), floating islets with small trees, paper sky-lanterns, and soft additive god rays on nine grand islands (skipped in Lite).
- Blender kits: `tools/build_cloudgrove_canopy.py` (7 props) and `tools/build_cloudgrove_yards.py` (9 props: topiary, armillary, scroll stand, obelisk, sundial, star arch, royal banner, brazier, mooring post). Yards: scholar district (8 islands) cycles armillary/sundial/obelisk sets; Royal Aerie gets banners, braziers and star arches; Harbor mooring posts and braziers; Hanging Gardens topiary and arches; corners get puff bushes/seed pods. Slots skip bridge rects.
- Not changed: island footprints. A genuinely re-shaped, non-rectangular walkable map would need collision, bridge and region-streaming changes; propose separately if wanted.
- Looks only checked from the game camera at ground level; not seen from below or at far zoom. Lantern and god-ray strength are taste calls.

## 2026-12-17 Cloudgrove reshape: real floating-island silhouettes (owner: "yes I want a real reshape")
- New `cloudgrove_shape.gd` turns the authored rectangles into organic land WITHOUT moving anything placed on them: rounded corners (radius 4-7 cells, capped at 40% of the island) and shallow edge bays are cut away; extra land grows outward from open sides (noise + round bumps, always >=3.4 cells from every other island, kept only if connected). Result: 721 cells cut, 3474 added.
- That cell set drives everything: `walkable()` (carved cells are not land; added cells are), `rects()` (now greedy rectangles of the real land, 811 of them, plus bridges), rail colliders, minimap and tests all see the same shape. One smooth ground mesh per island (grass top, earth skirt) replaces the boxes; the cloud rim, canopy lobes, vines, crystals and islets now follow each island's outline.
- Removed: the box-shaped Citadel cliff foundations and old cone rocks under islands (they would poke out past rounded corners). Replaced by "roots": stalactite cones batched in one MultiMesh, taller toward each island's middle.
- Ornamental gold rail posts are skipped on soft (carved/added) edges; the invisible edge colliders remain.
- Not done: moving islands apart. Island centres, bridges and building positions are unchanged, so from far away the district still reads as a connected, lumpy grid with cloud gaps. Spreading clusters out is a layout change (quests, NPC positions, camera tours) to propose separately.
- Verified: selftest 0 failures, shape/canopy/props smokes green, far-zoom and game-camera tours viewed. Not verified: performance on web (outline loops are built once at load, walkable() now does a dictionary lookup per call), phone view.

## 2026-12-17 Cloudgrove: solid baked buildings, wider gaps (owner: spread clusters apart; buildings should look like models, bake and reimport lighter)
- Buildings: `tools/build_cloudgrove_buildings.py` builds every house footprint (17) and tower height (3) used by `cloudgrove.gd` as ONE vertex-coloured mesh at its exact size: plinth, corner pilasters, cornice, framed windows on all four sides, arched door with steps and lanterns, hipped roof with eaves and shingle courses; grand halls get a columned portico and pediment; small homes a chimney and flower box; towers a corbelled gallery, merlons, conical roof and pennant. Snapshots rendered in Blender and checked, then baked to `art/cloudgrove_buildings/` (20 models, 26,450 triangles total, max 2,256, 2.5 MB). `_house`/`_tower` load them and keep the old procedural fallback; the loose door/window boxes that were stacked on the old scaled prop are gone.
- Not rebuilt: Royal Aerie, the Silkwind/Lapis-Hearth-style homes and the festival stage use their own separate art kits and still look flatter.
- Spreading: islands were NOT physically moved. Cloudgrove coordinates are hardcoded in ~15 modules plus game/interiors/items/zones, so relocating clusters would mean editing hundreds of values and re-verifying every quest, NPC and tour. Instead `cloudgrove_shape.gd` now cuts bays up to 4 cells deep wherever no scenery stands, using `data/cloudgrove_occupied.json` (dumped by `tools/cloudgrove_occupied_dump.gd`; re-run it after moving scenery). 420 cells cut. Gaps widen only modestly because lamp posts and edge props line most island rims.
- Real spreading is available as its own job: move perimeter props inward (or retire them), then widen the bays; or do the full coordinate relocation with a mapping table and test pass.

## 2026-12-17 Cloudgrove: rim props move inward, cuts widened (owner: "Move the rim props inward and widen the cuts")
- The occupied-cell map (`data/cloudgrove_occupied.json`) now protects only FIXED structures (footprint > 2.6 or taller than 3.4); small low props are "movable". Every authored NPC and dungeon door also protects a 2-cell ring so people keep their footing.
- Cuts are deeper: corner rounding 4.5-8 cells (<= 44% of the island), bays up to 5.2 cells where nothing fixed stands; 777 cells cut (was 420). Bridge mouths keep land (3.4-cell apron).
- New final build step `cloudgrove_shape.relocate()` slides every small prop that ends up on a cut cell inward to the nearest land (lamp posts, bushes, trees, planters). Their invisible colliders are not moved (they sit over empty air, harmless).
- Still not moved: island centres and buildings (coordinates are hardcoded in ~15 modules plus game/interiors/items/zones). Moved props can bunch along the new rim; looks fine from the game camera.
- Verified: selftest 0 failures, shape/canopy/props/buildings smokes green, far-zoom and game-camera tours viewed.

## 2026-12-17 Cloudgrove batching and web measurement (owner: "Do 1 and 2, then measure on hardware")
- Item 1 (rebuild flat buildings): checked the Royal Aerie, residential homes and festival stage in game-camera tours; they are already single baked Blender meshes (own art kits) and read as solid buildings. Nothing to rebuild.
- Item 2 (bake clutter): new final build step `cloudgrove_batch.gd` folds loose static primitive meshes (untagged, unscripted, no children, non-shader) into one mesh per material per 40 m chunk: 900 -> 549 meshes, 210 -> 55 materials, academy draw calls 311 -> 120. The 5,494 rim puffs (120 tris each, 659k tris) were the real cost after the reshape: now 3,461 at 80 tris (277k); frame primitives 900k -> 514k.
- Web measurement (Intel UHD 630, Chromium): the picture-book jpgs were importing LOSSLESS (4-5 MB each); set them to lossy WebP 0.78, so index.pck is 92 MB instead of 148 MB (live main is 78 MB, +14 MB is the new art). Their .import files are now committed.
- The story branch was 3 commits behind main and lacked 6f570df (one sun shadow pass on web): its web build ran the title scene at about 2x the frame time of main. Merged origin/main into the branch; in the same harness the title scene is now equal to main (133 ms vs 133 ms headless; startup 173 s vs 179 s headless, which is far slower than a real window).
- Not measured: Cloudgrove itself in the browser (no teleport hook; needs a crafted save), phone, sound levels.

## 2026-12-17 Story questionnaire rounds 9-16 (owner), Chapter I's end to the finale
All are decisions only; none is built yet. Details land in story/BEATS_II_V.md ("Owner decisions, rounds 9-16").
- Round 9. Inciting event: a turtle hatchling is lost in Chimecross (Pebble is the natural fit). Returning it is the first kindness across the wall. The Quiet Chorus hides the owls' secrets (Cantor Lull's choir is a way to move news unheard). Orra is Pebble's grandparent. The owls' confession: they believed they were protecting the frogs AND some were ordered to keep silent by the Court of Listeners.
- Round 10. The Hollow Hand wants the old machines for itself (a salamander and rat network that would control the Tree's energy). The Court of Listeners is cross-species: foxes in the Plains already work with the owls and trade what they hear. Chorling moments: one big marquee moment per chapter plus small hums between. Rook is both a young apprentice archivist and a thief going straight.
- Round 11. The Lebellia hearing is a cosmetic echo only (Talla's last scene, a few lines, one epilogue card). UNAA-XII is gentle, precise and endlessly curious. Sedge ends alive: his lantern lit at the waystation, gone further east, Wren lights a second lantern. Marl is a warm refuge-keeper who keeps your hands warm AND a cheerful Makers-school engineer.
- Round 12. Finale is a big sky-bridge chase and defence (see round 15 for what it is). Rowan is a scout, Sedge's apprentice and a friendly Court-linked fox, and guards the hero on their adventures instead of bringing them home. The ending is a hopeful horizon: the Chorlings carry the road-home promise back as lights while far lights glow beyond; nothing explained. Companions swap freely at any inn or lantern.
- Round 13. Chorlings are NOT just Drizzlet: the hero changes Chorlings as the game goes on, each with its own personality but the same purpose. Each cabal has one friendly rival met 2-3 times who becomes an ally at the end. Wren sends gifts and advice between chapters. Six narrated picture-book pages per chapter for II-V (about 30 pages).
- Round 14. A Chorling's consistent purpose is all three: it hears a thing and shows it on the map, has a small cooldown field ability, and comments as a guide. Each chapter's Chorling joins in its chapter; earlier ones can be swapped in at any lantern. The hero is mostly silent; choices and a few key lines show who they are. Wren's letters appear in the mailbox of any inn.
- Round 15. The Silence stays as the spine (one closed road per chapter), some closures are cabal-made and some are not, and the overall cause is never explained. The Unison is folded into Steward Talla's petition only. Finale: you come out of Underroot into the open Great Plains and want to explore; the player crosses a long bridge while defending it in waves with Chorlings and companions, and the bridge is what lets you see lands beyond the Plains: other trees and other floating realms. The title stays "Bellroot: A Bellkeeper's Tale".
- Round 16. The sky-bridge is ancient technology that wakes up (origin unanswered). Endgame: free roam with the bridge open, other realms visible, Outer Mastery continues. Witness regions: optional with one Chorling moment and one memory each, never gating, and some may be folded into the main chapters. The Cloudgrove owl companion is a young wayfinder who wants to see the world below (name not yet chosen).
- Tension to reconcile when writing: the finale chase and defence needs the cabal rivals to be allies by then (round 13), and the Court is both the owl council and linked to the foxes, so Rowan's loyalties must stay honest and friendly. The Silence note combines "yes, cabal-made, mysterious" without a single answer.
- Still open: the owl wayfinder's name; Chapter II-B stakes scene (the stuck skyway crews); Drizzlet's farewell or whether it stays on; the exact marquee Chorling moment per chapter and which Chorling leads each chapter; hero first-person letter shape; what the cosmetic echoes are.

## 2026-12-20 — Story bible section 11 owner answers (all 10)
Logline: a frog joining other species to maintain balance inside the
World Tree — and beyond. Opposition: multiple factions keeping people
and species separate and unaware of each other to control everything.
The Bell: technological and biological, a highly advanced form of life
that rewrites/stabilizes realities using frequencies; studied by owls
and turtles; linked to robots and realms outside the Great Plains;
lore covers a fair amount, mystery kept. Wren & Sedge finale: two old
friends reuniting to empower and protect the next generation. Old
three-way ending kept as variant. Last Branch kept (undiscovered
branches, roots, kingdoms). Travelling treehouse: build someday.
Unmerged lore branches merge into canon. 52 Lebellia lines to be
integrated without overlap. Title Bellroot final; ages Sprout /
Snowcap / Rainpool / Bellring; just "the Great Tree".

## 2026-12-20 Reconciling two owner-authorized story tracks (merge of the story branch with main)
The owner confirmed that both tracks are theirs: the Muse agents' contributions on main, and the questionnaire rounds 9-16 on the story branch. Where they differ, both are kept until the owner picks:
- **Sedge's ending.** Main (section 11 answers): Wren and Sedge reunite in the finale. Rounds 9-16 (round 11): Sedge is alive, his lantern is lit at the waystation and he has gone further east; the hero does not meet him, Wren lights a second lantern. One-line fix once chosen: BEATS_II_V.md section V and the Epilogue.
- **The Bell.** Main's section 11 answer describes the Bell (technological and biological). The story bible's earlier standing rule left the Bell's nature open. Treated as the newer owner decision unless the owner says otherwise.
- Party and companion code on main (frogs retire on load, party size 1) replaced the branch's version of the same change.

## 2026-12-20 Sedge ending settled (owner)
Wren and Sedge reunite, as in the section 11 answers. This replaces round 11's "alive, lantern lit, gone further east, no meeting". The lit lantern at the Great Plains waystation stays as the hero's first sign of him; the reunion itself is the finale beat. Wren's second lantern in the epilogue can stay. The Bell wording in the section 11 answers is still unreviewed against the older rule that the Bell's nature stays open.

## 2026-12-20 The Bell: allude, never confirm (owner)
Writers may hint at what the Bell is (the section 11 answers' technological-and-biological, frequency-keeping, reality-stabilising life is the pool of hints), but no line, page or quest may state it as fact. Rules: every hint is spoken by a person who could be wrong (an owl scholar, a turtle elder, UNAA-XII quoting an unresolved observation), at least two hints may contradict each other, and nothing in a chapter ending or the finale answers it. Who made it, why it cracked, and the meaning of XII stay open as before. The section 11 text is hint material, not canon fact.

## 2026-12-22 Story questionnaire round 17 (owner)
Decisions only; none is built yet.
- Drizzlet stays in the roster and can be swapped back in at any lantern. No farewell. (Closes the "Drizzlet's farewell" open item from rounds 9-16.)
- Chorling bond: the lighter version. One short scene plus one marquee moment per Chorling, instead of the four stages drafted in story/CHORLINGS.md. Story only; no combat numbers.
- Cabal details approved as written in story/PEOPLES.md, including Cantor Lull, Hob Wickerby and the Court's unnamed chair. The Listener stays undefined.
- The owl wayfinder is named Quillan.

## 2026-12-22 Story questionnaire round 18 (owner)
Decisions only; none is built yet.
- Marquee Chorling leads: Chapter I Drizzlet, II Puffernote (the closed skyway), III Hushcap (goes still in Lebellia), IV Knockroot (the Lantern Vault knocks back), V Glimmermoth (Sedge's lantern). The "no Chorling is ever required" rule in story/CHORLINGS.md still applies.
- Chapter II-B stakes: the stuck skyway stops the post, so news from Willowmere never reaches the owls.
- The hero's letter, read by Wren in the finale, is short first-person lines built from what the player did and who they helped.
- Cosmetic echoes of choices: all four, namely epilogue cards, villager dialogue lines, small world details, and Wren's inn-mailbox gifts.

## 2026-12-22 Phone layout fixes
- Browsers report device pixels, so the compact HUD never turned on for phones. `Hud.layout_size` now divides by the screen scale; the picture book and the name row fit a portrait screen. Small desktop windows with display scaling also get the compact rule.
- Startup stage timings are printed to the browser console on web. `tools/web_perf_probe.py` repeats the load measurements.
- Owner: a stepped shader warm-up was tried and dropped; keep the existing loading bar.
- Checked in desktop emulation only, not on a real phone.

## 2026-12-22 Story questionnaire round 19 (owner)
- Quillan is both the owl wayfinder and the owl companion (class: Starwright).
- Rook (Tunneller) joins in Chapter III.
- Draft kits in story/COMPANIONS.md approved for Quillan, Rook, Marl and Rowan. Numbers still go through the balance harness.
- Development priority, in parallel: a clean full run from new save to credits; load speed and phones; Chapter II-III story content.

## 2026-12-22 The story is the main path (owner)
Owner's words: "Everything has to be sequential and unfolding, choices matter. We've taken all this time to write a beautiful story it has to be woven in and make sense as you explore the world tree and the outer realms, and great beyond." And: "Yes, require Willowmere before Cloudgrove too. Because the Turtles basically connect you to the Owls, where you get led to explore the inner workings of the tree and learn about Lebellia and the Rats, who then take you to Underroot with the Salamanders and so on."
- Main chain: frogs, turtles, owls, rats, salamanders, foxes. Each people hands the hero to the next for a reason in the story.
- Willowmere (II-A) before Cloudgrove (II-B) before Lebellia (III). Saves already past a point are never locked out. Optional content stays optional.
- Choices must be visible later (round 18 echoes).

## 2026-12-22 UNAA-XII (owner)
Owner's words: "make sure you have UNAA-XII in Underroot. UNAA-XII is a big part of the story for things that come after."
- Meeting UNAA-XII stays on the required path, and its record and the player's preserve-or-share choice carry forward.
- It is a knowledge keeper and navigator, not a combat pet (round 11). It leads into later stories; the meaning of XII, its maker and whether there are others stay open.

See [story/STORY_CHAIN.md](story/STORY_CHAIN.md) for what is built. New lines added under these decisions are PROPOSED.

## 2026-12-22 Story questionnaire round 20 (owner)
- Main quest: 8-10 hours for a first-time player, without side quests. No grind. See story/PACING.md.
- Side quests reward all of: story and lore, gear and recipes, looks and home, visible town changes.
- Willowmere is gated by the story only. The level 12 requirement is dropped; finishing Chapter I opens the turtle path. (Built.)
- The five witness regions are optional side arcs with their own quest lines, paying off in the finale and epilogue. Never required.
- Story voice: Mira narrates the chapter storybook pages only. No other new voice work; no audio generated yet.
- The travelling treehouse is a side quest: a home earned through optional quests. Planned, not built.
- Multiplayer and Outer Realms, the owner's words: "Multiplayer is open always. Outer Realms open after the game completes". The Outer Realms unlock for a player after finishing the story. (Not built as a gate.)

Also the same day: "Reedlight shouldn't be required. Lebellia is required." and "there's gotta be like a main quest and optional side quests for people to do". Built: Reedlight is optional; Chapter III's beats are required in order before the survey charter; the journal and prompts tell main and side quests apart.

## 2026-12-22 Story questionnaire round 21 (owner)
- Build Willowmere's main-quest activities first. Built: seven letters, the tide crossing, the turtle count (names and lines PROPOSED, `scripts/willowmere_main.gd`).
- Rook stays the player's choice to recruit. No change needed.
- The old Underroot preview scenes move out of Lebellia into the Underroot. Built: see story/STORY_CHAIN.md.
- The long bridge in the Great Plains is the required final challenge, fair for a solo player. Saves that already finished are not locked out. Built.

## 2026-12-23 — Lighter look is the default (owner: "go with whatever's lightweight")

- Default look is `vertex` (`scripts/light_look.gd`): no real-time shadows, glow or lamp lights, painted
  shadow discs under actors, lighting worked out per vertex.
- Switch back: `?look=classic` on the web, `-- --light-look=classic` natively. `painted` also available;
  `storybook` renders wrong (dark paving, white treehouse) and is kept only as an experiment.
- Measured on one web export (desktop, Quadro P3200, machine fully loaded, three alternating runs each;
  medians): shader link wait classic 189 s, vertex 80 s; time to ready classic 227 s, vertex 161 s.
  Absolute times are inflated by the load; compare looks only. Phones were not timed.

## 2026-12-22 Web first load and phone layout (branch work/perf-20261222)
- Warm-up (`scripts/warmup.gd`): the world is now hidden from the camera and revealed in place a few objects at a time under the loading card, so the browser gets frames between shader compiles and the card counts real progress. The earlier warm-up never appeared on web: the first frame compiled everything in one stall.
- Measured on this machine (localhost, fresh browser profile, headless Chromium, Quadro P3200, 1280x720): longest freeze 139-146 s before, about 19 s after (the world build, before the card appears); playable at 141-149 s before, 124-164 s after. Timings swung widely because other builds were running. C04.3 is NOT met: first visit is still far over 30 s, and one long pause remains.
- Trade-off: revealing in steps links more shader programs (172-192 against 155). On the Intel UHD 630 the game became playable later (206-215 s against 178 s), and so did phone-portrait emulation (140-150 s against 81-98 s). The gain is that the page shows progress instead of freezing; it is not a faster load there.
- Shader compiling is about 100 s of it. In a shader-only experiment, halving the lights per object cut compile time roughly 30%, and unshaded materials far more. Both change the look, so neither was applied; owner's call.
- Download is a second limit: about 166 MB uncompressed, about 132 MB gzipped (`index.pck` barely compresses). At 25 Mbps that alone is over 40 s.
- Phones: the browser reports device pixels, so the compact HUD never turned on. `Hud.layout_size` divides by the screen scale; the picture book and the name row now fit a portrait screen. Small desktop windows with display scaling also get the compact rule now.
- C04.2 (one sun shadow, no lamp shadows on web) is already in the code; this branch did not change it. Draw calls are unchanged (about 350 on the title screen, 435-500 in Chimecross).
- C04.4 NOT met: on the Intel UHD 630 (emulated desktop, other work running) Chimecross ran at about 50-150 ms a frame standing and 150-300 ms walking, before and after alike.
- Not tested: any real phone, iOS Safari, a real network, a visible browser window on the owner's hardware. `tools/web_perf_probe.py` repeats these measurements.
- Owner, later the same day: do not keep the stepped warm-up; use the existing loading bar. warmup.gd, playtest.html and warmup_smoke.gd were restored to their previous versions. The phone layout fixes stay. The stepped warm-up entries above no longer describe the code, so the first-visit freeze is back to its earlier length.

## 2026-12-22 Web download split (branch work/perf-20261222)
- `tools/split_web_pack.py` (run by `tools/build_web.py`) moves later-region art out of `index.pck` into `packs/later-<sha256>.pck`, byte for byte. No art or look changes. The existing `packs/` system only carried weather and wardrobe extras, not chapter content.
- The page fetches that pack once the game is running; `scripts/later_pack.gd` mounts it. Continue reads "Continue (unpacking...)" until it has arrived, because a save may stand in a later region. New Journey is not held. A failed fetch retries.
- The build fails if the boot pack does not start headless on its own. A new later-region asset folder that is not in the script's list simply stays in the boot pack.
- Boot download (wasm + pck, gzip): about 132 MB before, 94 MB after. At a throttled 25 Mbps on localhost: 45 s before, 32-34 s after. The later pack is a further 38 MB in the background.
- This does not shorten the shader-compile freeze.
- Remeasured 2026-12-23 (same source, Quadro P3200 desktop Chromium, localhost, fresh profile each run, order rotated): no gain in freeze or time to playable from either the split or lighting option A. The machine was not idle: a Blender render (started by another job) and, late in the series, other agents' Godot tests and a Chrome session ran throughout, and every build got slower as load rose.

| Run group | unsplit ready / freeze (s) | split ready / freeze (s) | lights=4 ready / freeze (s) |
|---|---|---|---|
| 1 | 199 / 196 | 111 / 106 | 201 / 198 |
| 2 | 243 / 235 | 194 / 190 | 224 / 210 |
| 3 | 253 / 248 | 259 / 255 | 274 / 269 |
| 4 | 299 / 295 | 374 / 369 | 319 / 314 |
| median | 248 / 241 | 227 / 223 | 249 / 240 |

- The spread within one build (111-374 s) is far larger than any difference between builds. All builds linked 155 programs.
- Lighting proposal only, not applied: `rendering/limits/opengl/max_lights_per_object=4` looks nearly identical in Chimecross; adding `soft_shadow_filter_quality=1` slightly changes shadow edges. It has no measured load benefit.
- The web page passed no `--` before its arguments, so `--optional-packs=` and `--lite` were ignored there. Fixed in the release candidate below.

## 2026-12-23 Release candidate (branch release/candidate-20261223)
- Contents: the download split above, and web fixes: `--` before launch arguments (so `--lite` and `--optional-packs` now reach the game), optional packs no longer gzip-decompressed twice in the browser, the Chimecross arrival tour kept now that arguments arrive, a missing-sheet load error on one post-road resident, and errors from duplicated VFX anchors.
- Behaviour that changes on web: optional weather and wardrobe packs download and mount for the first time; `--lite` now applies for the Lite quality choice, low-memory machines and after an interrupted region travel (phones were already Lite in-game).
- Tested: native full run from a new save to the end (bow, bot input) COMPLETE; selftest 0 failures; local web export in headless desktop and Android-like Chromium. Not tested: a real phone, iOS Safari, a real network, Vercel compression.

## 2026-12-23 Writing approved (owner)
- The owner approved the PROPOSED writing then in staging, as is: the three witness cases, the activity puzzles and rhymes, and the new gear and keepsakes. Relayed by the coordinating session.
- Markers were dropped from the in-game writing in staging (scripts and story/PACING.md). Design documents under docs/story and companion kit numbers keep their markers.
- It does not cover writing added afterwards. New writing stays PROPOSED until the owner approves it.

## 2026-12-23 New quests and ending scene approved (owner)
- The owner approved the writing of the three quests with scenes (the long table, the night shift, the late scout) and the scene that follows the ending: integrate it into the game. Relayed by the coordinating session.
- Their markers were dropped. The field activities added after the earlier approval (rain gauges through watch horns) were not named and keep their marker.
- It does not cover writing added afterwards. New writing stays PROPOSED until the owner approves it.

## 2026-12-27 Owner decisions — Bellroot 120% World Tree Saga certification

Bellroot is the flagship; the immediate finish line is the entire five-chapter World Tree Saga, through the Great Plains ending and credits. Outer Realms development follows only after saga certification. Existing co-op and valid saves remain supported; certify the saga independently of future MMORPG expansion. Do not claim the hosted MMO is certified merely because the solo campaign passes.

- **Workflow:** Continuous hourly development waves with separate performance, narrative, combat and independent QA/visual-UX lanes. Each works in a clean isolated branch/worktree on a verified base, reserves disjoint paths, and supplies exact source and test receipts for staged integration. Do not reopen older paused/conflicting writers or alter an owner worktree. One coordinator maintains the existing master GDD, checklist and evidence; do not invent completion percentages or competing ledgers.
- **Performance:** small starter-region package; aim roughly 35 MB or less compressed initially while retaining the existing 110 MiB decoded budget and other hard gates. Stream exact original assets on demand and prefetch nearby destinations; use safe retries and preserve saves. Target smooth 60 FPS on supported devices and stable 30 FPS on modest phones. Measure actual cold/warm first-playable, sustained frame pacing, movement and touch. Require actual desktop and physical Android/iOS testing for those claims, not emulated viewports. Preserve original HD-2.5D style, bake lighter assets, unify HUD, menus, journal and accessibility, and improve ambience without increasing rendering cost.
- **Story:** preserve the established story bible and unresolved mysteries. Deepen character dialogue, regional quests, environmental clues, and optional cinematic moments in the existing world. New connective writing remains PROPOSED until the owner's explicit approval; no unapproved canon changes. No further region expansion in lieu of campaign quality.
- **Combat and progression:** all five callings must finish via earned progression, gear, skills and boss balance, preserving distinct playstyles and companion support. Fixtures are useful for testing but cannot substitute for an unassisted full campaign certification. Check choice-aware finale, save/recovery, repeatable interactions, control and accessibility.
- **Release:** autonomously build, test and stage pull requests, but obtain owner approval before each production promotion/main merge, preserve current production and valid saves. Verify exact integrated candidate, source/export provenance, real device and browser QA, attribution, backup/recovery and rollback readiness, then owner playtest and approval. Report meaningful completed milestones, tested PRs, and genuine blockers only. Stop this loop when all saga acceptance gates and final owner-approved release are verified, or the owner pauses; leave Outer Realms as a separate subsequent goal.

Recorded from the owner's nine explicit selections in the Dec. 27 19:06–19:09 MST studio interview. This supplements C01–C06 and their existing evidence in [the master roadmap](BELLROOT_MASTER_GDD_ROADMAP.md) and [milestone checklist](MILESTONE_CHECKLIST.md); it is not a new family of milestones or a release certification.
