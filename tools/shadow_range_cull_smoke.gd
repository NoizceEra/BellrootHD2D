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
## Wave 46 adds the village lamp-shadow trapezoid gate: synthetic
## rel-position semantics + 0 lamp shadows at orchard/roots, all
## six on at village (frozen A/B orchard 500 -> 357 draws, roots
## 398 -> 300; see scripts/shadow_cull.gd).
## Wave 47 adds the near-lamp caster exemption: MultiMesh/flat/
## small static casters and billboard sprites move to render
## layer 2, which the six lamps' shadow_caster_mask excludes
## (frozen village invalidation spike 896/967 -> 602/639 draws,
## steady 473 unchanged, prims identical; sun/camera masks are
## all-layers, so exempt casters still draw and sun-shadow).
## Wave 48 adds the nearest-lamp budget + sub-3 m exemption:
## frozen village spike 738/767 -> 372/374, steady 471 -> 353
## (only the three nearest trapezoid-wanted lamps cast; only
## tree/tower-height occluders keep lamp shadows; sprites move
## layers even while cast-off, closing the actor-profile hole).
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

	# Caster trapezoid gate (QA 2026-12-21 draw ceilings).
	check(ShadowCull.caster_shadow_wanted(Vector3(0, 0, -24)),
		"north caster at 24 m keeps shadow")
	check(not ShadowCull.caster_shadow_wanted(Vector3(0, 0, -28)),
		"caster past north bound culled")
	check(not ShadowCull.caster_shadow_wanted(Vector3(20, 0, 0)),
		"east caster outside half-width culled")
	check(ShadowCull.caster_shadow_wanted(Vector3(20, 0, -20)),
		"north-east caster inside tapered width keeps shadow")
	check(not ShadowCull.caster_shadow_wanted(Vector3(0, 0, 12)),
		"south caster behind camera culled")

	# Lamp trapezoid gate (wave 46): synthetic semantics.
	check(ShadowCull.lamp_shadow_wanted(Vector3(0, 2.3, 0)),
			"lamp at player keeps shadow")
	check(ShadowCull.lamp_shadow_wanted(Vector3(-11.6, 2.3, 1.05)),
			"village west lamp rel keeps shadow")
	check(not ShadowCull.lamp_shadow_wanted(Vector3(-14.2, 2.3, 2.35)),
			"nearest orchard lamp rel loses shadow (disc sliver only)")
	check(not ShadowCull.lamp_shadow_wanted(Vector3(-15.6, 2.3, -1.65)),
			"second orchard lamp rel loses shadow")
	check(not ShadowCull.lamp_shadow_wanted(Vector3(-18.5, 2.3, -28.05)),
			"nearest roots lamp rel loses shadow")
	check(ShadowCull.lamp_shadow_wanted(Vector3(0, 2.3, -24)),
			"lamp 24 m north keeps shadow (disc on screen)")
	check(not ShadowCull.lamp_shadow_wanted(Vector3(0, 2.3, 14)),
			"lamp 14 m south loses shadow (disc off-screen)")
	var lamp_cull = ShadowCull.new()
	var lamp_host := Node3D.new()
	root.add_child(lamp_host)
	var lamp := OmniLight3D.new()
	lamp.shadow_enabled = true
	lamp.position = Vector3(-20, 2.3, 0)
	lamp_host.add_child(lamp)
	var plain := OmniLight3D.new()
	plain.position = Vector3(0, 2.3, 0)
	lamp_host.add_child(plain)
	check(lamp_cull.register_lamp(lamp), "shadow lamp registers")
	check(not lamp_cull.register_lamp(lamp), "lamp re-register is a no-op")
	check(not lamp_cull.register_lamp(plain),
			"authored shadow-off lamp never registers")
	lamp_cull.update(Vector3.ZERO)
	check(not lamp.shadow_enabled, "far west lamp shadow switched off")
	check(not plain.shadow_enabled, "unregistered lamp untouched")
	lamp_cull.invalidate()
	lamp_cull.update(Vector3(-20, 0, 0))
	check(lamp.shadow_enabled, "lamp shadow restored inside trapezoid")
	check(lamp.shadow_caster_mask & ShadowCull.LAMP_EXEMPT_LAYER == 0,
			"lamp caster mask excludes exempt layer")
	check(lamp.shadow_caster_mask & 1 != 0,
			"lamp caster mask still includes layer 1 occluders")
	lamp_host.queue_free()
	await process_frame
	# Nearest-lamp budget (wave 48): five wanted lamps, three cast.
	var budget_cull = ShadowCull.new()
	var budget_host := Node3D.new()
	root.add_child(budget_host)
	var budget_lamps: Array = []
	for lx in [2.0, 4.0, 6.0, 8.0, 10.0]:
		var bl := OmniLight3D.new()
		bl.shadow_enabled = true
		bl.position = Vector3(lx, 2.3, 0)
		budget_host.add_child(bl)
		budget_cull.register_lamp(bl)
		budget_lamps.append(bl)
	budget_cull.update(Vector3.ZERO)
	var casting := 0
	for bl in budget_lamps:
		if bl.shadow_enabled:
			casting += 1
	check(casting == ShadowCull.MAX_SHADOW_LAMPS,
			"lamp budget caps casting lamps, got %d" % casting)
	check(budget_lamps[0].shadow_enabled and budget_lamps[1].shadow_enabled
			and budget_lamps[2].shadow_enabled,
			"three nearest lamps cast")
	check(not budget_lamps[3].shadow_enabled
			and not budget_lamps[4].shadow_enabled,
			"farther wanted lamps lose shadow to the budget")
	budget_cull.invalidate()
	budget_cull.update(Vector3(10, 0, 0))
	check(budget_lamps[4].shadow_enabled and budget_lamps[3].shadow_enabled
			and budget_lamps[2].shadow_enabled
			and not budget_lamps[0].shadow_enabled,
			"budget re-picks nearest as the player moves")
	budget_host.queue_free()
	await process_frame

	# Near-lamp caster exemption (wave 47): synthetic semantics.
	var exempt_cull = ShadowCull.new()
	var exempt_host := Node3D.new()
	root.add_child(exempt_host)
	var big := MeshInstance3D.new()
	var big_mesh := BoxMesh.new()
	big_mesh.size = Vector3(3.4, 3.4, 2.6)
	big.mesh = big_mesh
	exempt_host.add_child(big)
	var small := MeshInstance3D.new()
	var small_mesh := BoxMesh.new()
	small_mesh.size = Vector3(0.68, 0.68, 0.68)
	small.mesh = small_mesh
	exempt_host.add_child(small)
	var flat := MeshInstance3D.new()
	var flat_mesh := BoxMesh.new()
	flat_mesh.size = Vector3(8.0, 0.2, 8.0)
	flat.mesh = flat_mesh
	exempt_host.add_child(flat)
	var patch := MultiMeshInstance3D.new()
	var patch_mm := MultiMesh.new()
	patch_mm.transform_format = MultiMesh.TRANSFORM_3D
	patch_mm.mesh = big_mesh
	patch_mm.instance_count = 1
	patch.multimesh = patch_mm
	exempt_host.add_child(patch)
	var actor := Sprite3D.new()
	exempt_host.add_child(actor)
	var authored_off := Sprite3D.new()
	authored_off.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	exempt_host.add_child(authored_off)
	var medium := MeshInstance3D.new()
	var medium_mesh := BoxMesh.new()
	medium_mesh.size = Vector3(2.0, 2.4, 2.0)
	medium.mesh = medium_mesh
	exempt_host.add_child(medium)
	var joined := MeshInstance3D.new()
	var joined_mesh := BoxMesh.new()
	joined_mesh.size = Vector3(7.0, 2.8, 6.0)
	joined.mesh = joined_mesh
	exempt_host.add_child(joined)
	exempt_cull.register(exempt_host)
	check(big.layers == 1, "tall occluder stays on layer 1 for lamp shadows")
	check(small.layers == ShadowCull.LAMP_EXEMPT_LAYER,
			"small prop exempt from lamp shadows")
	check(medium.layers == ShadowCull.LAMP_EXEMPT_LAYER,
			"sub-3 m medium prop exempt from lamp shadows")
	check(joined.layers == ShadowCull.LAMP_EXEMPT_LAYER,
			"sub-3 m joined cell exempt from lamp shadows")
	check(flat.layers == ShadowCull.LAMP_EXEMPT_LAYER,
			"flat slab exempt from lamp shadows")
	check(patch.layers == ShadowCull.LAMP_EXEMPT_LAYER,
			"MultiMesh patch exempt from lamp shadows")
	check(actor.layers == ShadowCull.LAMP_EXEMPT_LAYER,
			"billboard sprite exempt from lamp shadows")
	check(authored_off.layers == ShadowCull.LAMP_EXEMPT_LAYER,
			"cast-off sprite still exempt (actor profile flips it on later)")
	check(small.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"exempt caster keeps authored cast mode for the sun")
	check(exempt_cull.exempt_total == 7,
			"seven exempt casters counted, got %d" % exempt_cull.exempt_total)
	exempt_cull.register(exempt_host)
	check(exempt_cull.exempt_total == 7, "exemption re-register is a no-op")
	exempt_host.queue_free()
	await process_frame

	# Dressed world census lock at both draw spots.
	var main = Main.instantiate()
	root.add_child(main)
	for i in 6:
		await process_frame
	check(main.shadow_cull.size() >= 300,
			"registry populated, got %d" % main.shadow_cull.size())
	check(main.shadow_cull.lamp_count() == 6,
			"six village shadow lamps registered, got %d"
			% main.shadow_cull.lamp_count())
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
			if gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				if not ShadowCull.caster_shadow_wanted(gi.global_position - spot):
					far_casters += 1
					print("  far caster ", gi.get_class(), " ", gi.name, " pos=", gi.global_position,
							" parent=", gi.get_parent().name, " meta=", gi.get_meta_list())
				else:
					near_casters += 1
		check(far_casters == 0,
				"no static caster outside trapezoid at %s, got %d" % [spot, far_casters])
		check(near_casters >= 20,
				"near static casters still cast at %s, got %d" % [spot, near_casters])
		var lamps_on := 0
		for lamp_node in main.lamps:
			if lamp_node.shadow_enabled:
				lamps_on += 1
		check(lamps_on == 0,
				"no village lamp shadow renders at %s, got %d" % [spot, lamps_on])
	# Village control: every lamp disc is on screen, but the
	# wave-48 budget keeps shadows only on the three nearest.
	var village := Vector3(0.6, 0, 2.2)
	main.player.global_position = village
	main.shadow_cull.invalidate()
	main.shadow_cull.update(village)
	var village_on := 0
	for lamp_node in main.lamps:
		if lamp_node.shadow_enabled:
			village_on += 1
	check(village_on == ShadowCull.MAX_SHADOW_LAMPS,
			"nearest-lamp budget at village, got %d on" % village_on)
	var village_dists: Array = []
	for lamp_node in main.lamps:
		if lamp_node.shadow_caster_mask == ShadowCull.LAMP_CASTER_MASK:
			village_dists.append([lamp_node.global_position.distance_to(village),
					lamp_node.shadow_enabled])
	village_dists.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	check(village_dists.size() == 6,
			"six registered village lamps, got %d" % village_dists.size())
	check(village_dists[0][1] and village_dists[1][1] and village_dists[2][1]
			and not village_dists[3][1] and not village_dists[5][1],
			"village casting lamps are the three nearest")
	var masked := 0
	for lamp_node in main.lamps:
		if lamp_node.shadow_caster_mask == ShadowCull.LAMP_CASTER_MASK:
			masked += 1
	check(masked == 6,
			"all six village lamps exclude exempt casters, got %d" % masked)
	check(main.shadow_cull.exempt_total >= 100,
			"near-lamp exempt casters populated, got %d"
			% main.shadow_cull.exempt_total)
	print("shadow_range_cull_smoke: %d checks, %d failures (registry=%d exempt=%d)"
			% [checks, failures, main.shadow_cull.size(),
			main.shadow_cull.exempt_total])
	quit(1 if failures > 0 else 0)
