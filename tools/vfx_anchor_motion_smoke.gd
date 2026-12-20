extends SceneTree
## VFX anchor motion: the 12 placed effect proxies (#243) animate via
## scripts/vfx_anchor_motion.gd — slow Y spin for spirals/rings,
## lantern sway, base-anchored pulse — gated by reduced motion and
## the 64 m animate range, transform-only (no new draws/lights).
## Also locks the two anchor fixes: ember swirl off the Emberdeep
## forge heart, lantern halo off the river line.
## Run: godot --headless --path . --script res://tools/vfx_anchor_motion_smoke.gd
const Scenery := preload("res://scripts/scenery.gd")
const Motion := preload("res://scripts/vfx_anchor_motion.gd")
const Biome := preload("res://scripts/biome.gd")

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("VFX_ANCHOR_FAIL " + label)
		print("FAIL ", label)

func _initialize() -> void:
	var src := FileAccess.get_file_as_string("res://scripts/scenery.gd")
	check(src.contains("vfx_anchor_motion.gd"), "motion driver wired")
	check(src.contains("VFX_\" + row[0]"), "anchors named VFX_<kind>")
	check(Scenery.VFX_PLAN.size() == 12, "vfx plan has 12 rows")
	check(Motion.SPIN.size() == 12, "spin table covers 12 kinds")

	for row in Scenery.VFX_PLAN:
		var kind: String = row[0]
		check(Motion.SPIN.has(kind), kind + " in spin table")
		check(row[5] == 0.0, kind + " still non-physical")
		# Pose stays cozy: pulse within +-3.5%, spin slow.
		for t in [0.0, 1.3, 7.0, 40.0]:
			var pose := Motion.pose_at(kind, t, 1.7)
			check(pose.y >= 0.965 and pose.y <= 1.035,
				"%s pulse bounded at t=%.1f" % [kind, t])
		if kind == "lantern_glow_halo":
			for t in [0.0, 2.0, 9.0, 60.0]:
				check(absf(Motion.pose_at(kind, t, 0.5).x) <= 0.06,
					"lantern sways, never spins, t=%.1f" % t)
		else:
			var rate: float = Motion.SPIN[kind]
			check(absf(rate) >= 0.1 and absf(rate) <= 0.35,
				kind + " spin rate slow")
			check(is_equal_approx(
				Motion.pose_at(kind, 10.0, 0.0).x, rate * 10.0),
				kind + " yaw advances at spin rate")

	# Anchor fixes: no overlap with forge heart / river.
	for row in Scenery.VFX_PLAN:
		var at := Vector2(row[1], row[2])
		if row[0] == "ember_spark_swirl":
			check(at.distance_to(Vector2(186, 14)) >= 3.5,
				"ember swirl clear of forge heart (186,14)")
			check(at.distance_to(Vector2(191, 17.5)) >= 3.5,
				"ember swirl clear of bellows bench")
		if row[0] == "lantern_glow_halo":
			check(absf(at.x - Biome.river_x(at.y)) > 2.0,
				"lantern halo clear of river line")
			check(at.distance_to(Vector2(6, -7)) >= 3.5,
				"lantern halo clear of bell emblem")
			check(at.distance_to(Vector2(2, -16)) >= 3.5,
				"lantern halo clear of picture-book frame")

	# Driver behaviour on a fake anchor + world.
	var world := Node3D.new()
	root.add_child(world)
	var anchor := MeshInstance3D.new()
	anchor.position = Vector3(189, 0, 10.5)
	anchor.scale = Vector3.ONE * 1.15
	anchor.rotation.y = 0.2
	world.add_child(anchor)
	var driver = Motion.attach(anchor, world, "ember_spark_swirl", 5, false)
	check(driver != null, "driver attaches")
	check(anchor.get_child_count() == 1, "driver is anchor child")

	# Near + motion allowed: yaw/scale move off base.
	driver.sync_motion(0.5, false, false)
	check(not is_equal_approx(anchor.rotation.y, 0.2),
		"near anchor spins")
	check(anchor.scale.x >= 1.15 * 0.965
		and anchor.scale.x <= 1.15 * 1.035, "near anchor pulses in bounds")
	var spun_yaw: float = anchor.rotation.y
	var spun_scale: float = anchor.scale.x

	# Far: frozen exactly where it was (clock does not advance).
	driver.sync_motion(5.0, false, true)
	check(is_equal_approx(anchor.rotation.y, spun_yaw)
		and is_equal_approx(anchor.scale.x, spun_scale),
		"far anchor frozen")

	# Reduced motion: back to placed pose, stays there.
	driver.sync_motion(0.5, true, false)
	check(is_equal_approx(anchor.rotation.y, 0.2)
		and is_equal_approx(anchor.scale.x, 1.15),
		"reduced motion resets to placed pose")
	driver.sync_motion(0.5, true, false)
	check(is_equal_approx(anchor.rotation.y, 0.2),
		"reduced motion stays quiet")

	# Lite tick is slower but still animates.
	var lite_anchor := MeshInstance3D.new()
	lite_anchor.scale = Vector3.ONE * 1.2
	world.add_child(lite_anchor)
	var lite_driver = Motion.attach(lite_anchor, world,
		"bell_chime_rings", 0, true)
	lite_driver.sync_motion(0.06, false, false)
	check(is_equal_approx(lite_anchor.rotation.y, 0.0),
		"lite tick throttles sub-0.125s updates")
	lite_driver.sync_motion(0.2, false, false)
	check(lite_anchor.rotation.y > 0.0, "lite anchor still animates")

	print("vfx anchor motion smoke: %d checks, failures: %d"
		% [checks, failures])
	quit(1 if failures > 0 else 0)
