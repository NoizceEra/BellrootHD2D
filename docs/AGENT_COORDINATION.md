# Agent coordination — read before claiming work

All agents (Ember lanes + studio agent) coordinate through GitHub: main is truth,
open PRs are claims. Before starting a slice: `git fetch`, `gh pr list`, check
recent main commits. Never touch files claimed by an open PR. Push branches
early; merge on green (selftest 0 failures); delete merged branches.

## Ember lanes (every 30 min, offset)
- Assets :15/:45 — ember/foundry-* — kits, population, decoration
- Placement/Perf :22/:52 — ember/placement-* — kit placement, baking, weight
- Story :00/:30 — ember/story-* — sequential backlog scenes
- QA/Systems :07/:37 — ember/qa-* — C04 perf, C02 web IV–V, selftest
- Multiplayer/MMORPG — ember/multiplayer-* — shared world, parties max 4,
  proximity EXP/loot + chat, recipes/crafting, AOI/stability (owner
  mandate 2026-12-18; server-authoritative rewards only, keep 2.5D)

## Shared state (retro snapshot, refreshed 2026-12-28 04:46)
- Main through #858 3245495a as of 2026-12-28 retro
  (since retro #851: 7 merges #852-#858, duplicates 0,
  direct-to-main 0, blocked/timeout 0 named, flakes 0
  new; coordination entries 7/7, same-PR ratchet on
  all 3 smoke-adding PRs #852/#853/#855).
  (snapshot retro-owned; FALLBACK: >20 PRs behind main,
  any merging lane may refresh ONLY this block.
  Quote numbers with as-of PR + main SHA.)
  Placement 100%, interiors 83/83, thin PLAN3 52/104
  (#857 b33; 21 PLAN rooms remain), colour 0, smoke
  files 737 (floor 734->737=actual; ratchet --json
  holds, regressions [] this retro).
  Kit 1349 GLBs avg maxima 36446B/718 tris, total
  1959 (#853 b28). Journal 1606 (wave83 #855);
  Dec 23 story slices 3-7 still uncounted -- story
  recount still owed, Story row provisional.
  Selftest 738 PASS/0 lane-reported (#858).
  Server 586/0/2skip (#858).
  Smoke matrix: COVERED_MIN=67, BATCH_MIN=44
  (#856 known-red trio into save_stream_qa; 626
  unbatched orphans, audit PASS this retro); CI
  wiring still workflow-scope blocked, lane-run only.
  Known-reds CLEARED #856: manual-input follow flake
  (physics-frame root cause) + combat_expansion_ui_
  save + renaissance_input repaired and batched.
  Known-reds remaining: MP live gap (prod solo/online
  off; server deploy + prod two-browser owed, MP owns)
  + stale claim #809 wave97 (recovery queue)
  + story recount.
  Board (QA denominator #580, canonical): Overall
  ~91/120 (mean of 5 rows excl. Multi), Assets
  ~102, Placed 100, Story ~72 provisional, Inside
  100, Perf/QA 80 held -- no denominator delta
  recorded, so no % move. Multi ~82% est merged-
  not-live basis #789 held (#854/#858 shield parity,
  prod online off). Unbased lane boards retired.
  Open claims: #859 foundry b29; drafts #838/#839/
  #840 (Dec 27-28); #809 stale; story w84 + QA
  dungeon-ui-gate branches in flight locally;
  stale drafts <=#44 are not claims. Next queued:
  story recount, QA orphan batch 4 + dungeon-ui
  gate, MP pull-view shield parity + deploy/live-
  verify, #809 recovery.
  gh via ~/workspace/tools/bin/gh works (system
  gh 401); gh pr create needs --base main explicit.
  Older counts below are history.
- lodge_interiors kit built AND placed in-room (#150): 12 props,
  2 per lodge (marsh/amber/glass/ember/star/root), keeper-trade
  specific; lodges no longer thin. Lean kit (avg 55.9KB/565 tris)
  pulled kit avg bytes back under the ratchet ledger max.
- hinterland_interiors batch 1 built AND placed in-room: 12 props,
  2 resident-trade props each in bramble_cabin/clover_pavilion/
  oldroot_shrine/moonreed_hut/shellsong_vault/tideglass_lodge
  (thin hinterland enrichment; lean avg 46.0KB/461 tris).
- hinterland_interiors_b2 built AND placed in-room: 12 props,
  4 resident-trade props each in aether_windhouse (Cirrus
  sailwright) / starweft_lens (Vesper sky observer) / nimbus_camp
  (Lark cartographer), lean avg 46.9KB/467 tris. Thin-room
  enrichment queue complete: 9/9 hinterland resident rooms.
  Kit audit after batch 2 + picture_book placed (#163) +
  plains_outerwatch placed (#169) + storm_crown batch 2 placed
  (Ember assets, 12 props east of the Storm Crown cross road):
  437/521 props placed (84%, incl. lumenwater_silt,
  rimeshelf batch 2, underroot_brass and orchard batch 2
  placed).
  Next assets slice: exterior
  placement queue kit or next Foundry kit; keep alternating
  interior audit for generic/repeated rooms.
- Placement queue: empty (vfx placed #243, animated 22:53 wave).
  (open_sky_bridge #129 placed at Great Plains bridgehead;
  willowmere_batch2 #230 placed in Reedmarsh south marsh).
  Placed: icons (#96), lebellia_charter (#93), lebellia_post (#105),
  lebellia_archive (#114), northwatch (#117), chimecross_interiors
  (#121, inside rooms), bell_tower_drought (#127, tower yard ring),
  willowmere_interiors (#133, inside 6 rooms, 2 props each),
  cloudgrove_interiors (#138, inside 9 rooms),
  lodge_interiors (#150, inside 6 lodge rooms, 2 props each),
  eastern_waystation (#143, Windgrass SE terrace + north roadside),
  cloudgrove_interiors_b2 + sunleaf_satellites (this PR, 24 props
  inside the final 9 rooms).
  chimecross_market placed (12 props, village market green +
  north garden wall), plains_outerwatch placed (12 props, Great
  Plains Outer Watch: road arch west gate, SW rest camp, NE
  bridgehead; arch feet colliders now rotate with yaw in
  story_kit_props), lumenwater_silt placed (12 props, Underroot
  Lumenwater: accord NW, lecterns E of spring, shelves/rack NE,
  perch/pipe SW, pool/wheel SE; smoke 484/0), underroot_brass
  placed (12 props across 7 Chapter IV Underroot regions:
  archive cradle/panel/valve, annex shelf arch, vault lantern
  row + promise plinth, refuge table + machine bench, landing
  muffled-bell post, accord planter + open perch, lumenwater
  glow basin; max 3/region streamed, smoke 303/0),
  orchard_boughs_batch2 placed (12 props in Orchard Boughs:
  blossom arch straddling cross road north end, north
  festival/work row, east market weigh/sorting, south cozy
  pie/wheelbarrow/cider/swing/fox stump; smoke 981/0).
  hollow_hand placed (12 props across 6 Chapter IV regions,
  #196), rootside_refuge placed (12 props in Rootside Refuge:
  north backdrop bunk/sconces, west tool wall/cloak rack, east
  cellar shelves/lumen barrel, south commons long table/soup
  hearth/rest mat/Preserve-Share table/notice pegboard/Chorling
  perch; smoke 570/0; Refuge is a streamed region, Inside stays
  83/83).
  weeping_roots_batch2 placed (12 props in Weeping Roots:
  north tall row reading nook/moss lanterns/message board/drip
  arch/rain gauge/cellar hatch, south cozy puddle stones/leaf
  bench/spore lamps/root bridge/fern planters/Chorling rain
  swing; smoke 688/0).
  wardrobe placed (12 props inside 6 Chimecross dressing rooms,
  2 each: sunleaf_tailor cloak rack + festival sash, inn rain
  cape + boots, store hat stand + scarf carousel,
  bellkeeper_cottage Chorling cloak perch + glove tree, brewery
  apron rail + mitten basket, mill belt table + shawl frame;
  room-streamed, smoke 292/0).
  four_bells_homecoming placed (12 props in Chimecross: SW
  celebration green outside Roots Gate west of mill pond with
  chorus risers/bell stands centrepiece/stepping stones, garland
  arch over west arrival path, lantern choir perch + polishing
  bench west, feast table north garden, banner poles + lantern
  ring north square, memory tree + root-heart north garden quiet
  corners, Chorling chorus perch outside north wall; clear of
  wren_epilogue nook #212; smoke 837/0).
  open_sky_bridge placed (12 props in Great Plains east
  bridgehead: wide deck + answering pylon + rail lantern post
  + dawn beacon north skyline, horizon other-trees + floating
  islet north edge, three ally standards + open Chorling perch
  + planter barricade + bell-defence chime frame south-east
  muster green; bridge-defence prompt/road/east gate clear;
  smoke 467/0).
  willowmere_batch2 placed (12 props in Reedmarsh south marsh:
  turtle/frog-choir/dock on west pond shores, moss bell buoy on
  middle pond, heron perch east pond, open Chorling swing east
  bank, bench/weaver/peat-tea west-bank group, lantern row east
  of cross road, dew gate west threshold + owl arch east
  threshold feet-only; roads/waystone/door/spawns clear;
  smoke 597/0).
  fogwood_batch3 placed (12 props in Fogwood: north tall
  row dew gate/reading nook/spore cluster/moss bell arch/
  mist frame/open Chorling perch, south low row puddle
  basin/signpost/tea table/frog choir/reeds/buoy post;
  roads/pond/wave1/wave2 clear, feet-only arch colliders,
  no new lights; smoke 573/0).
  Kit audit 2026-12-18: 545/557 props placed (98%, after
  willowmere_batch2 #238 + fogwood_batch3); vfx placed #243
  (557/557 then; ledger now 593 kit GLBs, placement 100%).
  Next placement: vfx anchor/animate (not frozen scenery),
  alternating interior audit (Inside 83/83).
  Placement/perf 2026-12-18 21:22: settlement attach families
  (town_daily_life/hamlet_gardens/regional_festivals/
  settlement_quiet_corner/town_commons/town_domestic_courts/
  lebellia_ward_life) wrapper meshes range-culled 62m/40m Lite
  (+6 margin); 295 meshes in smoke census, census floor 65->80.
  Interior thin-room audit same wave: no generic-only rooms
  (83/83 defensible); thinnest = 1 bespoke GLB: smithy,
  dewdrift, cloudbell, throne, driftglass, moonweave_reading,
  silverwind_herbarium, bramble/sky/fen rootways. Next interior
  slice: Cloudgrove six (dewdrift/cloudbell/throne/driftglass/
  moonweave_reading/silverwind_herbarium) +2 area props each —
  no unplaced GLBs exist, so new cloudgrove_interiors_b3 kit or
  second-instance regional GLBs; rootways after.
  CLAIM 2026-12-18 21:52 placement: smithy + bramble/sky/fen
  rootways +2 second-instance area props each (thin-room file);
  Cloudgrove six claimed by assets cloudgrove_b3, untouched.
  Placement/perf 2026-12-18 21:52: smithy (bell mould rack +
  polishing bench) and bramble/sky/fen rootways (endpoint-trade
  pairs) enriched +2 each via scripts/thin_room_interior_props.gd;
  Inside stays 83/83, thinnest remaining = Cloudgrove six (assets
  b3 in flight). Next perf slice: settlement_fauna range cull
  (15-21 meshes/region, named root, merge-safe; hinterland_
  merchants wrappers are dead code, nothing to cull there).
  Placement/perf 2026-12-18 22:22: settlement_fauna critter parts
  range-culled 48m/32m Lite (+6; <0.4m, animate only within 25m),
  15-21 meshes/region std, census floor 82->83. Next: vfx kit
  anchor/animate (only unplaced kit, 12/12) alternating interior
  audit; Cloudgrove six landed b3 (#257), thinnest re-audit due.
  CLAIM 2026-12-18 22:53 placement: vfx anchor motion (12 placed
  #243, static) — slow Y spin + base pulse driver, reduced-motion
  + range gated; scenery.gd VFX rows + new driver + smoke.
  Placement/perf 2026-12-18 22:53: all 12 vfx anchors animated via
  scripts/vfx_anchor_motion.gd (spin 0.10-0.35 rad/s, lantern sway,
  +-3.5% base pulse; reduced-motion reset, frozen past 64m, Lite
  tick 0.125s; transform-only, no new draws/lights). Anchor fixes:
  ember swirl off forge heart -> (189,10.5), lantern halo off
  river -> (4,-13). Interior thin-room re-audit same wave (PLAN
  GLB census, 140 instances/51 rooms): no 1-GLB rooms remain;
  thinnest = 2 GLBs x27 (lodges 6, Lebellia civic b2 6, Willowmere
  6, hinterland 6, Cloudgrove perch/kitefen/zephyr); observatory +
  posthouse 0 PLAN GLBs (record/furniture only). Next interior
  slice: observatory/posthouse/perch/kitefen/zephyr +2 second
  instances each via thin_room_interior_props.gd; then lodges
  batch. Inside stays 83/83.
  Placement 2026-12-21 thin-room batch 3: store/brewery/mill/
  netmender/reedwatch_house/amber_seedbank +2 second-instance
  area props each (12, no new bytes; lodges already 4 bespoke
  each via b1+b2, observatory/posthouse/perch/kitefen/zephyr
  done batch 2). Inside stays 83/83 uniquely dressed. Next
  interior slice: throne/dewdrift/cloudbell/driftglass/
  moonweave_reading/silverwind_herbarium (3 bespoke each) +2.
  Placement 2026-12-21 thin-room batch 4: throne/dewdrift/
  cloudbell/driftglass/moonweave_reading/silverwind_herbarium
  +2 second-instance area props each (12, no new bytes;
  banner/perch-stand, planter/skydew-still, bell-lantern/
  chimes, route-board/correspondence, drying-rack/quill,
  wind-chart/crates). Inside stays 83/83 uniquely dressed.
  Next interior slice: re-audit thinnest tier (4 bespoke each).
  Placement 2026-12-21 thin-room batch 5: six lodges (4 bespoke
  each) +2 second-instance area props each on south side walls
  (12, no new bytes; Willowmere rooms assets-claimed, untouched).
  Inside stays 83/83 uniquely dressed. Next interior slice:
  hinterland resident six / Lebellia civic six (4 bespoke each).
  Placement claim 2026-12-21 thin-room batch 6
  (ember/placement-thin-rooms-b6-20261221): hinterland resident
  six +2 second-instance area props each via
  thin_room_interior_props.gd; Lebellia civic six next.
  Placement 2026-12-21 thin-room batch 6: hinterland resident
  six (bramble_cabin/clover_pavilion/oldroot_shrine/
  moonreed_hut/shellsong_vault/tideglass_lodge, 4 bespoke
  each) +2 second-instance area props each (12, no new bytes;
  south side walls, clover SW/SE corners past beds, archive
  north centres; b3 south pair/resident/grate clear). Inside
  stays 83/83 uniquely dressed. Next interior slice: Lebellia
  civic six (4 bespoke each; south patterns blocked by b2/b3,
  use north-wall flanks +-2.9,-3.85) / Cloudgrove trio
  aether/starweft/nimbus (4 bespoke each).
  Duplicate Ember rimeshelf placement (timed-out 17:00 run)
  was NOT landed over #184; patch archived in Ember goal
  hidden_files (rimeshelf-batch2-ember-duplicate-20261218).
- PR #44 checked 2026-12-18: distinct civic props, zero path overlap
  with lebellia_archive kit; still unplaced, bloom cart 456KB needs perf review.
- Story bible: PR #43. Perf long pole ~42%; texture compression is top win.
- QA: run_smokes exit-2 SKIP hole closed; web vfx essential set is explicit
  (tools/export_filter_audit.py, 25 effects/13.6MiB); 11 dead ambience OGGs
  excluded (2.36MiB). rootwild (151/0) + lebellia_arrival_film (16/16)
  repaired; scenery.mesh_of null-colour guard (was 33 SCRIPT ERRORs/run).
  sky_isles repaired (724/0): story-kit hook (#56) wrapper was unknown to
  the smoke (budget 7/14, story branch 6 lite/12 std rim props); Dec 17
  satellite failures were a separate real bug already fixed in 0725389d.
  Texture payload: lossy/VRAM measured and rejected (lossless .ctex
  already beats WebP q85 for capital_pixel/enemies/heroes); 85
  byte-identical art/layers sheets now ship once via look.gd
  LAYER_ALIASES + preset exclusions (~3.4 MiB .ctex), guarded by
  export_filter_audit. lebellia_royal_wardrobe_smoke repaired (674/0):
  rat guard intentionally resolves to the Blender-baked
  capital_pixel/roam_lebellia_guard_rat atlas (800x640, 10 cols clamped),
  smoke now expects that contract like lebellia_rat_bake_smoke (3383/0).
  capital_pixel/underroot .import pinned (216 sidecars: 128+87 PNG +
  quiet_roots.ogg, uniform lossless/no-mip, UIDs unique);
  export_filter_audit guards both dirs. All shipped PNGs now pinned:
  last 512 sidecars (storybook 220, icons 74, layers 71, enemies 25,
  heroes 21, crownlands 27, rest scattered; field_wardrobe +
  capital_species_3d are web-excluded, not shipped) uniform
  lossless/no-mip, UIDs unique; export_filter_audit now fails any
  shipped PNG missing a sidecar or gaining mipmaps (1417/1417).
  All shipped audio now pinned: last 89 sidecars (45 WAV + 44 OGG
  of 98 shipped; 11 dead ambience + living_world/audio excluded)
  uniform defaults (WAV compress/mode=2 + loop_mode=0, OGG
  loop=false, runtime looping in sfx.gd), UIDs unique;
  export_filter_audit fails any shipped WAV/OGG missing a sidecar
  or drifting (98/98, 18/18 tests).
  All shipped GLBs now pinned: last 389 sidecars (of 928 shipped,
  all outside art/models/; 123 excluded capital_species_3d +
  living_world/models need none) Godot-generated, params identical
  to the 511 tracked art/models sidecars, UIDs unique;
  export_filter_audit fails any shipped GLB missing a sidecar or
  drifting from generate_lods/create_shadow_meshes/animation
  import (928/928, 21/21 tests). Every shipped asset class (PNG,
  audio, GLB) now has a tracked .import.
  All shipped fonts now pinned: last 3 sidecars (Briarhand-Bold/
  Regular + _base_regular; 5/5 shipped TTFs uniform antialiasing/
  hinting/subpixel/compress, no MSDF, UIDs unique);
  export_filter_audit fails any shipped TTF missing a sidecar or
  drifting (24/24 tests). Source-only _base_bold.ttf excluded
  from web preset (-113,916 dead bytes; build_briarhand.py reads
  it from disk); art/fonts/OFL.txt include-filtered so the licence
  ships. Audit also caught orchard_boughs_batch2 merged without
  GLB sidecars: 12 Godot-generated sidecars pinned (952/952).
  Every importable shipped class (PNG/audio/GLB/TTF) now pinned.
  C02 gate analysis 2026-12-18: Ch IV-V hard-gated native-QA-only
  (routes.gd/great_plains_story.gd web ban + isolated save root);
  8 raw load_from_file(globalize_path) sites break in any export;
  art/underroot ships dead under all_resources. Hushbell raw
  loads -> ResourceLoader (tex() was a live web bug: Plains rooms
  rendered flat tint; echo sprite shared one texture now) +
  shrink-only raw-load census in export_filter_audit. Census
  6 -> 2 (2026-12-18 QA): enemy deep+regional sheets, arsenal
  icons, deep_regions art -> ResourceLoader (standard shares the
  imported texture, Lite resizes a get_image() copy; missing deep
  sheet falls back to imp); raw_load_resource_smoke 35/0 standard
  + Lite. Census 2 -> 0 (2026-12-18 QA): journey ogg via
  ResourceLoader duplicated before loop=true (shared cached stream
  stays loop=false, smoke-asserted), online_visual pre-import raw
  fallback deleted (pinned imports; null = missing sheet warning);
  RAW_LOAD_ALLOWLIST empty, any new raw load fails the audit;
  raw_load_resource_smoke 39/0, underroot_journey 391/0. No raw
  filesystem asset loads remain in scripts/; no gate flips without
  owner call.
  Dead payload excluded (2026-12-18 QA): cloudgrove_scholars GLBs
  (2.49 MiB, no loader), scorpion/treant/yeti sheets (0.40, no kind
  ids), turtle festival/rain sheets (0.23, missed owl twins) =
  3.12 MiB out of the web bundle; DEAD_EXCLUDED in
  export_filter_audit fails if an exclusion drops or a token
  reappears in scripts/ (32/32 tests). Shipped now 1411 PNG /
  956 GLB. NOT excluded: art/underroot 4.07 MiB (web-gated Ch IV-V;
  C02 flip is owner call, needs it shipped) and 5 unplaced kits
  3.42 MiB (placement queue; exclusion risks silent vanish).
  C02 gate analysis 2026-12-18: Ch IV-V triple-locked native-QA
  (routes/plains web bans + charter preview + save-strip); smallest
  safe next slice = single campaign_enabled() policy predicate,
  zero behavior change, flip stays one owner line.
  Next QA: campaign_enabled() predicate / texture compression.
  Post-C02-flip audit 2026-12-18 (QA): no excluded-but-needed campaign
  assets in web preset (499 script literals + dynamic constructions
  checked); shared_encounter_view deep-foe art now via
  campaign_policy.deep_combat_enabled(). Stale-smoke repair: bark/
  hidden-places/root-network LIST==53 -> append-only >=53 (now 83),
  MockPlayer gained class_id/level/build (trial sync SCRIPT ERRORs).
  Draw-call re-measure needs non-headless --shot --fogwood (no headless
  tool; opt lane census #227 covers it). hinterland_environment_smoke
  repaired (152/0): Willowmere districts assert bespoke marsh
  centrepieces (moon_basin/shell_cairn/mirror_pool) + heritage skipped,
  not shared district props. Dead hero variants excluded (QA
  2026-12-18): 10 unwired beetle_brindle/mouse_tuck/
  salamander_marl base+wearable sheets, 1.05 MiB, DEAD_EXCLUDED
  (exact patterns, never species wildcards -- plain sheets live;
  _base sheets still read by dev render tooling, keep in repo) +
  owl_archivist_festival guarded. Census guards extended:
  shipped art/heroes sheet named in no script/content JSON fails;
  REQUIRED_INCLUDES fails if content/vfx JSON or OFL.txt include
  drops/matches nothing (web-only silent break). Raw-buffer
  census closed (QA 2026-12-18): only 2 load_png_from_buffer
  sites in scripts/ (look.gd wardrobe, pixelfx.gd ambient VFX),
  both reading runtime-mounted optional packs under
  res://bellroot_optional/ (raw PNGs in downloaded .pck, no
  imported resource; look.gd regional sheets native-only behind
  not OS.has_feature("web"), ResourceLoader on web) -- web-safe
  by design, graceful absence unmounted. RAW_BUFFER_ALLOWLIST
  shrink-only census (4 tokens/2 files) + guard invariants in
  export_filter_audit fail any new raw-buffer load, optional
  prefix leaving bellroot_optional/, or native-only gate drop.
  Non-importable classes guarded (QA 2026-12-18): OGV arrival
  film + 5 baked .res + fonts source-only exact-path allowlist
  (stale/unreferenced entries fail; .res BAKED loader pattern
  guard-checked); shipped JSON/TXT must match include_filter.
  103 dead provenance JSONs (96 manifests + ambience/civic
  reports + hero manifests, 0.48 MiB) excluded by pattern --
  new kits' MANIFEST.json stays out automatically, do not
  re-include; 2 dead content JSONs (lebellia_armory,
  lebellia_citizen_variants) DEAD_EXCLUDED; discord-bot/* +
  vercel.json excluded (root JSON defaulted in too). Audit
  48/48 tests. Every shipped class now classified.
  Next QA: orchard/roots draw-call slice (2338/1983 vs 400
  budget, #255; only Fogwood in ledger) / systems % basis
  audit (~71% has no denominator).
  Orchard/roots draw slice done (QA 2026-12-18): _prop GLBs were
  multi-node unculled (fruit_tree 75 nodes/7 mats, arch 72/4,
  bell_tower 97/8); StaticBatch.merged_prop_mesh joins opaque prop
  GLBs to one surface/material (cached/shared, refuses scripted/
  transparent scenes), _prop range-culls 58m+6 (bell tower far
  exempt). Runtime --shot: orchard draws 2340 -> 1278 (-45%),
  roots 1444 (was 1983 at #255); still >400 budget. New
  tools/draw_spot_census.gd breaks a spot down by family/band.
  Next QA: Fogwood profile breakdown (1035) via draw_spot_census
  / systems % basis audit.
  Fogwood profile done (QA 2026-12-18): census family attribution
  fixed (mesh-path families, AABB frustum, authored viewport,
  teleport streaming snap). Fogwood runtime 514 draws/179556 prims
  (ledger max 1035 -> 514; #277 join had halved it). Far-unculled
  breakdown found region_vistas scenic models = last raw multi-node
  GLB placer (36 models, arch 72 nodes x2, unculled/shadow-on);
  now joined + 58m+6 cull + shadow off, smoke 249/0, census floors
  92/112. Roots 1444/745k prims, orchard 1278/707k unchanged.
  Systems % audit: no denominator (seed 60); honest Perf index
  mean min(120,120*400/draws) over frozen spots ~= 39/120.
  Next QA: roots/orchard prims (flora MultiMesh tri count) /
  pre-foundry scatter surface collapse in mesh_of (willow 5->2).
  Scatter slice done (QA 2026-12-18): mesh_of collapses pre-foundry
  non-emissive surfaces into one vertex-colour surface (willow 5->2,
  fern/mossy_rock 2->1, great_trunk 4->2, windmill 5->2; emissive
  verbatim — StandardMaterial cannot emit from vertex colour;
  import-generated tangents must be preserved or collapse bails).
  Flowers rebuilt lean 1064 -> 350 tris (disc/eye/leaf heads; they
  were ~75% of roots authored prims with shrooms). Census gains
  prim attribution. Runtime: roots 1385/594688, orchard
  1233/456262, fogwood 468/153784; ledger maxima tightened +
  roots/orchard prim maxima added. Smoke 300/0 + 249/0, selftest
  609/0. Next QA: lean shroom variant for tiny flora scale (984
  tris at 0.18-0.38 scale in roots/fogwood) / blossom-gold-snow
  emissive-leaf merge via shader with dither fade.
- Every wave reports to owner with pictures + % board. Target 120%.

## Interior audit (2026-12-18, owner mandate: unique area-specific rooms)
- Inside: 74/83 uniquely dressed (89%) after cloudgrove_interiors
  placed in perch/dewdrift/cloudbell/kitefen/zephyr/driftglass/
  moonweave_reading/silverwind_herbarium/throne (all 9 newly
  counted). Counted: room/region detail layer beyond generic kind
  furniture.
- Done: Lebellia 11/11, lodges 6/6 (enriched, lodge_interiors
  2 keeper-trade props each), bark 9/9,
  Cloudgrove bespoke 18, hinterland 9 (thin), Chimecross 6/7,
  Willowmere 6/6.
- Queue: place cloudgrove_interiors_b2 (guild/reeve/netmender)
  + sunleaf_satellites (sunleaf_tailor/reedwatch_house/
  amber_seedbank/bramble_rootway/sky_rootway/fen_rootway);
  then audit thin hinterland for enrichment.
- Placement slices alternate interior/exterior until queue clears.
  Dress inside 12x9 footprint, stream with room, shared vertex-colour
  material, no new lights, keep entry/rest/counter/chest/inspect spots,
  NPC discs and camera line clear; room smoke + selftest 0 failures.

## Colour + optimization lane (studio agent, owner request 2026-12-18)
- `opt/*` branches: vertex-colour/material correctness, shared materials,
  visibility culling, meshopt/texture/audio weight, draw-call budgets.
  See docs/COLOR_AND_OPTIMIZATION.md. Foundry kits: colour is COLOR_0-only;
  scenery.mesh_of() assigns the shared vertex-colour material — new
  placement paths must do the same (or use lebellia_environment shader).

## Interior queue (owner mandate 2026-12-18)
- Area-specific interior kits/population at least every other assets
  slice until all 83 rooms uniquely dressed; no generic copy-paste.
- Done: chimecross_interiors placed (#121); willowmere_interiors
  placed inside the six Willowmere rooms (#133);
  cloudgrove_interiors batch 1 placed (#138) in nine Cloudgrove
  early sky rooms (guild/reeve/netmender batch 2 kit merged #141).
  sunleaf_satellites built for sunleaf_tailor/reedwatch_house/
  amber_seedbank + bramble/sky/fen rootways; batch 2 +
  sunleaf_satellites placed. Inside audit: 83/83 (100%).
  Thin-room enrichment: hinterland batch 1 (6 rooms) + batch 2
  Cloudgrove trio (3 rooms, 4 props each) placed; queue complete.
  lebellia_civic_interiors_b2 built AND placed in-room (Ember assets
  21:15): 12 lean props (avg 35.3KB/697 tris), 2 keeper-trade props
  each in lebellia_court/exchangehall/foundry/conservatory/
  embassyhall/freighthall; docs/LEBELLIA_CIVIC_INTERIORS_B2_KIT.md.
  Next interior batch: lebellia civic b3 (observatory + posthouse),
  alternating exterior/interior audit (Inside 83/83, placement 100%
  after #243; new kit placed in-slice keeps it 100%).
  cloudgrove_interiors_b3 built AND placed in-room (Ember assets
  21:45): 12 lean props (avg 27.2KB/586 tris), 2 area-specific
  props each in dewdrift/cloudbell/throne/driftglass/
  moonweave_reading/silverwind_herbarium (thinnest-room audit
  #252); docs/CLOUDGROVE_INTERIORS_B3_KIT.md. Placement 581/581
  (100%), Inside 83/83. Next interior slice: rootways
  bramble/sky/fen + smithy, then lebellia civic b3.
  CLAIM 2026-12-18 22:15 assets: willowmere_interiors_b2 for the
  six Willowmere rooms (willow_reedmarket/willow_archive/
  willow_row_reed/willow_row_heron/willow_quay_hut/
  willow_sedge_kiosk), next thinnest set at 2 bespoke GLBs each
  after cloudgrove b3 (#257) + smithy/rootways (#259); 12 new
  area props built + placed in-room same slice.
  willowmere_interiors_b2 built AND placed in-room (Ember assets
  22:15): 12 lean props (avg 29.5KB/593 tris), 2 area-specific
  props each in the six Willowmere rooms above;
  docs/WILLOWMERE_INTERIORS_B2_KIT.md. Placement 605/605 (100%),
  Inside 83/83. Next interior slice: lodge interiors b2 (six
  lodges at 2 bespoke each) or lebellia civic b3 (observatory +
  posthouse).
  CLAIM 2026-12-18 23:01 assets: lodge_interiors_b2 for the six
  lodges (lodge_marsh/lodge_amber/lodge_glass/lodge_ember/
  lodge_star/lodge_root), thinnest set at 2 bespoke GLBs each
  after willowmere b2 (#271); 12 new area props built + placed
  in-room same slice.
  lodge_interiors_b2 built AND placed in-room (Ember assets
  23:01): 12 lean props (avg 28.0KB/559 tris), 2 keeper/guest
  props each in the six lodges above, south wall flanking entry;
  docs/LODGE_INTERIORS_B2_KIT.md. Placement 629/629 (100%),
  Inside 83/83. Next interior slice: lebellia civic b3
  (observatory + posthouse) or chimecross b2 audit.
  CLAIM 2026-12-18 23:22 placement: thin-room batch 2 —
  lebellia_observatory + lebellia_posthouse (0 PLAN GLBs) and
  perch/kitefen/zephyr (2 each) +2 second-instance area props
  each via scripts/thin_room_interior_props.gd; no new kit.
  Placement/perf 2026-12-18 23:22: thin-room batch 2 done —
  observatory star chart desk + lens telescope, posthouse
  sorting table + parcel scale counter, perch owl perch
  cluster + open Chorling perch, kitefen sail pattern frame +
  wind vane bench, zephyr sky chart easel + lens cradle
  (10 second-instance props, room-streamed, +2 draws/room,
  no new bytes/lights). Inside stays 83/83, placement
  629/629. Next interior slice: chimecross b2 audit or
  hinterland 2-GLB rooms; civic b3 no longer needed for
  observatory/posthouse. Next perf: range-cull next family
  after settlement/fauna (Fogwood = QA claim).
  CLAIM 2026-12-18 23:25 assets: hinterland_interiors_b3 for
  the six batch-1 hinterland resident rooms (bramble_cabin/
  clover_pavilion/oldroot_shrine/moonreed_hut/shellsong_vault/
  tideglass_lodge), thinnest set at 2 bespoke GLBs each after
  lodge b2 (#280); 12 new resident-trade props built + placed
  in-room same slice. Lebellia civic b2 + thin-rooms2 claimed
  elsewhere, untouched.
  hinterland_interiors_b3 built AND placed in-room (Ember assets
  23:25): 12 lean props (avg 26.1KB/500 tris), 2 resident/
  chorling-trade props each in the six rooms above, south wall
  flanking entry; docs/HINTERLAND_INTERIORS_B3_KIT.md. Placement
  641/641 (100%), Inside 83/83. Next interior slice: lebellia
  civic b3 (observatory + posthouse) or chimecross b2 audit.
  CLAIM 2026-12-19 00:04 assets: lebellia_civic_interiors_b3
  for the six batch-2 civic rooms (lebellia_court/
  lebellia_exchangehall/lebellia_foundry/lebellia_conservatory/
  lebellia_embassyhall/lebellia_freighthall), 2 bespoke GLBs
  each; 12 new keeper/inspect-text props built + placed in-room
  same slice, south wall flanking entry. Observatory/posthouse
  already dressed by thin-room batch 2, untouched.
  lebellia_civic_interiors_b3 built AND placed in-room (Ember
  assets 00:04): 12 lean props (avg 24.6KB/473 tris), 2 keeper/
  inspect-text props each in the six rooms above, south wall
  flanking entry; docs/LEBELLIA_CIVIC_INTERIORS_B3_KIT.md.
  Placement 653/653 (100%), Inside 83/83, smoke 352/0, selftest
  609/0. Next interior slice: chimecross b2 audit.
  CLAIM 2026-12-19 00:45 assets: lebellia_civic_interiors_b4
  for lebellia_hearth/lebellia_guildhall/lebellia_archive, the
  three capital rooms with zero bespoke GLBs (code furniture
  only); 12 new keeper props (4 per room) built + placed
  in-room same slice. Chimecross thin rooms claimed by
  placement thin-rooms b3, untouched.
  lebellia_civic_interiors_b4 built AND placed in-room (Ember
  assets 00:45): 12 lean props (avg 23.4KB/464 tris), 4 keeper/
  inspect-text props each in lebellia_hearth/lebellia_guildhall/
  lebellia_archive; docs/LEBELLIA_CIVIC_INTERIORS_B4_KIT.md.
  Placement 677/677 (100%), Inside 83/83, smoke 458/0, selftest
  609/0. Next interior slice: chimecross b2 audit (smithy/
  tailor thinnest) or bark-cavern enrichment.
  CLAIM 2026-12-19 01:05 placement/perf: hinterland domicile
  range-cull — 9 resident buildings (91 meshes) in
  hinterland_architecture.exterior() cull 62m/40m Lite +6,
  census floor 94->95 + guard, smoke asserts per mesh. Thin-
  rooms b3 (chimecross) untouched. Next perf: frontier
  region-root small meshes (Plains/Windgrass) or hushbell
  Label3D cull; next interior: chimecross b2 audit.
  Placement/perf 2026-12-19 01:05: domicile cull done —
  smoke 846/0, selftest 609/0, SCRIPT ERROR 0, census 95/95,
  shot tools/hinterland_domiciles_shot.gd. Inside 83/83,
  placement 677/677 held (no new GLBs, no new draws/lights).

## Vercel deploy throttle (owner-approved 2026-12-18)
- Hourly merges exhausted the free-tier Vercel build rate limit
  ("Deployment rate limited — retry in 24 hours", 2026-12-18), so
  Git deploys are now opt-in: `vercel.json` `ignoreCommand` skips
  the build (exit 0) unless the HEAD commit SUBJECT contains the
  literal marker `[deploy]`, in which case it builds (exit 1).
- Waves merge to main freely; merging no longer deploys. To ship a
  batch release, land a commit whose subject contains `[deploy]`
  (e.g. `Release: batch wave merges [deploy]`) — an empty commit is
  fine. Only the subject line counts, so mentioning the marker in a
  PR body/commit body does not trigger a build.
- Batch releases: prefer one `[deploy]` commit per play session/day
  over per-wave deploys to conserve the build quota.

## Recursive improvement ratchet (owner request 2026-12-18, all lanes)
- Every wave (Ember + studio): measure vs `docs/quality-ledger.json`
  (`python3 tools/quality_ratchet.py`), improve the lowest-scoring
  dimension or any regression beyond new content, lock the gain with
  a smoke/audit, update the ledger (`--update` + history entry).
  Full loop: `docs/RECURSIVE_IMPROVEMENT.md`.
- Merge rule: no silent regression of a tracked metric — explicit
  regression note in PR + ledger history, or it does not merge.
- Weakest at seed: draw calls (Fogwood 1042 vs 400 budget), systems
  ~60%/120%, placement coverage 66%.

## Multiplayer lane queue (2026-12-18)
- Done: party proximity EXP/loot sharing on encounter defeat — reward only
  within 22u of the server-side defeat point (Nearby-chat radius), anchored
  by a contributor active within 30s; nearby party members (max 4) share,
  far/stale/AFK contributors and far party members get nothing. Defeat
  context is required by awardDefeat so proximity cannot be bypassed.
- Live alpha verified 2026-12-18 19:06 MST: Render bellroot-coop-alpha
  deployed main 6c26b0f2 (dep-dciuckgn74is73a1crtg), /health 200 with
  matching commit, PUBLIC_WORLD_ENABLED=true with OIDC + DATABASE_URL
  wired (welcome features include oidc_identity_v1/character_storage_v1).
  Two-client live check PASS (test/remote_party_chat_check.js, proxy-aware):
  /world welcome chimecross#1 cap 30, nearby (22u) chat, party invite/accept
  (2 members, inviter leader), party chat, world chat with forged name
  rejected (server identity), party_leave; /ws join without ticket refused
  invalid_join. Web client still isolated (worldEndpoint='', soloQA=true,
  bellroot.fun release 2026.12.13-rc.1 world_endpoint="") — reconnect is
  the QA lane's ember/qa-c02-web-flip-20261218 claim; server side is ready
  for it. Two-browser acceptance still open until that flip lands+deploys.
- Load slice 2026-12-18 (ember/multiplayer-transport-dedupe-20261218):
  movement dedupe (idle 2.5s resync now free), congestion-retain batch,
  movement/critical byte counters -> ops_metrics, negotiated
  permessage-deflate threshold 256 level 1 both sockets (~-58% on a
  29-entry batch; verify negotiation in two-browser test). Measured
  worst case 30 clients all-visible all-moving 10Hz: ~140KB/s aggregate
  pre-deflate (~4.7KB/s/client); idle ~0 after first delivery. Free
  Render stays until consistent players: paid/scale triggers = sustained
  >20 concurrent, slow_disconnects>0 regularly, or movement_bytes
  >1MB/s sustained. QA c02 flip still owns client auto-connect;
  two-browser acceptance after it lands+deploys. Live /health 19:26 MST
  still commit 6c26b0f2 (deploy behind main). Then recipient-side block.
- Moderation slice 2026-12-18 (ember/multiplayer-recipient-block-20261218):
  chat block is now directional recipient-side for world/nearby/party/guild
  + history (blocker stops receiving the blocked account; blocker is not
  silenced for others, blocked party is not signalled; party invite/trade
  stay mutual). Per-peer blockedAccounts/mutedAccounts cached at
  join/character-select, refreshed on block/unblock, so delivery has no
  per-message DB query and no sender-lookup fail-open. Account-keyed
  durable mute via schema 012_social_mutes (NOT applied to production;
  server probes and degrades to session mute until it is, with the usual
  backup/restricted-role checks). Cache staleness bound: a block created
  from another session while the blocker is online here applies at next
  join/refresh.
- Bell/dungeon payout gate 2026-12-18 (ember/multiplayer-bell-dungeon-
  recency-20261218): Harmony Bell pays only ringers still within 22u of
  the bell at completion (context required, fail-closed; ring-and-leave
  no longer collects). Dungeon clears (Underroot + Fen, shared code)
  pay only members who struck/supported within 30s of the final blow
  (dodge refreshes an existing contributor; downed-at-clear gets a 60s
  window; one-hit-then-AFK pays 0). Payout-failure retry reuses the
  earned snapshot from clear time, ungated. Server 319/0/2skip.
- Exploration/mystery rewards 2026-12-18 (ember/multiplayer-exploration-
  mystery-20261218): 17 server landmarks across chimecross/cloudgrove/
  reedmarsh/fen/lebellia (gather sites + far corners/quarters, all
  standable-verified, none within discovery radius 4u of spawn — nearest
  4.8u). Ticker checks authoritative input_v1 position every 500ms
  (never legacy/home/dungeon-locked); first arrival pays XP 12/18/24
  once per character ever via deterministic explore:<id> receipt,
  duplicate silent, guests session-only, coins 0. No client claim
  message exists. Feature flag exploration_discovery_v1; client toast
  "Discovered <name>". Audit: no durable-XP exploit; direct-join map
  choice remains ungated (pre-existing). Server 324/0/2skip, selftest
  609/0. Landmark ids are permanent — renaming re-awards.
- Batch crafting 2026-12-18 (ember/multiplayer-m33-crafting-followup-
  20261218): craft quantity 1-10 validated fail-closed
  (economy_invalid_quantity; previously quantity was silently ignored
  while entering the receipt signature). Materials, coins and profession
  training scale exactly as N sequential crafts, atomically in one
  transaction/receipt; result carries crafted:{item_id,quantity}.
  Discovery/mastery/calling gates unchanged and checked before costs.
  Field Satchel batch SpinBox with quantity-scaled costs/availability.
  No schema migration. Audit-ranked next M33 gaps: salvage sink,
  other-calling commissions, silent recipe learning (no toast).
- Next: M33 salvage sink or other-calling commissions; two-
  browser acceptance after Vercel quota/deploy. Full-world multiplayer,
  production accounts/DB and two-browser acceptance remain open —
  local tests are not production readiness; merged is not live.

## Retro 2026-12-18 (self-recursion lane, main through #204)
Snapshot: 149 PRs merged since 2026-12-18 00:00 MST (all agents);
placement 473/533 (89%), interiors 83/83 (100%), raw-load census 0
(#192/#198/#201), every shipped PNG/audio/GLB/TTF .import pinned
(#162/#170/#182/#188), smoke files 395, kit avg 48828 B / 966 tris,
colour failures 0. Multiplayer: party cap 4 + Nearby chat 22u +
proximity party EXP/loot with anti-AFK gate (#204); full-world,
production accounts/DB, two-browser acceptance still open.
Duplicates today: 4 incidents (stormcrown #173 closed, rimeshelf
duplicate not landed over #184/#191, orchard/hollow foundry slice
discarded #195/#196, weeping-roots duplicate patch archived).
None double-placed, but each burned a lane run.

### Claim-before-build checklist (retro rule, all lanes)
Duplicates kept happening after the lesson was written, so it is
now a checklist, not advice. Before building any slice:
1. `git fetch`; `gh pr list` (open PRs are claims); check recent
   `git log origin/main --oneline -30` for the kit/region/backlog
   number you are about to touch.
2. Grep this file for the kit/region name — if a placement/queue
   line already names it placed or claimed, pick the next slice.
3. Push your branch (even empty/WIP commit) BEFORE the long build
   so other lanes can see the claim; a local-only worktree is
   invisible and caused the rimeshelf/weeping duplicates.
4. Re-check origin/main immediately before merging; if the same
   kit/region landed meanwhile, archive your patch and stop —
   never double-place to salvage the run.
5. Board %: quote the basis (count/denominator) with every %;
   stale headers drift (this file said "main through #150" at
   #204). Whoever merges updates the snapshot line above.
   Multi included: 77->82->78 in one window (#603/#605) with no
   basis note is silent drift — state what slice moved it.
6. Stale-claim sweep at lane start: open PR conflicting >90min
   or uncommitted worktree with no live lane = recovery queue,
   finish/rebase it before starting a duplicate (#593 sat ~2h,
   #608 recovered uncommitted). Stale drafts <=#44 are not
   claims; filter gh pr list by recent activity.
7. Derived exports: wall/geometry edits regenerate dependent
   exports (collision etc.) in the SAME PR — #602 left
   world_collision red on main for #601 to fix hash-only.
8. Ceilings classified: perf/prim/draw ceilings NEVER raised
   (breach = known-red w/ owner, #606); content/economy
   budgets may rise only consciously in-PR with math in the
   header (#600 coin ceiling, #608 +6417 -> 330770).
9. Pre-commit: grep conflict markers in every touched file
   (#604 nearly shipped them); coordination diff vs main
   additions-only. Main moves during gates: merge main in
   (keep-both ours-last) over re-rebase/force-push (#593).
10. Stage explicit paths only — `git add -A` sweeps 500+ .uid
    sidecars (#631); untracked .import churn is never content.
    Merge race: after push, wait for mergeStateStatus CLEAN
    before `gh pr merge` (#612 "Base branch was modified"
    even when head contained main; main moves ~1 PR/10min).
11. Perf claims come from runtime --shot, never census:
    village census fell 12244 prims while runtime stayed flat
    377442 (generated LODs, #631). Census = triage only.
12. Carried shorthand is not arithmetic: story "+4 plains"
    wraps to the giver's own door on a 4-door ring (#617) —
    verify offset cycle vs ring size before transforming.
    Smoke floor bumps in the SAME PR as the new smoke
    (recurred #632, floor 657 vs actual 658; retro tightened).
13. Advertised != routed: new packet types need a socket-level
    dispatch probe in the same PR — party/commission/guild
    handlers were built+unit-tested but dead on the wire
    because unit tests bypass dispatch (#633).
14. Room placement smokes pin fixed points for ALL prior
    layers in that room, not just your layer: PLAN2
    lodge_marsh pair overlapped lodge b3 north flanks
    (#629 vs #581, fixed #648).
15. Packed arrays from a Dictionary are copies (recurred
    #642 UV/colour appends never wrote back; first #277):
    mutate locals, store back, smoke asserts surface data.
16. Parallel ledger entries go stale in text even when the
    ledger file is right (b7 #638 + b9 #646 both wrote
    kit 1097->1109; final 1121): recompute ledger after
    merging latest main before push; ledger file is truth,
    coordination numbers quote as-of PR.
17. Stale-checkout trap (owed from blocked 14:46 retro):
    record checkout as-of PR/SHA first; if a coordination
    snapshot is >20 PRs behind the ledger tail / origin/main,
    quote board+metrics from origin/main + ledger file only
    and label the checkout stale — never re-derive % from it.
    Blocked retro != clean retro: metrics unknown-not-zero,
    owed landing carries explicitly to next retro.
18. Flock hang = blocked lane (wave64 smoke held godot flock
    25min at 4s CPU, QA killed it #651): flock holder with
    near-zero CPU >5min is hung, not slow — kill, name it in
    coordination, re-queue behind; never let one smoke starve
    MP/QA/retro queue silently.
19. Numeric lock mismatch: check cache before code (vista
    25732 was stale .godot import cache, lock 24312 correct,
    #651): warm --import + rerun before changing a lock or
    calling red-on-main; stale cache mimics regression.
20. Perf A/B needs the picture, rate limits need stock-flow
    exemption: Lite cap 44m beat 48m on numbers but ate
    orchard backdrop, 48 kept (#657) — reject best-numbers
    if shot loses authored backdrop. MP cooldowns (#659):
    no-op acks free/no DB write, stamps cleared on legit
    select/conflict re-reads, bounded client retry — a gate
    stock client trips is a bug, not protection.
21. Ceilings measured pre-rebase invent drift: #657 Lite
    ceilings were pre-rebase actuals, so #667 read +3-4
    "drift" and #673 had to re-baseline village/fogwood
    Lite + village desktop upward. Measure draw/prim
    ceilings AFTER merging latest main, quote basis SHA;
    upward re-baseline only with merged-main proof the
    ceiling never held there, else known-red (rule 8).
22. Authored != visible: PaletteFlora/MeadowBlooms were
    origin-centred, drew only where no instances sat and
    never in-zone (x110-290 past range) until #673
    recentred them. Scatter/placement smokes assert
    instances land inside the intended zone/shot, not
    just census presence (kin to #578 live-spawn rule).
23. Timeout/pre-existing fail in a result is a known-red,
    not a footnote: ren08 timed out 900s (siltvault SCRIPT
    ERROR) and ren10 Lite fails were noted "pre-existing"
    in #671 with no owner. Name owner + next-wave expiry
    in the snapshot (like owed rechecks, rule 17/32).
24. One lock path only: retro 16:46 found three flock
    paths live at once (/tmp/bellroot-godot.lock,
    projects/bellroot-godot.lock, projects/.bellroot-
    godot.lock) — three Godot runs "serialized" against
    different locks. Canonical = /tmp/bellroot-godot.lock;
    grep your command before running.
25. Geometry slices regenerate derived exports same PR:
    cg_tie/cg_free join (#683) moved Cloudgrove geometry
    without regenerating the collision export ->
    authoritative-server red on main until #687. Any slice
    joining/moving geometry in an exported region runs the
    export regen + authoritative check before merge
    (kin to derived-export rule, lesson 42).
26. Direct-to-main is counted, not absorbed: two no-PR
    commits landed this window (a086e997, 11d4a6b2, studio
    waves 49/50) despite the branch->PR rule — no claim, no
    audit trail. Ember lanes never; retro reports the count
    each window so it cannot silently become normal. (Its
    commit message did name the pre-existing red — keep
    that part.)
27. Keep-both coordination merges duplicate fragments:
    wave66/67 entries carry duplicated lines from conflict
    resolution; additions-only diff does not catch it.
    After resolving, grep your claim header (count == 1)
    and eyeball for duplicated adjacent lines pre-push.
28. Census != runtime prims: census frustum read 42,623
    while runtime resident was 369,719 — one district
    MultiMesh (CloudRim 275,280) drew whole on any frustum
    touch (#694). Profile resident prims per district
    before trusting census; tune split thresholds on
    paired draw+prim shots (80k cost +1 draw, 160k flat).
29. Known-red closes only when queued as a claim: village
    prims + guidance cleared in one window once owned
    slices existed (#692->#694, #695->#697), while
    ren08/ren10 sat 3 retros until claimed. Snapshot
    known-reds carry owner + claim branch or expiry wave;
    unclaimed at next retro = owner's next slice.
30. Direct-to-main recurred (story wave69 2852c7e3, gh 401
    cited) though ~/workspace/tools/bin/gh works (system
    gh 401). Try tools-bin gh before any direct merge;
    direct only if both fail, both failures named in the
    commit body. Retro keeps counting (rule 26).
Godot gates: warm .godot cache, untracked *.import sidecars copied
from main checkout, AND a headless --import pass in fresh
worktrees (cache+sidecars alone: 108 instantiate-null SCRIPT
ERRORs under selftest 607/0; --import -> 0, retro 20:46).
Canonical selftest (retro 08:46, supersedes isolated-HOME
advice): flock /tmp/bellroot-godot.lock + WARM HOME, scratch
under ~/workspace/scratch (never /tmp — restart cleared it
mid-run #601), BELLROOT_QA_SAVE_ROOT dir pre-created (missing
dir = store_string null + hang #602). Unserialized = 9
shared-save fails, isolated-HOME worse/slow (#608);
contention can exceed 25min/killed. Flake protocol: name the
failing test, rerun once flock-serialized (#593 653/1 -> 654/0);
second fail = known-red w/ owner, never folded into green.
Never `git stash -u` in a lane worktree (sidecars).

## C02 flip 2026-12-18 (QA lane, owner directive "FLIP IT")
Chapters IV-V campaign is ON for web via
scripts/underroot/campaign_policy.gd (campaign_enabled/routes/plains/
art/deep_combat predicates: web=true, native=exact legacy QA flags).
Charter accept + Underroot routes + Plains/Windgrass/exterior + deep
foes + persistence/navigator/plains-watch all live solo on web; shared
presence still blocks campaign travel while connected, and save/load
retention is keyed to policy+eligibility so connecting cannot strip
progress. Old web saves hold no campaign keys (clean charter start);
expedition snapshot only written once charter accepted (save_store
contract). Dripglass stays regional-exclusive-preview QA-optional.
art/underroot already shipped; no export preset change. Deploy =
[deploy] in squash subject (Vercel bellroot-hd2d -> www.bellroot.fun);
rollback = promote previous deployment (2026.12.13-rc.1 @ 1dd743ad)
or revert + [deploy].

## Multiplayer auto-connect 2026-12-18 (ember/multiplayer-auto-connect-20261218)
Owner mandate: multiplayer on bellroot.fun always-on, no link to click.
Web client bakes DEFAULT_WORLD_URL=wss://bellroot-coop-alpha.onrender.com/world
(scripts/world_presence.gd resolve_endpoint: --world-url arg > BELLROOT_WORLD_URL
env > web default; "off" disables; native stays opt-in so QA isolation guards
unchanged). Guest identity + stored guest session as before; activate() already
fires on character select/continue. Reconnect is now persistent exponential
backoff capped 60s (was 3 attempts then offline) for free-Render cold starts/
deploys; toasts only first 3 attempts. Chat default channel = Nearby
(proximity, 22u server-side); World/Party still selectable. Smoke:
tools/world_auto_connect_smoke.gd. Ships with [deploy] per owner directive;
two-browser acceptance after Vercel deploy. Stay free Render until consistent
players/prolonged growth (scale triggers in load slice note above).
Next multiplayer: living-world/Colossus proximity payout gate; M33 crafting.
Movement stays legacy for auto-connect guests this slice: input_v1 welcome
teleports to server spawn, which would yank continuing/reconnecting players;
server-authoritative movement needs spawn=validated client position first
(next slice candidate). Presence + Nearby chat work in legacy; rewards remain
server-gated (#204).
Deploy status 2026-12-18 ~20:45 MST: #229 [deploy] merged (8a111737) but
Vercel free quota exhausted — API create-deployment returns 402
api-deployments-free-per-day (>100/day; every branch-push preview counts
even when ignoreCommand cancels it). Production bellroot.fun still serves
the ~10h-old build (also pre-#217). No spend authorized. When quota resets
(~24h), ship main: POST /v13/deployments gitSource main@HEAD target
production, or land a fresh [deploy] commit; then two-browser acceptance
(auto-connect guest, presence, Nearby chat). Reduce preview churn: lanes
pushing many branches burn the daily quota. Live server verified meanwhile:
remote_party_chat_check PASS (nearby+party+world chat, chimecross#1).

## Multiplayer living/Colossus payout gate 2026-12-18 (ember/multiplayer-colossus-proximity-20261218)
Living-mob and Mossbound Colossus defeat payouts now use the #204 rule via
shared defeatEligible/nearDefeat in world_progression.js: contributor within
22u of the server defeat point AND fought within 30s, positions snapshotted
synchronously, fail-closed without defeat context. Living mobs also share
with nearby party members (max 4) anchored by a recent nearby contributor.
Colossus gate applies at earn/claim-record time only; durable-claim
reconcile stays location-independent (earned obligation). Audit notes:
gather/regional/festival already proximity-gated; bell (12xp, 45s bound) and
non-spatial dungeon recency remain follow-ups (no timestamps/coords at
payout). Server 316/0/2skip. Next multiplayer: M33 crafting transactions;
bell/dungeon recency; two-browser acceptance after Vercel quota resets.
## Retro 2026-12-18 20:46 MST (self-recursion lane, main through #237)
Window since 18:46 retro (#209): 30 merges (#205-#237), duplicates
0 (was 4 before claim checklist — it works; #238 claims willowmere
placement visibly), blocked 1 (Vercel deploy quota #231), flakes/
stale gates 1 cluster (#234), smoke floor 395->415, placement
473/533 (89%) -> 521/557 (93%), Multi ~53% -> ~62% est.
Lessons -> rules (all lanes):
1. Push economy vs claim-early conflict: every branch push burns a
   Vercel preview against the 100/day free quota even when
   ignoreCommand cancels it (#229/#231; prod still ~10h-old build).
   Claim with ONE early push, then batch local commits and push
   once when green; no WIP-push churn, no standalone ledger PRs
   (5 in this window: #211/#216/#223/#232/#237 — fold the ratchet
   ledger update into the wave PR that earned it).
2. Failures-only grep is a blind gate: #234 found 18/54 SCRIPT
   ERRORs under 0 check failures (stale MockPlayer). Gate via
   tools/run_smokes.py (classifies SCRIPT ERROR as FAIL) or grep
   'SCRIPT ERROR' explicitly; never report green from a
   failures-count grep alone. Capture exit code + log file, never
   trust empty grep output (story #50 /tmp-clearing incident).
3. No exact-count asserts on growing lists: smokes asserted
   interiors LIST==53 at 83 (#234). Append-only >=N with size in
   the label; exact counts only for frozen canon (party max 4).
4. Merged != live: quote board % with deployment state (Multi
   ~62% merged, live site pre-#217). A [deploy] merge blocked by
   quota is a blocked item on the board, not a shipped feature.
5. Denominator dips are not regressions, silent ones are: new
   unplaced kit drops placement % (96%->93%, #230) — note it in
   the kit PR and claim placement immediately (#238 did).
Next improvement: runtime Fogwood draw-call re-measure (still
quoting seed 1042 after culls #171/#194/#226/#227; census floors
exist, runtime number does not) + systems % basis audit (~70%
est. has no count/denominator yet).

## Multiplayer recipe discovery 2026-12-18 (ember/multiplayer-recipe-discovery-20261218)
Tier>=2 gear recipes locked until discovered: holding the tier signature
material (T2 Driftglass, T3 Vault Shard, T4 regional Peal Petal/Star
Silk/Fog Amber — none merchant-sold) or owning the finished piece teaches
the recipe; learning persists in character_quests `_server_recipe_<id>`
(profession-XP pattern, no schema migration, filtered from client quest
map) and survives selling the last material/piece. Craft gate
`economy_recipe_unknown` inside the economy tx after receipt replay;
economy_state redacts unknown costs + sends hint; Field Satchel shows
undiscovered locked. Tier 1 + cooking unchanged; legacy holders learn
derived recipes on next snapshot/mutation. Next multiplayer:
bell/dungeon payout recency; exploration/mystery rewards; two-browser
acceptance after Vercel quota resets.

## Retro 2026-12-18 22:46 MST (self-recursion lane, main through #269)
Window since 20:46 retro (#241): 31 merges (#238-#269), 1 closed
unmerged (#266), duplicates 1 wasted slice, blocked 1 (Vercel quota,
unchanged), red-on-main 1 (#250 follow-ups broke tests.gd, fixed in
#254 chain), smoke floor 415->430 (= actual count), placement
96% -> 593/593 100%, kit maxima tightened 49223B/972 -> 48268B/954,
Multi ~62% -> ~68% est. merged-not-live.
Lessons -> rules (all lanes):
1. Topic claims, not just file claims: #266 (12 sky-neighbour oral
   histories, lore.gd) closed unmerged against #265 sky-keeper lore
   same window — claim checklist caught files, not subject. Lore/
   quest slices: put NPC/quest ids in branch name or PR title at
   claim push; grep open PR titles for the region before building.
2. Written rule != enforced rule, again: standalone ratchet-ledger
   PRs persisted after the 20:46 fold-it-in rule (#251/#264/#268,
   3 this window, each burning a Vercel preview). Ledger update goes
   in the wave PR; if that PR already merged, batch ledger into the
   NEXT wave PR from the same lane — never a ledger-only PR.
3. Census culls != runtime wins: Fogwood draw calls 1042 -> 1035
   (#255) after many range-cull slices (#227/#239/#252/#262/#269
   mostly elsewhere). Weakest dimension needs a Fogwood-specific
   profile breakdown (what the 1035 are) before the next cull slice
   claims draw-call progress; quote runtime re-measure, not census.
4. Built+placed same PR eliminates denominator dips: #247/#257/#263
   each built and placed 12 props in one PR, placement held 100%
   all window (vs 93% dip at #230 unplaced kit). Default for new
   kits; unplaced-kit PRs need a placement claim in the same hour.
5. Follow-up quests break giver tests: #250 follow-ups left
   tests.gd 'finished quest not offered again' red on main until
   #254. Adding a follow-up: grep tests.gd for the giver first and
   walk the follow-up in the test, same PR. Stale .godot cache after
   new-kit merges gives 1 spurious failure — warm --import once,
   revert .import churn before commit.
Next improvement: Fogwood draw-call profile breakdown + systems %
denominator audit (carried twice; assign to QA lane explicitly).

## Multiplayer party-invite anti-spam 2026-12-18 (ember/multiplayer-party-invite-antispam-20261218)
Pending party invites deduped per source+target (re-invite while one is
pending -> party_invite_cooldown, no re-notify, original stays acceptable)
and capped per source at its party's open slots (solo 3, party-of-3 leader
1; excess -> party_invites_busy), so a few inviters cannot fill the
instance-wide 100-invite cap. Expired invites prune before rejection checks,
so busy/duplicate rejections no longer consume the 3s invite cooldown.
Server-only, no protocol/client change. Next multiplayer: salvage sink /
silent recipe-learning toast (M33 follow-ups); two-browser after Vercel quota.

## Multiplayer M33 salvage sink 2026-12-18 (ember/multiplayer-m33-salvage-20261218)
Server-authoritative salvage: spare tier 1-4 gear dismantles at a workshop
(craft location rules) for floor(n/2) of each recipe material per unit,
never coins/training XP, componentwise below craft cost (no farm loop).
Quantity 1-10 fail-closed, per-unit yield (batch rounding cannot mint),
equipped copy protected, no calling/recipe-known gate (other-calling
traded gear is the use case), economy_state annotates salvage preview +
salvage_available_here, Field Satchel Salvage button. Receipt-idempotent,
no schema migration. Server 328/0/2skip, selftest 609/0, m33 UI smoke
PASS. Next multiplayer: silent recipe-learning toast / other-calling
commissions; two-browser after Vercel quota.

## Multiplayer recipe-learned toast 2026-12-19 (ember/multiplayer-recipe-learned-toast-20261219)
Recipe discovery (#246) was silent: learnDerived persisted learning but
discarded which recipes were new. Now it returns the newly-inserted ids
(RETURNING-proven, exactly-once; at-most-once if that packet is lost),
threaded through snapshot, mutate result (receipt replay suppressed via
duplicate flag) and trade settle (per-character map, partner's learning
never leaked). Controller filters to calling-compatible recipes with
names (one Driftglass teaches all 8 tier-2 server-side, 2 displayable)
into economy_state.learned_recipes; client HUD toast + chat notice
"Recipe learned: ... — see Crafting in your Field Satchel." Learning
still deferred to next economy snapshot/mutation/trade (loot-moment toast
would need progression-path hook; not this slice). No schema migration.
Next multiplayer: other-calling commissions (needs design spec first —
who supplies materials/coins, who receives output, recipe-known gate,
escrow) / landmark material hints; two-browser after Vercel quota.

## Multiplayer party-invite lifecycle 2026-12-19 (mp/party-chat-hardening)
Ember-cover slice. Dead party invites no longer hold anti-spam slots:
pending invites touching a peer are purged on disconnect/character-switch
and when that peer accepts another invite (competing invites die at once,
not at TTL); a stale partyId naming no live party self-heals on
invite/accept/leave instead of wedging the peer. Client stores the
server invite expires_at, refuses a lapsed /accept locally with a clear
notice, and party error codes (full/cooldown/busy/invalid/unavailable)
surface as friendly chat notices. No protocol or save change. Node
party+proximity 9/0 (25/0 with chat+m32 social), party_invite_smoke 9/0,
check-only clean, ratchet holds (smoke files 441). Pre-existing:
m32_social_ui_smoke fails "friend and guild rows" on clean main too.
Next multiplayer: silent-toast follow-ups done (#291); two-browser
after Vercel quota.
## Multiplayer landmark material hints 2026-12-19 (ember/multiplayer-landmark-hints-20261219)
Gather-site discovery landmarks (6/17) now carry the material that actually
spawns at their coordinates (content/world.json sites) plus a server-authored
hint in the progression_reward packet; client shows it as a second chat notice
under "Discovered ...". Signature hints are truthful: Driftglass Perch teaches
tier 2, Eastern Sluice Fog Amber teaches tier 4 (catalog SIGNATURES); basic
Root Fibre/Iron Bloom sites point at first crafted gear. Tests pin hint
material to catalog + site coordinates, tier text, exactly-once packet, plain
landmarks omit hint fields. No schema/protocol break (additive fields).
Server 331/0/2skip, selftest 609/0. Next multiplayer: party reconnect grace
(audit 2026-12-19: disconnect = immediate leave, slot+leadership lost on a
5s drop; hold 60-90s keyed by stable id, offline = no rewards), then party
kick + invite decline, chat duplicate suppression; two-browser after quota.

## QA lean scatter + prop collapse 2026-12-19 (ember/qa-roots-orchard-profile-20261219)
Tiny shroom flora/drift now renders shroom_*_small (228 tris, hero
984 kept for groves), lilypad 600->140 tris. StaticBatch merged
props collapse non-emissive albedo-only materials into one
vertex-colour surface (fruit_tree 7-><=3; fingerprint of all other
stored properties must match, emissive verbatim). Same-build
--shot on ad75: roots 1385->1290 draws, orchard 1233->1085,
prims roots 590224 / orchard 453310 / fogwood 152272. Next QA:
combined re-measure with #294/#297, then emissive-leaf tree
collapse or kit-landmark cell join. (Rebased over #318 sign/plate creation-site cull: this sweep catches the remaining unculled classes + streamed regions.)
## Retro 2026-12-19 00:46 MST (self-recursion lane, main through #296)
Window since 22:46 retro (#273): 24 merges (#274-#296 + lebellia
civic b3), duplicates 0, closed-unmerged 0, ledger-only PRs 0
(fold rule held, #282), blocked 1 (Vercel quota, unchanged),
direct-to-main 1, known-red smoke 1, smoke floor 445->446
(= actual), placement 593/593 -> 665/665 100% held, kit maxima
48268B/954 -> 46354B/918, Fogwood 1035 -> 509 verified,
Multi ~68% -> ~72% est. merged-not-live.
Lessons -> rules (all lanes):
1. Profile-first pays, generic culls don't: Fogwood sat at
   1042->1035 through many cull slices, then one profile +
   census-attribution fix (#284) halved it 1035->514, verified
   509 (#289). Weakest dimension rotates (roots 1344 / orchard
   1150, #294): profile the NEW weakest spot before culling it,
   and re-measure combined when two perf slices land on different
   bases (#292 scatter prims vs #294 draws — combined number owed).
2. No direct-to-main pushes: lebellia civic b3 (44ca7c42) landed
   with no PR — invisible claim, no PR number for audit/retro,
   breaks claim-before-build visibility even when work is good.
   Every slice goes branch -> PR -> squash-merge, however fast.
   Same economy: split kit/place PRs (#276 unplaced -> #278
   placed 1 min later) burn an extra push/preview vs built+placed
   same PR (#280/#285/#290 held 100% with no dip).
3. Known-red must not normalize: m32_social_ui_smoke fails on
   clean main (#293 note). Gate reports name known-reds
   separately with owner; a red nobody owns becomes invisible
   and then masks real regressions in the same smoke.
4. Snapshot numbers rot in <2h at ~12 merges/h (header quoted
   Fogwood 1035 / smoke 430 long after 514 / 446 landed): quote
   any snapshot figure with its as-of PR, and check the quality
   ledger history tail before quoting draw/smoke/kit numbers.
Next improvement: systems % denominator audit (carried 3 retros;
QA lane, by next retro — count systems shipped vs planned or
drop the %) + roots/orchard profile with combined #292+#294
re-measure (qa-roots claim already active).
## Multiplayer party reconnect grace 2026-12-19 (ember/multiplayer-party-reconnect-grace-20261219)
Abnormal disconnect (network drop/tab close/heartbeat terminate; close codes
other than 1000/1005/1008/1009) holds the party seat 120s instead of
immediate leave: roster shows the member away (client "(away)" suffix), seat
counts toward cap 4 + invite budget, first online member acts as leader for
invites while leader is away (original resumes on return), expiry via
presence ticker promotes/dissolves. Reconnect with same identity (guest
session token or OIDC) prefers the instance holding the seat and restores
party_state without re-invite; seat held for a character is dropped if a
different character is selected, and same-socket character switch now leaves
the party. Explicit party_leave, clean/abuse closes, and cottage entry
create no seat. Offline member gets no chat (no backlog) and no rewards
(live-peer routing + proximity/recency gates unchanged). Server 335/0/2skip.
Next multiplayer: party kick + invite decline, chat duplicate suppression;
two-browser after Vercel quota.

## QA cull-unmerged 2026-12-19 (ember/qa-cull-unmerged-20261219)
Combined re-measure (#294/#297/#301 in): census far-unculled split by
mesh class/size/parent showed 224 unnamed small primitives @world
(shader/transparent/non-uniform or post-merge Interiors phase) drawing
at any distance. StaticBatch.cull_unmerged ranges them 58+6 in place
(nothing removed, held refs valid; named/meta/oversized untouched),
called from merge() and in main after _actors. Census >82m drawn:
orchard 374->150, roots 426->202, fogwood 387->163; in-frustum
surfaces unchanged (194/185/99). Emissive-collapse audit: 0 groups
(emission is scalar x albedo in all 1234 GLBs) — no-op, dropped.
Next QA: far Label3D 82-85/spot, @group sphere/torus 23, kit-landmark
cell join.


## Multiplayer m32 social known-red fixed 2026-12-19 (mp/m32-social-fix-0115)
Ember-cover slice (Ember out until Mon Dec 21; Muse covers placement/
QA/multiplayer). Root cause: smoke predated the tabbed social panel
(friends/guild/homes sections) and asserted >4 body rows on the friends
tab alone (exactly 4: header, presence, friend label, action row), and
never switched to homes before the housing checks. UI is intended
(section buttons + /friends /guild commands); smoke now walks each tab
and asserts semantic rows (Fern incoming + Accept signal, Root Guild /
Moss member rows, Place A housing) — stronger than the old count check,
no assertion dropped. Known-red count back to 0 for this smoke.

## Multiplayer party kick + invite decline 2026-12-19 (mp/party-kick-decline-0215)
Ember-cover slice (Ember out until Mon Dec 21; Muse covers placement/
QA/multiplayer). Server-authoritative, additive protocol, no save change:
only the effective leader may party_kick (acting leader while the original
is away, same rule as invites; one party_kick_unavailable refusal for
non-leader/self/non-member so probing reveals nothing). Kicked peer gets
party_kicked + detachment, roster rebroadcasts, leader gets party_kick_sent;
kicking an away member drops the held seat (no restore on reconnect), and
pending invites touching the kicked peer are purged. party_decline deletes
the invite at once — anti-spam slot + dedupe freed immediately, inviter gets
party_invite_declined; stale/foreign/expired declines refuse like stale
accepts and never touch another peer's invite. Kick is dungeon-locked like
leave; decline is not (no composition change). Client: /decline, /kick Name
(resolves the stored party_state roster, away members included), friendly
notices. Tests: node party files 18/0 (world_parties 8 incl. 3 new,
chat/integration/reward-proximity; integration adds real-WS decline+kick),
party_invite_smoke 22/0, check-only clean on touched .gd.
Next multiplayer: chat duplicate suppression; two-browser after Vercel quota.

## QA far Label3D range-cull 2026-12-19 (qa/label3d-range-cull-0215)
Ember-cover slice (Ember out until Mon Dec 21; Muse covers placement/
QA/multiplayer). Census first (dressed world): 566 Label3D, 333 with
no visibility_range_end, 82/86/82 ancestor-visible drawn >82 m at
orchard/roots/fogwood spots — all far-drawn labels were unculled
(nameplates, signs, gather labels, "?" markers; none fixed_size,
largest text height 0.49 m, nothing intended map-wide). New
scripts/label_cull.gd sweep ranges unculled labels in place by world
text height (landmark class >=0.34 m -> 58+6, else 40+4; authored
ranges untouched; keep_far_label meta exempts), called from main
after game setup and from region_stream on streamed-region builds.
After: 0 unculled, far>82 m drawn 0/0/0. Smoke
tools/label3d_range_cull_smoke.gd 17/0, pseries_stream_smoke PASS,
check-only clean on touched .gd. Next QA: @group sphere/torus 23,
kit-landmark cell join. (Rebased over #318 sign/plate creation-site cull: this sweep catches the remaining unculled classes + streamed regions.)

## QA @group primitive cull + save/Continue depth 2026-12-19 (Ember cover 03:15)
Ember-cover wave (Ember out until Mon Dec 21; Muse covers placement/
QA/multiplayer; MP offline-mail/guild + story annex were in flight, so
this wave rotated QA/Perf + QA/Systems). Slice A #338: census found 30
far-unculled @group primitive surfaces >82 m at orchard/roots/fogwood
(Sphere 15/Torus 8/Cylinder 7) — game.setup markers built after main's
cull_unmerged sweep. Re-running the cull-only sweep after game setup +
LabelCull takes the family to 0/spot (>82 m drawn 56->26/67->37/62->31,
in-frustum unchanged; draw_call_cull_smoke 322/0, selftest 0). Slice B
#335: save/Continue recovery depth smoke 37/0, tools-only, no save
change. Ratchet holds, smoke floor 467->468.
Next QA: marker_lore sprites 6, WayfinderStone named 6, >14 m slabs,
kit-landmark cell join; MP two-browser after Vercel quota.

## MP /who online list 2026-12-19 (mp/who-online-w9, general wave 9 slice B)
Ember-cover MMORPG slice. Audit: no /who existed (guild roster + friend
presence only); also found emote packets unrouted in world_presence.js
dispatch (advertised emotes_v1 never reached world_social) — routed now.
New who_v1: client /who [name-or-region filter], server-authoritative
server-wide list (cap 50 + total/truncated, 2s cooldown, filter
allowlist), entries name/calling/region/in-party/self only — never
coordinates or account ids. Presence opt-out (show_presence cached on
peer at join/privacy change via repository showPresence) and mute/block
in either direction hide silently; requester always sees self. Guests
included. /who names arm client whisper resolution and whisper target
lookup is now server-wide, so listed players are actually reachable.
Node social set 61/61 (new world_who 5), who_online_smoke, mail_presence
+ whisper/emote smokes, check-only clean. No save/schema change.
Next MP: friends/ignore UI depth, LFG, two-browser after [deploy].

## MP friends/ignore UI 2026-12-19 (mp/friends-ignore-ui-w10, general wave 10 slice B)
Ember-cover MMORPG slice. Audit: friends backend + panel already existed
(request/accept/remove/meet, presence dots + region, show_presence toggle,
block/unblock list) and mute/block already filtered chat/whisper/mail/who
server-side; missing were any ignore list (mute was /mute-nearby only, no
way to see or undo it), friend last-seen, and friendly social errors
(raw codes were shown). New friends_ignore_v1 (capability-gated):
social_action mute/unmute by handle, online or offline, server-
authoritative over the existing account mute (durable via schema 012
when applied, session ignore + recipient-side filter otherwise; /mute
records into the same list, refresh preserves session ignores);
social_state gains mutes/mutes_available (handles only, deduped, cap
100) and friend last_seen (accepted + share_presence + offline only,
opt-out stays simply offline). Panel: FRIENDS (n online), last-seen
rows, friendly incoming/outgoing labels, Whisper arm for online
friends, IGNORED + BLOCKED sections with empty states, Ignore-by-name
two-press confirm; /ignore + /unignore commands; all social/guild
errors friendly, no raw codes. No save/schema/protocol break (additive
fields + gated feature). Node full suite 377 pass / 1 pre-existing
cloudgrove movement failure / 2 skipped (new world_friends_ignore 4);
friends_ignore_smoke 31/0, m32/mail_presence 56/0/who 17/0/whisper
18/0/emote 10/0, check-only clean, ratchet holds (smokes 478->479).
Next MP: LFG, two-browser after deploy; apply schema 012 in prod to
make ignores durable.
## Opt marker/murmur sprite cull 2026-12-19 (opt/wave-0345)
Colour+optimization lane. Census far-unculled marker_lore 6 +
WayfinderStone 6 + murmur 2-5 + marker_quest 1 per spot, murmur
quad-shadows 9-14 <50 m. cull_unmerged Sprite3D branch (unnamed small
sprites 58+6) + creation-site ranges/shadow-off for story-marker
glyph, murmur, WayfinderStone. >82 m drawn 26->11/37->19/32->14,
shadow casters <50 m -17/-13/-10. Colour audit 62 kits/725 GLBs/0,
vertex smoke 357/0 incl. batch4 kits, draw smoke 332/0. Orchard shot
816 draws (+2 vs ledger max from batch4 placements since 02:45;
maxima unraised, noted in docs/COLOR_AND_OPTIMIZATION.md).
Next opt: resident actor sprite range profile, texture memory.

## MP LFG board 2026-12-19 (mp/lfg-w11, general wave 11 slice B)
Ember-cover MMORPG slice. Audit: no LFG existed (only "Next MP" notes).
New lfg_v1 (capability-gated, guests included like who_v1): /lfg <note>
lists you for 30 min (note optional, <=80 chars, chat sanitizer, no
links, plain-text render), /lfg or /lfg list [filter] browses seekers
server-wide (one shared in-memory board across instances; cap 50 +
total/truncated, 2s list pace), /lfg off clears. Rows name/calling/
region/level/note/minutes-left only — never coordinates/account ids.
Listing shares the chat cooldown + dedupe; show_presence opt-out and
mute/block either direction hide silently (opted-out seeker warned on
their own ack only). Auto-clear on party join/disconnect/character
switch + lazy prune (expiry/party/home/gone). In-memory only: restart
clears the board, no schema/save change. /invite + /w resolve listed
seekers (server still enforces nearby for invites). Friendly errors,
no raw codes. Node world_lfg 6/6 + social set 56/56; lfg_smoke +
who/mail/whisper/emote/friends_ignore/m32 regressions (see PR).
Next MP: two-browser after [deploy]; apply schema 012/013 in prod.

## MP party ready check 2026-12-19 (mp/readycheck-w12, general wave 12 slice B)
Ember-cover MMORPG slice. Audit: no ready check / MOTD / duel / markers
existed. New ready_check_v1 (capability-gated, guests included like
parties_v1): effective leader /readycheck asks online members, /ready or
/notready answers (flippable until finish), starter auto-ready, 30 s
expiry via parties tick, one active check per party, 10 s leader start
cooldown, repeat answer echoes self only. Away grace seats and members
who muted/blocked the leader are excluded silently (never prompted,
never named not-ready); leave/kick/disconnect mid-check shrink the
required set and can finish it; acting leader may start while the
leader seat is away; allowed during dungeon lock (pre-boss use).
Payloads names + ready flags only — never coordinates/account ids.
In-memory on the party: no schema/save change, restart clears.
Friendly errors, no raw codes. Node world_ready_check 7/7; full suite
390 pass, 1 fail = pre-existing cloudgrove collision stale (verified
identical on clean f4eb3a22); ready_check_smoke 16/0.
Next MP: LFG panel UI, guild MOTD, duel request; two-browser after
[deploy]; apply schema 012/013 in prod.

## Ember-cover placement+QA 2026-12-19 (04:15 wave, #356 + #362)
Ember-cover wave (Ember out until Mon Dec 21; Muse covers placement/
QA/multiplayer; wave-11 owned MP LFG + Ch II, so this wave rotated
Placement/Perf + QA/Systems). #356 kit landmarks joined into 16m
cells: census 221 unnamed direct-child landmark meshes (2 materials,
already 58+6 culled/shadow-off) -> 179 pieces in 54 cells + 42
singletons = 96 nodes; in-frustum surfaces roots 20->15, fogwood
12->8, orchard 17 flat (cell AABBs); 8m cells measured worse.
Smoke 15/0, draw smoke 332/0, selftest 0. #362 cross-chapter
chain-integrity smoke 4048/0: 88 Ch III-V errands / 59 residents,
both gating patterns unified, unique ids/flags keys, acyclic chains,
all play through converse() on one shared save forward+reverse;
no bug found, tools-only. Ratchet holds: 749 kit avg 44.0KB/894,
1306 GLBs, 492 smokes, colour 0, placement 100%.
Next cover: other-ArrayMesh in-frustum family (37 inst/62 surfaces
orchard), fold hinterland residents into chain-integrity smoke,
resident actor sprite range (opt), MP two-browser after [deploy].

## Opt resident/heritage cull 2026-12-19 (opt/wave-0445)
Colour+optimization lane. Census far-unculled >82 m: Gardener 1-3 +
LocalResident 1-3 + heritage-marker prism/cylinder 2-4 per spot
(named/meta-holder pieces cull_unmerged exempts). Creation-site 58+6
for Gardener/LocalResident/Merchant sprites + heritage
plinth/sigil/ornaments. >82 m drawn orchard 11->7, roots 19->12,
fogwood 14->6 (remaining: >14 m ground/backdrop slabs +1 chorling).
Colour audit 64 kits/749 GLBs/0, vertex smoke 377/0 incl.
willowmere_batch3/stormcrown_batch5, draw smoke 338/0. Orchard shot
799 draws (ledger max 814->799), roots 1034 (1045->1034); prims above
02:45 maxima from placements merged since, noted, maxima unraised.
Next opt: texture memory, capital/cloudgrove citizen sprites.

## MP guild MOTD 2026-12-19 (mp/guild-motd-0515, general wave 14 slice B)
Ember-cover MMORPG slice. Audit: guild MOTD and duel both absent
(only "Next MP" notes); MOTD chosen over duel (fits Ember guild
architecture, no PvP/combat-balance risk). New guild_motd_v1
(capability-gated on verified social storage like mail/guild
presence): owner/officer set or clear via /motd <text>, /motd clear
(/guild motd alias) or guild-tab controls; <=160 chars, chat
sanitizer rules, no links. Every member reads it in social_state +
guild tab, /motd shows it, login notice shows it, online guildmates
are broadcast on change. Mute/block of the setter hides it silently
(broadcast + login); payloads text + setter handle only, never
account ids/coordinates. Schema 014 adds motd/motd_by/motd_set_by/
motd_at to social_guilds (RLS/grant already from 006); until applied
in prod, probe-and-degrade bounded in-memory map (restart clears),
same as 012/013 — apply 012/013/014 in prod. Friendly errors, no raw
codes. Node world_guild_motd 4/4 + social regressions 29/29;
guild_motd_smoke 14/0, mail_presence 56/0, lfg_panel 24/0,
friends_ignore 31/0, m32 PASS, check-only clean x3. Ratchet holds,
smoke floor 495->496 combined with Rootside #367.
Next MP: duel request, two-browser after [deploy]; apply schema
012/013/014 in prod.

## Ember-cover QA+MP 2026-12-19 (05:15 wave, #368 + #371)
Ember-cover wave (Ember out until Mon Dec 21; Muse covers placement/
QA/multiplayer; opt owned draw cull, story owned depth, so rotated
QA/Systems + Multiplayer). #368 hinterland residents folded into
chain-integrity smoke: 18 errands played via converse()/remember()
forward+reverse on shared save, floors >=122 errands/>=68 residents,
6943 checks/0, no bug, tools-only. Hinterland pattern differs
(record-place completion, testimony after) — checked as-is.
hinterland_residents_smoke not rerun: disk quota forced clearing
worktree .godot/imported cache; new worktrees also hit quota —
reuse merged worktrees. #371 guild MOTD (see entry above).
Ratchet holds: 773 kit avg 43.6KB/886, 1330 GLBs, 500 smokes,
colour 0, placement 100%.
Next cover: other-ArrayMesh in-frustum family, chain cover for
wayside/frontier voices, duel request, MP two-browser after
[deploy]; apply schema 012/013/014 in prod.

## Opt weather-sheet VRAM compression 2026-12-19 (opt/wave-0545)
Colour+optimization lane. Four ambient weather sheets
(god-rays/fireflies/falling-leaves/fog, 4160-4800x4320) were
lossless-imported at 68.6-79.1 MiB resident each for a 320x180
additive overlay; now compress/mode=2 (DXT5/ETC2, 17.1-19.8 MiB,
same resolution). Orchard --shot texMB 408.8->340.2, draws/prims
identical, screenshot unchanged; roots (rain) unchanged. Web
unaffected (export-excluded, optional packs). Colour audit
66 kits/773/0, vertex smoke 397/0 incl. orchard_boughs_batch4 +
great_plains_batch2, draw smoke 338/0, weather_texture_budget
20/0. Smoke floor 503->504.
Next opt: combat VFX sheets after alpha-cut edge check,
capital/cloudgrove citizen sprites, orchard texture census.

## Ember-cover Placement+QA 2026-12-19 (06:15 wave, #389 + #385)
Ember out until Mon Dec 21; Muse covers placement/QA/multiplayer
(MP inspect #379 in flight, avoided its files). #389 other-ArrayMesh
join: unnamed-holder merged_prop_mesh family (vertex-colour body +
colourless emissive, shadow-on) now joins by material+cast_shadow —
shadow-off keeps #356 16m grid, shadow-on 10m proximity clusters
(16m grid regressed roots census via cell AABBs). keep_unjoined on
rotating waterwheel + bobbing float_rock. Census in-frustum surfaces
orchard 177->170, roots 167 flat, fogwood 87->86; orchard shot
draws 773->761, roots 989; orchard prims +1.9% tradeoff. Smokes
22/0 + 15/0 + draw 338/0, selftest 0. #385 chain-integrity extended:
wayside voices 9/9 (visit-key ring permutation, stalls), Crownland
ring 20 residents/40 errands, Ch V third asks, plains-* frontier
locked by family; after rebase over #383/#386 errands 160->250,
residents 68->97, 11443 checks/0 on one shared save fwd+rev. Smoke
was red on main (18 failures — smoke lagging content, fixed here).
Pre-existing stale: frontier_testimony_wiring_smoke 107/9 on main.
Ratchet holds: 797 kit avg 43.3KB/881, 1354 GLBs, 516 smokes
(floor 515->516), colour 0, placement 100%. Milestone-certification
+ Vercel checks fail on all recent merged PRs (baseline/rate-limit);
local smokes/selftest/check-only are the gate used.
Next cover: frontier_testimony_wiring_smoke repair, material-
fingerprint grouping across prop types, lantern_string emissive
collapse, MP two-browser after [deploy]; apply schema 012/013/014.

## Opt combat VFX Basis 2026-12-19 (opt/wave-0645)
Colour+optimization lane. 91 combat pixelfx sheets Basis Universal
(compress/mode=4): resident 657->164 MiB set-wide (web-shipped 25:
204->51 MiB), stored ctex 42.0->20.5 MB. Alpha-cut check passed
(lit MAE 3.0-6.6/255, mask diff <0.07%, frame identical). Colour
audit 68 kits/797/0, vertex smoke 417/0 incl.
weeping_roots_batch5/stormcrown_batch6, combat_vfx budget 110/0,
draw 338/0. Note: fresh-checkout first import now Basis-encodes 91
sheets (one-time, minutes); reuse import caches.
Next opt: capital/cloudgrove citizen sprites, orchard texture
census, arrival painted sheets.

## Ember-cover Placement+QA 2026-12-19 (07:15 wave, #405 + #400)
Ember out until Mon Dec 21; Muse covers placement/QA/multiplayer
(MP titles #395/away #399/ping #406 in flight, avoided MP files;
opt #398 owned VFX textures). #405 emissive atlas collapse:
emissive materials differing only in albedo/emission/energy share
one surface via constant-UV albedo+emission atlas (vertex colour
can't drive emission); scenery._collapse_scatter + StaticBatch.
lantern_string 5->2, blossom/gold/snow tree 4->2, stall 9->2;
in-frustum surfaces orchard 171->161, roots 170->168, fogwood
86->85, prims identical. Smoke 53/0, draw cull 338/0, selftest 0
(coordinator re-verified; slice cache stale). #400 frontier
testimony smoke repaired: 9 failures were stale pre-second-ask
expectation (#354), now asserts locked->offer->seeking chain,
134/0 tools-only, no game bug. vertex_color_material_smoke
327/28 identical on clean main (stale import cache) — next QA:
fresh import + repair. Ratchet holds: 797 kit avg 43.3KB/881,
1354 GLBs, 525 smokes (floor 522->525), colour 0, placement 100%.
Next cover: vertex smoke fresh-import repair, material-fingerprint
grouping across prop types, MP two-browser after [deploy];
apply schema 012/013/014 in prod.

## Opt enemy sheets Basis 2026-12-19 (opt/wave-0745)
Colour+optimization lane. 63 enemy sprite sheets Basis Universal
(compress/mode=4): resident 375.5->93.9 MiB set-wide (warden
16.9->4.2 MiB), stored ctex 6.91 MB vs 10.63 MB PNG. Alpha-edge:
lit MAE 1.0-3.9/255, mask diff 0.000% (boss/gharial/imp), imp frame
identical. Colour audit 68 kits/797/0, vertex smoke 417/0 (fresh
cache — 07:15 stale-cache 28 failures gone), enemy budget 77/0,
combat 110/0, weather 20/0, draw 338/0. Smoke floor 527->528 after rebase over #412.
Next opt: heroes/citizen Basis after portrait check, wardrobe +
species layers, arrival painted sheets.

## Ember-cover Placement+MP 2026-12-19 (08:15 wave, #424 + #418)
Ember out until Mon Dec 21; Muse covers placement/QA/multiplayer.
#424 material-fingerprint join: StaticBatch.join_kit_landmarks
grouped cross-prop surfaces by material instance id; now full
material fingerprint (textures/next_pass by identity, cast_shadow
in shadow-on key — DOUBLE_SIDED correctness fix). 517 joinable
pieces, 35 material objects -> 27 fingerprints, joined cells
110 flat, in-frustum surfaces flat (orchard 157/roots 161/
fogwood 88, prims identical), roots shadow casters 277->276.
No in-frustum win yet (identical cross-type pieces don't co-locate
in 16m/10m cells); join saturated — 104 unjoined true singletons,
split-remainder cascade worth only 6 surfaces globally.
Smokes join 36/0+16/0, draw 338/0, vertex 417/0, emissive 53/0,
selftest 0 (one load-flake 9-failure run, clean reruns 0).
#418 guild event reminder guild_event_remind_v1: /event remind N,
poster/officer pings online RSVPs, 30-min per-event cooldown,
mute/block/hidden skipped, account ids stripped, no schema
(in-memory like board), no save change. Rebased over party banner
#419 (union feature flags + command help). Node 6/6, smoke 9/0,
selftest 0. Ratchet holds: 821 kit avg 43.1KB/876, 1378 GLBs,
537 smokes (floor 536->537), colour 0, placement 100%.
Next cover: draw-call split-remainder only if census shifts,
MP two-browser after [deploy]; apply schemas 012/013/014/015 prod.

## Ember-cover MP+QA 2026-12-19 (09:15 wave, #435 + #436)
Ember out until Mon Dec 21; Muse covers placement/QA/multiplayer.
#435 guild roster sort (online/name/role, client-only, session-only,
composes with #429 filter; smoke 30/0, filter 19/0, selftest 613/0).
#436 hostile-save fix: shape-valid corrupt builds/unknown gear ids/
volume=999 previously threw SCRIPT ERRORs and re-save persisted the
corruption; now sanitized at player.build()/ensure_gear()/sfx clamp,
progress preserved, no save-format change (smoke 56/0, save smokes
37/0+PASS). Ratchet holds: 845 kit avg 42.9KB/871, 1402 GLBs,
549 smokes (floor 547->549), colour 0, placement 100%.
Next cover: unknown-id bag/party/waystone deref probe, draw-call
split-remainder only if census shifts, MP two-browser after [deploy];
apply schemas 012/013/014/015 prod.

## Opt capital citizen Basis 2026-12-19 (opt/wave-0945)
Colour+optimization lane. 128 capital_pixel citizen sheets Basis
Universal (compress/mode=4): resident 250.0->62.5 MiB set-wide,
stored ctex 8.36 MB vs 16.36 MB PNG. Colour check: lit MAE
3.61-4.73/255, alpha mask diff 0.000% (anise/chorus_harpist/
crown_north), side-by-side identical. Colour audit 73 kits/857/0,
vertex smoke extended to stormcrown_batch7 451/0, new capital
budget 139/0, hero 99/0, enemy 77/0, draw 338/0, selftest 0
(blit_rect errors pre-existing hero Basis tests.gd:459).
Ratchet holds: 857 kit avg 42.7KB/868, 1414 GLBs, smoke floor
552->553, colour 0, placement 100%.
Next opt: art/layers Basis in batches (363 shipped, 1063.5 MiB),
species/underroot wardrobe layers, orchard census, arrivals.

## Ember-cover Placement+MP 2026-12-19 (10:15 wave, #458 + #460)
Ember out until Mon Dec 21; Muse covers placement/QA/multiplayer.
#458 split-remainder ArrayMesh join: census shifted (kits 821->881
since 08:15) so deferred cascade landed; eligible surfaces
217->211, orchard in-frustum 161->160, shadow casters 399->396,
roots flat, prims identical, remainder is fresh resource (authored
mesh unmutated). Smokes join 48/0, landmark 16/0, draw 338/0.
#460 guild_events_filter_v1: /events <word> + mine, client-only,
zero packets/schema/save, numbers/ids unchanged, smoke 26/0
(mail filter candidate discarded — #454 landed it mid-slice).
[deploy] b2309fe9 release lane landed academy+late-story meanwhile.
Selftest 1 pre-existing failure on clean main: 'finished fourth
ask is not offered again' (town-quest, neither slice) — QA next.
Ratchet: 893 kit avg 42.1KB/857, 1450 GLBs, colour 0, placement
100%, smoke floor 567->570.
Next cover: selftest fourth-ask repair, named ArrayMesh families
(ScenicDetail 43/CulturalSilhouette 29), unculled shadow MultiMesh,
streamed-region join census, MP two-browser post-[deploy];
apply schemas 012/013/014/015 prod.

## Story wave 29 finisher 2026-12-19 (#457, landed via [deploy] b2309fe9)
Ward eleventh (12, final offset, ward 120->132) + open-sky ninth
(9, 72->81) + hinterland seventh (9, 54->63): 30 chain-gated
errands, flags.chests only, no save change, no mystery answered.
Main moved during finisher rebase: ward eleventh landed as #456
(its ids win; #457 duplicate ward dialogue not double-registered,
pairings identical), ring eighth #455, registration #459
(journal 646), then release lane merged #457 in [deploy] b2309fe9
and #461 ratcheted the ledger. Finisher union resolution verified
identical on main. Counts: journal waymarks 664, chain-integrity
29814/0 (673 errands/97 residents), wave29 smoke 2532/0, journal
7366/0, check-only clean. Ratchet holds: 893 kit avg 42.1KB/857,
1450 GLBs, colour 0, placement 100%, smoke floor 570, overall
~98%/120% held. Caveat: chain smoke needs >600s under parallel
load (261s clean on main); selftest fourth-ask failure from #461
still QA queue.
## Opt classic wardrobe layers Basis 2026-12-19 (opt/wave-1045)
Colour+optimization lane. 220 art/layers colour sheets (1200x640)
Basis Universal (compress/mode=4): resident ~645->~161 MiB set-wide,
stored ctex 10.13 MB vs 11.02 MB PNG. 219 *_d depth sheets stay
lossless on purpose (look.gd nearest-depth compositing, ~1-level
ramps; Basis error could flip ordering) — new
layers_texture_budget_smoke 453/0 guards both halves + compose path.
Colour audit 75 kits/881/0, vertex smoke extended to
orchard_boughs_batch5+weeping_roots_batch6 471/0, draw 338/0.
Ratchet holds: 881 kit avg 42.4KB/862, 1438 GLBs, colour 0,
placement 100%.
Next opt: species layers + underroot wardrobe Basis (colour/depth
split check), orchard census, arrivals.

## Ember-cover QA+Placement 2026-12-19 (11:15 wave, #465 + #468)
Ember out until Mon Dec 21; Muse covers placement/QA/multiplayer.
#468 named scenic ArrayMesh join: ScenicDetail/CulturalSilhouette/
IdentityLandmark (36 pieces/85 surfaces) under Vista_ holders were
invisible to join_kit_landmarks; opt-in named_scenic + 10m proximity
clusters -> 68 surfaces (-17), prims identical 26132, authored
unmutated, shadow-off/58+6 preserved. Smokes draw 410/0, join 57/0,
landmark 16/0, emissive 53/0, vertex 451/0, selftest 0. Remaining 68
mostly unique emissive hues/roughness variants — further collapse
needs emissive-atlas across pieces or roughness normalization
(visual change, not attempted).
#465 QA fourth-ask: stale test expectation, not a game bug — wave27
fifth ask bramble_spare_glove_lantern (#446) vs old quest_of=="" check;
already fixed on main by [deploy] b2309fe9 (clean-main selftest 613/0;
10:15 failure was pre-b230 tree). PR locks chain end (615/0) + fixes
wave27 smoke stale lebellia rows 120->132 (2430/0).
Ratchet: 893 kit avg 42.1KB/857, 1450 GLBs, colour 0, placement 100%,
smoke floor 571->573.
Next cover: unculled shadow MultiMesh, streamed-region join census,
MP two-browser post-[deploy]; apply schemas 012/013/014/015 prod.
## Opt species+underroot Basis 2026-12-19 (opt/wave-1145)
Colour+optimization lane. 72 colour sheets Basis Universal
(compress/mode=4): 40 art/species/layers (alpha-over, no depth
sheets) + 32 art/underroot/wardrobe colour; resident ~211->~53 MiB
set-wide, stored ctex 3.28 MB vs 3.43 MB PNG. 32 underroot *_d depth
sheets stay lossless (nearest-depth compositing). Colour check: lit
MAE 1.56-3.21/255, alpha mask diff 0.000% (fox/beetle/survey-coat/
hearth-apron). Colour audit 78 kits/917/0, vertex 486/0 (no new
merged kit; #469/#464 open), layers 453/0, draw 410/0, new
species_underroot budget 124/0, check-only clean.
Ratchet holds: 893 kit avg 42.1KB/857, 1450 GLBs, smoke floor
577->578, colour 0, placement 100%.
Next opt: field_wardrobe Basis (188 colour, ~551 MiB; check
394 no-.import PNG shipped/optional split), renaissance+heritage
wardrobe, orchard census, arrivals.

## Ember-cover Placement+MP 2026-12-19 (12:15 wave, #476 + #475)
Ember out until Mon Dec 21; Muse covers placement/QA/multiplayer.
#476 unculled MultiMesh: 7->0 of 19 creation sites unculled
(shadow-casting unculled 1->0). Chimecross walls (7 batches/288
instances, shadows kept) recentred on bounds + 78m cull; civic
dressing 27 batches, cloudgrove life 19 clusters + rim/rails,
VillageTufts 2600 — all 58m+spread convention, world transforms
identical. Pipeline lock in opt_visibility_cull_smoke (1686/0)
scans every MultiMesh site for visibility_range_end; draw 410/0,
selftest 0.
#475 MP payload hardening: wrong-typed social/LFG/mail/party
packet fields threw 11 SCRIPT ERRORs, aborting panel render and
hiding unblock/unignore safety controls; normalized at apply
boundaries, client-only, zero packets/schema/save. Smoke 26/0 +
8 regression smokes; coordinator selftest 0 on warm cache.
Ratchet holds: 941 kit avg 41.6KB/847, 1498 GLBs, colour 0,
placement 100%, smoke floor 582->583.
Next cover: presence chat-handler typed-assignment class (mail
letters, guild-events board, /who, LFG seekers), bag/waystone
unknown-id deref (QA), streamed-region join census, MP
two-browser post-[deploy]; apply schemas 012/013/014/015 prod.

## Opt creature sheets Basis 2026-12-19 (opt/wave-1245)
Colour+optimization lane. 23 shipped creature sheets Basis Universal
(compress/mode=4): underroot creatures 10 + hinterland chorlings 9 +
deep foes 4; resident ~109.7->~27.4 MiB set-wide, ctex 0.98 MB vs
1.25 MB PNG. Colour check lit MAE 0.51-5.03/255, alpha mask diff
0.000%. Field/renaissance/heritage wardrobe audited, NOT converted:
web-excluded, optional packs ship raw PNG (load_png_from_buffer), so
import mode cannot change web resident — queue item closed as
no-op for web. New creature_sheet budget smoke 42/0, vertex extended
willowmere_b6+weeping_b7 506/0, draw 410/0, colour audit 941/0.
Ratchet holds: 941 kit avg 41.6KB/847, 1498 GLBs, smoke floor
583->586, colour 0, placement 100%.
Next opt: arrivals painted Basis quality check, orchard/roots census.

## Multiplayer presence payload hardening 2026-12-21 (ember/multiplayer-presence-typed-hardening-20261221)
Queued Dec 19 cover item done: the chat-side mail / guild-events /
/who / LFG branches of world_presence._receive (plus guild presence,
lfg_ack, chat_history) used typed Array/Dictionary assignment and
int()/bool() on raw packet fields — a corrupt or version-skewed
packet threw SCRIPT ERRORs and aborted the notice render, starving
the #475-hardened social panel. Local _rows/_dict_rows/_dict/_flag/
_num statics mirror world_social_ui; letters/board/players/seekers
filter to dictionary rows so chat numbering matches the mail_ids /
guild_event_ids caches (junk-row desync fixed). Feature gate: all 46
`"x" in data.get("features", [])` checks now go through _feature()
(rows-normalized; a string features field no longer substring-matches
and false-enables). Client-only, no protocol/schema/save change;
well-formed packets render identically. New
tools/presence_payload_hardening_smoke.gd 30/0; mail/guild-events/
filter/remind/who/lfg/social smokes green; server 451/0/2skip;
selftest 0 failures. Smoke floor 630->631.
Next multiplayer: two-browser post-[deploy]; apply schemas
012/013/014/015 prod; other-calling commissions design spec.

## Ember assets 2026-12-21 (ember/foundry-chimecross-interiors-b2-20261221)
Interior queue: chimecross_interiors_b2 built+placed, 3 props each
in inn (The Drowsy Lily), store (Bramble's Storeroom), brewery
(Puddle's Brewhouse), mill (The Mill House) — frog rain/reed/
lily/kettle/quilt identity, distinct from chimecross_interiors
and wardrobe layers in the same rooms. South props flank entry
(z 3.7), north props in north-wall gaps, inn quilt rail on free
east wall; entry corridor and rest/inspect/chest/gather/counter
spots clear (placement smoke). +3 draw calls/room streamed,
none outdoors, no new lights, shadow off. Next interior slices:
smithy/bellkeeper_cottage/sunleaf_tailor second pass or next
thin region; do not re-dress inn/store/brewery/mill walls claimed
above without checking PLAN footprints.
## QA claim 2026-12-21 01:52 MST (ember/qa-glb-import-pinning-20261221)
Shipped-GLB .import pinning audit (queued after #546): 176/1575 tracked
GLBs lack tracked .glb.import sidecars (capital_species_3d 120,
cloudgrove_buildings 20, cloudgrove_props 9, cloudgrove_yards 9,
willowmere_props 8, cloudgrove_canopy 7, living_world 3) — fresh
checkouts re-import them with fresh UIDs/params (canopy instances=0
failure mode in #546). Slice: pin Godot-generated sidecars + guard
smoke so count stays 0. No script/scene files touched.
QA 2026-12-21 result: 53 shipped GLB sidecars pinned (123 excluded
need none); export_filter_audit sidecar checks now git-index based
(untracked-on-disk no longer passes), pinned dirs accept Basis
mode=4, JPG census added. Audit PASS, was stale-red on main.
Next QA: two-browser/schemas owed (MP), village lamp spike (opt).


## Multiplayer server-wide world chat 2026-12-21 (ember/multiplayer-world-chat-global-20261221)
World channel was the last social surface fragmented per map/instance:
each instance built its own social module, so world chat + join history
never crossed from Chimecross to Cloudgrove or an overflow instance,
unlike /who, whisper and LFG (already server-wide). Presence now
injects one shared worldChatHistory; world delivery iterates the
server-wide everyone map, skipping homePhase peers (hideForHome
exclusion preserved) with canReceive + recipient mute/block filtering
unchanged. Nearby (22u) and party stay instance-scoped (parties are
per-instance by construction). Server-only, wire format identical, no
schema/save change; 1.8s cooldown + dedupe already bound broadcast.
New test/world_chat_global.test.js 4/4 (cross-instance exactly-once,
nearby/party isolation, mute + home exclusion, shared mute-filtered
join history, legacy-wiring isolation).
Next multiplayer: trade-invite mute/hidden-presence + decline cooldown
(mirror duel); legacy guest position first-packet teleport tightening
(compat decision); two-browser post-[deploy]; schemas 012-015 prod.
## QA claim 2026-12-21 02:07 MST (ember/qa-unknown-id-deref-20261221)
Unknown-id deref probe (queued Dec 19 cover, after #436 hostile-save):
bag/inventory + party/chorling + waystone ids in saved flags vs
unguarded dictionary derefs. Slice: sanitize/guard + smoke lock.
QA 2026-12-21 result: ensure_gear now requires slot+kind+slot-match
(wrong-kind/swapped/invented-duplicate gear dropped); load prunes
unknown bag/bank/quest (bounty kept)/bell ids, normalizes waystones
(known/deduped/Chimecross); equip/use/compare/gear_bonus/ferry_fee
guard unknown ids. Party/chorling paths already guarded (audited).
save_corrupt_fallback_smoke 56->80/0. Next QA: two-browser/schemas
owed (MP), village lamp spike (opt).
## Multiplayer claim 2026-12-21 02:34 MST (ember/multiplayer-trade-invite-antigrief-20261221)
Trade-invite anti-grief (queued by #554): mirror duel invite rules —
muted/blocked/hidden-presence recipients not signalled, decline
cooldown so a declined inviter cannot immediately re-spam. Server
trade-invite path + tests only; no client/HUD files (PR #543 claim).
## Multiplayer trade-invite anti-grief 2026-12-21 (ember/multiplayer-trade-invite-antigrief-20261221)
Trade invites were the last invite surface ignoring mute/hidden: only a
DB block check, leaking economy_trade_blocked, and decline (recipient
Cancel in invite phase) could be answered with a re-invite after 400ms.
Now mirrors duel: filtered() both directions (session/durable mute,
cached block, showPresence=false) -> generic economy_trade_unavailable,
target hears nothing, DB block check kept as defense-in-depth under the
same generic code (settle-time economy_trade_blocked unchanged);
decline rests the account pair 30s both directions
(economy_trade_cooldown), inviter withdraw / post-accept cancel free;
accept re-validates privacy. Server-only, no client/HUD files (#543
untouched), no schema/save change. New test/trade_invite_antigrief
4/4 (8-mutation filter matrix, decline rest + expiry, free cancels,
mute-after-invite accept block). Server 459/0/2skip.
Next multiplayer: legacy guest first-packet teleport tightening
(compat decision); two-browser post-[deploy]; schemas 012-015 prod;
other-calling commissions spec.

## QA claim 2026-12-21 02:37 MST (ember/qa-save-numeric-20261221)
Numeric-magnitude probe (after #555 unknown-id sanitize): Store.valid
_whole() has no upper bound and pos coords are only finite-checked, so
coins/xp/bag-count 1e20 is Store-valid, loads via int() as INT64_MIN
(verified Godot 4.7.2), and the journey can never re-save (negative
counters fail valid on write). Slice: clamp magnitudes at load +
bound pos, smoke lock in save_corrupt_fallback. No other lanes' files.
QA 2026-12-21 result: magnitudes clamp at load (counters/counts 1e9,
xp 1e6, roster level 100, build attrs/talents/ranks 10000), pos past
4096 wakes at HOME, murmurs/sluices deduped to known ids (fake
rewards/tower closed), options.ui clamped, wrong-typed build
path/path2/granted dropped. save_corrupt_fallback 80->95/0.
Next QA (audited, unclaimed): Fogwood draw profile (468 ceiling vs
400 budget, ledger lowest_dimension); particle range-cull lock
(3 ambient builders, ~600 particles, no visibility_range_end);
town_daily_life clearance recheck (ledger known-red, no fix on
record); startup budget asserts. Two-browser/schemas owed (MP).

## Retro 2026-12-21 02:46 MST (self-recursion lane, main through #556)
Gap audit since #296 (2026-12-19 00:46 retro): ~260 PR numbers,
duplicates 1 wasted (#530 accord-eighth closed unmerged,
superseded #534), blocked 0 new (Vercel quota root-fixed
dfde70dd), known-reds cleared 3 (m32 #310, opt_visibility #546,
export_filter #550), smoke floor 446->633, kit avg
45.3KB/918 -> 41.1KB/838, placement/interiors 100% held,
Multi ~72->~73% merged-not-live. Lessons -> rules:
1. Retro single-point failure: snapshot sat at #296 for 260 PRs
   and still listed fixed m32 as known-red. Snapshot now has a
   >20-PR fallback refresher (above); retro owns lessons only.
2. Ledger-only rule evolved: ~15 wave-closeout ledger PRs
   (#452-#552) returned after the fold rule, but floors rose
   446->632 through them and Vercel push cost is gone
   (dfde70dd). Rule now: closeout PR allowed ONLY if it
   tightens a floor/ceiling to actual; pure history folds into
   the next wave PR.
3. Topic claim check must include CLOSED PRs: #530 vs #534
   accord-eighth — grep open+closed titles for topic+ordinal
   before building a numbered round.
4. Audits check git-index, not disk (#550: untracked .import
   sidecars passed on disk, 53 shipped GLBs unpinned); an audit
   red on clean main gets an owner + fix slice within a wave,
   never carried (m32/opt_visibility/export all eventually
   fixed — sooner is cheaper).
5. Scripted smoke transforms: diff per-round counts, not just
   totals (#553 rename duplicated a round entry, total still
   matched); test clocks >=100000 vs chat cooldown (#554);
   warm --import is step 1 in any fresh/copied worktree before
   interpreting SCRIPT ERRORs (#546/#547 stale cache: 228
   spurious instantiate errors).
Next improvement: systems % denominator audit (QA, carried 4x —
   board Assets/Story/Perf rows are seed-stale until then);
   two-browser + schemas 012-015 (MP) to move Multi % live.

## QA claim 2026-12-21 03:07 MST (ember/qa-particle-cull-20261221)
Particle range-cull lock (queued #558): 3 fixed ambient builders
(settlement_ecosystem motes, swamp_deep dragonflies, willowmere_swamp
fireflies) set visibility_aabb but no visibility_range_end, so ~600
particles simulate/draw from any distance. Slice: 58m+spread cull
(margin 6, mist pattern) + smoke lock. Player-following main
fireflies/weather and combat one-shots excluded. No other lanes' files.
QA 2026-12-21 result: 18 fixed ambient emitters (settlement motes
120, swamp fireflies 396, dragonflies 140 = 656 full / 268 Lite)
now range-cull 58m+spread margin 6; player-following main
fireflies/weather + combat one-shots exempt by design. Locks:
draw_call_cull runtime+source asserts, opt_visibility pipeline
scan of every Particles3D.new site (main/combat allowlisted).
Also world_stream shadow_cull guard (smoke mocks lacked it,
pre-existing SCRIPT ERROR in draw_call_cull). Queue correction:
town_daily_life clearance was fixed #532 (mend scene nudge),
static recheck clear — strike that queue line; runtime recheck
still owed. Next QA: Fogwood draw profile (468 vs 400),
startup budget proxy asserts (tests/plates uncached, no
wall-clock), town_daily_life runtime recheck.
## MP claim 2026-12-21 03:04 MST (ember/multiplayer-legacy-teleport-20261221)
Legacy guest position gate: first packet unchecked (lastMove=0) =
teleport anywhere +-5000; idle time earns unbounded jump credit.
Slice: standable-ground gate on every legacy packet (compat: first
packet still free within map ground) + 1s cap on speed credit.
Server-only world_presence + tests. No client/HUD files (#543).
MP 2026-12-21 result: legacy position packets must land on standable
ground for the joined map (first packet distance-free within map for
saved-position compat; off-map/river/wall rejected
movement_out_of_bounds) and speed credit caps at 1s (max step 26u,
idle banking closed). New test/legacy_position_gate; world_movement
legacy case + world_presence river coord updated. Server 460/0/2skip.
Next multiplayer: two-browser post-[deploy]; schemas 012-015 prod;
other-calling commissions spec.

## Placement claim 2026-12-21 03:22 MST (ember/placement-thin-rooms-b7-20261221)
Thin-room batch 7: Lebellia civic six (queued after batch 6 #560),
+2 second-instance area props each, no new bytes; south blocked
by civic b2/b3, north flanks. Files: thin_room_interior_props,
thin-room smoke/shot, coordination. Willowmere (assets b3),
story wave 50, HUD #543 untouched.
Placement 2026-12-21 result: thin-room batch 7 — Lebellia civic
six (lebellia_court/exchangehall/foundry/conservatory/
embassyhall/freighthall, 4 bespoke each) +2 second-instance
area props each (12, no new bytes) on north-wall flanks
(+-2.9, -3.85; south blocked by b2/b3). Court calendar peg
counter + speaker's lectern bell, Exchange weighing scale +
seed spinner, Foundry tuning fork rack + rope winch,
Conservatory petal planters + seed sorting table, Embassy
banner stand + ward pigeonholes, Freight queue rope posts +
rope crate stack. Record/host/rest/chest/gather, civic
furniture, b2/b3 pairs clear; streamed, +2 draws/room, no
lights. Smoke thin_room 2144/0, selftest failures 0.
Inside stays 83/83 uniquely dressed. Next interior slice:
Cloudgrove trio aether/starweft/nimbus (4 bespoke each).

## Ember assets 2026-12-21 (ember/foundry-willowmere-interiors-b3-20261221)
Interior queue: willowmere_interiors_b3 built+placed, 2 props each
in willow_reedmarket, willow_archive, willow_row_reed,
willow_row_heron, willow_quay_hut, willow_sedge_kiosk — turtle
reed/shell/marsh identity, distinct from willowmere_interiors +
willowmere_interiors_b2 layers in the same rooms. Eleven props
take the free north-wall band (z -3.05..-3.2), sedge sampling
stand mid-east floor; entry corridor and rest/inspect/chest/
gather/counter spots clear (placement smoke). +2 draw calls/room
streamed, none outdoors, no new lights, shadow off. Next interior
slices: smithy/bellkeeper_cottage/sunleaf_tailor second pass or
next thin region; do not re-dress the six Willowmere north walls
claimed above without checking PLAN footprints.

## QA claim 2026-12-21 03:37 MST (ember/qa-fogwood-draw-20261221)
Fogwood draw profile (queued #558/#561): 468 ceiling vs 400 budget
(ledger lowest_dimension). Slice: profile Fogwood spot by family/band
(draw_spot_census), cull/merge the dominator family following
#277/#546/#561 patterns, tighten ceiling toward budget + smoke lock.
No story/placement/HUD (#543)/MP files.
QA 2026-12-21 result: Fogwood already under budget — ceiling 468 was
Dec 18, never re-measured. On bce55513: census in-frustum 64
surfaces/140972 prims est, far-unculled only 6 surfaces of >14m
ground/structure planes (must stay); runtime --shot --fogwood
draws=289 prims=151746, two identical runs. Ledger ceilings
tightened to actual (468->289, 153784->151746); no code cull
warranted. Snapshot draw-ceiling line still says Fogwood 468
(retro-owned; superseded by this result + ledger).
Next QA: startup budget proxy asserts (no wall-clock),
town_daily_life runtime recheck, systems % denominator (carried).
## Placement claim 2026-12-21 03:57 MST (ember/placement-thin-rooms-b8-20261221)
Thin-room batch 8: lebellia_hearth/guildhall/archive + guild
(4 bespoke each) + bellkeeper_cottage/sunleaf_tailor (5 each,
assets queue note; smithy already thin-batched, smoke asserts
exactly 2/room), +2 second-instance
area props each, no new bytes. Cloudgrove trio aether/starweft/
nimbus deferred: assets cloudgrove_interiors_b4 claim in flight.
Files: thin_room_interior_props, thin-room smoke/shot,
coordination. HUD #543, story wave 51 untouched.
Placement 2026-12-21 result: thin-room batch 8 — lebellia_hearth
(lily tea trolley E, quilt drying rail W), lebellia_guildhall
(charter scroll case rack N centre, public notice board E),
lebellia_archive (map tube rack NW, ward record pigeonholes SE),
guild (wind chart rack + kite calibration frame, free south
wall), bellkeeper_cottage (hanging herb rack W, rain cape stand
SE; north wall kept for player furnishing), sunleaf_tailor
(moonreed loom frame NW, wide-brim hat stand NE). 12 props, no
new bytes, streamed +2 draws/room, no lights. Smoke thin_room
2494/0, selftest failures 0. Inside stays 83/83. Next interior
slice: Cloudgrove trio aether/starweft/nimbus once assets
cloudgrove_interiors_b4 lands (check its rooms first); after
that reeve (5) / bark caverns audit.

## MP claim 2026-12-21 04:12 MST (ember/multiplayer-commissions-20261221)
Other-calling commissions, synchronous trade-session pattern (no
escrow/schema): requester supplies materials + recipe coins + fee,
crafter must be calling-compatible + recipe-known, output to
requester, fee + training to crafter, both at base workshop, <=4u,
90s TTL, decline rests pair. Server-only this slice (repository
settleCommission + controller session + commission_v1 flag + tests);
client dispatch in scripts/world_presence.gd is HUD #543-claimed, so
client wiring follows after #543. Files: world_economy_repository,
world_economy_controller, world_presence.js flag, new commission
tests, M33 acceptance doc, coordination. Story/assets/HUD untouched.
MP 2026-12-21 result: commissions server slice — settleCommission +
commissionQuote (repository), commission session (controller,
commission_open/accept/terms/confirm/cancel), commission_v1 flag.
Requester pays mats+recipe coins+fee, crafter compatible+known,
output/learning to requester, fee+training to crafter, base workshop
only, decline rests pair. New test/world_commission 4/4. Client
wiring next after HUD #543 (world_presence.gd claimed). Next MP:
commission client panel post-#543; invite anti-grief completion
(friend-meet/guild decline); mail per-sender cap; two-browser/schemas.
## Ember assets 2026-12-21 (ember/foundry-cloudgrove-interiors-b4-20261221)
Interior queue: cloudgrove_interiors_b5 built+placed, 2 props each
in aether_windhouse, starweft_lens, nimbus_camp, perch, kitefen,
zephyr — owl/sky identity, distinct from hinterland_b2 +
cloudgrove + thin-room layers in the same rooms. All twelve take
the free north-wall band (z -3.1, scale 0.85); entry corridor and
rest/inspect/chest/gather/counter/resident spots clear (placement
smoke). +2 draw calls/room streamed, none outdoors, no new
lights, shadow off. Next interior slices: smithy/
bellkeeper_cottage/sunleaf_tailor second pass or next thin
region; do not re-dress the six Cloudgrove north walls claimed
above without checking PLAN footprints.
## QA claim 2026-12-21 04:10 MST (ember/qa-startup-budget-20261221)
Startup budget proxy asserts (queued #561/#567): lock cold-load
deferrals deterministically (tests/arrival plates uncached after
load(main.tscn), no wall-clock asserts). Files:
tools/main_startup_load_smoke.gd + ledger/coordination. HUD #543,
story/placement/MP untouched.
QA 2026-12-21 result: main_startup_load_smoke now asserts (was
print-only): 9 deferred resources uncached after load(main.tscn)
(tests/plates/film/aurora/village ogg/largest GLB/2 on-demand
scripts), 7 eager anti-vacuous, static preload-closure ratchet
377 res/338 gd/24 glb/3 png/5 ttf/8,725,868B, ceilings just above
actual, no wall-clock. Negative test proven (ceiling-1 -> exit 1).
town_daily_life runtime recheck (owed since #532) RAN and found
10 clearance failures both modes: survey/tea scenes overlapped
later-placed prop colliders; nudged survey z 0->-2, tea z -12->-11
(grid-probed clear rows). Next QA: systems % denominator (carried),
second-phase boot cache asserts, two-browser/schemas owed (MP).

## Placement claim 2026-12-21 04:22 MST (ember/placement-thin-rooms-b9-20261221)
Thin-room batch 9: reeve (5 bespoke) + five bark caverns
(seedroot_burrow/starweft_crypt/shellsong_grotto/
bramble_archive/wickbun_nest, 0 GLB, procedural only; queued
reeve/bark audit), +2 second-instance area props each on
south-wall entry flanks, no new bytes. Assets cloudgrove b5
rooms (aether/starweft/nimbus/perch/kitefen/zephyr), QA
startup, HUD #543 untouched. Files: thin_room_interior_props,
thin-room smoke/shot, coordination.
Placement 2026-12-21 result: thin-room batch 9 — reeve
(visitor cloak rack + ledger sorting desk, north wall) and
five bark caverns +2 second-instance area props each on
south-wall entry flanks (seedroot seed sorting/tally,
starweft_crypt star chart/lens cradle, shellsong_grotto
listening shells/tablet shelf, bramble_archive tool wall/
offering shelf, wickbun bark perch/moss cradle). 12 props,
no new bytes, streamed +2 draws/room, no lights; bark cache/
ecology/gather/foes/exits and reeve cot/table/toll desk/
board/cabinet/lantern/perch clear. Smoke thin_room 2819/0.
Inside stays 83/83 uniquely dressed; thin PLAN 51 rooms/102
props. Next interior slice: remaining bark four
(starweft_orrery/starpip_nest/shellsong_cistern/inknewt_nest,
same south-flank pattern), then academy trio side walls.

## MP claim 2026-12-21 04:34 MST (ember/multiplayer-social-antigrief-20261221)
Social-invite anti-grief audit ranked party invite first (stranger
popup, mute/hidden ignored, decline -> 3s re-spam): party-invite
parity with duel/trade in world_parties.js + tests. Friend-meet
dedupe/decline/mute and mail per-sender cap are the ranked next
slices. HUD #543, story/assets/placement/QA untouched.
MP 2026-12-21 result: party invites now refuse generically
(party_target_unavailable, target never notified, no cooldown spent)
when either side muted/blocked the other (session + cached durable
sets) or hid presence; accept re-validates the same filter; recipient
decline rests the pair 30s both directions (party_invite_cooldown),
freed slot still serves other targets. New
test/world_party_invite_antigrief 4/4; decline test in
world_parties updated to the rest. Next MP: friend-meet
dedupe+decline-rest+mute; mail per-sender cap; commission client
panel post-#543; two-browser/schemas owed.
## Retro 2026-12-21 04:46 MST (self-recursion lane, main f76b1d9f)
Window since #556/#559 retro: 15 merges (#560-#573 + long-lived
#543 HUD), duplicates 0, blocked 1 (gh API 401 persists; git
push/branch claims work), known-red NONE, smoke floor 633->639
(638 lane-tightened, 639 this retro =actual), kit 977->1001 avg 42131B/838 -> 41779B/830, Fogwood
289 under 400 budget (#567), Multi ~73->~75% merged-not-live.
Lessons -> rules:
31. Print-only smoke = no gate: main_startup_load_smoke exited 0
    regardless until #572 (750 asserts + negative test). Every
    smoke must be able to FAIL: assert count >0, exit code wired,
    negative test when adding a gate. QA: audit remaining smokes
    for print-only/assert-less files.
32. Owed rechecks hide regressions: town_daily_life recheck owed
    since #532 found 10 clearance failures when finally run
    (#572). Owed runtime recheck = known-red in snapshot until
    run; run within next wave or escalate, never carry silently.
33. PR number != merge order: #543 claimed pre-#556 merged after
    #573; snapshot open-claim line was stale on arrival. Quote
    main SHA with as-of; merging lane clears its own claim line.
34. Lane-tightened ratchets work: floors/maxima all = actual
    without retro intervention (closeout rule #559). Retro now
    verifies, lanes tighten same-wave.
35. Worktrees never on /tmp (512M tmpfs, index reset fails on
    11922-file checkout) — use ~/workspace/projects/.
Next: systems % denominator + board-basis reconcile (QA, carried
5x — propose denominator, don't just carry); print-only smoke
audit (QA); two-browser/schemas (MP).
## QA claim 2026-12-21 04:37 MST (ember/qa-boot-phase2-20261221)
Second-phase boot cache asserts (queued #572): extend
tools/main_startup_load_smoke.gd past load(main.tscn) to
instantiate + 3 frames at title. Files: that smoke +
coordination. HUD #543 merged mid-slice; story/placement/MP
untouched.
QA 2026-12-21 result: phase2 asserts title state (game not
started, title visible, select hidden, arrival idle), 7 heavy
deferred still uncached at title (tests/plates/film/aurora/
largest GLB/frontier_polish), 4 eager anti-vacuous
(settlement_ecosystem, title music ogg, lebellia_ring via
Weather.zone_at, god-rays). Audit correction: chimecross_home
.ogg + lebellia_ring.gd are title-eager by design, not
deferred; logs.glb is NOT title-eager (first run caught it,
assert dropped — negative proof). Never new_game in this
smoke: begin_play loads the plates. Next QA: systems %
denominator (carried, 4 retros), C04.6 stale-test one-command
green, two-browser/schemas owed (MP).
## Ember assets claim 2026-12-21 (ember/foundry-chimecross-interiors-b3-20261221)
Interior queue: chimecross_interiors_b3 — 12 NEW frog/Chimecross
props, 2 each in inn, store, smithy, brewery, mill,
bellkeeper_cottage (north wall kept for player furnishing),
distinct from chimecross_interiors + b2 + thin-room layers.
Files: tools/build_chimecross_interiors_b3.py,
art/models/chimecross_interiors_b3/, scripts/chimecross_b3_interior_props.gd,
one hook line in scripts/interiors.gd, placement smoke/rooms
shot, kit doc, ledger. HUD #543/story/MP untouched.
Ember assets 2026-12-21 result: chimecross_interiors_b3 built+
placed, 2 props each in inn/store/smithy/brewery/mill/
bellkeeper_cottage — frog rain/reed/lily/kettle/quilt/chorling
identity, distinct from chimecross_interiors + b2 + thin-room
layers; bellkeeper north wall kept for player furnishing.
Smoke chimecross_b3 467/0. +2 draws/room streamed, no lights.
Next interior slice: next thin region / second pass; do not
re-dress these six rooms' claimed spots without checking PLAN.

## Placement claim 2026-12-21 04:52 MST (ember/placement-thin-rooms-b10-20261221)
Thin-room batch 10: remaining bark four
(starweft_orrery/starpip_nest/shellsong_cistern/inknewt_nest,
queued batch 9 #573) + next thinnest rooms from audit,
+2 second-instance area props each, no new bytes.
Files: thin_room_interior_props, thin-room smoke/shot,
coordination. Assets chimecross b3, QA boot-phase2 untouched.
Placement 2026-12-21 result: thin-room batch 10 — remaining
bark four (starweft_orrery map board + driftglass sorter,
starpip_nest starpip perch + skydew still, shellsong_cistern
highwater post + undated drawing easel, inknewt_nest shell
perch + rain basin; south flanks) + academy trio side walls
(cloudgrove_academy council perch arc + blue ink desk,
cloudgrove_laboratory shard cabinet + herb press table,
cloudgrove_scriptorium ledger stand + seed journal desk).
14 second-instance props, no new bytes, streamed +2 draws/room,
no lights. WIRING FIX: bark rooms early-return in
Interiors._room before shared prop builds, so batch 9's bark
props never spawned live; thin build now called inside the
bark branch + smoke source lock. Smoke thin_room 3220/0,
selftest failures 0. Inside stays 83/83; thin PLAN 58/116.
Next interior slice: Cloudgrove art-kit rooms audit
(lapis_hearth/sage_house thinnest, 3 furnish rows each).

## MP claim 2026-12-21 05:04 MST (ember/multiplayer-friend-meet-antigrief-20261221)
Friend-meet anti-grief parity (ranked next in #575 audit):
dedupe + mute/block/hidden filter + decline rest for meet
invites in multiplayer/server + tests, mirroring party/trade.
Story/assets/placement/QA/HUD untouched. Mail per-sender cap
and commission client panel remain queued next.
MP 2026-12-21 result: friend-meet invites mirror party/trade
anti-grief — mute/block/hidden (session + cached durable) either
direction refuses generically (social_target_unavailable, target
never notified, target socialEnabled now checked), one pending
invite per source+target (social_meet_cooldown, original stays
acceptable), max 3 pending per source, new meet_decline action
(client Dismiss wired) rests the account pair 30s both
directions and tells the source; accept re-validates the filter.
New test/world_meet_antigrief 4/4; server 472/0/2skip, selftest
650/0, m32 social UI smoke PASS. Next MP: mail per-sender cap;
commission client panel; two-browser/schemas owed.

## Placement claim 2026-12-21 05:22 MST (ember/placement-thin-rooms-b11-20261221)
Thin-room batch 11: Cloudgrove art-kit rooms audit tier
(lapis_hearth/sage_house thinnest + next thinnest not in thin
PLAN), +2 second-instance area props each, no new bytes.
Files: thin_room_interior_props, thin-room smoke/shot,
coordination. Assets lodge b3 / QA smoke-exit / story w54
untouched.
## QA claim/result 2026-12-21 (ember/qa-smoke-exit-contract-20261221)
Print-only smoke audit (retro rule) + systems denominator proposal.
Files: tools/smoke_exit_contract_smoke.gd (new), 7 atlas smokes,
world_tree_joined_finale, plains_watch_rollback,
cloudgrove_buildings, activity_routes, squall_vfx, ledger,
coordination. Story wave54 / MP friend-meet untouched.
Audit: 0/640 smokes print-only (544 counter-style, 97 fail-fast,
ok-and/fail() rest; selftest conditional quit). Real hole was
failure-as-SKIP: run_smokes.py treats exit 2 as env SKIP and exits
0; 9 failure branches quit(2) -> quit(1) (7 exclusive atlas bad
cell, finale earned-checkpoint, plains rollback missing actor x2;
scratch/env gates keep 2). New contract smoke statically locks all
641: conditional/nonzero quit, failure mechanism, >=1 assertion
site, no push_error->quit(2) failure branch (env gates phrase via
ENV_GATE_PHRASES); synthetic print-only/SKIP samples prove it
bites. Also: cloudgrove_buildings source-footprint cross-check
(was print-only, 17 footprints vs manifest, checks 21->39),
activity_routes anti-vacuous floor n>=12 (actual 16), squall
_check counts failures (was only print-only helper).
Systems denominator PROPOSAL (QA owns; retro: propose, not carry):
Perf/QA = 25 core x4 + 5 stretch x4. Done core 15 (Fogwood/
orchard/roots/village draws, Fogwood prims, kit weight, colour 0,
texture budgets, smoke floor/no known-red, selftest 0, save
hardening, export pinning, raw-load 0, C02 flip, startup proxies)
+ stretch 1 (boot phase2) = 64/120. Open core: orchard prims
396k>350k, roots prims 429k>350k, Lite draws/prims unmeasured,
C04.6 one-command green (this audit closes print-only part),
C02.5 unassisted browser run, C04.3 first-visit, C04.4 UHD630,
C04.5 devices, soak/physical QA. Assets ~102/120 (coverage ratios
100 + LW integration stretch), Story ~72/120 (33/46 scenes equiv;
needs recount slice). Adopting these means Overall ~98 cannot be
held (mean ~88) - retro/board owner to adopt or amend; until then
Assets/Story/Perf-QA rows stay labelled seed-stale.
Next QA: frozen-spot draw/prim re-measure at HEAD (orchard/village
ceilings sit at budget), Lite draw/prim measurement, hotpath
median gate.
## Story claim 2026-12-21 05:00 MST (ember/story-wave54-opensky32-hinterland16-20261221)
Wave 54: open-sky thirty-second (+2 plains/+3 windgrass neighbours,
279->288) + hinterland sixteenth asks (135->144), journal/chain
1201->1219. Files: scripts/ch5_open_sky_neighbours.gd,
scripts/hinterland_residents.gd, scripts/journal_waymarks.gd,
chain/journal/prior-wave smokes, new wave54 smoke. Assets/
placement/QA/MP untouched.
Story wave 54 result: open-sky thirty-second 279->288 (+2 plains/
+3 windgrass), hinterland sixteenth 135->144 (eighth-ask doors),
journal/chain 1201->1219. Smokes wave54 1626/0, chain 54020/0
errands=1219, journal 13471/0, regressions 27/30/33-53 green,
selftest 650 PASS failures 0. Next story slice: wave 55 open-sky
thirty-third (+3 plains/+4 windgrass) + core/keepers sixteenth.
## Ember assets claim 2026-12-21 (ember/foundry-lodge-interiors-b3-20261221)
Interior queue: lodge_interiors_b3 — 12 NEW props, 2 each in the
six lodges lodge_marsh, lodge_amber, lodge_glass, lodge_ember,
lodge_star, lodge_root (north-wall flanks x=+-3.6, z=-3.8), each
lodge distinct by keeper trade; distinct from lodge_interiors
(side walls), lodge_interiors_b2 (south wall), thin-room batch5.
Files: tools/build_lodge_interiors_b3.py,
art/models/lodge_interiors_b3/, scripts/lodge_b3_interior_props.gd,
one hook line in scripts/interiors.gd, placement smoke/rooms
shot, kit doc, ledger. Placement thin-rooms-b10 (bark) untouched.
Ember assets 2026-12-21 result: lodge_interiors_b3 built+
placed, 2 keeper-trade props each on the north-wall flanks of
lodge_marsh/lodge_amber/lodge_glass/lodge_ember/lodge_star/
lodge_root — each lodge distinct by keeper (Sedgewick/Aster/
Nacre/Cinderwick/Vesper/Morrow), distinct from lodge_interiors
+ b2 + thin-room batch5 layers; amber gust rack z -3.72 clears
wall vane. Smoke lodge_b3 475/0. +2 draws/room streamed, no
lights. Next interior slice: next thin region / second pass;
do not re-dress these lodges' claimed spots without checking
PLAN.
Placement 2026-12-21 result: thin-room batch 11 — Cloudgrove
art-kit six +2 second-instance props each (12, no new bytes):
lapis_hearth storm-curtain laundry line + supper tea trolley,
sage_house kitefen silk rack + second moonreed loom,
forgotten_citadel cloud anchor rock NW + driftglass shard
cabinet east (wardens hold south flanks),
windwright_exchange route board + kite silk stock,
wind_festival bunting + festival sash stand,
celestial_harbor sky lantern post + mooring rope spool rack.
Audit correction: lapis/sage are 5 furnish GLBs, not thinnest
(forgotten 3, exchange 4). Smoke thin_room 3518/0, selftest
650/0/0 SCRIPT ERROR. Thin PLAN 64/128. Inside stays 83/83.
Next interior slice: remaining Cloudgrove art-kit nine
(aerie_commons/hanging_gardens/skyroot_archive/convocation/
forbidden_library 5 each, proving 7, eternal_palace/
royal_aerie 8, grandmaster 12) — same south-flank pattern
where free, verify IN layouts first.
## MP claim 2026-12-21 (ember/multiplayer-mail-sender-cap-20261221)
Mail per-sender cap: one sender must not fill a recipient's
20-slot inbox. Files: multiplayer/server social/mail modules +
tests, coordination. Client/assets/story/QA untouched.
MP result: mail per-sender unread cap MAX_UNREAD_PER_SENDER=5
(one account could fill all 20 inbox slots in ~34s and lock out
everyone for 14 days). Reading frees the sender's slot; cap is
per account (alt characters share it), checked before the total
cap and swallowed silently like mute/block so senders cannot
probe read state or inbox fullness. Enforced in both stores:
memory letters carry internal sender; repository counts unread
by sender inside the advisory-locked insert ("sender_cap"
sentinel). Server tests + selftest 650/0. Next MP: commission
client panel (world_presence.gd, HUD #543 merged); two-browser/
schemas 012-015 prod still owed. Multi ~76% merged-not-live.
## Story claim 2026-12-21 05:31 MST (ember/story-wave55-opensky33-core16-20261221)
Wave 55: open-sky thirty-third (+3 plains/+4 windgrass home-side
next offset, 288->297, none repeats thirty-second door, targets
once) + core/keepers sixteenth asks (8, Items quests 230->238,
chain-gated on each giver's fifteenth from wave 53), journal/chain
1219->1228. Files: scripts/ch5_open_sky_neighbours.gd,
scripts/items.gd, scripts/journal_waymarks.gd, scripts/tests.gd,
chain/journal/prior-wave smokes, new wave55 smoke. Placement
thin-rooms-b11, assets/QA/MP untouched.
Story wave 55 result: open-sky thirty-third 288->297 (+3 plains/
+4 windgrass), core/keepers sixteenth 8 (Items 230->238),
journal/chain 1219->1228. Smokes wave55 1022/0, chain 54415/0
errands=1228, journal 13570/0, regressions 27/30/33-54 green,
selftest 654 PASS failures 0. Next story slice: wave 56 open-sky
thirty-fourth (+1 plains/+1 windgrass) + hinterland seventeenth.
## Ember assets claim 2026-12-21 (ember/foundry-lebellia-civic-b5-20261221)
Interior queue: lebellia_civic_interiors_b5 — 12 NEW props, 2 each
in lebellia_court, lebellia_exchangehall, lebellia_foundry,
lebellia_conservatory, lebellia_embassyhall, lebellia_freighthall
(north side-wall segments x=+-5.15, z=-3.3, yaw +-PI/2, scale
0.75; conservatory nudged to north corners x=+-4.95, z=-3.95,
scale 0.62 to clear garden furniture), each distinct by keeper
(Alderwick/Cassia/Opal/Primrose/Hazel/Cinnabar); distinct from
civic b2/b3, thin-room north pair and code furniture.
Files: tools/build_lebellia_civic_interiors_b5.py,
art/models/lebellia_civic_interiors_b5/,
scripts/lebellia_civic_b5_props.gd, one hook line in
scripts/interiors.gd, placement smoke/rooms shot, kit doc,
ledger. Placement thin-rooms-b11 (Cloudgrove) + story wave55
untouched.
Ember assets 2026-12-21 result: lebellia_civic_interiors_b5
built+placed, 2 keeper-trade props each on the north side-wall
segments of lebellia_court/lebellia_exchangehall/
lebellia_foundry/lebellia_embassyhall/lebellia_freighthall
(conservatory low pair in north corners clearing garden
furniture) — each room distinct by keeper
(Alderwick/Cassia/Opal/Primrose/Hazel/Cinnabar), distinct from
civic b2+b3+thin-room north+code furniture layers; foundry
cane rack east so basin clears west furniture. Smoke
lebellia_civic_b5 453/0, selftest 650/0. Avg 22.6KB/432 tris.
+2 draws/room streamed, no lights. Next interior slice: next
thin region / observatory+posthouse second pass; do not
re-dress these rooms' claimed spots without checking PLAN.
## Placement claim 2026-12-21 (ember/placement-thin-rooms-b12-20261221)
Thin-room batch 12: next six Cloudgrove art-kit rooms
(aerie_commons/hanging_gardens/skyroot_archive/convocation/
forbidden_library/proving) +2 second-instance props each (12,
no new bytes), south-flank pattern where free, IN layouts
verified first. Files: scripts/thin_room_interior_props.gd,
tools/thin_room_interior_placement_smoke.gd, thin_rooms_shot,
coordination. Assets willowmere-b3/lebellia-b5, QA, story, MP
untouched.
Placement 2026-12-21 result: thin-room batch 12 — next
Cloudgrove art-kit six +2 second-instance props each (12, no
new bytes): aerie_commons feather post box + scholar perch,
hanging_gardens nursery tray + dew funnel rack,
skyroot_archive roost shelf west-south + first-flight slate
east side (gate holds east south flank), convocation regalia
sash stand + guild banner, forbidden_library blank-folio
press + seal stamp desk, proving moonphase dial + orbital
orrery on south arena edge. Smoke thin_room 3839/0, selftest
652/0/0 SCRIPT ERROR. Thin PLAN 70/140. Inside stays 83/83.
Next interior slice: last Cloudgrove art-kit three
(eternal_palace/royal_aerie 8 each, grandmaster 12) — verify
IN layouts, then thin-room audit is complete; perf slice
after.

## QA claim 2026-12-21 (ember/qa-frozen-spot-lite-draw-20261221)
Frozen-spot draw/prim re-measure at HEAD + Lite draw/prim
measurement (next QA from #580; orchard/village ceilings sit at
budget, Lite unmeasured). Files: draw census/ceiling smokes,
ledger, coordination. Story w55 / assets lebellia-b5 / MP mail
untouched.
QA 2026-12-21 result: frozen-spot re-measure at #583 HEAD +
first Lite measurement, 4 spots x full/Lite x 2 reps runtime
--shot (gl_compatibility 1280x720), every pair identical.
Full draws/prims: orchard 365/402154, roots 312/428834,
fogwood 289/151746 (exactly at ceiling), village steady
286/377462. Lite: orchard 319/161998, roots 296/174758,
fogwood 250/74322, village 247/253972. Ledger: orchard draws
400->365, roots 350->312, roots prims 508412->428834, village
steady + 8 Lite ceilings added at actual. REGRESSION: orchard
prims 402154 breaches 396466 ceiling (+5688) — ceiling kept,
not raised. Budget truth: desktop draws all <400, prims >350k
at orchard/roots/village; Lite prims <180k except village,
Lite draws 247-319 all >200 budget (Lite cuts shadow prims
~60%, resident surfaces barely move). --shot + census now
print lite=. Snapshot draw line (Fogwood 468) is stale vs
ledger 289 — retro to refresh. Next QA: orchard prim cut
(402k->396k ceiling, then 350k budget), Lite draw cut toward
200 (resident-surface cull/batch, not shadows), hotpath
median gate.
## MP claim 2026-12-21 (ember/multiplayer-commission-panel-20261221)
Commission client panel: wire #570 server commissions into the
client (requester offer + crafter accept/decline, notices).
Files: scripts/world_presence.gd (economy/trade UI), new smoke,
coordination. Assets/story/placement/QA untouched.
MP result: commission client panel wired to #570 server —
Commissions tab in Field Satchel (catalog-gear picker since
state.recipes is own-calling only; server quote reveals
materials), invite accept/decline, requester terms (qty 1-10,
fee 0-100000), quote breakdown both sides, both-confirm,
/commission [Name], player-menu "Commission Craft", gated on
commission_v1, junk-packet normalization. Marketplace tab
index now via _market_tab(). m33 smoke extended (invite/
terms/quote/confirm/close/junk), server 473/0/2skip,
selftest 652/0/0 SCRIPT ERROR. Multi ~77% merged-not-live.
Next MP: two-browser post-[deploy]; schemas 012-015 prod.
## Story claim 2026-12-21 06:01 MST (ember/story-wave56-opensky34-hinterland17-20261221)
Wave 56: open-sky thirty-fourth (+1 plains/+1 windgrass home-side
next offset, 297->306, none repeats thirty-third door, targets
once) + hinterland seventeenth asks (144->153, next-ask doors,
none repeats sixteenth, targets once), journal/chain 1228->1246.
Files: scripts/ch5_open_sky_neighbours.gd,
scripts/hinterland_residents.gd, scripts/journal_waymarks.gd,
chain/journal/prior-wave smokes, new wave56 smoke.
Assets/QA/MP/placement untouched.
Story wave 56 result: open-sky thirty-fourth 297->306 (+1 plains/
+1 windgrass), hinterland seventeenth 144->153 (second visits
to ninth-ask doors), journal/chain 1228->1246. Smokes wave56
1653/0, chain 55209/0 errands=1246, journal 13768/0,
regressions 27/30/33-55 green, selftest 654 PASS failures 0.
Next story slice: wave 57 open-sky thirty-fifth (+2 plains/
+2 windgrass) + core/keepers seventeenth.
## Placement claim 2026-12-21 (ember/placement-thin-rooms-b13-20261221)
Thin-room batch 13: last Cloudgrove art-kit three
(cloudgrove_eternal_palace/cloudgrove_royal_aerie/
cloudgrove_grandmaster) +2 second-instance props each (6,
no new bytes), south flanks +-3,3.85 verified clear of
sigil/arch/beacons/reliquary/lens, divans/lanterns/
tapestries/dispatch, weapon wall, entry/inspect/claim
spots. Files: scripts/thin_room_interior_props.gd,
tools/thin_room_interior_placement_smoke.gd, thin_rooms_shot,
coordination. Assets willowmere-b4, QA, story, MP untouched.
Placement 2026-12-21 result: thin-room batch 13 — last
Cloudgrove art-kit three +2 second-instance props each (6,
no new bytes): eternal_palace blank-folio press + prism
lens shelf, royal_aerie guild banner + scholar perch,
grandmaster moonphase dial + wind chart rack, south
flanks. Smoke thin_room 4017/0, selftest 652/0/0 SCRIPT
ERROR. Thin PLAN 73/146 — thin-room audit complete.
Inside stays 83/83 uniquely dressed. +2 draws/room
streamed, no lights, no new bytes. Next placement slice:
perf (C04.7/C04.8 baking/cull) or population audit;
interiors alternate per mandate.

## QA claim 2026-12-21 (ember/qa-orchard-prim-cut-20261221)
Orchard prim cut: 402154 breaches 396466 ceiling (#589
regression). Profile orchard spot by family, cut prims at
source (no visual/2.5D change), re-measure, tighten ledger.
Files: scenery/prop builders as profiled, draw census,
ledger, coordination. Story/assets/MP/placement untouched.
QA 2026-12-21 result: orchard prim regression cleared.
Village tuft blade CylinderMesh rings=1+caps = 20 prims x2600;
top is a point, bottom buried -> rings=0, caps off = 8 prims,
same silhouette. Region-vistas grass blade same cut.
Runtime --shot orchard prims 402460->371260 (-31200 exactly),
draws unchanged, screenshot pixel-identical (diff 0.0).
Ledger orchard_prims_max 396466->371566. Blade locked at
8 prims/instance in qa_lite_environment_smoke (10/0 both
modes); draw_call_cull 453/0. Audit-ranked next QA: flower
mesh 7->5 heads (-33k, orchard under 350k budget), flora
patch cells 24->12m (draw-ceiling risk), Lite 52m sweep fix
(assigns flat 52 not min(); raises tight Lite ranges and
blocks join_kit_landmarks range==58 eligibility).
## Story claim 2026-12-21 06:31 MST (ember/story-wave57-opensky35-core17-20261221)
Wave 57: open-sky thirty-fifth (+2 plains/+2 windgrass home-side
next offset, 306->315, none repeats thirty-fourth door, targets
once) + core/keepers seventeenth asks (Items quests 238->246,
chain-gated on each giver's sixteenth from wave 55),
journal/chain 1246->1255 (core Items quests are Story-tab,
outside journal ledger; journal grows by 9 open-sky).
Files: scripts/ch5_open_sky_neighbours.gd, scripts/items.gd,
scripts/tests.gd, scripts/journal_waymarks.gd,
chain/journal/prior-wave smokes, new wave57 smoke.
Assets/QA/MP/placement untouched.
Story wave 57 result: open-sky thirty-fifth 306->315 (+2 plains/
+2 windgrass), core/keepers seventeenth (Items quests
238->246), journal/chain 1246->1255. Smokes wave57 1040/0,
chain 55604/0 errands=1255, journal 13867/0,
regressions 27/30/33-56 green, selftest 654 PASS failures 0.
Next story slice: wave 58 open-sky thirty-sixth (+3 plains/
+3 windgrass, 315->324) + hinterland eighteenth (153->162,
second visits to tenth-ask doors), journal/chain 1255->1273.

## MP claim 2026-12-21 (ember/multiplayer-social-decline-rest-20261221)
Friend + guild invite decline rest: last invite surfaces without
decline protection (party/meet/trade/duel/commission already rest).
Declining a pending friend request rests that direction 24h;
declining a guild invite rests that guild->account 24h (officer
rotation cannot bypass). In-memory bounded maps, no schema.
Files: multiplayer/server/world_social_repository.js,
world_repository.js (clock pass-through), new server test,
scripts/world_presence.gd error strings, coordination.
Assets/story/placement/QA untouched.
MP result: friend + guild decline rest merged — declining a
pending friend request (Remove on incoming) rests that
direction 24h (social_request_cooldown, directional, decliner
may still ask); declining a guild invite rests guild->account
24h (guild_invite_cooldown, officer rotation cannot bypass,
other guilds unaffected). Cancelling own outgoing request and
removing an accepted friend uncooled; accept clears rests so
they cannot resurrect after unfriend; block still wins generic.
Bounded in-memory maps (10k, restart clears, no schema);
clock injected through world_repository for tests. Client
error strings added. New test world_social_decline_rest 2/2,
server 475/0/2skip, selftest 652/0/0 SCRIPT ERROR.
Multi ~77% merged-not-live. Next MP: report-flow hardening
(shared store + dedupe + server-captured context, no schema);
two-browser/schemas 012-015 prod still owed.
## Retro 2026-12-21 06:46 MST (window #574-#596, 21 merges/2h)
Metrics: duplicates 0, closed-unmerged 0, known-red 0 new
(orchard prim breach #589 cleared #595), smoke floor 645->647
=actual, kit 1001->1037 avg 41779B/830->41130B/817, thin-room
audit complete #594, Multi ~75->~77 merged-not-live.
Lessons -> rules (all lanes):
36. Denominator adopted (#580 QA proposal, carried 5 retros):
    board re-based Overall ~98->~88 with basis in snapshot;
    Story ~72 provisional until recount slice. Re-basing with
    stated basis is not %-backward; quoting retired seeds is.
37. Placement smoke must prove live spawn, not PLAN data:
    bark batch 9 props never spawned (early-return in
    Interiors._room, found #578). New placement layers need a
    source-lock or room-instantiation assert on the wiring path.
38. Rebase --theirs != main (#587: dropped placement b11
    entries); coordination diff vs main must be additions-only
    before push. Force-push orphans claim SHA -> content:check
    BASE_SHA failure; empty retrigger commit fixes it (#587/#591).
39. Ceiling breach = known-red with owner, never raise ceiling
    to pass (#589 orchard prims kept 396466, #595 cut -31k
    pixel-identical, ceiling 371566). Ledger hand-edits: check
    duplicate JSON keys (colour_failures_max duplicated, fixed
    this retro; parsers silently dedupe).
40. Story smoke ordinal-rename trap recurred waves 49/52/54/56
    despite lesson: after any tier transform, grep for duplicate
    ordinal constants/done-keys in os_rounds/hl_rounds/seeding
    BEFORE running gates; protect prior-tier blocks first.
Next: Story recount slice (basis for ~72), Lite draw cut
toward 200 (QA), two-browser/schemas (MP, known-red).
blocks join_kit_landmarks range==58 eligibility).

## QA claim 2026-12-21 (ember/qa-flower-prim-cut-20261221)
Flower prim cut: flowers_{pink,blue,gold} 7->5 heads
(350->250 tris/instance, orchard 371k toward 350k budget,
audit-ranked next from #595). RNG stream burned for skipped
heads so surviving heads are an exact subset and every other
GLB stays byte-stable. Files: tools/build_scenery.py,
art/models/flowers_*.glb, vertex_color smoke lock, ledger,
coordination. Assets willowmere-b4 (#593)/story/MP/placement
untouched.
QA 2026-12-21 result: flower prim cut landed. flowers
7->5 heads (350->250 tris/instance); skipped heads' rnd
burned, surviving heads exact subset (original-script
rebuild = flower GLBs byte-identical; post-flower model
drift pre-existing, not recommitted). Runtime --shot
orchard prims 371260->333712 (-37548), under 350k budget,
3 reps identical; Lite 143226. Ceilings orchard_prims_max
371566->334018, lite 161998->143532. Locks: flower tris
==250 vertex_color smoke (509/0), vista scenic prims
26132->25732 draw_call_cull (453/0), emissive 173/0,
ratchet holds, selftest 0 failures. Orchard draws 374 vs
365 ceiling = pre-existing drift (372 at #595), not raised.
Next QA: Lite 52m sweep fix (minf guard + clamp after
join_kit_landmarks; main.gd + region_stream.gd copies;
flat assign raises tight 28/32/36/40 ranges and blocks
Lite join eligibility), flora patch cells, roots/village
prims over 350k.

## Placement claim 2026-12-21 (ember/placement-shadow-fade-cull-20261221)
Perf slice (thin-room audit complete, placement 1037/1037):
shadow-off the last small-decoration MultiMesh batches that still
cast — chimecross wall leaf/window/metal detail batches (stone/
cobble/wood/roof keep casting) + cloudgrove IslandRoots (cones
below islands, shadow lands in void) — and distance-fade the
underroot survey-lantern omni (42/16, tune_light parity; only
decoration light family without it). Files:
scripts/chimecross_walls.gd, scripts/cloudgrove_shape.gd,
scripts/underroot/props.gd, tools/opt_visibility_cull_smoke.gd,
coordination. Assets willowmere-b4 #593, QA flower-prim, story,
MP untouched.
Placement result: shadow/fade cull — chimecross wall
leaf/window/metal detail batches + cloudgrove IslandRoots
shadow-off (structural wall batches still cast; roots hang
over void), underroot survey-lantern omni distance-fade
42/16. Audit: placement 1037/1037 kit GLBs referenced, no
unplaced kits; interiors 83/83. Smoke opt_visibility
1358/0 (+5 locks), selftest 654 PASS/0 failures/0 SCRIPT
ERROR. No new bytes/draws; ~4 batches out of PSSM splits.
Next placement: streamed-region kit-landmark join or
Underroot prim join (audit-ranked, medium risk); interiors
alternate per mandate.

## MP claim 2026-12-21 (ember/multiplayer-report-hardening-20261221)
Report-flow hardening (queued next MP slice): shared server-wide
report store injected like lfgBoard/worldHistory (was per-instance),
dedupe same reporter->target+reason, identity-keyed rate limit that
survives reconnect/instance hop, server-captured context (names,
accounts server-side only, regions, target's recent world-chat lines
from shared history). No schema, nothing new on the wire except an
additive duplicate flag on chat_report_ack. Files:
multiplayer/server/world_social.js, world_presence.js, server tests,
coordination. Assets/story/placement/QA untouched.
MP result: report hardening merged — one shared server-wide report
store (cross-map/instance targets reportable; session_reports reads
retained count once), reporter->target dedupe 10min any-reason with
ack identical to fresh (no store-state leak, no rate spend),
identity-keyed 5/10min cap surviving reconnect/instance hop
(acct_ HMAC id > accountId > guest session), server-captured context
(names/regions/nearby/last <=3 world-chat lines <=10min old; account
ids server-side only, target never notified; nearby/party text is
retained nowhere so cannot be captured), fair eviction at cap 100
(most-represented source loses oldest first). Generic invalid_report
(unknown/self/same-account alt/bad reason/not-receivable); hidden
presence/mute/block never shield. Client /report takes names with
spaces (reason = last word) + friendly report errors. No schema,
nothing persisted — restart still clears reports; durable moderation
evidence, schemas 012-015 prod and two-browser acceptance still owed.
New test world_report_hardening 7/7, server 482/0/2skip,
selftest 654/0/0 SCRIPT ERROR. Multi ~77% merged-not-live. Next MP: durable report
evidence spec (schema-gated, owner/prod decision) or nearby/party
context retention decision; two-browser/schemas still owed.

## Placement claim 2026-12-21 (ember/placement-thin-rooms-b14-20261221)
Interiors alternate (last placement was perf #602): thin-room
batch 14, second pass on the thinnest 5-GLB tier — smithy,
throne, netmender, cloudbell, cloudgrove_forgotten_citadel,
dewdrift — +2 second-instance area props each (12, no new
bytes) via a new PLAN2 section in thin_room_interior_props.gd
(PLAN stays 73 rooms/146; PLAN2 6 rooms/12). Bark/rootway
rooms thinner on GLB count but procedurally dense with
exit/cache bands; Willowmere claimed by assets b4 #593.
Files: scripts/thin_room_interior_props.gd,
tools/thin_room_interior_placement_smoke.gd,
tools/thin_rooms_shot.gd, coordination. Assets/QA/story/MP
untouched.
Placement result: thin-room batch 14 second pass — smithy,
throne, netmender, cloudbell, cloudgrove_forgotten_citadel,
dewdrift +2 second-instance area props each (12, no new
bytes) via PLAN2 in thin_room_interior_props.gd (PLAN
73/146 unchanged, PLAN2 6/12; build() spawns both, streamed
with room, shared vertex material, shadow off, colliders,
spots/camera clear, 2.5D walls only). Smoke thin_room
4346/0 (incl. PLAN2 clearance vs PLAN pairs), selftest
654 PASS/0 failures/0 SCRIPT ERROR. Inside 83/83, Placed
100%. Next placement: perf — Underroot prim join at end of
underroot/routes.build (audit-ranked; streamed kit-landmark
join deferred until QA Lite 52m fix lands, file/ordering
overlap), interiors alternate after.
## MP claim 2026-12-21 (ember/multiplayer-mob-rekill-20261221)
Living-mob re-kill payout: receipt key was wall-clock minute bucket
(respawn 25s), so a legit re-kill in the same minute silently paid
0 XP/loot (guest seen-set + durable receipt dedupe), party share
included. Key by defeat revision+time instead; replay still dedupes.
Files: multiplayer/server/world_living.js, server tests,
coordination. Assets #593/story/placement/QA untouched.
MP result: living-mob re-kill pays again — receipt key is now the
defeat event (revision+defeat time) instead of the wall-clock minute
bucket that silently deduped re-kills after the 25s respawn (0 XP/
loot, party share included; boundary-straddling kills paid twice).
Replayed defeat still dedupes; gather minute bucket untouched
(intentional, signalled). New test world_living_mob_rekill 1/1
(fails pre-fix), server 486/0/2skip. Multi ~78% merged-not-live.
Next MP: title/away nameplate AOI gate (instance-wide broadcast
today, audit 2026-12-21) or durable report evidence; two-browser/
schemas 012-015 prod still owed.
## Ember assets claim 2026-12-21 (ember/foundry-willowmere-b4-20261221)
Interior queue: willowmere_interiors_b4 — 12 NEW props, 2 each
in willow_reedmarket, willow_archive, willow_row_reed,
willow_row_heron, willow_quay_hut, willow_sedge_kiosk (north
side-wall segments x=+-5.15, z=-3.3, yaw +-PI/2, scale 0.75;
archive low north corners x=+-4.95, z=-3.95, scale 0.62 clearing
archive shelves/globe; reedmarket west prop mid-west floor
clearing inn beds), each distinct by keeper/trade; distinct
from willowmere b1/b2/b3 and code furniture.
Files: tools/build_willowmere_interiors_b4.py,
art/models/willowmere_interiors_b4/,
scripts/willowmere_b4_interior_props.gd, one hook line in
scripts/interiors.gd, placement smoke/rooms shot, kit doc,
ledger. Placement thin-rooms-b12 + story wave56 + QA frozen
untouched.
Ember assets 2026-12-21 result: willowmere_interiors_b4 built+
placed, 2 keeper-trade props each on the north side-wall
segments of willow_reedmarket/willow_row_reed/willow_row_heron/
willow_quay_hut/willow_sedge_kiosk (archive low north corners
clearing shelves/globe; reedmarket boot rack mid-west floor
clearing inn beds) — each room distinct by keeper/trade,
distinct from willowmere b1+b2+b3+code furniture layers.
Smoke willowmere_b4 435/0, selftest 652/0. Avg 23.4KB/432 tris.
+2 draws/room streamed, no lights. Next interior slice: next
thin region / observatory+posthouse second pass; do not
re-dress these rooms' claimed spots without checking PLAN.
Assets result: willowmere b4 recovered after main moved
#591->#603 (PR #593 conflicting, no live lane): rebased,
coordination additions-only, ledger = main + kit 1049 avg
40927B/813 (ratchet holds, smoke files 648). Placement
smoke 435/0, selftest 654/0/0 SCRIPT ERROR (first run
653/1 "original look can be restored" flake, clean rerun).
Next assets: sunleaf/reeve kit or Cloudgrove trio second
pass (check b5/b6 + thin b14 claims first).

## QA claim 2026-12-21 (ember/qa-lite-sweep-fix-20261221)
Lite 52m sweep fix (audit-ranked next from #595/#599): the flat
visibility_range_end=52.0 assign in main.gd _scenery + region_stream
_apply_lite raises tight authored Lite ranges (28/32/36/40) and,
running before join_kit_landmarks, rewrites 58-range pieces to 52
so they fail range==58 join eligibility in Lite. Fix: minf guard
(never raise an authored range; 0/unset -> 52) + clamp joined
58 cells to 52 after join_kit_landmarks in main. Files:
scripts/main.gd, scripts/region_stream.gd, qa_lite_environment
smoke lock, ledger, coordination. Assets willowmere-b4 (#593)/
story/MP/placement untouched.
QA 2026-12-21 result: Lite sweep fix landed. _lite_clamp() after
join + game/ecosystem builders, minf end+margin<=52 (joined
58+6->46+6), labels/sprites skipped; region_stream minf guard.
Lite draws orchard 319->283, roots 296->264, fogwood 250->243,
village 247->230; ceilings tightened. Roots/village prim
ceilings tightened (163824/252110 actual). Orchard prims 161582
vs 143532 ceiling + fogwood 81550 vs 74322 = known-red QA-owned
(joined-cell origins pull far pieces in; under 180k Lite budget;
ceilings not raised). Smoke qa_lite_environment 14/0 Lite,
12/0 desktop, census holds, selftest 0 failures. Next QA: Lite
join cell split / flora patch cells (orchard+fogwood prim
ceilings), roots/village desktop prims over 350k.
## Story claim 2026-12-21 07:00 MST (ember/story-wave58-opensky36-hinterland18-20261221)
Wave 58: open-sky thirty-sixth asks (+3 plains/+3 windgrass,
315->324) + hinterland eighteenth asks (153->162, second visits
to tenth-ask doors), journal/chain 1255->1273. Files:
scripts/ch5_open_sky_neighbours.gd, scripts/hinterland_residents.gd,
scripts/journal_waymarks.gd, chain/journal/prior-wave smokes,
new wave58 smoke, coordination. Assets willowmere-b4 (#593)
untouched; no other story claim open.

## Placement claim 2026-12-21 (ember/placement-underroot-prim-join-20261221)
Perf slice (queued by #604; interiors alternate after): Underroot
prim join at end of underroot/routes.build — region_stream's
StaticBatch.merge(group) only sees direct children, so the nested
Underroot preview tree (Props boxes/cylinders under plain named
containers) never joins. Add recursive merge_tree to static_batch
(plain containers only, scripted subtrees untouched) and call it in
routes.build. Files: scripts/static_batch.gd,
scripts/underroot/routes.gd, opt_visibility smoke locks,
coordination. Assets #593/b6, QA lite-sweep, story w58, MP
untouched.
Placement result: Underroot prim join landed. routes.build
ranges nested Props prims 58+6 (like story/regional GLBs),
proximity-cluster joins via join_kit_landmarks(node,0,true,
58,6) + shadow_off_ground_hugging; scripted life/fauna and
meta holders untouched (ch4 resident figures gained no_join
meta). Std meshes: landing 226->84, refuge 279->147,
hushbell 388->100, accord 154->91, lumenwater 188->98,
archive 131->83, annex 274->90, vault 115->67 (total
1755->760, -57%; Lite 1630->707). No new bytes/prims/tris.
Smoke opt_visibility 1392/0 (+34 locks: per-region mesh
ceilings measured+5, range-0 <=16, resident intact, margin
source lock), selftest 654 PASS/0 failures/0 SCRIPT ERROR.
Inside 83/83, Placed 100%. Next placement: interiors
alternate (thin-room second pass next tier / population
audit); streamed kit-landmark join unblocked by QA #606.
## MP claim 2026-12-21 (ember/multiplayer-nameplate-aoi-20261221)
Title/away nameplate AOI gate (audit-ranked next from mob-rekill
#605): title/away broadcasts are instance-wide today; gate to
AOI-visible peers (party/roster surfaces keep their own state),
with current state delivered on visibility gain. Files:
multiplayer/server/*.js, server tests, coordination.
Assets/story/placement/QA untouched.
MP result: title/away nameplate events AOI-gated — title_event/
away_event now go only to viewers whose AOI visible set contains
the actor (enter 28u/exit 34u hysteresis respected, matching
move/appearance), not the whole instance (was up to 29 sockets per
toggle, comments claimed "nearby" with no near() call). Far viewers
lose nothing: player_join/welcome summaries already carry current
title+away, /who/inspect/whisper-notice read fresh at any distance,
party/guild/friends never used these events. Mute/block unchanged.
Harness peers without visible sets fall back to 34u distance.
New test world_nameplate_aoi 5/5 (incl. socket join-summary seed),
server 491/0/2skip, selftest 654/0/0 SCRIPT ERROR. Multi ~78%
merged-not-live. Next MP: durable report evidence spec
(schema-gated) or nearby/party context retention; two-browser/
schemas 012-015 prod still owed. Hidden-presence client wording
("others will not see this") vs visible nameplate = separate call.

## Placement claim 2026-12-21 (ember/placement-thin-rooms-b15-20261221)
Interiors alternate (queued by #609): thin-room batch 15 second
pass — remaining 5-GLB tier five (amber_seedbank, reedwatch_house,
driftglass, moonweave_reading, silverwind_herbarium) + kitefen
(6-GLB tier), +2 second-instance area props each (12, no new
bytes) via PLAN2 in thin_room_interior_props.gd (PLAN2 6->12
rooms). Observatory/posthouse left to assets civic b6 claim;
bark/rootways procedurally dense, excluded as in batch 14.
Files: scripts/thin_room_interior_props.gd,
tools/thin_room_interior_placement_smoke.gd, rooms shot,
coordination. Assets b6/MP nameplate/story untouched.
Placement result: thin-room batch 15 second pass — amber_seedbank,
reedwatch_house, driftglass, moonweave_reading,
silverwind_herbarium (remaining 5-GLB tier) + kitefen (6-GLB)
+2 second-instance area props each (12, no new bytes) via PLAN2
in thin_room_interior_props.gd (PLAN 73/146 unchanged, PLAN2
12 rooms/24; streamed with room, shared vertex material, shadow
off, colliders, spots/camera clear, 2.5D walls/corners only).
Smoke thin_room 4680/0 (incl. PLAN2 clearance vs PLAN pairs),
selftest 0 failures. Inside 83/83, Placed 100%. Interior audit:
73 PLAN rooms + 12 second-pass; next tier 6-GLB rooms (perch/
zephyr/driftglass-class) after observatory/posthouse assets b6.
Next placement: perf — streamed nested-prim join generalizing
#609 (range nested prims + join_kit_landmarks in region_stream
before Lite clamp; census first), interiors alternate after.

## Retro claim 2026-12-21 08:46 MST (ember/retro-20261221-0846)
Audit window #597-#610 + late #593 + empty [deploy] b28154ee
(16 commits since #596 af79bfdc): duplicates 0, closed-unmerged
0, blocked 0 new, flakes 1 (#593), red-on-main 1 derived-export
(#602->#601). Files: coordination snapshot/checklist, ledger
smoke floor. Assets b6/placement b15/QA lite-join claims
untouched.
Retro result: snapshot refreshed to #610 c49be274; smoke floor
647->649 =actual; Multi canonical ~78 merged-not-live (82 at
#603 was unbased drift); known-reds named (Lite prim ceilings
orchard/fogwood + orchard draws 367/365 QA-owned; MP schemas
012-015 + two-browser MP-owned). Rules added: Multi basis,
stale-claim sweep, same-PR export regen, ceiling classes,
conflict-marker grep, flock+warm-HOME canonical gate, flake
protocol. Board held Overall ~88 (basis #596; Story recount +
Perf/QA recount owed before any move). Next retro: verify
rules held (duplicates/flakes/red-main), Story recount status.

## Ember assets claim 2026-12-21 (ember/foundry-lebellia-civic-b6-20261221)
Interior queue: lebellia_civic_interiors_b6 — 12 NEW props, 6 each
in lebellia_observatory (Surveyor Vesper) and lebellia_posthouse
(Postkeeper Lint), the two capital civic rooms with no bespoke
kit yet (code furniture + thin-room pair only; b2/b3/b5 covered
the other six, b4 hearth/guildhall/archive). North side-wall,
mid side-wall and south entry-flank spots, clear of record stand,
host, code furniture/pigeonholes and thin pair. Files:
tools/build_lebellia_civic_interiors_b6.py,
art/models/lebellia_civic_interiors_b6/,
scripts/lebellia_civic_b6_props.gd, one hook line in
scripts/interiors.gd, placement smoke/rooms shot, kit doc,
ledger. Willowmere b4 (#593) + story wave58 untouched.
lebellia_civic_interiors_b6 built AND placed in-room (Ember
assets 2026-12-21): 12 lean props (avg 21.9KB/410 tris, max
33.1KB/640), 6 keeper-trade props each in lebellia_observatory
(Surveyor Vesper: charter route cord board, lens cleaning
bench, survey chain reel rack, star-fixing slate stand,
rumor-checking ledger desk, lower survey marker crate) and
lebellia_posthouse (Postkeeper Lint: uncharted-letter blank
shelf, wax seal warming stand, traveler bundle tie rack,
road-home parcel cradle, returned-letter reading desk,
dispatch bell rope stand), north/mid side walls (posthouse
north z=-2.95 clearing pigeonholes) + south entry flanks;
docs/LEBELLIA_CIVIC_INTERIORS_B6_KIT.md. Placement smoke
432/0 (incl. interiors hook source-lock), Inside 83/83,
+6 draws/room, none outdoors. Ledger (recomputed after
merging main incl. willowmere b4 #593): kit GLBs 1049->1061,
total 1659->1671, smoke files 650, kit avg maxima
40927->40712B / 813->808 tris. Next interior slice: audit
thinnest rooms again (all capital civic rooms now have a
bespoke kit).

## Placement claim 2026-12-21 (ember/placement-streamed-nested-prim-join-20261221)
Perf slice (queued by #611; interiors alternate after): streamed
nested-prim join generalizing #609 — census first, then in
region_stream after StaticBatch.merge: range nested unnamed prims
58+6 (routes._range_prims guards), join_kit_landmarks(group,0,
true,58,6) + shadow_off_ground_hugging, before _apply_lite clamp.
Files: scripts/region_stream.gd, opt_visibility smoke locks,
coordination. QA lite-join-cells owns static_batch.gd/main.gd —
untouched here; assets b6 #612 untouched.
Placement result: streamed nested-prim join landed in
region_stream (_join_streamed at capital finish, cloud finish —
after relocate/batch steps — and ensure; before Lite clamp):
range nested unnamed prims 58+6, join_kit_landmarks(group,0,
true,58,6), shadow sweep. Toggle holders excluded by name
(LanternVigil, LebelliaFestival, FenGather_, OpenSkyNeighbours;
cg_tie/cg_free grouped+invisible already excluded) — smoke
verifies toggles still work. Std surfaces: registry regions
5050->4521 (-529; lebellia 1377->1272, cloudgrove 880->834,
willowmere 482->460, fen 760->743, outskirts/ring 1119->822,
dungeons -46), exterior 86->70/76->56, windgrass 213->116,
frontier 245->140. No new bytes/prims/tris. Smoke
streamed_join 64/0 (ceilings measured+5), opt_visibility
1392/0, selftest 654 PASS/0 failures/0 SCRIPT ERROR, ratchet
holds (smoke floor 651). Pre-existing cloudgrove_batch array
ERRORs on clean main unchanged. Inside 83/83, Placed 100%.
Next placement: interiors alternate (thin-room 6-GLB tier /
population audit); QA lite-join-cells still owns
static_batch/main.
## MP claim 2026-12-21 (ember/multiplayer-report-context-20261221)
Nearby/party report-context retention (queued by #601/#610):
nearby + party lines are retained nowhere today, so a report
captures only world-chat evidence. Add a shared server-wide
bounded ring (injected like reportStore/worldHistory) holding
recent nearby/party lines for report context only — never on
the wire, never in join history, whisper excluded (private 1:1
stays unretained), TTL + cap bounded, matched by account like
world lines. Files: multiplayer/server/world_social.js,
world_presence.js, server tests, coordination.
Story w59/placement/QA claims untouched.
MP result: nearby/party report-context retention — shared bounded
ring (cap 300, 10-min TTL, injected like reportStore) holds
nearby/party lines for report context only: never on the wire,
never in join history, whisper/guild/emotes unretained. Capture
is audience-gated (line records delivered-to identity keys;
mute/block-filtered peers are not audience), so a stranger
cannot extract party lines they never saw; world lines stay
ungated and now key by reportIdentity (acct_ reconnect gap
closed). recent_lines merges world+nearby+party chronologically,
still last 3 within 10 min, region server-captured. Chat
foundation doc retention wording updated to match. New test
world_report_context 9/9 (audience/stranger/muted/whisper/cap/
TTL/join-history/guest), server 500/0/2skip, selftest
654/0/0 SCRIPT ERROR. Multi ~78% merged-not-live. Next MP:
durable report evidence spec (schema-gated); two-browser/
schemas 012-015 prod still owed.

## Story claim 2026-12-21 09:02 MST (ember/story-wave59-opensky37-core18-20261221)
Wave 59: open-sky thirty-seventh asks (+1 plains wrapping
past own door / +4 windgrass home-side next offset,
324->333, none repeats thirty-sixth door, targets once) + core/keepers eighteenth asks (Items
quests 246->254, chain-gated on each giver's seventeenth from
wave 57), journal/chain 1273->1282 (core Items quests are
Story-tab, outside journal ledger; journal grows by 9
open-sky). Files: scripts/ch5_open_sky_neighbours.gd,
scripts/items.gd, scripts/tests.gd, scripts/journal_waymarks.gd,
chain/journal/prior-wave smokes, new wave59 smoke.
Assets/QA/MP/placement untouched; no other story claim open.
Story wave 59 result: open-sky thirty-seventh 324->333
(+1 plains wrapping past own door / +4 windgrass; the
+4 plains shorthand would target each giver's own door),
core/keepers eighteenth (Items quests 246->254),
journal/chain 1273->1282. Coin ceilings consciously
raised in-PR: errand issuance +4,257 -> 335,027 incl.
start, Items +2,800 -> 60,180. Smokes wave59 1058/0,
chain 58170/0 errands=1282, journal 14164/0,
regressions 27/30/33-58 green, selftest 656 PASS failures 0,
0 SCRIPT ERROR. Next story slice: wave 60 open-sky
thirty-eighth (+2 plains/+1 windgrass, 333->342) +
hinterland nineteenth (162->171, third visits to
eleventh-ask doors), journal/chain 1282->1300.

## Placement claim 2026-12-21 (ember/placement-thin-rooms-b16-20261221)
Interiors alternate (queued by #615): thin-room batch 16 second
pass — hinterland resident six (bramble_cabin, clover_pavilion,
oldroot_shrine, moonreed_hut, shellsong_vault, tideglass_lodge;
6-GLB tier audit, perch/zephyr left to assets cloudgrove b6),
+2 second-instance area props each (12, no new bytes) via PLAN2
in thin_room_interior_props.gd (PLAN2 12->18 rooms). Files:
scripts/thin_room_interior_props.gd,
tools/thin_room_interior_placement_smoke.gd, rooms shot,
coordination. Assets b6/QA lite-join-cells/story untouched.
Placement result: thin-room batch 16 second pass — hinterland
resident six (bramble_cabin kettle stove + boot display,
clover_pavilion sprout nursery + winnowing tray, oldroot_shrine
herb rack + pilgrim cloak rack, moonreed_hut reed basket stack
+ bundle sorter, shellsong_vault flood mark pole + shell chime
curtain, tideglass_lodge tide bell frame + mooring rope stand)
+2 second-instance area props each (12, no new bytes) via PLAN2
(PLAN 73/146 unchanged, PLAN2 18 rooms/36; streamed with room,
shared vertex material, shadow off, colliders, resident/grate/
spots/camera clear, 2.5D walls/corners only). Smoke thin_room
5034/0 (incl. PLAN2 clearance vs PLAN pairs), selftest 656/0/0
SCRIPT ERROR, ratchet holds (smoke files 652). Inside 83/83,
Placed 100%. Interior audit: 73 PLAN rooms + 18 second-pass;
next 6-GLB groupings perch/zephyr/guild + academy trio (perch/
zephyr assets b6 in flight), then Lebellia b4 trio + lodge_marsh.
Next placement: perf slice (interiors alternate done).
## Ember assets claim 2026-12-21 (ember/foundry-cloudgrove-b6-20261221)
Interior queue: cloudgrove_interiors_b6 — 12 NEW props, 6 each
in perch (The Perch Inn, Cirro) and zephyr (Zephyr Observatory,
Aster), 6-GLB thinnest tier per placement b15 audit (b1 pair +
b5 north pair + thin-room pair each; b2/b3 placed none here).
West/east wall segments + south entry flanks, clear of beds,
counter, hospitality table/patrons, roost bunk, owl/chorling
thin pair, code lens/barrels, chart table/telescope, orrery/
meteor north pair, easel/lens-cradle thin pair, keeper spots.
Files: tools/build_cloudgrove_interiors_b6.py,
art/models/cloudgrove_interiors_b6/,
scripts/cloudgrove_b6_interior_props.gd, one hook line in
scripts/interiors.gd, placement smoke/rooms shot, kit doc,
ledger. Placement/QA/story/MP lanes untouched.
cloudgrove_interiors_b6 built AND placed in-room (Ember
assets 2026-12-21): 12 lean props (avg 22.7KB/416 tris, max
38.7KB/636), 6 keeper-trade props each in perch (Cirro:
sway-bed ladder stand, breakfast cauldron stand, wind arrival
board, luggage saddle rack, feather quilt mending bench,
chorling lamp ladder) and zephyr (Aster: missing-year blank
frame, windscript listening horn stand, star drift abacus
rack, lens frost-cover cradle, chart weight press, night-
watch perch rail), west/east wall segments + south entry
flanks; docs/CLOUDGROVE_INTERIORS_B6_KIT.md. Placement smoke
462/0 (incl. interiors hook source-lock), selftest 656/0/0
SCRIPT ERROR, Inside 83/83, +6 draws/room, none outdoors.
Ledger (recomputed after merging main incl. #616-#618): kit
GLBs 1061->1073, total 1671->1683, smoke files 651->653, kit
avg maxima 40712->40511B / 808->804 tris. Next interior
slice: audit thinnest rooms again (perch/zephyr now 12 GLB).
## MP claim 2026-12-21 (ember/multiplayer-guild-report-context-20261221)
Guild-chat report-context retention (follow-up to #616): guild
lines bypass world_social and are retained nowhere, so a guild
abuse report captures no guild evidence. Inject the shared
chatContextStore into the social controller, retain delivered
guild lines audience-gated like nearby/party (mute/block-filtered
guildmates are not audience; whisper stays unretained). Ride-
along bug fix (audit): setting/clearing guild MOTD unconditionally
deletes the guild event board (world_social_repository.js) —
remove + regression test. Files: multiplayer/server/
world_social.js, world_social_controller.js, world_presence.js,
world_social_repository.js, server tests, coordination.
MP result: guild lines now retained in the shared context ring,
audience-gated like nearby/party (shared retainContextLine +
reportIdentity exported from world_social; controller injected
with chatContextStore; single timestamp per guild line). Muted/
blocked guildmates and non-guild strangers attach nothing;
whisper stays unretained. Ride-along fix: MOTD set/clear no
longer deletes the guild event board (unconditional
guildEventMemory.delete removed; regression test post+RSVP ->
set -> clear -> board intact). New tests: guild report context
+ MOTD board survival. Server 502/0/2skip, selftest 656/0/0
SCRIPT ERROR. Multi ~78% merged-not-live. Next MP: mail report
path (offline sender currently unreportable; audit-ranked);
two-browser/schemas 012-015 prod still owed.

## QA claim 2026-12-21 (ember/qa-scatter-cap-strip-20261221)
Scatter cap-strip (queued by QA lite-join-cells result): roots
desktop prims 359934 + village 377542 still over 350k budget.
Strip hidden cone caps in scatter GLBs — fern limb caps,
flower stem/leaf caps + petal/eye undersides, shroom_small
stem caps + cap/spot undersides, lilypad pad/flower undersides
(camera-above 2.5D frame; visible top caps kept). Est. fern
162->108, flowers 250->190, shroom_small 228->174, lilypad
140->101 tris/instance. Files: tools/build_art.py cone/limb
cap param (default both, other builders unchanged),
tools/build_scenery.py, art/models/{fern,flowers_*,
shroom_*_small,lilypad}.glb, vertex_color smoke locks,
ledger ceilings, coordination. QA lite-join (static_batch/
main/world_stream), story w60, assets cloudgrove b6, MP
guild, placement untouched.
QA result: scatter cap-strip landed — cone/limb cap param
(default both), fern 162->108, flowers 250->190,
shroom_small 228->174, lilypad 140->101 tris/instance,
AABB/materials unchanged, top caps kept. Desktop --shot
prims: roots 359934->312528 (312 draws, under 350k),
orchard 333712->298156 (367 draws, ceiling drift kept),
fogwood 151746->131812 (289), village 377542->377428
(282; scatter not dominator — census world-root joined
175562 + multimesh 79540, tufts 20800). Ceilings actual
+306: roots 428834->312834, orchard 334018->298462,
fogwood 151746->132118. Smoke
vertex_color 512/0 exact tri locks, selftest 656/0/0
SCRIPT ERROR. Next QA: village world-root prim profile
(joined-cell contents / flora patch cells), village Lite
prims 251996 vs 180k; QA lite-join still unmerged.
## Story claim 2026-12-21 09:31 MST (ember/story-wave60-opensky38-hinterland19-20261221)
Wave 60: open-sky thirty-eighth asks (+2 plains/+1 windgrass
home-side next offset, 333->342, none repeats thirty-seventh
door, targets once) + hinterland nineteenth asks (162->171,
third visits to eleventh-ask doors, chain-gated on each giver's
eighteenth from wave 58), journal/chain 1282->1300. Files:
scripts/ch5_open_sky_neighbours.gd, hinterland residents
script, scripts/tests.gd, scripts/journal_waymarks.gd,
chain/journal/prior-wave smokes, new wave60 smoke.
Assets/QA/MP/placement untouched; no other story claim open.
Story wave 60 result: open-sky thirty-eighth 333->342
(+2 plains/+1 windgrass home-side next offset, none
repeats thirty-seventh door, targets once) + hinterland
nineteenth 162->171 (third visits to eleventh-ask doors,
chain-gated on each giver's eighteenth from wave 58),
journal/chain 1282->1300. Coin ceiling consciously
raised in-PR: errand issuance +6,660 -> 341,687 incl.
start. Smokes wave60 1707/0, chain 58973/0 errands=1300
residents=97, journal 14362/0, regressions 27/30/33-59
green, selftest 656 PASS failures 0, 0 SCRIPT ERROR.
Next story slice: wave 61 open-sky thirty-ninth
(+3 plains/+2 windgrass, 342->351) + core/keepers
nineteenth (Items quests 254->262), journal/chain
1300->1309.

## Ember assets claim 2026-12-21 (ember/foundry-cloudgrove-b7-20261221)
Interior queue: cloudgrove_interiors_b7 — 12 NEW props, 6 each
in guild (Windwrights' Guild, Zephyra) and
cloudgrove_laboratory (Lenswright Laboratory), thinnest tier
after b6 (6 tier GLB each; guild 0 furnish GLB, laboratory 11
total incl. furnish — audit 2026-12-21). North flanks/corners +
west/east wall segments, clear of banner/charter table/perch
ring/ledger desk/thin south pair, alchemy benches/astrolabe/
gardens/thin side pair/south b4 pair, keeper + spots.
Files: tools/build_cloudgrove_interiors_b7.py,
art/models/cloudgrove_interiors_b7/,
scripts/cloudgrove_b7_interior_props.gd, one hook line in
scripts/interiors.gd, placement smoke/rooms shot, kit doc,
ledger. Placement/QA/story/MP lanes untouched.
cloudgrove_interiors_b7 built AND placed in-room (Ember
assets 2026-12-21): 12 lean props (avg 25.2KB/490 tris, max
32.3KB/618), 6 keeper-trade props each in guild (Zephyra:
tether coil winch stand, skywrought shear press, kite spar
sorting rack, rope splice bench, gust gauge test frame,
apprentice harness stand) and cloudgrove_laboratory (lens
blank sorting cabinet, prism angle test bench, grinding
slurry filter stand, wind current smoke tunnel, missing-
year sample case, lens coating kettle stand), north
flanks/corners + west/east wall segments;
docs/CLOUDGROVE_INTERIORS_B7_KIT.md. Placement smoke 486/0
(incl. interiors hook source-lock), selftest 656/0/0 SCRIPT
ERROR, Inside 83/83, +6 draws/room, none outdoors. Next
interior slice: scriptorium + academy (6 tier GLB) or
Lebellia b4 trio + lodge_marsh, same tier.

## MP claim 2026-12-21 (ember/multiplayer-mail-report-20261221)
Mail report path (queued by #621): a mail sender who is offline
is unreportable — chat_report resolves only online peers. Let a
recipient report a mail in their own inbox by mail id; server
resolves sender identity + captures letter text from the stored
mail (never client text), same shared report store, dedupe +
rate limits. Files: multiplayer/server/ world_social/world_mail/
repository/controller/presence, server tests, client /mail
report command, coordination. Story/assets/placement/QA
untouched.
MP result: mail_report {id,reason} from the recipient's own
inbox — offline sender now reportable. Shared fileReport()
extracted from chat_report (one store/dedupe/rate cap/fair
eviction); dedupe matches target account across channels
(peer:acct_ vs acct:) and per-letter with no expiry while
retained. Durable mailRow now carries sender server-internally
(never serialized; list/letter whitelist fields). One generic
invalid_report for forged/foreign/malformed/bad-reason/self;
letter neither read nor deleted by reporting. Client:
 /mail report N reason + ack + copy. New
test/world_mail_report (5) + durable-letter report case;
server 507/0/2skip, mail smoke 60/0, selftest 656/0/0 SCRIPT
ERROR. Multi ~78% merged-not-live. Next MP: two-browser
post-[deploy]; schemas 012-015 prod still owed (no deploy this
slice).
175562 + multimesh 79540, tufts 20800). Ceilings actual
+306: roots 428834->312834, orchard 334018->298462,
fogwood 151746->132118. Smoke
vertex_color 512/0 exact tri locks, selftest 656/0/0
SCRIPT ERROR. Next QA: village world-root prim profile
(joined-cell contents / flora patch cells), village Lite
prims 251996 vs 180k; QA lite-join still unmerged.

## Placement claim 2026-12-21 (ember/placement-lebellia-festival-join-20261221)
Perf slice (interiors alternate done #619): Lebellia festival
seasons (4x 22 prims) + windwright caravan (29 prims) are raw
multi-node GLB instances, range-0, shadow-on, excluded from the
streamed join (JOIN_EXCLUDE). Join via merged_prop_mesh like
region_vistas _scenic_model: named holder + merged child,
58+6 range cull, shadow off, raw fallback. Files:
scripts/lebellia.gd, new tools/lebellia_festival_join_smoke.gd,
shot, coordination. QA lite-join/scatter, story w60, MP,
assets untouched.
Placement result: festival seasons + caravan joined via
merged_prop_mesh in lebellia.gd _joined_model (named holder,
58+6 range, shadow off, raw fallback); each model 22/29 prims
-> 1 surface, visible season + caravan ~51 draws -> 2 plus
shadow draws gone. Smoke lebellia_festival_join 30/0,
lebellia 50/0, streamed_join 0 (lebellia meshes 1160 <= 1277,
range0 189), selftest 656 PASS failures 0, 0 SCRIPT ERROR.
Next placement: interiors alternate (thin PLAN2 next grouping
guild/academy trio; assets b7 in flight — check claims), then
CloudgroveBatch cell recentre/range-cull perf.

## Placement claim 2026-12-21 (ember/placement-thin-rooms-b17-20261221)
Interiors alternate (queued by #627): thin-room batch 17 second
pass — Lebellia b4 trio + lodge_marsh (queued #619/#625) +
bellkeeper_cottage + sunleaf_tailor (batch-8 companions, guild
done via assets b7; academy/scriptorium assets b8 in flight,
untouched), +2 second-instance area props each (12, no new
bytes) via PLAN2 in thin_room_interior_props.gd (PLAN2 18->24
rooms). Files: scripts/thin_room_interior_props.gd,
tools/thin_room_interior_placement_smoke.gd, rooms shot,
coordination. Assets b8/QA/story/MP untouched.
Placement result: thin-room batch 17 second pass — Lebellia b4
trio (Hearthroot reedpipe music stand + waiting bench mugs,
Charter Hall clerk's stamp table + queue rope lantern, Rootsong
ink-quill side table + reading bench cushions), lodge_marsh
(heron feather screen + lily lantern stand), bellkeeper_cottage
(Chorling cushion nest + picture book stand, north furnishing
wall still reserved), sunleaf_tailor (tide-thread rack + shawl
frame) +2 second-instance area props each (12, no new bytes)
via PLAN2 (PLAN 73/146 unchanged, PLAN2 24 rooms/48; streamed
with room, shared vertex material, shadow off, colliders,
host/spots/camera clear, 2.5D walls/corners only). Smoke
thin_room 5402/0 (incl. PLAN2 clearance vs PLAN pairs),
selftest 656/0/0 SCRIPT ERROR. Inside 83/83, Placed 100%.
Interior audit: 73 PLAN rooms + 24 second-pass; next PLAN2
grouping lodges amber/glass/ember/star/root + reeve, or
assets b8 academy/scriptorium follow-up. Next placement:
perf slice (interiors alternate done), CloudgroveBatch cell
recentre/range-cull queued.

## Ember assets claim 2026-12-21 (ember/foundry-cloudgrove-b8-20261221)
Interior queue: cloudgrove_interiors_b8 — 12 NEW props, 6 each
in cloudgrove_academy (Grand Academy of Wisdom) and
cloudgrove_scriptorium (Windscript Scriptorium), next thinnest
tier after b7 (6 tier GLB each). Academy north corners/centre +
west wall segments (east wall blocked by dissertation desk/spot
+ thin ink desk); scriptorium north corners + side walls.
Clear of lectern/benches/orrery/cabinet/b4 south+north/thin
side pair, scrollracks/desks/b4/thin, entry corridor and
entry/rest/inspect/chest/gather/dissertation spots.
Files: tools/build_cloudgrove_interiors_b8.py,
art/models/cloudgrove_interiors_b8/,
scripts/cloudgrove_b8_interior_props.gd, one hook line in
scripts/interiors.gd, placement smoke/rooms shot, kit doc,
ledger. Placement/QA/story/MP lanes untouched.
cloudgrove_interiors_b8 built AND placed in-room (Ember
assets 2026-12-21): 12 lean props (avg 27.4KB/527 tris, max
38.8KB/688), 6 keeper-trade props each in cloudgrove_academy
(dissertation seal press, first-flight honor board,
constellation quiz stand, lecture bell stand, inkwell refill
station, student satchel rack) and cloudgrove_scriptorium
(ink grinding mill, scroll endcap sorter, windscript practice
frame, gilding leaf press, marginalia lamp stand, bound
volume cradle rack), north corners/centre + side walls;
docs/CLOUDGROVE_INTERIORS_B8_KIT.md. Placement smoke 510/0
(incl. interiors hook source-lock), selftest 656/0/0 SCRIPT
ERROR, Inside 83/83, +6 draws/room, none outdoors. Ledger:
kit GLBs 1085->1097, total 1695->1707, smoke files 656->657,
kit avg maxima 40341->40199B / 800->797 tris. Next interior
slice: Lebellia b4 trio + lodge_marsh (6 tier GLB).

## QA claim 2026-12-21 (ember/qa-village-prims-20261221)
Village prim profile/fix (queued by QA scatter cap-strip
#623 result): village desktop prims 377428 vs 350k budget,
Lite 251996 vs 180k; census world-root joined 175562 +
multimesh 79540, tufts 20800. Profile village spot by
family, strip/cull the measured dominator (2.5D camera-above
frame), tighten ceilings to actual, never raise. Files:
scatter GLBs + build scripts as measured, vertex_color /
draw smokes, ledger, coordination. QA lite-join
(static_batch/main/world_stream), story w60 untouched.
QA result: village profile (census top-surface print added)
+ tree/torus diet — blossom/gold/snow 1260->860, willow
968->868, fruit_tree 1752->1212, waterwheel 2844->1916,
treehouse 2576->1548, bell_post/tower, observatory,
storm_rod torus diet; rnd burns keep untouched models
identical. Census village prims 301570->289326 (Lite
239358->227114). Runtime --shot: orchard 298156->273538,
orchard Lite 161582->139338 (under 143532 ceiling,
known-red fixed), roots 310722, fogwood 130226; village
runtime flat 377442/252010 (generated LODs absorb crown
detail at village range). Ceilings tightened actual+306
(orchard/orchard-lite/roots/fogwood), village kept; draw
drift +2 orchard-lite/roots/fogwood, ceilings not raised.
Vertex 523/0 exact tri locks. Next QA: village joined-cell
kit-landmark tri diet (four_bells/market/wren/picture_book
avg ~1200-1400) + fogwood Lite prims; lite-join owns cells.
## Story claim 2026-12-21 10:11 MST (ember/story-wave61-opensky39-core19-20261221)
Wave 61: open-sky thirty-ninth asks (+3 plains/+2 windgrass
home-side next offset, 342->351, none repeats thirty-eighth
door, targets once) + core/keepers nineteenth asks (Items
quests 254->262, chain-gated on each giver's eighteenth from
wave 59), journal/chain 1300->1309. Files:
scripts/ch5_open_sky_neighbours.gd, scripts/items.gd,
scripts/tests.gd, scripts/journal_waymarks.gd,
chain/journal/prior-wave smokes, new wave61 smoke.
Assets/QA/MP/placement untouched; no other story claim open.
Story wave 61 result: open-sky thirty-ninth 342->351
(+3 plains/+2 windgrass home-side next offset, none
repeats thirty-eighth door, targets once) + core/keepers
nineteenth (Items quests 254->262, chain-gated on each
giver's eighteenth from wave 59), journal/chain
1300->1309. Coin ceilings consciously raised in-PR:
errand issuance +4,419 -> 346,106 incl. start,
Items.QUESTS +2,880 -> 63,060. Smokes wave61 1076/0,
chain 59385/0 errands=1309 residents=97, journal
14461/0, regressions 27/30/33-60 green, selftest
658 PASS failures 0, 0 SCRIPT ERROR.
Next story slice: wave 62 open-sky fortieth
(+1 plains wrapping past own door / +3 windgrass,
351->360) + hinterland twentieth (171->180, third
visits to twelfth-ask doors), journal/chain
1309->1327.

## Retro 2026-12-21 10:46 MST (main 9c5b375d #632, since #610)
Window: 21 merges (#611-#632 excl. retro #613), duplicates 0,
blocked 0 new, flakes 0 reported, red-on-main 0. Smoke floor
649->658 (lanes self-ratcheted to 657; #632 unratcheted,
retro 657->658=actual), kit 1049->1097 avg 40927B/813 ->
40199B/797, thin PLAN2 6/12->24/48, server 491->507/0/2skip,
selftest 654->658/0. Orchard Lite known-red FIXED (#631);
village runtime + Lite draws + fogwood Lite prims QA-open;
MP live-gap unchanged (schemas 012-015, two-browser).
Lessons -> checklist 10-12 above: explicit-path staging +
mergeStateStatus CLEAN (#631/#612); runtime-not-census perf
claims (#631); shorthand-vs-ring arithmetic + same-PR smoke
floor, recurred (#617/#632). Multi basis rule held ~78
(#616/#621/#626). Board held Overall ~88 basis #596 — Story
+ Perf/QA recounts still owed before any row moves.
Next improvement: Story journal recount (1309 errands vs
denominator) or Perf/QA recount — one recount per retro
until board basis is current; MP next slice live-verify
before more report-surface hardening.
## MP claim 2026-12-21 (ember/multiplayer-route-advertised-20261221)
Advertised-but-unrouted packets (audit-ranked #1): party
marker/loot/ping/banner, commission_*, guild_motd/guild_events
handlers exist + clients send + welcome advertises, but
world_presence dispatch never forwards them — silently dropped.
Widen router lists + character-selection gate + presence-level
socket integration test ratchet. Files: multiplayer/server/
world_presence.js, server tests, coordination.
Story/assets/placement/QA untouched.
MP result: router now forwards party_marker/loot/ping/banner,
commission_* and guild_motd/guild_events — four party features,
commissions and guild MOTD-read/board were advertised + built +
unit-tested but dead on the wire (unit tests bypass dispatch).
Character-selection gate covers the newly routed types +
chat_mute/chat_report/emote/party_leave. New socket-level
ratchet test/world_presence_routing (solo guest probes each
type, handler refusal proves routing; silence = dropped).
Server 508/0/2skip, selftest 656/0/0 SCRIPT ERROR. Multi ~79%
merged-not-live (no deploy; Render Dec 18 build, schemas
012-015 + two-browser still owed). Audit-ranked next: whisper
report context (recipient-only audience); encounter AOI +
ephemeral; cooldown parity (chat_mute/save_get/character ops).

## Ember assets claim 2026-12-21 (ember/foundry-lebellia-civic-b7-20261221)
Interior queue: lebellia_civic_interiors_b7 — 12 NEW props, 6 each
in lebellia_guildhall (Charter Hall) and lebellia_archive
(Rootsong Reading Hall), the b4-trio rooms queued next after
cloudgrove b8 (#630; 4 bespoke b4 props each + thin PLAN/PLAN2
pairs, thinner than the civic six at 6 bespoke each). North
corners, side-wall segments and south corners, clear of b4
south/north props, thin pairs, record stand, host (-3.9,2.2),
code tables/benches/bookshelves/ferns/lanterns and spots.
Files: tools/build_lebellia_civic_interiors_b7.py,
art/models/lebellia_civic_interiors_b7/,
scripts/lebellia_civic_b7_props.gd, one hook line in
scripts/interiors.gd, placement smoke/rooms shot, kit doc,
ledger. QA village-landmark-diet #636 untouched.
lebellia_civic_interiors_b7 built AND placed in-room (Ember
assets 2026-12-21): 12 lean props (avg 22.8KB/435 tris, max
30.7KB/596), 6 keeper-trade props each in lebellia_guildhall
(Charter Hall: charter ribbon bench, road repair model table,
visitor cloak peg rail, expedition ration crate stack, charter
amendment slate stand, neighbor bell rope frame) and
lebellia_archive (Rootsong: two-witness binding press, doubt
margin note board, rootsong listening horn stand, fragile
page drying rack, owl perch reading ladder, blank shelf
promise cabinet), north/south corners + side walls;
docs/LEBELLIA_CIVIC_INTERIORS_B7_KIT.md. Placement smoke
570/0 (incl. interiors hook source-lock), Inside 83/83,
+6 draws/room, none outdoors. Ledger (recomputed after
merging main through #645): kit GLBs 1097->1109,
total 1707->1719, smoke files 662, kit avg maxima
39912->39727B / 789->785 tris. Next interior slice:
lebellia_hearth (last b4-trio room) + lodge_marsh, or audit
thinnest rooms again.

## QA claim 2026-12-21 (ember/qa-village-landmark-diet-20261221)
Village joined-cell kit-landmark tri diet (queued by QA
village-prims #631 result): four_bells/market/wren/
picture_book kit GLBs avg ~1200-1400 tris sit in village
joined cells; village desktop prims 377442 vs 350k budget,
Lite 252010 vs 180k. Diet the measured primitive dominator
in those kits' build scripts (2.5D picture-book look kept,
bounds/placement unchanged), regenerate + repack, tighten
ceilings to actual, never raise. Files: kit build scripts
+ GLBs as measured, vertex_color/draw smokes, ledger,
coordination. QA lite-join (static_batch/main/world_stream),
story w61 untouched.
QA result: kit-landmark tri diet landed — four_bells/
market/wren/picture_book helpers cap-strip cone undersides
(sideways cones keep both caps) + limb ends, cone segments
capped at 8, ring major at 10, C default 8->7, L 6->5;
pack_glb embedded (reruns stay packed, MANIFEST bytes now
packed-actual). Kit tris 59192->50380 (-8812, -14.9%),
GLB bytes -8..-10%, kit avg maxima 40199B/797->39912B/789,
TRI_BUDGET locked 1350/1350/1200/1150, exact per-kit tri
totals in vertex_color smoke 575/0; assets+placement
smokes 98/837/98/429/98/478/98/465 all 0 failures.
Census frustum village 289326->282704, Lite 227114->
220492; runtime village flat 284/377442, Lite 230/252010
(LODs absorb, ceilings kept). Fogwood Lite re-measured
245/75892 vs ceilings 243/74322 (was 81550, known-red
QA-owned, not raised). Next QA: fogwood Lite prim diet;
lite-join still owns village cells.
## Story claim 2026-12-21 (ember/story-wave62-opensky40-hinterland20-20261221)
Wave 62: open-sky fortieth asks (+1 plains wrapping past
own door / +3 windgrass home-side next offset, 351->360,
none repeats thirty-ninth door, targets once) + hinterland
twentieth asks (171->180, third visits to twelfth-ask
doors, chain-gated on each giver's nineteenth from
wave 60), journal/chain 1309->1327. Files:
scripts/ch5_open_sky_neighbours.gd,
scripts/hinterland_residents.gd,
scripts/journal_waymarks.gd,
chain/journal/prior-wave smokes, new wave62 smoke.
Assets/QA/MP/placement untouched; no other story claim open.
Story wave 62 result: open-sky fortieth 351->360
(+1 plains wrapping past own door / +3 windgrass
home-side next offset, none repeats thirty-ninth door,
targets once) + hinterland twentieth (171->180, third
visits to twelfth-ask doors, chain-gated on each giver's
nineteenth from wave 60), journal/chain 1309->1327.
Coin ceiling consciously raised in-PR: errand issuance
+6,903 -> 353,009 incl. start. Smokes wave62 1734/0,
chain 60188/0 errands=1327 residents=97, journal
14659/0, regressions 27/30/33-61 green, selftest
658 PASS failures 0, 0 SCRIPT ERROR.
Next story slice: wave 63 open-sky forty-first
(+2 plains / +4 windgrass, 360->369) + core/keepers
twentieth (Items quests 262->270, chain-gated on each
giver's nineteenth from wave 61), journal/chain
1327->1336.
## Story claim 2026-12-21 (ember/story-wave63-opensky41-core20-20261221)
Wave 63: open-sky forty-first asks (+2 plains / +4
windgrass home-side next offset, 360->369, none repeats
fortieth door, targets once) + core/keepers twentieth
asks (Items quests 262->270, chain-gated on each giver's
nineteenth from wave 61), journal/chain 1327->1336.
Files: scripts/ch5_open_sky_neighbours.gd,
scripts/items.gd, scripts/tests.gd,
scripts/journal_waymarks.gd, chain/journal/prior-wave
smokes, new wave63 smoke. Assets/QA/MP/placement
untouched; no other story claim open.
Story wave 63 result: open-sky forty-first 360->369
(+2 plains / +4 windgrass home-side next offset, none
repeats fortieth door, targets once) + core/keepers
twentieth (Items quests 262->270, chain-gated on each
giver's nineteenth from wave 61), journal/chain
1327->1336. Coin ceilings consciously raised in-PR:
errand issuance +4,581 -> 357,590 incl. start,
Items.QUESTS +2,960 -> 66,020. Smoke floor ratcheted
658->660 in-PR (659 actual + wave63 smoke). Smokes
wave63 1094/0, chain 60600/0 errands=1336
residents=97, journal 14758/0, regressions
27/30/33-62 green, selftest 660 PASS failures 0,
0 SCRIPT ERROR.
Next story slice: wave 64 open-sky forty-second
(+3 plains / +1 windgrass wrapping past own door,
369->378) + hinterland twenty-first (180->189,
chain-gated on each giver's twentieth from wave 62),
journal/chain 1336->1354.
## MP claim 2026-12-21 (ember/multiplayer-whisper-report-20261221)
Whisper report context (audit-ranked next after #633):
delivered whispers retained in the shared context ring
with audience=[recipient] only, so only the recipient's
report attaches them; filtered (mute/block) whispers
never retained, sender/third-party reports get nothing.
Files: multiplayer/server/world_social.js, report-context
tests, coordination. Story/assets/placement/QA untouched.
MP result: delivered whispers now retained in the shared
context ring with audience=[recipient] only — the
recipient's report attaches the line they received
(server-captured region included); sender, bystanders
and later reporters get nothing; mute/block-filtered
whispers never retained; whisper sub-cap 100/300 so a
whisper flood cannot evict nearby/party/guild evidence.
No wire/schema/client change; still RAM-only, 10-min
TTL. Policy docs/comments updated (foundation doc,
controller, presence). Residual: whisper-then-log-off
still unreportable (chat_report resolves online only;
offline report-by-handle is a separate protocol slice).
Server 510/0/2skip, selftest 658/0/0 SCRIPT ERROR.
Multi ~79% merged-not-live (no deploy; Render Dec 18
build, schemas 012-015 + two-browser still owed).
Audit-ranked next: encounter AOI + ephemeral; cooldown
parity (chat_mute/save_get/character ops); offline
report-by-handle.

## Placement claim 2026-12-21 (ember/placement-cloudgrove-batch-cull-20261221)
Perf slice (queued by #629, interiors alternate done):
CloudgroveBatch cells sit at world origin with no range cull, so
every 40m chunk draws from anywhere. Recentre each batch node on
its cell vertex centroid, offset verts (world transforms identical),
visibility_range_end 58+ceil(spread), margin 6 (CloudRim convention
in cloudgrove.gd). Files: scripts/cloudgrove_batch.gd, batch smoke,
coordination. Assets b7/QA lite-join/story/MP untouched.
Placement result: CloudgroveBatch cells recentred on cell AABB
centre + visibility_range_end 58+ceil(spread), margin 6 (were at
world origin, range 0); world transforms identical, 2.5D authored
camera unchanged. Also fixed packed-array copy-on-write bug: UV/
colour appends never wrote back to the group dict, so UV/colour
prims built invalid surfaces. New smoke cloudgrove_batch_cull
13/0 (two-chunk synthetic: recentre, cull, vertex preservation,
range-culled prim unmerged); census guard + floor 131->132,
smoke floor +1. Perf stats same-build before/after draws flat
(academy 250->250, market 253->254, aerie 201->201; frustum AABB
already culled in-district — no draw claim, far-camera/shadow
cull now sees true cell positions). shadow_range_cull 53/0,
canopy 7/0, selftest 660/0/0 SCRIPT ERROR. draw_call_cull
453/1 vista prims 24312 vs 25732 identical on origin/main
(pre-existing, QA-owned). Inside 83/83, Placed 100%.
Next placement: interiors alternate — thin PLAN2 lodges
amber/glass/ember/star/root + reeve second pass.

## QA claim 2026-12-21 (ember/qa-lite-join-cells-20261221)
Lite join-cell prim fix (queued #606): orchard Lite prims
161582 vs 143532 ceiling, fogwood 81550 vs 74322 known-red —
joined-cell origins pull far pieces inside the 46+6 Lite range.
Spread-compensate joined cells + flora patches in Lite,
tighten ceilings to actual, never raise. Files:
scripts/static_batch.gd, scripts/main.gd, scripts/world_stream.gd,
join/lite smokes, ledger, coordination.
QA result: Lite spread compensation landed (recovered local
commits, rebased onto #639, re-measured) — join lite mode
(absorb off, centroid origin, join_spread meta), _lite_clamp
compensates <=12m spread end 46-spread margin 4, flora
patches 46-min(spread,14) margin 4. Margin is hysteresis
not fade; end-margin is effective range (margin 6 fogwood
67066 prims, 2: 74386 over ceiling, 4: 71346 chosen,
pop-in 42-spread). Lite --shot: orchard 266/96573, roots
249/106605, fogwood 240/71346 (known-red cleared), village
230/252020; ceilings tightened actual (+306 prims).
Desktop unchanged, re-measured 367/271965, 314/307824,
291/130236, 284/377452 (draw +2 drift kept, prim ceilings
tightened orchard/roots). Named-scenic/streamed joins get
no spread comp (audit gap, next QA candidate). Next QA:
village prims (desktop 377452/350k, Lite 252020/180k);
cap-strip scatter cones.

## Ember assets claim 2026-12-21 (ember/foundry-cloudgrove-b9-20261221)
Interior queue: cloudgrove_interiors_b9 — 12 NEW props, 6 each
in aether_windhouse (Aetherfern Windhouse) and starweft_lens
(Starweft Lens Tower), next thinnest tier after lebellia b7
(#638 in flight, guildhall/archive untouched): 6 PLAN GLB each
(hinterland b2 side walls + cloudgrove b5 north pair), no thin
rows. North corners + north side-wall segments + south flanks,
clear of b2/b5 props, kind furniture, entry corridor and
entry/rest/inspect/chest/gather/resident/rootway spots.
Files: tools/build_cloudgrove_interiors_b9.py,
art/models/cloudgrove_interiors_b9/,
scripts/cloudgrove_b9_interior_props.gd, one hook line in
scripts/interiors.gd, placement smoke/rooms shot, kit doc,
ledger. Placement/QA/story/MP lanes untouched.
cloudgrove_interiors_b9 built AND placed in-room (Ember
assets 2026-12-21): 12 lean props (avg 25.8KB/513 tris, max
35.4KB/758), 6 keeper-trade props each in aether_windhouse
(bridle line tension rack, gust ribbon dye vat, spar steam
box, tail feather sorting tray, anchor knot practice post,
current-return chart easel) and starweft_lens (lens
polishing turntable, starweft thread spool cabinet, eclipse
shutter crank stand, dew-point hygrometer post,
constellation naming slate rack, counterweight chain hoist
frame), north corners + north side-wall segments + south
flanks; docs/CLOUDGROVE_INTERIORS_B9_KIT.md. Placement smoke
480/0 (incl. interiors hook source-lock), selftest 660/0/0
SCRIPT ERROR, Inside 83/83, +6 draws/room, none outdoors.
Ledger: kit GLBs 1097->1109, total 1707->1719, smoke files
661->662, kit avg maxima 39912->39760B / 789->786 tris. Next
interior slice: nimbus_camp second pass / next thinnest tier.

## Placement claim 2026-12-21 (ember/placement-thin-rooms-b18-20261221)
Interiors alternate (queued by #629/#642): thin-room batch 18
second pass — lodges amber/glass/ember/star/root + reeve, +2
second-instance area props each (12, no new bytes) via PLAN2 in
thin_room_interior_props.gd (PLAN2 24->30 rooms). Lodge north
flanks are taken by lodge b3 (#581), so batch-17 lodge_marsh
PLAN2 pair (same +-3.6,-3.85) overlaps b3 — relocating that pair
to the free spots this batch uses. Files:
scripts/thin_room_interior_props.gd,
tools/thin_room_interior_placement_smoke.gd, rooms shot,
coordination. Assets b7 (#638)/QA/story/MP untouched.
Placement result: thin-room batch 18 second pass — lodges
amber (spoolfin perch west gap + camp log stand north-inner),
glass (cork tray table north-inner + kettle tap stand east),
ember (ash sifter west + bell clapper rack east), star (lens
cradle west + lens telescope east), root (wickbun bark perch
west + calendar ring east), reeve (crossing ledger stand NW +
waypoint pennant rack east) +2 second-instance area props each
(12, no new bytes) via PLAN2 (PLAN 73/146 unchanged, PLAN2
30 rooms/60; streamed with room, shared vertex material,
shadow off, colliders, bed/counter/keeper/b1/b2/b3/thin pairs,
patrons, table and spots clear, 2.5D walls only). Also fixed
batch 17 lodge_marsh pair sharing the lodge b3 north flanks
(+-3.6,-3.85 vs b3 +-3.6,-3.8): relocated to west gap + east
band; smoke lodge fixed points now include the b3 flanks so
no thin prop can share them again. Smoke thin_room 5783/0,
selftest 660 PASS failures 0, 0 SCRIPT ERROR. Inside 83/83,
Placed 100%. Interior audit: 73 PLAN rooms + 30 second-pass;
next PLAN2 grouping from the remaining 43 PLAN rooms.
Next placement: perf slice (interiors alternate done),
streamed-region kit-landmark join audit-ranked.

## Retro 2026-12-21 12:46 MST (main 30eb4656 #648, since #635)
Window: 12 merges (#636-#646, #638, #648; #647 open),
duplicates 0, blocked 0 new, flakes 0 reported, red-on-main
0 new (draw_call_cull vista 453/1 pre-existing, QA-owned).
Smoke floor 658->663 (=actual, lanes self-ratcheted), kit
1097->1121 avg maxima 40199B/797 -> 39578B/782, total GLBs
1707->1731, thin PLAN2 24/48->30/60, server 507->510/0/2skip,
selftest 660/0. Fogwood Lite known-red CLEARED (#645);
village prims still over budget both modes (QA open).
Cleanup: 220 duplicate icon staging PNGs deleted (#644).
Lessons -> checklist 13-16 above: socket dispatch probe
(#633), all-layer room fixed points (#648), packed-array
copy-on-write recurrence (#642), parallel ledger basis
(#638/#646). Multi ~79 basis #633/#641, no drift. Board held
Overall ~88 basis #596 — Story + Perf/QA recounts still owed
before any row moves (carried; one recount per retro).
Next improvement: Perf/QA recount (fogwood/orchard/roots
Lite cleared since basis) or Story journal recount (1336
errands); MP live-verify (schemas/two-browser) before more
report-surface hardening.
## MP claim 2026-12-21 (ember/multiplayer-encounter-aoi-20261221)
Encounter AOI + ephemeral events (audit-ranked next after #641):
encounter state/hit/pulse/support/tactic broadcasts are
instance-wide today (idle living-mob patrol = 5Hz x3 to every
active peer; hit events critical-class, can terminate slow far
clients). Gate audience by distance to encounter pos with
28/34u hysteresis (presence convention), entry resync in the
1s update, hit/pulse/support/tactic (+living_ twins) become
ephemeral in transport; encounter_state stays critical,
onJoin snapshot unconditional. Files: multiplayer/server/
world_encounter.js, world_transport.js, server tests,
coordination. Story/assets/placement/QA untouched.
MP result: encounter broadcasts AOI-gated (28u enter / 34u exit
hysteresis around encounter pos, presence convention) for
state/hit/pulse/support/tactic — covers Sentinel, Sky Warden,
living mobs and Colossus via createWorldEncounter. Idle far
peer: 3 mobs' 5Hz patrol + unseen-fight hit lines -> join
snapshot only (m30 socket test now locks no patrol stream at
42u spawn); entry resync in the 1s update; seen pruned on
disconnect/switch/update. Hit/pulse/support/tactic (+living_
twins) ephemeral in transport — shed at SOFT, encounter_state
stays critical, slow far clients no longer terminated by
unseen fights. No wire/schema/client change; rewards were
already proximity-gated. Server 512/0/2skip, selftest 660/0.
Multi ~80% merged-not-live (no deploy; Render Dec 18 build,
schemas 012-015 + two-browser still owed). Audit-ranked next:
cooldown parity (chat_mute DB write/packet, save_get,
character create/select — audited 2026-12-21); sentinel
contributor leash-prune; offline report-by-handle.

## QA claim 2026-12-21 (ember/qa-village-prims2-20261221)
Village prims round 2 (queued by QA lite-join #645 result):
village desktop prims 377452 vs 350k budget, Lite 252020 vs
180k; census dominators world-root joined + multimesh (#623).
Profile village spot by family, cut invisible geometry
(cap-strip/ring/segment diet, exact silhouette where possible),
tighten ceilings to actual, never raise. Also recheck
draw_call_cull vista known-red from #642 (24312 vs 25732).
Files: village-visible builders/scatter, draw_call_cull smoke,
ledger, coordination. Wave40 PR #647 (game/items/town)
untouched; story/assets/MP untouched.
QA result: scatter/tree cap-strip r2 landed — ice_spire
356->204 (bevel+base cap), blossom/gold/snow 860->820,
willow 868->696, fruit_tree 1212->1078 (cap param ported to
build_bellroot, fruit only), flowers 190->160, fern 108->81;
exact locks vertex 578/0, draw_call_cull 453/0, emissive
173/0, opt_visibility 1392/0, selftest 660/0/0 SCRIPT ERROR.
Runtime --shot: orchard prims 271965->250863, roots
307824->281030, fogwood 130236->122636; Lite 96573->91763 /
106605->100593 / 71346->68499; ceilings tightened actual+306.
Village runtime FLAT 377452->377419 / Lite 252020->251987
(census frustum 282704->270694): village prims are lamp/PSSM
shadow-pass bound, not scatter — 350k/180k budgets still
open. Vista known-red (#642) CLOSED: lock 24312 was correct,
25732 was stale .godot import cache; lock now 23973.
Note: story wave64 smoke hung 25min holding godot flock
(4s CPU), QA killed it to unblock MP/retro/QA queue; story
re-queued behind. Next QA: village shadow-caster/joined-cell
prim profile near spot (lamp casters, census top MultiMesh
4800/4100); Lite draws 230-266 vs 200.

## Story claim 2026-12-21 (ember/story-wave64-opensky42-hinterland21-20261221)
Wave 64: open-sky forty-second asks (+3 plains / +1
windgrass wrapping past own door, 369->378, none repeats
forty-first door, targets once) + hinterland twenty-first
asks (180->189, chain-gated on each giver's twentieth
from wave 62), journal/chain 1336->1354.
Files: scripts/ch5_open_sky_neighbours.gd,
scripts/hinterland_residents.gd,
scripts/journal_waymarks.gd, chain/journal/prior-wave
smokes, new wave64 smoke. Assets/QA/MP/placement
untouched; no other story claim open.
Story wave 64 result: open-sky forty-second 369->378
(+3 plains / +1 windgrass wrapping past own door, none
repeats forty-first door, targets once) + hinterland
twenty-first (180->189, third visits to thirteenth-ask
doors, chain-gated on each giver's twentieth from wave
62), journal/chain 1336->1354. Coin ceiling consciously
raised in-PR: errand issuance +7,146 -> 364,736 incl.
start. Smoke floor ratcheted 662->663 in-PR. Smokes
wave64 1761/0, chain 61403/0 errands=1354 residents=97,
journal 14956/0, regressions wave27/30/33-63 green,
selftest 660 PASS failures 0, 0 SCRIPT ERROR.
Next story slice: wave 65 open-sky forty-third
(+1 plains wrapping past own door / +2 windgrass,
378->387) + core/keepers twenty-first (Items quests
270->278, chain-gated on each giver's twentieth from
wave 63), journal/chain 1354->1363.

## Ember assets claim 2026-12-21 (ember/foundry-cloudgrove-b10-20261221)
Interior queue: cloudgrove_interiors_b10 — 12 NEW props, 6 each
in nimbus_camp (Nimbus Wayfarer's Camp, Lark cartographer;
last 6-PLAN-GLB room, queued by b9) and cloudbell (Cloudbell
Bellhouse, 7-PLAN-GLB next tier). Nimbus: north inner-west
(east of cot), NE corner, east north side-wall, south wall
flanks, SW south flank — clear of hinterland b2 side props,
cloudgrove b5 north pair, cot/table/inspect/gather/resident/
entry spots. Cloudbell: north inner flanks, north + mid
side-walls — clear of b1 bell frame, b3 pair, thin PLAN/PLAN2
rows, bell posts, tuning plinth, inspect/entry spots.
Files: tools/build_cloudgrove_interiors_b10.py,
art/models/cloudgrove_interiors_b10/,
scripts/cloudgrove_b10_interior_props.gd, one hook line in
scripts/interiors.gd, placement smoke/rooms shot, kit doc,
ledger. Placement/QA/story/MP lanes untouched.
cloudgrove_interiors_b10 built AND placed in-room (Ember
assets 2026-12-21): 12 lean props (avg 25.9KB/495 tris, max
34.4KB/712), 6 keeper-trade props each in nimbus_camp (route
thread spool rack, sky-current kite cradle, waypoint lantern
shelf, map drying line frame, travelling kettle tripod, pack
mending bench) and cloudbell (clapper felt press, bell rope
splice bench, handbell polishing rack, wind-arrival chime
frame, tuning mallet cabinet, bell mould sand box); nimbus
was the last 6-PLAN-GLB room, cloudbell 7-tier.
docs/CLOUDGROVE_INTERIORS_B10_KIT.md. Placement smoke 456/0
(incl. interiors hook source-lock), selftest 660/0/0 SCRIPT
ERROR, Inside 83/83, +6 draws/room, none outdoors. Ledger:
kit GLBs 1121->1133, total 1731->1743, smoke files 663->665 (with wave64),
kit avg maxima 39578->39434B / 782->779 tris. Next interior
slice: remaining 7-tier pair (amber_seedbank/dewdrift/
driftglass/moonweave_reading/netmender/reedwatch_house/
smithy/throne).
## Placement claim 2026-12-21 (ember/placement-room-props-join-20261221)
Perf slice (queued by #648; streamed join #615 already landed,
so audit-ranked next): interior kit props never join — all 31
*_interior_props hooks spawn raw GLB holders (named, *_kind/
*_room meta, shared vertex material override, shadow off), and
room_stream's StaticBatch.merge cannot touch GLB instances.
566 prop rows / 83 rooms, median 8 draws/room, max 14. Add
StaticBatch.join_room_props(group) matching only that exact
signature, bake to one surface, call in room_stream.ensure
after merge, before shadow_cull.register. Colliders/spots are
separate; no runtime name/meta lookup exists. Files:
scripts/static_batch.gd, scripts/room_stream.gd, new
tools/room_props_join_smoke.gd, coordination. Assets
cloudgrove-b10/story wave64/QA village/MP untouched.
Placement result: room-props join landed.
StaticBatch.join_room_props(group) in room_stream.ensure after
merge, before shadow_cull.register: holders matching the exact
interior-prop signature (named, *_kind/*_room meta only, shared
vertex-colour override, shadow off, range 0) bake into one
surface per room; scripted/grouped/invisible/extra-meta/
colour-less/shadow-on/ranged refused whole. Census all 83
rooms through room_stream: 83/83 joined, 578 kinds (566
pre-b10 + 12 b10), 0 holders left, min 2 max 14 per room,
draws -(props-1) in the occupied room, prims/tris/range/
shadow unchanged, colliders/spots/refresh_home intact, 2.5D
authored camera unchanged (inn shot verified). Smoke
room_props_join 72/0 (synthetic signature/refusals + 6 real
rooms + unload/re-ensure), thin_room 5783/0, streamed_join
64/0, draw_call_cull 453/0, opt_visibility 1392/0,
kit_landmark_join 32/0, selftest 0 failures. Inside 83/83,
Placed 100%. Next placement: interiors alternate — thin
PLAN2 next grouping from remaining 43 PLAN rooms; perf queue
after: JOIN_EXCLUDE holders (LanternVigil/FenGather in-place
join + range/shadow stamp, #627 precedent; OpenSkyNeighbours
is story-file, coordinate first).

## QA claim 2026-12-21 (ember/qa-village-shadow-20261221)
Village prims round 3 (queued by QA village-prims2 #651 result):
village runtime prims 377419 desktop vs 350k budget, Lite
251987 vs 180k; scatter cuts flat at runtime — prims are
lamp/PSSM shadow-pass bound. Profile village spot shadow
casters + joined cells + top MultiMesh, cut invisible shadow
geometry (caster-off / shadow-proxy / segment diet, exact
silhouette where possible), tighten ceilings to actual, never
raise. Files: village-visible builders/lighting, draw_call_cull
/ opt_visibility smokes, ledger, coordination. Assets/story/MP/
placement claims untouched (room-props-join, lebellia b6/b7,
willowmere b4, mp cooldown-parity).
QA result: Lite range cap 52->48 m (main _lite_clamp joined
42-spread, region_stream _apply_lite, world_stream patches
42-spread). A/B --shot Lite: village draws/prims 231/251987
->223/248853, orchard 266/91763->260/71859, roots 249/100593
->244/86539, fogwood 240/68499->230/53605. Cap 44 measured
better (219-255 draws) but ate orchard north backdrop in
shots; 48 kept it — backdrop diag>=40 exempt either way.
Desktop village steady 285/377419: lamp budget 3->2 and sun
orthogonal A/B both flat (shadow cache, spike frames only),
so desktop prim budget needs joined-cell member diet /
grove patch cell split, not shadow toggles. Ledger Lite
ceilings tightened to actual(+306 prims). Next QA: desktop
joined-cell prim diet (world-root cells ~162k census prims
at village) or Lite labels/sprites cap hole (58+6 authored
sprites draw past Lite cap; LabelCull/SpriteCull no Lite
branch).

## MP claim 2026-12-21 (ember/multiplayer-cooldown-parity-20261221)
Cooldown parity (queued by encounter-AOI #650 result): chat_mute
toggle has no cooldown and every ack (even no-op) fires a durable
setMute DB write; save_get has only the pendingSave mutex (DB read
+ large save_state per sequential packet; save_put already 4s);
character_create/select have only pendingCharacter (create =
insert+list, select = full progression/social/encounter re-init +
viewer leave/join). Add: state-changing mute toggle 500ms +
no-op ack free/no DB write; save_get 1s (stamp cleared on select
success + save_conflict so stock client flows never hit it);
character packets 8/30s attempt window (stock create retries max
4) + 2s re-select gate after a successful select. Files:
multiplayer/server/world_social.js, world_presence.js, server
tests, one client error-code line in scripts/world_presence.gd,
coordination. Assets/story/placement/QA untouched.
MP result: cooldown parity landed. chat_mute state-changing toggle
500ms (mute_cooldown, friendly client notice); no-op toggle acks
free and presence persists only on a real change (either session or
account set; reconnect unmute with durable-only mute is a real
change, m32 regression). /ignore shares the same toggle stamp and
repeat-ignore writes nothing. save_get 1s between reads
(save_rate_limited), stamp cleared on character select and on
completed save_put (ok/conflict) so stock select/conflict re-reads
never trip it; client retries a rate-limited initial read instead
of losing cloud sync. character_create/select attempt window
8/30s (character_cooldown; stock create retries max 4 + select);
no re-select rest (same-character re-select is a legitimate
refresh, m30 loadout test); client resends create/select on
cooldown (bounded) instead of guest fallback. Gates are
per-connection like existing cooldowns (reconnect resets; join
cost + already_online bound that loop). Server 514/0/2skip,
selftest 660/0/0 SCRIPT ERROR. Multi ~80% merged-not-live (no
deploy; Render Dec 18 build, schemas 012-015 + two-browser still
owed). Audit-ranked next: sentinel contributor leash-prune;
offline report-by-handle.

## Placement claim 2026-12-21 (ember/placement-thin-rooms-b19-20261221)
Thin-room batch 19, interiors alternate (queued by room-props
join #654): PLAN2 second pass on Cloudgrove thinnest art-kit six
(lapis_hearth/sage_house/windwright_exchange/wind_festival/
celestial_harbor/aerie_commons) +2 second-instance area props
each (12, no new bytes) via PLAN2 in
thin_room_interior_props.gd (PLAN2 30->36 rooms). PLAN pairs hug
south entry flanks, IN furnish north band + benches, so PLAN2
takes free side-wall mid segments; spots/entry/camera clear,
props join into the room surface (#654) so no net draw rise.
Files: scripts/thin_room_interior_props.gd,
tools/thin_room_interior_placement_smoke.gd, rooms shot,
coordination. Assets amber/dewdrift b11, studio wave44, QA/MP
untouched. Perf queue after: JOIN_EXCLUDE LanternVigil/
FenGather in-place join (audited GO, range-0 -20, draws -6).
Placement result: thin-room batch 19 landed.
Cloudgrove thinnest art-kit six (lapis_hearth/sage_house/
windwright_exchange/wind_festival/celestial_harbor/
aerie_commons) +2 second-instance area props each (12, no new
bytes) via PLAN2 (PLAN 73/146 unchanged, PLAN2 36 rooms/72;
side-wall mid segments, PLAN south flanks + IN furnish north
band/benches + spots/entry/camera clear, 2.5D walls only,
streamed with room and joined into the room surface #654 so
no net draw rise). Smoke thin_room 6101/0 (incl. PLAN2
clearance vs PLAN pairs), selftest 660/0/0 SCRIPT ERROR.
Inside 83/83, Placed 100%. Next placement: perf slice
JOIN_EXCLUDE LanternVigil/FenGather in-place join (audited
GO: range-0 -20, shadow casters -20, draws -6, flip
streamed_join locks, bundle FenRepair stamp; cg_tie/cg_free
-13 draws after), then PLAN2 hanging_gardens/skyroot_archive/
convocation/forbidden_library/proving grouping.

## Retro 2026-12-21 14:47 MST (main 0b5d762e #661, since #648)
Window: 14 merges (13 lane #647,#650-#661 excl. retro #649;
#662 assets b11 open claim untouched), duplicates 0,
blocked/timeout 1 (wave64 flock hang 25min, killed #651),
flakes 0, red-on-main 0 (vista known-red CLOSED #651).
Smoke floor 663->666 (=actual), kit 1121->1133 avg maxima
39578B/782 -> 39434B/779, total GLBs 1731->1743, thin
PLAN2 30/60->36/72, server 510->514/0/2skip, selftest
660/0, journal 1336->1354 (#652). Village prims still
over both budgets (desktop 377419/350k, Lite 248853/180k
after #657); room-props join 578/83 (#654).
Lessons -> checklist 17-20 above: stale-checkout/blocked-
retro (owed 14:46), flock-hang watchdog (#651), stale-cache
lock check (#651), perf-A/B picture + stock-flow rate-limit
exemption (#657/#659). Ledger-text delta drift recurred
(wave64 text 662->663 vs file 663->664) — checklist 16
stands, quote file value not delta arithmetic. Multi ~80
basis #650/#659, no silent drift. Board held Overall ~88
basis #596 — Story + Perf/QA recounts still owed before
any row moves (carried; one recount per retro).
Next improvement: Perf/QA recount (Lite cap + vista closed
since basis; village still over) or Story journal recount
(1354 errands); MP live-verify (schemas/two-browser)
before more report-surface hardening.
## MP claim 2026-12-21 (ember/multiplayer-sentinel-leash-20261221)
Sentinel contributor leash-prune (queued by cooldown-parity #659
result): the abandon/out-of-leash contributor prune + HP reset in
world_encounter update() is gated on the AI branch, so Sky Warden
resets on abandonment but the Grove Sentinel never does — chip
damage, contributor_count and pulse cycling persist indefinitely
while the contributor stays online anywhere on the map, and stale
damage keeps tactic/chorling gates satisfied on return. Hoist
prune+reset for all encounters (Sentinel home=POSITION, leash
mirrors Sky Warden, just outside strike range), broadcast on
prune. Files: multiplayer/server/world_encounter.js, server
tests, coordination. Assets/story/placement/QA untouched.
MP result: sentinel leash-prune landed. Abandon/out-of-leash
contributor prune + HP reset hoisted out of the AI-only branch in
world_encounter update(): Sentinel home=POSITION, leash 5.5
(mirrors Sky Warden, just outside strike range so stepping out of
the pulse radius keeps you in); prune broadcasts even at full HP
(support-only contributor), disconnect/character-switch
abandonment resets too. ren11 chorling test updated: it encoded
the stale-contributor behavior (cast from x=999 then cast again on
return) — now asserts reset + chorling_engage_first re-engage.
Server 515/0/2skip, selftest 660/0/0 SCRIPT ERROR. Multi ~80%
merged-not-live (no deploy; Render Dec 18 build, schemas 012-015
+ two-browser still owed). Audit-ranked next: offline
report-by-handle (client fallback + directory.mailTarget +
async chat_report branch; guest offenders stay unreportable).
convocation/forbidden_library/proving grouping.

## QA claim 2026-12-21 (ember/qa-lite-label-sprite-cap-20261221)
Lite label/sprite cap hole (queued by QA Lite-range #657 result):
LabelCull has no Lite branch (landmark labels stamp 58+6 even on
Lite, past the 48 m Lite cap) and both LabelCull/SpriteCull skip
authored ranges, so authored 58+6 labels/sprites draw past the
Lite cap. Fix inside the two sweeps only: Lite landmark labels
44+4 (=48), authored ranges clamp end+margin<=48 on Lite,
keep_far_* exemptions honoured, desktop untouched. Files:
scripts/label_cull.gd, scripts/sprite_cull.gd, label/sprite
range smokes, ledger if ceilings move, coordination.
Placement b19/assets/story/MP claims untouched.
QA result: Lite label/sprite cap landed. LabelCull gains the
Lite branch it never had (landmark labels stamp 40+4 on Lite,
was 58+6) and both sweeps clamp authored ranges to 40+4 on Lite
via minf — authored 58+6 labels (gather signs, town marks) and
sprites (gardener/merchant/resident/murmur) drew to 64 m, past
the 40+4 _lite_clamp promises labels/sprites. Tight authored
ranges + keep_far_* untouched, desktop unchanged, clamped count
returned, lite_override param lets smokes force both branches.
Lite census: labels at 58 m 277 -> 0, 0 labels/sprites past
40+4. Smokes label 27/0 desktop + 28/0 Lite, sprite 30/0 +
31/0, qa_lite_environment 14/0 Lite, selftest 660 PASS/0
failures/0 SCRIPT ERROR, ratchet holds (smoke floor 666->670).
Lite --shot draws/prims village 227/249049, orchard
260/71859, roots 247/86733, fogwood 234/53801: draws +3-4 over
ceilings at village/roots/fogwood is drift from waves since
#657 (this slice only removes draws), ceilings kept, prims
inside ceilings. 2.5D unchanged (range only, camera/sprites
untouched). Next QA: desktop joined-cell prim diet (village
377419 vs 350k) or Lite draw drift hunt (+3-4 since #657).

## Assets claim 2026-12-21 (ember/foundry-driftglass-moonweave-b12-20261221)
Next interior slice queued by amber/dewdrift b11 (#662, in
flight, untouched): remaining 7-tier pair driftglass +
moonweave_reading, 6 keeper-trade props each (12 props),
following b10/b11 pattern. Files: new
tools/build_driftglass_moonweave_interiors_b12.py,
art/models/driftglass_moonweave_interiors_b12/,
scripts/driftglass_moonweave_b12_interior_props.gd, one hook
line in scripts/interiors.gd, placement smoke/rooms shot,
kit doc, ledger. Placement/QA/story/MP lanes untouched.
driftglass_moonweave_interiors_b12 built AND placed in-room
(Ember assets 2026-12-21): 12 lean props (avg 19.5KB/371
tris, max 27.7KB/508), 6 keeper-trade props each in
driftglass (kinship balance, fragment refraction lightbox,
gift parcel wrapping bench, disputed-year chronology wheel,
journey-tag ribbon rack, dual-signature comparison frame)
and moonweave_reading (blue-ink brewing vat, story-bundle
binding bench, chorling ink wash basin, lamp-trimming
stand, unreturned-traveller peg rail, margin-bridge chart
frame); both 7-tier. Inner flanks +-2.7,-1.75/1.7 + narrow
side-gap frames +-5.25,0.2 between archive stacks.
docs/DRIFTGLASS_MOONWEAVE_INTERIORS_B12_KIT.md. Placement
smoke 534/0 (incl. interiors hook source-lock), selftest
660/0/0 SCRIPT ERROR, Inside 83/83, holders bake into room
surface via room-props join (#654) so no net new draws,
none outdoors. Ledger: kit GLBs 1133->1145, total
1743->1755, smoke files 670->672, kit avg maxima
39434->39226B / 779->775 tris. Next interior slice:
remaining 7-tier pair (netmender/reedwatch_house/smithy/
throne), after b11 (#662) lands.

## MP claim 2026-12-21 (ember/multiplayer-offline-report-handle-20261221)
Offline report-by-handle (queued by sentinel leash-prune #664
result): chat_report resolves online peers only, so an offender
who logs off before being reported is unreportable (mail_report
already covers offline senders). Add handle-based fallback:
client sends target handle when no online peer id, server async
branch resolves via directory.mailTarget, same shared report
store/dedupe/rate cap, generic refusal for self/nonexistent/
guest (no existence oracle). Files: multiplayer/server/
world_social.js (+ wiring), scripts/world_presence.gd client
fallback, server tests, coordination. Assets/story/placement/
QA untouched.
MP result: offline report-by-handle landed. chat_report with no
resolving online peer falls back to msg.handle via the mail
directory (repository.social injected into world_social; existing
character handles only, guest offenders stay unreportable), same
shared store/dedupe/rate cap keyed acct:<uuid> (dedupes vs online
+ mail reports), context attaches by account so recent
world/audience-gated lines survive logoff, canonical handle stored,
ack echoes only client input. Self/nonexistent/guest/malformed/
bad-reason/no-directory/DB-failure all one generic invalid_report;
1s per-peer lookup spacing bounds probing, refusals spend no
budget; online same-name guest/other-account makes the handle
ambiguous (generic refusal, no misattribution), resolved account
online files as the online peer; reporter leaving mid-lookup files
nothing. Client /report always sends handle (+target_id when
resolved) via _report_packet; invalid_report notice updated.
Server 524/0/2skip (9 new world_chat_report_offline), mail smoke
62/0, selftest 660/0/0 SCRIPT ERROR. Multi ~80% merged-not-live
(no deploy; Render Dec 18 build, schemas 012-015 + two-browser
still owed). Next: two-browser post-[deploy]; player-menu report
entry (needs reason picker).
## Placement claim 2026-12-21 (ember/placement-vigil-fen-join-20261221)
Perf slice (queued by thin-room b19 #661, audited GO): JOIN_EXCLUDE
toggle holders LanternVigil (8 prims, willowmere) + FenGather_ x5
(2 prims + label each, fen) are range-0/shadow-on raw prims; join
in place under the named holder via StaticBatch.merge(marker)
(vigil 8->2 by material, gathers singleton-stamped 58+6), shadow
off, bundle FenRepair_ x2 range/shadow stamp. Toggle contracts
(refresh_festival/refresh_markers) and JOIN_EXCLUDE protection
unchanged; flip streamed_join locks, tighten willowmere/fen
ceilings. Files: scripts/willowmere.gd, scripts/willowmere_fen.gd,
tools/streamed_join_smoke.gd, new tools/vigil_fen_join_smoke.gd,
shot, coordination. Assets b11/story wave65/QA/MP untouched.
Placement result: vigil/fen in-place join landed.
StaticBatch.join_toggle_holder(holder) groups a named toggle
holder's unnamed prims by material fingerprint (no 8 m cell
split — merge() split vigil posts across cells 8->6), bakes via
_join 58+6, shadow off, stamps holder labels, refuses whole
holder on any non-_is_static mesh child. LanternVigil 8 prims
-> 2 meshes; FenGather_ x5 prims+label stamped; FenRepair_ x2
range/shadow stamped. Range-0 -20, shadow casters -20, draws
-6, no new bytes/prims/tris; toggles + JOIN_EXCLUDE unchanged,
2.5D camera untouched. Measured willowmere meshes 460->454
range0 36->28, fen 743 range0 45->33; streamed_join ceilings
tightened measured+5 (459/33, 748/38). Smoke vigil_fen_join
48/0, streamed_join 74/0, selftest 660/0/0 SCRIPT ERROR, smoke
floor ->674. ren08 timed out 900s under lane contention
(siltvault SCRIPT ERROR, untouched path); ren10 Lite fails are
art-frame/encounter only, no festival/vigil failures — both
pre-existing, not this slice. Inside 83/83, Placed 100%. Next
placement: interiors alternate PLAN2 hanging_gardens/
skyroot_archive/convocation/forbidden_library/proving grouping;
perf after: cg_tie/cg_free -13 draws (story-file, coordinate).
## Assets claim 2026-12-21 (ember/foundry-amber-dewdrift-b11-20261221)
Next interior slice queued by cloudgrove b10 (#653): remaining
7-tier pair amber_seedbank + dewdrift, 6 keeper-trade props each
(12 props), following b10 pattern. Files: new
tools/build_amber_dewdrift_interiors_b11.py,
art/models/amber_dewdrift_interiors_b11/,
scripts/amber_dewdrift_b11_interior_props.gd, one hook line in
scripts/interiors.gd, placement smoke/rooms shot, kit doc,
ledger. Placement/QA/story/MP lanes untouched.
amber_dewdrift_interiors_b11 built AND placed in-room (Ember
assets 2026-12-21): 12 lean props (avg 26.2KB/495 tris, max
35.9KB/660), 6 keeper-trade props each in amber_seedbank
(possible-season log stand, seed drawer label press, chorling
seed tray, latecomer lamp shelf, seed packet sealing bench,
sprout counting frame) and dewdrift (spring-count bead frame,
sky-dew jar shelf, seedling shade frame, bell-chime garden
rail, root basket hanger, watering can stand); both 7-tier.
docs/AMBER_DEWDRIFT_INTERIORS_B11_KIT.md. Placement smoke
498/0 (incl. interiors hook source-lock), selftest 660/0/0
SCRIPT ERROR, Inside 83/83, holders bake into room surface
via room-props join (#654) so no net new draws, none
outdoors. Ledger (merged after b12 #668): kit GLBs 1145->1157, total
1755->1767, smoke files 674->676, kit avg maxima
39226->39090B / 775->772 tris. Next interior slice:
remaining 7-tier pair (netmender/reedwatch_house/
smithy/throne).

## Story claim 2026-12-21 (ember/story-wave65-opensky43-core21-20261221)
Wave 65: open-sky forty-third asks (+1 plains wrapping past
own door / +2 windgrass home-side next offset, 378->387,
none repeats forty-second door, targets once) +
core/keepers twenty-first asks (Items quests 270->278,
chain-gated on each giver's twentieth from wave 63),
journal/chain 1354->1363. Files:
scripts/ch5_open_sky_neighbours.gd, scripts/items.gd,
scripts/tests.gd, scripts/journal_waymarks.gd,
chain/journal/prior-wave smokes, new wave65 smoke.
Assets/QA/MP/placement untouched; no other story claim open.
Story wave 65 result: open-sky forty-third 378->387
(+1 plains wrapping past own door / +2 windgrass, none
repeats forty-second door, targets once) + core/keepers
twenty-first (Items quests 270->278, chain-gated on each
giver's twentieth from wave 63), journal/chain
1354->1363. Coin ceilings consciously raised in-PR:
errand issuance +4,743 -> 369,479 incl. start,
Items.QUESTS +3,040 -> 69,060. Smoke floor ratcheted
672->673 combined with #668 (actual). Smokes wave65 1112/0, chain
61819/0 errands=1363 residents=97, journal 15055/0,
regressions wave27/30/33-64 green, selftest 662 PASS
failures 0, 0 SCRIPT ERROR.
Next story slice: wave 66 open-sky forty-fourth
(+2 plains / +3 windgrass, 387->396) + hinterland
twenty-second (189->198, third visits to fourteenth-ask
doors, chain-gated on each giver's twenty-first from
wave 64), journal/chain 1363->1381.
## QA claim 2026-12-21 (ember/qa-lite-draw-drift-20261221)
Queued by QA Lite label/sprite #667: Lite draw drift +3-4 over
ceilings at village/roots/fogwood, or desktop village prim diet
(377419 vs 350k; Lite village 249049 vs 180k). Audit: no
in-window commit added an always-drawn node; drift suspect is
fresh-log HUD text in --shot (prims +~195 at all three spots).
Slice: scatter patch split in scenery._instances (24x25m ->
12x12.5m, high-prim gated) and/or tight patch custom_aabb in
world_stream._make, whichever paired --shot A/B proves prims
down without draw-ceiling breach; shot determinism if drift
reproduces. Files: scripts/scenery.gd, scripts/world_stream.gd,
stream/qa smokes, ledger if ceilings move, coordination.
Placement vigil-fen/MP offline-report/story w65/assets b11
claims untouched.
QA result: Lite draw drift was not new content — #657 ceilings
were pre-rebase actuals; merged #657 itself measures Lite
village 227/roots 248/fogwood 234 vs ceilings 223/244/230
(HEAD 227/247/234, orchard 260 exact). LabelCull+SpriteCull
Lite caps 40+4 -> 32+4 (camera ground ~22m north/~18m
half-width): Lite draws roots 247->243, fogwood 234->233,
orchard 260->255, village flat 227; prims -24/-2/-10/flat.
PaletteFlora/MeadowBlooms recentred origin->zone centre +
zone-rect custom_aabb: drew only near origin (no instances
there), never in-zone (x110-290 past range); world positions
unchanged, core spots flat, flora now actually shows in-zone.
Ceilings roots/orchard Lite tightened to actuals; village/
fogwood Lite + village desktop re-baselined to verified
actuals. Rejected: tight patch custom_aabb (roots +2/+2636,
range judged from AABB near edge), scatter patch split
12x12.5m (flat everywhere; empty-AABB patches not frustum-
culled). Smokes label 28/0+29/0 Lite, sprite 30/0+31/0,
visual_beauty PASS both. 2.5D unchanged. Next QA: desktop
joined-cell prim diet (village 377623 vs 350k) or census
frustum model fix (empty-AABB MultiMesh overcounted).

## Assets claim 2026-12-21 (ember/foundry-interiors-b13-20261221)
Next interior slice queued by amber/dewdrift b11 (#662) and
driftglass/moonweave b12 (#668): remaining 7-tier pair
netmender + reedwatch_house, 6 keeper-trade props each (12
props), following b12 pattern. Files: new
tools/build_netmender_reedwatch_interiors_b13.py,
art/models/netmender_reedwatch_interiors_b13/,
scripts/netmender_reedwatch_b13_interior_props.gd, one hook
line in scripts/interiors.gd, placement smoke/rooms shot,
kit doc, ledger. Placement/QA/story/MP lanes untouched.
netmender_reedwatch_interiors_b13 built AND placed in-room
(Ember assets 2026-12-21): 12 lean props (avg 22.6KB/435
tris, max 31.3KB/650), 6 keeper-trade props each in
netmender (cloud-catch sorting trays, chorling nap
hammock, still-deciding throw-back chute, float/sinker
cabinet, knot practice board, straw-hat peg rail) and
reedwatch_house (fourth bell cradle, runner path board,
runner gear stand, shallows splash basin, reed-rattle
listener, traveller home board); both 7-tier. Inner
flanks + narrow side-gap frames, smoke-asserted clear.
docs/NETMENDER_REEDWATCH_INTERIORS_B13_KIT.md. Placement
smoke 474/0 (incl. interiors hook source-lock), selftest
662/0/0 SCRIPT ERROR, Inside 83/83, holders bake into room
surface via room-props join (#654) so no net new draws,
none outdoors. Ledger: kit GLBs 1157->1169, total
1767->1779, smoke files 677->678, kit avg maxima
39090->38921B / 772->769 tris. Next interior slice:
remaining 7-tier pair smithy + throne.

## Retro 2026-12-21 16:46 MST (main 6fcefa54 #675, since #661)
Metrics: 14 merges/2h (#662-#675 incl. retro #665); duplicates
0; blocked 0; timeout 1 (ren08 900s, #671); flakes 0 named
(ren10 pre-existing fails unowned -> known-red QA); smoke
floor 666->678 (=actual, lane-tightened); kit 1133->1169 avg
maxima 39434B/779->38921B/769, total 1743->1779; server
514->524/0/2skip; journal 1354->1363; Multi ~80 held basis
#664/#670 merged-not-live; board held Overall ~88 basis #596.
Lessons -> checklist 21-23 above: ceilings measured after
merging latest main (#657 pre-rebase ceilings -> phantom
drift #667, upward re-baseline #673); authored scatter must
assert in-zone visibility (PaletteFlora/MeadowBlooms invisible
until #673); timeout/pre-existing fails get owner+expiry
(ren08/ren10 #671). Parallel ledger recompute worked (#662
ledger written after b12 #668, final 1157; b13 #675 ->1169).
Next: Perf/QA recount (Lite caps since basis) or Story
recount (1363); MP live-verify/schemas 012-015/two-browser
owed; ren08/ren10 recheck (QA).

## QA claim 2026-12-21 (ember/qa-village-prim-diet-20261221)
Queued by QA Lite draw-drift #673 result: desktop joined-cell
prim diet (village 377623 vs 350k budget) or census frustum
model fix (empty-AABB MultiMesh overcounted). Profile first,
paired --shot A/B at village (+orchard/roots/fogwood guard
spots), cut invisible prims without draw-ceiling breach,
tighten ceilings to actual, never raise. Files: static_batch/
scenery/world_stream as profile dictates, draw/qa smokes,
ledger if ceilings move, coordination. Assets b13/story w66/
placement b20/MP player-menu claims untouched. 2.5D unchanged.
QA result: village prim diet landed via marker prim bombs, not
joined cells. Census gained shadow-caster prim attribution +
empty-AABB MultiMesh flag + custom_aabb-aware frustum test
(get_aabb ignores custom_aabb, probe-verified; headless RS keeps
no instance buffer). Top casters were default-segment
primitives: player ground ring TorusMesh 64x32=4096 prims
shadow-on, story-marker lamp SphereMesh 64x32=4224 shadow-on.
Diet: rings 24x6, spheres 12x6, cylinders 12-16 seg, glow
markers shadow-off (game.gd player/target rings, story/sky
markers, heritage cylinders; combat ring/marker/orb transient).
world_stream desktop patches stamp exact local custom_aabb +
range 58 from AABB near edge (58+spread emulated that from
origin; paired A/B identical draws/prims all 4 spots, census
empty-AABB 30 patches/90092 prims -> VillageTufts only
20800). Runtime --shot desktop: village 288/377621 ->
288/369719 (-7902), orchard 367/250871 -> 366/242967,
roots 318/281234 -> 316/263802, fogwood 295/122840 ->
293/106032; screenshot mean-abs-diff 0.79-1.96 (animation
noise), 2.5D unchanged. Prim ceilings tightened to actuals
(village 369719, orchard 242967, roots 263802, fogwood
106032). Draw ceilings orchard/roots/fogwood were already
breached at HEAD de4c6451 by waves since #673 (367/318/295 vs
365/312/289); this slice improved all three, ceilings not
raised. Smokes draw_call_cull 456/0, opt_visibility 1392/0,
qa_lite_environment 13/0 + 15/0 Lite (new prim-bomb lock: no
torus/sphere >1024 prims in built tree). Next QA: VillageTufts
z-band split + custom_aabb (20800 prims, last empty-AABB;
draw headroom village 288/289) or joined-cell member diet
(village still 369719 vs 350k budget).

## Assets claim 2026-12-21 (ember/foundry-interiors-b14-20261221)
Next interior slice queued by netmender/reedwatch b13
(#675): remaining 7-tier pair smithy + throne, 6
keeper-trade props each (12 props), following b13 pattern.
Files: new tools/build_smithy_throne_interiors_b14.py,
art/models/smithy_throne_interiors_b14/,
scripts/smithy_throne_b14_interior_props.gd, one hook
line in scripts/interiors.gd, placement smoke/rooms shot,
kit doc, ledger. Story w66/placement b20/QA prim-diet/MP
lanes untouched.
smithy_throne_interiors_b14 built AND placed in-room
(Ember assets 2026-12-21): 12 lean props (avg 21.9KB/417
tris, max 38.3KB/620), 6 keeper-trade props each in
smithy (tuning fork bench, quench trough with lilies,
hammer/tong rack, bell pattern board, apron/glove rail,
order tag board) and throne (petition scroll table,
decree seal press, regional gift table, year bead
counter, regent cloak rail, audience request board);
both 7-tier, exhausting that tier. Inner flanks + narrow
side-gap frames, smoke-asserted clear.
docs/SMITHY_THRONE_INTERIORS_B14_KIT.md. Placement
smoke 492/0 (incl. interiors hook source-lock), selftest
662/0/0 SCRIPT ERROR, Inside 83/83, holders bake into
room surface via room-props join (#654) so no net new
draws, none outdoors. Ledger: kit GLBs 1169->1181, total
1779->1791, smoke files 678->679, kit avg maxima
38921->38748B / 769->765 tris. Next interior slice:
re-audit for next thinnest tier pair (7-tier exhausted).
## Story claim 2026-12-21 (ember/story-wave66-opensky44-hinterland22-20261221)
Wave 66: open-sky forty-fourth asks (+2 plains / +3 windgrass
home-side offsets, 387->396, none repeats forty-third door,
targets once) + hinterland twenty-second asks (189->198,
third visits to fourteenth-ask doors, chain-gated on each
giver's twenty-first from wave 64), journal/chain
1363->1381. Files: scripts/ch5_open_sky_neighbours.gd,
scripts/hinterland_residents.gd, scripts/journal_waymarks.gd,
scripts/tests.gd, chain/journal/prior-wave smokes, new
wave66 smoke. Assets/QA/MP/placement untouched; no other
story claim open.
Story wave 66 result: open-sky forty-fourth 387->396
(+2 plains / +3 windgrass, none repeats forty-third
door, targets once) + hinterland twenty-second
189->198 (third visits to fourteenth-ask doors,
chain-gated on each giver's twenty-first from wave 64),
journal/chain 1363->1381. Coin ceiling consciously
raised in-PR: errand issuance +7,389 (open-sky
532-540 = 4,824; hinterland 281-289 = 2,565) ->
376,868 incl. start. Smoke floor ratcheted to 679
(actual, after rebase onto #676). Smokes wave66
1788/0, chain 62622/0 errands=1381 residents=97,
journal 15253/0, regressions wave27/30/33-65 green,
selftest 662 PASS failures 0, 0 SCRIPT ERROR
(warm .godot from wave65 worktree; /tmp tmpfs full
moved lane to disk worktree, import-artifact deletions
caught and reverted pre-merge).
Next story slice: wave 67 open-sky forty-fifth
(+3 plains / +4 windgrass, 396->405) + core/keepers
twenty-second (Items quests 278->286, chain-gated on
each giver's twenty-first from wave 65),
journal/chain 1381->1390.
(village still 369719 vs 350k budget).

## Placement claim 2026-12-21 (ember/placement-cg-tie-free-join-20261221)
Perf slice (queued by vigil/fen join #671; placement b20
PLAN2 Cloudgrove five in flight on thin_room files, untouched):
cg_tie (4 prims) + cg_free (12 prims) in cloudgrove._story are
grouped+invisible range-0/shadow-on, excluded from streamed
join. Join in place under named holders (vigil precedent),
apply() group toggle preserved, 58+6 cull, shadow off,
draws -13 when an ending shows. Files: scripts/cloudgrove.gd,
streamed_join/pseries locks as needed, new cg join smoke,
shot, ledger if smoke floor moves, coordination. Assets b14
smithy/throne, story w66, MP player-menu, placement b20
untouched. 2.5D unchanged.
Placement result: cg_tie/cg_free in-place join landed.
CgTie 4 prims -> 1 mesh, CgFree 12 prims -> 2 meshes under
named holders (group member apply() toggles), 58+6 range,
shadow off, tris preserved 192/288, JOIN_EXCLUDE belt-and-
braces; tether 14.0->13.9 m (AABB diag 14.006 vetoed the
join cap; ends buried/free either way). Census cloudgrove
meshes 834->821, range-0 109->93, ceilings tightened
measured+5 [826,98]. Runtime --sky draws tie 317/free 318
(chosen ending only: tie -3, free -10; census -13 is not
runtime). Lite: free meshes diag >40 stay 58+6 (2 draws,
landmark preserved), tie clamps 42+6. Smokes cg_join 22/0,
streamed_join 62/0, pseries region+save PASS, selftest
662/0/0 SCRIPT ERROR, ratchet holds, smoke floor ->680 (=actual).
Known-red pre-existing: draw_call_census world_stream guard
needle stale since #678 (absent on main; QA owns). Inside
83/83, Placed 100%. Next placement: PLAN2 grouping after
b20 (remaining PLAN rooms) alternate interiors; perf queue
empty audited — next perf audit after b20.
each giver's twenty-first from wave 65),
journal/chain 1381->1390.

## Story claim 2026-12-21 (ember/story-wave67-opensky45-core22-20261221)
Wave 67: open-sky forty-fifth asks (+3 plains / +4 windgrass
home-side offsets, 396->405, none repeats forty-fourth door,
targets once) + core/keepers twenty-second asks (Items
quests 278->286, chain-gated on each giver's twenty-first
from wave 65), journal/chain 1381->1390. Files:
scripts/ch5_open_sky_neighbours.gd, scripts/core_keepers.gd
(or wave65 core file), scripts/journal_waymarks.gd,
scripts/tests.gd, chain/journal/prior-wave smokes, new
wave67 smoke. Assets/QA/MP/placement untouched; no other
story claim open.
(or wave65 core file), scripts/journal_waymarks.gd,
scripts/tests.gd, chain/journal/prior-wave smokes, new
wave67 smoke. Assets/QA/MP/placement untouched; no other
story claim open.
Story wave 67 result: open-sky forty-fifth 396->405
(+3 plains / +4 windgrass, none repeats forty-fourth
door, targets once) + core/keepers twenty-second
(Items quests 278->286, chain-gated on each giver's
twenty-first from wave 65), journal/chain 1381->1390.
Coin ceilings consciously raised in-PR: errand
issuance +4,905 (open-sky 541-549) -> 381,773 incl.
start; Items.QUESTS +3,120 -> 72,180. Smoke floor
ratcheted to 681 (actual after rebase onto #683). Smokes wave67 1130/0,
chain 63034/0 errands=1390 residents=97, journal
15352/0, regressions wave27/30/33-66 green, selftest
664 PASS failures 0, 0 SCRIPT ERROR.
Next story slice: wave 68 open-sky forty-sixth
(+1 plains / +1 windgrass, offsets wrap past own
door, 405->414) +
hinterland twenty-third (198->207, chain-gated on
each giver's twenty-second from wave 66),
journal/chain 1390->1408.

## QA claim 2026-12-21 (ember/qa-village-tufts-band-20261221)
Queued by QA village prim diet #678: VillageTufts z-band split +
custom_aabb (20800 prims, last empty-AABB MultiMesh; village draws
288/289 ceiling headroom) or joined-cell member diet (369719 vs
350k budget). Profile first at HEAD, paired --shot A/B village +
orchard/roots/fogwood guards, cut prims without draw-ceiling
breach, tighten ceilings to actual, never raise. Files:
scenery/world_stream/static_batch as profile dictates, draw/qa
smokes, ledger if ceilings move, coordination. Assets b14/story
w67/placement b20+cg-join/MP player-menu claims untouched.
2.5D unchanged.
QA result: VillageTufts split into three z bands (z<0 / 0..11 /
>11; 1414/527/659 instances), each recentred with exact
custom_aabb + plain 58 m range from AABB near edge (#678 patch
convention); world transforms/rng identical, census empty-AABB
MultiMesh 1/20800 -> 0. Runtime --shot at c5d50320 (#684)+slice:
village desktop unchanged 288/369719 (south band AABB is fully
below the bottom frustum plane at the spot, min corner +1.87,
yet runtime total identical -- cull margin/second pass, not
chased; no regression), orchard 366/242967 -> 366/233479
(-9488 = mid+south culled), roots 316/263802 -> 316/248274
(-15528 = north+mid culled), fogwood 293/106032 unchanged.
Lite: village 227/245249, orchard 254/63249, roots 242/72805,
fogwood 233/45319. Prim ceilings tightened to actuals
(orchard 233479, roots 248274, village_lite 245249,
orchard_lite 63249, roots_lite 72805, fogwood_lite 45319;
lite draws orchard 254, roots 242); desktop draw ceilings
orchard/roots/fogwood already breached at HEAD, not raised.
Smokes qa_lite_environment 24/0 + 26/0 Lite (band totals/
custom_aabb/range locked), draw_call_cull 456/0,
opt_visibility_cull 1392/0, selftest 664 PASS failures 0,
0 SCRIPT ERROR. Screenshot village mean-abs-diff 0.68
(animation noise), 2.5D unchanged. Next QA: joined-cell member
diet (village 369719 vs 350k budget) / village south-band
runtime cull anomaly / Perf-QA recount.



## Placement claim 2026-12-21 (ember/placement-thin-rooms-b20-20261221)
Thin-room batch 20, interiors alternate (queued by vigil/fen
join #671): PLAN2 second pass on Cloudgrove art-kit five
(cloudgrove_hanging_gardens/skyroot_archive/convocation/
forbidden_library/proving) +2 second-instance area props
each (10, no new bytes) via PLAN2 in
thin_room_interior_props.gd (PLAN2 36->41 rooms). PLAN pairs
hug south entry flanks, IN furnish north band + benches, so
PLAN2 takes free side-wall mid segments; spots/entry/camera
clear, props join into the room surface (#654) so no net
draw rise. Files: scripts/thin_room_interior_props.gd,
tools/thin_room_interior_placement_smoke.gd, rooms shot,
coordination. Assets b13 netmender/reedwatch, story wave66,
QA/MP untouched.
Thin-room batch 20 landed (Ember placement 2026-12-21,
recovery run): PLAN2 second pass on Cloudgrove art-kit five
(hanging_gardens/skyroot_archive/convocation/
forbidden_library/proving), +2 second-instance area props
each (10, no new bytes), PLAN2 36->41 rooms / 72->82 props.
Side-wall mid segments; skyroot east + both forbidden
props shifted north of PLAN slate/archive shelves. Props
join into room surface (#654), no net draw rise, spots/
entry/camera clear, Inside 83/83. Smoke thin_room 6386/0,
selftest 662/0/0 SCRIPT ERROR (known-red verified green
after rebase onto #684). Next placement: perf slice or
PLAN2 next grouping per queue.

## Placement claim 2026-12-21 (ember/placement-thin-rooms-b21-20261221)
Thin-room batch 21, interiors alternate (queued by b20 #686):
PLAN2 second pass on Lebellia civic six (lebellia_court/
exchangehall/foundry/conservatory/embassyhall/freighthall)
+2 second-instance area props each (12, no new bytes) via
PLAN2 in thin_room_interior_props.gd (PLAN2 41->47 rooms).
PLAN pairs hold north flanks, civic b2 SW/east, b3 south
entry flanks, so PLAN2 takes free side-wall segments;
spots/entry/camera clear, props join into the room surface
(#654) so no net draw rise. Files:
scripts/thin_room_interior_props.gd,
tools/thin_room_interior_placement_smoke.gd, rooms shot,
coordination. Assets b14 smithy/throne, story/QA/MP
untouched. 2.5D unchanged.
Thin-room batch 21 landed (Ember placement 2026-12-21):
PLAN2 second pass on Lebellia civic six (court/exchangehall/
foundry/conservatory/embassyhall/freighthall), +2
second-instance area props each (12, no new bytes), PLAN2
41->47 rooms / 82->94 props. Side-wall mid segments;
conservatory pair shifted south (z 0.75) clear of garden
furniture colliders, freight pair x+-5.25 clear of barrels.
Props join into room surface (#654), no net draw rise,
spots/entry/camera clear, Inside 83/83. Smoke thin_room
6804/0, selftest 664/0/0 SCRIPT ERROR. Next placement:
PLAN2 next grouping (Chimecross store/brewery/mill +
rootways, or bark nine) alternate perf slice.

## Retro 2026-12-21 18:46 MST (main 42283a66 #688, since #675)
13 merges/2h (incl. retro #676, 2 direct-to-main no-PR);
duplicates 0; blocked 0 new; flakes 0 named; red-on-main 1
(authoritative-server collision export #683->#687, cleared);
smoke floor 678->681 (=actual, lane-ratcheted); kit 1169
avg maxima 38921B/769 held, total 1779; PLAN2 36/72->47/94;
journal 1363->1390; village prims 369719 (over 350k);
desktop draw ceilings breached orchard/roots/fogwood =
known-red QA (snapshot); Multi ~80 held basis #670.
Checklist 25-27 added: same-PR collision-export regen,
direct-to-main counted each retro, coordination duplicate-
fragment check. Board held Overall ~88 basis #596.
Next: Perf/QA or Story recount (one per retro, both owed);
MP live-verify/schemas 012-015/two-browser; ren08/ren10.

## QA claim 2026-12-21 (ember/qa-joined-cell-diet-20261221)
Queued by QA #685: joined-cell member diet (village desktop
369719 prims vs 350k budget) + known-red draw_call_census
world_stream guard needle stale since #678 (QA owns).
Profile first at HEAD, paired --shot A/B village +
orchard/roots/fogwood guards, cut prims without draw-ceiling
breach, tighten ceilings to actual, never raise. Files:
scenery/world_stream/static_batch as profile dictates,
tools/draw_call_census.py, draw/qa smokes, ledger if
ceilings move, coordination. Assets b14/story w68/placement
b21/MP player-menu claims untouched. 2.5D unchanged.
QA result: prim-heavy landmark cells (>6000 prims) half-split
along longer member-spread axis in join_kit_landmarks
(+32 extra-cell cap/join, singleton halves absorb-excluded;
quadrant split rejected +4/+2 draws, 9000 threshold flat).
Runtime --shot paired at 42283a66: orchard 366/233479 ->
367/228245 (-5234 prims, +1 draw), roots 316/248274 ->
317/244735 (-3539, +1), fogwood 293/106032 flat, village
(--village = Cloudgrove view, not Chimecross spawn; census
gains --cgvillage spot) 288/369719 flat — Cloudgrove cells
join via cloudgrove_batch/region_stream, not landmark grid,
so village 350k budget still open there. Draw ceilings
orchard/roots pre-breached, not raised (+1 disclosed);
prim ceilings tightened to actuals. Screenshot diffs
orchard 1.05/roots 2.26/cgvillage 0.44 (animation noise),
2.5D unchanged. Known-red census needle repaired
(world_stream custom_aabb+58+margin needles, #678) +
duplicate enemy/town dict keys merged (3 dead guards
live again): census + selftest exit 0. Smoke
draw_call_cull 464/0 (split lock). Next QA: Cloudgrove
batch cell split for village prims / Perf-QA recount.

## Story claim 2026-12-21 (ember/story-wave68-opensky46-hinterland23-20261221)
Wave 68: open-sky forty-sixth asks (+1 plains / +1 windgrass
offsets, wrap past own door, 405->414, none repeats
forty-fifth door, targets once) + hinterland twenty-third
asks (198->207, chain-gated on each giver's twenty-second
from wave 66), journal/chain 1390->1408. Files:
scripts/ch5_open_sky_neighbours.gd,
scripts/hinterland_residents.gd, scripts/journal_waymarks.gd,
chain/journal/prior-wave smokes, new wave68 smoke.
Assets/QA/MP/placement untouched; no other story claim open.
Story wave 68 result: open-sky forty-sixth 405->414
(+1 plains / +1 windgrass wrapping past own door, none
repeats forty-fifth door, targets once) + hinterland
twenty-third (198->207, third visits to fifteenth-ask
doors, chain-gated on each giver's twenty-second from
wave 66), journal/chain 1390->1408. Coin ceiling
consciously raised in-PR: errand issuance +7,632
(open-sky 550-558 = 4,986; hinterland 290-298 = 2,646)
-> 389,405 incl. start. Smoke floor ratcheted to 683
(actual after rebase onto #690). Smokes wave68 1815/0, chain 63837/0
errands=1408 residents=97, journal 15550/0.
Next story slice: wave 69 open-sky forty-seventh
(+2 plains / +2 windgrass, 414->423) + core/keepers
twenty-third (Items quests 286->294, chain-gated on
each giver's twenty-second from wave 67),
journal/chain 1408->1417.

## Placement claim 2026-12-21 (ember/placement-thin-rooms-b22-20261221)
Thin-room batch 22, interiors alternate (queued by b21 #688):
PLAN2 second pass on Chimecross store/brewery/mill +
rootways bramble/sky/fen (6 rooms) +2 second-instance area
props each (12, no new bytes) via PLAN2 in
thin_room_interior_props.gd (PLAN2 47->53 rooms). Free
side-wall segments only; spots/entry/camera clear, props
join into the room surface (#654) so no net draw rise.
Files: scripts/thin_room_interior_props.gd,
tools/thin_room_interior_placement_smoke.gd, rooms shot,
coordination. Assets b14 smithy/throne, story wave68
(#691), QA/MP untouched. 2.5D unchanged.
Thin-room batch 22 landed (Ember placement 2026-12-21):
PLAN2 second pass on Chimecross store/brewery/mill +
bramble/sky/fen rootways, +2 second-instance area props
each (12, no new bytes), PLAN2 47->53 rooms / 94->106
props. Frog rooms saturated by b2/b3/wardrobe layers, so
slim gaps: store north trade scale + west ribbon rack,
brewery SW crocks + east-south rain gauge, mill west
sieve rack + centre-west hopper; rootways side-wall
pairs clear of root columns/exit signs. Props join into
room surface (#654), no net draw rise, spots/entry/
camera clear, Inside 83/83. Smoke thin_room 7118/0,
selftest 664/0/0 SCRIPT ERROR (re-verified pre-rebase
onto #691; rebase coordination-only). Next placement:
PLAN2 bark nine or perf slice alternate.

## Story claim 2026-12-21 (ember/story-wave69-opensky47-core23-20261221)
Wave 69: open-sky forty-seventh asks (+2 plains / +2
windgrass offsets, 414->423, none repeats forty-sixth
door, targets once) + core/keepers twenty-third asks
(Items quests 286->294, chain-gated on each giver's
twenty-second from wave 67), journal/chain 1408->1417.
Files: scripts/ch5_open_sky_neighbours.gd,
scripts/items.gd, scripts/tests.gd,
scripts/journal_waymarks.gd, chain/journal/prior-wave
smokes, new wave69 smoke. Assets/QA/MP/placement
untouched; no other story claim open.
Story wave 69 result: open-sky forty-seventh 414->423
(+2 plains / +2 windgrass, none repeats forty-sixth
door, targets once) + core/keepers twenty-third
(Items quests 286->294, chain-gated on each giver's
twenty-second from wave 67), journal/chain 1408->1417.
Coin ceilings consciously raised in-PR: errand issuance
+5,067 (open-sky 559-567) -> 394,472 incl. start;
Items.QUESTS +3,200 -> 75,380. Smoke floor ratcheted
to 684 (actual). Smokes wave69 1148/0, chain 64249/0
errands=1417 residents=97, journal 15649/0, regressions
wave27/30/33-68 all 0, selftest 666 PASS failures 0,
0 SCRIPT ERROR.
Next story slice: wave 70 open-sky forty-eighth
(+3 plains / +3 windgrass, 423->432) + hinterland
twenty-fourth (207->216, chain-gated on each giver's
twenty-third from wave 68), journal/chain 1417->1435.
## QA claim 2026-12-21 (ember/qa-cg-village-split-20261221)
Cloudgrove village prim split (queued by #692): village/
cgvillage view 288 draws / 369,719 prims vs 350k budget;
Cloudgrove cells join via cloudgrove_batch/region_stream,
not landmark grid. Apply prim-heavy cell half-split there
(or equivalent cull tightening), paired --shot census,
tighten ceilings to actuals, never raise. Files:
cloudgrove batch/region_stream/static_batch as profile
dictates, tools/draw_call_census.py, draw/qa smokes,
ledger if ceilings move, coordination. Assets/story/
placement/MP claims untouched. 2.5D unchanged.
QA result: profile first — census frustum prims 42,623 vs
runtime 369,719; probe attributed resident prims: CloudRim
one district MultiMesh 275,280 prims (4301 instances,
vis 260) drew whole on any frustum touch. New
StaticBatch.multimesh_cells: patches over MM_SPLIT_PRIMS
160,000 half-split by origin median (depth<=4), cells
recentred + exact custom_aabb + 58/spread cull, transforms
identical. CloudRim/IslandRoots/canopy flush route through
it (only rim splits today; threshold tuned: 80k split rim
quarters + lobe but cost +1 draw both modes, 160k halves
draw-flat). Paired --shot --village: draws 288->288,
prims 369,719->232,039 (under 350k budget); Lite draws
227->227, prims 245,249->160,049 (under 180k Lite budget).
Orchard guard 367/228,245 unchanged (#692 actuals).
Screenshot mean abs diff 0.51 (animation noise), 2.5D
unchanged. Ceilings tightened village prims 369719->
232039, lite 245249->160049; draw ceilings held.
Smoke draw_call_cull 492/0 (split lock), opt_visibility
1390/0, canopy 7/0, census holds. Perf/QA recount audit:
72/120 strict vs #580 denominator (64 + orchard/roots
prims + Lite measured closures, -4 ren08/ren10 known-red;
village prims was outside denominator, now closed; Lite
draws vs 200 budget still open). Next QA: canopy/roots
median split draw-offset, ren08/ren10 recheck.
## Story claim 2026-12-21 (ember/story-wave70-opensky48-hinterland24-20261221)
Wave 70: open-sky forty-eighth asks (+3 plains / +3
windgrass offsets, 423->432, none repeats forty-seventh
door, targets once) + hinterland twenty-fourth asks
(207->216, chain-gated on each giver's twenty-third
from wave 68), journal/chain 1417->1435.
Files: scripts/ch5_open_sky_neighbours.gd,
scripts/hinterland_residents.gd,
scripts/journal_waymarks.gd, chain/journal/prior-wave
smokes, new wave70 smoke. Assets/QA/MP/placement
untouched; no other story claim open.
Story wave 70 result: open-sky forty-eighth 423->432
(+3 plains / +3 windgrass, none repeats forty-seventh
door, targets once) + hinterland twenty-fourth
(207->216, chain-gated on each giver's twenty-third
from wave 68), journal/chain 1417->1435.
Coin ceiling consciously raised in-PR: errand issuance
+7,875 (open-sky 568-576 = 5,148; hinterland 299-307
= 2,727) -> 402,347 incl. start. Smoke floor ratcheted
to 685 (actual). Smokes wave70 1842/0, chain 65052/0
errands=1435 residents=97, journal 15847/0, regressions
wave27/30/33-69 all 0, selftest 666 PASS failures 0,
0 SCRIPT ERROR.
Next story slice: wave 71 open-sky forty-ninth
(+1 plains / +4 windgrass, 432->441) + core/keepers
twenty-fourth (Items quests 294->302, chain-gated on
each giver's twenty-third from wave 69), journal/chain
1435->1444.

## Placement claim 2026-12-21 (ember/placement-thin-rooms-b23-20261221)
Thin-room batch 23, interiors alternate (queued by b22 #693):
PLAN2 second pass on the bark nine (seedroot_burrow/
starweft_crypt/shellsong_grotto hubs, bramble_archive/
starweft_orrery/shellsong_cistern archives, wickbun_nest/
starpip_nest/inknewt_nest sanctuaries) +2 second-instance
area props each (18, no new bytes) via PLAN2 in
thin_room_interior_props.gd (PLAN2 53->62 rooms). PLAN pairs
hold south entry flanks, so hubs take north flanks between
ecology clusters, archives side-wall mids in the shelf gap,
sanctuaries west mid + slim east mid clear of trader crate/
mound; cache/gather/foes/traders/exits/entry clear, props
join into the room surface (#654) so no net draw rise.
Files: scripts/thin_room_interior_props.gd,
tools/thin_room_interior_placement_smoke.gd (bark fixed
points extended: side exits/trader/columns/shelves/mounds/
ecology), tools/thin_rooms_b23_shot.gd, coordination.
Assets/story/QA/MP untouched. 2.5D unchanged.
Thin-room batch 23 landed (Ember placement 2026-12-21):
PLAN2 second pass on the bark nine, +2 second-instance area
props each (18, no new bytes), PLAN2 53->62 rooms /
106->124 props. Hubs north flanks between ecology clusters,
archives side-wall mids in the shelf gap, sanctuaries west
mid + slim east mid clear of trader crate/mound. Props join
into room surface (#654), no net draw rise, spots/entry/
camera clear, Inside 83/83. Smoke thin_room 8003/0,
selftest 0 failures. Next placement: PLAN2 remaining 11
(cloudgrove academy/laboratory/scriptorium/eternal_palace/
royal_aerie/grandmaster, guild, lebellia_observatory/
posthouse, perch, zephyr) or perf slice alternate.

## Retro 2026-12-21 20:46 MST (main a7ee44c5 #697, since #688)
9 merges/2h (incl retro #689, 1 direct-to-main wave69);
duplicates 0; blocked 0 new; flakes 0 named; known-reds
cleared 2 (village prims #694, guidance #697); smoke floor
681->684 (=actual); PLAN2 47/94->53/106; journal 1390->1417;
Perf/QA recount 64->72/120 (#694), Overall ~88->~89;
Multi ~80 held (#690 merged-not-live). Checklist 28-30:
census!=runtime, known-red needs claim/expiry, tools-bin
gh before direct-to-main. Next: Story recount (journal
1417, last owed row); MP live-verify/schemas/two-browser;
ren08/ren10 recheck result; draw-ceiling known-red QA.

## QA claim 2026-12-21 (ember/qa-ren08-ren10-recheck-20261221)
ren08/ren10 known-red recheck (queued by #694, retro):
ren08_living_kingdom_smoke timed out 900s w/ siltvault
SCRIPT ERROR (#671, under lane contention); ren10 Lite
fails pre-existing unowned. Re-run both at HEAD isolated;
repair stale asserts / root-cause SCRIPT ERROR at source,
never weaken a live assert. Files: tools/ren08_*,
tools/ren10_*, touched scripts as profile dictates,
coordination, ledger if floors move. Placement #696 /
wave55 #698 untouched. 2.5D unchanged.
QA result: ren08/ren10 known-red CLEARED. Root causes, all
fixed at source: (1) Bracken/Cowrie talk routes stand on the
market/shell testimony stones and Talk outranked Read, so
testimonies were unreadable at the stone and the Fen chapter
never began (cascade to vault; unguarded dungeons.siltvault
access aborted _run before quit() = the 900s timeout).
Willowmere prompt/interact now nearest-wins. (2) Lite sheet
halving never worked: enemy sheets are VRAM-compressed
(compress/mode=4) and Image.resize fails on compressed
images ("Cannot resize" in every log); decompress first in
enemy sheet_of/deep/regional + hinterland chorling habitats,
sheet/frame caches mode-keyed. (3) Hinterland fen foes now
spawn with fen art where it exists. Smoke repairs: foe
total derived (5 chapter + 6 annex = 11), reachable grid
covers annex gathers (x32/72), node budget mode-aware
measured 483 Lite / 701 Full -> ceilings 520/740, hang
guards (blocker/marker/dict accesses count, never abort).
ren08 Lite+Full failures=0, ren10 Lite+Full failures=0
(art frames 360), ren05/talk/story/texture-budget/m15-lite/
vigil-fen-join green, selftest 0 failures / 0 SCRIPT ERROR.
Perf/QA 72 -> 76 (ren08/ren10 -4 known-red removed, #694
basis); Overall ~90. Next QA: orchard/roots/fogwood draw
ceilings breached (#688, never raise), canopy/roots split
draw-offset.

## Placement claim 2026-12-21 (ember/placement-thin-rooms-b24-20261221)
Thin-room batch 24, interiors alternate (queued by b23 #696):
PLAN2 second pass on the last 11 rooms without one
(lebellia_observatory/posthouse, perch, zephyr, guild,
cloudgrove academy/laboratory/scriptorium/eternal_palace/
royal_aerie/grandmaster) +2 second-instance area props each
(22, no new bytes) via PLAN2 in thin_room_interior_props.gd
(PLAN2 62->73 rooms, completing the second pass). Props join
into the room surface (#654) so no net draw rise; entry/
counter/rest/chest/inspect/gather spots, doors and camera
line clear. Files: scripts/thin_room_interior_props.gd,
tools/thin_room_interior_placement_smoke.gd,
tools/thin_rooms_b24_shot.gd, coordination.
Assets b14 (smithy/throne) / story / QA / MP untouched.
2.5D unchanged.
Thin-room batch 24 landed (Ember placement 2026-12-21):
PLAN2 second pass on the last 11 rooms, +2 second-instance
area props each (22, no new bytes), PLAN2 62->73 rooms /
124->146 props — second pass COMPLETE (every PLAN room now
has PLAN+PLAN2 pairs; Inside 83/83). North inner flanks/
gaps for observatory/posthouse/zephyr/guild/laboratory,
perch SW cushion nest + north-gap glimmermoth perch (small
scale, saturated room), academy rolling ladder + ink quill
table, side walls for scriptorium/eternal_palace/
royal_aerie/grandmaster. Props join into the room surface
(#654), no net draw rise, spots/entry/camera clear.
Smoke thin_room 8657/0, selftest 666 PASS/0 failures/
0 SCRIPT ERROR. Next placement: perf slice alternate
(streamed-region kit-landmark join / Underroot prim join,
audit-ranked) or PLAN3/population audit.
## Story claim 2026-12-21 (ember/story-wave71-opensky49-core24-20261221)
Wave 71: open-sky forty-ninth asks (+1 plains / +4
windgrass offsets, 432->441, none repeats forty-eighth
door, targets once) + core/keepers twenty-fourth asks
(Items quests 294->302, chain-gated on each giver's
twenty-third from wave 69), journal/chain 1435->1444.
Files: scripts/ch5_open_sky_neighbours.gd,
scripts/items.gd, scripts/journal_waymarks.gd,
scripts/tests.gd if analogous, chain/journal/prior-wave
smokes, new wave71 smoke, quality ledger floor.
Assets/QA/MP/placement untouched; no other story claim
open. 2.5D unchanged, canon only, no mystery answered.
Story wave 71 result: open-sky forty-ninth 432->441
(+1 plains / +4 windgrass, none repeats forty-eighth
door, targets once) + core/keepers twenty-fourth
(Items quests 294->302, chain-gated on each giver's
twenty-third from wave 69), journal/chain 1435->1444.
Coin ceilings consciously raised in-PR: errand issuance
+5,229 (open-sky 577-585) -> 407,576 incl. start;
Items.QUESTS +3,280 -> 78,660. Smoke floor ratcheted
to 686 (actual). Smokes wave71 1166/0, chain 65464/0
errands=1444 residents=97, journal 15946/0, regressions
wave27/30/33-70 all 0, selftest 668 PASS failures 0,
0 SCRIPT ERROR.
Next story slice: wave 72 open-sky fiftieth
(+2 plains / +1 windgrass, 441->450) + hinterland
twenty-fifth (216->225, chain-gated on each giver's
twenty-fourth from wave 70), journal/chain
1444->1462.
## MP claim 2026-12-21 (ember/multiplayer-player-menu-report-20261221)
Player-menu report entry (queued by offline report-by-handle
#670 result): click/tap menu has Invite/Whisper/Inspect/Trade/
Commission but no Report; reporting needs typing /report Name
reason. Add Report... opening a reason picker (Spam/Harassment/
Abuse/Other + Back) in the same menu panel; picking a reason
sends the existing chat_report packet addressed by picked peer
id with handle riding along (offline fallback intact). Files:
scripts/world_chat_ui.gd, scripts/world_presence.gd,
tools/chat_dock_smoke.gd, coordination. Assets/story/placement/
QA untouched; no server change.
MP result: player-menu report entry landed. Click/tap menu gains
Report... opening an in-place reason picker (Spam/Harassment/
Abuse/Other + Back, same vocabulary as /report + server gate);
nothing sends until a reason is picked, Back/reopen reset to main
actions, menu clamp raised for the 7th button. Reason pick sends
the existing chat_report packet addressed by picked peer id
(duplicate-name safe) with handle riding along, so a target who
logs off mid-menu still hits the offline-report fallback; invalid
reason strings from the UI layer are dropped client-side, server
gate unchanged. No server change. Chat dock smoke 53/0 (14 new
checks), server report suites 28/0, selftest 662/0/0 SCRIPT ERROR
(isolated HOME; shared-HOME run had 2 save/load fails from lane
contention). Multi ~81% merged-not-live (no deploy; Render Dec 18
build, schemas 012-015 + two-browser still owed). Next: two-browser
post-deploy; player-menu mute/ignore entries (same picker pattern).

## QA claim 2026-12-21 (ember/qa-draw-ceilings-20261221)
Orchard/roots/fogwood desktop draw ceilings breached
(queued by #702, retro #701; never raise): profile at HEAD
93ad76d8 with draw_spot_census + paired --shot, cut draws
at source (canopy/roots split draw-offset candidate),
tighten ceilings to actuals. Files: scenery/static_batch/
world_stream as profile dictates, tools/draw_* smokes,
ledger, coordination. Story w71 / wave57 frame-cost /
assets b14 untouched. 2.5D unchanged.
QA result: desktop draw ceilings CLEARED, never raised.
Static casters radial 24 m -> camera-trapezoid gate
(z -26..+10, half-width 16-0.41z), actor sprite shadow
24 -> 20 m, un-authored desktop sprites 58+6 -> 48+2.
Paired --shot at 93ad76d8: orchard 367/228245 ->
352/225751 (ceiling 365), roots 317/244735 -> 311/236737
(312), fogwood 293/106032 -> 284/99600 (289), village
288 -> 287/231967; ceilings tightened to actuals.
Screenshot diffs 0.88-2.09 mean-abs, animation noise.
Lite inert; Lite prim ceilings orchard 69185/63249 and
roots 78553/72805 already breached at HEAD (verified
identical without slice) = next QA, never raise.
Perf/QA 76 -> 80 (draw-ceiling known-red cleared).
Next QA: Lite prim diet orchard/roots; canopy/roots
split draw-offset.

## MP claim 2026-12-21 (ember/multiplayer-player-menu-mute-ignore-20261221)
Player-menu mute/ignore entries (queued by #707 result): click/tap
menu has Report... picker but mute/block still need typed /mute or
/block commands. Add Mute/Block (and Unmute/Unblock where client
state allows) entries sending the existing packets addressed by
picked peer id with handle riding along, mirroring #707. Files:
scripts/world_chat_ui.gd, scripts/world_presence.gd,
tools/chat_dock_smoke.gd, coordination; server only if audit shows
peer-id addressing missing. Assets/story/placement/QA untouched.
2.5D unchanged.
MP result: player-menu Mute / Block... safety picker landed
(queued by #707). One entry (mute and ignore write the same
durable row, so separate toggles would contradict): picker shows
Mute/Unmute from a new client cache (chat_mute_ack peer ids +
social_state mutes/blocks handles, social_get once at welcome —
never on menu open, 600ms cooldown), Block.../Unblock for account
play with in-place Confirm Block (mirrors friends-panel
double-press; block deletes friendship), guests get Mute only.
Mute path: ignore-by-handle in account play (durable, survives
target leaving), chat_mute by picked peer id for guests and
ambiguous duplicate names; block/unblock refuse ambiguous names
(handle-addressed server-side could hit the wrong account) and
point at /friends. social_notice now also lands in chat (menu
clicks happen there; panel was hidden). Also regenerated
cloudgrove_collision.json (1 line, stale since #694; MP did same
#687) clearing the server suite's only red. Chat dock smoke 71/0
(+18), server 523 pass / 1 pre-existing red -> green after regen
(2 skip), selftest 668 PASS / 0 failures / 0 SCRIPT ERROR.
Client-only otherwise; no server packet change. Multi ~81%
merged-not-live (no deploy; Render Dec 18 build, schemas 012-015
+ two-browser still owed). Next: two-browser post-deploy;
server target_id for social block/ignore (duplicate-name exactness).

## Retro claim 2026-12-21 22:46 MST (ember/retro-20261221-2246)
Audit window #700-#710 since retro #701 (10 merges incl.
#700 squash add86321 subject missing PR#): duplicates 0,
direct-to-main 0, blocked 0, flakes 1 shared-HOME (#707,
isolated clean). Files: coordination snapshot/checklist only;
smoke floor already 687=actual, no ledger change. Open claims
b14/wave72/capital-roots/MP target_id/QA Lite-diet untouched.
Retro result: snapshot refreshed to #710 c816fefd; PLAN2
73/73 complete (#703), ren08/ren10 cleared (#702), desktop
draw ceilings cleared never raised (#708), journal 1444
(#705), Multi ~81 basis #709. Board canonical Overall ~91
(Assets 102/Placed 100/Story ~72 prov/Inside 100/Perf-QA 80);
unbased lane board 94/113/86/89/92 retired, not a regression.
Checklist:
31. % moves cite denominator delta in the coordination result
    (Perf 72->76 unrecorded before #708 76->80; lane board
    drifted to 94/113/86/89/92 vs snapshot basis). No basis =
    label unbased, never quote as board.
32. Clearing a ceiling: measure sibling ceilings same run
    (desktop draw cleared #708 while Lite prim orchard/roots
    already breached at HEAD). Breach found = snapshot
    known-red + owner + claim immediately, never raise.
33. Derived-export regen applies to district/scenery splits,
    not just joins (cloudgrove_collision stale since #694,
    cleared #709; also #687). Any static_batch/district/
    scenery change regens collision + authoritative check
    same PR and says so in the PR body.
Next retro: Story recount (last provisional row, journal
1444) or verify Lite prim diet + b14 landing; MP
live-verify/schemas 012-015/two-browser still owed.
## Placement claim 2026-12-21 (ember/placement-capital-roots-join-20261221)
Perf alternate (queued by b24 #703; audit-ranked): join
CapitalLivingRoots in place — 94 range-0/shadow-off meshes
(78 FacadeVine tubes + 8 RootInlay + 8 HighRoot canopy,
5128 prims) into 3 single-surface meshes by material in
scripts/lebellia_landmarks.gd greenery(). Already range-0
city-wide, so no culling loss, pure draw saving (-91
desktop, ~-52 Lite); prims/positions/materials identical,
leaf MultiMesh batches untouched, meta counts kept on root.
Files: scripts/lebellia_landmarks.gd,
tools/capital_expansion_smoke.gd,
tools/heartroot_canopy_smoke.gd, new shot, coordination.
Assets b14 / story w72 / QA Lite-prim / MP untouched;
static_batch/scenery/world_stream/ledger untouched.
2.5D unchanged.
CapitalLivingRoots join landed (Ember placement 2026-12-21):
94 range-0/shadow-off meshes (78 FacadeVine + 8 RootInlay +
8 HighRoot canopy, 5128 prims) joined by material into 3
single-surface meshes (FacadeVines/RootInlays/HighRoots) in
lebellia_landmarks.greenery(); tube_mesh() split out, tube()
kept for crownland/outskirts/ring/outer-recipe callers.
Draws -91 desktop / ~-52 Lite whenever Lebellia streams, no
culling loss (already range-0 city-wide), prims/positions/
materials identical, leaf MultiMesh batches untouched, counts
on root meta. Heartroot smoke 26/0; capital_expansion 503
pass + 8 failures IDENTICAL on unmodified main (94 meshes,
geometry archive/embassy + resident read-only x6 = pre-existing
known-red, owner QA/capital), zero new; selftest 668 PASS /
0 failures / 0 SCRIPT ERROR. Next placement: interiors
alternate (PLAN3/population audit) or hinterland district
range-62 join (fen 72/cloudgrove 36, streamed-gated);
shader-material kit-prop join (1514 meshes) is the big one
but touches static_batch/region_stream — coordinate with QA.
## MP claim 2026-12-21 (ember/multiplayer-social-target-id-20261221)
Server target_id for social block/ignore (queued by #709 result):
social_action block/unblock/mute/unmute accept an online peer
target_id resolved server-side to that exact account; handle stays
the offline/friends-panel path, and a supplied-but-unresolvable
target_id refuses instead of falling back to a possibly-duplicate
handle. Client picker sends target_id so ambiguous duplicate names
no longer refuse block. Files: world_social_controller.js,
world_social_repository.js, new server test, world_presence.gd,
chat_dock_smoke, coordination. Assets/story/placement/QA untouched.
2.5D unchanged.
MP result: social target_id landed (queued by #709). social_action
block/unblock/mute/unmute accept the picked online peer's target_id;
controller resolves the exact account server-side (duplicate display
names cannot redirect), supplied-but-stale/self/guest target_id
refuses generically with no handle fallback, client-supplied
target_account is stripped (controller-only), repository revalidates
the account. Handle stays the offline/friends-panel path. Picker now
sends target_id for block/unblock (ambiguous names no longer refuse
when a live peer is picked) and account mute. New
world_social_target_id.test.js (3 tests). Server 527 pass / 0 fail /
2 skip, chat dock smoke 73/0, selftest 668 PASS / 0 failures /
0 SCRIPT ERROR. Multi ~81% merged-not-live (no deploy; Render Dec 18
build, schemas 012-015 + two-browser still owed). Next: two-browser
post-deploy; friend_request/meet target_id exactness audit.
## Story claim 2026-12-21 (ember/story-wave72-opensky50-hinterland25-20261221)
Wave 72: open-sky fiftieth asks (+2 plains / +1
windgrass offsets, 441->450, none repeats forty-ninth
door, targets once) + hinterland twenty-fifth asks
(216->225, chain-gated on each giver's twenty-fourth
from wave 70), journal/chain 1444->1462.
Files: scripts/ch5_open_sky_neighbours.gd,
scripts/hinterland_residents.gd,
scripts/journal_waymarks.gd, chain/journal/prior-wave
smokes, new wave72 smoke, quality ledger floor.
Assets/QA/MP/placement untouched; no other story claim
open. 2.5D unchanged, canon only, no mystery answered.
Story wave 72 result: open-sky fiftieth 441->450
(+2 plains / +1 windgrass, none repeats forty-ninth
door, targets once) + hinterland twenty-fifth
(216->225, third visits to seventeenth-ask doors,
chain-gated on each giver's twenty-fourth from wave
70), journal/chain 1444->1462.
Coin ceiling consciously raised in-PR: errand issuance
+8,118 (open-sky 586-594 = 5,310; hinterland
308-316 = 2,808) -> 415,694 incl. start. Smoke floor
ratcheted to 688 (actual). Smokes wave72 1869/0,
chain 66267/0 errands=1462 residents=97, journal
16144/0, regressions wave27/33-71 all 0, selftest
701 PASS failures 0, 0 SCRIPT ERROR.
Next story slice: wave 73 open-sky fifty-first
(+3 plains / +2 windgrass, 450->459) + core/keepers
twenty-fifth (Items quests 302->310, chain-gated on
each giver's twenty-fourth from wave 71),
journal/chain 1462->1479.

## QA claim 2026-12-21 (ember/qa-lite-prim-diet-20261221)
Lite prim ceilings breached at HEAD (queued by #708,
never raise): orchard Lite 69185 vs 63249, roots Lite
78553 vs 72805. Profile Lite orchard/roots at HEAD
277ed343 (census + paired --shot --lite), cut prims at
source in Lite path only, tighten ceilings to actuals.
Files: scenery/static_batch/world_stream/main _lite_clamp
as profile dictates, tools/draw_* smokes, ledger,
coordination. Wave59 #710 (enemy/frame_cost) untouched.
2.5D unchanged.
QA result: Lite prim ceilings CLEARED, never raised.
Root cause: #692 prim-heavy half-split shrinks subcell
join_spread, so _lite_clamp 42-spread cap lets far
subcells draw past the whole cell's range (+5.9k/+5.7k
= the breach). Lite skips the split in
join_kit_landmarks (desktop keeps it, frustum-exact);
flora Lite keep 35% -> 30% (both flora paths) for the
remaining ~300. Paired Lite --shot basis c816fefd,
re-verified identical on 9660e6b7: orchard 265/69521
-> 264/62137 (ceil 63249 -> 62137), roots 250/78773
-> 249/71118 (72805 -> 71118), fogwood 237/45407 ->
237/44496 (45319 -> 44496), village 227/160049
unchanged. Backdrop intact in shots; 2.5D unchanged.
Lite DRAW ceilings still breached 264/254, 249/242,
237/233 (nameplate-era drift, +9/+6/+4 since lite-draw
drift entry) = known-red, QA owns next slice.
Smokes draw_call_cull 495/0 (Lite no-split lock),
qa_lite 24/0 + 26/0 lite, census/ratchet hold.
Perf/QA 80 held (prim known-red cleared, draw
known-red remains). Next QA: Lite draw diet.

## Placement claim 2026-12-21 (ember/placement-thin-rooms-b25-20261221)
Thin-room batch 25, interiors alternate (queued by capital
roots #713): PLAN3 third pass opens on the six thinnest
rooms (bark caverns, 4 GLBs each, audit-ranked) —
seedroot_burrow/starweft_crypt/shellsong_grotto south
corners, bramble_archive/wickbun_nest/starpip_nest north
flanks, +2 second-instance area props each (12, no new
bytes) via new PLAN3 in thin_room_interior_props.gd
(PLAN3 0->6 rooms). Props join into the room surface
(#654), no net draw rise; entry/rest/inspect/chest/
gather spots, cache, foes, exits and camera line clear.
Files: scripts/thin_room_interior_props.gd,
tools/thin_room_interior_placement_smoke.gd,
tools/thin_rooms_b25_shot.gd, coordination.
Assets b14 (smithy/throne) / story / QA / MP untouched.
2.5D unchanged.
Thin-room batch 25 landed (Ember placement 2026-12-21):
PLAN3 third pass opens on the six thinnest rooms (bark
caverns, 4 GLBs each; audit-ranked) +2 second-instance
area props each (12, no new bytes), PLAN3 6 rooms/12
props, Inside 83/83. South corners seedroot/starweft
crypt/shellsong grotto, north flanks bramble archive/
wickbun/starpip; props join into the room surface, no
net draw rise, spots/cache/foes/exits/camera clear.
Smoke also locks bark side exits + trader point.
Smoke thin_room 9309/0, selftest 701 PASS/0 failures/
0 SCRIPT ERROR. Next placement: perf alternate
(hinterland district range-62 join) or PLAN3 bark
remainder (starweft_orrery/shellsong_cistern/
inknewt_nest) + rootways.

## MP claim 2026-12-21 (ember/multiplayer-social-invite-target-id-20261221)
Social invite exact addressing (queued by target_id result):
extend target_id from block/mute to friend_request, guild_invite
and friend_meet — picked online peer resolved server-side to the
exact account, supplied-but-stale target_id refuses with no handle
fallback, client target_account stripped. Player menu gains
Add Friend sending target_id. Handle stays the typed/offline path;
all anti-grief filters (block, decline rests, meet filter) stay.
Files: world_social_controller.js, world_social_repository.js,
world_social_target_id.test.js, world_chat_ui.gd,
world_presence.gd, chat_dock_smoke, coordination.
Assets/story/placement/QA untouched. 2.5D unchanged.
MP result: social invite target_id landed (queued by target_id
result). friend_request, guild_invite and friend_meet accept the
picked online peer's target_id, resolved server-side to the exact
account; stale/self/guest target_id refuses generically with no
handle fallback, client target_account stripped, repository
revalidates. canMeetAccount shares accepted-friend/presence/block
gates; meet accept + travel redeem now check the known account
pair exactly instead of by display name. Player menu gains
Add Friend + Guild Invite (account play only) sending target_id; handle stays
the typed/friends-panel path; block/decline-rest/meet filters
unchanged. Server 529 pass / 0 fail / 2 skip (+2 tests), chat
dock smoke 79/0, selftest 701 PASS / 0 failures / 0 SCRIPT ERROR.
Multi ~82% merged-not-live (no deploy; Render Dec 18 build,
schemas 012-015 + two-browser still owed). Next: two-browser
post-deploy; mail_send target exactness audit.

## QA claim 2026-12-21 (ember/qa-lite-draw-diet-20261221)
Lite draw ceilings breached at HEAD (queued by #716,
never raise): orchard Lite 264 vs 254, roots 249 vs
242, fogwood 237 vs 233. Profile Lite spots at HEAD
f163c1ee (census + paired --shot --lite), cut draws
at source in Lite path only, tighten ceilings to
actuals. Files: scenery/static_batch/world_stream/
main _lite_clamp as profile dictates, tools/draw_*
smokes, ledger, coordination. Assets b14 / story /
placement / MP untouched. 2.5D unchanged.
QA result: Lite DRAW ceilings CLEARED, never raised.
Lite-only package: label/sprite Lite cap 32+4 -> 28+4
(effective 32 m covers max zoom-out corner, #715),
absorb re-enabled on Lite, flora/drift Lite patches
24x25 -> 48x25 with flora keep 30% -> 24% paying
prims, shadow-on cluster radius Lite 10 -> 14 m,
_lite_clamp unjoined cap 48 -> 46. Rejected by A/B:
landmark cell 16 -> 24 m (draws flat, prims +12k),
flora patch depth 25 -> 50 (no draw gain). Paired
Lite --shot basis f163c1ee (exact #716 numbers
reproduced; --resolution + BELLROOT_QA_SAVE_ROOT are
load-bearing for determinism): orchard 264/62137 ->
254/59582, roots 249/71118 -> 242/68141, fogwood
237/44496 -> 229/43416, village 227/160049 flat;
ceilings tightened to actuals, smoke floor 688 ->
689 (=actual). Backdrop intact in A/B shots, desktop
inert, 2.5D unchanged. Smokes draw_call_cull 495/0,
label3d 28/0 + 29/0 lite, sprite 30/0 + 31/0 lite,
qa_lite 24/0 + 26/0 lite, ratchet holds. Perf/QA 80
held (known-red cleared, no denominator delta
claimed). Next QA: capital_expansion smoke repair
(audit: all 8 failures stale expectations — resident
read-only x6 first-talk testimony flag since #374;
geometry archive/embassy x2 joined away since #615,
stamp piece_count meta), then Lite draws vs 200.

## Placement claim 2026-12-22 (ember/placement-thin-rooms-b26-20261222)
Thin-room batch 26, interiors alternate (queued by b25 #717):
PLAN3 extends to bark remainder + rootways — starweft_orrery/
shellsong_cistern/inknewt_nest north flanks, bramble/sky/fen
rootways south corners, +2 second-instance area props each
(12, no new bytes) in thin_room_interior_props.gd (PLAN3
6->12 rooms, 12->24 props). Props join into the room surface
(#654), no net draw rise; entry/rest/inspect/chest/gather
spots, root exits, cache, foes, trader and camera line clear
(audit cross-checked). Files: scripts/thin_room_interior_props.gd,
tools/thin_room_interior_placement_smoke.gd,
tools/thin_rooms_b26_shot.gd, coordination. Assets b15 /
story / QA / MP untouched. 2.5D unchanged.
Thin-room batch 26 landed (Ember placement 2026-12-22):
PLAN3 bark remainder + rootways +12 second-instance area
props (no new bytes), PLAN3 12 rooms/24 props, Inside 83/83.
Orrery wind-vane bench + camp log, cistern tablet shelf +
moonreed loom, inknewt quiet nook + travel cushion (north
flanks); rootway south corners petal planters/root candle,
spoolfin perch/coppercoil pack, journey ribbon/highwater
post. Props join into room surface, no net draw rise,
spots/exits/cache/foes/trader/camera clear. Smoke thin_room
9739/0, selftest 0 failures. Next placement: perf alternate
(hinterland district range-62 join, fen 72/cloudgrove 36,
streamed-gated) or PLAN3 next tier.
## Assets claim 2026-12-22 (ember/foundry-interiors-b15-20261222)
Foundry b15: silverwind_herbarium (7 PLAN GLBs, last
of 7-tier; b14 note wrongly said exhausted) + kitefen
(8 PLAN GLBs, 8-tier), both Cloudgrove owl rooms.
12 NEW lean props, 6 keeper-trade props each,
area-specific. Files: tools/build_silverwind_kitefen_
interiors_b15.py, art/models/silverwind_kitefen_
interiors_b15/ (12 GLBs+MANIFEST), scripts/
silverwind_kitefen_b15_interior_props.gd, one hook
line in scripts/interiors.gd after b14 hook, tools/
silverwind_kitefen_b15_placement_smoke.gd, tools/
silverwind_kitefen_b15_rooms_shot.gd, docs/
SILVERWIND_KITEFEN_INTERIORS_B15_KIT.md, ledger
(automated counts only), coordination. QA PR #720
files untouched: label_cull/main/scenery/sprite_cull/
static_batch/ledger — ledger overlap: only automated
counts (+12/+12/+1 smoke), rebase carefully. MP wave
62 (#719) / story / placement untouched. Blank labels
only, weather fixed, no weather bells, 2.5D dressing.
Assets b15 result: 12 props built+placed, 6 each in
silverwind_herbarium (basket pulley rail, seed-drift
sorting tray, wind-seed capture net, grafting wax
bench, rain-mist mister stand, specimen tag drying
rack; inner flanks +-2.7,-1.9/+-2.7,1.7, side gaps
-5.3,-1.15/5.3,1.3 between greenhouse beds) and
kitefen (spar bending jig, bridle tension board, tail
ribbon sorting rail, sail patch mending frame,
wind-current sketch easel blank, spool winder bench;
inner flanks +-2.45,-1.9/+-2.7,1.7, side gaps
+-5.3,-1.6). Avg 23.1KB/439 tris, max 39.0KB/804 tris.
Placement smoke 510/0, selftest 701 PASS/0 failures/
0 SCRIPT ERROR. Ledger kit 1181->1193, total
1791->1803, smoke 690->692 (incl. #719), avg maxima
38748->38591B/765->762 tris. Next: 8-tier remainder
lebellia_hearth/lodge_marsh/hinterland six/
willowmere six.

## QA claim 2026-12-22 (ember/qa-capital-expansion-smoke-20261222)
capital_expansion smoke repair (queued by #720 audit:
8 failures, all stale expectations — resident read-only
x6 first-talk testimony flag since #374; geometry
archive/embassy x2 joined away since #615, stamp
piece_count meta). Repair smoke expectations to current
intended behavior, prove each stale (not a live bug),
no gameplay change unless a failure is real. Files:
tools/capital_expansion_smoke.gd, coordination, ledger
floor only if actual moves. Assets b16 / story w73 /
placement / MP untouched. 2.5D unchanged.
QA result: capital_expansion known-red CLEARED,
smoke-only, no gameplay change. Reproduced 503/8 at
308246c4, repaired to 511/0, selftest 701 PASS/0
failures/0 SCRIPT ERROR. Resident x6: first talk
records oral history (#374) — assertion now exact
delta, testimonies += voice_for(id:k), nothing else
moves (citizen read-only x3 untouched as control).
Geometry archive/embassy x2: authored pieces join
away into kit-landmark cells (#615); descendant count
was unjoined remainder. TRAP avoided: stamping
piece_count meta on holder/pieces would block join
descent (static_batch meta-empty eligibility) and
regress #615 draws — instead isolated authored probe
A.roof() per landmark building, >=3 pieces (authored
min 6). Perf/QA 80 held (known-red cleared, no
denominator delta claimed; recount owed retro).
Next QA: Lite draws vs 200; capital_compact profile
variant of this smoke (vine/leaf counts profile-
dependent, audit-flagged).
## Retro claim/result 2026-12-22 00:46 MST (ember/retro-20261222-0046)
Audit window #711-#723 since retro #712 (13 merges incl.
2 no-PR landings, see checklist 34). Duplicates 0; blocked
0; flakes 0 named; known-reds cleared 2 (Lite prim #716,
Lite draw #720, ceilings never raised, tightened to
actuals); new known-red 1 (capital_expansion 8 failures,
pre-existing #713, QA repair queued #720, cleared #725
mid-retro). Smoke floor
692->693=actual (#721 shop_sell_stack_smoke unratcheted).
Kit 1169->1193 avg maxima 38921B/769->38591B/762, total
1779->1803 (b14+b15). PLAN3 12/24 (#717/#723). Journal
1444->1462 (wave72 #714). Selftest 701/0. Board held
Overall ~91 (102/100/72prov/100/80), Multi ~81->~82 basis
#718 merged-not-live. Files: coordination snapshot/
checklist + ledger smoke floor only.
Checklist:
34. No-PR landings bypass audit: MP target_id 9660e6b7
    landed direct, assets b14 piggybacked into #722 via
    merge commits (no own PR/title mention). A claim
    branch lands via its own PR, or the host PR title/body
    names it; retro counts no-PR landings every window
    (extends rules 26/30).
35. Smoke-floor lag recurred (#721 added smoke, floor
    stayed 692 vs actual 693; also #593/#608/#632). Any PR
    adding a *_smoke.gd bumps smoke_file_count_min to
    actual in the same PR — studio waves included.
36. Known-red queue validated: Lite prim+draw cleared
    in-window once claimed with owner (#716/#720,
    checklist 29/32); Perf/QA held 80 with no denominator
    claim — clearing a red is not a % move (checklist 31).
Next retro: Story recount (last provisional row, journal
1462) or capital_expansion repair verify; MP live-verify/
schemas 012-015/two-browser still owed.
## MP claim 2026-12-22 (ember/multiplayer-cross-instance-mute-20261222)
Cross-instance chat_mute parity (audit): world chat is server-wide
but chat_mute resolves target instance-locally (world_social
findPeer over peers; presence persistence lookup likewise), so a
world-chat offender on another map/instance is unmutable via
/mute — report/whisper already resolve server-wide. Fix both
lookups to the shared everyone map + same-account guard; guest
session mute works, offline stays invalid_target (/ignore handle
path unchanged). Files: multiplayer/server/world_social.js,
world_presence.js, test/world_chat_global.test.js, coordination.
Assets/story/placement/QA untouched. 2.5D unchanged.
MP result: cross-instance chat_mute landed. chat_mute target now
resolves server-wide (world_social findPeer over everyone +
canReceive, mirroring report/whisper) and presence persistence
lookup likewise, so /mute of a world-chat offender on another
map/instance session-mutes, persists account-keyed (schema 012)
and syncs the ignore list; same-account second session refused
invalid_target like self; guest target session-only; offline
stays invalid_target (/ignore handle path unchanged). Tests:
world_chat_global +2 (cross-instance mute/filter/unmute, guest +
self/same-account/unknown), server suite 531 pass/0 fail/2 skip,
selftest 702/0. Next MP: dungeon-locked party members still
collect overworld shared payouts at gate coords (audit #2:
awardDefeat/exploration sharing lack locked check) or whisper
home-phase parity (needs design call).
1791->1803, smoke 690->692 (incl. #719), avg maxima
38748->38591B/765->762 tris. Next: 8-tier remainder
lebellia_hearth/lodge_marsh/hinterland six/
willowmere six.

## Assets claim 2026-12-22 (ember/foundry-interiors-b16-20261222)
Foundry b16: lebellia_hearth (Hearthroot Inn, Lebellia
rat/owl civic, 8 PLAN GLBs) + lodge_marsh (Reedmarsh
Lodge, marsh lodge, 8 PLAN GLBs), 8-tier remainder
queued by b15 #722. 12 NEW lean props, 6 keeper-trade
props each, area-specific (inn guestbook/hearth comfort
vs reedkeeper marsh trade). Files: tools/build_hearth_
marsh_interiors_b16.py, art/models/hearth_marsh_
interiors_b16/ (12 GLBs+MANIFEST), scripts/hearth_
marsh_b16_interior_props.gd, one hook line in scripts/
interiors.gd after b15 hook, tools/hearth_marsh_b16_
placement_smoke.gd, tools/hearth_marsh_b16_rooms_
shot.gd, docs/HEARTH_MARSH_INTERIORS_B16_KIT.md,
ledger (automated counts only), coordination. Wave 63
PR #721 / story / placement / QA / MP untouched. Blank
labels only, weather fixed, no weather bells, 2.5D
dressing, streamed with room, no new lights.
Assets b16 result: 12 props built+placed, 6 each in
lebellia_hearth (lantern ladder stand, soup tureen
warmer, boot warming rail, cider barrel cradle, mending
basket stand, room key board cabinet blank tags one
room let; inner flanks -2.7,-1.5/2.7,-1.9/-2.7,1.7, SE
pocket 2.7,2.6, west gap -5.3,1.75, north gap
-0.7,-3.85) and lodge_marsh (plank float gauge blank
marks, stew spice bench, footbridge brace rack with
bark bundles, rain barrel dipper, cattail candle stand,
tide chart easel blank; inner flanks +-2.7,-1.9/
-2.7,1.7, SE pocket 2.55,2.55, east gap 5.3,1.35,
north gap 1.7,-3.9). Audit correction: lodge_marsh had
10 PLAN GLBs, not 8 as b15 doc said. Avg 23.8KB/472
tris, max 35.6KB/728 tris. Placement smoke 582/0,
selftest 701 PASS/0 failures/0 SCRIPT ERROR. Ledger
kit 1193->1205, total 1803->1815, smoke 692->694 (incl. #721), avg
maxima 38591->38444B/762->759 tris. Next: hinterland
six (willowmere six is Hermes lane per AGENTS.md).

## Story claim 2026-12-22 (ember/story-wave73-opensky51-core25-20261222)
Wave 73: open-sky fifty-first asks (+3 plains / +2
windgrass offsets, 450->459, none repeats fiftieth
door, targets once) + core/keepers twenty-fifth asks
(Items quests 302->310, chain-gated on each giver's
twenty-fourth from wave 71), journal/chain 1462->1479.
Files: scripts/ch5_open_sky_neighbours.gd,
scripts/items.gd, scripts/journal_waymarks.gd,
scripts/tests.gd if analogous, chain/journal/prior-wave
smokes, new wave73 smoke, quality ledger floor.
Assets/QA/MP/placement untouched; no other story claim
open. 2.5D unchanged, canon only, no mystery answered.
Story wave 73 result: open-sky fifty-first 450->459
(+3 plains / +2 windgrass, none repeats fiftieth
door, targets once) + core/keepers twenty-fifth
(Items quests 302->310, chain-gated on each giver's
twenty-fourth from wave 71), journal/chain
1462->1471 (queued 1479 corrected: core asks live
in Items.QUESTS outside the journal ledger, as in
waves 67/69/71; 17 new asks total).
Coin ceilings consciously raised in-PR: errand
issuance +5,391 (open-sky 595-603) -> 421,085 incl.
start; Items.QUESTS +3,360 -> 82,020. Smoke floor
ratcheted to actual. Smokes wave73 1184/0, chain
66679/0 errands=1471 residents=97, journal
16243/0, regressions wave27/30/33-72 all 0,
selftest 704 PASS failures 0, 0 SCRIPT ERROR
(post-rebase onto #721/#722/#723; key gates
re-verified, quality ratchet holds, smoke 694).
Next story slice: wave 74 open-sky fifty-second
(+1 plains wrapping past own door / +3 windgrass,
459->468) + hinterland twenty-sixth (225->234,
third visits to eighteenth-ask doors, chain-gated
on each giver's twenty-fifth from wave 72),
journal/chain 1471->1489.

## Placement claim 2026-12-22 (ember/placement-hinterland-district-join-20261222)
Perf alternate (queued by b26 #723): join hinterland
district cluster primitives in districts() — fen 72 /
cloudgrove 36 / chimecross 54 range-62 (Lite 40)
shadow-off meshes, the unjoined remainder while sibling
builders (architecture/waystations/gardens) already join
at the same range. StaticBatch.join_kit_landmarks per
patch, named_scenic, exact range/margin preserved;
heritage centrepiece + label untouched semantics,
prims/positions/materials identical, streamed-gated
with the region. Files: scripts/hinterland_scenery.gd,
tools/hinterlands_smoke.gd (join lock + budget tighten),
shot tool, coordination. Assets b17 (bramble/clover) /
story / QA / MP untouched; willowmere_fen.gd untouched
(Hermes lane). 2.5D unchanged.
Placement result: hinterland district join landed.
Cluster primitives join per patch via join_kit_landmarks
(named_scenic, exact 62/40 range, margin 0 — margin 6
would silently join nothing): desktop direct meshes
fen 72->15, cloudgrove 36->20, chimecross 54->24;
Lite 36->10 / 18->10 / 27->18. Prims identical
(1152/2168/3196 desktop), positions/materials baked,
heritage centrepiece (meta holder) + label untouched,
streamed with region. Smoke hinterlands 3453 passed
with join lock (mesh caps, range/margin/shadow exact,
heritage/label kept); 5 "east island approach" failures
identical on unmodified main (3126/5) = pre-existing
known-red, QA/cloudgrove-walkable owns. Heritage smoke
152/0, selftest 0 failures / 0 SCRIPT ERROR. Next
placement: interiors alternate PLAN3 next tier, or
shader-material kit-prop join (1514 meshes, touches
static_batch/region_stream — coordinate with QA).
## Assets claim 2026-12-22 (ember/foundry-interiors-b17-20261222)
Foundry b17: bramble_cabin (Bramblebrook Keeper's Cabin,
Alder woodland keeper, 8 PLAN GLBs) + clover_pavilion
(Cloverbell Seed Pavilion, Pippa seed gardener, 8 PLAN
GLBs), first two of the hinterland six 8-tier queue
queued by b16 #724 (audit: each of the six holds 2+2
bespoke + thin PLAN 2 + PLAN2 2 = 8; willowmere six is
Hermes lane per AGENTS.md, untouched). 12 NEW lean
props, 6 keeper-trade props each, area-specific (fallen
branches/wickthread/promise vs thirteenth season/seed
vault/shade frame). Files: tools/build_bramble_clover_
interiors_b17.py, art/models/bramble_clover_interiors_
b17/ (12 GLBs+MANIFEST), scripts/bramble_clover_b17_
interior_props.gd, one hook line in scripts/interiors.gd
after b16 hook, tools/bramble_clover_b17_placement_
smoke.gd, tools/bramble_clover_b17_rooms_shot.gd, docs/
BRAMBLE_CLOVER_INTERIORS_B17_KIT.md, ledger (automated
counts only), coordination. Story wave73 PR #729 /
placement / QA / MP untouched. Blank labels only,
weather fixed, no weather bells, 2.5D dressing, streamed
with room, no new lights.
Assets b17 result: 12 props built+placed, 6 each in
bramble_cabin (fallen branch rack, wickthread spool
bench, seed pouch cabinet blank tags one pouch out,
keeper cloak stand, acorn lantern stand, promise scroll
shelf; inner flanks -2.7,-1.9/2.7,-2.4/-2.7,1.7, west
gap -5.3,-1.35, east gap 5.3,1.6, north gap 0.35,-3.9)
and clover_pavilion (thirteenth season calendar blank
centre, seed vault drawers blank labels, clover
pollinator perch, watering can stand, bark label drying
rack, seedling shade frame; inner flanks +-2.7,-1.9/
-2.7,1.7, SE pocket 2.1,1.55, east gap 5.3,1.3, north
gap 0,-3.9). Avg 23.6KB/436 tris, max 32.8KB/612 tris.
Placement smoke 552/0, selftest 704 PASS/0 failures/
0 SCRIPT ERROR. Ledger kit 1205->1217, total
1815->1827, smoke 695->696 (incl. #729), avg maxima
38444->38298B/759->756 tris. Next: hinterland four
(oldroot_shrine/moonreed_hut/shellsong_vault/
tideglass_lodge; willowmere six is Hermes lane).
## MP claim 2026-12-22 (ember/multiplayer-dungeon-locked-payout-20261222)
Dungeon-locked (and home-phase) party members still collect
overworld shared payouts: their frozen x/z sits at the gate/entry
coords, so awardDefeat party sharing (and sibling proximity
payouts) pays them without participating — audit #2 from #728.
Fix: snapshot a blocked flag (dungeon-locked or homePhase) into
proximity payout eligibility; blocked peers neither anchor nor
receive shared overworld rewards. Files:
multiplayer/server/world_progression.js + sibling payout paths
per audit, tests, coordination. Wave 65 PR #730
(world_presence.gd/chat_dock_smoke) untouched. 2.5D unchanged.
MP result: blocked-peer payout gate landed. New
blockedFromOverworld(peer) (homePhase or
peer.inst.dungeons.locked(peer)) snapshotted into awardDefeat
(anchor + shared recipients), awardBellActivation and
awardExploration (discoverer + party share), so a party member
frozen at dungeon-gate/home-entry coords inside the 22u share
radius no longer leeches shared EXP/loot (audit: sentinel farm
every 25s respawn while earning dungeon rewards; Chimecross
gate is within 22u of sentinel/bell/mobs/landmarks). Living
active() now also excludes homePhase (mob/regional/gather);
Colossus bridge gains present() for fight/earn/refresh/handle
while recorded-claim reconcile stays location-independent.
awardLiving deliberately ungated (Fen vault pays locked peers).
Tests: new world_blocked_payout 7/7, server suite 538 pass/
0 fail/2 skip, selftest 704/0/0 SCRIPT ERROR. Multi ~82%
held merged-not-live (anti-leech fix, no % move; Render Dec 18
build, schemas 012-015 + two-browser still owed). Next MP:
whisper home-phase parity (needs design call) or live-verify
post-[deploy].

## QA claim 2026-12-22 (ember/qa-east-island-approach-20261222)
Known-red from placement #731: hinterlands_smoke 5x "east
island approach" failures on unmodified main, QA-owned.
Slice: reproduce, root-cause (cloudgrove_shape carving vs
Larkglass->east-wilds touching rects), fix at source, lock
in hinterlands_smoke. Files: scripts/cloudgrove_shape.gd
and/or tools/hinterlands_smoke.gd, coordination. Assets
b17 / story wave74 / MP dungeon-locked untouched. 2.5D
unchanged; no ceiling raised, no assert weakened without
geometry evidence.
QA east-island result: root cause was cloudgrove_shape
bay/corner carving treating the Larkglass east seam
(x=137, touching east-wilds rect x=138) as exposed coast:
5 carved cells (137,-10/-8/-7/4/5) punched holes in the
walkable join. Fix at source: seam cells (neighbour owned
by a different ISLES/WILDS rect) never carve, both carve
sites; _zone rail marking unchanged. Hinterlands smoke
3453/5 -> 3478/0 incl. new general seam lock (25 checks,
every ISLES cell touching another area rect walkable).
cloudgrove_expansion PASS, celestial 131/0, cg_tie_free
22/0, selftest 0 failures/0 SCRIPT ERROR. Known-red
cleared, no assert weakened, no ceiling raised. Next QA:
capital_compact profile variant (#725 queue) or Lite
draws vs 200 (#720 queue).
## Story claim 2026-12-22 (ember/story-wave74-opensky52-hinterland26-20261222)
Wave 74: open-sky fifty-second asks (+1 plains wrapping
past own door / +3 windgrass, 459->468, none repeats
fifty-first door, targets once) + hinterland twenty-sixth
asks (225->234, third visits to eighteenth-ask doors,
chain-gated on each giver's twenty-fifth from wave 72),
journal/chain 1471->1489. Files:
scripts/ch5_open_sky_neighbours.gd,
scripts/hinterland_residents.gd,
scripts/journal_waymarks.gd, chain/journal/prior-wave
smokes, new wave74 smoke, quality ledger floor.
Assets/QA/MP/placement untouched; no other story claim
open. 2.5D unchanged, canon only, no mystery answered.
Story wave 74 result: open-sky fifty-second 459->468
(+1 plains wrapping past own door / +3 windgrass, none
repeats fifty-first door, targets once) + hinterland
twenty-sixth (225->234, third visits to eighteenth-ask
doors, chain-gated on each giver's twenty-fifth from
wave 72), journal/chain 1471->1489 (18 new asks).
Coin ceiling consciously raised in-PR (chain header):
errand issuance +8,361 (open-sky 604-612=5,472;
hinterland 317-325=2,889) -> 429,446 incl. start;
one-time asks, materials consumed, no repeatable
faucet. Smoke floor ratcheted to actual. Smokes
wave74 1896/0, chain 67482/0 errands=1489
residents=97, journal 16441/0, regressions
wave27/30/33-73 all 0, selftest 704 PASS failures 0,
0 SCRIPT ERROR. Caveats: prior-wave current-total
assertions updated legitimately (journal 1471->1489,
open-sky rows 459->468, hinterland rows 225->234);
wave73 again-talk now opens the fifty-second, wave72
hinterland exactly-once now checks twenty-sixth
offered. No deploy tag.
Next story slice: wave 75 open-sky fifty-third
(+2 plains / +4 windgrass, 468->477) + core/keepers
twenty-sixth (Items quests 310->318, chain-gated on
each giver's twenty-fifth from wave 73),
journal/chain 1489->1498.

## QA claim 2026-12-22 (ember/qa-capital-compact-20261222)
capital_compact profile variant of capital_expansion
smoke (queued #725: vine/leaf counts profile-dependent).
Run smoke under --lite --qa-mobile-capital, repair
profile-dependent expectations to exact compact values
(derive from layout, no weakening), prove desktop/Lite
unchanged. Files: tools/capital_expansion_smoke.gd,
coordination, ledger floor only if actual moves.
Assets b18 / story w75 / placement b27 / MP untouched.
2.5D unchanged, no ceiling raised.
QA result: capital_compact variant CLEARED, smoke-only,
no gameplay change. Reproduced 509/2 under
--lite --qa-mobile-capital at 4c2f405b (vine/leaf
expectations branched only on Lite; compact skips even
buildings -> vine 20/leaf 60 vs Lite 39/117). Smoke now
derives profile-exact counts from layout (full 78/468,
Lite 39/117, compact 20/60), locks compact=>Lite and
viewport scale 1.0/0.7/0.55 so a wrong-profile run
cannot pass, prints compact=. Matrix all 513/0
(511+2 new checks), 0 SCRIPT ERROR; selftest 704/0.
Perf/QA 80 held (known-red cleared, no denominator
delta). Next QA: Lite draws vs 200 budget (orchard
254/roots 242/fogwood 229/village 227 at #720,
re-measure at HEAD, census first).
## Assets claim 2026-12-22 (ember/foundry-interiors-b18-20261222)
Foundry b18: oldroot_shrine (Oldroot Wayside Shrine,
Burdock wayside keeper, 8 PLAN GLBs) + moonreed_hut
(Moonreed Reedweaver's Hut, Nerin reedweaver, 8 PLAN
GLBs), next two of the hinterland four queued by b17
#732 (shellsong_vault/tideglass_lodge after; willowmere
six is Hermes lane per AGENTS.md, untouched). 12 NEW
lean props, 6 keeper-trade props each, area-specific
(twin-root bell/departure-reunion tokens/mist bowls vs
tide-door sample/two-dates weaving/moonreed ties).
Files: tools/build_oldroot_moonreed_interiors_b18.py,
art/models/oldroot_moonreed_interiors_b18/ (12 GLBs+
MANIFEST), scripts/oldroot_moonreed_b18_interior_
props.gd, one hook line in scripts/interiors.gd after
b17 hook, tools/oldroot_moonreed_b18_placement_
smoke.gd, tools/oldroot_moonreed_b18_rooms_shot.gd,
docs/OLDROOT_MOONREED_INTERIORS_B18_KIT.md, ledger
(automated counts only), coordination. Wave66 PR #736
/ placement / QA / MP untouched. Blank labels only,
weather fixed, no weather bells, 2.5D dressing,
streamed with room, no new lights.
Assets b18 result: 12 props built+placed, 6 each in
oldroot_shrine (twin-root bell arch, departure/reunion
token board one taken, mist offering bowls, pilgrim
staff rack, pebblebeak nest shelf, wayside ledger
stand two blank accounts; inner flanks -2.7,-1.9/
2.7,-1.75/-2.7,1.7, west gap -5.3,0.2, east gap
5.35,1.55, north gap 1.75,-3.9) and moonreed_hut
(tide-door sample frame mark kept high, two-dates
weaving bench, wickthread dye crocks, moonreed tie
bundle stand, siltwhisk reed perch, crescent reed
screen; inner flanks +-2.45,-1.9/-2.7,1.7, SE pocket
2.1,1.55, west gap -5.3,-2.2, north gap 0,-3.9).
Avg 20.6KB/396 tris, max 28.3KB/536 tris. Placement
smoke 558/0, selftest 704 PASS/0 failures/
0 SCRIPT ERROR. Ledger kit 1217->1229, total
1827->1839, smoke 697->698, avg maxima
38298->38125B/756->752 tris. Next: hinterland two
(shellsong_vault/tideglass_lodge; willowmere six is
Hermes lane).

## Retro claim/result 2026-12-22 02:46 MST (ember/retro-20261222-0246)
Audit window #724-#737 since retro #727 (13 lane merges,
0 duplicates, 0 closed-unmerged, 0 direct-to-main, 0
blocked/timeout, 0 flakes named). Known-reds cleared 2
(capital_expansion #725, east-island seam #734, neither
ceiling raised nor assert weakened). Smoke floor
693->698=actual, lanes self-ratcheted same-PR all window
(checklist 35 worked). Kit 1193->1229 avg maxima
38591B/762->38125B/752, total 1803->1839 (b16-b18).
Journal 1462->1489 (wave73/74). Server 529->538/0/2skip
(#728/#733). Selftest 704/0. Board held Overall ~91
(102/100/72prov/100/80), Multi ~82 held basis #733
merged-not-live. Files: coordination snapshot/checklist
only; ledger already =actual, no ratchet change needed.
Checklist:
37. Coordination splice fragments: keep-both tail merges
    orphaned a b15 ledger fragment after MP #728 entry
    (lesson 27/66 recurred). After resolving coordination,
    read the junction lines around your insertion and grep
    your header count==1; no orphan fragments either side.
38. Presence, not just coords, gates payouts: dungeon-
    locked/home-phase peers froze at gate coords inside
    22u and leeched shared EXP/loot (#728 audit -> #733).
    Every proximity payout checks anchor + recipient +
    presence state; audit sibling paths same PR.
39. Audit-next-item queues clear fast: #728 audit #2 ->
    #733, #731 known-red -> #734, #720 queue -> #725, all
    same/next window once owner named in discovering PR.
    Keep naming owner + next slice in every result entry.
40. Wave PRs without coordination entries are audit-blind:
    #726/#730/#736 merged with no claim/result entry (3/13),
    so flakes/blocked/next-slice are invisible to retro.
    Every merged PR leaves a coordination entry or a PR
    body with tests + next slice; retro counts missing.
41. Core-wave journal arithmetic: wave73 queued journal
    1479, corrected 1471 — core/keepers asks live in
    Items.QUESTS outside journal ledger (waves 67/69/71/73).
    Core wave journal delta = open-sky asks only; state
    Items delta separately in claim.
Next retro: Story recount (last provisional row, journal
1489); MP live-verify/schemas 012-015/two-browser owed;
QA Lite draws vs 200.
## MP claim 2026-12-22 (ember/multiplayer-dungeon-presence-20261222)
Dungeon-locked peers are overworld ghosts: frozen gate coords stay
in AOI/presence (home-phase peers are hidden, dungeon peers are
not), so passersby see them, they receive overworld join/move
traffic mid-run, and nearby chat/emote/inspect/duel-challenge reach
them by frozen distance. Fix: presentInOverworld predicate in
syncAOI/occupants + hide on dungeon enter + re-sync on exit +
duel/nearby/emote/inspect defense-in-depth. Files:
multiplayer/server/world_presence.js, world_dungeons.js,
world_social.js, world_duel.js, new test, coordination.
Assets/story/placement/QA untouched. 2.5D unchanged.
MP result: dungeon-locked presence hide landed. presentInOverworld
(activeWorld + not dungeon-locked) gates occupants/syncAOI/move/batch
traffic; hideForDungeon clears visible sets both ways on enter
(membership kept), dungeons onExit re-syncs AOI on leave/expire/
complete so stationary returnees reappear. Defense-in-depth via
inOverworld predicate: nearby chat + emote audience/target, inspect
(non-party), duel challenge/accept. Party/world/whisper unchanged.
Tests: new world_dungeon_presence socket test 1/1 (hide both ways,
welcome excludes locked, nearby blocked/party reaches, inspect+duel
refused, exit restores); server suite 536 pass/3 fail/2 skip where
all 3 fails are ERR_SQLITE_ERROR disk-full from /tmp at 100% (another
lane worktree) — that file rerun with workspace TMPDIR 5/5, so
539/0/2 effective; selftest 704 PASS failures 0 (SCRIPT ERRORs in
fresh-worktree run are stale-import mesh_of artifacts, JS-only diff).
Multi ~82% held merged-not-live (anti-ghost fix, no % move; Render
Dec 18 build, schemas 012-015 + two-browser still owed). Next MP:
whisper home-phase parity (needs design call) or live-verify
post-[deploy].

## Assets claim 2026-12-22 (ember/foundry-interiors-b19-20261222)
Foundry b19: shellsong_vault (Shellsong Shellhouse,
Tallow shell archivist, 8 PLAN GLBs) + tideglass_lodge
(Tideglass Stilt Retreat, Mallow marsh host, 8 PLAN
GLBs), last two of the hinterland four queued by b18
#737 (willowmere six is Hermes lane per AGENTS.md,
untouched). 12 NEW lean props, 6 keeper-trade props
each, area-specific (journey-not-years tablet sorting/
same-crossing pair/amber listening vs both-sides guest
ledger/stilt tide staff/passage drawing). Inner-flank
pattern only, leaving placement b27 wall/north/south
gaps free in the same rooms. Files:
tools/build_shellsong_tideglass_interiors_b19.py,
art/models/shellsong_tideglass_interiors_b19/ (12 GLBs+
MANIFEST), scripts/shellsong_tideglass_b19_interior_
props.gd, one hook line in scripts/interiors.gd after
b18 hook, tools/shellsong_tideglass_b19_placement_
smoke.gd, tools/shellsong_tideglass_b19_rooms_shot.gd,
docs/SHELLSONG_TIDEGLASS_INTERIORS_B19_KIT.md, ledger
(automated counts only), coordination. Placement b27 /
story / QA / MP untouched. Blank labels only, weather
fixed, no weather bells, 2.5D dressing, streamed with
room, no new lights.
Assets b19 result: 12 props built+placed, 6 each in
shellsong_vault (journey tablet sorter rows not years,
same-crossing pair neither corrected, amber listening
stand, undated tablet cradle empty tag hook,
thimblecrab ink desk, flood-line reed gauge second
line beneath; inner columns x -2.7 z -1.9/-0.1/1.7,
x 2.7 z -1.75/0.1, SE pocket 2.1,1.55) and
tideglass_lodge (both-sides guest ledger desk, passage
drawing bench, mist tea trolley, stilt tide staff
rack, guest slipper bench, mooring lantern stand;
inner flanks -2.45,-1.9 / 2.7,-2.6 / -2.7,1.7 /
-2.7,-0.1 / 3.3,-0.1, SE pocket 2.1,1.55). Inner-flank
only; placement b27 wall/north/south gaps left free.
Avg 18.7KB/352 tris. Placement smoke 558/0, selftest
705 PASS/0 failures/0 SCRIPT ERROR. Ledger kit
1229->1241, total 1839->1851, smoke 698->700, avg
maxima 38125->37937B/752->749 tris. Hinterland four
complete. Next: audit next thinnest tier beyond
willowmere six (Hermes lane) / population audit.

## Placement claim 2026-12-22 (ember/placement-thin-rooms-b27-20261222)
Thin-room batch 27, interiors alternate (queued by #731):
PLAN3 next tier = thinnest remaining rooms by PLAN-dict
count — hinterland four (oldroot_shrine/moonreed_hut/
shellsong_vault/tideglass_lodge, 8) + reeve/sunleaf_tailor
(9), +2 second-instance area props each (12, no new bytes)
in thin_room_interior_props.gd (PLAN3 12->18 rooms,
24->36 props). Wall/north/south gaps only, leaving assets
inner-flank pattern free for its hinterland-four queue.
Props join into room surface, no net draw rise; entry/
rest/inspect/chest/gather, resident, grate, camera clear.
Files: scripts/thin_room_interior_props.gd, tools/
thin_room_interior_placement_smoke.gd, tools/
thin_rooms_b27_shot.gd, coordination. Assets/story/QA/MP
untouched; willowmere six Hermes lane. 2.5D unchanged.
Placement b27 result: PLAN3 12->18 rooms, 24->36 props
(+12 second-instance, no new bytes, joined into room
surface, no net draw rise): oldroot candle stand +
song stones (south flank), moonreed mat rack (west
-0.95) + rain cape stand, shellsong listening shells
+ drawing easel, tideglass ribbon rack + hammock
frame, reeve mail sacks + feather post box, sunleaf
scarf carousel + boot display. Audit vs assets b18
(#737)/b19 (#743) moved 2 coords off b18 west-wall
props (song stones, mat rack); smoke fixed-prop
check caught a third candidate. Smoke thin_room
10125/0, selftest 705 PASS/0 failures/0 SCRIPT
ERROR, shot thin_rooms_b27_shot. Inside 83/83 held.
Next placement: perf slice (C04.7/C04.8) alternate,
then PLAN3 next tier.

## MP claim 2026-12-22 (ember/multiplayer-home-phase-parity-20261222)
Home-phase parity for spatial surfaces (queued by #728/#740):
home-inside peers are hidden from presence, who, world chat and
inspect, but nearby chat, emote audience/target and duel
challenge/accept still reach them at frozen cottage-door coords.
Fix: exclude homePhase from nearby/emote/duel like dungeon-locked
(#740); party/whisper private lines unchanged. Files:
multiplayer/server/world_social.js, world_duel.js (or presence
predicate), new/extended test, coordination. Assets/story/
placement/QA untouched. 2.5D unchanged.
MP result: home-phase parity landed. Audit: whisper was the lone
channel delivering into the cottage (world/guild skip homePhase,
party drops on hideForHome) where the recipient cannot reply, mute
or report -- now whisper refuses generically (whisper_unavailable,
no cooldown spent, mail is the async route home); dungeon-locked
whisper pinned unchanged. Spatial defense-in-depth for the async
"entering" window at door coords: nearby/emote audience+target and
duel challenge/accept/tick exclude homePhase, presence inOverworld
predicate now includes homePhase. Tests: new world_home_phase_parity
3/3, server suite 542 pass/0 fail/2 skip, selftest 708 PASS/0
failures/0 SCRIPT ERROR. Multi ~82% held merged-not-live (parity
fix, no % move; Render Dec 18 build, schemas 012-015 + two-browser
still owed). Next MP: showPresence whisper oracle design call
(silent-swallow vs friend exception) or live-verify post-[deploy].

## QA claim 2026-12-22 (ember/qa-lite-draws-200-20261222)
Lite draws vs 200 budget (queued #742: orchard 254 /
roots 242 / fogwood 229 / village 227 at #720,
re-measure at HEAD, census first). Profile Lite spots
at HEAD 0c7c247c, cut draws at source in Lite path
only toward 200, tighten ceilings to actuals, never
raise. Files: scenery/static_batch/world_stream/
main _lite_clamp as profile dictates, tools/draw_*
smokes, ledger, coordination. Wave69 PR #745
(game/hud/tests), story w75, assets, placement, MP
untouched. 2.5D unchanged.
QA result: Lite draws cut at HEAD 0c7c247c, ceilings
tightened to actuals, never raised. Baseline drifted
over #720 ceilings (orchard 256/roots 244/fogwood
231/village 230). Lite-only package: shadow cluster
14->20 m + absorb caps 22/6->28/10 (static_batch),
low-piece clamp (world top <=2 m, unjoined) 32 m in
main._lite_clamp, region_stream._apply_lite aligned
to main (46/low32/joined-spread; was flat 48).
Paired --shot --lite 1280x720: orchard 256->249
prims 59588->54464, roots 244->238 / 68147->67209,
fogwood 231->227 / 43422->43304, village (Cloudgrove)
230->213 / 159531->157219. Still over 200 budget
(gap 49/38/27/13). Rejected A/B: flat clamp 40
(-3 draws, backdrop eaten), prim grid 8->16 (flat).
Desktop inert proven: orchard desktop 366/226093
identical before/after (pre-existing drift over 352
ceiling, queued next QA). Backdrop intact in A/B
shots, 2.5D unchanged. Smokes draw_call_cull 500/0
(+5 locks), qa_lite 24/0 + 26/0 lite, ratchet +
draw census hold, smoke floor 700->703=actual.
Perf/QA 80 held (ceilings cleared, budget gap
remains, no denominator delta). Next QA: desktop
orchard draw drift 366 vs 352; Lite grove-patch
widen / canvas-HUD draw term toward 200.

## Placement claim 2026-12-22 (ember/placement-thin-rooms-b28-20261222)
Thin-room batch 28, interiors alternate (QA #749 took the
perf slice): PLAN3 next tier = Lebellia civic six at 10
PLAN-dict GLBs each (audit: 13 rooms at 10; civic six is
the b21 grouping), +2 second-instance area props each
(12, no new bytes) in thin_room_interior_props.gd
(PLAN3 18->24 rooms, 36->48 props). Inner north flanks
+-2.45,-1.9 only, clear of record stand, side furniture,
b2/b3/b5 pairs, thin PLAN/PLAN2 pairs, host, entry and
spots; props join into room surface, no net draw rise.
Files: scripts/thin_room_interior_props.gd, tools/
thin_room_interior_placement_smoke.gd, tools/
thin_rooms_b28_shot.gd, coordination. Assets/story/QA/MP
untouched; willowmere six Hermes lane. 2.5D unchanged.
Placement b28 result: PLAN3 18->24 rooms, 36->48 props
(+12 second-instance, no new bytes, joined into room
surface, no net draw rise): court petition desk + public
notice board, exchange toll desk + seed cabinet, foundry
shard cabinet + mist pump bench, conservatory herb press
+ seed journal desk, embassy feather ledger desk + route
board, freight rope spool rack + pigeonhole cabinet, all
inner north flanks +-2.45,-1.9. Smoke thin_room 10651/0,
selftest 721 PASS/0 failures/0 SCRIPT ERROR, shot
thin_rooms_b28_shot. Inside 83/83 held. Audit: 13 rooms
at 10 PLAN-dict GLBs, civic six done; next tier observatory/
posthouse + lodges five at 10, bellkeeper 11. Next
placement: perf alternate (bark_room_ecology join
28->10/room or lebellia_civic_interiors join, audit
2026-12-22), then PLAN3 observatory/posthouse/lodges.
## Assets claim 2026-12-22 (ember/foundry-interiors-b20-20261222)
Foundry b20: perch (The Perch Inn, Cirro innkeeper) +
zephyr (Zephyr Observatory, Aster sky cartographer),
Cloudgrove owl rooms with no b10-b19 6-prop kit yet
(willowmere six is Hermes lane, untouched; story
wave75 in flight, story files untouched). 12 NEW lean
props, 6 keeper-trade props each, area-specific
(floorboard bed roll/chorling eaves lamp/wing-drying
rail vs blank-year lamp/drift pin board/unrecorded-
wind jars), distinct from b1/b5/b6 + thin PLAN/PLAN2
+ code furniture. Inner-flank pattern only, leaving
wall/north/south gaps free for placement lane. Files:
tools/build_perch_zephyr_interiors_b20.py,
art/models/perch_zephyr_interiors_b20/ (12 GLBs+
MANIFEST), scripts/perch_zephyr_b20_interior_props.gd,
one hook line in scripts/interiors.gd after b19 hook,
tools/perch_zephyr_b20_placement_smoke.gd,
tools/perch_zephyr_b20_rooms_shot.gd,
docs/PERCH_ZEPHYR_INTERIORS_B20_KIT.md, ledger
(automated counts), coordination. Blank labels only,
weather fixed, no weather bells, 2.5D dressing,
streamed with room, no new lights.
Assets b20 result: 12 props built+placed, 6 each in
perch (floorboard bed roll stand pillow each,
chorling eaves lamp shelf blank bill tags, guest
feather register stand, wind-dried pantry shelf,
wayfinder map tube stand, wing-drying towel rail;
inner columns x -2.7 z -1.6/0.1/1.9, x 2.7
z -1.75/0.25, SE pocket 3.7,2.3) and zephyr
(blank-year lamp stand, drift route pin board,
unrecorded-wind jar shelf blank tags, star sighting
log stand, lens cloth drying rack, drift compass
calibration bench; inner x -2.7 z -1.6/0.1,
-2.4,1.35, east 2.7,0.1, north pocket 1.9,-2.0,
SE pocket 2.1,1.55). Inner-flank only; wall/north/
south gaps left free for placement lane. Avg
18.3KB/346 tris. Placement smoke 558/0, selftest
721 PASS/0 failures/0 SCRIPT ERROR. Ledger kit
1241->1253, total 1851->1863, smoke 703->704, avg
maxima 37937->37749B/749->745 tris. Next: audit
next thinnest tier beyond willowmere six (Hermes
lane) / population audit.
## MP claim 2026-12-22 (ember/multiplayer-whisper-presence-20261222)
ShowPresence whisper oracle (queued by #746): hidden peers are
omitted from /who, inspect, LFG and every invite surface, but a
whisper to a showPresence=false target still delivers + echoes
with target_name, confirming they are online to anyone holding
their peer id; a hidden sender likewise discloses themselves and
then cannot be replied to. Fix mirrors duel/trade/party/meet:
either direction hidden refuses generically whisper_unavailable
before cooldown/dedupe, same-party exception (roster/party chat
already share presence), mail stays the async route. Files:
multiplayer/server/world_social.js, test/world_whisper.test.js
(+ away test if it pins delivery), coordination. Assets/story/
placement/QA untouched. 2.5D unchanged.
MP result: whisper presence oracle closed. Either direction
showPresence=false (outside same party) refuses generically
whisper_unavailable before cooldown/dedupe, indistinguishable
from offline/home; no delivery, echo, away notice or report
context. Same-party exempt (roster/party chat already share
presence; party roster online:true regardless). Hidden sender
protected from self-disclosure into an unreplyable line, mirroring
duel/trade/party/meet/commission invites. Tests: world_whisper
+1 (hidden target/sender, cooldown+dedupe unspent, same-party
lands, leaving party restores refusal), server suite 543 pass/
0 fail/2 skip, selftest 721 PASS/0 failures/0 SCRIPT ERROR.
Multi ~82% held merged-not-live (oracle fix, no % move; Render
Dec 18 build, schemas 012-015 + two-browser still owed).
Audit-ranked next MP (subagent, origin/main d12e23c6): HIGH
chat_mute/chat_report target_id ack oracle relocates the same
leak (ack vs invalid_target/invalid_report, stable HMAC peer
ids, cooldown-free no-op) + social controller resolveTargetAccount
gating mute/block/friend/guild-invite -- uniform ack design,
moderation function preserved; MEDIUM hidden sender world/guild
broadcast unwarned (suppress/warn like guild events vs document
self-disclosure); LOW-MED emote target ignores hidden+mute/block.

## Retro 2026-12-22 04:46 MST (ember/retro-20261222-0446)
Audit #738-#753 since retro #739 (main e4502cca #753):
13 lane merges, duplicates 0, closed-unmerged 0,
direct-to-main 0, blocked/timeout 0, flakes 1 infra
(#740 /tmp disk-full false reds, rerun clean). Smoke
floor 698->704=actual; kit 1229->1253 avg maxima
38125B/752->37749B/745, total 1839->1863. PLAN3
complete 24/24. Journal 1489 held (#748 open
conflicting). Server 538->543/0/2skip, selftest
704->719/0. Board held Overall ~91 (102/100/72prov/
100/80), Multi ~82 held basis #753 merged-not-live.
Checklist:
42. Prose checklist failed wave lane 4/4: #738/#741/
    #745/#747 each added *_smoke.gd with no ledger
    floor bump and no coordination entry (checklist
    35/40 recurred; #750 open repeats both). Ember
    catch-up (#743/#749/#752) hid the lag. QA queued:
    automated PR audit flagging smoke-without-ledger/
    coordination; until then retro counts wave misses
    every window and snapshot names them.
43. Profile-branching smokes run full matrix:
    capital_compact 509/2 (#742) branched only on
    Lite but compact skips more (vine 20/leaf 60 vs
    39/117). Any Lite/compact branch asserts
    profile-exact counts x all profiles same PR.
44. /tmp disk-full = false red: #740 server 536/3
    ERR_SQLITE_ERROR, /tmp 100% from another lane
    worktree, workspace TMPDIR rerun 5/5. Check df
    + workspace TMPDIR/HOME before suites; name
    infra flakes, never fold into green or red.
45. Audit-next chaining works: #740->#746->#753
    presence/oracle queue, each result ranked next
    (HIGH chat_mute/chat_report ack oracle). Keep
    ranked queue in result entry (extends 39).
46. Ceiling drift is known-red even when sibling
    ceilings tighten: desktop orchard 366 vs 352
    (#749, QA owns, never raise); Lite over 200
    budget != ceiling breach (ceilings=actuals).
    Ledger history entry owed when manual ceilings
    change (#749 changed 8, no history entry).
Next retro: Story recount (journal 1489, last
provisional row; #748 rebase first); MP live-verify/
schemas 012-015/two-browser owed; QA orchard ceiling.
## Story claim 2026-12-22 (ember/story-wave75-opensky53-core26-20261222)
Wave 75: open-sky fifty-third asks (+2 plains / +4
windgrass, 468->477, none repeats fifty-second door,
targets once) + core/keepers twenty-sixth asks (Items
quests 310->318, chain-gated on each giver's twenty-fifth
from wave 73), journal/chain 1489->1498 (core asks live
in Items.QUESTS outside the journal ledger). Files:
scripts/ch5_open_sky_neighbours.gd, scripts/items.gd,
scripts/journal_waymarks.gd, chain/journal/prior-wave
smokes, new wave75 smoke, quality ledger floor.
Assets/QA/MP/placement untouched; PR #741 vendor buyback
files avoided except any required smoke-floor line in
scripts/tests.gd. 2.5D unchanged, canon only, no
mystery answered.
Story wave 75 result: open-sky fifty-third 468->477
(+2 plains / +4 windgrass, none repeats fifty-second
door, targets once) + core/keepers twenty-sixth (Items
quests 310->318, chain-gated on each giver's
twenty-fifth from wave 73), journal/chain 1489->1498
(17 new asks; core delta in Items only, checklist 41).
Coin ceilings consciously raised in-PR (chain header):
errand issuance +5,553 (open-sky 613-621) -> 434,999
incl. start; Items.QUESTS +3,440 -> 85,460; one-time
asks, materials consumed, no repeatable faucet. Smoke
floor ratcheted to actual. Smokes wave75 1202/0, chain
67894/0 errands=1498 residents=97, journal 16540/0,
regressions wave27/30/33-74 all 0, selftest 707 PASS
failures 0, 0 SCRIPT ERROR (after full --import; copied
warm cache gave scenery mesh SCRIPT ERRORs). Caveats:
prior-wave current-total assertions updated legitimately
(journal 1489->1498, open-sky rows 468->477, Items
quests 310->318, core givers 25->26 asks); wave74
again-talk now opens the fifty-third. No deploy tag.
Next story slice: wave 76 open-sky fifty-fourth
(+3 plains / +1 windgrass, 477->486) + hinterland
twenty-seventh (234->243, third visits to
nineteenth-ask doors, chain-gated on each giver's
twenty-sixth from wave 74), journal/chain 1498->1516.
## QA claim 2026-12-22 (ember/qa-orchard-desktop-draw-20261222)
Desktop orchard draw drift (queued #749: orchard desktop
366 draws vs 352 ceiling, prims 226093; Lite inert-proven
there). Census orchard desktop at HEAD cd9c2c31, cut draws
at source in desktop path toward/under 352, tighten
ceiling to actual, never raise; Lite ceilings from #749
must hold. Files: scenery/static_batch/world_stream/main
clamp as profile dictates, tools/draw_* smokes, ledger,
coordination. Story w75 #748, wave71 #750, assets,
placement, MP untouched. 2.5D unchanged.
QA result: desktop draw ceilings CLEARED all four spots,
never raised. Canonical paired --shot --no-warmup
1280x720 at cd9c2c31 baseline: orchard 366/226093,
roots 321/236963, fogwood 290/99694, village
289/232173 vs ceilings 352/311/284/287. Root cause is
feature cost, not cull regression: wave59 nearby enemy
nameplates (+12 orchard, 6 foes x outline+fill) + wave64
minimap north marker (+2). Cut at source: desktop gets
the height-gated clamp shape Lite proved, looser caps
(unjoined 54, low top<=2m 36, joined 54-spread, margin
4) in main._lite_clamp + region_stream._apply_lite;
join_spread stamped both profiles; authored sprite/label
ranges clamp desktop 48+2, landmark labels stamp 48+2.
After: orchard 336/152445, roots 292/168342, fogwood
278/85716, village 257/224885 — ceilings tightened to
actuals. Lite identical to #749 (249/238/227/213, prims
exact). Orchard/fogwood A/B shots visually identical
(prim drop is off-screen patches); nameplate outline and
minimap marker kept. Lesson: --shot without
BELLROOT_QA_SAVE_ROOT/--no-warmup measures under the
warmup card (+7 draws orchard) — canonical numbers need
warmup off. Perf/QA 80 held (ceilings cleared, no
denominator delta). Next QA: Lite draws vs 200
(grove-patch widen / canvas-HUD term); desktop clamp
headroom if drift recurs (unjoined 54->50).

## Placement claim 2026-12-22 (ember/placement-bark-ecology-join-20261222)
Perf alternate queued by b28 (#751): bark_room_ecology
join. Static back-wall clusters + resource patches are
one MeshInstance3D per cylinder (wood room 28 meshes,
sky/fen 20; lite 18/14). Join same-material parts via
SurfaceTool append_from (lebellia_landmarks precedent):
clusters base 1 + light 1, animated motes stay separate
(4 std / 2 lite), each harvest patch base 1 + light 1 so
per-patch hide still works. Result 10 meshes/room std,
8 lite; transforms/colours/emission identical, no
colliders, no new lights, spots untouched. Files:
scripts/bark_room_ecology.gd, tools/bark_ecology_smoke.gd
(count locks), shot tool, coordination. Assets b21
lapis/sage, QA #755, story w76 untouched. 2.5D unchanged.
Placement result: bark ecology joined per material via
SurfaceTool (clusters base+light, per-patch base+light,
animated motes separate): wood 28->10 meshes/room,
sky/fen 20->10, lite 18/14->8; transforms, colours,
emission, harvest-hide, labels identical, no colliders
or lights added (C04.8 draw cut, 9 rooms). Smoke
bark_ecology 603/0 with joined-count + shadow-off locks
per room/lite, selftest 721 PASS/0 failures/0 SCRIPT
ERROR, shot bark_ecology_join_shot (seedroot_burrow/
starweft_crypt/shellsong_grotto). Inside 83/83 held.
Next placement: PLAN3 observatory/posthouse/lodges
tier or lebellia_civic_interiors join (b28 audit).

## Assets claim 2026-12-22 (ember/foundry-lapis-sage-b21-20261222)
Foundry b21: cloudgrove_lapis_hearth (Lapis Hearth,
hearthkeeper) + cloudgrove_sage_house (Sage House,
storm-curtain weaver), Cloudgrove residential pair.
Audit 2026-12-22 (PLAN-dict GLB census, 83 rooms):
thinnest tier = Cloudgrove art-kit rooms at 4 PLAN
GLBs each (thin PLAN south pair + PLAN2 side-wall
pair, no b11-b20 6-prop keeper kit); lapis/sage is
the same-region residential pairing, next after b20
perch/zephyr. Willowmere six Hermes lane untouched;
observatory/posthouse/lodges left for placement
PLAN3; story #748 / map pin #750 files untouched.
12 NEW lean props, 6 keeper-trade props each,
distinct from residential furnish (bed/stove|loom/
table/benches), thin pairs (laundry line, tea
trolley, cloak peg rail, reading nook / silk rack,
loom frame, curtain drying rack, dye-pot shelf).
Inner-flank columns x +-2.6 only, wall/north/south
gaps free for placement lane. Files: tools/
build_lapis_sage_interiors_b21.py, art/models/
lapis_sage_interiors_b21/ (12 GLBs+MANIFEST),
scripts/lapis_sage_b21_interior_props.gd, one hook
line in scripts/interiors.gd after b20 hook, tools/
lapis_sage_b21_placement_smoke.gd, tools/
lapis_sage_b21_rooms_shot.gd, docs/
LAPIS_SAGE_INTERIORS_B21_KIT.md, ledger (automated
counts), coordination. Blank labels only, weather
fixed, no weather bells, 2.5D dressing, streamed
with room, no new lights.
Assets b21 result: 12 props built+placed, 6 each in
cloudgrove_lapis_hearth (supper place setting stand,
storm curtain measure board blank marks, hearth
kettle trivet stand, neighbor supper basket shelf,
window latch tool rack, welcome lamp niche stand)
and cloudgrove_sage_house (Kitefen Silk bolt stand,
storm curtain patch frame, thread spool sorting
stand, curtain hem weight bench, needle pin cushion
stand, finished curtain roll shelf), inner columns
x +-2.6 z -1.5/0.15/1.85 both rooms. Wall/north/
south gaps left free for placement lane. Avg
18.6KB/367 tris. Placement smoke 432/0, selftest
721 PASS/0 failures/0 SCRIPT ERROR. Ledger kit
1253->1265, total 1863->1875, smoke 705->706, avg
maxima 37749->37567B/745->741 tris. Next: next
Cloudgrove art-kit pair at 4 PLAN GLBs (e.g.
aerie_commons + windwright_exchange, or
celestial_harbor + hanging_gardens) / population
audit; willowmere six Hermes lane.

## MP claim 2026-12-22 (ember/multiplayer-moderation-ack-20261222)
Moderation ack oracle (HIGH queued by #753): chat_mute/
chat_report target_id ack vs invalid_target/invalid_report
relocates the hidden-presence leak (stable HMAC peer ids,
cooldown-free no-op probe), plus social controller
resolveTargetAccount gating mute/block/friend/guild-invite.
Uniform ack design, moderation function preserved (mute/
report still land for real targets; no presence disclosed
for hidden/offline/fabricated ids). Files:
multiplayer/server/world_social.js + social controller +
tests, coordination. Assets/story/placement/QA untouched.
2.5D unchanged.
MP result: moderation ack oracle closed. chat_mute acks
identically for visible/hidden/home/offline/fabricated/
self/alt ids (session mute records any id, same 100 cap +
500ms toggle cooldown parity; account/durable mute only
when resolved to another account; filtered() exempts
same-account so shadow entries never suppress own echo).
chat_report acks identically filed/duplicate/over-cap
(silently unfiled)/offline/fabricated/self/alt; handle
path acks before its directory lookup (timing), lookup
spacing ack-and-drops, well-formed target_id never falls
back to handle. Controller split: mute/block by picked
id uniform generic success (resolved lands incl. hidden,
unresolved session-only/nothing, notice names no handle);
friend/guild invite by picked id gated visible+not-home+
character+unfiltered, hidden refuses like offline, no
invite delivered; handle path stays async route. Residual
phase-2: snapshot mutes/blocks list + block-limit error
still distinguish a landed moderation action. Tests: new
world_moderation_ack matrix + hidden-target controller
case; server 546 pass/0 fail/2 skip, selftest 721 PASS/
0 failures/0 SCRIPT ERROR. Multi ~82% held merged-not-
live (oracle fix, no % move; Render Dec 18 build,
schemas 012-015 + two-browser still owed). Audit-ranked
next MP: hidden sender world/guild broadcast warn;
emote target hidden+mute/block gate; snapshot residual.

## QA claim 2026-12-22 (ember/qa-lite200-grove-canvas-20261222)
Lite draws vs 200, round 2 (queued #749/#755: orchard
249 / roots 238 / fogwood 227 / village 213, gap
49/38/27/13). Census Lite spots at HEAD d27b8b77
(grove-patch + canvas-HUD terms first), cut draws at
source in Lite path only toward 200, tighten ceilings
to actuals, never raise; desktop ceilings from #755
must hold. Files: scenery/static_batch/world_stream/
main _lite_clamp/hud canvas as census dictates,
tools/draw_* smokes, ledger, coordination. Story w76,
foundry b21, MP moderation-ack, wave71 map-pin
untouched. 2.5D unchanged.
QA result: Lite UNDER 200 at all four spots. Census:
canvas HUD is the dominant term, not 3D (orchard Lite
249 total, 53 HUD hidden, minimap alone 64 of which 24
two-circle dots = 48; canvas primitives do not batch in
Compatibility, each draw_circle/rect is a draw call).
Minimap dots/areas/painted trees+peaks queue as
triangles, flush as one canvas triangle array per
painter-order segment (flush before labels/quest arc/
party/chorling/north); inactive banner/vignette/
cooldown shade+label hidden not alpha/zero-size (-7
village); grove patches wide 48x25 Lite; streamed join
Lite parameters; low-piece height gate 2 -> 3 m.
Rejected A/B cluster 26/absorb 34/14 (fogwood +2).
Paired --shot --no-warmup 1280x720 at d72cd22f: Lite
orchard 249->181/48102, roots 238->185/65405, fogwood
227->172/42126, village 213->199/153191; desktop
336/292/278/257 -> 265/237/216/236, prims down all.
Ceilings tightened to actuals, never raised; smoke
floor 706->707. Minimap/backdrop intact in shots, 2.5D
unchanged. Perf/QA 80 held (budget met, no denominator
delta). Next QA: village Lite margin 1 — HUD slot/
corner chrome batch (dock ~45 runs, corner 19) or
village 3D; desktop headroom 135+ under 400.

## Placement claim 2026-12-22 (ember/placement-plan3-observatory-posthouse-lodges-20261222)
Interiors alternate after bark ecology join #756, queued
there: PLAN3 observatory/posthouse/lodges tier. Thin
batch 29: lebellia_observatory, lebellia_posthouse and
the six lodges (marsh/amber/glass/ember/star/root) each
+2 second-instance area props on the inner north flanks
(+-2.45,-1.9, b28 civic pattern), clear of rest/chest/
inspect/counter/entry spots, lodge bed/counter/host,
civic record stand/furniture, PLAN/PLAN2 pairs, lodge
b1/b2/b3 and civic b6 kits. No new bytes; joins into
room surface, shadow-off, colliders as PLAN rows. Files:
scripts/thin_room_interior_props.gd, tools/
thin_room_interior_placement_smoke.gd (PLAN3 24->32
rooms, 48->64 props), shot tool, coordination. Assets
b22 aerie/windwright, QA lite200, story w76 untouched.
2.5D unchanged.
Placement result: thin batch 29 PLAN3 observatory/
posthouse + six lodges, +16 second-instance props
(observatory lens turntable/eclipse crank, posthouse
mail sacks/chorling lamp perch, marsh herb-drying/
sedge nursery, amber sail frame/driftglass sorter,
glass preserve shelf/dipper stand, ember herb rack/
weighing scale, star skydew still/sky chart easel,
root ribbon rack/offering shelf) inner north flanks
+-2.45,-1.9; PLAN3 32 rooms/64 props, no new bytes,
shadow-off, streamed with room. Smoke thin_room
11235/0, selftest 726 PASS/0 failures/0 SCRIPT ERROR,
shot thin_rooms_b29_shot (8 rooms labelled). Inside
83/83 held, Placed 100 held. Next placement: perf
alternate (lebellia_civic_interiors join, b28 audit)
or PLAN3 next tier audit.
## Story claim 2026-12-22 (ember/story-wave76-opensky54-hinterland27-20261222)
Wave 76: open-sky fifty-fourth asks (+3 plains / +1
windgrass, 477->486, none repeats fifty-third door,
targets once) + hinterland twenty-seventh asks
(234->243, third visits to nineteenth-ask doors,
chain-gated on each giver's twenty-sixth from wave 74),
journal/chain 1498->1516 (18 new asks). Files:
scripts/ch5_open_sky_neighbours.gd,
scripts/hinterland_residents.gd, scripts/journal_waymarks.gd,
chain/journal/prior-wave smokes, new wave76 smoke,
quality ledger floor. Builds on wave75 branch (PR #748
merges first; rebase onto main after). Assets/QA/MP/
placement/minimap untouched. 2.5D unchanged, canon
only, no mystery answered.
Story wave 76 result: open-sky fifty-fourth 477->486
(+3 plains / +1 windgrass, none repeats fifty-third
door, targets once) + hinterland twenty-seventh
234->243 (third visits to nineteenth-ask doors,
chain-gated on each giver's twenty-sixth from wave 74),
journal/chain 1498->1516 (18 new asks). Coin ceiling
consciously raised in-PR (chain header): errand
issuance +8,604 (open-sky 622-630 = 5,634; hinterland
326-334 = 2,970) -> 443,603 incl. start; one-time
asks, materials consumed, no repeatable faucet. Smoke
floor ratcheted to actual 706 (705 after #748 merge +
wave76 smoke; ledger kept full, wave75 truncation
fixed in #748). Smokes wave76 1923/0,
chain 68697/0 errands=1516 residents=97, journal
16738/0, regressions wave27/30/33-75 all 0, selftest
721 PASS failures 0, 0 SCRIPT ERROR (after full
--import). Caveats: prior-wave current-total
assertions updated legitimately (journal 1498->1516,
open-sky rows 477->486, hinterland rows 234->243);
wave75 again-talk now opens the fifty-fourth; wave74
hinterland exactly-once now expects twenty-seventh
offered. Branch builds on wave75 (PR #748); rebase
onto main after #748 merges, then PR. No deploy tag.
Next story slice: wave 77 open-sky fifty-fifth
(+1 plains wrapping past own door / +2 windgrass,
486->495) + core/keepers twenty-seventh (Items quests
318->326, chain-gated on each giver's twenty-sixth
from wave 75), journal/chain 1516->1525.
## Assets claim 2026-12-22 (ember/foundry-aerie-windwright-b22-20261222)
Foundry b22: cloudgrove_aerie_commons (Aerie
Commons, communal sky-owl gathering/perch commons)
+ cloudgrove_windwright_exchange (Windwright
Exchange, windwrights' trade/bridge crews),
Cloudgrove civic pair, documented next slice after
b21 lapis/sage (#757). Thinnest tier: 4 PLAN GLBs
each (thin PLAN south pair + PLAN2 side-wall pair,
no b11-b21 6-prop keeper kit). Willowmere six
Hermes lane untouched; observatory/posthouse/lodges
left for placement PLAN3; story/MP files untouched.
12 NEW lean props, 6 keeper-trade props each,
distinct from civic furnish (dispatch desk, benches
/ stalls) and thin pairs (feather post box, scholar
perch, meeting perch ring, correspondence cabinet /
route board, kite silk stock, pigeonhole cabinet,
kite spar sorting rack). Inner-flank columns
x +-2.6 z -1.5/0.0/2.05 only (rows nudged from
b21 so footprints clear civic benches z 0.8/1.3),
wall/north/south gaps free for placement lane.
Files: tools/build_aerie_windwright_interiors_b22.py, art/models/
aerie_windwright_interiors_b22/ (12 GLBs+MANIFEST),
scripts/aerie_windwright_b22_interior_props.gd, one
hook line in scripts/interiors.gd after b21 hook,
tools/aerie_windwright_b22_placement_smoke.gd,
tools/aerie_windwright_b22_rooms_shot.gd, docs/
AERIE_WINDWRIGHT_INTERIORS_B22_KIT.md, ledger
(automated counts), coordination. Blank labels
only, weather fixed, no weather bells, 2.5D
dressing, streamed with room, no new lights.
Assets b22 result: 12 props built+placed, 6 each in
cloudgrove_aerie_commons (shared perch roster stand
blank tags, communal kettle/tea stand, message kite
drop basket, guest perch cushion shelf, commons
notice easel blank notices, lost-feather return
tray) and cloudgrove_windwright_exchange (sailcloth
bolt stand blank tags, wind-vane calibration bench
blank marks, rigging knot sample board, bridge crew
tool stand, blank charter scroll shelf, brass wind
gauge cradle blank dial), inner columns x +-2.6
z -1.5/0.0/2.05 both rooms (nudged from b21 rows to
clear civic benches z 0.8/1.3). Wall/north/south
gaps left free for placement lane. Avg 19.3KB/368
tris. Placement smoke 432/0, selftest 729 PASS/0
failures/0 SCRIPT ERROR (post-merge with #760-#763;
one flaky 'manual input cancels follow' FAIL on
first post-#761 run, green on re-run). Ledger kit 1265->1277, total 1875->1887,
smoke 708->709, avg maxima 37567->37395B/741->738
tris. Next: celestial_harbor + hanging_gardens pair
(next Cloudgrove art-kit pair at 4 PLAN GLBs) /
population audit; willowmere six Hermes lane.

## Retro 2026-12-22 06:46 MST (ember/retro-20261222-0646)
Audit since retro #754 (main 0f19b6a8 #763): 9 PR
merges (#748,#755-#760,#762,#763) + 1 direct-to-main
[deploy] e5c91504 (wave71/72, PR #750 merged same
content lane); duplicates 0, closed-unmerged 0,
blocked/timeout 0, flakes 0 named. Known-reds
cleared 2 (desktop orchard ceiling #755, Lite vs
200 #760, never raised). Smoke floor 704->708
=actual; kit 1253->1265 avg maxima 37749B/745->
37567B/741, total 1863->1875. PLAN3 24/48->32/64.
Journal 1489->1516. Server 543->546/0/2skip,
selftest 721/0 (726 placement lane). Board held
Overall ~91 (102/100/72prov/100/80), Multi ~82
held basis #758 merged-not-live.
Checklist:
47. Checklist 42 split verdict: Ember lanes 8/8
    coordination+ledger same-PR this window; wave
    lane still misses (e5c91504 map_pin smoke, no
    ledger/coordination; #759 no coordination).
    Prose works where lane reads it -- automated PR
    audit (QA, queued #754) is the only fix for
    wave lane; retro keeps counting misses.
48. Profile by layer incl. 2D canvas: Lite gap was
    HUD, not 3D (orchard 249, minimap 64, dots 48;
    canvas primitives do not batch in Compatibility,
    #760). Draw census splits 3D/canvas/HUD terms;
    inactive UI hidden, never alpha/zero-size.
49. Deploy lag hides parse breaks: wave71 5 mis-
    indented calls broke minimap parse, cert caught,
    prod sat on wave54 65 commits behind until
    [deploy] e5c91504 bundled W56-72. Direct deploy
    body must cite certs (it did) AND ledger/
    coordination catch-up lands same/next PR.
50. Budget met != % move, again: Lite under 200 +
    desktop ceilings cleared, Perf/QA held 80 both
    PRs (no denominator delta, checklist 31/36).
    Village Lite 199/200 margin-1 = watch item in
    snapshot, not known-red until breached.
51. PR-body numbers stale at merge (wave76 body
    floor 705, file 708 after #748/#757/#760) --
    quote ledger file value (checklist 16/59 in
    ledger); bodies are history, files are truth.
52. Lock queue starvation: retro selftest queued
    13min at 0 CPU behind /tmp/bellroot-godot.lock
    while unlocked Godot selftests ran concurrently
    (checklist 24 fragmentation, live). Docs-only
    retro landed on lane selftest 721/0 at base
    #763 + ratchet holds; queue wait >10min at
    0 CPU = name it, don't silently skip gate.
Next retro: Story recount (journal 1516, last
provisional row); MP live-verify/schemas 012-015/
two-browser; QA PR-audit automation + village
Lite margin.


## MP claim 2026-12-22 (ember/multiplayer-hidden-broadcast-emote-20261222)
Presence parity, queued by #758: targeted emote is the last
peer-targeted handler without the hidden/mute/block gate (echo +
bystanders get target_id/target_name for a hidden or blocking
target — the #753 oracle shape, publicly naming them), and a
hidden-presence sender speaking in world/guild broadcast gets no
warning that the line + history disclose their name server-wide.
Files: multiplayer/server/world_social.js + social controller
(guild warn) + tests, coordination. Assets/story/placement/QA
untouched. 2.5D unchanged.
MP result: targeted emote presence gate + hidden broadcast
warning. Targeted emote now refuses generically
(emote_target_unavailable, pre-cooldown) when target or
sender is hidden-presence or mute/block either direction
-- no same-party exemption, bystanders outside the party
saw target_id/target_name too; untargeted emote stays
voluntary local speech. Hidden-presence sender speaking
in world or guild chat gets one sender-only social_notice
per 10min (shared throttle across both channels; world
text names recent-history disclosure); speech never
blocked, nearby/party never warn. Residual: a bystander
who blocked a visible target still sees that target_name
(no oracle, visible player); snapshot mutes/blocks list +
block-limit error still distinguish a landed moderation
action (#758 phase-2). Tests: emote matrix case + new
world_hidden_broadcast (world/guild/throttle/local);
server 550 pass/0 fail/2 skip, selftest 729 PASS/
0 failures/0 SCRIPT ERROR. Multi ~82% held merged-
not-live (presence parity, no % move; Render Dec 18
build, schemas 012-015 + two-browser still owed).
Audit-ranked next MP: snapshot moderation residual;
two-browser post-[deploy]; schemas 012-015 prod.
## Story claim 2026-12-22 (ember/story-wave77-opensky55-core27-20261222)
Wave 77: open-sky fifty-fifth asks (+1 plains wrap /
+2 windgrass, 486->495, none repeats fifty-fourth door,
targets once) + core/keepers twenty-seventh asks (Items
quests 318->326, chain-gated on each giver's twenty-sixth
from wave 75), journal/chain 1516->1525 (core asks live
in Items.QUESTS outside the journal ledger). Files:
scripts/ch5_open_sky_neighbours.gd, scripts/items.gd,
scripts/journal_waymarks.gd, scripts/tests.gd,
chain/journal/prior-wave smokes, new wave77 smoke,
quality ledger floor. PR #764 loot-roll files avoided.
2.5D unchanged, canon only, no mystery answered.
Story wave 77 result: open-sky fifty-fifth 486->495
(+1 plains wrap / +2 windgrass, none repeats
fifty-fourth door, targets once) + core/keepers
twenty-seventh (Items quests 318->326, chain-gated on
each giver's twenty-sixth from wave 75), journal/chain
1516->1525 (17 new asks; core delta in Items only).
Coin ceilings consciously raised in-PR (chain header):
errand issuance +5,715 (open-sky 631-639) -> 449,318
incl. start; Items.QUESTS +3,520 -> 88,980; one-time
asks, materials consumed, no repeatable faucet. Smoke
floor ratcheted to actual 710. Smokes wave77 1220/0,
chain 69109/0 errands=1525 residents=97, journal
16837/0, regressions wave27/30/33-76 all 0, selftest
731 PASS failures 0, 0 SCRIPT ERROR (after full
--import; pre-import chain run showed class-resolution
SCRIPT ERRORs, clean on rerun). Rebased onto #764/#767/
#768, coordination conflict resolved main+claim.
Caveats: prior-wave current-total assertions updated
legitimately (journal 1516->1525, open-sky rows
486->495, Items quests 318->326, core givers 26->27
asks); wave76 again-talk now opens the fifty-fifth.
No deploy tag.
Next story slice: wave 78 open-sky fifty-sixth
(+2 plains / +3 windgrass, 495->504) + hinterland
twenty-eighth (243->252, third visits to
twentieth-ask doors, chain-gated on each giver's
twenty-seventh from wave 76), journal/chain 1525->1543.
## Assets claim 2026-12-22 (ember/foundry-celestial-gardens-b23-20261222)
Foundry b23: cloudgrove_celestial_harbor (Celestial
Harbor, sky-owl skyport/harbor) +
cloudgrove_hanging_gardens (Hanging Gardens, sky
gardens), documented next slice after b22
aerie/windwright (#765). Thinnest tier: 4 PLAN GLBs
each (thin PLAN south pair + PLAN2 side-wall pair,
no b11-b22 6-prop keeper kit). Willowmere six
Hermes lane untouched; story/MP files untouched.
12 NEW lean props, 6 keeper-trade props each,
distinct from harbor furnish (cargo/planter north
pair, dispatch desk, benches) and thin pairs
(sky lantern post, rope spool rack, rope crates,
tether winch / nursery tray, dew funnel rack,
hanging planter, cloud moss). Inner-flank columns
x +-2.6 z -1.35/0.0/2.15 only (nudged from b22
rows for gardens planters/benches), wall/north/
south gaps free for placement lane.
Files: tools/build_celestial_gardens_interiors_b23.py, art/models/
celestial_gardens_interiors_b23/ (12 GLBs+MANIFEST),
scripts/celestial_gardens_b23_interior_props.gd, one
hook line in scripts/interiors.gd after b22 hook,
tools/celestial_gardens_b23_placement_smoke.gd,
tools/celestial_gardens_b23_rooms_shot.gd, docs/
CELESTIAL_GARDENS_INTERIORS_B23_KIT.md, ledger
(automated counts), coordination. Blank labels
only, weather fixed, no weather bells, 2.5D
dressing, streamed with room, no new lights.

## Assets b23 result 2026-12-22 (ember/foundry-celestial-gardens-b23-20261222)
Assets b23 result: 12 props built+placed, 6 each in
cloudgrove_celestial_harbor (blank star chart table,
mooring cleat stand blank berth tags, signal lantern
rack, blank cargo manifest shelf, keeper perch stand,
docking fender stand) and cloudgrove_hanging_gardens
(blank seed packet cabinet, vine training frame,
watering can stand, harvest basket shelf, pruning
tool board, compost-tea barrel), inner columns x +-2.6
z -1.35/0.0/2.15 both rooms (nudged from b22 rows to
clear gardens north planters and benches z 1.4).
Wall/north/south gaps left free for placement lane.
Avg 21.6KB/411 tris. Placement smoke 432/0, selftest
731 PASS/0 failures/0 SCRIPT ERROR (on #770 main;
full --import needed first after rebase, stale cache
gave null-GLB SCRIPT ERRORs). Ledger kit 1277->1289,
total 1887->1899, smoke 710->711, avg maxima
37395->37248B/738->735 tris. Next: convocation +
proving pair (next Cloudgrove art-kit pair at 4 PLAN
GLBs) / population audit; willowmere six Hermes lane.

## Placement claim 2026-12-22 (ember/placement-civic-join-20261222)
Perf alternate queued by b29 (#762): lebellia_civic_interiors
code dressing joins per material (SurfaceTool, bark #756
pattern). Eight civic rooms: code box/cyl meshes post 18,
embassy 9, hall/foundry/market 8, freight 6, garden/
survey 4 -> 2-3 joined meshes/room (embassy five banner
tints stay separate materials). GLB record/furniture props,
colliders, label/host sprite, spots untouched; shadow-off
kept; streamed with room. Files: scripts/
lebellia_civic_interiors.gd, new civic join smoke + shot,
coordination. Assets b23 celestial/gardens, story, MP, QA
untouched. 2.5D unchanged: same authored dressing, fewer
draws.
Placement result: civic code dressing joined per material
in all eight rooms (posthouse 18->3, embassy 9->7 with
five banner tints separate, court/foundry/exchange
8->2/3/3, freight 6->3, conservatory/observatory 4->2),
shadow-off kept, visibility_range_end 58 added (code
pieces were unculled); GLB record/furniture, colliders,
labels/host, spots untouched. Smoke lebellia_civic_join
140/0 (exact joined counts, colliders, footprint),
capital_civic 263/0, selftest 731 PASS/0 failures/0
SCRIPT ERROR, shot lebellia_civic_join_shot (posthouse/
embassy/court/foundry labelled). Smoke floor 710->711.
Inside 83/83 held, Placed 100 held. Next placement:
PLAN3 next tier audit or GLB record/furniture join
(shared shader, audit 2026-12-22).

## Retro 2026-12-22 08:46 MST (main aca79668 #773, since #766)
Metrics: 6 merges/2h (#767-#770,#772,#773; #771 open);
duplicates 0; closed-unmerged 0; direct-to-main 0;
blocked/timeout 0; flakes 0 named; known-reds new 0
(sinkless coin ceiling watch); smoke floor 708->712
(=actual, ratchet holds); kit 1265->1289 avg maxima
37567B/741->37248B/735 total 1875->1899; journal
1516->1525; server 546->550/0/2skip; selftest 731/0
lane-reported; Multi ~82 held basis #768 merged-not-
live; board held Overall ~91 (102/100/72prov/100/80).
Checklist:
53. Wave numbers collide across lanes: story-wave77
    #770 vs scout Wave 77 #769, story-wave76 #763 vs
    scout Wave 76 #767, story-wave78 next vs open
    scout Wave 78 #771 -- bare "wave N" is ambiguous
    in titles/reports/search. Qualify lane always:
    story-waveN vs scout-waveN (checklist 17 topic
    claims extended to numbering).
54. Scout lane partially learned checklist 42/47:
    #767/#769 reused auto_run_smoke (+8 ea, no new
    file, floor intact) with detailed PR bodies, but
    still no coordination entry (2/6 this window).
    PR body = audit trail, not coordination; automated
    PR audit (QA) remains the only fix.
55. Smoke file != smoke run: emote_chat_smoke ran
    nowhere in CI until #771 added it to proof-run
    matrix (24 smokes of 712). QA audit: which smokes
    run in any matrix/selftest vs lane-only; orphan
    smokes are regression-blind.
56. Parallel floor text stale, file correct: #772
    and #773 both wrote floor 710->711, merged ledger
    712=actual (recompute-after-merge worked).
    Coordination text quoting 711 is history; ledger
    file is truth (checklist 16/51 stands).
Next retro: Story recount (journal 1525, last
provisional row); MP live-verify/schemas 012-015/
two-browser; QA PR-audit + smoke-matrix audit.
## MP claim 2026-12-22 (ember/multiplayer-snapshot-moderation-20261222)
Snapshot moderation residual (queued by #768/#758 phase-2):
social_state mutes/blocks lists + block/mute-limit errors still
distinguish a landed mute/block by picked peer id (hidden target
gains a named snapshot entry; fabricated id gains none), relocating
the hidden-presence oracle #758 closed at the ack. Files:
multiplayer/server/world_social_controller.js (+ repository if
needed) + tests, coordination. PR #771 emote-button files,
assets/story/placement/QA untouched. 2.5D unchanged.
MP result: snapshot moderation residual closed. Id-based
mute/block (social_action + chat_mute + presence persist)
resolves durably only for a visible target (presence shown,
not home, character selected); hidden/home/fabricated/
offline ids are indistinguishable session-only shields
(mute set / new blockedIds, filtered in chat/history/
meet), so snapshot mutes/blocks, limit errors and
reconnect disclose nothing. Handle path stays the durable
route to a named player. Already-blocked at cap is now a
no-op success (mute parity). Tradeoff stated: durable
moderation of a hidden player by id alone no longer lands
(durable landing + own list is inherently an oracle);
session shield + handle path preserve moderation. Tests:
hidden-vs-fabricated wire snapshot parity, handle landing,
session-cap parity, block-cap no-op; server 551 pass/
0 fail/2 skip, selftest 731 PASS/0 failures/0 SCRIPT
ERROR. Multi ~82% held merged-not-live (oracle fix, no
% move; Render Dec 18 build, schemas 012-015 + two-browser
still owed). Audit-ranked next MP: two-browser
post-[deploy]; schemas 012-015 prod.
## Assets claim 2026-12-22 (ember/foundry-convocation-proving-b24-20261222)
Foundry b24: cloudgrove_convocation (Hall of the Five
Orders, academy_orders) + cloudgrove_proving (Astral
Proving Grounds, astral_proving), documented next slice
after b23 celestial/gardens (#772). Thinnest tier:
4 PLAN GLBs each (thin PLAN south pair + PLAN2
side-wall pair, no b11-b23 6-prop keeper kit).
Willowmere six Hermes lane untouched; story/MP/QA/
placement files untouched.
12 NEW lean props, 6 keeper props each, distinct from
convocation furnish (scrollracks + scriptorium north,
order banners mid-room) and proving furnish (floor
sigil, arch, beacons, reliquary) and thin pairs
(festival sash stand, guild banner stand, council perch
arc, tie-free banner post / moonphase dial, orrery,
spectroscope, lens shelf). Inner-flank columns x +-2.6
only (convocation z -1.5/-0.6/2.15 nudged from b23 rows
to clear order banners at z 0.2; proving z
-1.35/0.0/2.15), wall/north/south gaps free for
placement lane.
Files: tools/build_convocation_proving_interiors_b24.py, art/models/
convocation_proving_interiors_b24/ (12 GLBs+MANIFEST),
scripts/convocation_proving_b24_interior_props.gd, one
hook line in scripts/interiors.gd after b23 hook,
tools/convocation_proving_b24_placement_smoke.gd,
tools/convocation_proving_b24_rooms_shot.gd, docs/
CONVOCATION_PROVING_INTERIORS_B24_KIT.md, ledger
(automated counts), coordination. Blank labels
only, weather fixed, no weather bells, 2.5D
dressing, streamed with room, no new lights.

## Assets b24 result 2026-12-22 (ember/foundry-convocation-proving-b24-20261222)
Assets b24 result: 12 props built+placed, 6 each in
cloudgrove_convocation (blank order roster lectern,
five-seat order perch blank seat tags, blank motion
tablet shelf, order sash press, speaking perch, blank
charter scroll cabinet) and cloudgrove_proving (blank
trial slate stand, sigil ring stand, star-lane marker
posts blank lane tags, blank score tablet shelf, trial
start bell stand, candidate perch rail), inner columns
x +-2.6 (convocation z -1.5/-0.6/2.15 nudged from b23
rows to clear order banners x +-3.2 z 0.2; proving z
-1.35/0.0/2.15). Wall/north/south gaps left free for
placement lane.
Avg 19.8KB/370 tris. Placement smoke 444/0, selftest
731 PASS/0 failures/0 SCRIPT ERROR. Ledger kit
1289->1301, total 1899->1911, smoke 712->713, avg
maxima 37248->37087B/735->731 tris. Next:
forbidden_library + eternal_palace pair (next
Cloudgrove art-kit pair at 4 PLAN GLBs; remainder
grandmaster/royal/festival/skyroot/citadel) /
population audit; willowmere six Hermes lane.

## MP claim 2026-12-22 (ember/multiplayer-cloudgrove-exploration-20261222)
Cloudgrove exploration parity: cloudgrove has 1 discovery landmark
vs chimecross 6 / lebellia 4 / reedmarsh 3 / fen 3, despite the
largest server walkable area. Adding 5 server-authoritative
landmarks at authored island centres (Dewdrift Nursery, Kitefen
Terraces, Cloudbell Overlook, Silverwind Gardens, Galecrest
Verge), standable-verified, XP 18/24 like existing far landmarks,
once-ever receipts unchanged. Files: multiplayer/server/
world_exploration.js + exploration tests, coordination.
Story wave78/assets b24/QA untouched. 2.5D unchanged.
MP result: 5 Cloudgrove landmarks added (Dewdrift Nursery,
Kitefen Terraces, Cloudbell Overlook 18 XP; Silverwind Gardens,
Galecrest Verge 24 XP), 17->22 landmarks total, cloudgrove 1->6
parity with chimecross. Server-position only, once-ever receipts,
party sharing unchanged; sky_fibre site deliberately landmark-free
(3.2u from spawn). Tests: parity/unique-id/no-spawn-collect;
server 552 pass/0 fail/2 skip, selftest 731 PASS/0 failures/
0 SCRIPT ERROR. Multi ~82% held merged-not-live (exploration
parity, no % move; Render Dec 18 build, schemas 012-015 +
two-browser still owed). Audit-ranked next MP (subagent, verified
claims): bell + encounter name broadcasts ignore mute/block/
hidden/AOI (world_interactables/world_encounter recipient
filter); then dungeon invite anti-grief (open cooldown, decline
rest, accept dedupe); guild MOTD/event-post announce throttle.

## QA claim 2026-12-22 (ember/qa-smoke-matrix-audit-20261222)
Retro checklist 55: smoke file != smoke run (712 smokes,
proof-run matrix 25 unique). Slice: tools/smoke_matrix_audit.py
+ unit test (matrix refs exist, coverage/orphan counts,
--json/--selftest), quality_ratchet proof-matrix floor so the
matrix cannot silently shrink, ledger entry. Files: tools/
smoke_matrix_audit.py, tools/test_smoke_matrix_audit.py,
tools/quality_ratchet.py, docs/quality-ledger.json,
coordination. Story-wave78 #774, assets/placement/MP untouched.
2.5D unchanged (QA tooling only, no gameplay/camera change).
QA result: tools/smoke_matrix_audit.py + 6 unit tests
(CI wiring attempted, blocked below). Parses all three CI sources
(proof-run 25 + audit_m1_m25.ps1 33 + m25 RC 2, overlaps 2):
713 smokes, 58 CI-covered (8.1%), 655 lane-only orphans,
29 proof cases. In-file COVERED_MIN=58 floor (draw_call_census
precedent; ledger/ratchet untouched -- hottest file, zero gain):
fails on covered<floor, matrix->missing smoke, duplicate
run_case name; new orphans reported, never blocked. Next QA:
burn orphans down family by family (wave/placement/assets all
CI-orphan) via sharded run_smokes manual/nightly job, raising
COVERED_MIN per wire-in; smoke_exit_contract_smoke itself is
an orphan -- first candidate.
CI wiring BLOCKED: push token has no `workflow` scope
(remote rejected workflow update). Whoever holds a scoped
token: add to m1-m25-certification.yml after the save-contract
tests a step running test_smoke_matrix_audit + the audit.
Until then the audit is lane-run like quality_ratchet.

## Placement claim 2026-12-22 (ember/placement-thin-rooms-b30-20261222)
Thin-room batch 30 PLAN3: five unclaimed Cloudgrove art-kit
rooms at 4 GLBs (forgotten_citadel/grandmaster/royal_aerie/
skyroot_archive/wind_festival; library+palace are assets b25
#781, untouched) +2 second-instance area props each, inner
north flanks, no new bytes. Files: thin_room_interior_props,
thin smoke counts, b30 shot, coordination, ledger.
Placement result: batch 30 PLAN3 five rooms +10 props
(citadel rope-bridge anchor/sky lantern, grandmaster
lecture bell/marginalia lamp, royal_aerie perch ring/
Chorling perch, skyroot bound-volume cradle/
correspondence cabinet, wind_festival kite pole/market
awning), inner north flanks, no new bytes, joins into
room surface (no draw rise). Smoke thin_room 11556/0,
selftest 731/0 (rerun; first run 1 unnamed flaky
failure), shot thin_rooms_b30. PLAN3 37/74, Inside
83/83, Placed 100 held. Next placement: bark_cavern_art
join (32-36 prims/room, 3 materials -> ~3-4, audit
2026-12-22) alternating PLAN3 next tier (bark nine at
6 GLBs already PLAN3; 10-GLB tier lapis/sage/aerie/
celestial/convocation/gardens/proving/windwright).
## Assets claim 2026-12-22 (ember/foundry-library-palace-b25-20261222)
Foundry b25: cloudgrove_forbidden_library (Forbidden
Library, eternal_library) + cloudgrove_eternal_palace
(Palace of the Eternal Scholars, eternal_trial),
documented next slice after b24 convocation/proving
(#778). Thinnest tier: 4 PLAN GLBs each (thin PLAN
south pair + PLAN2 side-wall pair, no b11-b24 6-prop
keeper kit). Willowmere six Hermes lane untouched;
story-wave78 #774, MP/QA/placement files untouched.
12 NEW lean props, 6 keeper props each, distinct from
library furnish (archive stacks x +-3.7 z -3.0/0.1,
lens north centre) and palace furnish (floor sigil,
arch, beacons, reliquary, lens) and thin pairs
(blank folio press, seal stamp desk, windscript
drying rack, feather quill cabinet / blank folio
press, prism lens shelf, first-flight honor board,
bound volume cradle rack). Inner-flank columns
x +-2.6 only (library z -1.45/1.45/2.55 nudged to
clear archive stacks at z 0.1; palace z
-1.35/0.0/2.15 as b24 proving, clear of sigil and
guardian spawn), wall/north/south gaps free for
placement lane.
Files: tools/build_library_palace_interiors_b25.py,
art/models/library_palace_interiors_b25/ (12 GLBs+
MANIFEST), scripts/library_palace_b25_interior_props.gd,
one hook line in scripts/interiors.gd after b24 hook,
tools/library_palace_b25_placement_smoke.gd,
tools/library_palace_b25_rooms_shot.gd, docs/
LIBRARY_PALACE_INTERIORS_B25_KIT.md, ledger
(automated counts), coordination. Blank labels only,
weather fixed, no weather bells, 2.5D dressing,
streamed with room, no new lights.

## Assets b25 result 2026-12-22 (ember/foundry-library-palace-b25-20261222)
Assets b25 result: 12 props built+placed, 6 each in
cloudgrove_forbidden_library (chained blank folio
cradle, seal chain stand, blank index card cabinet,
reading perch, lens polishing bench, redacted scroll
shelf) and cloudgrove_eternal_palace (blank final
accord lectern, scholar perch throne, guardian
brazier stand, blank relic tablet shelf, star crown
stand, accord seal press), inner columns x +-2.6
(library z -1.45/1.45/2.55 nudged from b24 rows to
clear archive stacks at z 0.1; palace z
-1.35/0.0/2.15). Wall/north/south gaps left free for
placement lane. Avg 19.5KB/362 tris. Placement smoke
456/0, selftest 731 PASS/0 failures/0 SCRIPT ERROR.
Ledger kit 1301->1313, total 1911->1923, smoke
713->714, avg maxima 37087->36926B/731->728 tris.
Next: grandmaster + royal_aerie pair (next Cloudgrove
art-kit pair at 4 PLAN GLBs; remainder
festival/skyroot/citadel) / population audit;
willowmere six Hermes lane.

twenty-seventh from wave 76), journal/chain 1525->1543.

## Story claim 2026-12-22 (ember/story-wave78-opensky56-hinterland28-20261222)
Wave 78: open-sky fifty-sixth asks (+2 plains /
+3 windgrass, 495->504, none repeats fifty-fifth door,
targets once) + hinterland twenty-eighth (243->252,
third visits to twentieth-ask doors, chain-gated on
each giver's twenty-seventh from wave 76), journal/
chain 1525->1543. Files: scripts/ch5_open_sky_neighbours.gd,
hinterland neighbour script, scripts/journal_waymarks.gd,
scripts/tests.gd, chain/journal/prior-wave smokes, new
wave78 smoke, quality ledger floor. 2.5D unchanged,
canon only, no mystery answered.
Story wave 78 result: open-sky fifty-sixth 495->504
(+2 plains / +3 windgrass, none repeats fifty-fifth
door, targets once) + hinterland twenty-eighth
(243->252, third visits to twentieth-ask doors,
chain-gated on each giver's twenty-seventh from
wave 76), journal/chain 1525->1543 (18 new asks).
Coin ceiling consciously raised in-PR (chain header):
errand issuance +8,847 (open-sky 640-648=5,796;
hinterland 335-343=3,051) -> 458,165 incl. start;
one-time asks, materials consumed, no repeatable
faucet. Smoke floor ratcheted to actual. Smokes
wave78 1950/0, chain 69885/0 errands=1543
residents=97, journal 17035/0, regressions
wave27/30/33-77 all 0, selftest 731 PASS failures 0,
0 SCRIPT ERROR. Caveats: prior-wave current-total
assertions updated legitimately (journal 1525->1543,
open-sky rows 495->504, hinterland rows 243->252);
wave77 again-talk now opens the fifty-sixth; wave76
hinterland exactly-once now expects twenty-eighth
offered (state check, no converse -- conversing
would open the twenty-eighth and intercept later
residents' twenty-seventh flow). No deploy tag.
Next story slice: wave 79 open-sky fifty-seventh
(+3 plains / +4 windgrass, 504->513) + core/keepers
twenty-eighth (Items quests 326->334, chain-gated on
each giver's twenty-seventh from wave 77),
journal/chain 1543->1552.

## Retro 2026-12-22 10:46 MST (main 3a98e143 #782, since #775)
Metrics: 9 merges/2h (#771,#776-#783; #774 open story-wave78);
duplicates 0; direct-to-main 0; blocked 1 (CI workflow-scope
#780); flakes 1 unnamed (#783 rerun clean); known-reds new 0;
smoke floor 712->714 (=actual, ratchet+matrix audit verified
retro); kit 1289->1313 avg maxima 37248B/735->36926B/728
total 1899->1923; PLAN3 32/64->37/74; journal 1525 held;
server 550->552/0/2skip; selftest 731/0 lane-reported;
Multi ~82 held basis #779 merged-not-live; board held
Overall ~91 (102/100/72prov/100/80).
Checklist:
57. Orphan floor != orphan burn-down: COVERED_MIN=58 held
    (#780) while orphans 655->656 as b25 smoke landed
    lane-only (#781) -> new smoke PR names CI-wired or
    orphan +1; QA burns families down, raises floor per
    wire-in (smoke_exit_contract_smoke first).
58. Check token scope before planning workflow edits:
    #780 CI wiring rejected, push token lacks workflow
    scope -> audit is lane-run, never claim CI coverage
    beyond matrix count; scoped-token step stays queued
    in #780 entry for whoever holds one.
59. Unnamed flake = unknown, not flake: #783 first run
    "1 unnamed flaky failure", rerun 731/0 -> name the
    failing smoke in PR/coordination before rerun verdict
    (checklist 45); 2nd fail same name = known-red.
60. Scout coordination gap now 3/3 this window
    (#771/#777/#782, Ember 6/6) + Wave 80 gap unnamed
    -> automated PR audit (QA) remains only fix; scout
    numbering gaps named in next scout PR body.
Next retro: Story recount (journal 1525, last provisional
row); MP live-verify/schemas 012-015/two-browser; QA
PR-audit + orphan burn-down.

## QA claim 2026-12-22 (ember/qa-hud-chrome-batch-20261222)
Village Lite margin 1 (199/200, queued #760): HUD
slot/corner chrome canvas batch (dock ~45 runs,
corner 19). Census hud.gd canvas primitives, batch
dock/corner fills/borders via triangle arrays like
#760 minimap, painter order + labels preserved,
tighten ceilings to actuals, never raise; desktop
ceilings #755/#760 must hold. Files: scripts/hud.gd,
tools/draw_* smokes, ledger, coordination. Wave74
#761 (target-of-target) untouched. 2.5D unchanged.
QA result: HUD chrome batch landed. Dock slot frames
+ keycap chips + separator + 7 corner nine-patches
paint as triangle arrays on 3 Chrome layers; nodes
keep input/focus/icons/text. Paired --shot at
#782+patch (zoom +4 incl.): Lite village 199->173
(margin 27), orchard 181->155, roots 185->159,
fogwood 172->146; desktop -26 all spots. All 16 ceilings
tightened to actuals. Corner UVs normalized 0-1
(pixel UVs = invisible frames, caught in shot,
smoke-locked). Smokes draw_call_cull 514/0,
pixel_ui 17/0, selftest 0 failures.
Perf/QA 80 held (margin closed, no denominator
delta). Next QA: smoke-matrix orphan burn-down
(#780, exit-contract first) / PR-audit automation.

## Placement claim 2026-12-22 (ember/placement-bark-cavern-join-20261222)
Perf alternate queued in b30 result: bark_cavern_art
join. Nine bark rooms' code dressing (floor/walls/
pillars/archive/sanctuary/trader/entrances/cache/
inlays, 32-36 prims/room, 3 palette materials +
entrance stone/glow) joins per material like civic
#773 / ecology #756; colliders, labels, trader host,
habitat, ecology, thin PLAN3 untouched. Files:
scripts/bark_cavern_art.gd, new bark cavern join
smoke + shot, bark_caverns smoke child-count assert
if join lowers it, ledger floor, coordination.
Assets b25, QA HUD, story w78, MP untouched.
2.5D unchanged: same authored dressing, fewer draws.
Placement result: bark cavern art joined per material
in all nine rooms (hubs 32->5, archives 36->5, nests
27->5 meshes/room; earth/stone/light/entrance
stone/glow), entrance marker 3->2; colliders (4/room),
labels, trader host, habitat, ecology, thin PLAN3
untouched; shadow kept on (identical visuals),
visibility_range_end 58. Repaired bark_caverns smoke
shadow_cull mock (was 3 fails/13 SCRIPT ERROR on
main). Smokes bark_cavern_join 184/0, bark_caverns
121/0, bark_ecology 603/0, thin_room 11556/0,
selftest 731 PASS/0 failures/0 SCRIPT ERROR, shot
bark_cavern_join (seedroot/orrery/wickbun labelled).
Smoke floor 715->716. Inside 83/83 held, Placed 100
held. Next placement: PLAN3 10-GLB tier (lapis/sage/
aerie/celestial/convocation/gardens/proving/
windwright) or GLB record/furniture join.
## MP claim 2026-12-22 (ember/multiplayer-broadcast-filter-20261222)
Bell + encounter name broadcasts recipient filter (audit-ranked
next after #779): world_interactables/world_encounter broadcasts
naming an actor ignore mute/block/hidden/AOI. Files:
multiplayer/server/world_interactables.js, world_encounter.js
(+ shared filter helper if needed) + tests, coordination.
Wave83 #787 hud/world_presence untouched; story/assets/
placement/QA untouched. 2.5D unchanged.
MP result: bell + encounter name broadcasts filtered. Shared
recipient_filter.js (filtered/nameVisibleTo, world_social now
imports it): encounter hit/support/tactic drop for a viewer who
muted/blocked source (support: or target), nameless state still
syncs, hidden actor still named to AOI viewers (nameplate/nearby
parity, deliberate); bell participants redacted per viewer
(mute/block/hidden, self always named, participant_count true
total + bell UI count fix), bell state/event AOI-gated 28/34
hysteresis + entry resync, home-phase excluded. Covers living
mobs + Colossus via shared encounter. Tests: new
world_broadcast_filter 6; server 558 pass/0 fail/2 skip,
selftest 731 PASS/0 failures/0 SCRIPT ERROR, m28 bell smoke
PASS. Multi ~82% held merged-not-live (moderation/AOI parity,
no % move; Render Dec 18 build, schemas 012-015 + two-browser
still owed). Audit-ranked next MP: dungeon invite anti-grief
(open cooldown, decline rest, accept dedupe); guild
MOTD/event-post announce throttle.

## QA claim 2026-12-22 (ember/qa-orphan-batch-20261222)
Smoke-matrix orphan burn-down batch 1 (#780/#786 queue,
exit-contract first): checked-in QA batch manifest +
run_smokes --batch + audit batch-coverage ratchet
(separate from CI COVERED_MIN; workflow scope still
blocked, no fake CI claim). Run batch green, fix reds
at source. Files: tools/run_smokes.py,
tools/smoke_matrix_audit.py, tools/qa_batches/,
unit tests, coordination. Wave83 #787 untouched.
2.5D unchanged (QA tooling only).
QA result: orphan burn-down batch 1 landed. tools/qa_batches/
core_qa.txt (25 core QA/perf orphans, exit-contract first) +
run_smokes --batch + smoke_matrix_audit batch ratchet
(BATCH_MIN=25, counted separately from CI; COVERED_MIN
58->60 actual). Batch found 4 real reds, fixed at source:
(1) main_startup_load closure 408/369 over ceiling -- 47
room-kit hooks in interiors.gd preload()->load() lazy
(closure 362/323, ceilings tightened 385->370/345->331;
22 placement hook asserts updated, collider labels now
print want/got in 42 placement smokes); (2) qa_lite
desktop branch stale vs Dec22 54/36 clamp (updated,
range histogram printed; desktop 25/0, lite 26/0);
(3) hero census 85->84 tracked; (4) layers smoke skips
9 export-excluded crest alias .imports (untracked local
sidecars false-failed warm worktrees). Batch 25/25 pass
after fixes (first run 14/16, expanded 23/25), placement
b22 432/0 + b25 456/0 after warm import, unit 8+8,
selftest 0 failures/0 SCRIPT ERROR. Orphans 656, batch-
covered 25, unbatched 631. Next QA: batch 2 family
(wave/story or placement smokes) / PR-audit automation.

## Placement claim 2026-12-22 (ember/placement-thin-rooms-b31-20261222)
Thin-room batch 31 PLAN3 10-GLB tier five queued by bark
cavern join: lapis_hearth/sage_house/celestial_harbor/
hanging_gardens/convocation +2 second-instance area props
each, south corners (inner flanks hold b21/b23/b24 keeper
kits; south gaps left free for placement lane), no new
bytes. Files: thin_room_interior_props, thin smoke counts,
b31 shot, coordination. Assets b26 grandmaster/aerie,
story w79, MP, QA untouched. 2.5D unchanged.
Placement result: batch 31 PLAN3 five rooms +10 props
(lapis teacup shelf/apron rail, sage shawl frame/scarf
carousel, celestial lantern rack/bell lantern, gardens
herbarium baskets/herb rack, convocation feather ledger
desk/sky chart easel), south corners +-4.95,2.7 clear of
b21/b23/b24 inner-flank kits, PLAN/PLAN2, benches, spots;
no new bytes, joins room surface (no draw rise). Smoke
thin_room 11851/0, selftest 731 PASS/0 failures/0 SCRIPT
ERROR, shot thin_rooms_b31 (five rooms labelled). PLAN3
42/84, Inside 83/83, Placed 100 held. Next placement:
PLAN3 remaining 10-GLB tier (aerie_commons/windwright/
proving + library/palace) south corners, or GLB
record/furniture join alternate.
## Assets claim 2026-12-22 (ember/foundry-grandmaster-aerie-b26-20261222)
Foundry b26: cloudgrove_grandmaster (Grandmaster
Sanctum, grandmaster_trial) + cloudgrove_royal_aerie
(Royal Aerie, cloudgrove_royal), documented next
slice after b25 library/palace (#781). 12 NEW lean
props, 6 keeper props each, distinct from grandmaster
furnish (astral sigil/arch/beacons/reliquary + weapon
row north) and royal furnish (divans, lanterns,
tapestries, dispatch desk) and thin PLAN/PLAN2/PLAN3
rows (moonphase dial, wind chart rack, constellation
quiz, dissertation seal press, lecture bell, marginalia
lamp / guild banner, scholar perch, teacup shelf,
guestbook, meeting perch ring, chorling perch).
Inner-flank columns x +-2.6 only, z -0.85/0.2/1.9
(clear of PLAN3 z -1.9, gather spots z 0.8, south thin
pair z 3.85), wall/north/south gaps free for placement
lane; thin_room file untouched. Story wave79 #791,
MP/QA/placement files untouched.
Files: tools/build_grandmaster_aerie_interiors_b26.py,
art/models/grandmaster_aerie_interiors_b26/ (12 GLBs+
MANIFEST), scripts/grandmaster_aerie_b26_interior_props.gd,
one hook line in scripts/interiors.gd after b25 hook,
tools/grandmaster_aerie_b26_placement_smoke.gd,
tools/grandmaster_aerie_b26_rooms_shot.gd, docs/
GRANDMASTER_AERIE_INTERIORS_B26_KIT.md, ledger
(automated counts), coordination. Blank labels only,
weather fixed, no weather bells, 2.5D dressing,
streamed with room, no new lights.

## Assets b26 result 2026-12-22 (ember/foundry-grandmaster-aerie-b26-20261222)
Assets b26 result: 12 props built+placed, 6 each in
cloudgrove_grandmaster (blank trial rubric stand,
examination perch, blank art-form rack, blank star
chart table, wind-trial kite rack, candidate robe
stand) and cloudgrove_royal_aerie (ceremony perch,
feather mantle stand, blank commends register desk,
sky lantern stand, egg cradle nest, blank windscript
banner rack), inner columns x +-2.6 (grandmaster
z -0.85/0.2/1.9; royal z -0.75/0.2/1.9, first row
nudged clear of PLAN3 perch ring at z -1.9). Wall/
north/south gaps left free for placement lane. Avg
19.2KB/352 tris. Placement smoke 504/0, selftest
731 PASS/0 failures/0 SCRIPT ERROR. Ledger kit
1313->1325, total 1923->1935, smoke 716->717, avg
maxima 36926->36766B/728->724 tris.
Next: festival + skyroot pair (Cloudgrove art-kit
remainder; then citadel) / population audit;
willowmere six Hermes lane.
## Story claim 2026-12-22 (ember/story-wave79-opensky57-core28-20261222)
Wave 79: open-sky fifty-seventh asks (+3 plains /
+4 windgrass, 504->513, none repeats fifty-sixth door,
targets once) + core/keepers twenty-eighth (Items
quests 326->334, chain-gated on each giver's
twenty-seventh from wave 77), journal/chain
1543->1552. Files: scripts/ch5_open_sky_neighbours.gd,
scripts/items.gd, scripts/journal_waymarks.gd,
scripts/tests.gd, chain/journal/prior-wave smokes, new
wave79 smoke, quality ledger floor. 2.5D unchanged,
canon only, no mystery answered.
Story wave 79 result: open-sky fifty-seventh 504->513
(+3 plains / +4 windgrass, none repeats fifty-sixth
door, targets once) + core/keepers twenty-eighth
(Items quests 326->334, chain-gated on each giver's
twenty-seventh from wave 77), journal/chain
1543->1552 (17 new asks; core asks live in
Items.QUESTS outside the journal ledger). Coin
ceilings consciously raised in-PR (chain header):
errand issuance +5,877 (open-sky 649-657) -> 464,042
incl. start; Items.QUESTS +3,600 -> 92,580; one-time
asks, materials consumed, no repeatable faucet.
Smoke floor ratcheted to actual 717. Smokes wave79
1238/0, chain 70297/0 errands=1552 residents=97,
journal 17134/0, regressions wave27/30/33-78 all 0,
selftest 733 PASS failures 0, 0 SCRIPT ERROR.
Caveats: prior-wave current-total assertions updated
legitimately (journal 1543->1552, open-sky rows
504->513, Items quests 326->334, core givers 27->28
asks); wave78 again-talk now opens the fifty-seventh.
No deploy tag.
Next story slice: wave 80 open-sky fifty-eighth
(+1 plains wrap / +1 windgrass wrap, 513->522) +
hinterland twenty-ninth (252->261, third visits to
twenty-first-ask doors, chain-gated on each giver's
twenty-eighth from wave 78), journal/chain
1552->1570.


## Story claim 2026-12-22 (ember/story-wave80-opensky58-hinterland29-20261222)
Wave 80 (stacked on wave 79 PR #791): open-sky
fifty-eighth asks (+1 plains wrap / +1 windgrass wrap,
513->522, none repeats fifty-seventh door, targets
once) + hinterland twenty-ninth (252->261, third visits
to twenty-first-ask doors, chain-gated on each giver's
twenty-eighth from wave 78), journal/chain 1552->1570.
Files: scripts/ch5_open_sky_neighbours.gd,
scripts/hinterland_residents.gd,
scripts/journal_waymarks.gd, chain/journal/prior-wave
smokes, new wave80 smoke, quality ledger floor. 2.5D
unchanged, canon only, no mystery answered.
Story wave 80 result: open-sky fifty-eighth 513->522
(+1 plains wrap / +1 windgrass wrap, none repeats
fifty-seventh door, targets once) + hinterland
twenty-ninth (252->261, third visits to twenty-first-ask
doors, chain-gated on each giver's twenty-eighth from
wave 78), journal/chain 1552->1570 (18 new asks). Coin
ceilings consciously raised in-PR (chain header):
errand issuance +9,090 (open-sky 658-666 = 5,958;
hinterland 344-352 = 3,132) -> 473,132 incl. start;
per-errand cap 660 -> 666 (today's max); one-time asks,
materials consumed, no repeatable faucet. Smoke floor
ratcheted to actual 718. Smokes wave80 1977/0, chain
71073/0 errands=1570 residents=97, journal 17332/0,
regressions wave27/30/33-79 all 0, selftest 733 PASS
failures 0, 0 SCRIPT ERROR (after warm import).
Caveats: stacked on wave 79 PR #791, not merged; parent
lands #791 first, then retarget/rebase. Prior-wave
current-total assertions updated legitimately (journal
1552->1570, open-sky rows 513->522, hinterland rows
252->261); wave79 again-talk now opens the fifty-eighth;
wave78 hinterland exactly-once now expects twenty-ninth
offered. No deploy tag.
Next story slice: wave 81 open-sky fifty-ninth
(+2 plains / +2 windgrass, 522->531) + core/keepers
twenty-ninth (Items quests 334->342, chain-gated on
each giver's twenty-eighth from wave 79), journal/chain
1570->1579.

## Retro 2026-12-28 (main 42e2545f #837, gap audit since #784)
Metrics: 51 merges Dec 22-23 (#785-#837), then no main
merges Dec 24-27; duplicates 1 closed stacked (#797->
#798 same branch) + duplicate cherry-picks across
staging/main (#814/#815 twice in log); direct-to-main
0 counted (6 [deploy] releases via PR); blocked 0 new
named; flakes 1 unnamed-cause (#826); smoke floor
718->732 (=actual, +14 unratcheted); kit 1325 held
avg maxima 36766B/724 total 1935; journal 1525->1570
(wave78-80) + Dec 23 story slices uncounted; server
552->576/0/2skip; Multi ~82 held basis #789
merged-not-live (prod solo, online off); board held
Overall ~91 (102/100/72prov/100/80), no silent move.
Checklist:
61. Staging/promotion bypass: Dec 23 landed 25+ PRs
    via staging (#810-#837) with ZERO coordination
    entries; snapshot sat 55 PRs stale despite >20-PR
    fallback. Promotion/[deploy] PR refreshes snapshot
    + ledger floor, or names itself stale in body.
62. Smoke-floor lag at scale: floor 718 vs actual 732
    (+14) -- same-PR rule (checklist 12/35) does not
    reach staging lanes. Promotion gate: run
    quality_ratchet.py --json, floor=actual pre-deploy.
    (.uid sweep ebbd76af recurred checklist 10 too.)
63. Duplicate cherry-picks staging<->main (#814/#815
    commits twice; #797 stacked close/reopen #798):
    git cherry / patch-id check before re-landing a
    slice on the other branch; stacked PRs retarget,
    never close+reopen same branch unnamed.
64. Unnamed flake recurred in two-client walk (#826:
    3 invite fails, cause not established, 14 passes
    after): save first-fail log + name step before
    rerun verdict (checklist 59); unknown != flake.
65. Ceiling raises in release bodies need ledger
    history: boot 9->9.25MiB (#834) + Lite start
    81->131 (#836) met budget but spent margin with
    no ledger entry (rules 8/20): conscious raise =
    math + history entry + paired shot, same PR.
Next retro: story recount (Dec 23 slices + journal
1570, last provisional row); MP server deploy +
prod two-browser (soloQA flip is owner call);
#809 recovery; QA PR-audit + orphan batch 2.
Next story slice: wave 81 open-sky fifty-ninth
(+2 plains / +2 windgrass, 522->531) + core/keepers
twenty-ninth (Items quests 334->342, chain-gated on
each giver's twenty-eighth from wave 79), journal/chain
1570->1579.

## Placement claim 2026-12-28 (ember/placement-thin-rooms-b32-20261228)
Thin-room batch 32 PLAN3 remaining 10-GLB tier five queued
by b31 (#794): cloudgrove_aerie_commons /
cloudgrove_windwright_exchange / cloudgrove_proving /
cloudgrove_forbidden_library / cloudgrove_eternal_palace
+2 second-instance area props each, south corners
(+-4.95,2.7; inner flanks hold b22/b24/b25 keeper kits,
south gaps left free for placement lane), no new bytes.
Files: thin_room_interior_props, thin smoke counts, b32
shot, coordination. Open PRs #838/#839/#840 (media split /
saga cert / desktop) + MP/QA lanes untouched. 2.5D
unchanged: picture-book room dressing, authored camera.
Placement result: batch 32 PLAN3 last five +10 props
(aerie guild banner stand/owl perch cluster, windwright
rope splice bench/kite calibration frame, proving
marginalia lamp/inkwell refill, library scroll endcap
sorter/ink grinding mill, palace gilding leaf press/
student satchel rack), south corners +-4.95,2.7 clear of
b22/b24/b25 inner-flank kits, PLAN/PLAN2, spots, entry
corridor, proving/palace beacons; no new bytes, joins
room surface (no draw rise). Smoke thin_room 12166/0,
selftest 733 PASS/0 failures/0 SCRIPT ERROR, shot
thin_rooms_b32 (five rooms labelled). PLAN3 47/94,
10-GLB tier complete, Inside 83/83, Placed 100 held.
Next placement: PLAN3 next tier audit (26 PLAN rooms
remain) or GLB record/furniture join alternate.

## QA claim 2026-12-28 (ember/qa-orphan-batch2-20261228)
C04.6 orphan burn-down batch 2: tools/qa_batches/
save_stream_qa.txt (+9 save/stream/payload/input smokes,
batch-covered 25->34, BATCH_MIN ratcheted), COVERED_MIN
60->67 (coverage landed on main unratcheted), and
streamed_join_smoke stale repair: gather prims expect
clamp end 36/margin 0 (Dec 23 phone fix 1345db68; was
30+6), willowmere ceiling 459->472 (measured 467 after
Dec 23 main-path content). Files: batch manifest,
tools/smoke_matrix_audit.py, tools/streamed_join_smoke.gd.
Excluded orphans documented in batch header (combat UI
save trait, renaissance input, flag-needing raw_load /
underroot_stream_geometry). No overlap with #838/#839/#840.
2.5D unchanged (test-only slice).
## Multiplayer claim 2026-12-28 (ember/multiplayer-report-store-20261228)
Report-flow hardening (queued after #597): shared in-memory report
store across instances (was per-instance, lost on retire), dedupe
same reporter->target within 10min, server-captured recent-chat
context attached to each report (client-supplied context ignored),
bounded store, ops session_reports counts the shared store once.
Server-only: world_social.js, world_presence.js stats/wiring,
world_moderation tests. No schema, no client files (#809 claims
world_presence.gd/world_social_ui.gd), no production flag/deploy.
Correction same claim: report-flow hardening already landed #601
(local main checkout was stale vs origin/main). Slice pivots to
audit-ranked next MP after broadcast-filter: dungeon invite
anti-grief (open cooldown after invite-phase decline/leave,
decline rest vs roster, accept dedupe no rebroadcast).
Files: multiplayer/server/world_dungeons.js + m31 tests,
coordination. Branch renamed ember/multiplayer-dungeon-invite-
antigrief-20261228. No schema/client/production change.
MP result: dungeon invite anti-grief landed. Invite-phase
leave/decline (incl. opener self-leave and character switch)
rests the opener's next dungeon_open 30s and the decliner
against the whole roster (opener rotation inside the party
cannot bypass; new party/strangers unaffected), error
dungeon_invite_cooldown; repeat dungeon_accept answers only
the sender, no party rebroadcast. Invite expiry (full TTL)
and started/completed runs carry no rest. Tests: m31 +2
(decline rest/rotation/accept dedupe, expiry free/self-leave
rests); server 578 pass/0 fail/2 skip, selftest 733 PASS/
0 failures/0 SCRIPT ERROR. Multi ~82% held merged-not-live
basis #779 (anti-grief parity, no % move; live deploy/schemas
012-015/two-browser still owed, not claimed). Next MP: guild
MOTD/event-post announce throttle (audit-ranked after #779).
Note: PR #842 squash-merged to staging (repo default base);
this PR lands the identical slice on main. Future lane PRs:
gh pr create --base main explicitly.

## Story claim 2026-12-28 (ember/story-wave81-opensky59-core29-20261228)
Wave 81: open-sky fifty-ninth asks (+2 plains /
+2 windgrass, 522->531, none repeats fifty-eighth door,
targets once) + core/keepers twenty-ninth (Items
quests 334->342, chain-gated on each giver's
twenty-eighth from wave 79), journal/chain
1570->1579. Files: scripts/ch5_open_sky_neighbours.gd,
scripts/items.gd, scripts/journal_waymarks.gd,
scripts/tests.gd, chain/journal/prior-wave smokes, new
wave81 smoke, quality ledger floor. 2.5D unchanged,
canon only, no mystery answered.
Story wave 81 result: open-sky fifty-ninth 522->531
(+2 plains / +2 windgrass, none repeats fifty-eighth
door, targets once) + core/keepers twenty-ninth
(Items quests 334->342, chain-gated on each giver's
twenty-eighth from wave 79), journal/chain
1570->1579 (17 new asks; core asks live in
Items.QUESTS outside the journal ledger). Coin
ceilings consciously raised in-PR (chain header):
errand issuance +6,039 (open-sky 667-675) -> 479,171
incl. start; Items.QUESTS +3,680 -> 96,260; per-errand
cap 666 -> 675; one-time asks, materials consumed, no
repeatable faucet. Smoke files 733 actual. Smokes
wave81 1256/0, chain 71485/0 errands=1579
residents=97, journal 17431/0, regressions
wave27/30/33-80 all 0, selftest 735 PASS failures 0,
0 SCRIPT ERROR. Caveats: prior-wave current-total
assertions updated legitimately (journal 1570->1579,
open-sky rows 522->531, Items quests 334->342, core
givers 28->29 asks); wave80 again-talk now opens the
fifty-ninth. No deploy tag.
Next story slice: wave 82 open-sky sixtieth
(+3 plains / +3 windgrass, 531->540) + hinterland
thirtieth (261->270, third visits to twenty-second-ask
doors, chain-gated on each giver's twenty-ninth from
wave 80), journal/chain 1579->1597.
## Multiplayer claim 2026-12-28 (ember/multiplayer-guild-announce-throttle-20261228)
Guild MOTD/event-post announce throttle (queued after #844):
officer MOTD set and event post broadcast guild-wide on the
600ms generic social cooldown, with a DB update + activity
row per MOTD set; cancel/repost resets event announce.
Server-only: world_social_repository.js (per-guild announce
throttle + MOTD set cooldown, bounded in-memory, no schema),
world_social_controller.js broadcast gate, guild motd/event
tests, coordination. No client files (#809 claims
world_presence.gd), no production flag/deploy. 2.5D unchanged.
MP result: guild announce throttle landed. Audit: only brake
was the 600ms per-connection social gate -- one officer
could broadcast MOTD ~100x/min (DB update + activity row
each, 30-row log evicted in <30 sets), any member ~50
event announces/min via cancel/repost, officer could ping
same RSVPs once per board event. Now per-guild bounded
in-memory gates (restart clears, no schema): MOTD set/clear
60s (guild_motd_cooldown, stored text always matches last
broadcast; identical re-set silent no-op, no write/activity/
broadcast), event post announce 30s (post still lands,
poster told it posted quietly; hidden poster never consumes
the gate), remind per-sender 60s beside per-event 30min.
Rotation/reconnect cannot bypass (guild-scoped, repository).
Tests: +3 (motd cooldown/rotation/no-op, event announce
cancel-repost/rotation, remind sender gate); server 581
pass/0 fail/2 skip, selftest 0 failures/0 SCRIPT ERROR.
Multi ~82% held merged-not-live (anti-grief parity, no %
move; live deploy/schemas 012-015/two-browser still owed).
Next MP: broadcast blockedIds session-shield parity +
hidden-setter MOTD announce (audit residuals); client
guild_motd_cooldown string after #809 frees world_presence.gd.

## Assets claim 2026-12-28 (ember/foundry-festival-skyroot-b27-20261228)
Foundry b27 festival + skyroot interiors: 6 NEW lean
keeper props each built + placed in-room same PR in
cloudgrove_wind_festival (Festival of the Winds) +
cloudgrove_skyroot_archive (Skyroot Memory Archive),
documented next slice after b26 (#795; Cloudgrove
art-kit remainder, then citadel). Kit
art/models/festival_skyroot_interiors_b27/; inner-flank
columns x +-2.6, z -0.85/0.2/1.9 (b26 pattern),
wall/north/south gaps left for placement lane; thin
PLAN/PLAN2/PLAN3 + furnish + spots audited clear.
Files: tools/build_festival_skyroot_interiors_b27.py,
scripts/festival_skyroot_b27_interior_props.gd, one
hook line in scripts/interiors.gd after b26,
tools/festival_skyroot_b27_placement_smoke.gd,
tools/festival_skyroot_b27_rooms_shot.gd,
docs/FESTIVAL_SKYROOT_INTERIORS_B27_KIT.md, quality
ledger automated counts. Blank labels only, no
weather bells, no mystery answered. 2.5D set
dressing, streamed with room, no new lights.
Assets b27 result: festival + skyroot interiors
landed in-PR. 12 keeper props built + placed, 6 each
in cloudgrove_wind_festival (ribbon spool rack,
kite-tail bench, feast tray stand, blank songsheet
stand, perch garland frame, token basket table) and
cloudgrove_skyroot_archive (root ring stand, blank
survey cord table, resonator tuning bench, blank
bark rubbing frame, seed vial cabinet, memory
thread loom); inner-flank x +-2.6, skyroot z
-0.85/0.2/1.9, festival south row z 2.15 nudged
clear of benches at x +-4, z 1.4 (wide token table
at z 1.9 would clip bench corner), wall/north/south
gaps left free for placement lane. Avg 19.0KB/357
tris, streamed with room, holders bake into room
surface (#654), no net new draws, no new lights.
Placement smoke 498/0, selftest 735 PASS/0
failures/0 SCRIPT ERROR, ratchet holds (kit
1325->1337, total 1935->1947, smoke 732->734, kit
avg maxima 36766->36606B / 724->721 tris). Blank
labels only, no weather bells, no mystery answered.
Next assets slice: citadel pair (Cloudgrove art-kit
remainder) / population audit.

## QA claim 2026-12-28 (ember/qa-orphan-batch3-20261228)
Orphan batch 3 queued by batch 2 (#845): the 8 template
*_story_assets_smoke (cloudgrove / great_plains /
orchard_boughs / rimeshelf / stormcrown / underroot /
weeping_roots / willowmere) into
tools/qa_batches/story_assets_qa.txt, BATCH_MIN 34->42.
Files: qa_batches/story_assets_qa.txt,
smoke_matrix_audit.py floors/history, coordination.
Open PRs #838/#839/#840/#809 checked, no overlap.
QA batch 3 result: story_assets_qa.txt landed, 8/8
template story-assets smokes pass (720 checks, 0
failures; Dec 18 GLB pack preserved manifest geometry,
no repairs), BATCH_MIN 34->42, batch-covered 42/734,
unbatched orphans 633->625, audit PASS, unit 8/8,
ratchet holds (smoke floor 734=actual), selftest
735 PASS/0 failures/0 SCRIPT ERROR (manual-input
flake once, clean rerun). 2.5D drift: none (QA only).
Next QA: world_dungeon_ui _process 0.1s gate (audit
2026-12-28: safe, mirrors world_home_ui 0.125s;
m31_dungeon_ui_smoke orphan + gate assertion), then
orphan batch 4.

## Multiplayer claim 2026-12-28 (ember/multiplayer-broadcast-shield-20261228)
Broadcast blockedIds session-shield parity + hidden-setter MOTD
announce (queued residuals after #847). Audit: controller guild
broadcasts (event post/remind, guild chat, MOTD announce) check
session muted + durable blocked/muted accounts but NOT session
blockedIds, so a session-only block shield (hidden/offline target,
#758/#768) does not stop that peer's guild broadcasts, unlike
chat/history via recipient_filter.filtered. Fix: route all four
through recipient_filter. Hidden officer setting MOTD is named in
announce/read/state `by` despite show_presence=false; blank `by`
for other readers while setter hidden (text still reaches guild,
client already renders empty by). Server-only:
world_social_controller.js, world_social_repository.js, guild
motd/events/chat tests, coordination. No client files (#809),
no schema, no production flag/deploy. 2.5D unchanged.
MP result: broadcast shield parity + hidden-setter MOTD landed.
All four controller guild broadcasts (event post/remind, guild
chat, MOTD announce) plus guild presence (world_mail, which also
missed session mute) now route through recipient_filter.filtered
(session muted + blockedIds shield + durable account sets,
same-account echo preserved). Hidden officer's MOTD text still
reaches the guild but `by` is blank for other readers in
announce/read/login/state (setter sees own name, told announce is
unnamed; client already renders empty by); state() also now
hides MOTD text/by from a durable muter/blocker of the setter,
matching guildMotd(). Design note: audit alternative was full
event-style hiding (text withheld, gate unconsumed); kept text
delivery as guild business, name/presence leak closed. Tests:
+2 (motd shield+hidden setter, events shield), mail presence +
state assertions extended; server 583 pass/0 fail/2 skip,
selftest 735 PASS/0 failures/0 SCRIPT ERROR. Multi ~82% held
merged-not-live (moderation parity, no % move; live deploy/
schemas 012-015/two-browser still owed). Next MP: duel/economy/
party inviteFiltered blockedIds parity (same hand-rolled filter
in world_duel/world_economy_controller/world_parties); client
guild_motd_cooldown string after #809 frees world_presence.gd.

## Retro 2026-12-28 02:46 MST (main e5c629a3 #850, since #841)
Metrics: 8 merges/2h (#843-#850); duplicates 1
wrong-base (#842 staging -> #844 main reland);
direct-to-main 0; blocked/timeout 0 named; flakes
1 named x2 (manual input cancels follow #846/#849);
coordination entries 7/8 (#848 missing); smoke
floor 732->734 (=actual, self-ratcheted); kit
1325->1337 avg maxima 36766B/724->36606B/721 total
1935->1947; PLAN3 42/84->47/94; journal 1570->1579;
server 576->583/0/2skip; matrix COVERED 60->67
BATCH 25->42 orphans 625 unbatched; board held
Overall ~91 (102/100/72prov/100/80), Multi ~82
basis #789 merged-not-live. Ratchet --json holds
regressions [], smoke_matrix_audit PASS (retro-run).
Checklist:
66. Wrong-base duplicate: gh pr create defaulted
    to staging (#842 merged there, relanded #844).
    Always `gh pr create --base main` explicit and
    verify baseRefName==main before merge; a slice
    on staging is not on main (checklist 61/63).
67. Named flake twice = known-red, not "known
    flake": manual-input failed #846 + #849, clean
    reruns. Snapshot known-red w/ QA owner until
    root-caused (checklist 45/59 trigger hit).
68. Excluded-from-batch FAIL = known-red: #845
    header excludes combat_expansion_ui_save +
    renaissance_input (both FAIL) with no owner/
    expiry. Batch exclusion names owner+next slice
    or it silently becomes permanent orphan-red.
69. Same-PR ratchet works on main lanes (#848
    floor 732->734=actual, kit maxima tightened)
    vs staging lag +14 last retro -- keep floor/
    maxima in the wave PR; #848 still missed its
    coordination entry (7/8, checklist 42 stands).
70. Hand-rolled filter parity: guild broadcasts
    omitted session blockedIds until #850 routed
    all through recipient_filter.filtered; audit
    siblings for hand-rolled mute/block checks
    (duel/economy/party inviteFiltered queued MP).
    Ceiling raises #845 willowmere mesh 459->472
    + #846 coin ceilings had body math, no ledger
    history (checklist 65 recurred, smaller scale).
Next retro: story recount (journal 1579 + Dec 23
slices, last provisional row); QA manual-input +
excluded orphans; MP deploy/two-browser; #809.

## Story claim 2026-12-28 (ember/story-wave82-opensky60-hinterland30-20261228)
Wave 82: open-sky sixtieth asks (+3 plains /
+3 windgrass, 531->540, none repeats fifty-ninth door,
targets once) + hinterland thirtieth (261->270, third
visits to twenty-second-ask doors, chain-gated on each
giver's twenty-ninth from wave 80), journal/chain
1579->1597. Files: scripts/ch5_open_sky_neighbours.gd,
scripts/hinterland_residents.gd,
scripts/journal_waymarks.gd, chain/journal/prior-wave
smokes, new wave82 smoke, quality ledger floor. 2.5D
unchanged, canon only, no mystery answered.
Story wave 82 result: open-sky sixtieth 531->540
(+3 plains / +3 windgrass, none repeats fifty-ninth
door, targets once) + hinterland thirtieth 261->270
(third visits to twenty-second-ask doors, chain-gated
on each giver's twenty-ninth from wave 80),
journal/chain 1579->1597 (18 new asks). Coin ceilings
consciously raised in-PR (chain header): errand
issuance +9,333 (open-sky 676-684 = 6,120; hinterland
353-361 = 3,213) -> 488,504 incl. start; per-errand
cap 675 -> 684; one-time asks, materials consumed, no
repeatable faucet. Smoke files 735 actual (ledger
floor 734 -> 735). Smokes wave82 2005/0, chain
72261/0 errands=1597 residents=97, journal 17629/0,
regressions wave27/30/33-81 all 0, selftest 735 PASS
failures 0, 0 SCRIPT ERROR (manual-input flake passed
clean first run). Caveats: prior-wave current-total
assertions updated legitimately (journal 1579->1597,
open-sky rows 531->540, hinterland rows 261->270);
wave81 again-talk now opens the sixtieth, wave80
hinterland exactly-once now expects thirtieth offered.
No deploy tag.
Next story slice: wave 83 open-sky sixty-first
(+4 plains / +4 windgrass, 540->549) + core/keepers
thirtieth (Items quests 342->350, chain-gated on each
giver's twenty-ninth from wave 81), journal/chain
1597->1606.
## Assets claim 2026-12-28 (ember/foundry-citadel-aether-b28-20261228)
Foundry b28 citadel + aether interiors: 6 NEW lean
keeper props each built + placed in-room same PR in
cloudgrove_forgotten_citadel (Forgotten Citadel, last
Cloudgrove art-kit remainder room after b27 #848) +
aether_windhouse (Aetherfern Windhouse, thinnest
non-Willowmere room by keeper-kit audit; willowmere
six stays Hermes lane). Kit
art/models/citadel_aether_interiors_b28/; inner-flank
columns x +-2.6, z -0.85/0.2/1.9 (b27 pattern),
wall/north/south gaps left for placement lane; thin
PLAN/PLAN2/PLAN3 + furnish + spots audited clear.
Files: tools/build_citadel_aether_interiors_b28.py,
scripts/citadel_aether_b28_interior_props.gd, one
hook line in scripts/interiors.gd after b27,
tools/citadel_aether_b28_placement_smoke.gd,
tools/citadel_aether_b28_rooms_shot.gd,
docs/CITADEL_AETHER_INTERIORS_B28_KIT.md, quality
ledger automated counts. Blank labels only, no
weather bells, no mystery answered. 2.5D set
dressing, streamed with room, no new lights.
Assets b28 result: citadel + aether interiors
landed in-PR. 12 keeper props built + placed, 6 each
in cloudgrove_forgotten_citadel (anchor chain winch,
blank warden roster stand, driftglass sorting tray,
rope-bridge splice bench, sky-anchor counterweight
rack, blank survey seal cabinet) and aether_windhouse
(fern frond press, blank gust log desk, sail patch
stitching frame, copper vane blade rack, seed-pod
sorting bench, chime-tube tuning stand); inner-flank
x +-2.6, z -0.85/0.2/1.9 both rooms, wall/north/
south gaps left free for placement lane. Avg
18.6KB/360 tris, streamed with room, holders bake
into room surface (#654), no net new draws, no new
lights. Placement smoke 456/0, selftest 0
failures/0 SCRIPT ERROR, ratchet holds (kit
1337->1349, total 1947->1959, smoke 735->736, kit
avg maxima 36606->36446B / 721->718 tris). Blank
labels only, no weather bells, no mystery answered.
Cloudgrove art-kit remainder now closed.
Next assets slice: starweft_lens + nimbus_camp pair
(next thinnest non-Willowmere) / population audit.
## Multiplayer claim 2026-12-28 (ember/multiplayer-invite-shield-parity-20261228)
Checklist 70 follow-up: duel/economy(trade+commission)/party invite
filters are hand-rolled and omit session blockedIds (the shield a
block lands as when the target was hidden/fabricated, #758); if that
player unhides in-session their invites still pop. Route duel,
economy, party, and meet invite filters through
recipient_filter.filtered (both directions + presence), tests for
blockedIds parity per surface. Server-only, no schema/deploy. 2.5D
unchanged.
Multiplayer invite-shield parity result: duel, economy
(trade+commission), party (invite/accept + ping/banner/loot/
marker/ready-check recipient filtering), meet, and chat_history
now all route through recipient_filter.filtered; session
blockedIds shield (block landed while target hidden/home, #758)
stops invites/popups both directions and at accept revalidation,
generic refusal, target hears nothing. blockedIds rows added to
duel/trade/commission/party-invite matrices + party ping case.
Server 583/0/2skip, targeted 30/0, selftest 735 PASS/0 failures/
0 SCRIPT ERROR. Multi ~82% held merged-not-live (moderation
parity, no % move; deploy/two-browser/schemas still owed).
Audit-ranked next MP: async solicitation parity — friend/guild
handle invites ignore durable mute (repository mutate checks
block only), mail_send ignores online recipient session shields;
then roster/friends presence pull views, marker offline-setter
byAccountId, guild pull-view session shields.

## Story claim 2026-12-28 (ember/story-wave83-opensky61-core30-20261228)
Wave 83: open-sky sixty-first asks (+1 plains wrap /
+4 windgrass, 540->549, none repeats sixtieth door,
targets once) + core/keepers thirtieth (Items
quests 342->350, chain-gated on each giver's
twenty-ninth from wave 81), journal/chain
1597->1606. Files: scripts/ch5_open_sky_neighbours.gd,
scripts/items.gd, scripts/journal_waymarks.gd,
scripts/tests.gd, chain/journal/prior-wave smokes, new
wave83 smoke, quality ledger floor. 2.5D unchanged,
canon only, no mystery answered.
Story wave 83 result: open-sky sixty-first 540->549
(+1 plains wrap / +4 windgrass, none repeats sixtieth
door, targets once) + core/keepers thirtieth
(Items quests 342->350, chain-gated on each giver's
twenty-ninth from wave 81), journal/chain
1597->1606 (17 new asks; core asks live in
Items.QUESTS outside the journal ledger). Coin
ceilings consciously raised in-PR (chain header):
errand issuance +6,201 (open-sky 685-693) -> 494,705
incl. start; Items.QUESTS +3,760 -> 100,020; per-errand
cap 684 -> 693; one-time asks, materials consumed, no
repeatable faucet. Smoke files 737 actual (ledger
floor 736 -> 737 after rebase onto #853). Smokes
wave83 1274/0, chain 72673/0 errands=1606
residents=97, journal 17728/0, regressions
wave27/30/33-82 all 0, selftest 737 PASS failures 0,
0 SCRIPT ERROR (key gates re-verified post-rebase).
Caveats: prior-wave current-total assertions updated
legitimately (journal 1597->1606, open-sky rows
540->549, Items quests 342->350, core givers 29->30
asks); wave82 again-talk now opens the sixty-first.
Rotation note: plains offsets cycle +1/+2/+3 (no +4,
would be self-door), windgrass +1..+4; the wave 82
next-slice line's +4/+4 shorthand was not followed.
No deploy tag.
Next story slice: wave 84 open-sky sixty-second
(+2 plains / +1 windgrass wrap, 549->558) + hinterland
thirty-first (270->279, third visits to
twenty-third-ask doors, chain-gated on each giver's
thirtieth from wave 82), journal/chain 1606->1624.
## QA claim 2026-12-28 (ember/qa-knownred-20261228)
Known-red trio (retro #851 checklist 67/68): manual-input
follow flake root-cause + 2 excluded failing orphans
(combat_expansion_ui_save, renaissance_input) repaired
and added to save_stream_qa batch (BATCH_MIN 42->44).
Files: scripts/tests.gd, tools/combat_expansion_ui_save_smoke.gd,
tools/renaissance_input_smoke.gd, tools/qa_batches/save_stream_qa.txt,
tools/smoke_matrix_audit.py. 2.5D unchanged, QA only.
QA known-red trio result: all three root-caused test-side,
no production change. (1) Manual-input follow flake:
frames() awaits process_frame but cancel runs in player
_physics_process; headless process frames can spin inside
one physics interval (#846/#849). New physics_frames()
helper at the 3 physics-dependent checks (manual cancels
auto-run, follow ends absent, manual cancels follow);
pause check stays process-frame (game._process clears).
Fake nearby peer seeded so follow can only end via manual
input (absent peer self-terminated on any tick) + new
"follow holds while nearby" check. (2)
combat_expansion_ui_save: extras grew lvl70/90 traits
(9a1a092f) bought at hardcoded 40; now bought at unlock
level, counts 14->16/class, 70->80 total. (3)
renaissance_input: touch a/q cast deferred to release
since hold-inspect #660; smoke asserted cooldown on
press, now pins deferred-on-press then cast-on-release
with stick held. Both smokes join save_stream_qa batch
(11/11 pass), BATCH_MIN 42->44, matrix audit PASS
(batch 44/44, orphans 625 unbatched), unit 8/8,
selftest 736 PASS/0 failures/0 SCRIPT ERROR.
2.5D drift: none (QA only).
Next QA: world_dungeon_ui _process 0.1s gate +
m31_dungeon_ui_smoke batch assertion (audit done
2026-12-28: refresh_elapsed mirror, sentinel test),
then orphan batch 4.

## Placement claim 2026-12-28 (ember/placement-thin-rooms-b33-20261228)
Thin-room batch 33 PLAN3 next tier five (10-GLB tier
complete #843; 26 PLAN rooms remain): dewdrift /
cloudbell / driftglass / moonweave_reading /
silverwind_herbarium +2 second-instance area props
each, south-corner / side gaps clear of PLAN/PLAN2
pairs and b10/b11/b12/b15 keeper kits. Files:
scripts/thin_room_interior_props.gd, thin smoke,
new b33 shot, coordination. Assets b29
starweft/nimbus, story/MP/QA untouched. 2.5D
unchanged: picture-book room dressing, authored camera.
Placement result: batch 33 PLAN3 next tier five +10 props
(dewdrift mist bench/watering stand, cloudbell lecture
bell/tide bell frame, driftglass map tubes/disputed
ledger shelf, moonweave marginalia lamp/volume cradle,
silverwind herb rack/herb drying rack), inner flanks
clear of PLAN/PLAN2, keeper kits, beds/stacks/bells,
spots and entry corridor; no new bytes, joins room
surface (no draw rise). Smoke thin_room 12475/0,
selftest 0 failures, shot thin_rooms_b33 (five rooms
labelled). PLAN3 52/104, Inside 83/83, Placed 100 held.
Next placement: PLAN3 remaining 21 PLAN rooms
(smithy/perch/kitefen/zephyr/store tier) or GLB
record/furniture join alternate.

## Multiplayer claim 2026-12-28 (ember/multiplayer-async-shield-20261228)
Async solicitation parity (audit-ranked next after #854):
friend/guild handle invites + accept revalidation honour
durable mute either direction in repository mutate (was
block only; id path already meetFiltered), generic
social_target_unavailable; mail_send honours online
recipient session shields (muted/blockedIds via
recipient_filter) with silent swallow + identical ack.
Files: multiplayer/server/world_social_repository.js,
world_mail.js, tests, coordination. Server-only, no
schema/deploy. 2.5D unchanged.
Async-shield result: handle friend_request/guild_invite
now refuse generically (social_target_unavailable) when
either account durably muted the other (mutedEither,
schema-012 probe-and-degrade outside tx abort; creation
gate only -- accept is explicit consent, pre-existing
invites/pull-views remain queued). mail_send silently
swallows when any online session of the recipient
account session-shielded the sender (muted/blockedIds
via recipient_filter, all sessions scanned; hidden
presence alone still receives, directional). New
test/world_async_shield 4/4; affected suites 49/0;
full server 586 pass/2skip (pre-refinement, targeted
re-verified after); selftest 738 PASS/0 failures.
Multi ~82% held merged-not-live (moderation parity,
no % move; deploy/two-browser/schemas still owed).
Audit-ranked next MP: roster/friends presence pull
views, marker offline-setter byAccountId, guild
pull-view session shields.

## Retro 2026-12-28 04:46 MST (main 3245495a #858, since #851)
Metrics: 7 merges/2h (#852-#858); duplicates 0;
direct-to-main 0; blocked/timeout 0; flakes 0 new
(known-red trio cleared #856); coordination 7/7;
smoke floor 734->737 (=actual, self-ratcheted);
kit 1337->1349 avg maxima 36606B/721->36446B/718
total 1947->1959; PLAN3 47/94->52/104; journal
1579->1606; server 583->586/0/2skip; matrix
COVERED 67 held BATCH 42->44 orphans 625->626
unbatched; board held Overall ~91 (102/100/72prov/
100/80), Multi ~82 basis #789 merged-not-live.
Ratchet --json holds regressions [], smoke_matrix
audit PASS (retro-run).
Checklist:
71. Known-red queue validated end-to-end: retro
    named trio #851, QA claimed and cleared all 3
    next window #856 (checklist 67/68). Keep
    owner+expiry; clearing != % move (Perf/QA 80).
72. Frame mismatch = flake factory: manual-input
    checks awaited process_frame for physics-
    process logic, headless frames spin inside one
    physics interval (#856). Await the frame the
    subsystem runs in; seed fakes so the check can
    only pass via the mechanism under test.
73. Shield-parity audit chain compounds: #850 ->
    #854 invites -> #858 async (durable mute on
    handle invites, session shields swallow mail,
    identical ack). Each PR ranks the next surface;
    creation-gate only, accept = explicit consent.
    Remaining: pull-views (roster/guild/marker).
74. Ember-lane hygiene held full window: coord
    7/7 + same-PR floor/maxima 3/3 (checklist
    42/69). Automated PR audit still owed for
    studio/staging lanes (checklist 61), not Ember.
75. Orphan burn-down must outrun smoke creation:
    batch +2 (#856) but new smokes +3 lane-only,
    unbatched 625->626. New smoke joins its family
    batch same PR when one exists, else names
    orphan+1 (checklist 57). Coin-ceiling raises
    #852/#855 again body-math only, no ledger
    history (checklist 65, 3rd recurrence).
Next retro: story recount (journal 1606 + Dec 23
slices, last provisional row); QA batch 4 (must
beat +3/window); MP pull-view parity + deploy/
two-browser; #809 recovery.
## Assets claim 2026-12-28 (ember/foundry-starweft-nimbus-b29-20261228)
Foundry b29 starweft + nimbus interiors: 6 NEW lean
keeper props each built + placed in-room same PR in
starweft_lens (Starweft Lens Tower, Vesper sky
observer) + nimbus_camp (Nimbus Wayfarer's Camp,
Lark cartographer), next thinnest non-Willowmere
pair queued by b28 (#853); willowmere untouched
(Hermes lane). Kit
art/models/starweft_nimbus_interiors_b29/;
inner-flank x +-2.6, z -0.85/0.2/1.9 west both
rooms; starweft east-north narrow rack (2.3,-0.55)
clear of observatory lens (3.7,-1.7); nimbus east
rows z -0.25/1.3/2.9 clear of home table (2.8,-1.2)
and sky-rootway grate (3,2.15); wall/north/south
gaps left for placement lane; b2/b5/b9/b10 kits,
furnish, resident (-3.55,2.65) + spots audited.
Files: tools/build_starweft_nimbus_interiors_b29.py,
scripts/starweft_nimbus_b29_interior_props.gd, one
hook line in scripts/interiors.gd after b28,
tools/starweft_nimbus_b29_placement_smoke.gd,
tools/starweft_nimbus_b29_rooms_shot.gd,
docs/STARWEFT_NIMBUS_INTERIORS_B29_KIT.md, quality
ledger automated counts. Blank labels only, no
weather bells, no mystery answered. 2.5D set
dressing, streamed with room, no new lights.
Assets b29 result: starweft + nimbus interiors
landed in-PR. 12 keeper props built + placed, 6 each
in starweft_lens (meridian sighting frame, blank
star atlas cabinet, lens hood storage rack, brass
eyepiece case bench, star-thread weaving loom,
celestial globe cradle stand) and nimbus_camp
(blank itinerary board stand, tent canvas patch
frame, wayfarer cloak airing rack, route cord
measuring bench, blank waypoint letter box,
sun-shadow sighting staff rack); inner-flank
x +-2.6 z -0.85/0.2/1.9 west, starweft east-north
narrow rack (2.3,-0.55) clear of observatory lens,
nimbus east rows z -0.25/1.3/2.9 clear of home
table + sky-rootway grate, wall/north/south gaps
left free for placement lane. Avg 18.1KB/339 tris,
streamed with room, holders bake into room surface
(#654), no net new draws, no new lights. Placement
smoke 546/0, selftest 738 PASS failures 0,
0 SCRIPT ERROR, ratchet holds (kit 1349->1361,
total 1959->1971, smoke 737->738, kit avg maxima
36446->36285B / 718->715 tris). Blank labels only,
no weather bells, no mystery answered.
Next assets slice: population audit / next thinnest
non-Willowmere pair.

## QA claim 2026-12-28 (ember/qa-dungeon-ui-gate-20261228)
world_dungeon_ui _process 0.1s refresh gate (queued
2026-12-28 known-red trio next-QA line) +
m31_dungeon_ui_smoke sentinel + batch assertion.
Files: scripts/world_dungeon_ui.gd,
tools/m31_dungeon_ui_smoke.gd, tools/qa_batches/*,
tools/smoke_matrix_audit.py if BATCH_MIN moves,
coordination. 2.5D unchanged: panel refresh cadence
only, authored camera untouched.
QA dungeon-gate result: world_dungeon_ui _process
now 0.1s refresh_elapsed gate (world_living_view
mirror; apply_state still refreshes immediately and
resets the timer). _refresh string/button rebuild
60/s -> 10/s while panel open; cooldown/energy/
resonance are 0.1s-resolution, no visible change.
m31_dungeon_ui_smoke was a stale orphan: journal
single-step chains render "name: 1/1" since
f11e9a43, smoke expected "Complete" -- repaired
test-side, sentinel checks added (gate holds
<0.1s, fires >=0.1s, resets, apply_state immediate,
empty state never refreshes), joins save_stream_qa
batch (12/12 pass), BATCH_MIN 44->45, matrix audit
PASS (batch 45/45, unbatched orphans 625), unit
8/8, selftest 0 failures/0 SCRIPT ERROR.
2.5D drift: none (panel cadence only).
Next QA: orphan batch 4 (625 unbatched; UI family
candidate), then C04.6 runner launch-flag support
(raw_load_resource exclusion).
## Story claim 2026-12-28 (ember/story-wave84-opensky62-hinterland31-20261228)
Wave 84: open-sky sixty-second asks (+2 plains /
+1 windgrass wrap, 549->558, none repeats sixty-first
door, targets once) + hinterland thirty-first
(270->279, third visits to twenty-third-ask doors,
chain-gated on each giver's thirtieth from wave 82),
journal/chain 1606->1624. Files:
scripts/ch5_open_sky_neighbours.gd,
scripts/hinterland_residents.gd,
scripts/journal_waymarks.gd, chain/journal/prior-wave
smokes, new wave84 smoke, quality ledger floor.
2.5D unchanged, canon only, no mystery answered.
Story wave 84 result: open-sky sixty-second 549->558
(+2 plains / +1 windgrass wrap, none repeats
sixty-first door, targets once) + hinterland
thirty-first (270->279, third visits to
twenty-third-ask doors, chain-gated on each giver's
thirtieth from wave 82), journal/chain 1606->1624
(18 new asks). Coin ceilings consciously raised
in-PR (chain header): errand issuance +9,576
(open-sky 694-702 = 6,282; hinterland 362-370 =
3,294) -> 504,281 incl. start; per-errand cap
693 -> 702; one-time asks, materials consumed, no
repeatable faucet. Smoke files 739 actual
(ledger floor 738 -> 739 after rebase onto #857-#859).
Smokes wave84 2032/0, chain 73449/0 errands=1624
residents=97, journal 17926/0, regressions
wave27/30/33-83 all 0, selftest 738 PASS failures 0,
0 SCRIPT ERROR. Caveats: prior-wave current-total
assertions updated legitimately (journal 1606->1624,
open-sky rows 549->558, hinterland rows 270->279);
wave83 again-talk now opens the sixty-second,
wave82 hinterland exactly-once now expects
thirty-first offered. No deploy tag.
Next story slice: wave 85 open-sky sixty-third
(+3 plains / +2 windgrass, 558->567) + core/keepers
thirty-first (Items quests 350->358, chain-gated on
each giver's thirtieth from wave 83), journal/chain
1624->1633.

## Placement claim 2026-12-28 (ember/placement-thin-rooms-b34-20261228)
Thin-room batch 34 PLAN3 next tier five (21 PLAN rooms
remain after b33): smithy / perch / kitefen / zephyr /
store +2 second-instance area props each, gaps clear of
PLAN/PLAN2 pairs, keeper kits (b14/b15/b20, chimecross
b2/b3, cloudgrove b5/b6, wardrobe), fixed furniture,
spots and entry corridor, no new bytes. Files:
scripts/thin_room_interior_props.gd, thin smoke counts,
new b34 shot, coordination. Assets/story/MP/QA
untouched. 2.5D unchanged: picture-book room dressing,
authored camera.
Placement result: batch 34 PLAN3 next tier five +10
props (smithy bell rope coil/tuning fork rack, perch
chorling cloak perch/perch ladder, kitefen kite silk
rack/gust threading wheel, zephyr moonphase dial/
barometer post, store mitten basket/belt coil display),
room gaps clear of PLAN/PLAN2, keeper kits, fixed
furniture, spots and entry corridor; no new bytes,
joins room surface (no draw rise). Smoke thin_room
12774/0, selftest 738 PASS/0 failures/0 SCRIPT ERROR,
shot thin_rooms_b34 (five rooms labelled). PLAN3
57/114, Inside 83/83, Placed 100 held.
Next placement: PLAN3 remaining 16 PLAN rooms
(brewery/mill/netmender/reedwatch/amber_seedbank tier)
or GLB record/furniture join alternate.
## Foundry b30 claim 2026-12-28 (ember/foundry-crypt-orrery-b30-20261228)
Population audit (bespoke rows across scripts/*props*.gd,
83 rooms): thinnest non-Willowmere = nine bark rooms at
6 each (thin PLAN/PLAN2/PLAN3 pairs only, no bespoke
kit): bramble_archive, inknewt_nest, seedroot_burrow,
shellsong_cistern, shellsong_grotto, starpip_nest,
starweft_crypt, starweft_orrery, wickbun_nest; next
rootways 7, willowmere six 8 (Hermes, untouched),
bellkeeper/reeve/sunleaf 11. b30 takes the linked
Starweft bark pair starweft_crypt (Starweft Echo Vault)
+ starweft_orrery (Starweft Sunken Orrery), 6 new
props each, inner-flank x +-2.6 z -0.7/0.6/1.95 clear
of foes (+-2.6,-1.6), cache (0,-3), exits, gather,
thin south/north/side rows, pillars/shelves/centre-
piece; wall/north/south gaps left for placement lane
(PLAN3 b33 rooms dewdrift/cloudbell/driftglass/
moonweave/silverwind untouched). Hook inside the bark
early-return branch after thin props (main hook list
never runs for bark rooms). Blank labels only, no
weather bells, no mystery answered (missing star stays
missing). Files: tools/build_crypt_orrery_interiors_
b30.py, art/models/crypt_orrery_interiors_b30/,
scripts/crypt_orrery_b30_interior_props.gd, one hook
line scripts/interiors.gd, placement smoke + rooms
shot, docs/CRYPT_ORRERY_INTERIORS_B30_KIT.md, quality
ledger automated counts, this board. 2.5D set dressing.
Foundry b30 result: starweft_crypt + starweft_orrery
6 new props each (crypt echo ring stand, broken lens
shard rack, driftglass echo tile board, route thread
spool bench, blank route slate easel, starspool nest
cradle; orrery missing-star ring frame with blank
gap, three repair hands tool bench, kite silk sail
rack, orbit bead counting frame, sunken gear cradle,
blank repair note board). Inner-flank x +-2.6,
z -0.7/0.35/1.95 both rooms (mid row shifted from
0.6: gather spots are +-2.5,0.8), clear of foe spawns
+-2.6,-1.6, cache, exits, thin rows, pillars/
shelves/centrepiece; wall/north/south gaps free for
placement lane. Hook in bark branch after thin props
(main hook list never runs for bark rooms). Avg
18.8KB/348 tris, streamed with room, holders bake
into room surface (#654), no net new draws, no new
lights. Placement smoke 595/0, selftest 738 PASS
failures 0, 0 SCRIPT ERROR, ratchet holds (kit
1361->1373, total 1971->1983, smoke 739->740, kit
avg maxima 36285->36132B / 715->711 tris). Blank
labels only, no weather bells, no mystery answered.
Next assets slice: next thinnest bark pair
(shellsong_cistern + shellsong_grotto, 6 each) or
seedroot/bramble; willowmere stays Hermes.

## QA claim 2026-12-28 (ember/qa-orphan-batch4-ui-20261228)
Orphan batch 4: UI family (queued by #861 next-QA line,
retro checklist 75 burn-down must outrun smoke creation).
Candidates: milestone UI smokes m28/m30/m32/m33/m34 +
pixel/ren03_hotbar/lfg_panel; verify each green via
run_smokes, repair stale test-side only, exclude any
needing launch flags/display with reason recorded.
Files: tools/qa_batches/ui_qa.txt (new),
tools/smoke_matrix_audit.py BATCH_MIN/history,
coordination; stale-smoke repairs only if proven.
2.5D unchanged: test coverage only, no game change.
QA batch 4 result: ui_qa.txt landed, all 15 unbatched
UI/panel smokes (m28/m30x4/m32/m33/m34, lfg_panel,
pixel, ren03_hotbar, briarhand, frontier_training,
level100_mastery, w21_home) 15/15 pass via manifest,
0 skip. w21_home was stale-red: social panel tabbed,
owner entrance in "homes" section smoke never selected
-- repaired test-side (show_section), no game change.
BATCH_MIN 45->60, batch-covered 60, unbatched orphans
627->613 after #864, matrix audit PASS, unit 8/8, ratchet holds,
selftest 738 PASS/0 failures/0 SCRIPT ERROR.
frontier/level100 --mobile variants still need runner
user-arg support (desktop runs in batch); ui_touch_audio
excluded, claimed by open PR #839.
2.5D drift: none (QA coverage only).
Next QA: orphan batch 5 (613 unbatched), then C04.6
runner launch-flag/user-arg support.
each giver's thirtieth from wave 83), journal/chain
1624->1633.
## Multiplayer claim 2026-12-28 (ember/multiplayer-pullview-shield-20261228)
Pull-view shield parity (audit-ranked next after #858):
guild roster pull view (rosterView) + friends snapshot
presence honour viewer session/durable shields and the
subject's live shields, like push broadcasts already do;
party marker rows keep filtering when the setter is
offline (byAccountId, mirroring banner). Files:
multiplayer/server/world_mail.js,
world_social_controller.js, world_parties.js, tests,
coordination. Server-only, no schema/deploy. 2.5D
unchanged.
Pull-view shield result: guild rosterView + friends
snapshot now hide online/region/last-seen when the
viewer muted/blocked/ignored the subject (session +
durable account sets) or the subject shielded the
viewer (live session sets, plus reverse durable
mailFiltered for offline subjects); party markers
store byAccountId so rows stay filtered after the
setter disconnects (banner parity). Handle/role/
status stay; self always visible. New
test/world_pullview_shield 3/3; full server
590 pass/0 fail/2 skip; selftest 738 PASS/0
failures/0 SCRIPT ERROR after warm --import.
Multi ~82% held merged-not-live (moderation
parity, no % move; deploy/two-browser/schemas
012-015 still owed). Audit-ranked next MP: guild
activity feed actor filtering (handle-only rows),
party loot hidden-setter byPresence.
## Story claim 2026-12-28 (ember/story-wave85-opensky63-core31-20261228)
Wave 85: open-sky sixty-third asks (+3 plains /
+2 windgrass, 558->567, none repeats sixty-second
door, targets once) + core/keepers thirty-first
(Items quests 350->358, chain-gated on each giver's
thirtieth from wave 83), journal/chain 1624->1633.
Files: scripts/ch5_open_sky_neighbours.gd,
core/keepers script, scripts/journal_waymarks.gd,
chain/journal/prior-wave smokes, new wave85 smoke,
quality ledger floor.
2.5D unchanged, canon only, no mystery answered.
Story wave 85 result: open-sky sixty-third 558->567
(+3 plains / +2 windgrass wrap, none repeats
sixty-second door, targets once) + core/keepers
thirty-first (Items quests 350->358, chain-gated on
each giver's thirtieth from wave 83), journal/chain
1624->1633 (17 new asks; core Items quests Story-tab,
outside journal ledger). Coin ceilings consciously
raised in-PR (chain header): errand issuance +6,363
(open-sky 703-711) -> 510,644 incl. start; per-errand
cap 702 -> 711; Items.QUESTS +3,840 (max 660) ->
103,860; one-time asks, materials consumed, no
repeatable faucet. Smoke files 741 actual (ledger
floor 740 -> 741 after rebase onto #863-#866). Smokes wave85 1292/0, chain
73861/0 errands=1633 residents=97, journal 18025/0,
regressions wave27/30/33-84 all 0, selftest 740
PASS failures 0, 0 SCRIPT ERROR. Caveats: prior-wave
current-total assertions updated legitimately
(journal 1624->1633, open-sky rows 558->567, Items
350->358, giver asks 30->31); wave84 again-talk now
opens the sixty-third. No deploy tag.
Next story slice: wave 86 open-sky sixty-fourth
(+1 plains / +3 windgrass wrap, 567->576) +
hinterland thirty-second (279->288, chain-gated on
each giver's thirty-first from wave 84),
journal/chain 1633->1651.
