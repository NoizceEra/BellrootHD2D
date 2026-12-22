extends RefCounted
## Far actor Sprite3D range-cull (wave 42 slice B, draw calls weakest).
## LabelCull ranged far Label3D in Dec 19, but actor billboards were
## only ranged where each family remembered: enemies 58/40 Lite,
## murmurs 58+6, town NPCs visible-toggled <40 m. Dressed-world audit
## 2026-12-20 (orchard/roots/village census spots): ~27 resident
## Sprite3D with no visibility_range_end — all 8 wild Chorlings (Lite
## ranged them, desktop did not), ambient Citizen/Worker/festival/
## domestic-court actors and world-root sprites — drawn at any
## distance whenever in frustum, chorlings also casting double-sided
## into both sun splits at 24-50 m (5/3/5 casters per spot).
## This sweep ranges only sprites with no authored range, in place
## (nothing removed, held references stay valid, no visual change
## inside the range): 58+6, the enemy-sprite / merged static-cell
## range; 40+4 on Lite, the enemy Lite range. Transient sprites
## spawned during play (pixelfx, online visuals, floaters) are built
## after the sweep and not touched.
## Exemption: set_meta("keep_far_sprite", true) on a sprite that must
## draw at any distance.
## QA 2026-12-21 Lite cap: authored ranges were skipped entirely,
## so authored 58+6 sprites (gardener/merchant/resident/murmur)
## drew to 64 m on Lite, past the 40+4 Lite range _lite_clamp's
## comment promises for labels/sprites. On Lite, authored ranges
## clamp to 40+4 via minf; tight authored ranges and
## keep_far_sprite are untouched, desktop behaviour is unchanged.
## QA 2026-12-21 draw ceilings: desktop cap 58+6 -> 48+2.
## Ground ends ~38 m from the camera; un-authored sprites at
## 50-64 m (chimecross_ecosystem pair at the roots spot) drew
## off-screen. Roots draws 314 -> 311, other spots flat.
## QA 2026-12-21 Lite draw drift: Lite cap 40+4 -> 32+4, same
## camera-geometry argument as LabelCull (ground ~22 m north,
## ~18 m half-width; a sprite past 32+4 m is off-screen or a few
## pixels at the top edge). Measured Lite --shot draws: roots
## 247 -> 243, fogwood 234 -> 233, orchard 260 -> 255, village
## flat 227 (label+sprite caps combined). Desktop unchanged.
## QA 2026-12-21 Lite draw diet (#716 queue): Lite cap 32+4 ->
## 28+4 (LabelCull likewise); effective 32 m covers the max
## zoom-out visible corner (~31.6 m radial, #715). Desktop
## unchanged.
## QA 2026-12-22 desktop draw drift: all four desktop spots
## over ceiling (orchard 373/352, roots 328/311, fogwood
## 297/284, village 297/287; prims ~flat). Root cause is
## feature cost (wave59 nearby enemy nameplates +12 at
## orchard, wave64 minimap north marker +2), not a cull
## regression; ceilings never raised, so cut at source:
## authored sprite ranges now clamp on desktop too, to the
## un-authored 48+2 cap (authored 58+6 drew off-screen past
## the ~38 m ground edge, same argument as the Dec 21
## un-authored cut). LabelCull landmark/authored likewise.

const Lite := preload("res://scripts/lite.gd")

const RANGE := 48.0
const MARGIN := 2.0
const LITE_RANGE := 28.0
const LITE_MARGIN := 4.0


## lite_override: -1 = Lite.on(), 0 = force desktop, 1 = force Lite
## (smokes exercise both branches in one process).
static func sweep(root: Node, lite_override: int = -1) -> Dictionary:
	var lite := Lite.on() if lite_override < 0 else lite_override == 1
	var seen := 0
	var ranged := 0
	var clamped := 0
	var exempt := 0
	var sprites: Array = []
	if root is Sprite3D or root is AnimatedSprite3D:
		sprites.append(root)
	sprites.append_array(root.find_children("*", "Sprite3D", true, false))
	sprites.append_array(root.find_children("*", "AnimatedSprite3D", true, false))
	var range_end := LITE_RANGE if lite else RANGE
	var margin := LITE_MARGIN if lite else MARGIN
	for node in sprites:
		var sprite := node as GeometryInstance3D
		seen += 1
		if sprite.has_meta("keep_far_sprite"):
			exempt += 1
			continue
		if sprite.visibility_range_end > 0.0:
			if sprite.visibility_range_end > range_end \
					or sprite.visibility_range_end_margin > margin:
				sprite.visibility_range_end = minf(
					sprite.visibility_range_end, range_end)
				sprite.visibility_range_end_margin = minf(
					sprite.visibility_range_end_margin, margin)
				clamped += 1
			continue
		sprite.visibility_range_end = range_end
		sprite.visibility_range_end_margin = margin
		ranged += 1
	return {"seen": seen, "ranged": ranged, "clamped": clamped,
		"exempt": exempt}
