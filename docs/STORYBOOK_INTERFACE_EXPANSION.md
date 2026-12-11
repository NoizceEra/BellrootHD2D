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

## Wave II — Character, Satchel and Skills (2026-12-11)
Base: Wave I `2c641ed`. Prior Wave I full native regression completed with zero failures (143.9s).

- UI05: inventory name search (case-insensitive, explicit Find/Enter and Clear), name/quantity sorting in addition to type/rarity/value, bounded pages, and mobile Satchel/Equipped/Item Notes views. Touch slots now use 72 logical pixels, two rows per page and up to six columns; mobile item selection navigates to explicit action/compare details. Storybook and touch repeat taps only inspect; classic desktop preserves the original shortcut. No change to item ownership, pricing or transaction rules. Character overview adds a portrait and identity; touch splits overview, equipment/attributes, and weapon mastery into separate sections.
- UI06: mobile skill browse/inspection subpages, automatic detail navigation on ability selection, larger body typography, 48-unit button heights and 54-unit equip targets, reduced duplicate navigation and compact character/point header. Touch talent paths have a branch selector and repeated taps inspect rather than spend points; the existing explicit Add point button is authoritative. Desktop retains original talent shortcut and three-column layout. Underlying skills, costs, talents and progression unchanged.
- UI03/UI10: reduced mobile inventory ornamentation and themed search input, bounded inventory widget count, preserved keyboard access. Native renderer visual inspection at simulated 926×428 and desktop 1280×720. Physical touch, browser keyboard, orientation transitions and hosted multiplayer remain release gates; small-screen text/readability and deeper talent-tree redesign still need polish.
- QA: expanded Storybook smoke 37/37, zero failures, after final refinements. Renderer capture suite exit 0, ten actual screen captures (desktop HUD, character, satchel; mobile HUD, satchel, item, character, skills, skill detail, talents). Known compatibility-renderer depth-of-field warning. Initial type inference error corrected. Current full native selftest started separately; result not yet verified. No production promotion.

## Wave III — The Living Storybook (2026-12-11)
Base: Wave II `601f5c7`; Wave II full native selftest confirmed zero failures (135.74s).

- UI07: six journal chapters grouped in a responsive grid, selected chapter styling, main-story card with atlas shortcut, active/ready-to-turn-in filters, and discovered-region archive picker. Archived notes are deliberately read-only; current-region services, profession actions and event records remain local. Atlas now offers All / Services / Waystones / Dangers filters; the local minimap and player marker are unaffected. Filter bar positioned below the map after rendered QA. No teleport, discovery grant, quest reward or authority change.
- UI08: Chorling collection progress meter, counts on Friends/Discover tabs, larger illustrated selection buttons and following state. Shared-world companions retain original server-authority path. Social group exposes Chorlings/Friends/Guild/Chat; connection and feature gates stay intact. Shared Grove now has Friends/Guild/Homes tabs, parchment theme, larger buttons, section-specific controls, scroll preservation, input blocking and empty-handle validation. Destructive social operations require repeat confirmation within eight seconds, cleared on close or section change. Original protocol retained; social QA uses synthetic local packets, not real accounts. Party management continues through existing chat commands; full social/chat consolidation remains open.
- UI09: responsive dialogue width, larger mobile text/continue target, touch release on dialogue open, and no keyboard-only hint on touch. Further dialogue portraits, motion and audio polish remain open.
- UI10/UI11: final focused suite 51/51, capital civic suite 100/100, and native-rendered capture suite passed (16 screenshots, including journal, field notes, atlas, Chorlings, dialogue and social fixture). Inspected atlas and social captures after final visual refinements. Existing compatibility renderer depth-of-field and expected failed-checkpoint warnings; initial GDScript type error corrected; one SentinelX disconnect recovered. Full Wave III native selftest launched as job `job_32251de86142`; result unverified at this checkpoint. No FPS measurements, physical device certification, web export, hosted multiplayer certification, or production promotion claimed. Next: UI09–UI11 polish, accessibility, responsive/HUD profiling, end-to-end browser/device and multiplayer tests.
