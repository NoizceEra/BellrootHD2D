# Cloudgrove props wave 2: placement of the GLB kit

`scripts/cloudgrove_props_wave2.gd` places the ten GLBs from `art/models/cloudgrove_wave2/` (see `CLOUDGROVE_ASSET_KIT_WAVE2.md`) on the islands that decor wave 2 left bare. It is called from `SkyIsles.dress()` right after decor wave 2.

- **Where:** Palace Court, Wind Garden, Zephyr Observatory, the Academy complex, Aerie Commons, Windwright Exchange, Hanging Gardens, Royal Aerie, Festival of the Winds, Skyroot, Forgotten Citadel, Silkwind Row and Crown Grove. Decor wave 2's islands are not touched, so nothing doubles up.
- **How many:** 52 pieces in the full profile, 21 in lite (every third piece). 74 were planned; 22 had no clear spot off a bridge mouth at their scaled size and are dropped. Each kind has a uniform scale in `SCALE` (1.15 to 1.4; small props get the larger bump), applied to both the mesh and the footprint check.
- **Cost:** one `MultiMesh` per prop kind, so at most 10 draw calls. No collision, no lights, no shadows, no weather.
- **Rules:** pieces sit 0.8 inside an island rim; each is slid along its edge (up to ±25 % of the edge) to clear bridge mouths by 1.6 units, or dropped. Tall props stay off the camera-facing south rim (south pieces are at most 1.0 high).
- **Plan table:** `PLAN` in the module is `[island index in Cloudgrove.ISLES, [[kind, edge N|S|W|E, t along edge]]]`. Edit it to add or move pieces.

## Verification

- `tools/cloudgrove_props_wave2_smoke.gd`: footprints on land, clear of bridge mouths, doors and Sky Echo sites, no stacking, south rim height, one wrapper node, multimesh-only, no collision or lights, instance counts match the plan, lite smaller than full.
- `tools/sky_isles_smoke.gd` expects the wrapper as one extra child of the sky-isles host.
- `tools/cloudgrove_wave2_visual.gd` captures 13 fixed views (needs a window, not `--headless`): `godot --rendering-method gl_compatibility --resolution 1280x720 --path . --script res://tools/cloudgrove_wave2_visual.gd` with `BELLROOT_QA_SAVE_ROOT` set. PNGs land in `<root>/wave2_shots/`.

## Seen in the camera (2026-12-17, Compatibility renderer)

No clipping into buildings, no floating pieces, nothing on bridges. The relocated satellites read well below the Convocation row. The first pass skipped the shared vertex-colour material (`lebellia_environment.gd`), so the kit rendered flat and the bell lanterns were pale on the cloud rim; the module now applies that material and the lantern has dark wood and an amber glow. Props are still small at the game camera distance, so mostly bunting and the striped stalls stand out. Not measured: frame time. Not approved by the owner.
