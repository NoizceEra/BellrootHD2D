# Milestone 13 — Reedmarsh: First Signs of an Older Calendar
Status: first exploration slice on a stacked draft branch, not production.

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

## Next full milestone requirements
- Establish a named turtle traveler or Reedmarsh household with polished upright turtle sprites and multiple outfit variations; compare to existing frog sprite quality and avoid an unstyled placeholder.
- Introduce an optional first-contact quest based on a practical marsh problem (wayfinding, reed-garden care, or flood records), not a lore exposition monologue.
- Add a second local voice who disagrees with the traveler on dates or tradition, plus clue-based journal entries.
- Verify traversal, safe NPC and marker positions, touch/mobile legibility, story gate independence, save persistence, no duplicated rewards, and lore review.
- Keep shared multiplayer state, guilds and public MMO claims outside this milestone until server authority is verified.

Milestone 13 is **not complete**; this commit delivers only its first discoverable artifact.
