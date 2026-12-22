extends SceneTree
## Far Label3D range-cull smoke (QA 2026-12-19, Ember-cover; #309
## next-QA queue). Before: 566 Label3D in the dressed world, 333
## unculled, 82/86/82 ancestor-visible drawn >82 m at the
## orchard/roots/fogwood census spots. After LabelCull.sweep (called
## from main after game setup, and from region_stream on streamed
## region builds): no unculled label remains, far-drawn labels at the
## census spots are 0, authored ranges are untouched, and the
## keep_far_label meta exemption holds. QA 2026-12-21: Lite cap —
## landmark labels stamp 28+4 on Lite (was 58+6, no Lite branch;
## 40+4 until the Lite draw-drift slice) and authored 58+6 labels
## clamp to 28+4; synthetic probes force
## both branches via lite_override, census follows Lite.on() so
## the smoke passes standard and with `-- --lite`.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . -s tools/label3d_range_cull_smoke.gd
const Main = preload("res://main.tscn")
const LabelCull = preload("res://scripts/label_cull.gd")
const Lite = preload("res://scripts/lite.gd")

var checks := 0
var failures := 0


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		push_error("LABEL3D_CULL_FAIL " + label)
		print("FAIL ", label)


func _label(parent: Node, font_size: int, pixel_size: float) -> Label3D:
	var l := Label3D.new()
	l.text = "probe"
	l.font_size = font_size
	l.pixel_size = pixel_size
	parent.add_child(l)
	return l


func _ancestor_visible(n: Node) -> bool:
	var c: Node = n
	while c != null:
		if c is Node3D and not (c as Node3D).visible:
			return false
		c = c.get_parent()
	return true


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	# Synthetic classes.
	var host := Node3D.new()
	root.add_child(host)
	var plate := _label(host, 42, 0.0055)
	var landmark := _label(host, 36, 0.01)
	var authored := _label(host, 42, 0.0055)
	authored.visibility_range_end = 9.0
	authored.visibility_range_end_margin = 1.5
	var exempt := _label(host, 42, 0.0055)
	exempt.set_meta("keep_far_label", true)
	var authored_far := _label(host, 36, 0.01)
	authored_far.visibility_range_end = 58.0
	authored_far.visibility_range_end_margin = 6.0
	var exempt_far := _label(host, 36, 0.01)
	exempt_far.visibility_range_end = 58.0
	exempt_far.visibility_range_end_margin = 6.0
	exempt_far.set_meta("keep_far_label", true)
	var nested_host := Node3D.new()
	host.add_child(nested_host)
	var nested := _label(nested_host, 30, 0.006)
	var result: Dictionary = LabelCull.sweep(host, 0)
	check(int(result.seen) == 7, "sweep sees 7 labels, got %s" % result.seen)
	check(int(result.ranged) == 3, "sweep ranges 3 labels, got %s" % result.ranged)
	check(int(result.clamped) == 1, "desktop sweep clamps authored_far, got %s" % result.clamped)
	check(int(result.exempt) == 2, "sweep exempts 2 labels, got %s" % result.exempt)
	check(plate.visibility_range_end == 40.0 and plate.visibility_range_end_margin == 4.0,
		"nameplate class ranges 40+4, got %s+%s" % [plate.visibility_range_end, plate.visibility_range_end_margin])
	check(landmark.visibility_range_end == 48.0 and landmark.visibility_range_end_margin == 2.0,
		"landmark class ranges 48+2, got %s+%s" % [landmark.visibility_range_end, landmark.visibility_range_end_margin])
	check(nested.visibility_range_end == 40.0, "nested label ranged")
	check(authored.visibility_range_end == 9.0 and authored.visibility_range_end_margin == 1.5,
		"authored range untouched")
	check(exempt.visibility_range_end == 0.0, "keep_far_label exemption untouched")
	check(authored_far.visibility_range_end == 48.0
		and authored_far.visibility_range_end_margin == 2.0,
		"desktop authored 58+6 clamps 48+2")
	check(exempt_far.visibility_range_end == 58.0, "desktop exempt 58+6 untouched")
	check(is_instance_valid(plate) and plate.get_parent() == host and plate.text == "probe",
		"ranged label kept in place with text")
	# Idempotent: a second sweep ranges nothing new.
	var again: Dictionary = LabelCull.sweep(host, 0)
	check(int(again.ranged) == 0, "second sweep is a no-op")
	# Lite branch on the same probes: landmark + authored 58+6 and
	# the desktop-stamped plate/nested 40+4 clamp to 28+4, tight
	# authored and both exemptions untouched.
	var lite_result: Dictionary = LabelCull.sweep(host, 1)
	check(int(lite_result.clamped) == 4,
		"lite sweep clamps landmark+authored+plate+nested, got %s" % lite_result.clamped)
	check(plate.visibility_range_end == 28.0 and nested.visibility_range_end == 28.0,
		"lite plate+nested clamp 28+4")
	# Desktop-stamped margin 2 is tighter than Lite 4; minf
	# never loosens, so the Lite clamp lands 28+2.
	check(landmark.visibility_range_end == 28.0
		and landmark.visibility_range_end_margin == 2.0,
		"lite landmark clamps 28+2, got %s+%s" % [landmark.visibility_range_end, landmark.visibility_range_end_margin])
	check(authored_far.visibility_range_end == 28.0
		and authored_far.visibility_range_end_margin == 2.0,
		"lite authored 48+2 clamps 28+2")
	check(authored.visibility_range_end == 9.0
		and authored.visibility_range_end_margin == 1.5,
		"lite tight authored range untouched")
	check(exempt_far.visibility_range_end == 58.0
		and exempt.visibility_range_end == 0.0,
		"lite keep_far_label exemptions untouched")
	var lite_again: Dictionary = LabelCull.sweep(host, 1)
	check(int(lite_again.ranged) == 0 and int(lite_again.clamped) == 0,
		"second lite sweep is a no-op")
	# Fresh un-ranged landmark stamps 28+4 directly on Lite.
	var lite_host := Node3D.new()
	root.add_child(lite_host)
	var lite_landmark := _label(lite_host, 36, 0.01)
	LabelCull.sweep(lite_host, 1)
	check(lite_landmark.visibility_range_end == 28.0
		and lite_landmark.visibility_range_end_margin == 4.0,
		"lite landmark stamps 28+4, got %s+%s" % [lite_landmark.visibility_range_end, lite_landmark.visibility_range_end_margin])
	lite_host.queue_free()
	host.queue_free()

	# Dressed world census.
	var main = Main.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var labels: Array = main.find_children("*", "Label3D", true, false)
	check(labels.size() >= 500, "dressed world has >=500 Label3D, got %d" % labels.size())
	var unculled := 0
	var plate_ranged := 0
	var landmark_ranged := 0
	var over_lite_cap := 0
	for node in labels:
		var l := node as Label3D
		if l.visibility_range_end <= 0.0 and not l.has_meta("keep_far_label"):
			unculled += 1
		if l.visibility_range_end == (28.0 if Lite.on() else 40.0):
			plate_ranged += 1
		if l.visibility_range_end == 48.0:
			landmark_ranged += 1
		if l.visibility_range_end + l.visibility_range_end_margin > 32.001 \
				and not l.has_meta("keep_far_label"):
			over_lite_cap += 1
	check(unculled == 0, "no unculled Label3D after sweep, got %d" % unculled)
	check(plate_ranged >= 200, "nameplate-class labels ranged plate cap, got %d" % plate_ranged)
	if Lite.on():
		check(landmark_ranged == 0,
			"lite no label ranged 58, got %d" % landmark_ranged)
		check(over_lite_cap == 0,
			"lite no label past 28+4 cap, got %d" % over_lite_cap)
	else:
		check(landmark_ranged >= 30, "landmark-class labels ranged 48, got %d" % landmark_ranged)
	var spots := {"orchard": Vector3(20, 0, 1.5), "roots": Vector3(20, 0, 34.5),
		"fogwood": Vector3(30, 0, -34)}
	for spot_name in spots:
		var far := 0
		for node in labels:
			var l := node as Label3D
			var d: float = l.global_position.distance_to(spots[spot_name])
			var draws: bool = _ancestor_visible(l) and (l.visibility_range_end <= 0.0 \
				or d <= l.visibility_range_end + l.visibility_range_end_margin)
			if draws and d > 82.0:
				far += 1
		check(far == 0, "%s far>82m drawn Label3D == 0, got %d" % [spot_name, far])
	print("label3d_range_cull_smoke: %d checks, %d failures (labels=%d plate40=%d landmark48=%d)" \
		% [checks, failures, labels.size(), plate_ranged, landmark_ranged])
	quit(1 if failures > 0 else 0)
