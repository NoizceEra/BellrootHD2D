extends RefCounted
## Original Bellroot pixel-frame primitives, drawn entirely in code.
## Pattern study only (nine-patch-style frames, slot states, nameplates,
## key caps) after DLAte-1201/free-pixel-ui-godot-rpgmaker; no source
## art, theme, font or icon from that pack is used or redistributed.
## See docs/PIXEL_UI.md for the licence note. Cozy storybook palette:
## walnut, parchment, moss and bell-gold -- never an Amber CRT clone.

const WALNUT := Color("39291f")
const TIMBER := Color("654832")
const PARCHMENT := Color("f3e7ca")
const MOSS := Color("536c4c")
const MOSS_LIGHT := Color("7d9a68")
const BELL_GOLD := Color("e8b84a")
const BELL_GOLD_BRIGHT := Color("ffd84a")
const INK := Color("2b1d12")
const SLOT_FILL := Color("2e3b2c")
const SLOT_FILL_POOR := Color("3a3230")

## Hard-edged stepped frame: square corners, no anti-aliasing, offset
## shadow -- reads as pixel art at any UI scale, mobile or desktop.
static func frame(fill: Color, edge: Color, border := 3, margin := 6.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(border)
	s.set_corner_radius_all(0)
	s.anti_aliasing = false
	s.set_content_margin_all(margin)
	s.shadow_color = Color(0.08, 0.05, 0.03, 0.55)
	s.shadow_size = 0
	s.shadow_offset = Vector2(3, 3)
	return s

## Hotbar / inventory slot states. Selected and hover get the gold
## stepped border the reference hotbars use to mark the active slot.
static func slot(state: String) -> StyleBoxFlat:
	match state:
		"selected":
			return frame(SLOT_FILL.lightened(0.18), BELL_GOLD_BRIGHT, 4, 4.0)
		"hover", "focus":
			return frame(SLOT_FILL.lightened(0.10), BELL_GOLD, 3, 4.0)
		"pressed":
			return frame(SLOT_FILL.darkened(0.25), BELL_GOLD, 3, 4.0)
		"poor", "disabled", "off":
			return frame(SLOT_FILL_POOR, TIMBER.darkened(0.2), 3, 4.0)
		_:
			return frame(SLOT_FILL, TIMBER, 3, 4.0)

## Transparent gold ring laid over a slot on hover/focus/selection.
static func ring() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0, 0, 0, 0)
	s.border_color = BELL_GOLD_BRIGHT
	s.set_border_width_all(3)
	s.set_corner_radius_all(0)
	s.anti_aliasing = false
	s.set_expand_margin_all(2)
	return s

## Small key-cap chip behind a hotbar key glyph (1-6 / R F G / pad).
static func keycap() -> StyleBoxFlat:
	return frame(Color("1f2a1e"), MOSS_LIGHT, 2, 2.0)

## Dialogue speaker nameplate: parchment tag with a moss edge, sized by
## its label so long names never clip on narrow screens.
static func nameplate() -> StyleBoxFlat:
	return frame(PARCHMENT, MOSS, 3, 8.0)

## Keyboard/gamepad focus ring for buttons: gold, square, unmissable.
static func focus() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0, 0, 0, 0)
	s.border_color = BELL_GOLD_BRIGHT
	s.set_border_width_all(3)
	s.set_corner_radius_all(0)
	s.anti_aliasing = false
	s.set_expand_margin_all(3)
	return s
