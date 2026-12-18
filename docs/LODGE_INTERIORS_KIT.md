# Lodge interiors kit (six lodges enrichment)

12 props, 2 per lodge room, built and placed in the same slice.
Generator: `tools/build_lodge_interiors.py` (Blender headless).
Assets: `art/models/lodge_interiors/` (+ `MANIFEST.json`).
Placement: `scripts/lodge_interior_props.gd`, hooked from
`Interiors._room` so props stream with their room.
Smoke: `tools/lodge_interiors_placement_smoke.gd`.

Each pair is tied to the keeper's trade in `scripts/lodge_life.gd`,
with the lodge accent palette — no generic furniture set:

| Room | Keeper | Props |
|---|---|---|
| lodge_marsh | Sedgewick, Reedkeeper | marsh_plank_rack, marsh_stew_hearth |
| lodge_amber | Aster, Vane Tender | amber_vane_workbench, amber_chime_rack |
| lodge_glass | Nacre, Glass Brewer | glass_brewing_stand, glass_vial_cabinet |
| lodge_ember | Cinderwick, Kiln Keeper | ember_kiln_toolrack, ember_tonic_crates |
| lodge_star | Vesper, Star Cartographer | star_chart_desk, star_wind_orrery |
| lodge_root | Morrow, Last Lamplighter | root_lantern_wall, root_shard_lamp_bench |

Placement: west/east walls with per-lodge offsets inside the 12x9
room; bed NW, keeper counter centre-north, hospitality table SE,
entry corridor, rest/inspect/chest/gather/counter spots clear
(smoke-checked against manifest footprints). Colliders on all 12
(large furniture). Shared vertex-colour material, shadow off, no
new lights: +2 draw calls per lodge room, none outdoors (C04.7/8).

Weight: lean by design — avg 55.9 KB / 565 tris per prop
(kit budget 1500 tris), which pulled the kit average bytes back
under the quality-ratchet ledger max after the Sunleaf kit pushed
it over (`tools/quality_ratchet.py` holds again). Blank labels and
charts only, no text/numerals; weather fixed per region, no player
weather bells.
