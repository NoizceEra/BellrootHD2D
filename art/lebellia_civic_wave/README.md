# Lebellia civic prop wave

Three original low-poly GLB props for Lebellia's public streets and interior spaces. Built with Blender 5.2.1 by `tools/build_lebellia_civic_wave.py` in this isolated asset checkout.

| Asset | Intended placement | Approximate footprint |
| --- | --- | --- |
| `lebellia_root_lantern.glb` | Heartroot promenade, square edges, civic thresholds | 0.8 × 0.8 m, 2.4 m high |
| `lebellia_archive_stand.glb` | Archive alcoves, scholars' terraces, library entrance | 1.8 × 1.0 m, 1.7 m high |
| `lebellia_bloom_cart.glb` | Flower market, side lanes, festival corners | 3.3 × 1.5 m including handles |

All assets face negative Y and stand on Z=0, following `tools/build_art.py`. Materials are embedded in each GLB. The lantern's bloom material emits light visually; scene lighting must be authored separately.

These are decoration assets only. Place them outside road and camera sightlines. Shared scene/map wiring, collision and NPC interaction are left to the region owner, with the asset IDs above available for integration. The build is repeatable from the source script; no existing art files are overwritten.
