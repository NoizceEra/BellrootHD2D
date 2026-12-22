extends RefCounted
## Far Label3D range-cull (QA 2026-12-19, Ember-cover; next-QA item
## from the cull-unmerged census, #309). Dressed-world census before:
## 566 Label3D, 333 with no visibility_range_end, and 82/86/82 of them
## ancestor-visible and drawn >82 m from the orchard/roots/fogwood
## census spots — every far-drawn label was unculled. The unculled set
## is nameplates, shop/landmark signs, gather labels and "?" markers:
## none is fixed_size, and the largest world text height is 0.49 m
## (town NPC marker), so none is intended to read map-wide; authored
## labels already cull at 5-40 m. This sweep ranges only labels that
## have no authored range, in place (nothing removed, held references
## stay valid, no visual change inside the range):
##   world text height >= 0.34 m (landmark/gate/"?" signs) -> 58+6,
##     the merged static-cell range;
##   everything else (nameplates, small signs) -> 40+4, the enemy
##     nameplate range.
## Exemption: set_meta("keep_far_label", true) on a label that must
## draw at any distance. Transient labels spawned during play
## (combat warnings, captions) are short-lived and not swept.
## QA 2026-12-21 Lite cap: this sweep had no Lite branch, so
## landmark labels stamped 58+6 on Lite and authored 58+6 labels
## (gather signs, town marks) were skipped entirely — both drew to
## 64 m, past the 40+4 Lite range _lite_clamp's comment promises
## for labels/sprites. On Lite, landmark labels stamp 40+4 and
## authored ranges clamp to 40+4 via minf; tight authored ranges
## and keep_far_label are untouched, desktop is unchanged.
## QA 2026-12-21 Lite draw drift: the #657 Lite draw ceilings were
## pre-rebase actuals — merged #657 itself measures village 227 /
## roots 248 / fogwood 234 vs ceilings 223/244/230, and HEAD is
## 227/247/234, so the breach is not new content. The fixed camera
## shows ground ~22 m north / ~18 m half-width, and the largest
## label text is 0.49 m: past ~32 m a label is off-screen or
## unreadable, so Lite labels (landmark, plate and authored clamp)
## now cap at 32+4 instead of 40+4 (SpriteCull Lite cap likewise).
## Desktop unchanged.
## QA 2026-12-21 Lite draw diet (#716 queue): Lite cap 32+4 ->
## 28+4 (SpriteCull likewise). Effective cut 32 m still covers
## the max zoom-out (1.12x, #715) visible corner (~31.6 m radial:
## ~24.5 north, ~20 half-width); the 32-36 m annulus was wholly
## off-screen. Desktop unchanged.
## QA 2026-12-22 desktop draw drift: all four desktop spots
## over ceiling (feature cost: wave59 nameplates, wave64
## minimap marker; ceilings never raised). Landmark labels
## stamp 48+2 on desktop (was 58+6) and authored ranges clamp
## to 48+2, matching SpriteCull's desktop cap: ground ends
## ~38 m from camera and max text height is 0.49 m, so
## 50-64 m labels drew off-screen or unreadable.

const Lite := preload("res://scripts/lite.gd")

const LANDMARK_HEIGHT := 0.34
const LANDMARK_RANGE := 48.0
const LANDMARK_MARGIN := 2.0
const LITE_RANGE := 28.0
const LITE_MARGIN := 4.0
const PLATE_RANGE := 40.0
const PLATE_MARGIN := 4.0

## Wave 79: Alt+V nameplate toggle. Session-only, default shown;
## per-frame plate writers AND this flag so hidden plates stay hidden.
static var plates_shown := true


## lite_override: -1 = Lite.on(), 0 = force desktop, 1 = force Lite
## (smokes exercise both branches in one process).
static func sweep(root: Node, lite_override: int = -1) -> Dictionary:
	var lite := Lite.on() if lite_override < 0 else lite_override == 1
	var seen := 0
	var ranged := 0
	var clamped := 0
	var exempt := 0
	var labels: Array = []
	if root is Label3D:
		labels.append(root)
	labels.append_array(root.find_children("*", "Label3D", true, false))
	for node in labels:
		var label := node as Label3D
		seen += 1
		if label.has_meta("keep_far_label"):
			exempt += 1
			continue
		var cap_range := LITE_RANGE if lite else LANDMARK_RANGE
		var cap_margin := LITE_MARGIN if lite else LANDMARK_MARGIN
		if label.visibility_range_end > 0.0:
			if label.visibility_range_end > cap_range \
					or label.visibility_range_end_margin > cap_margin:
				label.visibility_range_end = minf(
					label.visibility_range_end, cap_range)
				label.visibility_range_end_margin = minf(
					label.visibility_range_end_margin, cap_margin)
				clamped += 1
			continue
		var height := float(label.font_size) * label.pixel_size
		if height >= LANDMARK_HEIGHT:
			label.visibility_range_end = \
				LITE_RANGE if lite else LANDMARK_RANGE
			label.visibility_range_end_margin = \
				LITE_MARGIN if lite else LANDMARK_MARGIN
		else:
			label.visibility_range_end = \
				LITE_RANGE if lite else PLATE_RANGE
			label.visibility_range_end_margin = \
				LITE_MARGIN if lite else PLATE_MARGIN
		ranged += 1
	return {"seen": seen, "ranged": ranged, "clamped": clamped,
		"exempt": exempt}
