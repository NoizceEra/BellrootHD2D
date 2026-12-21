# Willowmere interiors kit, batch 3 (six turtle rooms)

12 props, 2 per Willowmere room, built and placed in the same
slice. Generator: `tools/build_willowmere_interiors_b3.py`
(Blender headless; packs to the `tools/pack_kit_glbs.py` format
in-script: quantized normals/COLOR_0, no UVs). Assets:
`art/models/willowmere_interiors_b3/` (+ `MANIFEST.json`).
Placement: `scripts/willowmere_b3_interior_props.gd`, hooked
from `Interiors._room` so props stream with their room. Smoke:
`tools/willowmere_b3_placement_smoke.gd`. Shot:
`tools/willowmere_b3_rooms_shot.gd`.

Turtle reed/shell/marsh identity, silhouettes distinct from the
`willowmere_interiors` kit (woven counter, trade scale,
shell-tablet shelf, lily lantern, tea hearth, rug set, feather
screen, chime curtain, ledger desk, shell bed nook, seed
cabinet, basket stack) and the `willowmere_interiors_b2` kit
(peat-tea urn, chorling perch, flood-mark pole, tablet press,
lantern braid rack, reed sorter, egg basket, herb rack, rope
coil stand, tide bell, winnowing tray, sprout rack) already in
these rooms — no generic furniture set:

| Room | Props |
|---|---|
| willow_reedmarket (Reedmarket Rest) | reedmarket_shell_polish_bench, reedmarket_marsh_map_scroll_rack |
| willow_archive (Willow Archive) | archive_tide_chart_drafting_table, archive_shell_ink_grinding_stand |
| willow_row_reed (Reedsmith Cottage) | reedsmith_reed_dye_vat_stand, reedsmith_shell_button_press |
| willow_row_heron (Heron House) | heron_reed_fishing_creel_stand, heron_feather_quill_writing_desk |
| willow_quay_hut (Quay Keeper's Hut) | quay_lantern_oil_barrel_rack, quay_sailcloth_mending_frame |
| willow_sedge_kiosk (Sedgewater Seed Kiosk) | sedge_seed_label_press, sedge_marsh_water_sampling_stand |

Story details: the Reedmarket polishes turtle shells and racks
blank marsh-map scrolls; the Archive drafts tide charts and
grinds shell ink; the Reedsmith dyes reed bundles and presses
shell buttons; Heron House hangs fishing creels and writes
with feather quills; the Quay Keeper racks lantern oil and
mends patched sailcloth; the Sedgewater kiosk presses blank
seed labels and samples marsh water in labelled bottles.
Blank maps/charts/labels/pages only (no text/numerals);
weather fixed per region, no player weather bells. 2.5D:
props are set dressing inside the fixed authored camera frame,
silhouettes readable from the room camera.

Placement: the b1/b2 pairs and kind furnishings already claim
the side and south walls, so eleven props take the free
north-wall band (z -3.05..-3.2, scale 0.85) in gaps between
inn beds, archive shelves/globe, row/quay north bed-loom/
hearth/oars tables and the sedge counter/shelf, clear of the
north-wall shelves (x +-1.8, z -4.2); the sedge sampling stand
takes the free mid-east floor (3.6, 1.4). Entry corridor
(x -1.4..1.4) and entry/rest/inspect/chest/gather/counter
spots (incl. reedmarket (2.8,-1.2), sedge (-3.4,-1.7)) stay
clear (smoke-checked against manifest footprints and existing
furniture). Colliders on all 12, sized to footprint. Shared
vertex-colour material, shadow off, no new lights: +2 draw
calls per dressed room, none outdoors (C04.7/C04.8).

Weight: lean by design — avg 27.6 KB / 547 tris per prop (max
40.3 KB / 812 tris, kit budget 1500 tris), pulling kit average
bytes/tris down for the quality ratchet.
