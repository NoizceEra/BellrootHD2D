# Bellroot Species Art Approval Gate

Decision: **Develop, validate and approve every new species before introducing it into the playable world.**

## Release rule

**An art sheet in Git is not an approved NPC.** New species art lives in the repository as a production library, without NPC registration, spawns, quest dialogue, selection buttons, or story canon until the owner explicitly approves that species' completed art.

The existing frog/toad protagonists and established Reedmarsh turtle NPCs Orra and Hesh remain unaffected. Bracken and Talla are **art-only**, although their initial R1 commit briefly added them to the NPC registry; their registry entries were withdrawn as part of this release gate. Owls remain art-only.

## Review milestones per species

1. **Identity** — establish strong original silhouettes, head/body proportions, anatomy, culture-neutral outfit studies, clear differences from frogs, and consistency with Bellroot's HD-2D style.
2. **Real production geometry** — create actual Blender meshes and an eight-direction rig, reusing the in-repo `render_heroes.py` art pipeline. Do not substitute image-generator concept art for gameplay sprites.
3. **Animation contract** — 1200x640 transparent PNG per sheet: 15 poses × eight facing directions, 80x80 cells; idle 0–3, walk 4–9, action 10–13, hurt 14. Check directional silhouettes and true motion, not just filled cells.
4. **Variant identity** — work, rain and festival outfits only when their silhouettes and equipment details are genuinely distinct. Do not manufacture variants by recolor alone unless explicitly approved.
5. **Dialogue and NPC readiness** — clear 48x48 portraits, readable poses at native 80px, equipment and accents distinguishable against both parchment UI and dark terrain. Non-playable species do not receive player classes or equipment rules.
6. **QA** — execute automated asset tests; review front, back and profile at native scale against frog and existing turtle/approved owl sprites; run Godot import, actual in-world NPC preview in a non-production environment, and web/mobile checks where supported.
7. **Owner art approval** — provide real Blender-rendered sprite sheets and comparison reviews, receive explicit sign-off, and only then perform a **separate** NPC/lore/world-introduction milestone.
8. **World introduction** — approve character name, region, job, dialogue, placement, quest side effects and accessibility separately; preserve existing NPCs, quest narratives, save schema and frog/toad protagonist decision.

## Species pipeline board (December 6, 2026)

| Species or art family | Rendered art | Validation | World status | Next step |
| --- | --- | --- | --- | --- |
| Frogs/toads | Existing playable hero system | Production baseline | Playable and established | Reference for every species |
| Turtles — Orra/Hesh | Existing portraits and NPC sheets | Older NPC art workflow | Established NPCs | Optional remake of their existing NPC art, without altering quests |
| Turtles — Bracken/Talla | Two actual Blender R1 rigs, 240 sprite cells, two portraits | Art tests passed; Godot preview pending | **Art-only; no spawns** | Refine shell, eyes, wardrobes and native in-game staging |
| Owls — Archivist/Wayfinder | Six Blender R2 outfits, true directional sheets, portraits | Art checks passed; Godot preview pending | **Art-only; no spawns** | Final visual approval and NPC-ready in-world prototype |
| Salamanders — Marl | One Blender R1 rig, 120 sprite cells, portrait, turnaround | `tools/test_species_r1.py` passed; Godot preview pending | **Art-only; no spawns** | Owner art review; gill and lantern refinement |
| Mice — Tuck | One Blender R1 rig, 120 sprite cells, portrait, turnaround | `tools/test_species_r1.py` passed; Godot preview pending | **Art-only; no spawns** | Owner art review; second outfit |
| Beetles — Brindle | One Blender R1 rig, 120 sprite cells, portrait, turnaround | `tools/test_species_r1.py` passed; Godot preview pending | **Art-only; no spawns** | Owner art review; elytra open/close attack pose |
| Foxes — Rowan | One Blender R1 rig, 120 sprite cells, portrait, turnaround | `tools/test_species_r1.py` passed; Godot preview pending | **Art-only; no spawns** | Owner art review; tail and ear refinement |
| Snails, moles, otters | Suggestions only | Not started | Unintroduced | No production authorization |

**Do not add these draft species to the game merely because they appear in the table.** Prioritize completing turtles and owls to the same accepted quality threshold before adding new species.

## Definition of done

A species is visually ready when its actual rendered sheets, animations, approved style variations, portraits, normal-sized review and in-engine preview have been reviewed together and signed off. A species is *world ready* only after its lore and NPC implementation are separately approved.
