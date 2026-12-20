# Bell Tower Drought kit

12 low-poly GLB props in `art/models/bell_tower_drought/` for the
Chapter I climax: the Parched Warden / Bell Tower arena, drought giving
way to first rain. Built by the Bellroot Asset Foundry (autonomous
asset cycle, owner-approved 2026-12-17). Placed 2026-12-18 by the
Ember placement lane in `scripts/scenery.gd` (`_bell_tower_drought`,
`TOWER_DROUGHT_PLAN`): empty frame as north backdrop centre, Warden
perch + resonance stone flanking, crafting side along the east wall,
drought west (dry well, cracked field) giving way to rain along the
south/south-east (Chorling basin, puddle basin, rain barrel, sluice).
Arena centre, gate approach, tower, lamps and trees clear; kit
landmarks cull at 58 m, shared vertex-colour material, no new lights.
Not owner art approval.

Tower-arena variants, distinct from the existing `chimecross_story`
`rain_bell_shrine` / `sluice_gate`: the frame here is empty-slung and
weathered, the sluice is a stand-alone paddle wheel over a channel.

## Lore / use served
- Drought side (dry ochre, cracked earth): `cracked_bell_frame_arch`
  (empty weathered frame, waiting rope loop — no bell and no hint of
  any cause; the Bell's maker/crack stay unanswered),
  `parched_warden_perch_ring` (Warden lookout ring, blank banner),
  `drought_cracked_field_patch` (tilted parched plates, bowed stalks,
  blank marker board, empty bucket), `dry_well_bucket` (empty bucket
  on the rim), `bell_rope_coil_post` (spare coils, hand loop).
- Rain-return side (rain teal, moss returning): `rain_return_puddle_basin`
  (rippling basin under a drip spout), `first_rain_barrel` (droplets
  falling into a full barrel, cups ready), `sluice_wheel_stand`
  (paddle wheel over a narrow channel), `chorling_drizzlet_perch_basin`
  (open perch + swing over a drizzle basin — Chorlings prominent,
  never caged). Sprouts and puddles creep into even the dry props:
  the turn has begun.
- Resonance/materials: `resonance_mark_stone` (plain concentric
  brass/teal rings, warm centre — marks only, no glyphs or numerals),
  `cloudsilver_ingot_cradle` (pale ingots, no origin told),
  `resonant_wood_log_rack` (ringed end grain, mallet resting).
- Cozy storybook, never grim; blank boards only; lanterns stay lit —
  the chapter ends on a light. No open mystery (Bell maker/crack,
  energy source, XII, Listener, wall builder, Chorling origins) is
  answered visually.

## Placement guidance (unplaced)
- Arena ring: frame arch as backdrop centre, Warden perch ring and
  resonance stone flanking, rope post + log rack + ingot cradle as
  crafting-side dressing. Keep the arena floor and camera line clear;
  colliders on landmarks only (frame posts, well, basin, stone).
- Drought→rain gradient: field patch / dry well on the parched side,
  basin / barrel / sluice / Chorling basin on the wet side.
- Suggested scale 1.1–1.3 at placement. Pads are cracked-earth discs;
  sink ~0.1 m if the arena floor is already dressed.

## Props
See `art/models/bell_tower_drought/MANIFEST.json` for per-prop tris,
sizes and descriptions. Generator: `tools/build_bell_tower_drought.py`
(procedural Blender primitives, per-vertex colour, one mesh + one
vertex-colour material per prop, <1500 tris, pivot base centre).
Smoke: `tools/bell_tower_drought_assets_smoke.gd`.
