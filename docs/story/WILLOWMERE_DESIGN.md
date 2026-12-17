# Willowmere: region design

**Version 0.1 · 16 December 2026 · For owner review.** Part of the [story bible](../STORY_BIBLE.md). Covers Chapter II-A in [BEATS_II_V.md](BEATS_II_V.md). Status tags: **BUILT** (in the game today), **PROPOSED** (needs owner approval), **BUILD** (approved work for an agent).
Nothing here changes game code. Names and beats stay PROPOSED until logged in [DECISIONS.md](../DECISIONS.md).

---

## 1. What Willowmere is for

- **Who lives here:** the turtles. Mice, beetles and a few owls (the owls travel here to talk to them) share the fen.
- **Feeling:** slow, foggy, lantern-lit, kind. Nobody hurries. The hero learns to wait.
- **Lesson of Chapter II:** honest people disagree and still help each other. Orra and Hesh argue about the waterline and are both right.
- **Place in the chain of whispers:** the frogs' news first reaches the turtles, who pass it by tide-letter to the owls of Cloudgrove. The turtles are the **slowest, most patient link**, and the first people who ask the hero a question the frogs never asked: *"Do the owls tell you anything?"*
- **Emotional beat:** the hero is trusted slowly, then completely.
- **Tone guardrail:** cozy and storybook. Fog is soft, never scary. Villains are polite (see the Quiet Chorus below).

## 2. Map and districts (what exists, what each is for)

Two connected regions: **Reedgate** (the main hamlet) and **Lilyglass Fen** (the stilt harbour and gardens). Centre `Vector3(-100,0,-75)`, level 12.

| District | Status | Story job (PROPOSED) |
|---|---|---|
| **Reedgate** (market, lane, ferry landing) | BUILT | **Arrival.** First scene: the ferry, the kettle, Bracken's market memory. |
| **Lilygate Row** (reed cottages, Reedsmith, Heron House) | BUILT | **The disagreement.** Orra and Hesh and the waterline. Orra's home, where she asks to join. |
| **Dewfall Garden** (flower sanctuary, dew-basin shrine) | BUILT | **The quiet place.** Nim the Dew-keeper; the fourth testimony (Dewfall Stone). Where the hero first meets Lilychime. |
| **Lantern Quay** (stilt harbour) | BUILT | **The tide-letters.** Maren keeps the quay; Pell the owl ferryman carries letters to Cloudgrove. The "owls and turtles talk" proof, seen at work. |
| **Sedgewater Gardens** (seed kiosk) | BUILT | Warm side-errand; the seed kiosk shop. The mouse and beetle growers show Willowmere is not only turtles. |
| **Moonreed Pools / Shellsong Marsh / Tideglass Grove** (the Three Reflections) | BUILT | **The Quiet Chorus's stage.** Three mirror pools where the turtle choir sings at dusk. |
| **Deep marsh** (forest wall, islets, lily rafts) | BUILT | Wild edge. Optional; Chorling habitats; the lilychime's quiet pool. |

**Gap:** there is no single place that says "this is the turtles' heart". The Quiet Chorus and the tide-letters both need a named spot. See section 4.

## 3. People of Willowmere

### Already in the game (BUILT)

| Name | Where | Role | Story use |
|---|---|---|---|
| Bracken, Market Memory | Reedgate market | Turtle who remembers all trades | Delivers the line "We tell the owls everything. Do they tell you anything?" |
| Talla, Shellwright | Reedgate | Shell craftsperson | Needs a rename (section 7) |
| Reedtraveller | Reedgate | Provisions merchant | Ambient |
| Archivist (owl) | Conservatory Record, Reedgate | Owl in a turtle town | Proof the owls are already here; the owl-turtle link |
| Orra the Reedsmith | Lilygate Row | Reed reader | **Companion candidate** |
| Hesh of Heron House | Lilygate Row | Plank reader | Orra's friendly rival |
| Nim the Dew-keeper (owl) | Dewfall Garden | Keeps the dew basin | Second owl; gentle questions about the hero |
| Maren, Quay Keeper | Lantern Quay | Keeps the harbour | Tide-letter desk |
| Pell the Ferryman (owl) | Lantern Quay | Carries letters | Pell is the owls' hands in Willowmere |
| Tilly the Seedkeeper, Bram the Grower | Sedgewater | Mouse and beetle | The fen is mixed |

### PROPOSED additions (small, named, cozy)

| Name | Who | Job | Why |
|---|---|---|---|
| **Cantor Lull** | Elder turtle | Leads the Quiet Chorus | The cabal clue, beautiful and a little too soothing. See section 4. |
| **Kettle-keeper Moss** | Old turtle at the landing | Brews the arrival tea | Teaches the player to wait (the "let the kettle boil" moment). |
| **Pebble** | Turtle hatchling | Follows the hero around Reedgate | The reason Willowmere is dear. A child who asks one honest question. |

Rule: no more than three new people. Willowmere is already well populated.

## 4. Chapter II-A as a sequence (design view)

Each beat names where it happens, what the player does, and what the game must support.

| # | Beat | Place | Player does | Game needs |
|---|---|---|---|---|
| 1 | **Arrival** | Reedgate landing | Steps off the ferry. Moss offers tea. | **BUILD:** a short "wait" prompt: hold interact for a few seconds while the kettle boils. No fail state. |
| 2 | **Bracken's question** | Reedgate market | Talks to Bracken about how news travels. | **BUILD:** one new dialogue branch. |
| 3 | **The waterline** | Lilygate Row | Runs errands for Orra *and* Hesh; they disagree about the waterline and are both right. | **BUILT** quests (Reedlight for the Row, Heron House); **BUILD:** a joined ending line where each admits the other helped. |
| 4 | **The tide-letters** | Lantern Quay | Watches Pell and Maren send a letter; offers to carry one. | **BUILD:** a small bottle-send interaction; the hero's name is on the first bottle. |
| 5 | **Lilychime** | Dewfall Garden / deep marsh | Wins the calm Chorling with a Dewberry. It plays the marsh's memory of frogs arriving long ago (a gentle story card, no answer given). | **BUILT** Chorling (Lilychime); **BUILD:** the memory card. |
| 6 | **The Quiet Chorus** | Three Reflections, at dusk | The choir sings the marsh to sleep. It is lovely. Hushcap goes still. | **BUILD:** dusk-only scene; choir ambience; one Cantor Lull line. |
| 7 | **Orra asks** | Lilygate Row | Orra asks to walk with the hero. | **BUILD:** companion join (see COMPANIONS.md; needs C03.5 party limit of two). |
| 8 | **Ending image** | Lantern Quay | The tide-letter bottle floats away carrying the hero's name for the first time. | **BUILD:** the bottle prop and a one-shot cutscene camera. |

Optional beats (never required): Sedgewater errand, the Three Reflections, the deep-marsh Chorlings, the dew-basin shrine.

### The Quiet Chorus clue (PROPOSED details)
- The choir sings the marsh to sleep at dusk. It is gentle and everyone loves it.
- Hushcap (the shy Chorling) goes very still and will not sing back.
- Cantor Lull, asked about it, says: "A quiet marsh is a safe marsh." The line is true. It is also the Quiet Chorus's whole creed.
- **Not answered here:** whether the Chorus wants calm out of care or control. Chapter III's Court clue and Chapter IV's Hollow Hand clue pull this thread.

### Tide-letters as a system (PROPOSED)
- **What:** a slow messaging network by bottle and ferry. The turtles write; Pell carries letters up to Cloudgrove.
- **In play:** the player can place a note in a bottle (no text input; a pick-from-three phrasebook). Replies arrive at the quay later, as small gifts or one-line notes.
- **Why it matters:** it makes the chain of whispers feel real. The player's letter in Chapter II is the same kind of letter the owls hold in Chapter III.
- **Safe scope:** one reply per chapter; no inbox UI; saved in `flags`.

## 5. Companion: Orra, the Reedwarden

Full kit lives in [COMPANIONS.md](COMPANIONS.md). Willowmere-specific design:
- **Why Orra:** she reads reeds the way Hesh reads planks. She is patient, exact, and a little stubborn. She is the player's first lesson in not rushing.
- **Joining beat:** after the quest, Orra asks. The player can say "not yet". She keeps tending the Row either way.
- **Hesh:** stays in Willowmere and teases Orra by letter later (a one-line payoff in Cloudgrove).
- **Balance:** about 60 per cent of a player calling; no gear; never required (COMPANIONS.md guardrails).

## 6. Art, sound and atmosphere (direction for later passes)

- **Palette:** fog green, lantern amber, soft reed gold. Cozy, not murky. The existing fog look (ambient 63857a, density 0.05) stays; do not darken it.
- **Light story:** warm lanterns mark every place a person lives; the hero should always be able to see the next lantern.
- **Sound (BUILD, small):** quiet frog chorus at night, oars, wind chimes at the quay, a distinct low choir for the Quiet Chorus.
- **Chorling motif:** Lilychime hums on the interval of a tide bell.
- **Decor rule (owner, 16 Dec):** no more stacked decoration. The region already has about 20 art GLBs and many scatter passes. New props must replace or merge old ones. Baking candidates are listed in the checklist (C04.7).

## 7. Open questions for the owner

1. **Talla clash.** Willowmere has *Talla, Shellwright*; Lebellia has *Steward Talla* (a candidate voice of the Unison). Recommend renaming Willowmere's turtle to **Cowrie**.
2. **Cantor Lull.** Keep the name and the "too gentle" nature of the Quiet Chorus, or choose another leader?
3. **Moss and Pebble.** Approve both, one, or neither?
4. **Tide-letters.** Approve the phrasebook bottle design (no free text), or skip for now?
5. **Order of Chapter II.** Willowmere before Cloudgrove is already the plan. Is the ferry the only road in, or can the hero walk?
6. **Hatchling Pebble** and turtles' lifespans: are the turtles long-lived? (Affects how old Moss and Cantor Lull can be. The ledger leaf may reference old voyages.)

## 8. Work packages (BUILD, in order)

Each is small and independent. Ticked boxes live in [MILESTONE_CHECKLIST.md](../MILESTONE_CHECKLIST.md).

| ID | Package | Needs |
|---|---|---|
| WM-1 | Rename Willowmere's Talla (display name only) | **DONE 16 Dec: now Cowrie** |
| WM-2 | Arrival tea: the "wait for the kettle" moment | Moss approved; **Moss and Pebble now stand in Reedgate as residents (no speech yet)** |
| WM-3 | Bracken's question dialogue branch | Script approved |
| WM-4 | Orra and Hesh joined ending line | Script approved |
| WM-5 | Tide-letter bottle: first send, first reply | Design approved |
| WM-6 | Lilychime memory card | Script approved |
| WM-7 | The Quiet Chorus at dusk (ambience, Cantor Lull) | Cantor Lull approved |
| WM-8 | Orra joins the party | C03.5 (party of two) |
| WM-9 | Bake one Willowmere cluster into a single model (pilot) | C04.7 |
| WM-10 | Sound pass (night, quay, choir) | none |
| WM-11 | Test: scripted walk through II-A, zero script errors | WM-2 to WM-8 |

## 9. Owner decisions log (16 Dec 2026, questionnaire round 1)
- Talla: **Cowrie** (done). Cantor Lull: **kept**. Moss and Pebble: **approved** (placed). Tide-letters: **skipped for now** (WM-5 shelved; the bottle ending cutscene is still open to decide).

### Round 2 (16 Dec 2026)
- **Road in:** walk or ferry from the start (no special first arrival). The level-12 ferry gate stays as built.
- **Kettle moment:** optional only. Moss offers tea; the player may skip it. BUILT as a Moss conversation (first line, then a repeat line), no required step.
- **Turtle lifespans:** very long-lived. Elders remember voyages from before the frogs came; Moss, Cantor Lull and the ledger leaf may reference them.
- **Orra's kit:** defensive reed-wall support (reed barriers, slow, gentle heal). Calm, protective, never flashy. Recorded in COMPANIONS.md.
- **BUILT this round:** Moss, Pebble, Bracken and Cowrie now talk (`TALK` table in `scripts/willowmere.gd`; first line then a repeat line; remembered as `willow_talk_<id>` in saved chests). Test: `tools/willowmere_talk_smoke.gd`, 17 checks pass.

### Round 3 (16 Dec 2026)
- **Quiet Chorus:** hear it, Hushcap goes still, Cantor Lull says the line. No choice. BUILT at the Shellsong end of the marsh annex.
- **Lilychime's memory:** a hazy picture of a few frogs and a lantern in the reeds; no answer given. BUILT (needs Lilychime won).
- **Ending:** the bottle floats away carrying the hero's name, at Pell's pier, after the chorus is heard and Lilychime is won. BUILT without the tide-letter system. **Orra joining is not yet built** (needs the party-of-two change, C03.5).
- **Baking pilot:** owner chose to bake one cluster (Lilygate Row cottages). NOT started: needs a Blender pass and before/after draw-call numbers.
- Code: `scripts/willowmere_story.gd` (state in saved chests as `willow_chorus_heard`, `willow_lily_memory`, `willow_bottle_sent`), wired into `willowmere_fen.gd`. Test: `tools/willowmere_story_smoke.gd`, 18 checks; marsh, quay and dew smoke tests still pass.
