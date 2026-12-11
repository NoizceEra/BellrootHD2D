# Storybook Interface Expansion
## UI00–UI11 · Wave I · 2026-12-11
Base: Lebellia Wave XIV `518d415`. Isolated candidate; no live deployment or server changes.

Design: retain Briarhand headings, Bellstrike combat numerals, parchment, roots and original illustrated icons. Use moss-green selection, quiet parchment secondary controls, restrained gold borders, visible keyboard focus, and content-first layout. New nav style is scoped to the storybook skin; classic uses existing frames.

| Milestone | Candidate state |
| --- | --- |
| UI00 | Design direction established; shared nav token helper and selected-state styling implemented. Full global theme/component refactor open. |
| UI01 | Native title hierarchy simplified; primary Continue/New Journey depends on save availability at construction. Web authentication and full onboarding redesign open. |
| UI02 | Adaptive, Full and Immersive HUD settings; saved preference and validation; adaptive retains primary quest and reduces secondary text; immersive hides secondary panels and desktop action belt outside combat, preserves map, vitals, menu and interaction. Target/combat restores the belt. |
| UI03 | Grouped touch-friendly navigation; 48 logical-pixel targets; touch HUD redraw limited to ~30Hz with immediate input redraws. Physical-device validation, safe areas, customizable layout, and larger readable full-screen content open. |
| UI04 | Five main groups, Settings and Close; Character subnavigation for stats, skills and wardrobe. All eight original destinations and direct shortcuts retained. Social currently opens the existing Chorling page; friends/guild/chat unified integration and world subpages open. |
| UI05 | Navigation/scroll continuity improvement; inventory and character detailed redesign open. |
| UI06 | Navigation/visual hierarchy improved; skill tree and loadout redesign open. |
| UI07 | Journal navigation and reduced objective clutter; journal/atlas redesign open. |
| UI08 | Companion destination preserved; unified multiplayer panels open. |
| UI09 | Reduced action-belt decoration; animations, dialogue and sound polish open. |
| UI10 | Poll-driven window redraw retains scroll when mode/tab unchanged; map redraw ~10Hz; touch redraw ~30Hz with immediate input response. No measured FPS gains claimed. Full profiling and accessibility audit open. |
| UI11 | Native focused validation and simulated mobile render captures; full native, web export, physical phones and hosted release gates open. |

## QA evidence
- New `tools/storybook_interface_smoke.gd`: 27 checks, zero failures after final capture setup correction, covering all original menu destinations, three HUD presets, preference persistence, legacy saves, invalid options and touch/input blocking.
- Existing capital civic smoke: 100/100, zero failures; run before final title polish.
- `tools/storybook_interface_capture.gd`: five actual native renderer captures (desktop HUD, Character, Satchel, simulated mobile HUD and Skills) at 1280×720 and 926×428; exit 0. Scratch-only intro flag skips the onboarding overlay for visual QA. Existing compatibility-renderer depth-of-field warning. Mobile skills capture inspected: grouped navigation is clear, but content text still small; full mobile content redesign remains open.
- Prior Wave XIV full native selftest completed with zero failures. Current candidate full selftest launched separately; do not claim it passed until result verified.
- No production promotion, migrations, account flow changes, economy/quest mechanics changes, or new paid resources.
