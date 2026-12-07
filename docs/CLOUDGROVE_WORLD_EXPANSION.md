# Cloudgrove World Expansion — Original Map and Enterable Buildings

This update expands the **single-player authored Cloudgrove map** beyond the earlier Dewdrift Nursery and Cloudbell Overlook scenic islands. It does not replace the online training cell.

## Four new connected explorable areas

- **Kitefen Terraces:** A sheltered high sky-island north of the seed-pod landing, reached via a new bridge at local x -2..2 / z 20..26. Windwrights' hanging sails, pastel tree canopies and a signed plaza surround the newly enterable Kitefen Atelier.
- **Zephyr Observatory:** A palace-adjacent southern observatory island accessed from the Skyhall court by a long raised bridge. Twin stone towers, a glowing skylens and a signed approach lead to the observatory interior.
- **Driftglass Quay:** An eastern platform connected beyond Cloudbell Overlook, furnished with windlights, cobbled paths, trees and the Driftglass Archive.
- **Whisperfen Wilds:** A new side-path from Dewdrift Nursery into exposed, wind-eroded wild islands. Includes ruined sky stones, strange trees and existing level-appropriate Cloudgrove enemy types. The island edge remains blocked by collision rails.

All destinations are integrated into Cloudgrove's existing island, bridge, `walkable()` and edge-rail generation. Original landing, market, village, palace, wind garden, wilds, ferry and two political outcomes are retained.

## Five enterable interiors

- **Dewdrift Conservatory** at the older western nursery: glowing seedbeds, greenhouse displays and a grower's journal.
- **Cloudbell Bellhouse** at the older eastern overlook: tuning bells, a central resonant table and the bellmaker's notes.
- **Kitefen Atelier** on the new upper terraces: kite-work tables, wind-sail textiles and contrasting accounts of Cloudgrove's drift.
- **Zephyr Observatory** in the southern island: brass observation lens, charts and a disputed missing year in the sky calendar.
- **Driftglass Archive** on the far eastern quay: ship ledgers, book stacks and an unresolved history of gifts shared with the roots.

Each building has a real interactable exterior door using the existing E-to-enter/leave interior transition system, a furnished interior, and an optional E-to-read local record. Reading records is repeatable and does not force a story choice or grant items. Existing Skyhall, Windwrights' Guild, Perch Inn and village cottages remain explorable.

## Testing and release notes

- `tools/cloudgrove_world_expansion_smoke.gd`: verifies all new island/bridge locations, building doors, five indoor inspect actions and the far sky edge.
- The existing full Godot test suite checks that every interior can be entered and exited without geometry collisions and that every Cloudgrove keeper and entrance can be reached from the landing. The expected Cloudgrove goal count rises from 14 to 19 for five additional doors.
- Manual graphical review of roof silhouettes, prop placement, sign readability, framerate and the full island-to-island walk remains valuable.

These buildings are authored for the **offline original Cloudgrove**. They are not yet server-synchronized multiplayer interior instances. No weather switching, canonical answer to the Great Bell's origin, new save schema, or production deployment is introduced.
