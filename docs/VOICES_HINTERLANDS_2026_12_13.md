# Voices of the Hinterlands — optional resident requests
Date: 2026-12-13
Base: ee362aded737e3f89ec677877e8beca47cf27180
Owner direction: continue building a living, explorable world, reward curiosity, avoid hallway progression.

## Content and mechanics
- Nine named residents in the nine existing new dwellings: Alder (woodland keeper), Pippa (seed gardener), Burdock (wayside keeper, was Sedge); Cirrus (sailwright), Vesper (sky observer), Lark (traveling cartographer); Nerin (reedweaver), Tallow (shell archivist), Mallow (marsh host).
- Nine optional requests linked to real existing lore inscriptions in neighboring rooms or the three hidden root chambers. Visit and read, return to resident. Previously read records count after accepting. No mandatory main quest, arbitrary grind, or new travel gates. Unique accept/read/resolve flags in existing saved chests array; transactional rollback for failed saves; duplicate reward prevention; solo-only request guard.
- Nine existing appropriate regional character sheets, verified and imported; not new unique character art. Four-frame idle animation, proximity updates and reduced-motion setting. Nine original small profession-specific work displays, no added collision. Room-stream ownership via existing builder.
- Maximum combined rewards 19 material units and 416 Chimes; original item catalogue and inventory APIs. Static reward values provisional for balance; no new item IDs.
- No new combat dungeon, recruitment mechanic, terrain, or ambient recording this wave.

## Evidence
- 181/181 isolated resident checks: offer, request acceptance, prior exploration recognition, actual inscription action, no early reward, first reward, repeat rejection, failed-save rollback, sprite import, idle/reduced-motion.
- 472/472 previous hidden-place checks rerun against modified scripts. Total 653 assertions, both zero exit. Actual Interiors, Items, Props and resident modules; mock game travel/save/lodge interfaces. Not full game, real save-file reload, visual/physics, network or human acceptance. Earlier combined import timeout remains unresolved.
- TRIGGERcmd status 6b1f090f6722b100133b5a97: active unrelated checkout 2464 modified paths, left unchanged. Bellroot Swarm run 6b1f09a0281fc80013fd24bb dispatched three advisory tasks; all timed out, exit 1. No autonomous implementation handoffs. SentinelX direct implementation and sequential verification; no claim of independently authored code.
- No remote push, release or production change. Next focus: connected optional combat caverns, remote NPC hamlets, Chorling recruitment integration, whole-game verification and world-server authority.
