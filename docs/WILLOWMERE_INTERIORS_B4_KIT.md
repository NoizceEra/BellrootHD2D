# Willowmere interiors kit, batch 4 (six turtle rooms)

12 props, 2 per Willowmere room, built and placed in the same
slice. Generator: `tools/build_willowmere_interiors_b4.py`
(Blender headless; packs to the `tools/pack_kit_glbs.py` format
in-script: quantized normals/COLOR_0, no UVs). Assets:
`art/models/willowmere_interiors_b4/` (+ `MANIFEST.json`).
Placement: `scripts/willowmere_b4_interior_props.gd`, hooked
from `Interiors._room` so props stream with their room. Smoke:
`tools/willowmere_b4_placement_smoke.gd`. Shot:
`tools/willowmere_b4_rooms_shot.gd`.

Turtle reed/shell/marsh-trade identity, each prop distinct by
room keeper/trade and distinct from the `willowmere_interiors`
kit (woven counter, trade scale, shell-tablet shelf, lily
lantern, tea hearth, rug set, feather screen, chime curtain,
ledger desk, shell bed nook, seed cabinet, basket stack), the
`willowmere_interiors_b2` kit (peat-tea urn, chorling perch,
flood-mark pole, tablet press, lantern braid rack, reed sorter,
egg basket, herb rack, rope coil stand, tide bell, winnowing
tray, sprout rack) and the `willowmere_interiors_b3` kit
(shell-polish bench, marsh-map scroll rack, tide-chart drafting
table, shell-ink grinding stand, reed dye vat, shell-button
press, fishing creel stand, feather-quill desk, lantern-oil
rack, sailcloth mending frame, seed-label press, marsh-water
sampling stand) already in these rooms — no generic furniture
set:

| Room | Props |
|---|---|
| willow_reedmarket (Reedmarket Rest) | reedmarket_mud_boot_drying_rack, reedmarket_guest_shell_hook_rack |
| willow_archive (Willow Archive) | archive_flood_account_comparison_stand, archive_root_journey_scroll_cradle |
| willow_row_reed (Reedsmith Cottage, Orra) | reedsmith_wet_reed_steaming_rack, reedsmith_finished_braid_hanging_rail |
| willow_row_heron (Heron House, Hesh) | heron_wading_stilt_rack, heron_molted_feather_sorting_stand |
| willow_quay_hut (Quay Keeper's Hut) | quay_lantern_wick_trimming_bench, quay_boat_hook_rack |
| willow_sedge_kiosk (Sedgewater Seed Kiosk) | sedge_germination_test_tray_stand, sedge_dried_seed_pod_sorting_table |

Story details: the Reedmarket dries guests' mud boots over a
drip trough and hangs their wraps on shell hooks; the Archive
compares the two flood accounts side by side and cradles the
lost-root and journey scrolls; Orra steams wet reed bundles
before braiding and hangs finished lantern braids; Hesh racks
marsh wading stilts and grades molted feathers; the Quay Keeper
trims lantern wicks and racks boat hooks with blank berth tags;
the Sedgewater kiosk germination-tests seed trays and sorts
dried seed pods. Blank accounts/scrolls/tags/pages only (no
text/numerals); weather fixed per region, no player weather
bells. 2.5D: props are set dressing inside the fixed authored
camera frame, silhouettes readable from the room camera.

Placement: the b4 pair takes the north side-wall segments
(x +-5.15..5.35, z -3.3, yaw +-PI/2, scale 0.75, nudged out
where authored depth must clear row/quay beds, loom, hearth and
oars), clear of the b1/b2 side and south pairs, the b3 north
band and code furniture. Archive shelves/globe block that band,
so its low pair sits in the north corners (x +-4.95, z -3.95,
yaw PI, scale 0.62); reedmarket inn beds block the west
segment, so the boot rack takes the free mid-west floor
(-3.4, 1.7). Entry corridor (x -1.4..1.4) and
entry/rest/inspect/chest/gather/counter spots (incl. reedmarket
(2.8,-1.2), sedge (-3.4,-1.7)) stay clear (smoke-checked
against manifest footprints and existing furniture). Colliders
on all 12, sized to footprint. Shared vertex-colour material,
shadow off, no new lights: +2 draw calls per dressed room, none
outdoors (C04.7/C04.8).

Weight: lean by design — avg 23.4 KB / 432 tris per prop (max
31.5 KB / 612 tris, kit budget 1500 tris), pulling kit average
bytes/tris down for the quality ratchet.
