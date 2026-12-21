extends SceneTree
## Static-caster 24 m shadow profile smoke (opt wave 45). Before:
## joined ArrayMesh cells / tall trees / long walls whose origin sat
## >24 m from the orchard spot while their AABB reached inside 24 m
## inflated the PSSM split bounds (15 such casters = ~72 of ~597
## frozen-frame draws; all static casters origin>24 m = ~93 draws,
## prims -59k, screenshot mean abs diff 0.024). After: ShadowCull
## registers static Mesh/MultiMesh casters at build/stream time and
## restores their authored cast mode inside 24 m (origin distance,
## the actor profile), off beyond. Locked below: synthetic profile
## semantics + 0 far static casters at orchard/roots with near
## casters still casting (non-vacuous), and restoration on return.
## Run: BELLROOT_QA_SAVE_ROOT=<scratch> godot --headless --path . -s tools/shadow_range_cull_smoke.gd
const Main = preload("res://main.tscn")
const ShadowCull = preload("res://scripts/shadow_cull.gd")

var checks := 0
var failures := 0


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		push_error("SHADOW_CULL_FAIL " + label)
		print("FAIL ", label)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	# Synthetic registry semantics.
	var cull = ShadowCull.new()
	var host := Node3D.new()
	root.add_child(host)
	var near := MeshInstance3D.new()
	near.mesh = BoxMesh.new()
	near.position = Vector3(10, 0, 0)
	host.add_child(near)
	var far := MeshInstance3D.new()
	far.mesh = BoxMesh.new()
	far.position = Vector3(40, 0, 0)
	far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	host.add_child(far)
	var off := MeshInstance3D.new()
	off.mesh = BoxMesh.new()
	off.position = Vector3(5, 0, 0)
	off.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	host.add_child(off)
	var exempt := MeshInstance3D.new()
	exempt.mesh = BoxMesh.new()
	exempt.position = Vector3(60, 0, 0)
	exempt.set_meta("keep_shadow", true)
	host.add_child(exempt)
	var sprite := Sprite3D.new()
	sprite.position = Vector3(50, 0, 0)
	host.add_child(sprite)
	check(cull.register(host) == 2, "registers 2 static casters, got %d" % cull.size())
	check(cull.register(host) == 0, "re-register is a no-op")
	cull.update(Vector3.ZERO)
	check(near.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON,
			"near caster keeps authored cast")
	check(far.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"far caster switched off")
	check(exempt.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON,
			"keep_shadow exemption untouched")
	check(off.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"authored shadow-off untouched")
	cull.update(Vector3(0.5, 0, 0))
	check(far.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"move gate holds inside 1 m")
	cull.invalidate()
	cull.update(Vector3(40, 0, 0))
	check(far.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED,
			"authored double-sided restored inside range")
	check(near.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"caster left behind switches off")
	far.queue_free()
	await process_frame
	cull.invalidate()
	cull.update(Vector3.ZERO)
	check(cull.size() == 1, "freed caster pruned, got %d" % cull.size())
	host.queue_free()

	# Dressed world census lock at both draw spots.
	var main = Main.instantiate()
	root.add_child(main)
	for i in 6:
		await process_frame
	check(main.shadow_cull.size() >= 300,
			"registry populated, got %d" % main.shadow_cull.size())
	for spot in [Vector3(20, 0, 1.5), Vector3(20, 0, 34.5)]:
		main.player.global_position = spot
		main.shadow_cull.invalidate()
		main.shadow_cull.update(spot)
		for i in 30:
			await process_frame
		main.shadow_cull.invalidate()
		main.shadow_cull.update(spot)
		var far_casters := 0
		var near_casters := 0
		var stack: Array = []
		for child in main.get_children():
			stack.append([child, false])
		while not stack.is_empty():
			var entry: Array = stack.pop_back()
			var node: Node = entry[0]
			var scripted: bool = entry[1] or node.get_script() != null
			for child in node.get_children():
				stack.append([child, scripted])
			if scripted or not (node is MeshInstance3D or node is MultiMeshInstance3D):
				continue
			var gi := node as GeometryInstance3D
			if not gi.is_visible_in_tree() or gi.has_meta("keep_shadow"):
				continue
			var dist := Vector2(gi.global_position.x - spot.x,
					gi.global_position.z - spot.z).length()
			if gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				if dist > ShadowCull.RANGE:
					far_casters += 1
					print("  far caster ", gi.get_class(), " ", gi.name, " pos=", gi.global_position,
							" parent=", gi.get_parent().name, " meta=", gi.get_meta_list())
				else:
					near_casters += 1
		check(far_casters == 0,
				"no static caster origin>24 m at %s, got %d" % [spot, far_casters])
		check(near_casters >= 20,
				"near static casters still cast at %s, got %d" % [spot, near_casters])
	print("shadow_range_cull_smoke: %d checks, %d failures (registry=%d)"
			% [checks, failures, main.shadow_cull.size()])
	quit(1 if failures > 0 else 0)
