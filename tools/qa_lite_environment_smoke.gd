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
	check(env.glow_enabled == not Lite.on(), "glow follows lite=%s got=%s" % [Lite.on(), env.glow_enabled])
	var dof: bool = not Lite.on() and not compat
	check(main.cam_attr.dof_blur_far_enabled == dof and main.cam_attr.dof_blur_near_enabled == dof,
		"camera dof gated lite=%s compat=%s" % [Lite.on(), compat])
	check((main.get_node_or_null("WebDepthBlur") != null) == (compat and not Lite.on()),
		"web depth blur fallback iff compat and not lite lite=%s compat=%s" % [Lite.on(), compat])
	var tufts := main.get_node_or_null("VillageTufts") as MultiMeshInstance3D
	check(tufts != null, "VillageTufts multimesh present")
	if tufts != null:
		var expected: int = Lite.particles(2600, 600)
		check(tufts.multimesh.instance_count == expected,
			"tuft instances lite=%s expected=%d got=%d" % [Lite.on(), expected, tufts.multimesh.instance_count])
		# Headless dummy RenderingServer retains no multimesh buffer, so
		# placement is verified via the placed_instances meta _tufts records.
		check(int(tufts.get_meta("placed_instances", -1)) == expected,
			"every tuft instance placed placed=%s expected=%d" % [tufts.get_meta("placed_instances", -1), expected])
		check(tufts.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "tufts cast no shadow")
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
	print("QA_LITE_ENVIRONMENT_%s: checks=%d failures=%d lite=%s compat=%s" % [
		"PASS" if failures == 0 else "FAIL", checks, failures, Lite.on(), compat])
	quit(1 if failures > 0 else 0)
