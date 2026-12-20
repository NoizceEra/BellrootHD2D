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

const Lite := preload("res://scripts/lite.gd")

const RANGE := 58.0
const MARGIN := 6.0
const LITE_RANGE := 40.0
const LITE_MARGIN := 4.0


static func sweep(root: Node) -> Dictionary:
	var seen := 0
	var ranged := 0
	var exempt := 0
	var sprites: Array = []
	if root is Sprite3D or root is AnimatedSprite3D:
		sprites.append(root)
	sprites.append_array(root.find_children("*", "Sprite3D", true, false))
	sprites.append_array(root.find_children("*", "AnimatedSprite3D", true, false))
	var range_end := LITE_RANGE if Lite.on() else RANGE
	var margin := LITE_MARGIN if Lite.on() else MARGIN
	for node in sprites:
		var sprite := node as GeometryInstance3D
		seen += 1
		if sprite.visibility_range_end > 0.0:
			continue
		if sprite.has_meta("keep_far_sprite"):
			exempt += 1
			continue
		sprite.visibility_range_end = range_end
		sprite.visibility_range_end_margin = margin
		ranged += 1
	return {"seen": seen, "ranged": ranged, "exempt": exempt}
