# Bellroot — Field-Journal UI / HUD Visual Design (UI-FJ)

Updated: 2026-12-06 | Source: owner's reference image (cartoon parchment, wood plaques, pinned paper, ribbons and compact element chips).
This is an ORIGINAL Bellroot interpretation, not a reuse, tracing or redistribution of the commercial UI kit.

## North star
A frog-sized traveller's satchel meets a bellkeeper's manuscript: layered paper, dark timber, modest moss-and-teal ribbons and original Bellroot illustrations. Paper carries prose; wood carries controls; colored tabs distinguish sections. The world should stay visible, especially during combat.

## Reusable grammar
- **Parchment**: warm cream paper, ink-brown body text, restrained edge texture and ≥14px normal body labels.
- **Timber plaque**: walnut border, weathered mid-brown fill, short high-contrast uppercase headings. Avoid oversized decoration near health bars.
- **Ribbon tag**: moss for quests, teal for exploration, amber for equipment/rewards, coral for item details or warnings; text must convey meaning independently of color.
- **Carved buttons**: existing Bellroot storybook button atlas remains the primary interactive treatment. Keep hover, pressed, disabled, selected and keyboard focus styling.
- **Resource meters**: use existing red/blue/gold textured fill atlases. Labels and numeric values are never covered by ornament.
- **Map**: preserve discovered-only information, routes and waystones. Folded-paper visual language can extend the existing cartographic frame without revealing the hidden map.
- **Character art**: actual frog hero, wearable equipment and regional preset layers; don't replace with generic human silhouettes.

## Components and ownership
- `scripts/fieldjournal_ui.gd` — original drawing primitives (`timber()`, `parchment()`, `ribbon()`, `plaque()`, `tag()`), reusable and noninteractive.
- `scripts/hud.gd` — Bellkeeper player plaque, Wayfinder region plaque, Field Notes tracker, Travel Belt label. Keep health, resource, ally HP, target HP, minimap and combat key positions usable.
- `scripts/windows.gd` — satchel equipment/storage/item-note headings, manuscript notes and dressing-board / garment headings. Reuse existing category filters, buttons, tabs, portraits and inventory logic.
- `art/storybook` — existing original nine-patch paper, panels, buttons and nav icons. New shapes are generated as Godot style resources, not licensed assets.
- `docs/VISUAL_BEAUTIFICATION_ROADMAP.md` — parent roadmap.

## Safety / acceptance
- No item, quest, combat, currency, class, unlock, NPC, weather, persistence or multiplayer changes.
- All visual additions are labels, styleboxes and containers, not blockers or interactive overlays.
- Do not create new mouse-capturing overlays; use MOUSE_FILTER_IGNORE on decoration.
- Mouse, keyboard focus, touch, 1280×720 and 926×428 mobile, compact HUD and Classic/Storybook modes must retain readable interaction.
- Keep help, quest and player HUD in stable positions; clip or paginate menus on narrow viewports.
- Test Godot import/parse and screenshot HUD, inventory, manuscript, wardrobe, combat, town map and mobile layout; gate merging on fixes.
- Keep the original reference image only as mood and material inspiration. All colors, geometry, text, styles and assets are authored specifically for Bellroot.

## Milestones
| ID | Scope | Status |
| --- | --- | --- |
| UI-FJ01 | Reusable parchment, timber, ribbon and decorative plaque primitives | Implemented in branch; runtime QA pending |
| UI-FJ02 | In-play HUD visual hierarchy: Bellkeeper, Wayfinder, Field Notes, Travel Belt | Implemented in branch; runtime QA pending |
| UI-FJ03 | Inventory satchel / manuscript / field-wardrobe section labels | Implemented in branch; runtime QA pending |
| UI-FJ04 | Full carved-button, item-card, color and focus audit | Planned |
| UI-FJ05 | Folded-map treatment, quest notes, parchment popups, notification system | Planned |
| UI-FJ06 | Physical phone, GL-compatibility, accessible scale and polish gate | Planned |

## First integration notes
The first slice uses existing Bellroot art plus procedural Godot theme styles, preserving existing buttons and panels rather than rewriting gameplay UI. Do not mark fully shipped without native runtime and browser checks.
