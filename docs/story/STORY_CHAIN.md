# The story chain: the whole saga in order

**22 December 2026.** Owner direction: everything is sequential and unfolding, and choices matter; a main quest with optional side quests. This page says what the code does now, what was intended, where each choice pays off, and what is still missing. New names and lines are **PROPOSED** until the owner approves them. Gates: `scripts/story_chain.gd`; test: `tools/story_chain_smoke.gd`. Lengths and side quests: [PACING.md](PACING.md).

## Order

frogs (Chimecross) → turtles (Willowmere) → owls (Cloudgrove) → rats (Lebellia) → salamanders (Underroot, with UNAA-XII) → foxes (Great Plains)

| Step | Opens when (as built) | Core beats, in marker order | Hands on by | Optional here |
|---|---|---|---|---|
| I Chimecross | new game | wheel, Rain Bell, Warden, three guardians, chorus, Mina's lantern crossing | Pebble comes home; Orra: "come down to Willowmere" (built) | side asks, parcel |
| II-A Willowmere | Chapter I done (story only; no level) | Pebble home, landing kettle, tide-letters, seven letters, tide crossing, dusk choir, turtle count, Bracken's worry | **new** Bracken sends you to the owls (PROPOSED) | Reedlight for the Row, Lilychime's memory, Pell's bottle, Orra as companion, deep marsh, Three Reflections |
| II-B Cloudgrove | **new** Chapter I done and II-A done; level 8, 40 Chimes (in practice level 12) | stuck skyway, Hale + Pip + Aurel's anchor, **tie or free**, owl confession, ring-of-ears seal, Quillan's ask | **new** Quillan's second lantern: "Go down", to the rats (PROPOSED wording around the BEATS line) | Quillan as companion, Puffernote bond, academy, archive trails, ribbon post |
| III Lebellia | **new** Chapter I and II-B done | **new, in order:** three testimonies, petition, hearing, ledger leaf and Wren's letter, post-tunnel hatch, Rook, Northwatch, survey lift | the lift to Sallow and "Refuge is below... Marl"; then Scout Mica's charter | The Nine Days (**new** side quest), festivals, ward asks, Rook as companion |
| IV Underroot | **new** Chapter III beats done, then charter accepted (web; native needs QA flags) | deep survey quests, Rook's repair key, **wake UNAA-XII**, four records, Lantern Vault (listen, relay, custodian), **preserve or share** | the vault's eastern gate to the Great Plains (built) | Marl, two schools, chalk hands, survey note, Hob, the humming grille, the lift going up |
| V Great Plains | Vault choice made | Outer Watch, Windgrass Reach, final report | epilogue | waystation, bridge, court proof, Rowan, Wren's letter scene |

Never required: Amber Fields, Glasswater Shore, Emberdeep, Starfall Heights, Silent Root (rounds 15-16), academy mastery, any Chorling, any companion.

**Old saves.** Nobody is locked out of a place they had reached. A save that has visited Lebellia or holds any Chapter III-V record keeps Lebellia and may play Cloudgrove's beats in any order. A save that has been to Cloudgrove keeps the seed-pod; Lebellia then asks only for the unfinished II-B beats. A save with a survey charter, any Underroot record, or that rode the survey lift keeps the Underroot and may play Chapter III in any order. A save at level 12, or that has been to Willowmere, keeps the ferry. All are judged from data old saves already hold; no save field was added.

**Intended but not built as a gate.** Outer Realms open only after the story is finished (owner). Today they are not gated.

## UNAA-XII

- **Built and on the required path.** The Great Plains open only after the Vault choice; the Vault needs all four UNAA records; the first record is UNAA-XII waking in the Brass Archive with Rook's repair key. There is no way to finish the saga without meeting it.
- **Record and choice carry forward.** The Plains survey report speaks to preserve or share; the epilogue names UNAA-XII, records the choice, and now ends with a forward line (PROPOSED).
- **Forward role.** UNAA-XII is a knowledge keeper and navigator, never a combat pet: gentle, precise, endlessly curious. Its incomplete maps are the thread into the Outer Realms and the Great Beyond. Whether there are other entities like it is only a possibility. The meaning of XII, its maker and its age stay unsettled.

## Choices and where they pay off

| Choice | Where | Pays off |
|---|---|---|
| Tie or free (Cloudgrove) | Regent Aurel | Aurel's after line, ribbon post, wardrobe, **new** crew lines, **new** tether or sail on the post car, **new** Wren's words and her parcel at the inn mailbox (stew or tonic), Lebellia council record, epilogue chapter II card |
| Forgive the owls | old owl | one answer only ("No wrong answer"); no later echo |
| Speak for one calendar or many (Lebellia, optional) | council hearing | notice board, Northwatch gate notice. No epilogue card |
| Preserve or share (Vault) | UNAA-XII / Lantern Vault | Plains report line, UNAA road responses, vault door lines, epilogue choice page |
| Fen chapter record (Willowmere, optional) | Fen | Lantern Vigil line |
| Companion and Chorling at your side | anywhere | Chorling moment versions, epilogue closing line |

## Beyond the Tree (thread only)

The Great Plains show open sky, the long bridge and other lights on the horizon. The Outer Realms start new stories with the same hero; nothing there is needed to finish the saga. UNAA-XII's incomplete maps and the Court of Listeners point outward. The Bell's maker, the Fracture, the meaning of XII, the Unrung, the Listener and the Beyond are **not** settled here or anywhere in the five chapters.

## Gaps

1. Main-quest length is about 2.5-4 hours by estimate, against a target of 8-10 (PACING.md).
2. The petition-to-Underroot chest-key beats (Marl to the lift going up) are staged inside Lebellia's map, beside the real Underroot campaign. They read as a preview and should be moved below or folded in.
3. The hero's finale letter built from choices (round 18) is not built.
4. Forgiving the owls, the hearing answer and Pell's bottle have no epilogue echo.
5. Quillan introduces themselves at the pylon and again at the roost.
6. Wren's intro letter and several Lebellia voices still assume the player may arrive at any time.
7. Cloudgrove's seed-pod still asks level 8 and 40 Chimes.
8. Witness-region side arcs and the travelling treehouse are planned only.

## Round 21
- **Underroot scenes.** The Chapter IV scenes staged in Lebellia now stand inside the Underroot: Marl (and her companion spot), the two schools and the chalk hand in Rootside Refuge; the Hushbell on Hushbell Walk; the survey note, lantern vault and Hob in the Silt Accord; the listening grille in the Brass Archive; the lift going up at the survey landing. Flag keys are unchanged.
- **The long bridge** is required before the waystation report closes the saga (`plains_bridge_held`). It opens after the western and eastern reports, or earlier with the Court proof. A knockout there wakes the hero at the bridgehead. Saves with all three Windgrass records are never asked.
- **Willowmere** activities are skipped for any save where Bracken has already sent the hero to the owls.
