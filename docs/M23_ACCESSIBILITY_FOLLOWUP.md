# M23 accessibility follow-up

Status: focused native implementation and QA slice, December 6, 2026.

## Scope and inspection

This follow-up inspected the title, calling selection, pause screen, tabbed game windows, map close action and code-drawn touch controls. Existing buttons already expose a visible warm-gold focus style. Touch combat targets use at least a 30 px visual radius plus an 8 px hit allowance (76 px effective diameter), and normal window buttons are 44 px high before the existing 1.15 touch-mode interface scale.

The bounded gap was focus entry: opening a screen left keyboard users without a selected control even though the controls could display focus. Pause check buttons also opted out of focus and used a 20 px minimum height.

## Implemented

- Title chooses Continue when available, otherwise New Journey.
- Calling selection focuses its first calling card.
- Pause focuses Resume; its Music, Screen shake and Damage numbers toggles now accept keyboard focus and have a 44 px minimum target height.
- The travel chart focuses its close button, and tabbed windows focus their first enabled control when opened.
- Added `tools/m23_accessibility_smoke.gd` to verify focus entry, enabled-control selection, pause toggle reachability and the existing 48 px minimum effective touch-target floor.

No art, narrative, release tooling, option/save fields or save serialization changed. This native smoke does not replace physical keyboard, controller or iOS/Android WebGL testing.

## Validation

- `Godot 4.7.2 --headless --path . --script res://tools/m23_accessibility_smoke.gd`
- `Godot 4.7.2 --headless --path . -- --selftest`

Record exact pass counts and any platform gaps in the commit handoff after running both commands.
