# Bellroot: Storybook Visual Overhaul

**Follow-on art direction and release gates:** [V01–V09 Visual Beautification](VISUAL_BEAUTIFICATION_ROADMAP.md).
Version 1.0 — December 6, 2026
Status: active VISUAL foundation release candidate (separate branch / QA gates).

## Visual identity and guiding principle
Bellroot should look like an illustrated Bellkeeper field manual with moss-green ink, warm ivory pages, carved-wood/brass controls, unique region accents and legible 2.5D visuals. The action HUD stays lighter than menus; parchments belong mainly in Field Notes, inventory, NPC dialogue and pause screens. No parchment over the entire 3D world and no readability-breaking ornamental flourishes.

## Implemented in this pass
| Workstream | Actual change |
|---|---|
| Buttons & input | Fresh 56x56 nine-slice carved/embossed normal, hover, pressed, disabled frames; explicit keyboard/controller focus with warm-gold outline and visible contrast, 46px primary controls |
| HUD | Lower-cost title particles on WebGL; refined storybook title/pause copy; transparent contextual prompt and success-toast backing panels; adaptive narrow HUD scaling and optional saved Compact HUD toggle |
| Menus | Parchment NPC nameplate, Field Journal region banner and evidence disclaimer; larger notebook text and responsive inventory stacking/grid; equipment inspection retains existing comparison graphs |
| Icons | Deterministically regenerated 32 unified storybook item/ability/navigation icons from unmodified original sprite sources; resource scripts kept in tools/render_ui_refresh.py |
| Navigation | Travel-chart legend, refined menu tab readability and closure parity; region-specific label accents without modifying actual region weather |
| World cues | Four 32px paper-ink marker families (quest, lore, community, danger); 3D story markers use high-contrast sprite icons with their original semantic Label3D child retained for logic and smoke tests |
| Title | Fewer mote particles on web, in-world Chimecross vista retained, clear two-line Bellkeeper identity and disabled-continue state |
| Mobile | Narrow layout inventory stacking and 4-column item grid; 960x540 journal/HUD capture; touch remains separate and larger text targets |

## Already present and retained
The game already had storybook/classic skin choices, animated NPC portraits, equipment paper-doll preview, item rarity and stat comparisons, a circular minimap, scripted region weather, various combat hit and elemental sprite VFX, a title vista and solo save options. These systems are refined, not replaced with incompatible new implementations.

## QA and acceptance
- [x] Asset generation deterministic with source_icons originals; 32 refreshed icons, four button states, four marker symbols validated with Pillow.
- [x] Dedicated headless Godot visual_ui_smoke PASS: focus, prompt, compact mode, journal/inventory, map legend, world icon nodes.
- [x] world_visual_smoke and reedmarsh_npc_smoke PASS; M14 story continuity unaffected.
- [x] Native Vulkan screenshots of title, HUD, inventory, Field Notes and compact 960x540 journal.
- [ ] Full Godot selftest complete on final code with zero failures.
- [ ] GitHub draft PR and Vercel preview READY.
- [ ] Real browser and physical phone WebGL verification; previous context-loss report remains a hard M15 gate.
- [ ] User art-direction acceptance after side-by-side in-game inspection.

## Remaining, scoped separately — not claimed complete
Full world-region landscape and water/shader redesign, bespoke first-person NPC portraits for all named characters, comprehensive physical-device touch testing, more enemy-telegraph animation polish and advanced combat VFX beyond the existing sprite sheets, new localized font families and accessibility review of all story windows. These are labor-intensive art/system releases and should be split into separately tested PRs rather than faked as a single finished change.

## Dependencies
The visual integration branch is stacked on M14 safe-passage PR #8; M14 must land first. Preserve frog/toad-only playable species, Orra/Hesh NPC identities, Cloudgrove choice, save keys and fixed regional weather. World marker meshes remain nonblocking.
