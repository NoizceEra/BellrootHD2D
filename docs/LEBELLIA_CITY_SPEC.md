# Lebellia — The City of a Thousand Chimes
Development wave V / 2026-12-11. User-selected capital name and central-hub direction. Proposal for district names and lore; do not resolve the Great Bell's origin or force a faction allegiance.

## City plan
120 × 108 world units, 12,960 square units, center (420,0), bounds x=360..480, z=-54..54. Disconnected streamed city, outside mainland, sky, Fen and dungeon coordinates. Chimecross entry at (3,7), return (3,8.5), city spawn (420,45). Entry free, available from level 1; physical boundary walls and building colliders. 27 architectural shells, 8 surrounding wards, Grand Bell Plaza, nine existing-species NPC sprites. Authored source: content/regions/lebellia.json. Server collision contract: multiplayer/server/lebellia_collision.json (building footprint parity and path connectivity tested). Capital remains a non-combat social region, separate from ecology catalog; server authoritative movement and spatial presence, no region harvest/encounter rewards. No new DB tables or migrations.

| Area | Current slice | Later acceptance |
|---|---|---|
| Grand Bell Plaza | Monument, guide, labeled atlas, shared calendar | Live events and social seating |
| Crown Bastion | Palace shells and crown towers, steward | Interiors, council quests, kingdom lore |
| Rootsong Archive | Journal access | Shared secrets, historical collections |
| Guild Quarter | Verified shared guild UI | Physical guild halls, capacity test |
| Bellmarket | Proximity-gated existing merchant; optional marketplace access | Real market playtest/recovery and interiors |
| Artisan Row | Existing base recipes and cooking, verified proximity | Workshops, professions and local service depth |
| Lantern Gardens | Four physical seasonal display models | Real event activities, bounded reward receipts |
| Wayfarer Gate | NPC route UI, parked caravan prop | Physical caravan travel animation and multi-region supply |
| Hearth Quarter | Companion menu | Inn and lodge interiors, evolution art |

Wayfarer NPC permits previously discovered mainland waystones with existing ferry fees; Cloudgrove level 8/40 Chimes, Willowmere level 12/free, free Chimecross return. Local travel cannot be used in combat/dungeon, save failure rolls position and fee back. Local save stores Chimecross return coordinate for older-client compatibility; server position can persist in the capital when joined to an enabled server. No local inventory import to shared economy. Returning via a different shared region respects existing selected-character/spawn behavior. NPC and route UI are scene-tested, not a physical touch playtest.

## Art and performance
Original procedural city atlas at art/living_world/lebellia_town.svg, labeled PNG at art/living_world/lebellia_town.png (1280 × 1150). Source layout drives roofs/district geometry. Godot rasterizes the SVG without text; tools/render_lebellia_map.py overlays existing licensed game font on the rasterized base. Graphic is a top-down atlas, not a photorealistic illustration or screenshot. PNG used by city guide; SVG excluded from core export. Reused existing Bellroot sprite sheets and staged seasonal/caravan GLBs; these small assets admitted into core Web pack. Seasonal props decorative, not collision blockers or reward authority. City geometry allocated only on visit, discarded on exit. City minimap and full local map use matching footprint; no mainland world-map coordinate expansion. Final export 97,569,414 bytes, 93.05 MiB, below 100 MiB budget.

## Shared protocol and release
Explicit opt-in server configuration BELLROOT_LEBELLIA_ENABLED=1, negotiated client lebellia_v1; server default off. BELLROOT_MARKETPLACE_ENABLED=1 is independent, remains default off; requires staged escrow schema and recovery approval. Old clients/servers fall back safely. City services: server validates authoritative proximity and selected-character epoch; reuse global stock and existing economy transaction/recipe costs, not another item mint; Fen-specific masterworks remain locked to Fen. Shared calendar derives season/festival/caravan from server UTC; Colossus listed as preview only. Real local WebSocket tests (two guests and two authenticated characters using disposable pg-mem repository) passed position restore, presence, merchant purchase, reconnect, old-client fallback and non-combat denial. No hosted deployment, real database migration or paid resources.

## Evidence
Baseline Wave IV full native 539/539, server 213/213. City native import, scene smoke 19/19, focused server 20/20 (including existing authenticated economy tests), dedicated city 4/4 including verified purchase/reconnect. Web export passed. Full server run 216/216 before the fourth dedicated city test was added; separate final city suite 4/4 (including the authenticated test). Fresh full native run pending. Remaining: rendered 3D/mobile performance acceptance, physical interiors, expanded skyline/detail, actual production feature enablement, durable escrow recovery and real hosted authentication; do not call these release-complete.

## Wave VI supersedes initial geometry
The current layout is 144×132 with 39 shells, 12 wards + plaza and 13 service NPCs. See [Capital GDD and roadmap](LEBELLIA_CAPITAL_GDD_AND_ROADMAP.md) for current geometry, story, route and evidence. The previous 120×108 figures above are historical Wave V records.
