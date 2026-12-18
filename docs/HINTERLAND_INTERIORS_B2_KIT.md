# Hinterland interiors kit, batch 2 (Cloudgrove trio enrichment)

12 props, 4 per Cloudgrove hinterland room, built and placed in the
same slice. Generator: `tools/build_hinterland_interiors_b2.py`
(Blender headless). Assets: `art/models/hinterland_interiors_b2/`
(+ `MANIFEST.json`). Placement:
`scripts/hinterland_b2_interior_props.gd`, hooked from
`Interiors._room` so props stream with their room. Smoke:
`tools/hinterland_b2_placement_smoke.gd`. This finishes the
thin-room enrichment queue from batch 1
(`docs/HINTERLAND_INTERIORS_KIT.md`): all nine hinterland resident
rooms now carry resident-trade props.

Each set is tied to the resident in
`scripts/hinterland_residents.gd` and the room's chorling — no
generic furniture set:

| Room | Resident | Props |
|---|---|---|
| aether_windhouse | Cirrus, Sailwright | aether_sail_pattern_frame, aether_kite_silk_rack, aether_wind_vane_bench, aether_spoolfin_perch |
| starweft_lens | Vesper, Sky observer | starweft_lens_cradle, starweft_star_chart_desk, starweft_skydew_still, starweft_starpip_perch |
| nimbus_camp | Lark, Travelling cartographer | nimbus_upside_down_map_board, nimbus_camp_log_stand, nimbus_driftglass_sorter, nimbus_coppercoil_pack |

Story details: the sail frame's two return arrows point opposite
ways, neither crossed out; the spare lens tilts down beneath the
branch and the chart desk leaves a blank next page; Lark's map
hangs upside down with its route string and compass rose. Blank
charts/maps only, no text/numerals; weather fixed per region, no
player weather bells.

Placement: compact footprints (<=1.92m wide) take the west/east
walls, two per side, clear of kind furniture (atelier
tables/sail panels, observatory lens/barrels, home cot/table).
Entry corridor, entry/rest/inspect/chest/gather spots, resident
spot (-3.55,2.65) and rootway floor grate (3,2.15) clear
(smoke-checked against manifest footprints). Colliders on all 12
(large furniture). Shared vertex-colour material, shadow off, no
new lights: +4 draw calls per room, none outdoors (C04.7/C04.8).

Weight: lean by design — avg 46.9 KB / 467 tris per prop (kit
budget 1500 tris), pulling kit average bytes/tris down for the
quality ratchet.
