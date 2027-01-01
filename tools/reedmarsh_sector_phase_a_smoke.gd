extends SceneTree
## Phase-A Reedmarsh regression on both exact packed runtimes. A fixture uses
## real landmark GLB loading + a faithful Main._collider equivalent to expose
## pre-join interleaving; full mode builds the actual main.tscn and compares
## post-batch world geometry, collider order, RNG, keep/scatter + minimap trees.
## Test writes only to an explicitly isolated synthetic evidence directory.
const Scenery := preload("res://scripts/scenery.gd")
const Biome := preload("res://scripts/biome.gd")
const StaticBatch := preload("res://scripts/static_batch.gd")

class ColliderHost extends Node3D:
	func _collider(pos: Vector3, size: Vector3) -> StaticBody3D:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		cs.shape = shape
		body.add_child(cs)
		body.position = pos
		add_child(body)
		return body

var checks := 0
var failures := 0
var mode := ""
var out := ""

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if ok:
		print("SECTOR_PHASE_A_PASS ", label)
	else:
		failures += 1
		printerr("SECTOR_PHASE_A_FAIL ", label)

func digest(value: Variant) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(var_to_bytes(value))
	return ctx.finish().hex_encode()

func mesh_signature(mesh: Mesh) -> Array:
	var surfaces: Array = []
	for s in mesh.get_surface_count():
		var m := mesh.surface_get_material(s)
		var props: Array = []
		if m is BaseMaterial3D:
			props = [m.albedo_color, m.roughness, m.metallic, m.metallic_specular,
				m.emission_enabled, m.emission, m.emission_energy_multiplier,
				m.vertex_color_use_as_albedo, m.cull_mode, m.transparency,
				m.shading_mode, m.billboard_mode, m.disable_receive_shadows,
				m.albedo_texture.resource_path if m.albedo_texture != null else ""]
		elif m is ShaderMaterial:
			props = [m.shader.resource_path if m.shader != null else ""]
		surfaces.append([m.get_class() if m != null else "", props, digest(mesh.surface_get_arrays(s))])
	return [mesh.get_class(), mesh.get_aabb(), surfaces]

func visual_signature(mi: MeshInstance3D) -> Array:
	return [mi.transform, mi.visibility_range_end, mi.visibility_range_end_margin,
		mi.cast_shadow, mi.visible, mi.get_meta("kit_landmark_cell", 0), mesh_signature(mi.mesh)]

func collider_signature(body: StaticBody3D) -> Array:
	var shapes: Array = []
	for child in body.get_children():
		if not child is CollisionShape3D:
			continue
		var shape: Shape3D = child.shape
		var value: Variant = null
		if shape is BoxShape3D:
			value = shape.size
		elif shape is SphereShape3D:
			value = shape.radius
		elif shape is CapsuleShape3D or shape is CylinderShape3D:
			value = [shape.radius, shape.height]
		elif shape is ConcavePolygonShape3D:
			value = digest(shape.get_faces())
		elif shape is ConvexPolygonShape3D:
			value = digest(shape.points)
		elif shape is WorldBoundaryShape3D:
			value = shape.plane
		else:
			check(false, "unclassified actual collision shape " + (shape.get_class() if shape != null else "null"))
		shapes.append([child.transform, child.disabled, shape.get_class() if shape != null else "", value])
	return [body.transform, body.collision_layer, body.collision_mask, shapes]

func plans() -> Array:
	return [["willowmere_batch2", Scenery.WILLOWMERE_BATCH2_PLAN, 1.7],
		["willowmere_batch3", Scenery.WILLOWMERE_BATCH3_PLAN, 0.95],
		["willowmere_batch4", Scenery.WILLOWMERE_BATCH4_PLAN, 0.85],
		["willowmere_batch5", Scenery.WILLOWMERE_BATCH5_PLAN, 0.95],
		["willowmere_batch6", Scenery.WILLOWMERE_BATCH6_PLAN, 0.95]]

## Derive the original physical and visual ordering directly from authored
## row constants and the actual pre-join scene. Compare candidate records to
## the real mesh properties, independent of the new registry implementation.
func expected_fixture(host: Node3D, scenery: RefCounted) -> Dictionary:
	var records: Array = []
	var expected_keep: Array[Vector3] = []
	var visuals: Array = []
	var collisions: Array = []
	var order: Array = []
	var child_index := 0
	var ids := {}
	var union := AABB()
	for plan in plans():
		for row in plan[1]:
			var id: String = plan[0] + "/" + row[0]
			var at := Vector3(row[1], 0, row[2])
			var block: float = row[5]
			var mi := host.get_child(child_index) as MeshInstance3D
			child_index += 1
			check(mi != null, id + " actual leading visual")
			if mi == null:
				return {}
			check(not ids.has(id), id + " unique")
			ids[id] = true
			check(mi.position == at and mi.scale.is_equal_approx(Vector3.ONE * float(row[3])) and is_equal_approx(mi.rotation.y, float(row[4])), id + " actual authored transform")
			check(mi.mesh != null and mi.mesh.get_surface_count() > 0, id + " original GLB surfaces")
			check(mi.get_meta_list().is_empty() and mi.visibility_range_end == 58.0 and mi.visibility_range_end_margin == 6.0 and mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, id + " original join eligibility")
			order.append(["mesh", id])
			visuals.append(visual_signature(mi))
			var effects: Array = []
			if block > 0.0:
				effects.append({"kind": "collider", "at": at + Vector3(0, 0.5, 0), "size": Vector3(block, 1, block)})
				effects.append({"kind": "keep", "at": at, "size": Vector3.ZERO})
			effects.append({"kind": "keep", "at": at, "size": Vector3.ZERO})
			if block < 0.0:
				for side in [-1.0, 1.0]:
					effects.append({"kind": "collider", "at": at + Vector3(side * plan[2], 0.5, 0), "size": Vector3(0.6, 1, 0.9)})
			for effect in effects:
				if effect.kind == "collider":
					var body := host.get_child(child_index) as StaticBody3D
					child_index += 1
					check(body != null and body.position == effect.at and (body.get_child(0).shape as BoxShape3D).size == effect.size, id + " ordered exact collider")
					if body == null:
						return {}
					collisions.append(collider_signature(body))
					order.append(["collider", effect.at, effect.size])
				else:
					expected_keep.append(effect.at)
			var local_bounds := mi.mesh.get_aabb()
			var bounds := mi.transform * local_bounds
			union = bounds if records.is_empty() else union.merge(bounds)
			records.append({"id": id, "path": "res://art/models/%s.glb" % id,
				"at": at, "scale": float(row[3]), "yaw": float(row[4]), "transform": mi.transform,
				"local_bounds": local_bounds, "bounds": bounds,
				"visibility_range_end": mi.visibility_range_end, "visibility_range_end_margin": mi.visibility_range_end_margin,
				"cast_shadow": mi.cast_shadow, "effects": effects})
	check(records.size() == 60 and child_index == host.get_child_count(), "60 exact placements and no unexpected nodes")
	check(scenery.keep == expected_keep, "exact ordered keep duplicates")
	if scenery.has_method("reedmarsh_visual_records"):
		var actual: Array = scenery.reedmarsh_visual_records()
		check(actual.is_read_only(), "registry public snapshot immutable")
		check(actual == records, "registry exact actual authored transform, AABB, physical order")
		check(scenery.reedmarsh_visual_bounds() == union, "registry union equals exact actual mesh bounds")
		for record in actual:
			check(record.is_read_only() and record.effects.is_read_only(), record.id + " immutable record and effects")
			for e in record.effects:
				check(e.is_read_only(), record.id + " immutable effect")
	return {"visuals": digest(visuals), "collisions": digest(collisions), "order": digest(order),
		"keeps": digest(expected_keep), "records": digest(records), "bounds": str(union),
		"visual_count": visuals.size(), "collision_count": collisions.size(), "keep_count": expected_keep.size()}

## Actual PhysicsServer query after one registration frame: every authored
## solid point has its own live collision shape and every authored open/arch
## centre is traversable at player height (feet remain separate).
func _collision_probe(host: Node3D) -> Dictionary:
	await physics_frame
	await process_frame
	await physics_frame
	var space := host.get_world_3d().direct_space_state
	var hit_count := 0
	var open_count := 0
	var q := PhysicsShapeQueryParameters3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.12
	q.shape = sphere
	q.collide_with_bodies = true
	q.collide_with_areas = false
	for n in host.get_children():
		if n is StaticBody3D:
			q.transform = Transform3D(Basis.IDENTITY, n.global_position)
			var hits := space.intersect_shape(q)
			var own := false
			for h in hits:
				if h.collider == n:
					own = true
			check(own, "actual solid collision at " + str(n.position))
			hit_count += int(own)
	for plan in plans():
		for row in plan[1]:
			if float(row[5]) <= 0.0:
				var at := Vector3(row[1], 0.5, row[2])
				q.transform = Transform3D(Basis.IDENTITY, at)
				var clear := space.intersect_shape(q).is_empty()
				check(clear, "actual open dressing/arch centre " + str(row[0]))
				open_count += int(clear)
	return {"solid_hits": hit_count, "clear_centres": open_count}

func _render_fixture(host: Node3D, filename: String) -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("1a241c")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("e8e4d8")
	e.ambient_light_energy = 0.95
	env.environment = e
	host.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	sun.light_energy = 1.1
	host.add_child(sun)
	var ground := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(62, 0.2, 52)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("5c7a44")
	mesh.material = mat
	ground.mesh = mesh
	ground.position = Vector3(140, -0.11, -25)
	host.add_child(ground)
	var cam := Camera3D.new()
	cam.position = Vector3(140, 43, 16)
	cam.look_at_from_position(cam.position, Vector3(140, 0, -25), Vector3.UP)
	cam.fov = 50
	host.add_child(cam)
	cam.current = true
	for n in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(not img.is_empty() and img.save_png(out.path_join(filename)) == OK, "actual rendered pixels " + filename)
	# Close view quadrants avoid the authored 58+6 range cull leaving later
	# model rows outside the first overview. Identical real rendering inputs.
	for i in range(4):
		var target := Vector3(126.0 if i % 2 == 0 else 154.0, 0, -38.0 if i < 2 else -12.0)
		cam.look_at_from_position(target + Vector3(0, 25, 28), target, Vector3.UP)
		for n in range(8):
			await process_frame
		await RenderingServer.frame_post_draw
		img = root.get_texture().get_image()
		var name := "reedmarsh_view_%d.png" % i
		check(not img.is_empty() and img.save_png(out.path_join(name)) == OK, "actual rendered pixels " + name)

func fixture() -> Dictionary:
	var host := ColliderHost.new()
	root.add_child(host)
	var scenery := Scenery.new()
	scenery.world = host
	var snapshot: Array = []
	if scenery.has_method("reedmarsh_visual_records"):
		check(scenery.reedmarsh_visual_records().is_empty() and scenery.reedmarsh_visual_bounds() == AABB(), "fresh registry empty; no resource or state side effects")
	for i in range(2, 7):
		scenery.call("_willowmere_batch%d" % i)
		if i == 2 and scenery.has_method("reedmarsh_visual_records"):
			snapshot = scenery.reedmarsh_visual_records()
	if scenery.has_method("reedmarsh_visual_records"):
		check(snapshot.size() == 12 and scenery.reedmarsh_visual_records().size() == 60, "earlier immutable snapshot not mutated by later registration")
	var payload := expected_fixture(host, scenery)
	payload["actual_collision_probe"] = await _collision_probe(host)
	var joined := StaticBatch.join_kit_landmarks(host, 0, false, 58.0, -1.0, "--lite" in OS.get_cmdline_user_args())
	var after: Array = []
	for n in host.get_children():
		if n is MeshInstance3D:
			after.append(visual_signature(n))
	payload["join_count"] = joined
	payload["joined_visual_count"] = after.size()
	payload["joined_visuals"] = digest(after)
	if mode == "render":
		await _render_fixture(host, "reedmarsh_kit_join.png")
	host.queue_free()
	return payload

func full_world() -> Dictionary:
	var world: Node3D = load("res://main.tscn").instantiate()
	root.add_child(world)
	# Snapshot actual startup immediately, before time-dependent actors tick.
	var scenery: RefCounted = world.scenery_builder
	var colliders: Array = []
	var patch_records: Array = []
	var region_meshes: Array = []
	for body in world.find_children("*", "StaticBody3D", true, false):
		colliders.append(collider_signature(body))
	for r in world.world_stream.records:
		patch_records.append([r.center, r.transforms, r.factory.get_bound_arguments(), r.shadows])
	# Actual post-startup assembled kit meshes intersecting Reedmarsh. Ignore
	# non-static actors/weather and restrict the material/mesh readback scope.
	var rect := AABB(Vector3(110, -5, -50), Vector3(60, 25, 50))
	for n in world.get_children():
		if n is MeshInstance3D and n.mesh != null and n.has_meta("kit_landmark_cell") and rect.intersects(n.global_transform * n.get_aabb()):
			region_meshes.append(visual_signature(n))
	check(not colliders.is_empty() and not patch_records.is_empty() and not region_meshes.is_empty(), "actual full main scenery/collider/patch batch built")
	check(world.game != null and world.player != null, "real main scene game and player ready")
	if scenery.has_method("reedmarsh_visual_records"):
		check(scenery.reedmarsh_visual_records().size() == 60, "normal main startup registers one 60-entry sector")
	var payload := {"collider_count": colliders.size(), "colliders": digest(colliders),
		"keep_count": scenery.keep.size(), "keeps": digest(scenery.keep), "keep_cells": digest(scenery.keep_cells),
		"scenery_rng": str(scenery.rng.state), "patch_count": patch_records.size(), "patches": digest(patch_records),
		"tree_count": Biome.trees.size(), "minimap_trees": digest(Biome.trees),
		"region_batch_count": region_meshes.size(), "region_batch_digest": digest(region_meshes),
		"resident_mesh_count": scenery.meshes.size(), "resident_mesh_ids": digest(scenery.meshes.keys())}
	world.queue_free()
	return payload

func _run() -> void:
	out = OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	mode = OS.get_environment("BELLROOT_SECTOR_QA_MODE")
	if not DirAccess.dir_exists_absolute(out) or "--world-url=off" not in OS.get_cmdline_user_args() or mode not in ["fixture", "render", "full"]:
		printerr("SECTOR_PHASE_A_FAIL isolated evidence root, known mode and offline world required")
		quit(2)
		return
	root.size = Vector2i(1280, 720)
	var payload: Dictionary = {}
	if mode == "full":
		payload = full_world()
	else:
		payload = await fixture()
	check(not payload.is_empty(), "nonempty deterministic receipt")
	var file := FileAccess.open(out.path_join("sector_result.json"), FileAccess.WRITE)
	check(file != null, "receipt opened")
	if file != null:
		file.store_string(JSON.stringify({"mode": mode, "lite": "--lite" in OS.get_cmdline_user_args(), "checks": checks, "failures": failures, "payload": payload}, "\t"))
		file.close()
	await process_frame
	print("SECTOR_PHASE_A_RESULT ", checks, " checks failures: ", failures)
	quit(1 if failures else 0)
