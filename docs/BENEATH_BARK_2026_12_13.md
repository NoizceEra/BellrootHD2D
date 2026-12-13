# Beneath the Bark — first optional combat-cavern tranche
Date: 2026-12-13
Base: b4cb1209e32d7d46e4e240e96eb36857dbd7f059

## Content
- Seedroot Burrow links Cloverbell Seed Pavilion to Seedroot Underway: Pealbud L4, Echo Burl L5; 3 Rainwick Threads and 65 Chimes.
- Starweft Echo Vault links Starweft Lens Tower to Suspended Root Gallery: Kitefin Ray L15, Starspool Spider L16; 2 Driftglass Fragments and 120 Chimes.
- Shellsong Flood Grotto links Shellsong Shellhouse to Tidebound Root Cellar: Lantern Snail L15, Hushbloom Mimic L16; 3 Lantern Amber and 115 Chimes.
- Three separately dressed 12x9 combat chambers appended to existing 44 rooms (47 total), six bidirectional links forming alternative loops through the earlier root network. Regional root, crystal and shell geometry, original ambient profiles reused, three short historical records and guarded caches. Six established enemy species/placements; no new monster art, bosses, large multiroom dungeon generation or new recruitable Chorlings.
- Stream-owned encounter activation/cleanup via actual room stream; bounded two-room cache, no repeat spawn after recorded defeat. Separate local-only flags prevent main campaign credit or normal enemy reward path; rewards are eight material units and 300 Chimes in total. Player must be alive; guard checks prevent live or remotely defeated foe credit and premature cache payout. Failed save rolls back rewards; failed defeat recording can be retried on re-entry. Travel blocked during combat. No multiplayer authority changes.

## Verification and remaining work
- 121/121 isolated cavern assertions, including both link directions, spawn idempotence, actual room stream ownership, local encounter bounds, defeated-state bookkeeping, cache gating, failed-save rollback, duplicate denial and cleanup. Mock player/enemies/game/save/travel; actual cavern logic, room catalogue, room stream, Items and builders. Not real combat, collision traversal or full-project certification.
- 181/181 resident and 472/472 hidden-place regression checks rerun against new room hooks before final guard refinements. 774 combined isolated assertions. Full game compilation, earned combat, real save/load, balancing, visual and audio inspection remain open.
- TRIGGERcmd Bellroot Swarm dispatched three advisory tasks in run 6b1f0ab26722b100133b5afa; all timed out (exit 1). Direct SentinelX implementation, scoped manifest, no autonomous writer handoffs. Active integration checkout not modified. No remote push or production changes.
- Follow-up priorities: expanded multi-chamber underground spaces, rare Chorling nests/recruitment, remote hamlets and traveling merchants. These are not delivered in this tranche.
