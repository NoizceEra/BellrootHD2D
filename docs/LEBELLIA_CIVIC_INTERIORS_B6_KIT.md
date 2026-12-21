# Lebellia civic interiors kit, batch 6 (observatory + posthouse)

12 props, 6 per room, built and placed in the same slice.
Generator: `tools/build_lebellia_civic_interiors_b6.py` (Blender
headless; packs to the `tools/pack_kit_glbs.py` format in-script:
quantized normals/COLOR_0, no UVs). Assets:
`art/models/lebellia_civic_interiors_b6/` (+ `MANIFEST.json`).
Placement: `scripts/lebellia_civic_b6_props.gd`, hooked
from `Interiors._room` so props stream with their room. Smoke:
`tools/lebellia_civic_b6_placement_smoke.gd`. Shot:
`tools/lebellia_civic_b6_rooms_shot.gd`.

The two capital civic rooms with no bespoke kit yet (code
furniture in `scripts/lebellia_civic_interiors.gd` + thin-room
pair only; b2/b3/b5 covered court/exchangehall/foundry/
conservatory/embassyhall/freighthall, b4 hearth/guildhall/
archive). Each room distinct by keeper trade (rat/owl capital
civic identity) and palette — observatory slate-blue `768ca8`
/ pale `d5e3e4`, posthouse teal `638a80` / pale `f0c999` —
silhouettes distinct from the thin-room pair (observatory star
chart desk + lens telescope, posthouse sorting table + parcel
scale counter) and the civic code furniture — no generic
furniture set:

| Room | Keeper | Props |
|---|---|---|
| lebellia_observatory | Surveyor Vesper | observatory_charter_route_cord_board, observatory_lens_cleaning_bench, observatory_survey_chain_reel_rack, observatory_star_fixing_slate_stand, observatory_rumor_checking_ledger_desk, observatory_lower_survey_marker_crate |
| lebellia_posthouse | Postkeeper Lint | posthouse_uncharted_letter_blank_shelf, posthouse_wax_seal_warming_stand, posthouse_traveler_bundle_tie_rack, posthouse_road_home_parcel_cradle, posthouse_returned_letter_reading_desk, posthouse_dispatch_bell_rope_stand |

Story details: Vesper pins charter routes with cord on a blank
chart, cleans lenses beside a hand telescope, reels survey
chain next to flagged stakes, fixes stars on a slate easel,
checks rumors against a ledger with chart rolls and a
magnifier, and crates lower-survey route markers; Lint shelves
blank letters for uncharted addresses, warms wax beside seal
stamps, ties traveler bundles with blank tags, cradles
road-home parcels, reads returned letters by lamp, and rings
the dispatch bell by rope. Blank labels/pages/charts only (no
text/numerals); weather fixed per region, no player weather
bells. 2.5D: props are set dressing inside the fixed authored
camera frame, silhouettes readable from the room camera.

Placement: north/mid side-wall segments (x +-5.15, z -3.3/-0.6
observatory, z -2.95/-0.6 posthouse — north pair nudged south
to clear the pigeonholes at x +-4.5, z -3.9 — yaw +-PI/2,
scale 0.75) and south entry flanks (x +-3.0, z 3.7, yaw 0,
scale 0.85). Civic code furniture (x +-3.7, z -1.9), north
wall panels (x +-4.6, z -4.11), thin-room pair (observatory
(-5.1,3.15)/(5.0,1.7), posthouse (-5.0,3.2)/(5.0,1.7)), record
stand (0,-2.15), host (-3.9,2.2), entry corridor (x -1.4..1.4)
and entry/rest/inspect/chest/gather/counter spots stay clear
(smoke-checked against manifest footprints, existing furniture
and sibling props; smoke also source-locks the
`Interiors._room` hook line). Colliders on all 12, sized to
footprint. Shared vertex-colour material, shadow off, no new
lights: +6 draw calls per dressed room, none outdoors
(C04.7/C04.8).

Weight: lean by design — avg 21.9 KB / 410 tris per prop (max
33.1 KB / 640 tris, kit budget 1500 tris), pulling kit average
bytes/tris down for the quality ratchet.
