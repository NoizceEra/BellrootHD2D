# Cloudgrove interiors kit, batch 3 (six thinnest Cloudgrove rooms)

12 props, 2 per room, built and placed in the same slice for the
six Cloudgrove rooms the thin-room audit (#252) found at one
bespoke GLB each. Generator:
`tools/build_cloudgrove_interiors_b3.py` (Blender headless).
Assets: `art/models/cloudgrove_interiors_b3/` (+ `MANIFEST.json`,
packed to the `tools/pack_kit_glbs.py` format: quantized
normals/COLOR_0, no UVs). Placement:
`scripts/cloudgrove_b3_interior_props.gd`, hooked from
`Interiors._room` so props stream with their room. Smoke:
`tools/cloudgrove_b3_placement_smoke.gd`. Shot:
`tools/cloudgrove_b3_rooms_shot.gd`.

Each pair is tied to the room's trade/lore in `scripts/interiors.gd`
and the Cloudgrove owl sky palette (lapis/gold/dew/moon) — no
generic furniture set:

| Room | Trade | Props |
|---|---|---|
| dewdrift | dew gardens | dewdrift_dew_funnel_rack, dewdrift_mist_pump_bench |
| cloudbell | bellmaker's tones | cloudbell_tuning_fork_rack, cloudbell_rope_winch |
| throne | Skyhall council | skyhall_council_perch_arc, skyhall_sky_chart_easel |
| driftglass | route-shard archive | driftglass_shard_cabinet, driftglass_ledger_sorting_desk |
| moonweave_reading | Quill, blue-ink crossings | moonweave_blue_ink_desk, moonweave_crossing_ledger_stand |
| silverwind_herbarium | Serein, suspended baskets | silverwind_herb_press_table, silverwind_seed_journal_desk |

Blank labels/charts/ledgers only (no text/numerals, star beads
carry no routes); lantern motif; weather fixed per region, no
player weather bells. 2.5D: props are set dressing inside the
fixed authored camera frame, silhouettes readable from the room
camera.

Placement: greenhouse rooms flank the north bespoke prop
(x +-3.2, z -3.55, scale 0.85, clear of the x +-4.8 beds);
archive/hall rooms hug the SW/E walls (x +-5.1, z 3.15,
scale 0.9); bellhouse west wall + SE corner clear of the existing
bell frame. Existing bespoke GLBs, kind furnishings, entry
corridor and entry/rest/inspect/chest/gather/counter spots stay
clear (smoke-checked against manifest footprints). Colliders on
all 12. Shared vertex-colour material, shadow off, no new lights:
+2 draw calls per dressed room, none outdoors (C04.7/C04.8).

Weight: lean by design — avg 27.2 KB / 586 tris per prop (kit
budget 1500 tris, ratchet note #232 avg <=850), pulling kit
average bytes/tris down for the quality ratchet.

Next interior slice: rootways bramble/sky/fen + smithy
(thinnest-room audit #252), then lebellia civic b3
(observatory + posthouse).
