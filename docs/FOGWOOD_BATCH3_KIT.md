# Fogwood batch 3 kit

12 low-poly GLB props in `art/models/fogwood_batch3/` for Fogwood
(Chapter I), complementing `fogwood_wave1`/`fogwood_wave2` without
duplicating those kinds. Cozy fog/pond/frog village dressing: a moss
bell arch, frog choir stones, a fog lantern buoy post, a hollow log
reading nook, a spore glow cluster, a mist curtain frame, a dew web
gate, a toadstool tea table, a whisper reed cluster, an old mossy
signpost, a puddle mirror basin and an open Chorling fog perch.
Built by the Bellroot Asset Foundry (autonomous asset cycle,
owner-approved 2026-12-17). Placed 2026-12-18 (placement lane): scenery
`FOGWOOD_BATCH3_PLAN`, tall row north of the z~-36 road
(dew gate, reading nook, spore cluster, moss bell arch,
mist frame, open Chorling perch), low row south of it
(puddle basin, signpost, tea table, frog choir, reeds,
buoy post); roads/cross road/pond/wave1/wave2 clear,
feet-only colliders on arch/frame/gate/perch, no new
lights, 58 m cull. Smoke:
`tools/fogwood_batch3_placement_smoke.gd`. Not owner art approval.

## Lore / use served
- Chain of whispers, first link: frogs are prominent — choir stones
  in a still pond, whispering frogs on lily pads among the reeds, a
  frog lookout on the buoy ring, a frog guest at the tea table, a
  frog on the basin rim.
- Quiet Chorus hinted only: small moss-capped bells hang on the arch,
  the mist frame and the signpost — no cabal member, no seal, no
  answer about who hung them.
- Chorlings prominent and never caged: `chorling_fog_perch` is an
  open willow arch with open perch bar and nest bowl with a warm
  song-light — no door, no bars.
- Every chapter ends on a light: lit lanterns run through the kit,
  plus glowing spores and light caught in dew.
- Cozy storybook, never grim, no species-coded villains.

No open mystery is answered visually: no Bell maker/crack, no energy
source, no XII, no Listener, no wall builder, no Chorling origins.
The signpost arrow boards are blank.

## Props

| id | tris | bytes before pack | bytes packed | size m (x×y×z) |
|---|---|---|---|---|
| `moss_bell_arch` | 964 | 102760 | 49940 | 3.082×2.58×2.1 |
| `frog_choir_stones` | 1040 | 129448 | 62400 | 3.086×1.31×2.2 |
| `fog_lantern_buoy_post` | 752 | 84428 | 41108 | 2.983×2.216×2.1 |
| `hollow_log_reading_nook` | 632 | 64524 | 31628 | 3.104×2.16×2.2 |
| `spore_glow_cluster` | 956 | 112928 | 54932 | 3.057×1.395×2.1 |
| `mist_curtain_frame` | 936 | 105768 | 51212 | 3.162×2.4×2.1 |
| `dew_web_gate` | 856 | 91192 | 44132 | 3.092×2.179×2.1 |
| `toadstool_tea_table` | 896 | 100424 | 48212 | 3.019×1.48×2.143 |
| `whisper_reed_cluster` | 1020 | 121672 | 58800 | 3.028×2.11×2.2 |
| `old_signpost_moss` | 708 | 75180 | 36884 | 2.949×2.475×2.1 |
| `puddle_mirror_basin` | 776 | 88000 | 42572 | 3.023×1.36×2.1 |
| `chorling_fog_perch` | 994 | 110676 | 53712 | 2.997×2.5×2.2 |

Kit average 877.5 tris and 47961 packed bytes per prop — inside the
880-tris target and below the current kit average (966 tris), so the
quality ratchet holds (kit avg 966 → 964 tris, avg bytes unchanged
at 47.7 KB). Total 1187000 → 575532 bytes (-51.5%) after prune + pack.

## Build / standards
- Generator: `tools/build_fogwood_batch3.py` (Blender headless,
  procedural primitives only, no textures, per-vertex colour, one
  mesh + ONE vertex-colour material `FogwoodBatch3Vertex` per prop,
  tri budget 1500 asserted, pivot base centre, metres, -Y faces
  camera). Helpers trimmed vs the weeping-roots pattern (3-frond
  ferns, one mushroom spot, no lantern side bars, simplified frogs)
  to hold the 880-tris average.
- Purify: `gltf-transform prune` (drops the unused TEXCOORD_0
  accessor), then packed at build with `tools/pack_kit_glbs.py`
  (gltfpack `-vpf` only, never `-cc`/quantization — Godot 4.7.2
  rejects it); tris/bounds/COLOR_0 verified preserved by the pack
  script's asserts.
- Smoke: `tools/fogwood_batch3_assets_smoke.gd` loads every GLB from
  the manifest and checks mesh/material counts, tris, AABB and base
  pivot.

## Placement guidance (for the placement slice)
- Scale 1.1–1.3, roads and camera line clear, colliders on landmarks
  only (`moss_bell_arch`, `mist_curtain_frame`, `dew_web_gate`,
  `chorling_fog_perch`, `hollow_log_reading_nook` feet/frame).
- `moss_bell_arch`, `mist_curtain_frame`, `dew_web_gate`: straddling
  or beside village paths (walk-under, mist/web above head height).
  `frog_choir_stones`, `whisper_reed_cluster`,
  `fog_lantern_buoy_post`, `puddle_mirror_basin`: pond edges and
  wet hollows. `hollow_log_reading_nook`, `toadstool_tea_table`,
  `spore_glow_cluster`: quiet corners near homes.
  `old_signpost_moss`: path junctions. `chorling_fog_perch`: open
  ground near story beats, never enclosed.
