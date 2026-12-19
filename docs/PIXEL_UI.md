# Bellroot pixel UI (native recreation)

Quentin asked (2026-12-19) whether
[DLAte-1201/free-pixel-ui-godot-rpgmaker](https://github.com/DLAte-1201/free-pixel-ui-godot-rpgmaker)
could improve Bellroot's UX/UI.

## Licence check (why nothing was copied)

The pack's README says each sample has its own licence: files may be
modified and shipped **inside finished games**, but the source assets
may not be redistributed or sold as a pack, even after editing; the
Godot guide repeats "do not redistribute the art as an asset pack",
and the hotbar guide says "do not resell or redistribute it as an
asset pack or template". Bellroot's repository is **public**, so
committing their source PNGs, theme (`.tres`), icons, cursors or the
bundled Galmuri font would redistribute the source assets in exactly
the way the licence withholds. Shipping them only inside an exported
build would also split the public repo from the shipped game.

**Decision: pattern study only.** No file, image, theme, font or icon
from that pack is used in Bellroot. Credit for the pattern inspiration
goes to Seo Gyeongmin / ReSeorch.AI (Hardcoal Games); no credit was
required, and none of their art ships here.

## What was recreated, Bellroot-native

`scripts/pixel_ui.gd` draws original stepped pixel frames in code
(square corners, anti-aliasing off, hard offset shadow) in Bellroot's
cozy storybook palette (walnut, parchment, moss, bell-gold) — not the
pack's Amber CRT look:

- **Hotbar slots** (`hud.gd` `_action_slot`): pixel slot frame,
  gold ring on hover/keyboard focus, key-cap chip behind the key
  glyph, ready vs cannot-afford states. Slots are focusable, so
  keyboard/gamepad users get the same selection cue mouse users do.
- **Inventory slots** (`windows.gd` `_slot`): normal / hover /
  pressed / disabled / focus states, and a gold selected state for
  the inspected item (previously only a hover texture swap).
- **Dialogue nameplate**: the speaker name sits on a parchment
  pixel plaque that sizes to the name, so it stays readable on
  narrow/mobile layouts.
- **Button focus ring**: square gold pixel ring, replacing the
  rounded outline, consistent across menus.

Existing Bellroot nine-patch parchment panels, fonts and icons are
unchanged; this slice only adds the pixel-frame state language the
reference pack demonstrates (framed windows, slot states, nameplates,
key caps) in Bellroot's own art direction.

Guard: `tools/pixel_ui_smoke.gd`.
