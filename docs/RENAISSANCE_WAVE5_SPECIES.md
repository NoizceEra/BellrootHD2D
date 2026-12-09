# Renaissance Wave 5: heritage and species progression

## Design decision
Frogs remain the default playable species. Story-earned heritage unlocks are preferable to paywalling species; a future additional character slot may be earned or optionally purchased only after explicit approval of monetization. Never convert an existing frog or grant species-specific combat advantages. No payment, entitlement or playable species switch is implemented in this wave.

## Existing art inventory
- Turtles: Bracken, Talla, Hesh and Orra candidate/variant sheets. Bracken and Talla appear in Willowmere Reedgate using their approved precomposed sheets.
- Owls: archivist and wayfinder, rain/festival variants. The archivist appears as a Willowmere visitor.
- The existing R1 SpeciesLook catalog contains fox (Rowan), mouse (Tuck), salamander (Marl) and beetle (Brindle), with three outfits, hats and tools per species. Art compositor exists; the player and shared-world rigs are not yet certified.

## Proposed unlock flow
1. Turtle heritage: visit level-12 Reedgate and record its three testimonies. This wave records story readiness only.
2. Owl heritage: resolve Cloudgrove's oath and attain 300 sky reputation. This wave displays story readiness only.
3. Future species: complete each native kingdom's storyline and meet its inhabitants.
4. A character creation screen shows known species, unlock criteria and preview without loading all layered atlases simultaneously. A new character uses a free earned slot, retains the same five callings and balanced mechanics, and cannot overwrite the existing save.
5. Authoritative account entitlements, character IDs, cloud save isolation, species-aware appearance protocol, animation/weapon/wardrobe fits, old client fallbacks and moderation must be implemented and tested before making any species playable.

## Release and performance gates
- Verify every direction and idle/walk/attack/hurt pose with each calling and weapon family.
- Distinct body, clothing and accessories must have species-appropriate fit, depth and occlusion.
- Load on demand; bounded texture/frame caches, mobile selection preview, PC and physical phone profiling.
- Shared movement, combat, loot and save authority remain on the server; no paid stat or power benefits.
- Willowmere is a local first district, not the completed kingdom; four facades are scenic, not new enterable interior rooms. Expand routes, NPC conversations, housing, wilds and ecosystems in later waves.
