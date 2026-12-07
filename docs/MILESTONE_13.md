# Milestone 13 — Reedmarsh: First Signs of an Older Calendar
Status: HISTORICALLY SHIPPED on main (PR #6, commit `70589b8`), with frog/toad playable identity, three-stage first contact and two turtle NPCs. M1–M25 certification is open for current native/device/owner evidence; the old production-merge wording below is historical.

## Narrative purpose
The GDD calls for gradual introductions to other communities and incompatible systems of remembering history. Reedmarsh is already a level-12 wetland on the main map. Before new species art or a full cultural quest arc ships, a single shell-shaped **Reedmark Tally** hints that some marsh travelers count recurring floods and flowering reeds rather than numbered Bell years.

This is a *discovered artifact*, not a living turtle NPC or definitive evidence of who made it. Its interpretation is deliberately uncertain. A later first-contact story can introduce upright turtles as individuals with different occupations, beliefs, clothes and views on the Bell; no one species has a single worldview.

## Implemented first slice
- One nonblocking mint-colored Reedmark site at a walkable Reedmarsh trail position (125, -36), offering E discovery.
- One-off +25 XP and one Bark item. Discovery is saved with the existing chests flag and cannot pay twice.
- A discover-only Reedmarsh Field Notes entry. No premature species reveal, new class, timeline answer, forced storyline, or changes to regional rain.
- Pure test for actual region, range, one-time claim and serialized save reload; scene test for marker placement and removal after discovery.

## Second slice — Two Hands on One Map

After recovering the Reedmark Tally, a second small chart marker becomes available farther east on the Reedmarsh trail. Its discovered-only correspondence introduces **Orra**, a turtle ferry guide who keeps seasonal flood notes, and **Hesh**, a turtle surveyor who disputes how reliably those patterns can predict the next crossing. They disagree as individuals rather than standing for a single species-wide belief. This offers two perspectives without prematurely implementing turtle NPC sprites. The chart grants one Mist and 25 XP once, using the same save-compatible chest collection. Both discoveries appear in the Reedmarsh Field Notes only after being found.

Playable races remain an open design decision; see [PLAYABLE_SPECIES_STRATEGY.md](PLAYABLE_SPECIES_STRATEGY.md). Build the character art to be origin-ready but do not enable species selection, alter main quest narration, or commit to unlock rules.

## Third slice — A crossing worth checking

The chart's request for practical help is now actionable: after finding Orra and Hesh's conflicting route notes, players can inspect a nearby Reedmarsh crossing. The resulting local report respects both observers' contributions and never resolves their disagreement into a single official chronology. It grants 35 XP once, adds a discovered-only Field Notes entry, and uses the current save-compatible chest keys. The staged interaction site appears only after the correspondence is read and disappears once checked. It does not open or close roads, change water physics, weather, multiplayer identity, or the main campaign.

No turtle character sprites, animations, outfits, species selection or first-person turtle storyline are shipped by this exploration slice. Live NPC first contact remains dependent on approved art and in-game visual tests.

## Fourth slice — NPC-first turtle art and in-person contact

Orra and Hesh now appear as full NPCs in Reedmarsh, not playable characters. Orra appears after reading their correspondence; Hesh appears after inspecting the crossing. Both provide story-aware dialogue through the existing Storybook conversation UI. NPC visibility, names, interaction radius and conversation text are gated by saved discoveries, so unintroduced characters do not show up or intercept the player's interaction. The player stays a frog/toad Bellkeeper.

The art pipeline includes distinct generated concept portrait sources for Orra and Hesh in workwear, rainwear and festival attire, plus six portrait-derived sprite sheets with genuinely different clothing silhouettes: three looks for each character. Every sheet follows the current 80x80 cell, 15 column, eight-row animation layout and passes the sprite layout validator. This first NPC animation pass uses mirrored and bobbed 3/4-view portraits, *not* independently drawn eight-way turnarounds or custom combat actions. The characters remain stationary NPCs; production-quality all-direction animation and garment occlusion would require further art work before making them playable.

QA: dedicated NPC smoke verifies discovery gates, actor positioning, all six wardrobe sheet frames, dialogue and JSON save restoration; native Windows Godot Vulkan screenshot captures verify both the world scene and the Storybook dialogue at 1280x720 and 926x428. Headless scene tests verify nonblocking interaction landmarks. Full regression must pass again before merging.

## Next full milestone requirements
- The first-contact investigation, in-world turtle NPCs, three outfit variants each and two different cultural perspectives have been implemented.
- Remaining art polish for later passes: independently drawn 8-direction locomotion/combat frames, varied poses and equipment occlusion, required before any playable-race feature.
- Before production merge: full test suite, desktop/windowed and small-viewport inspection, browser preview verification, and regression review.
- Keep shared multiplayer state, guilds and public MMO claims outside this milestone until server authority is verified.

Release scope: Reedmarsh's first-contact story, Orra and Hesh as stationary NPCs, three outfit variants each and origin-compatible sprite layouts. True eight-way bespoke animation, wearable equipment rigging, and optional playable races are future scope, not required for this NPC-first milestone. Real-device mobile WebGL verification remains a separate platform QA item.
