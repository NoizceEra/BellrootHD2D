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

## Development Pass 10: the five Sky Echoes

Each populated sky district gains one small glowing, non-colliding question-mark marker off its main conversation path. The player examines it using the ordinary E interaction, gets 25 XP plus an existing regional material, and discovers a short lore note in the Cloudgrove Field Notes. The marker disappears on collection. Existing flags.chests persists the one-time claim, so older saves continue to load with no migration and rewards cannot be farmed by reloading.

The records are the Unrung Seed, the Early Chime, the Two Windmaps, the Missing Constellation, and the Kinship Ledger. They show incompatible or incomplete calendars, routes and trade histories. None answers who created the Great Bell, why it cracked, or whether Cloudgrove must rejoin the Tree. This implements the GDD's fragmented histories through optional environmental storytelling, not compulsory exposition.

GDD alignment: deepen existing regions first, give small solo-friendly noncombat rewards, preserve fixed local weather, keep Cloudgrove's tie/free choice intact, and reveal differing cultural and personal histories without treating uncertainty as cosmic proof. The intended future roadmap is ambient community events and readable scenery, followed by small co-op tests with server authority; this discovery is local only.

Verification: five data sites and their waypoints are on walkable Cloudgrove land; tests assert one-time claims, older-save compatibility, and marker instances, alongside the existing full game regressions.

After finding an Echo, its district keeper has a personal response in the existing dialogue panel. Each response acknowledges uncertainty rather than declaring the two histories reconciled. Players receive no spoilery dialogue before finding the Echo.
