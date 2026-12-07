# Rootbloom Storybook refresh

Storybook remains the default. Classic retains its original frame assets.

- Hand-cut, fibrous parchment for menus and quest notes. Paper tabs distinguish regular, hover, pressed and disabled states.
- Root-and-wildflower rings for the portrait and minimap, with dedicated player, target, wayfinder and belt frames. Touch controls use the same art without changing their hit areas.
- Skill-point hints clear the dock. Cooldown numerals use light ink over the dark mask.
- No changes to save format, navigation bindings or combat rules.

The original PNGs are reproducible with tools/draw_rootbloom.py (Pillow).

## Verify

- Godot headless: --storybook-ui-test and --selftest.
- Native renderer: set BELLROOT_QA_SAVE_ROOT to a dedicated output folder, then run --script res://tools/rootbloom_visual_capture.gd. It verifies the skin toggle and captures the 1280x720 HUD, target/cooldown, Journal, Inventory and Wardrobe, then the 926x428 simulated touch HUD. This is not a physical-phone check.
