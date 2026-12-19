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

const LANDMARK_HEIGHT := 0.34
const LANDMARK_RANGE := 58.0
const LANDMARK_MARGIN := 6.0
const PLATE_RANGE := 40.0
const PLATE_MARGIN := 4.0


static func sweep(root: Node) -> Dictionary:
	var seen := 0
	var ranged := 0
	var exempt := 0
	var labels: Array = []
	if root is Label3D:
		labels.append(root)
	labels.append_array(root.find_children("*", "Label3D", true, false))
	for node in labels:
		var label := node as Label3D
		seen += 1
		if label.visibility_range_end > 0.0:
			continue
		if label.has_meta("keep_far_label"):
			exempt += 1
			continue
		var height := float(label.font_size) * label.pixel_size
		if height >= LANDMARK_HEIGHT:
			label.visibility_range_end = LANDMARK_RANGE
			label.visibility_range_end_margin = LANDMARK_MARGIN
		else:
			label.visibility_range_end = PLATE_RANGE
			label.visibility_range_end_margin = PLATE_MARGIN
		ranged += 1
	return {"seen": seen, "ranged": ranged, "exempt": exempt}
