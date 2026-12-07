# Cloudgrove Expansion — Dewdrift Nursery and Cloudbell Overlook

Cloudgrove remains the drifted sky kingdom with its landing, market, palace court, Netters' Rest, Wind Garden, and wild islands. This change adds two optional connected scenic detours without altering weather, the seed-pod level/coin requirement, the faction ending, enemies, quests, reputation or established access routes.

## New destinations

**Dewdrift Nursery** lies west of Netters' Rest (local map rectangle x=-58..-42, z=-11..3). A bridge across x=-42..-36 connects it to the village. It has planters, soft sky foliage and its own landmark sign.

**Cloudbell Overlook** lies east of the Wind Garden (local rectangle x=42..58, z=-11..3). A bridge across x=36..42 connects it to the garden. A raised ceremonial bell ornament, pavilion and sky trees define the area.

Both additions are integrated into the existing Cloudgrove `ISLES`, `BRIDGES`, `rects()`/`walkable()` definitions and rim/edge generation, with no overlapping land rectangles. They are scenic and have no new interactive NPCs or rewards yet.

## Validation

- `tools/cloudgrove_expansion_smoke.gd` checks both added island centers, their bridges, no overlapping island rectangles and non-walkable outside edges.
- Run the existing Godot 4.7.2 full selftest after integration.
- Manual visual and performance review with the actual Cloudgrove camera is recommended prior to merge, especially to verify sign readability, bridge spacing and rim clouds.

## Next content pass

Add local NPCs, repeatable gathering, meaningful regional quests and actual sky-civilization stories after those mechanics and save data are designed. Preserve both Cloudgrove political outcomes without declaring one true history. No server map, Cloudgrove co-op travel or persistent realm instance was added here.
