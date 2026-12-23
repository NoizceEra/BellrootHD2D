extends SceneTree
## C04/C02 QA: Compatibility/Lite environment gating + village tuft budget.
## SSAO and volumetric fog do not exist in gl_compatibility (web), and Lite
## tufts must place only the instances that exist (600, not sample 2600).
## Passes in Standard and with `-- --lite`; expectations follow Lite.on().
const Main := preload("res://main.tscn")
const Lite := preload("res://scripts/lite.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FAIL: " + label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scratch := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):
		quit(2)
		return
	var main: Node = Main.instantiate()
	root.add_child(main)
	await process_frame
	var compat: bool = RenderingServer.get_current_rendering_method() == "gl_compatibility"
	var env: Environment = main.env
	check(env.ssao_enabled == (not Lite.on() and not compat),
		"ssao gated lite=%s compat=%s got=%s" % [Lite.on(), compat, env.ssao_enabled])
	check(env.volumetric_fog_enabled == (not Lite.on() and not compat),
		"volumetric fog gated lite=%s compat=%s got=%s" % [Lite.on(), compat, env.volumetric_fog_enabled])
	# The lighter look (light_look.gd) has no glow; -- --light-look=classic brings it back.
	var classic: bool = load("res://scripts/light_look.gd").mode() == ""
	check(env.glow_enabled == (classic and not Lite.on()), "glow follows lite=%s got=%s" % [Lite.on(), env.glow_enabled])
	var dof: bool = not Lite.on() and not compat
	check(main.cam_attr.dof_blur_far_enabled == dof and main.cam_attr.dof_blur_near_enabled == dof,
		"camera dof gated lite=%s compat=%s" % [Lite.on(), compat])
	check((main.get_node_or_null("WebDepthBlur") != null) == (compat and not Lite.on()),
		"web depth blur fallback iff compat and not lite lite=%s compat=%s" % [Lite.on(), compat])
	# QA 2026-12-21 tuft bands: three z bands (VillageTufts/Mid/South),
	# each with exact custom_aabb + 58 m range from the AABB near edge,
	# so bands behind/below the fixed camera cull. Totals must still
	# place every instance exactly once.
	var tufts := main.get_node_or_null("VillageTufts") as MultiMeshInstance3D
	check(tufts != null, "VillageTufts multimesh present")
	if tufts != null:
		var expected: int = Lite.particles(2600, 600)
		var total_instances := 0
		var total_placed := 0
		for band_name in ["VillageTufts", "VillageTuftsMid", "VillageTuftsSouth"]:
			var band := main.get_node_or_null(band_name) as MultiMeshInstance3D
			check(band != null, "tuft band present %s" % band_name)
			if band == null:
				continue
			total_instances += band.multimesh.instance_count
			# Headless dummy RenderingServer retains no multimesh buffer, so
			# placement is verified via the placed_instances meta _tufts records.
			total_placed += int(band.get_meta("placed_instances", -1))
			check(band.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
				"tuft band casts no shadow %s" % band_name)
			check(band.custom_aabb.size.length() > 0.0,
				"tuft band custom_aabb stamped %s" % band_name)
			check(band.visibility_range_end <= 58.0,
				"tuft band range from AABB edge %s end=%s" % [band_name, band.visibility_range_end])
		check(total_instances == expected,
			"tuft instances lite=%s expected=%d got=%d" % [Lite.on(), expected, total_instances])
		check(total_placed == expected,
			"every tuft instance placed placed=%d expected=%d" % [total_placed, expected])
		# Prim lock (QA 2026-12-21): blade is one 4-seg cone band, no
		# caps = 8 prims/instance; rings/caps regressed orchard prims
		# past its ceiling (20/instance x 2600).
		var blade_prims := 0
		var blade_mesh := tufts.multimesh.mesh
		for s in blade_mesh.get_surface_count():
			var arrays := blade_mesh.surface_get_arrays(s)
			var idx: Variant = arrays[Mesh.ARRAY_INDEX]
			blade_prims += (idx.size() / 3) if idx != null and idx.size() > 0 else 0
		check(blade_prims == 8, "tuft blade prims/instance == 8 got %d" % blade_prims)
	# Marker prim diet lock (QA 2026-12-21): default TorusMesh/
	# SphereMesh are 64x32 (~4.1k prims) — the player ground ring
	# and story-marker lamps were census top casters at village.
	# Every torus/sphere primitive in the built tree must carry an
	# explicit segment diet (<=1024 prims) or be a named exception.
	var prim_bombs := 0
	var bomb_worst := 0
	var stack: Array = [main]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child in node.get_children():
			stack.append(child)
		if node is MeshInstance3D and (node as MeshInstance3D).mesh is PrimitiveMesh:
			var pm := (node as MeshInstance3D).mesh as PrimitiveMesh
			if pm is TorusMesh or pm is SphereMesh:
				var arrays := pm.get_mesh_arrays()
				var idx: Variant = arrays[Mesh.ARRAY_INDEX]
				var prims: int = idx.size() / 3 if idx != null else 0
				if prims > 1024:
					prim_bombs += 1
					bomb_worst = maxi(bomb_worst, prims)
	check(prim_bombs == 0,
		"no default-segment torus/sphere prim bombs, got %d worst %d" % [prim_bombs, bomb_worst])
	# Lite sweep lock (QA 2026-12-21): the flat 52.0 assign raised
	# tight authored Lite ranges (28 pockets/blooms, 36 flora, 40
	# town) and, running before join_kit_landmarks, rewrote 58-range
	# pieces to 52 so the Lite join never ran. Clamp now sits after
	# the join with a minf guard; labels/sprites belong to
	# LabelCull/SpriteCull. Census every small non-label/sprite
	# geometry piece in the built tree.
	var range_hist := {}
	var over := 0
	var unstamped := 0
	var at_cap := 0
	var tight := 0
	var first_over := ""
	for node in main.find_children("*", "GeometryInstance3D", true, false):
		if node is Label3D or node is Sprite3D or node is AnimatedSprite3D:
			continue
		var g := node as GeometryInstance3D
		if g.get_aabb().size.length() >= 40.0:
			continue
		var r := g.visibility_range_end
		range_hist[int(round(r))] = int(range_hist.get(int(round(r)), 0)) + 1
		if Lite.on():
			if r == 0.0:
				unstamped += 1
			elif r + g.visibility_range_end_margin > 46.001:
				over += 1
				if first_over.is_empty():
					first_over = "%s range=%.1f" % [g.name, r]
			elif is_equal_approx(r, 46.0):
				at_cap += 1
			elif r <= 40.0:
				tight += 1
		elif r > 54.001:
			over += 1
			if first_over.is_empty():
				first_over = "%s range=%.1f" % [g.name, r]
		elif is_equal_approx(r, 54.0):
			at_cap += 1
		elif is_equal_approx(r, 48.0):
			tight += 1
	if Lite.on():
		check(over == 0, "lite no small geometry ranged past 46+margin over=%d first=%s" % [over, first_over])
		check(unstamped == 0, "lite every small geometry stamped unstamped=%d" % unstamped)
		check(at_cap > 0, "lite joined/clamped cells at 46 count=%d" % at_cap)
		check(tight > 0, "lite tight authored ranges survive (<=40) count=%d" % tight)
	else:
		# QA 2026-12-22 desktop clamp: joined/unjoined cap 54,
		# low cap 36 (main.gd); pre-clamp 58 expectation retired.
		check(over == 0, "desktop no small geometry ranged past 54 over=%d first=%s" % [over, first_over])
		check(at_cap > 0, "desktop capped cells at 54 count=%d" % at_cap)
		check(tight > 0, "desktop authored 48 ranges survive count=%d" % tight)
	print("QA_LITE_RANGES ", range_hist)
	print("QA_LITE_ENVIRONMENT_%s: checks=%d failures=%d lite=%s compat=%s" % [
		"PASS" if failures == 0 else "FAIL", checks, failures, Lite.on(), compat])
	quit(1 if failures > 0 else 0)
