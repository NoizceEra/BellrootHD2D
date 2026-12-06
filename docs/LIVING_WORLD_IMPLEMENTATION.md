# Bellroot Living World — Implementation Milestone 1

This branch implements an initial playable slice of [NARRATIVE_GDD](NARRATIVE_GDD.md) and [WORLD_AND_MULTIPLAYER_GDD](WORLD_AND_MULTIPLAYER_GDD.md). It is **not a completed MMO**.

## Shipped in this branch
- The existing Journal now lists **discovered** regions instead of displaying all regions on day one.
- First entry is Chimecross; walking into supported regions unlocks a Field Note, displayed in the Journal. Region discovery is saved.
- Nine existing NPCs offer optional **oral histories** that can be collected once. Their conflicting historical claims are deliberately not settled as canon.
- Six regional follow-up quests build on existing town quests: Orchard Boughs, Weeping Roots, Fogwood, Rimeshelf, Storm Crown and Cloudgrove. Uses existing gathering, combat, rewards and quest tracker.
- Each region has a **local, single-player Resonance value** (50 initially, 0–100), displayed in the journal. Regional lore quests add 12 and non-dungeon Discord victories add 2 in that region. At 75+, the region is labeled Harmonious. Currently the meter is informational, not persistent multiplayer world-state.
- Existing AI allies continue to provide solo fellowship; the Journal explains Bellkeeper Choruses as story terminology.


## Second milestone: archaeology and regional gear
- Five interactive historical monuments in Orchard Boughs, Weeping Roots, Fogwood, Rimeshelf and Storm Crown. Inspection records a culturally uncertain account. Repairs consume existing resources, persist in saves and increase local Resonance. Restored monuments glow brighter.
- The Journal shows local historical sites only after the player discovers them in-world.
- Boughwarden Barkmail, its helm and the matching Boughwarden Staff are equippable Orchard-region equipment. The armor has new layered sprites for all four pose families, with eight directions and fifteen animation columns, depth sheets and inventory icons. These are recolored variants of existing rigged art, not newly sculpted geometry.
- Completing Barley's follow-up regional quest awards the armor; Tansy can sell the staff and the forge can craft it.
- tools/make_boughwarden.py is a reproducible Pillow-based asset generator.

## Third milestone: communities that respond to restoration
- Each of the five restored historical monuments unlocks a **three-stage community work**. Contribute existing regional materials to create visible, non-colliding garden/stone, lantern and banner additions around the monument.
- Barley, Morel, Wick, Hoarwen and Cog now react to the completed stages with distinct dialogue. Their claims do not resolve the world's chronology.
- The Journal shows the current stage, the next material cost and number of completed Chorus gatherings.
- Finishing all three stages unlocks a **repeatable single-player Community Chorus** that consumes more materials, awards modest experience and boosts local resonance. The constructed state and gathering counts persist across saves. There is no daily-login requirement.
- All community changes affect local resonance and scenery only; fixed regional weather, existing roads, story gates and Cloudgrove politics are unchanged. No simulated online users or shared server state.
- Regression checks added for locked projects, costs, staged decoration visibility, dialogue, repeatable cost enforcement and save/load.
- Godot 4.7.2 full selftest of the community milestone: **431 PASS, 0 FAIL**, including visible stage checks, NPC reactions and save/load persistence.

## Fourth milestone: Chorus encounters (offline combat prototype)
- Completed community sites now host **three-wave regional Resonance Encounters**, triggered by interacting with the monument. Fight summoned Discord enemies, return after each cleared wave, and conclude with the Unison.
- Enemy count scales with the size of the recruited AI party. A mix of support, guard and striker roles earns a small bonus on completion, but all stages remain achievable solo.
- Encounters are repeatable, reward XP and local resonance, and record successful clears in `chorus_encounters`. Unfinished encounters are transient: respawning, reloading or beginning a new game cancels the encounter without awarding a clear.
- **Peaceful Community Chorus gatherings remain available** through the local keeper's NPC dialog. The monument's primary interaction is now for the combat encounter when its three community works are completed. The Journal shows both activities and their counts.
- These are **offline encounters using AI allies**, not online parties, guild raids, matchmaking or server events. Neither repair nor victory determines the objective truth about the Great Bell.
- Tests cover unlocks, wave scaling, solo compatibility, per-wave gating, completion, save persistence, replay and cancellation.
- Godot 4.7.2 full selftest on the completed fourth milestone: **446 PASS / 0 FAIL**. This verifies encounter state and rewards using simulated defeated event enemies; an interactive combat/camera smoke test is still recommended before release.

## Intentional guardrails
- No changes to fixed regional weather, player-controlled weather, core story sequence, quests already present, classes, skill IDs, save locations or Cloudgrove's irreversible political choice.
- Earlier saves gain new values through fresh_flags merge.
- No new playable species, turtle sprite imports, player housing, player-driven economy, guilds, matchmaking, network persistence or shared regional events.
- No claim that repairing the Great Bell resolves the chronology; cultural histories remain conflicting perspectives.
- Resonance only increases for now. Dynamic world consequences, contribution balancing and cycling events require additional design and server work. There is no player incentive to sabotage a region.

## Verification
- Source files parse using gdtoolkit gdparse (4.5.0) in an isolated validation folder.
- Godot 4.7.2 selftest at commit 44fb798 completed with 0 failures, including all archaeology mechanics and progression checks.
- Regression checks added to scripts/tests.gd for discoveries, testimonies, resonance and follow-up quest unlocks.
- The full Godot 4.7.2 selftest on the updated equipment branch passed: **407 PASS / 0 FAIL**. It includes item icons, four-pose Boughwarden outfit composition across weapon families, field histories and monument restoration.
- A Godot-generated player sprite preview has been inspected. An interactive camera/UI smoke test can be performed before release.

## Suggested next milestones
1. Complete an interactive camera/UI smoke test, then merge the tested changes.
2. Add one explorable historical site or event to each core region, with a short local NPC story and meaningful environmental change.
3. Prototype restorative regional community activities, festivals and shared objectives locally.
4. Design authoritative networking, persistence and matchmaking for **small-party online co-op**, then expand to guilds and persistent shared regional states only after testable server milestones.
5. Introduce other species through verified art, visitors and their settlements before deciding playable origin mechanics.
