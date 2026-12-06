# Cloudgrove Living Routines — Development Pass 9

This work begins the next development cycle after the integrated release, on a separate feature branch.

## Five roaming Cloudgrove residents

Luma (Dewdrift Nursery), Bellin (Cloudbell Overlook), Finch (Kitefen Terraces), Aster (Zephyr Observatory) and Mira (Driftglass Quay) now follow short anchored walks on their home islands, using the same real movement and facing animation system as the existing Chimecross pedestrians.

Each route has its own walking speed, initial wait and rest cadence, and loops back to the resident's original quest-giver position. When a player is speaking to an NPC, their route pauses and resumes after the conversation. Labels, quest markers and proximity interactions follow the actual sprite position, rather than the original spawn point.

## Safety and compatibility

- Routes stay inside Cloudgrove's authored `walkable()` island land, and the full Godot regression suite checks their waypoints.
- Does not change NPC dialogue, quest requirements, save flags, ferry, battle difficulty, interior doors or region weather.
- Client-side offline NPC movement only; does not claim authoritative multiplayer NPC positions.

## Next possible passes

Add ambient event triggers that don't block the main story, animated interior workers and secret garden discoveries; manual art and camera QA of routes still recommended.
