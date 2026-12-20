# Colour + optimization lane (2026-12-18)

Owner report: newly placed foundry assets populate the map but render with
no colour/style. Diagnosed and fixed; audit numbers below are from main
`02fc98a` (2026-12-18).

## Root cause (proven, not assumed)

- Pre-foundry props (e.g. `art/models/blossom_tree.glb`) carry colour in
  per-material `baseColorFactor`, no `COLOR_0` — they always rendered fine.
- All 317 foundry kit GLBs (`art/models/<kit>/*.glb`) carry colour **only**
  in `COLOR_0`; their single material has no `baseColorFactor` (white),
  roughness 0.9, metallic 0, double-sided — identical across every kit.
- Godot 4.7.2 glTF import creates a `StandardMaterial3D` with
  `vertex_color_use_as_albedo = false` and white albedo for these, so
  `scenery.landmark/flora/grove` placements (which set no material override)
  rendered grey/white. Probe before fix: 7 of 8 sampled kits
  `vertex_albedo=false, albedo=(1,1,1,1)` with varied `COLOR_0` present.
- Placements through `lebellia_environment.gd` (Lebellia charter/post,
  Cloudgrove, Underroot) already used the `capital_species_3d` COLOR shader,
  so those were coloured; the overworld scenery path was not.

## Fix (pipeline level, all current + future kits)

`scripts/scenery.gd::mesh_of()` now detects a surface with a colour array
and assigns **one shared** `StandardMaterial3D`
(`vertex_color_use_as_albedo = true`, roughness 0.9, metallic 0, cull
disabled; a second shared variant carries the tall-prop distance fade).
No GLB regeneration needed; future kits are coloured automatically.
Regression smoke: `tools/vertex_color_material_smoke.gd` asserts COLOR_0
present, non-white, and material uses vertex colour as albedo for sampled
kits across regions.

Optimization wins in the same change:

- 317 identical imported materials collapse to 1 shared material
  (2 with fade variant): fewer material state changes per frame.
- Kit landmarks (`landmark()` with a `<kit>/<prop>` id) get
  `visibility_range_end = 58` (the streamed-scenery load radius), so placed
  kits across the whole map no longer draw when far away. Backdrop/old
  props are untouched.

## Audit numbers (main 02fc98a)

- GLBs under `art/`: 871 files, 97.2 MB. Foundry kits: 317 files,
  26.9 MB, avg 85 KB, avg 977 tris, 310k tris total across all kits
  (only placed/visible subsets draw).
- `art/` total 371 MB; biggest dirs: `art/vfx` 115 MB (mostly excluded
  from web export), `art/field_wardrobe` 38 MB (excluded),
  `art/models` 33 MB, `art/layers` 30 MB, `art/capital_species_3d`
  29 MB (excluded). 2,652 PNGs — textures/audio, not GLBs, dominate
  PCK/web size.
- Scenery: 147 landmark/glowing call sites, 111 distinct kit props placed
  via scenery; flora/groves already MultiMesh + patch-streamed
  (`world_stream.gd`, load 58 / unload 82, Lite thinning + 52-unit cull).
- Import settings already good: LOD generation, shadow meshes, tangents,
  compression allowed on GLB `.import` files; web preset has VRAM texture
  compression for desktop+mobile.

## gltfpack / meshopt test

`gltfpack -cc` on `icons/bell_emblem_stand.glb`: 76,896 -> 14,332 bytes
(-81%), `COLOR_0` preserved, material preserved; adds
`KHR_mesh_quantization` + `EXT_meshopt_compression`. Projected across
foundry kits: 26.9 MB -> ~5 MB. **Not yet applied**: must verify Godot
4.7.2 web (Compatibility) imports/renders meshopt-compressed GLBs with
colour intact, and that quantization does not shift pivots/colliders,
before mass-converting. Test one kit end-to-end (import, smoke, screenshot,
web export) as the next optimization slice.

Fogwood `--shot` (Compatibility, same spot): before draws=1091 prims=193334;
after draws=1042 prims=194322 (prims vary with combat FX frame; -49 draws
from kit landmark culling). Texture memory 452 MB in that frame is the
bigger load/memory driver — see texture audit below.

## Budgets + next queue

Targets: visible tris < 350k desktop / < 180k mobile (Lite), draw calls
< 400 desktop / < 200 mobile, first-load PCK as small as texture/audio
allow, no per-kit material duplicates.

1. Meshopt end-to-end test on one kit, then batch-convert foundry kits
   (keep build scripts as source of truth; packed GLB is the shipped form).
2. Texture audit: 2,652 PNGs — check import compression/quality per class,
   atlas small UI/icon textures, exclude source-only art from web preset.
3. Audio: ambience/music bitrates and preload vs stream settings.
4. Landmark instancing for repeated kit props (same id placed 2-4x) via
   the existing patch/MultiMesh path where colliders allow.
5. Per-region draw-call/tris capture with `--shot` stats line
   (draws/prims already printed) on desktop + Lite, tracked per wave.

## Wave 2026-12-18 11:45 — colour verified all kits; meshopt kit shipped

- `tools/glb_color_audit.py` (no Godot needed): all **353 kit GLBs across
  31 kits** (29.2 MB, 353,114 tris) carry non-white `COLOR_0` — including
  kits merged after the fix (northwatch placed #117 via the Lebellia
  shader path, lebellia_archive placed #114, hollow_hand #109,
  lumenwater_silt #110, four_bells_homecoming #116). Colour smoke sample
  extended to those kits. Run the audit on every new kit before merge.
- Meshopt end-to-end test result: **blocked by the engine**. Godot
  4.7.2's glTF importer rejects both `EXT_meshopt_compression` and
  `KHR_mesh_quantization` (import writes `valid=false`; error: "required
  extension 'KHR_mesh_quantization' is not supported"), so `gltfpack -cc`
  output (-81.9% bytes) will not load. Revisit on engine upgrade.
- Shipped instead: `tools/pack_kit_glbs.py` — `gltfpack -vpf` quantizes
  normals (normalized byte) + COLOR_0 (normalized ubyte), both core glTF
  types, then strips the KHR_mesh_quantization declaration after
  verifying core types / no node transform / tris+bounds+colour intact.
  four_bells_homecoming: **1,500,912 -> 883,464 bytes (-41.1%)**, tris
  identical, colour smoke 120/0, kit smoke 98/0. Projected across all
  kits: 29.2 MB -> ~17.2 MB.
- **Always `-vpf` (float positions), never plain `-cc`/integer
  quantization**: that moves scale/offset onto the glTF node, and
  `scenery.mesh_of()` discards node transforms — props would render
  ~16,000 units wide. The colour smoke asserts a prop-sized AABB for
  every packed prop so this cannot regress.
- Next: batch-pack remaining kits a few per wave with pack_kit_glbs.py
  (placed kits first for load time), re-running colour + placement
  smokes per kit; then texture audit (still the bigger driver).

## Batch pack 1 (2026-12-18, opt/pack-placed-kits-1)

Packed 5 placed kits via tools/pack_kit_glbs.py (57 GLBs):
orchard_boughs_story, weeping_roots_story, cloudgrove_story,
chimecross_interiors, lebellia_post.
Total 5,967,156 -> 3,491,408 bytes (-41.5%); tris/bounds/COLOR_0
asserted identical per file by the packer. Colour audit after:
31 kits, 353 GLB, 26.2 MB, 0 failures. Godot 4.7.2 import exit 0;
vertex_color_material_smoke 120/0; kit smokes 90/90/98/98/90,
chimecross placement smoke 182/0. Remaining unpacked kits continue
a few per wave, placed first.

## Batch pack 2 (2026-12-18 12:45 MST wave, opt/pack-placed-kits-2)

Packed 6 more placed kits via tools/pack_kit_glbs.py (71 GLBs):
willowmere_interiors, lebellia_charter, chorling_habitats,
witness_regions, willowmere_story, great_plains_story.
Total 6,276,400 -> 3,702,340 bytes (-41.0%); tris/bounds/COLOR_0
asserted identical per file by the packer. Colour audit before:
35 kits, 401 GLB, 30.5 MB, 0 failures (includes new kits
cloudgrove_interiors, open_sky_bridge, eastern_waystation,
willowmere_interiors). After: 28.0 MB, 0 failures.
Packed so far: four_bells + batch 1 (5 kits) + batch 2 (6 kits)
= 12 of 35 kits. Remaining unpacked kits continue a few per wave,
placed first. Vercel production deploys are throttled to [deploy]
release commits (next scheduled Dec 19) — merges do not deploy.

## Batch pack 3 + draw-call ratchet (2026-12-18 13:45 MST wave, opt/batch-pack-3)

Packed 7 kits (84 GLBs): eastern_waystation, cloudgrove_interiors,
cloudgrove_interiors_b2, lantern_bell_family, icons,
lebellia_archive, northwatch. Total 6,975,172 -> 4,115,344 bytes
(-41.0%); tris/bounds/COLOR_0 asserted identical per file.
Colour audit: 38 kits, 437 GLB, 28.5 MB, 0 failures.
Ratchet: kit_avg_bytes had regressed (75,015 > 74,509 ledger max)
from new unpacked kits; packing brings avg to 66.9 KB, ratchet holds.
Draw calls (weakest dimension): kit landmarks in scenery.landmark()
now cast_shadow OFF (flat vertex-colour dressing skips shadow pass),
on top of existing 58 m visibility cull. Ledger updated.
Vercel production deploys throttled to [deploy] commits only.

## Batch pack 4 (2026-12-18 14:45 MST wave, opt/batch-pack-4)

Packed 7 largest remaining unpacked kits (83 GLBs): bell_tower_drought
(placed), chimecross_market, open_sky_bridge, hollow_hand,
underroot_story, lumenwater_silt, wardrobe. Total 8,056,700 ->
4,757,124 bytes (-41.0%, -3.30 MB); tris/bounds/COLOR_0 asserted
identical per file by the packer. Colour audit: 39 kits, 449 GLB,
23.2 MB, 0 failures. Colour smoke sample extended to
bell_tower_drought/chimecross_market/open_sky_bridge/wardrobe.
Packed so far: 32 of 39 kits. Remaining unpacked (7, smallest):
chimecross_story, cloudgrove_wave2, fogwood_wave1, fogwood_wave2,
lodge_interiors (placed), rimeshelf_story, stormcrown_story —
next wave finishes the set, then texture audit is the long pole.

## Batch pack 5 + draw cull (2026-12-18 15:45 MST wave, opt/batch-pack-5-draw-cull)

Packed the final 9 unpacked kits (94 GLBs): chimecross_story,
cloudgrove_wave2, fogwood_wave1, fogwood_wave2, lodge_interiors,
rimeshelf_story, stormcrown_story, hinterland_interiors,
hinterland_interiors_b2. Total 4,512,096 -> 2,418,304 bytes (-46.4%);
tris/bounds/COLOR_0 asserted identical per file. **All 43 kits packed.**
Colour audit: 43 kits, 497 GLB, 23.3 MB, 0 failures; kit avg
52.1 -> 48.0 KB, ratchet kit_avg_bytes_max 53,381 -> 49,168.
Draw calls (weakest dimension): 58 m visibility cull extended to
`lebellia_environment.prop()` meshes (capital/cloudgrove/interior
props, shadow already off) and non-kit `scenery.landmark()` props
(shadows kept; `great_trunk` backdrop exempt). Smoke
vertex_color_material 172/0; placement smokes hinterland_b2 298/0,
hinterland_interiors 316/0, lodge 292/0, fogwood assets 102+148/0.
Note: hinterland_environment_smoke's 3 HERITAGE district failures were
stale expectations (Willowmere districts use bespoke marsh centrepieces,
not shared heritage props); smoke repaired 2026-12-18 QA lane.
Next: texture payload audit (PNG .ctex dominates PCK), per-region
draw-call capture, landmark instancing for repeats.

## Environment pack 1 (2026-12-18 16:45 MST wave, opt/pack-environment-1)

Kits were all packed, but ~380 shipped non-kit COLOR_0 GLBs (~27 MB,
environment/architecture dirs) had never been packed. Packed the six
largest dirs (royal_architecture, capital_environment, royal_interiors,
hospitality, hinterland_environment, hospitality_architecture):
87 GLBs 8,502,900 -> 4,186,608 bytes (-50.8%, -4.32 MB); tris/bounds/
COLOR_0/materials asserted identical per file. 36 GLBs skipped untouched:
gltfpack would drop degenerate tris (geometry change, e.g. hospitality
inn_* 1216->1078) — packer now skips assert failures instead of aborting,
is idempotent (already-packed COLOR_0 ubyte detection), and asserts
materials preserved. Colour audit: 44 kits, 509 GLB, 0 failures (incl.
new rimeshelf batch 2). Colour smoke extended to packed environment
props. Remaining unpacked shipped COLOR_0 dirs (~15 MB: storybook_*,
willowmere_*, outer/inner_environment, sky_isles, cloudgrove_*,
cloudfall_gardens, celestial_kingdom, etc.) continue a few per wave;
skinned cloudgrove_scholars and web-excluded capital_species_3d excluded.
Draw calls remain weakest (Fogwood 1042 vs 400; re-measure pending).

## Environment pack 2 + story-prop cull (2026-12-18 17:45 MST wave, opt/pack-environment-2)

Ratchet first: holds (521 kit GLBs avg 47.8 KB/969 tris, 0 colour
failures, 1075 total GLBs, 388 smoke files); weakest dimension remains
draw calls (Fogwood 1042 vs 400 desktop budget).

Draw calls: the two story-kit placers that build their own
MeshInstance3D — `scripts/underroot/story_kit_props.gd` (Underroot +
Great Plains story/brass/silt/waystation/outerwatch props) and
`scripts/cloudgrove_story_props.gd` — had shadow OFF but no visibility
range, so every placed story prop drew from anywhere on the map. Both
now get the same `visibility_range_end = 58` (+6 margin) as
`scenery.landmark()` and `lebellia_environment.prop()`.
`vertex_color_material_smoke` now dresses both placers and asserts
cull + shadow-off on every mesh they place, plus colour/AABB samples
from the packed dirs below. (MultiMesh placers — cloudgrove wave2,
willowmere reeds — left alone: a range cull on a spread MultiMesh
pops the whole batch; they need per-patch streaming instead.)

Bytes: packed the next nine shipped non-kit COLOR_0 dirs
(storybook_courts, willowmere_deep, outer_environment,
cloudgrove_citadel, storybook_retreats, sky_isles,
hospitality_lodgings, willowmere_row, willowmere_quay): 71 GLBs
packed, 9,705,824 -> 5,429,320 bytes (-44.1%, -4.28 MB incl. 15
skipped untouched where gltfpack would drop degenerate tris, e.g.
hospitality_lodgings bed_* 788->628). Tris/bounds/COLOR_0/materials
asserted identical per file; colour audit 45 kits/521 GLB/0 failures.
Cumulative env packs 1+2: -8.6 MB. Remaining unpacked shipped dirs
(~7 MB: frontier_polish, inner_environment, willowmere_sedge/marsh,
royal_detail, cloudfall_gardens, celestial_kingdom, cloudgrove_*
small dirs, etc.) continue a few per wave; skinned
cloudgrove_scholars + web-excluded capital_species_3d stay excluded.

## Environment pack 3 (2026-12-18 18:45 MST wave, opt/pack-environment-3)

Ratchet first: holds (533 kit GLBs avg 47.7 KB/966 tris, 0 colour
failures, 1087 total GLBs, 395 smoke files); weakest dimension remains
draw calls (Fogwood 1042 vs 400 desktop budget; re-measure pending).

Visibility-cull audit: all single-prop placers now range-cull at 58 m
(scenery.landmark, lebellia_environment.prop, story_kit_props,
cloudgrove_story_props — smoke-asserted). Remaining uncullled batches
are region-streamed MultiMesh (lebellia vine leaves/flower carpet/
ground cover, regional_civic_dressing) whose instances spread across
a region; an origin-distance range cull would pop whole batches, so
they stay uncullled until per-patch streaming.

Bytes: packed all remaining shipped non-kit COLOR_0 dirs in one pass
(35 dirs: royal_interiors, hospitality(+architecture/lodgings),
frontier_polish, inner_environment, willowmere_sedge/marsh/swamp/dew,
royal_detail, cloudfall_gardens, celestial_kingdom, cloudgrove_*
small dirs, eternal_scholars, civic_work/instruments, grandmaster,
caravan_stock, astral_proving, heartroot_canopy, outer/capital/
hinterland_environment, storybook_retreats, etc.): 161 GLBs packed,
31,163,512 -> 20,570,360 bytes (-34.0%, -10.1 MB); 55 files skipped
untouched where gltfpack would drop degenerate tris, 119 already
packed. Tris/bounds/COLOR_0/materials asserted identical per file;
colour audit 46 kits/533 GLB/0 failures; colour smoke extended with
frontier_polish/inner_environment/willowmere_marsh samples.
Cumulative env packs 1+2+3: -18.7 MB. Remaining unpacked shipped
COLOR_0 is only the degenerate-skip set plus excluded
cloudgrove_scholars (animated) and capital_species_3d (web-excluded).
Next: per-region draw-call re-measure, MultiMesh patch streaming,
texture payload audit.

## District-cell + rug cull, texture audit (2026-12-18 19:45 MST wave, opt/color-ratchet-1945)

Ratchet first: holds (545 kit GLBs avg 47.7 KB/964 tris, 0 colour
failures, 1099 total GLBs, 404 smoke files); weakest dimension remains
draw calls (Fogwood 1042 vs 400 desktop budget; re-measure pending).
All 545 kit GLBs already packed (COLOR_0 ubyte), incl. new
four_bells_homecoming + fogwood_batch3 — colour verified, no repack win.

Draw calls: `lebellia_district_identity` bakes decor into 36 meshes, one
per 30 m cell, but had no visibility range, so every cell drew whenever
in frustum. Cells now cull at 80 m (+10 margin; cell half-diagonal
~21 m keeps nearest decor visible to ~59 m). Interior rugs
(hospitality_detail, royal_room_detail) get the standard 58 m (+6) cull.
Named nodes are excluded from StaticBatch, so ranges cannot block
batching. New `tools/opt_visibility_cull_smoke.gd`: 77 checks, 0 failures
(36 cells + both rugs asserted).

Texture payload audit (shipped = not in export exclude_filter): PNG
89.8 MB source of 247.6 MB total (weather/VFX optional packs excluded),
GLB 50.2 MB, OGG 9.2 MB. The 28 largest shipped textures (21.7 MB:
arrivals, title, big VFX sheets) already import lossy (mode=1,
q0.75-0.85), so PCK cost is far below source size; remaining 1383
lossless PNGs (68.1 MB source) are mostly pixel-art sprites/layers
where lossy would blur edges — left lossless deliberately. Duplicate
shipped PNGs waste only 0.96 MB (16 groups, mostly wardrobe variants).
Next: per-region draw-call re-measure, MultiMesh patch streaming.

## MultiMesh cell cull (2026-12-18 20:45 MST wave, opt/multimesh-cell-cull-2045)

Ratchet first: holds (557 kit GLBs avg 48.1 KB/972 tris, 0 colour
failures, 1111 total GLBs, 415 smoke files); weakest dimension remains
draw calls (Fogwood 1042 vs 400 desktop budget; runtime re-measure
still owed — this wave extends cull coverage instead).

Pure-win culls only (already-batched families, zero extra draws):
`lebellia_landmarks` VineLeaves were grouped into 24 m cells but the
batch node sat at the region origin, so no range cull was possible.
Each cell batch is now recentred on its cell (instance world positions
unchanged, smoke-asserted) and culls at 75 m +6 margin (cell
half-diagonal ~17 m keeps the nearest leaf visible to ~58 m).
`lebellia_outer_recipes.many()` east/west halves likewise recentre on
their centroid and cull at 73 m +6. Splitting single region-wide
MultiMeshes (flower carpet, ground cover, regional civic) was rejected
this wave: more batches = more in-frame draws near the camera; they
need per-patch streaming, not naive splitting.

Guards: `opt_visibility_cull_smoke` extended (vine cells + outer
halves, cull/margin/shadow + world-position preservation);
`tools/draw_call_census.py` visibility floor 63 -> 65 with named
guards for both files. Colour audit: 48 kits/557 GLB/0 failures.
Next: per-region `--shot` draw re-measure, MultiMesh patch streaming.

## Wave 2026-12-18 21:45 — runtime draw re-measure + small-life cull

Per-region `--shot` re-measure (Compatibility/opengl3, 1280x720, xvfb,
main dd69218; fps=1 software rendering, draw/prim counts valid):

| spot | draws | prims | texMB |
|---|---|---|---|
| village (Chimecross) | 350 | 648,426 | 432 |
| rime | 529 | 164,003 | 314 |
| storm | 694 | 222,910 | 331 |
| fogwood | 1,035 | 187,068 | 461 |
| roots | 1,983 | 706,884 | 282 |
| orchard | 2,338 | 679,270 | 409 |

Fogwood improved vs seed: draws 1042 -> 1035, prims 194,322 -> 187,068
(ledger maxima ratcheted down). New worst spots are central: orchard/roots
sit within the 58 m cull radius of several dense regions at once, and
prims are dominated by MultiMesh flora/terrain instances, not kit props.
Next draw work should target central-map batching/cell size and flora
instance counts, not more kit culls. Texture memory 282-461 MB by spot
remains the load driver.

Improvement shipped: Lebellia small-life clusters (birds/butterflies/
fireflies, local 12 m AABB MultiMesh batches) now range-cull 58 m + 6
margin, shadow already off. Census visibility floor 80 -> 81 with named
guard; opt_visibility_cull_smoke extended (1062 checks, 0 failures).
Colour audit: 49 kits / 569 GLBs / 0 failures; vertex-colour smoke
248/0. Orchard screenshot colour-verified (props/foliage saturated).

## Wave 2026-12-18 22:45 — MultiMesh patch streaming

Ratchet first: holds (593 kit GLBs avg 47.1 KB/954 tris, 0 colour
failures, 1147 total GLBs, 430 smoke files); weakest dimension remains
draw calls (orchard 2338 / Fogwood 1035 vs 400 desktop budget).

The 19:45/20:45 waves deferred region-wide MultiMeshes because an
origin-distance cull would pop whole batches. This wave does the
patch split instead: `cloudgrove_props_wave2` per-kind batches spanned
~340 m of islands (AABB always in frustum, every kind drew map-wide) —
now split into 60 m x-bands; `lebellia_dressing` flower carpet
(+/-54 m) split into quadrants and the east/west ground-cover strips
(z -61..61) into 4 patches. Every patch recentres on its centroid
(instance world positions unchanged; flower/ground-cover RNG order
preserved, so placement is identical) and range-culls at
58 m + patch spread (+6 margin), keeping the nearest instance visible
to the standard 58 m. Trade-off accepted: a few more batches near the
camera in exchange for far patches submitting zero draws/prims.

Guards: census visibility floor 82 -> 85 with named guards for both
files; `opt_visibility_cull_smoke` 1062 -> 1114 checks/0 (flower
quadrants + ground-cover patches, totals preserved);
`cloudgrove_props_wave2_smoke` 7230/0 (band split + cull asserted,
instance total matches plan full/lite). Colour audit 51 kits/593
GLBs/0 failures; vertex-colour smoke 248/0. No GLB/byte changes.
Next: runtime `--shot` draw re-measure (orchard/roots/fogwood +
cloudgrove/lebellia spots) to quantify; remaining region-wide batches:
regional_civic_dressing, willowmere_fen flora, frontier cover strips.

## Wave 2026-12-18 22:37 QA — merged prop GLBs (orchard/roots)

Profile first (tools/draw_spot_census.gd, new): the central-map draw
dominator was not kit props or flora patches but `_prop()` GLBs —
fruit_tree 75 MeshInstance3D nodes / 7 materials, arch 72/4,
dead_tree 41/3, bell_tower 97/8 — every node a main + shadow draw,
no visibility cull, invisible to StaticBatch (PrimitiveMesh only).
`StaticBatch.merged_prop_mesh()` now joins opaque, script-free prop
GLBs into one ArrayMesh surface per material (relative transforms
baked, cached/shared across placements, refuses anything scripted/
transparent/skinned), and `_prop()` range-culls the joined mesh at
58 m + 6 margin (bell tower exempt as skyline, `far=true`).
Runtime `--shot` re-measure (Compatibility, 1280x720, xvfb):
orchard draws 2,340 -> 1,278 (-45%), roots 1,444 (1,983 at #255;
batch-3/fauna/opt changes since), prims ~707k/745k (flora-bound).
Orchard before/after screenshots visually identical. Ledger now
tracks orchard/roots maxima beside Fogwood; census visibility
floor 86 -> 87; draw_call_cull_smoke 32/0 (vertex total + AABB +
cache asserted). Still >400 budget: next is Fogwood profile
breakdown, then flora patch record coalescing / actor culls.

## Wave 2026-12-18 23:45 — Fogwood verified, civic split rejected

Ratchet first: holds (629 kit GLBs avg 46.2 KB/936 tris, 0 colour
failures, 1183 total GLBs). Colour audit 54 kits/629 GLBs/0
failures; vertex-colour smoke 248/0 — colour verified across all
current kits, no pipeline change needed.

Runtime `--shot` re-measure (Compatibility, 1280x720, xvfb):
fogwood draws 509 / prims 175,400 / texMB 461 (was 1035 at 21:45 —
merged prop GLBs + culls landed since), orchard 1270 / 699,912,
roots 1437 / 739,136. Weakest dimension remains draw calls, now
orchard/roots prims+draws rather than Fogwood. Ember QA #284 landed
the same Fogwood profile + region_vistas merged/culled slice
mid-wave (fogwood max ratcheted 1035 -> 514 there); this lane's
duplicate was dropped on rebase, keeping only the census
--reedmarsh/--amber spots (vista zones x110-290 had no census spot;
Reedmarsh census after #284: 2293 instances / 2669 surfaces vs
2562 / 2907 before) and this log.

Queue closed by analysis: `regional_civic_dressing` patch split was
prototyped (40 m cells, recentred, 58 m + spread cull, totals and
centroids smoke-locked) and rejected — batches are already only
5-8 draws per region; splitting raised near-centre batch count to
20-60 for trivial prim savings, a draw-call regression in the
weakest dimension. It stays single-batch; do not re-queue without a
draw-count argument. Remaining region-wide batches from the 22:45
queue: willowmere_fen flora (culled #275), frontier cover strips.

Next: orchard/roots profile with the fixed census (top shadow
families there: world-root meshes, enemy Sprite3D casters ~204
surfaces), texture memory 282-461 MB by spot remains load driver.

## Wave 2026-12-19 00:45 — shadow range 36 m + enemy desktop cull

Ratchet first: holds (665 kit GLBs avg 45.3 KB/918 tris, 0 colour
failures, 1219 total GLBs, 445 smoke files). Colour audit 57 kits /
665 GLBs / 0 failures; vertex-colour smoke 300/0 — colour verified
across all current kits, no pipeline change needed. Weakest dimension
remains draw calls (roots 1344 / orchard 1150 ledger maxima vs 400).

Profile: `tools/draw_spot_census.gd` now attributes shadow casters
within 50 m by family — orchard 762 surfaces (StaticBatch ArrayMesh
261, unmerged BoxMesh 75, enemy Sprite3D 45), roots 567. Runtime
draws are mostly PSSM split redraws, so the lever is shadow range,
not more placement culls. StaticBatch CELL 8->16 m was tested and
rejected (orchard draws 1106->1111, prims +4k: material diversity,
not cell count, dominates).

Shipped: sun `directional_shadow_max_distance` 50->36 m (fixed
camera CAM_OFFSET fov 30, no zoom, shows no ground past ~30 m;
casters at 36-50 m only fed the splits) and enemy sprite/plate
desktop range cull 58/40 m (was Lite-only; census far-unculled
139+139 at roots, now 0; Lite 40/30 and the double-sided grounding
shadow kept). Same-build `--shot` (Compatibility, xvfb): orchard
draws 1106->1000, prims 417,206->397,210; roots draws 1305->1162,
prims 542,070->522,494; texMB unchanged (409/282). Screenshots
visually identical, colour saturated; near shadow map sharper.
Ledger maxima ratcheted: orchard 1150->1000 / 456,262->397,210,
roots 1344->1162 / 594,688->522,494. Guards: draw_call_cull_smoke
262/0 (+3), census named guards for main/enemy.

Next: unmerged BoxMesh shadow family (75 orchard / 48 roots — named
or oversize pieces StaticBatch refuses), texture memory 282-461 MB
still the load driver.

## Wave 2026-12-19 01:45 — omni-light distance fade

Ratchet first: holds (689 kit GLBs avg 44.8 KB/908 tris after rebase to
#308, 0 colour failures, 1246 total GLBs, 451 smoke files). Colour audit
58 kits/677 GLBs/0 failures at wave start; new stormcrown_b4 kit packed
at build. Weakest dimension remains draw calls (roots/orchard vs 400).

Profile: `tools/draw_spot_census.gd` now counts omni lights — **194
visible at every spot, 87 (orchard) / 121 (roots) / 108 (fogwood)
beyond 58 m**, 6 shadow-enabled. Desktop/web kept all of them live at
any distance; only Lite hid far lamps. Shipped: `_light()` and
`tune_light()` set Light3D distance fade 42 m begin / 16 m length
(fully out at the 58 m placement-cull range; omni reach <=~7 m, fixed
camera shows no ground past ~30 m, so nothing visible dims). Census
after: distance_fade=194/194 at all three spots. Guards: named census
guards for the fade in main.gd, shadow-off floor tightened 112->116
(= measured). StaticBatch/scenery left untouched (emissive-collapse
lane in flight there). Runtime --shot draw delta not re-measured this
wave (lock contention); light-list/shadow work for 87-121 far lamps is
the saving, not main-pass draws.

Next: unmerged BoxMesh shadow family (StaticBatch albedo-collapse
bucketing once emissive lane lands), texture memory 282-461 MB,
--shot re-measure incl. light fade.

## Wave 2026-12-19 02:45 — raw GLB gatherables/town props joined + nested cull

Ratchet first: holds (701 kit GLBs avg 44.7 KB/907 tris, 0 colour
failures, 1258 total GLBs, 462 smoke files). Colour audit 60 kits/
701 GLBs/0 failures; vertex-colour smoke extended to newest kits
(orchard_boughs_batch3, rimeshelf_batch3, weeping_roots_batch3,
stormcrown_batch4) 337/0; orchard `--shot` screenshot saturated,
stall/gatherables coloured in game. Weakest: draw calls.

Profile: spot census orchard 2767 surfaces / roots 2732, shadow
casters 606/460. Largest fixable family was raw multi-node GLB
instances bypassing `merged_prop_mesh`: game `_item_node`
gatherables (117 surfaces, sluice 23) and town NPC props (95,
stall 30 x2), all unculled. Shipped: gatherables join per material
(albedo-collapsed) + 58+6 cull under the same holder (visible
toggling untouched, raw fallback kept); town props place via
`world._prop`. `cull_unmerged` also descends plain unnamed holders
(named/scripted/grouped/meta holders exempt; holder-scale-aware
size guard). After: census surfaces orchard 2602 / roots 2567
(-165 each), shadow casters 501/343, far-drawn roots 95->67;
`--shot` (Compatibility, xvfb) orchard draws 814 prims 396,466
texMB 409, roots draws 1045 prims 508,412 texMB 282. Ledger
maxima ratcheted orchard 1000->814, roots 1162->1045. Guards:
draw smoke 317/0 (all 10 models merge <=9 surfaces, nested-holder
cases), census named guard for the holder walk.

Next: marker group pieces + marker/murmur sprites (~45-55 far
surfaces/spot, shadow-off candidates), grouped small primitives
under named holders (Sphere/Torus/Cylinder 30/spot), texture
memory 282-409 MB still the load driver.

## Wave 2026-12-19 03:45 — marker/murmur sprite + WayfinderStone cull

Ratchet first: holds (725 kit GLBs avg 44.4 KB/901 tris, 0 colour
failures, 1282 total GLBs, 474 smoke files). Colour audit 62 kits/
725 GLBs/0 failures; vertex-colour smoke extended to newest kits
(rimeshelf_batch4, weeping_roots_batch4) 357/0; orchard `--shot`
saturated, stall/gatherables coloured in game. Weakest: draw calls.

Profile: far-unculled >82 m was marker_lore sprites 6 + WayfinderStone
6 + murmur sprites 2-5 + marker_quest 1 at orchard/roots/fogwood;
murmur sprites also cast billboard-quad shadows (14/11/9 shadow
surfaces <50 m) despite being unshaded. Shipped: `cull_unmerged`
gained a Sprite3D branch (unnamed small sprites range 58+6; named/
no-depth-test/oversized keep authored range), and the named/scripted
creation sites set it themselves — game `_story_marker` glyph (+shadow
off), murmur sprite (+shadow off), region_vistas WayfinderStone.
After: >82 m drawn orchard 26->11, roots 37->19, fogwood 32->14;
shadow casters <50 m 504->487 / 341->328 / 344->334; marker, murmur
and Wayfinder families gone from far-unculled. `--shot` (Compatibility,
xvfb): orchard draws 816 prims 398,844 texMB 409, roots draws 1041
prims 514,920 texMB 282. Regression note: orchard shot is +2 draws /
+2,378 prims vs the 02:45 ledger maxima (814/396,466) from batch4 kit
placements merged since that measurement, not from this slice (census
above is same-build before/after); ledger maxima left unraised.
Guards: draw_call_cull_smoke 332/0 (+10 sprite/marker checks).

Next: resident actor sprites (Gardener/LocalResident/Merchant 1-3 far
each, named — needs actor-range profile), >14 m slabs (ground/backdrop,
verify each), texture memory 282-409 MB still the load driver.

## Wave 2026-12-19 04:45 — resident actor + heritage marker cull

Ratchet first: holds (749 kit GLBs avg 44.0 KB/894 tris after rebase
over #359-#361, 0 colour failures, 1306 total GLBs, 490 smoke files).
Colour audit 64 kits/749 GLBs/0 failures; vertex-colour smoke extended
to newest kits (willowmere_batch3, stormcrown_batch5) 377/0; orchard
`--shot` saturated, stall/gatherables coloured in game. Weakest: draw
calls.

Profile: far-unculled >82 m was Gardener 1/2/3 + LocalResident 1/1/3
(orchard/roots/fogwood) + heritage-marker prism/cylinder 2/4/2 under a
meta holder — named/meta pieces cull_unmerged deliberately exempts, so
creation sites set the range (murmur/WayfinderStone pattern). Shipped:
58+6 at creation for Gardener (hamlet_gardens), LocalResident
(hinterland_waystations), Merchant (hinterland_merchants, same class),
and heritage plinth/sigil/ornaments (game.gd; caption already
LabelCull'd). After: >82 m drawn orchard 11->7, roots 19->12, fogwood
14->6 — remaining far surfaces are only >14 m ground/backdrop slabs
(+1 chorling companion at roots); 58-82 m drawn 66->59/114->104/
174->169. `--shot` (Compatibility, xvfb): orchard draws 799 prims
429,736 texMB 409, roots draws 1034 prims 543,762 texMB 282. Ledger
draw maxima ratcheted orchard 814->799, roots 1045->1034. Regression
note: shot prims exceed 02:45 maxima (396,466/508,412) from kit
placements merged since (batch4/willowmere_batch3/stormcrown_batch5),
not this slice (census in-frustum prims identical before/after);
prim maxima left unraised. Guards: draw_call_cull_smoke 338/0 (+6
creation-site checks).

Next: texture memory 282-409 MB still the load driver; named citizen
sprites in capital/cloudgrove families (same creation-site pattern,
verify interior/sky semantics first); >14 m slabs are ground/backdrop
by design.

## Wave 2026-12-19 05:45 — ambient weather sheets VRAM-compressed

Ratchet first: holds (773 kit GLBs avg 43.6 KB/886 tris, 0 colour
failures, 1330 total GLBs, 503 smoke files). Colour audit 66 kits/
773 GLBs/0 failures; vertex-colour smoke extended to newest kits
(orchard_boughs_batch4, great_plains_batch2) 397/0. Weakest: draw
calls, then texture memory — this wave took texture memory.

Profile: the four camera-mounted ambient sheets (clear god-rays,
drought fireflies, fog, wind falling-leaves) are 4160-4800x4320
for 320x180 frames, imported lossless, so each sat resident at
68.6-79.1 MiB RGBA8 behind an additive alpha-0.32 overlay. Shipped:
compress/mode=2 (VRAM DXT5/ETC2, 1 B/px, same resolution) on those
four .import files only. Resident now 17.1-19.8 MiB per sheet
(-51 to -59 MiB whenever one is up). `--shot` (Compatibility, xvfb)
orchard (Wind): texMB 408.8->340.2, draws 780 and prims 436,094
identical before/after, screenshot visually unchanged, leaves and
colour intact; roots (Rain, particles, no sheet) texMB 282.3
unchanged as expected. Trade: desktop .ctex grows vs lossless PNG
(god-rays ~10.8->17.1 MiB in PCK); web is unaffected — full and
-web sheets are export-excluded and web loads the optional
half-size packs. Combat VFX sheets deliberately left lossless:
alpha-cut discard edges are unverified under DXT5 alpha. Guard:
new weather_texture_budget_smoke 20/0 (mode, vram flag, <=1.01
B/px resident, full resolution kept); draw smoke 338/0.

Next: combat VFX sheet compression after an alpha-cut edge check
(fire/holy/lightning families, 82-113 MB raw each), capital/
cloudgrove citizen sprites, texture census of what else is
resident at orchard (340 MB after this wave).

## Wave 2026-12-19 06:45 — combat VFX sheets Basis Universal

Ratchet first: holds (797 kit GLBs avg 43.3 KB/881 tris, 0 colour
failures, 1354 total GLBs, 514 smoke files at wave start). Colour
audit 68 kits/797 GLBs/0 failures; vertex-colour smoke extended to
newest kits (weeping_roots_batch5, stormcrown_batch6) 417/0. Weakest:
draw calls, then texture memory — this wave took the 05:45 queue item,
combat VFX sheets, after its alpha-cut edge check.

Profile: 91 combat pixelfx sheets (art/vfx minus weather minus 4
preview contact sheets) imported lossless/lossy, resident 4 B/px
RGBA8 once cast and cached — 657 MiB across the set, 204 MiB for the
25 web-shipped sheets alone. Raw VRAM mode=2 would fix resident but
bloat web download (1 B/px stored vs ~0.25 B/px PNG). Basis Universal
(compress/mode=4) wins both: resident 1 B/px transcoded DXT5/ETC2
(657->164 MiB set, 204->51 MiB web-shipped), stored .ctex 42.0->20.5 MB
total. Alpha-cut check: decompressed vs source PNG on
flame-pillar/lightning-strike/meteor — lit-pixel MAE 3.0-6.6/255
(flame-pillar better than its old lossy import at 7.6), alpha>=0.5
mask differs on <0.07% of pixels, mid-frame composite visually
identical; combat spawns are additive so residual edge error adds
light, never a dark fringe. Guards: new
combat_vfx_texture_budget_smoke 110/0 (every combat sheet mode=4,
sample resident <=1.01 B/px, full resolution); draw smoke 338/0,
weather budget 20/0. Smoke floor 517->520 with parallel waves.

Next: capital/cloudgrove citizen sprites (creation-site cull),
orchard texture census (340 MB resident driver hunt), arrival
painted sheets (3.5 MB PNGs) Basis check.

## Wave 2026-12-19 07:45 — enemy sprite sheets Basis Universal

Ratchet first: holds (797 kit GLBs avg 43.3 KB/881 tris, 0 colour
failures, 1354 total GLBs, 526 smoke files at wave start). Colour
audit 68 kits/797 GLBs/0 failures; vertex-colour smoke 417/0 on a
fresh import cache (the 07:15 QA 327/28 was stale cache, now clean).
Weakest: draw calls, then texture memory — this wave took texture
memory, the orchard-census follow-up.

Profile (full PNG census, 2652 sheets): after weather (05:45) and
combat VFX (06:45), the largest lossless sets are character sprites —
enemies 375.5 MiB resident set-wide (63 sheets: 4 wardens 2880x1536
at 16.9 MiB each, 18 at 1920x1024/7.5 MiB, 41 at 1440x768/4.2 MiB),
heroes 249, underroot wardrobe 187.5, species layers 117.2. Shipped:
Basis Universal (compress/mode=4) on all 63 art/enemies imports.
Resident 375.5 -> 93.9 MiB set-wide (1 B/px transcoded DXT5/ETC2);
stored .ctex 6.91 MB vs 10.63 MB source PNG, so web download shrinks
too. Alpha-edge check (decompressed vs source): boss lit MAE
1.03/255, willowsnap_gharial 3.76, imp 3.90; alpha>=0.5 mask differs
on 0.000% of pixels on all three; imp frame side-by-side visually
identical, colour intact (fix_alpha_border already on). Guards: new
enemy_texture_budget_smoke 77/0 (every sheet mode=4, sample resident
<=1.01 B/px, full resolution); combat 110/0, weather 20/0, draw
338/0. Smoke floor 527 -> 528 (after rebase over #412). Note: fresh-checkout first import now
Basis-encodes 63 more sheets (one-time); reuse import caches.

Next: heroes/citizen sheets Basis after portrait close-up check
(249 MiB set, player-facing), wardrobe+species layers (304.7 MiB
combined), arrival painted sheets, orchard texture census.

## Wave 2026-12-19 08:45 — hero sprite sheets Basis Universal

Ratchet first: holds (821 kit GLBs avg 43.1 KB/876 tris, 0 colour
failures, 1378 total GLBs, 535 smoke files at wave start). Colour
audit 70 kits/821 GLBs/0 failures; vertex-colour smoke extended to
newest merged kits (willowmere_batch4, rimeshelf_batch5) 417->437/0.
Weakest: draw calls, then texture memory — this wave took texture
memory, the 07:45 queue item gated on a portrait close-up check.

Profile: 85 hero sheets (art/heroes, all 1200x640) imported lossless,
resident 249.0 MiB set-wide (2.93 MiB per sheet). Shipped: Basis
Universal (compress/mode=4) on all 85 imports. Resident 249.0 ->
62.3 MiB set-wide (1 B/px transcoded DXT5/ETC2); stored .ctex
8.16 MB vs 9.75 MB source PNG, so web download shrinks too.
Portrait close-up check (decompressed vs source): archer lit MAE
5.24/255, fox_rowan 4.11, beetle_brindle 4.18; alpha>=0.5 mask
differs on <=0.001% of pixels; archer frame side-by-side at 2x
visually identical, colour intact (fix_alpha_border already on).
Guards: new hero_texture_budget_smoke 99/0 (every sheet mode=4,
sample resident <=1.01 B/px, full 1200x640 resolution); enemy 77/0,
combat 110/0, weather 20/0, draw 338/0.

Next: wardrobe+species layers Basis (underroot wardrobe 187.5 MiB +
species layers 117.2 MiB; field/renaissance/heritage wardrobes are
optional-pack sets, check pack path first), capital_pixel citizen
sheets (250.0 MiB), orchard texture census, willowmere_batch5
vertex-colour smoke extension.

## Wave 2026-12-19 09:45 — capital citizen sheets Basis Universal

Ratchet first: holds (857 kit GLBs avg 42.7 KB/868 tris, 0 colour
failures, 1414 total GLBs, 552 smoke files at wave start). Colour
audit 73 kits/857 GLBs/0 failures; vertex-colour smoke extended to
newest kit stormcrown_batch7, 451/0. Weakest: draw calls, then
texture memory — this wave took texture memory, the 08:45 queue item.

Profile: 128 capital citizen sheets (art/capital_pixel, all 800x640)
imported lossless, resident 250.0 MiB set-wide (1.95 MiB per sheet).
Shipped: Basis Universal (compress/mode=4) on all 128 imports.
Resident 250.0 -> 62.5 MiB set-wide (1 B/px transcoded DXT5/ETC2);
stored .ctex 8.36 MB vs 16.36 MB source PNG, so web download halves
too. Colour check (decompressed vs source): anise lit MAE 4.73/255,
chorus_harpist 4.14, crown_north 3.61; alpha>=0.5 mask differs on
0.000% of pixels on all three; anise frame side-by-side at 2x
visually identical, colour intact (fix_alpha_border already on).
Guards: new capital_pixel_texture_budget_smoke 139/0 (every sheet
mode=4, sample resident <=1.01 B/px, full 800x640 resolution);
hero 99/0, enemy 77/0, draw 338/0, check-only clean, selftest
0 failures (blit_rect compressed-format errors are pre-existing
from hero Basis at tests.gd:459, not this wave). Smoke floor
552 -> 553. Note: fresh-checkout first import now Basis-encodes
128 more sheets (one-time); reuse import caches.

Next: wardrobe+species layers Basis (art/layers 363 shipped sheets
1063.5 MiB resident set-wide is now the largest lossless pool;
underroot wardrobe 187.5 + species layers 117.2 MiB), orchard
texture census, arrival painted sheets.

## Wave 2026-12-19 10:45 — classic wardrobe colour sheets Basis Universal

Ratchet first: holds (881 kit GLBs avg 42.4 KB/862 tris, 0 colour
failures, 1438 total GLBs, 567 smoke files at wave start). Colour
audit 75 kits/881 GLBs/0 failures; vertex-colour smoke extended to
newest kits orchard_boughs_batch5 + weeping_roots_batch6, 471/0.
Weakest: draw calls, then texture memory — this wave took texture
memory, the 09:45 queue item (largest remaining lossless pool).

Profile: art/layers classic wardrobe, 448 sheets at 1200x640. The 220
imported colour sheets sat resident at 4 B/px (~645 MiB set-wide).
Shipped: Basis Universal (compress/mode=4) on all 220 colour-sheet
imports. Resident ~645 -> ~161 MiB set-wide (1 B/px transcoded
DXT5/ETC2); stored .ctex 10.13 MB vs 11.02 MB source PNG, so web
download shrinks too. The 219 *_d depth sheets deliberately stay
lossless: look.gd composites by nearest depth value and the depth
ramps step by ~1 grey level, so Basis error could flip layer ordering
where layers sit close. Colour check (decompressed vs source):
cast_body lit MAE 2.23/255, cast_robe0 1.33, melee_sword1 3.28;
alpha>=0.5 mask diff 0.000% on all three; frame side-by-side at 4x
identical. Guards: new layers_texture_budget_smoke 453/0 (every
colour sheet mode=4, every depth sheet mode=0, sample resident
<=1.01 B/px, full 1200x640, look.compose frame lit); vertex 486/0,
draw 338/0, capital 139/0, hero 99/0.

Next: species layers + underroot wardrobe Basis (same colour/depth
split check first), orchard texture census, arrival painted sheets.

## Wave 2026-12-19 11:45 — species + underroot wardrobe Basis Universal

Ratchet first: holds (893 kit GLBs avg 42.1 KB/857 tris, 0 colour
failures, 1450 total GLBs, 573 smoke files at wave start). Colour
audit 78 kits/917 GLBs/0 failures; vertex-colour smoke extended to stormcrown_batch8+rimeshelf_batch6 (merged mid-wave #469/#464) 486/0 (no new
merged kit since 10:45; stormcrown_batch8/rimeshelf_batch6 still open
PRs #469/#464). Weakest: draw calls, then texture memory — this wave
took texture memory, the 10:45 queue item.

Profile: species layers (art/species/layers, 40 sheets 1200x640,
alpha-over compositing, no depth sheets) + underroot wardrobe colour
sheets (art/underroot/wardrobe, 32 of 64) imported lossless, resident
~211 MiB set-wide. Shipped: Basis Universal (compress/mode=4) on all
72 colour-sheet imports. Resident ~211 -> ~53 MiB (1 B/px transcoded
DXT5/ETC2); stored .ctex 3.28 MB vs 3.43 MB source PNG. The 32
underroot *_d depth sheets deliberately stay lossless (nearest-depth
compositing, ~1-grey-level ramps). Colour check (decompressed vs
source): fox_rowan_body lit MAE 2.74/255, beetle knight outfit 3.21,
survey-lantern coat 1.74, rootside-hearth apron 1.56; alpha>=0.5 mask
diff 0.000% on all four. Guards: new
species_underroot_texture_budget_smoke 124/0 (every colour sheet
mode=4, every depth sheet mode=0, sample resident <=1.01 B/px, full
1200x640, species compose frame lit); layers 453/0, vertex 486/0,
draw 410/0, check-only clean. Smoke floor 577 -> 578 (rebased over foundry 11:00).

Next: field_wardrobe Basis (188 colour sheets, ~551 MiB resident —
largest remaining lossless pool; 394 PNGs lack committed .import,
check shipped/optional-pack split first), renaissance (61 colour,
~179 MiB) + heritage (49 colour, ~143 MiB) wardrobe, orchard census,
arrival painted sheets.

## Wave 2026-12-19 12:45 — shipped creature sheets Basis Universal

Ratchet first: holds (941 kit GLBs avg 41.6 KB/847 tris, 0 colour
failures, 1498 total GLBs, 585 smoke files at wave start). Weakest:
draw calls, then texture memory — this wave took texture memory, but
re-aimed the queued field_wardrobe slice after audit: field/
renaissance/heritage wardrobe are excluded from web export and the
optional packs ship raw PNGs that look.gd loads via
load_png_from_buffer (then decompresses to RGBA8 cache), so import
mode there would not change web resident memory. 394 of 770 field
PNGs also lack committed .import files. Not converted; converting
them would be a desktop-only cosmetic.

Profile: shipped creature sprite sheets still lossless — underroot
creatures (10 sheets, rootglass warden 2880x1536, rest 1440x768),
hinterland chorlings (9 at 1440x768), deep foe sheets (4 at
1440x768): ~109.7 MiB resident set-wide. These load as direct
Texture2D atlases (enemy.gd regional/deep frames,
hinterland_chorling_habitats), no depth sheets, no decompress cache.
Shipped: Basis Universal (compress/mode=4) on all 23 imports.
Resident ~109.7 -> ~27.4 MiB; stored ctex 0.98 MB vs 1.25 MB PNG.
Colour check (decompressed vs source): lantern_moth lit MAE
3.21/255, rootglass_warden 0.66, wickbun 5.03, skeleton 0.51;
alpha>=0.5 mask diff 0.000% on all four. Guards: new
creature_sheet_texture_budget_smoke 42/0 (census mode=4, sample
resident <=1.01 B/px, full resolution, atlas construction, campaign
gate); vertex-colour smoke extended to willowmere_batch6 +
weeping_roots_batch7, 506/0; draw 410/0, species_underroot 124/0,
check-only clean. Smoke floor 583 -> 586.

Next: arrivals painted sheets (2, mode=1 lossy, ~12 MiB resident —
Basis quality check on painted gradients first), orchard/roots
draw-call census, species review sheets excluded-or-Basis decision.

## Wave 33 (2026-12-19 evening) — late-phase primitives joined

Ratchet first: holds (965 kit GLBs avg 41.3 KB/841 tris, 0 colour
failures, 1522 total GLBs, 596 smoke files). Weakest: draw calls
(orchard/roots vs 400 budget). Profile: spot census orchard resident
2270 surfaces / shadow casters <50 m 395, roots 2230/267, fogwood
2229/252; far-unculled already only >14 m slabs. A refusal-reason
probe found 727 resident PrimitiveMesh pieces (~106 shadow casters
<50 m at orchard) whose only merge refusal was arriving late:
interiors/scenery/actor phases build after main's one
StaticBatch.merge, so cull_unmerged ranged them 58+6 but nothing
ever joined them.

Shipped: `join_kit_landmarks` also accepts PrimitiveMesh pieces
(material_override opaque/non-billboard, no surface override,
normal-mapped only with tangents; same unnamed/no-meta/no-group/
58 m/size guards and meta opt-out as the ArrayMesh path), baking
`get_mesh_arrays()` as the single surface. Grouping is merge()'s
8 m grid for both shadow modes — the 16 m cell / 10 m cluster
schemes measured orchard runtime draws 784 -> 788 (cell AABBs
pulled into frustum/shadow splits) and were rejected for prims.

Measured same-build: resident surfaces 2270 -> 2130 (-140) at every
spot; shadow casters <50 m orchard 395 -> 370, roots 267 -> 253;
in-frustum surfaces/prims identical (157/232216 orchard,
161/262258 roots); runtime `--shot` (Compatibility, xvfb) draws
flat orchard 784 -> 784 (prims +12), roots 1108 -> 1108 (prims
identical), staticMB 241.2 -> 236.9. Honest caveat: the win is
resident/shadow-caster/static-memory, not runtime draws at the two
measured spots — joined pieces sat mostly outside those frustums.
Orchard screenshot colour-saturated, scene intact (pixel diff vs
before is animated actors/particles). Guards: draw_call_cull_smoke
410 -> 427/0 (join whole, vertex preservation, material/range kept,
named/meta/transparent/unculled/no-override refused), census named
guard for the primitive path, check-only clean.

Next: runtime draws still ~784/1108 vs 400 — remaining in-frustum
families are MultiMesh flora prims and ArrayMesh shadow casters
(164 orchard); texture memory still the load driver.

## Wave 34 (2026-12-19 evening) — scenic pockets joined, range preserved

Ratchet first: holds (965 kit GLBs avg 41.3 KB/841 tris, 0 colour
failures, 1522 total GLBs, 597 smoke files). Weakest: draw calls
(orchard 784 / roots 1108 runtime vs 400 budget). Census: in-frustum
surfaces orchard 157 / roots 161, shadow casters <50 m 370/253.
Largest named in-frustum family at both spots was the world scenic
pockets (Veilstone Glade / Honeybough Rest, 10 surfaces each):
11 named holders x ~10 unnamed shadow-off cylinders in two
materials at range 48 (Lite 28, no margin), refused by the join
sweep only for the named holder and the hard-coded 58+6 guard.
Next families: joined cells 38/33 in-frustum, actor sprites+labels
~20, flower MultiMesh patches 18/21 surfaces (3/patch: stem +
petal/eye emissive pair split by roughness 0.7 vs 0.5 — a
roughness-atlas collapse is the next flora slice), shadow casters
<36 m 240 orchard / 106 roots (ArrayMesh props + prim cells).

Shipped: `join_kit_landmarks` gains a range-preserving opt-in
(`range_end`/`range_margin`; default keeps historic 58+6 exactly):
only pieces already ranged exactly so join, the baked cell keeps
that exact range, and opt-in prims proximity-cluster instead of
the 8 m grid (which split a 1.3 m pocket across origin cell
borders). `world_scenic_pockets.dress` joins each pocket in place
per material. Measured same-build: pocket surfaces 102 -> 22
resident, 10 -> 2 in-frustum at both spots; resident surfaces
orchard 2130 -> 2050, roots 2090 -> 2010; in-frustum 157 -> 149
orchard, 161 -> 153 roots; frustum prims identical
(232216/262258), shadow casters identical. Runtime `--shot`
(Compatibility, xvfb): orchard draws 784 -> 783, roots
1108 -> 1097 (prims identical at roots; orchard +72 animated),
staticMB ~237.4 -> ~235.1/234.8. Roots screenshot colour-saturated,
scene intact (pixel diff is animated actors/particles/rain).
Guards: draw_call_cull_smoke 427 -> 432/0 (48+0 join, exact range
kept, 58+6 piece refused), world_scenic_pockets_smoke 266/0
(every pocket exactly base+accent surfaces at 48/28+0, shadow
off), kit/other-arraymesh/emissive/visibility smokes 0 failures,
census named guards, check-only clean, ratchet holds.

Next: flower/shroom emissive roughness-atlas (3 -> 2 surfaces per
MultiMesh patch), range-62 settlement attach families via the same
range-preserving opt-in (audit movers first), ArrayMesh shadow
casters; texture memory still the load driver.

## Wave 35 (2026-12-19 evening) — flower/shroom roughness atlas

Ratchet first: holds (965 kit GLBs avg 41.3 KB/841 tris, 1522 total
GLBs, colour 0 failures, 598 smoke files). Weakest: draw calls
(orchard 783 / roots 1097 runtime vs 400 budget, wave 34). Audit:
the queued flora slice was exact — every flower mesh (pink/gold/
blue) is stem + petal (emissive, roughness 0.7) + eye (emissive,
0.5) and every shroom (violet/teal/amber + _small) is stem + cap
(0.5) + spot (0.4); the emissive-atlas key included roughness, so
the pair never collapsed and each MultiMesh patch / merged prop
drew 3 surfaces (18 in-frustum at orchard, 21 at roots, wave 34).

Shipped: roughness joins albedo/emission in the constant-UV atlas.
`emissive_atlas_key` excludes roughness (a pre-existing
roughness_texture still refuses), pairs carry authored roughness,
and `emissive_atlas_material` bakes a linear (non-sRGB) red-channel
`roughness_texture` on the same texels with scalar roughness 1.0
as multiplier — authored roughness preserved to 8-bit texel
quantisation. Uniform-roughness atlases (lanterns, trees) stay
scalar with no extra texture bind. Both callers feed roughness:
scenery `_collapse_scatter` (MultiMesh flora) and StaticBatch
`merged_prop_mesh` (_prop flowers/shrooms). Vertex colour path
untouched (atlas surfaces still carry no COLOR_0).

Measured vs wave-34 main (same census spots): flower/shroom meshes
3 -> 2 surfaces (all 9 ids); in-frustum surfaces orchard 149 -> 143,
roots 153 -> 146; resident surfaces orchard 2050 -> 1977, roots
2010 -> 1941; frustum prims identical (232216/262258). Runtime
`--shot` (Compatibility, xvfb): orchard draws 783 -> 752, roots
1097 -> 1049 (animated actors vary run to run; census delta is the
exact figure), staticMB ~235.8/235.5. Screenshots colour-saturated
(mean channel spread 81/61), scene intact. Guards:
emissive_atlas_collapse_smoke 53 -> 163/0 (all 9 flora ids 2
surfaces, geometry/AABB preserved, roughness texels ~= authored,
uniform atlas scalar, roughness-textured refused),
vertex_color_material_smoke 510/0 (stale 3-surface asserts -> 2),
draw_call_cull 432/0, scenic pockets 266/0, census named guard for
the roughness atlas, colour audit 82 kits/965 GLBs/0 failures,
check-only clean, ratchet holds.

Next: range-62 settlement attach families via the range-preserving
opt-in (audit movers first), ArrayMesh shadow casters; texture
memory still the load driver.

## Wave 36 (2026-12-19 night) — range-62 settlement families joined

Ratchet first: holds (965 kit GLBs avg 41.3 KB/841 tris, 1522 total
GLBs, colour 0 failures, 599 smoke files). Weakest: draw calls
(orchard ~752 / roots ~1049 runtime vs 400 budget, wave 35). Mover
audit of the range-62 (Lite 40, margin 6) settlement attach
families: town_daily_life / town_commons / town_domestic_courts /
settlement_quiet_corner are GLB-replaced (0-2 static prims, no
same-material pairs — no gain, left alone); the prim-rich families
are hamlet_gardens (9 static prims/garden), lebellia_ward_life
(11/ward), regional_festivals (~13 stage prims), hinterland
waystations (shelter prims, margin 0) and hinterland domiciles
(~10 prims/building, shadow-on). Movers in each (plant holders,
ward flags, festival ornaments/vanes, waystation cloth) rotate in
tick and were previously unmarked.

Shipped: movers meta-marked (join opt-out), then each holder joins
in place via the wave-34 range-preserving opt-in at its exact
62/40 range (margin 6, waystations 0): hamlet meshes 63 -> 45 per
region, ward props 180 -> 84, festival meshes 17-22 -> 9-11,
domiciles join per material with shadow mode preserved. GLB props
(meta holders), sprites and labels untouched; no save change.

Measured: census resident surfaces village 1927 -> 1866, orchard
1977 -> 1914, roots 1941 -> 1880; in-frustum village 247 -> 244
(festival family 10 -> 7), orchard 143 -> 141, roots 146 -> 146;
frustum prims identical at orchard/roots (232216/262258). Guards:
draw_call_cull 432 -> 504/0 (joined cells keep range 62, family
mesh ceilings, movers survive + tick), opt_visibility 1320/0,
hamlet 596/0, hidden places 666/0; capital wards 18 failures and
festival culture 4 failures are identical on clean main
(pre-existing, verified by stash baseline). Check-only clean,
ratchet holds.

Next: ArrayMesh shadow casters; texture memory still the load
driver.

## Wave 37 (2026-12-19 night) — ground-hugging shadow sweep + particle casters off

Ratchet first: holds (965 kit GLBs avg 41.3 KB/841 tris, 1522 total
GLBs, colour 0 failures, 600 smoke files). Weakest: draw calls
(orchard ~752 / roots ~1049 runtime vs 400 budget, wave 36). Audit
(AABB-centre < 36 m, the sun's PSSM range; census <50 m orchard 354 /
roots 238 shadow surfaces): the tall ArrayMesh casters are joined
canopy/prop cells that must keep casting, but ~23 orchard / ~10 roots
surfaces top out at <= 0.35 m (flat path/rug slabs, puddle discs,
ankle-high merged-prop remainders) and every GPUParticles3D emitter
(motes/weather/swamp fx, 4-5 surfaces/spot) kept the default
cast_shadow — each redrawn into both PSSM splits for a shadow sliver
hidden under itself.

Shipped: `StaticBatch.shadow_off_ground_hugging` — same findable
guards as cull_unmerged (unnamed, no script/groups/children; joined
cells may carry only cell meta), plain-holder transforms accumulated
so raised pieces keep casting; oversized pieces keep theirs unless
truly flat (<= 0.08 m thick, top <= 0.12 m). Runs at merge() end
(main/region/room streams) and in main after the join + game-phase
cull. All six particle creation sites set cast_shadow OFF. No save
change, no geometry/material change.

Measured same-build: census shadow casters <50 m orchard 354 -> 319,
roots 238 -> 212; in-frustum surfaces flat (141/146), frustum prims
identical (232216/262258), resident surfaces flat (1914/1880).
Runtime `--shot` (Compatibility, xvfb): orchard draws 752 -> 687,
roots 1047 -> 958 (animated actors vary; census delta is exact).
Screenshots colour-saturated (mean channel spread 81.8/61.1 vs
81.3/60.9 before), tree/stall shadows intact. Guards: draw_call_cull
504 -> 515/0 (low/cell/flat off; tall/raised/named/meta/slab keep;
idempotent), opt_visibility 1320/0, draw census shadow floor
117 -> 129 with named guards, check-only clean, ratchet holds.

Next: remaining shadow casters are tall joined cells / MultiMesh
tree patches / actor sprites (all load-bearing); texture memory is
the load driver, then systems.

## Wave 39 slice B (2026-12-20) — painted plates Basis Universal

Ratchet first: holds (965 kit GLBs avg 41.3 KB/841 tris, 0 colour
failures, 1522 total GLBs, 602 smoke files). Weakest: draw calls
(~687 orchard / ~958 roots runtime vs 400 budget, wave 37), then
texture memory — this slice took texture memory, the queued
arrivals painted-sheet item gated on a gradient quality check.

Full census of shipped (non-export-excluded) textures: every
sprite/layer colour set is already Basis; the largest remaining
lossless pool is the *_d depth sheets (layers ~466 MiB + underroot
~95 MiB set-wide), which stay lossless on purpose (look.gd
nearest-depth compositing, ~1-grey-level ramps — Basis error could
flip layer ordering). Field/renaissance/heritage wardrobe remain
web-excluded optional-pack raw PNGs (import mode cannot change web
resident). The largest safe convertible set was the painted
plates: arrival crests chimecross 1536x1024 + cloudgrove
1518x1036 (mode=1 lossy RGBA, 12.0 MiB resident), title 1280x720
(mode=1, RGB 2.64 MiB, hud.gd preload at boot), Lebellia town
atlas 1280x1190 (mode=0, RGB 4.36 MiB, windows.gd guide) — 19.0 MiB
resident set-wide, all direct TextureRect plates, no depth data,
no decompress-and-cache. Shipped: Basis Universal (compress/mode=4)
on all 4 imports. Resident 19.0 -> 5.34 MiB set-wide (1 B/px
transcoded DXT5/ETC2 incl. block padding on the two
non-multiple-of-4 plates).

Gradient/alpha check (decompressed vs source PNG): Basis lit MAE
chimecross 2.76/255, cloudgrove 3.34, title 0.96 — all BETTER than
the previous lossy import (3.97 / 4.16 / 2.71); town atlas 0.21
(was lossless 0). Alpha>=0.5 mask diff <=0.040% (crests), 0.000%
(title/town). Honest caveat: stored .ctex grows 1.63 -> 3.27 MiB
total — the old lossy WebP-style encoding was download-leaner on
painted gradients; this trades ~1.6 MiB one-time download for
13.7 MiB resident GPU memory (title plate is boot-resident, crests
lazy-load one at a time). Storybook/icons/UI sheets (~7 MiB across
~500 tiny sheets) stay lossless: pixel-crisp UI, Basis stored size
would not reliably shrink.

Guards: new painted_plate_texture_budget_smoke 25/0 (every plate
mode=4, full resolution, resident <=1.01 B/px, set <=5.6 MiB,
decompressed colour variance); arrival_lazy_load 19/0,
cloudgrove_arrival 0 failures, creature_sheet budget 42/0,
check-only clean. Smoke floor 602 -> 603. Note: fresh-checkout
first import now Basis-encodes 4 more plates (one-time); reuse
import caches.

Next: texture memory — no large safe shipped pool remains outside
depth sheets (deliberate) and tiny UI sheets; draw calls / systems
are the remaining dimensions.

## Wave 40 (2026-12-20) — unified body+glow surface (2 -> 1)

Ratchet first: holds (965 kit GLBs avg 41.3 KB/841 tris, 1522 total
GLBs, colour 0 failures, 606 smoke files). Weakest: draw calls
(orchard ~687 / roots ~958 runtime vs 400 budget, wave 37).
Census: in-frustum surfaces orchard 141 / roots 146, shadow casters
<50 m 319/212, resident surfaces 1914/1880. Largest remaining
family was two-surface body+glow meshes left by the earlier
collapses — 52 shadow-off + 20 shadow-on MultiMesh patches and ~60
MeshInstances resident (flower/shroom patches, grove trees,
lantern strings, merged props), each surface a main draw and the
shadow-on ones a draw per PSSM split.

Shipped: `StaticBatch.unify_body_glow` — the emissive atlas gains a
leading body texel (albedo white, emission black, body roughness),
body albedo rides vertex colour (collapsed bodies already carry it;
plain bodies fill it per-vertex), glow vertices get white vertex
colour and UVs shifted one texel. Applied in `scenery.mesh_of`
(grove/flora patches + landmarks; kit/field ids untouched) and
`merged_prop_mesh`. Refuses unless materials are
fingerprint-identical except albedo/emission/roughness/vertex-
colour/filter, both opaque non-billboard non-triplanar with no
other UV-sampled texture and no UV2/custom/bone arrays. Unified
materials are content-cached so identical glow pairs still join
across prop types; `see_through` now duplicates before mutating
fade so it cannot leak through the shared material. Geometry,
normals, tangents, winding verbatim; authored albedo/emission/
roughness preserved to 8-bit texel quantisation.

Emission operator fix (found by screenshot): atlas materials used
the authored Add operator, which sums white x peak ON TOP of the
texel — glow texels blew to white (pink petals rendered white) and
a body texel would have inherited it (white stems in the first
after-shot). Atlas + unified materials now use Multiply, so texel
x white x peak is the authored emission exactly and the body texel
stays dark; mean channel spread orchard 81.7 -> 84.0, roots
61.2 -> 62.0 (more saturated, stems green, caps coloured).

Measured same-build census: resident surfaces orchard 1914 -> 1729,
roots 1880 -> 1700, village 1866 -> 1697, fogwood 1877 -> 1695;
in-frustum orchard 141 -> 117, roots 146 -> 128, village
244 -> 216, fogwood 84 -> 70; shadow casters <50 m orchard
319 -> 250, roots 212 -> 167, village 280 -> 219, fogwood
223 -> 167; frustum prims ~identical (232216 -> 232064 orchard,
262258 -> 262572 roots, joined-cell AABB edges). Runtime `--shot`
(Compatibility, xvfb): orchard draws 687 -> 627, roots 864 -> 808
(same-build before; animated actors vary prims). Guards:
emissive_atlas_collapse 163 -> 173/0 (1-surface flora/trees/
lantern/stall, body texel dark, operator multiply, synthetic
refusals), vertex_color_material 509/0, draw_call_cull 444/0
(fewer scenic nodes to check; vista surfaces ceiling 70 -> 48),
opt_visibility 1320/0, scenic pockets 266/0, other-arraymesh
57/0, kit-landmark join 16/0, census named guards, colour audit
82 kits/965 GLBs/0 failures, ratchet holds. No save change.

Next: remaining in-frustum is joined vc cells + actor sprites/
labels + MultiMesh patches now 1 surface each; shadow casters are
tall joined cells / grove patches / actor sprites. Texture memory
and systems are the other dimensions.

## Wave 41 (2026-12-20) — absorb singleton vc pieces into joined cells

Ratchet first: holds (965 kit GLBs avg 41.3 KB/841 tris, 1522 total
GLBs, colour 0 failures, 606 smoke files). Weakest: draw calls
(orchard 627 / roots 807 runtime vs 400 budget, wave 40).
Census: joined vertex-colour cells are the largest in-frustum
family (26 shadow-off + 6 unified shadow-on surfaces at orchard,
one dominant plain-vc fingerprint split only by distance-fade),
and 108 eligible single-surface vc pieces stayed unjoined after
`join_kit_landmarks` (singleton 16 m cells / 10 m shadow clusters
/ fingerprint singletons), each its own draw.

Shipped: absorb-into-cell in `join_kit_landmarks` — a shadow-off
fully-unjoined single-surface piece bakes into a
same-fingerprint/range cell baked in the same call when the union
AABB diagonal stays <= 22 m and grows the cell diagonal by
<= 6 m (best-growth-first; union recomputed against the growing
cell AABB). The cell count does not grow, so the piece's draw
disappears; geometry, normals, tangents, UVs and vertex colours
bake verbatim through the same entry baker the join uses (now
factored into `_append_join_entry`; packed-array copy-on-write
refs dropped before appending or boot bake goes quadratic).

Measured same-build runtime `--shot` (Compatibility, xvfb):
orchard draws 627 -> 624, prims 592130 -> 592694 (+0.10%); roots
draws 807 -> 806, prims 648810 -> 649342 (+0.08%); village
281/616704 and fogwood 298/176264 flat. Census resident surfaces
orchard 1729 -> 1714, roots 1700 -> 1685; shadow casters <50 m
flat (250/167). Screenshot saturation unchanged (mean channel
spread orchard 83.9 -> 84.0, roots 62.1 -> 62.0).

Rejected with numbers, same wave: shadow-on absorb (orchard
prims +3624, draws flat — caster AABB expansion pulls cells into
both PSSM splits); tighter caps union <= 20/growth <= 2 and
<= 22/<= 4 (absorbed pieces sat outside the spot frustums, draws
flat); looser <= 24/<= 8 (one more orchard draw, prims +1.0%);
singleton pair-joining at union <= 18/14/12 (orchard runtime
draws 627 -> 631/633/628 despite 50 fewer resident surfaces —
pair AABBs enter frustum/shadow splits the singletons missed);
cell pair-merge and radius cell-join in multi-spot sim (prims
+1.7% to +6.2% of the vc subset, repeating the killed cell-join
regression). MultiMesh patch baking across types at a patch
centre was not attempted: baked instance vertices would cost
~6 MB per patch centre resident.

Guards: kit_landmark_join 16 -> 25/0 (absorb bakes, meta counts,
colour survives; shadow-on and far singletons refused),
other_arraymesh 57/0, vertex_color_material 509/0,
emissive_atlas_collapse 173/0, draw_call_cull 444/0,
opt_visibility 1320/0, scenic pockets 266/0, orchard placement
1409/0, draw census named guards for the absorb caps, colour
audit 82 kits/965 GLBs/0 failures, ratchet holds, check-only
clean. No save change, no [deploy].

Next: remaining in-frustum is joined vc cells + MultiMesh patches
(1 surface each, ~16 per patch centre across flora types) +
actor sprites/labels; shadow casters are tall joined cells /
grove patches / actor sprites.
