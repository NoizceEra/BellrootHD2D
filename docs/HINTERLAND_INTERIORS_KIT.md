# Hinterland interiors kit, batch 1 (thin-room enrichment)

12 props, 2 per thin hinterland room, built and placed in the same
slice. Generator: `tools/build_hinterland_interiors.py` (Blender
headless). Assets: `art/models/hinterland_interiors/` (+
`MANIFEST.json`). Placement: `scripts/hinterland_interior_props.gd`,
hooked from `Interiors._room` so props stream with their room.
Smoke: `tools/hinterland_interiors_placement_smoke.gd` (316/0).

Each pair is tied to the resident in
`scripts/hinterland_residents.gd` — no generic furniture set:

| Room | Resident | Props |
|---|---|---|
| bramble_cabin | Alder, Woodland keeper | bramble_seed_tally_board, bramble_keeper_tool_wall |
| clover_pavilion | Pippa, Seed gardener | clover_seed_sorting_table, clover_petal_planters |
| oldroot_shrine | Sedge, Wayside keeper | oldroot_calendar_ring, oldroot_offering_shelf |
| moonreed_hut | Nerin, Reedweaver | moonreed_loom_frame, moonreed_tide_thread_rack |
| shellsong_vault | Tallow, Shell archivist | shellsong_tablet_shelf, shellsong_listening_shells |
| tideglass_lodge | Mallow, Marsh host | tideglass_guestbook_stand, tideglass_host_tea_shelf |

Story details: the calendar ring has one missing season bead; the
loom cloth and thread rack carry tide-mark stripes/rows; the
guestbook strokes are blank journeys, not dates. Batch 2 (next
assets slice): Cloudgrove trio aether_windhouse / starweft_lens /
nimbus_camp, same pattern.

Placement: greenhouse beds and archive shelves already line the
side walls, so clover/oldroot/shellsong props take the north wall
(archive second prop east-south); home/atelier props take west/east
walls. Entry corridor, entry/rest/inspect/chest/gather spots,
resident spot (-3.55,2.65) and rootway floor grate (3,2.15) clear
(smoke-checked against manifest footprints). Colliders on all 12
(large furniture). Shared vertex-colour material, shadow off, no
new lights: +2 draw calls per room, none outdoors (C04.7/C04.8).

Weight: lean by design — avg 46.0 KB / 461 tris per prop (kit
budget 1500 tris), pulling kit average bytes down for the quality
ratchet. Blank labels/charts only, no text/numerals; weather fixed
per region, no player weather bells.
