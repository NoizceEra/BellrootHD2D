# Bellroot wave plan

**16 December 2026 · Proposal for owner approval**

The item-by-item list is in [MILESTONE_CHECKLIST.md](MILESTONE_CHECKLIST.md); this file describes the waves and the daily rhythm. Where they differ, the checklist wins.

Bellroot is built but scattered. Work now goes in waves: one theme at a time, small daily steps, and nothing merges to `main` without the owner's yes. Every agent reads `AGENTS.md` first.

## Wave 1 · Story foundation (this pull request)

- [x] Gather the lore from the repo, the Drive GDD and the unmerged lore branches
- [x] Write `docs/STORY_BIBLE.md` with canon, proposals, contradictions and open questions
- [x] Add the "read first" hub block to `AGENTS.md`
- [ ] Owner answers the questions in section 11 of the story bible
- [ ] Owner approves this pull request and it is merged

## Wave 2 · Systems (proposed)

Goal: one clean main copy, and the approved story actually playable.

1. **Bring every copy home.** Push the studio-PC work (database lock-down fix, Wave XV Lebellia lore, the two unpushed `lebellia` commits) to branches. Decide merge or archive for each of the 18 unmerged branches listed in the Bellroot hub doc. Start with `lore/living-resonance-20261214` and `story/roads-that-hold-first-dialogue`, which hold owner-approved story.
2. **Wire the approved story beats.** For each beat the owner accepts: Wren's hook in Chapter I, one "closed road" objective per Chapter II kingdom, the Lebellia council scene, the Hushbell and XII clues, and the Great Plains ending. Dialogue and journal only; no new rewards or gates.
3. **Close the GDD's open system gaps, in this order:** Chorling attunement quests (replace the Dewberry recruit), controller support with key remapping and reduced motion, then the travelling treehouse if the owner keeps it.
4. **Fix the 12 open Standard/Lite failures** the master roadmap lists before adding new foundations.

Exit: one unassisted run from a new save to the credits on desktop (roadmap item C02).

## Wave 3 · Polish (proposed)

Goal: the World Tree Saga feels finished from start to credits.

1. Dialogue and journal pass across all five chapters, using the bible's writing rules.
2. Epilogue and credits presentation, including the proposed Wren letter scene.
3. Combat and progression balance across all five callings (roadmap item C03).
4. Accessibility, browser and real-phone checks (roadmap items C04 and C06).
5. A release candidate for the owner to play before anything deploys.

## Daily rhythm (light, to protect usage)

- **One short run a day.** It reads `AGENTS.md`, the hub doc and yesterday's commits, takes the next open item in the current wave, does one small piece on a branch, and opens or updates a pull request.
- **One note a day.** Three lines to the owner: what changed, what's next, anything that needs a decision.
- **One review a week.** The owner looks at the open pull requests together and says which to merge.
- **Limits.** One agent per lane, one branch per task, no image, audio or video generation in daily runs, no deploys, and nothing merges without the owner.
