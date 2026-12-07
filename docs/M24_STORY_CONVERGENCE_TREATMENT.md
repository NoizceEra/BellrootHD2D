# Bellroot — Regional Story Convergence and First-Game Climax Treatment

**Date:** December 6, 2026
**Status:** The proposed *local* Chimecross resolution is now implemented as M24's first playable slice; this document remains the historical design treatment, not locked cosmological canon. See [Milestone 24](MILESTONE_24.md).
**Dependencies:** [Narrative GDD](NARRATIVE_GDD.md), [Milestone Ledger](MILESTONE_LEDGER.md), [Regional/world GDD](WORLD_AND_MULTIPLAYER_GDD.md), [Species approval gate](SPECIES_ART_APPROVAL_GATE.md).

## Intent
Give the first Bellkeeper campaign a satisfying local resolution without explaining the entire Tree, the origin of the Great Bell, the number of ages, or the nature of the Unrung. Preserve the M11–M23 investigations as optional personal testimony, not mandatory hunt-the-clue exposition. A frog/toad Bellkeeper's actions matter because communities can maintain safer crossings, honest records and helpful bells even amid an unresolved Fracture.

## Structure: Three overlapping story questions

### 1. Who is reliable?
- **Reedmarsh — Orra / Hesh:** the ferry guide's reed markers and the surveyor's measurements agree about today's hazard without resolving all their disagreement about older flood cycles. Their existing passage-restoration quest proves cooperation works without settling their chronology.
- **Amber Fields — Ilex / Bram:** an apparently preserved seed may be dormant or only an uncanny mineral pattern; preserve both observations instead of choosing a civilization-wide turtle/frog/salamander belief.
- **Glasswater Shore — Neri / Venn:** a doubled reflection and a mismatched knot are evidence to compare, not automatic proof of a portal or time displacement.

### 2. What can we repair?
- **Emberdeep — Cinder / Ashen:** preserve a kiln's cooling record while restoring practical safety; no forced explanation of how the old maker's mark originated.
- **Starfall Heights — Lyra / Fen:** secure a sky survey and its conflicting angles. A practical chart may be useful even if the light's provenance is unknown.
- **Silent Root — Nima / Kell:** keep both readings of the silent bell. The player may notice what is absent without concluding that silence itself identifies the Fracture.

### 3. What must remain a choice?
- **Cloudgrove:** the branch can remain tied or free according to the player's existing irreversible decision. The M24 callback must use saved state and avoid rewriting the political result into the wrong ending.
- **Home / Chimecross:** a locally restored bell or path can demonstrate collective stewardship and mark the first-game resolution. That must not be framed as completely repairing or replacing the Great Bell.

## M24 treatment outline — candidate, not an authorized final ending
1. **Invitation:** a local Bellkeeper asks for one final practical check of a damaged route/record/bellwork that threatens Chimecross. The player receives a clear concrete objective first, rather than a lore speech.
2. **The converging accounts:** optional Journal summaries show only evidence the player discovered during M16–M20, grouped by *recorded observation* and *the witness's interpretation*; no mandatory collection gate. The game never labels a witness 'correct' by author fiat.
3. **The work:** a finite challenge asks the player to use familiar gathering, crafting and combat systems with reasonable resource requirements. It should remain solo-completable and preserve five callings and companion behavior.
4. **Local consequence:** a tangible safety improvement is visible in Chimecross, with townsfolk responses that reference the existing local story. A Cloudgrove messenger or ledger acknowledgement uses the actual tied/free result but does not reverse it.
5. **A larger question:** after the local celebration, a short *unattributed* resonance/record suggests the Bell's chronology is more complicated than the Bellkeepers assumed. It is a question, not a confirmation of a Fifth Age, sentient creator, time portal, or definitive villain.
6. **Continuation:** player keeps existing world access, unfinished optional quests and companion systems. No hard lockout or hidden species unlock is introduced.

## Suggested journal writing grammar
- **OBSERVED:** what the player inspected; exact texture, mark, route or instrument reading.
- **RECORDED BY:** individual's name or archive; evidence of who made the claim.
- **INFERRED:** that person's interpretation, marked as opinion or hypothesis.
- **STILL UNKNOWN:** question that remains open; never turn it into an authoritative fact.

Example *draft only*, not inserted into any quest:
> Two Reedmarsh markers disagree about the old waterline. Orra's reeds indicate the shallow crossing, while Hesh's measurements show why the center span is unstable today. The repair holds. The older flood record remains disputed.

## Turtle and owl species tie-in — ART-ONLY until approval
- Existing turtle NPCs Orra/Hesh already support the narrative's first example of competing practical knowledge; do not recast them as an entire species' belief.
- Bracken/Talla art is in the repository but their NPC registry entries were intentionally withdrawn. Their unapproved introduction must not become a story prerequisite, quest hook or migration.
- Archivist/Wayfinder owl artwork likewise remains unspawned. An owl archive, calendar, home or lore authority is a *future proposal*, never default M24 canon.
- Future species should expand the range of witnesses only once models, portraits, animation, in-engine visibility and owner story approval all pass.

## Implementation acceptance gates
- Obtain owner approval for the final M24 local resolution, names, exact resource costs, and final unanswered hook before editing runtime story.
- Maintain one optional evidence flag per prior discovery as currently implemented; do not require all regions completed to see the solo ending.
- Use saved Cloudgrove tied/free branch and keep any callback true to the actual choice.
- Add dedicated save/reload, return-from-ending, solo-combat, optional-clue absence and no-duplicate-reward tests.
- Native Godot selftest, quest walk-through, UI dialogue/accessibility, and WebGL/physical mobile QA must pass before calling M24 shipped.
- The Master GDD outside this repository was not independently checked; reconcile any canon differences with the owner.

**Next decision:** select the concrete Chimecross problem and local consequence for the first-game ending. Until then M24 remains PLANNED.
