# M24 — A Crossing That Holds

**Implementation status:** First playable solo-finale implementation; Godot 4.7.2 import, focused save/quest QA, native regression, Web export and renderer captures passed. Owner acceptance and physical browser/mobile QA remain open.
**Campaign scope:** Chimecross's local resolution, *not* the origin or restoration of the Great Bell.

## Player flow

1. Complete the original Chimecross main campaign and Elder Wren's Chorus (`flags.done` and `flags.chorus`). The five M16–M20 region accounts, professions, dungeons and Cloudgrove decision remain optional; the campaign never requires collecting all evidence to see the finale.
2. Speak to **Mina the Lantern Keeper** in the Chimecross square. Accept **The Last Lantern Watch**. Quiet three Discords during regular exploration, using existing combat mechanics and any of the five playable callings. Return to Mina; receive finite reward.
3. Accept **A Crossing That Holds**, available only after that watch. Bring four Rootbark for new braces; they are consumed on hand-in. The commission completes only once.
4. When completed, the lantern crossing gains a warm light, physical wooden braces, and an in-world **SAFE LANTERN CROSSING** marker. Mina acknowledges that the road is passable, but the Great Bell's older mystery persists. The Field Journal adds the local epilogue and a Cloudgrove callback that reflects `flags.sky` (tethered, free, or undecided).
5. The player stays in the game with unfinished quests, exploration, professions and party access. No reset, forced credits, endgame lockout, new species, class or lore verdict.

## Implementation map

| File | Role |
| --- | --- |
| `scripts/m24_finale.gd` | Read-only progression check, saved branching acknowledgement and epilogue |
| `scripts/items.gd` | Two finite quests, costs, rewards and NPC giver |
| `scripts/town.gd` | Unlock gate, quest completion, permanent local light/marker |
| `scripts/windows.gd` | Mina dialogue, existing quest accept/finish buttons, journal epilogue |
| `scripts/game.gd` | Objective navigation to Mina after the first Chimecross Chorus |
| `tools/m24_finale_smoke.gd` | Direct gameplay/save smoke test |

## Backward compatibility

Existing save structure remains unchanged: only existing `flags.quests` keys are used. Old saves that finished the Chorus may begin the finale; incomplete saves cannot access it. Existing Reedmarsh Orra/Hesh NPCs and their original sheets remain in use; Bracken, Talla and owls remain art-only. Cloudgrove's tied/free choice is read without changing the original save flag. M16–M20 evidence is displayed in the separate optional Converging Accounts Journal without being automatically marked found.

## Narrative boundaries

The Chimecross repair is a finite, observable achievement that improves a local crossing. The mismatch between a bell-frame resonance mark and a local ledger is an unanswered question, not proof of a new age, portal, hidden creator, Great Bell reconstruction or universal chronology.

## Acceptance gates

- [x] Project imports under Godot 4.7.2 with zero script errors (final clean import).
- [x] M24 smoke confirms campaign gate, three Discord kills, materials payment, no duplicate rewards, physical crossing braces, all three Cloudgrove states, JSON and real save/reload.
- [x] Full current Godot regression on the final game source: **zero failures**; prior M15–M23 baseline previously passed.
- [x] Godot 4.7.2 final Web release export passed (index.html, index.js, index.wasm and index.pck generated).
- [x] Actual Godot 1280x720 renderer captures for the crossing and Field Journal; see [crossing scene](images/m24_crossing_scene.png) and [journal epilogue](images/m24_field_journal.png).
- [ ] Interactive gameplay in a desktop browser and physical iOS/Android remains unverified for this M24 revision.
- [ ] Owner approves the local-finale dialogue and field-art appearance; physical iOS/Android and browser IndexedDB checks remain release requirements.
- [x] Tested M24 code, art-review screenshots and documentation pushed to GitHub `main` in commit `02ebda3`. This is not proof of a Vercel production deployment.
