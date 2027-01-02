extends SceneTree
## Test-only C04 Phase B1 constrained actual packed-world fixture.
## Nothing in the production game calls this script. It does not delay loading
## assets, split packs, alter travel or write game saves. The post-batch ownership
## audit is deliberately exact: unmatched or duplicated source surfaces do NOT
## authorize detaching any geometry.
const Biome := preload("res://scripts/biome.gd")
const Scenery := preload("res://scripts/scenery.gd")
const StaticBatch := preload("res://scripts/static_batch.gd")
const WorldStream := preload("res://scripts/world_stream.gd")

## Constrained real authored fixture: no Main, other regions, routes,
## actors, saves, final Lite clamp, shader rendering or full-world parity.
class FixtureHost extends Node3D:
	var scenery_builder: RefCounted
	var world_stream: RefCounted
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
var passed := 0
var failed := 0
var output := ""

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
		print("SECTOR_B1_PASS ", message)
	else:
		failed += 1
		printerr("SECTOR_B1_FAIL ", message)

func digest(value: Variant) -> String:
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(var_to_bytes(value))
	return hash.finish().hex_encode()

func _indexes(data: Array, count: int) -> PackedInt32Array:
	var indexes: Variant = data[Mesh.ARRAY_INDEX]
	if indexes != null and not indexes.is_empty():
		return indexes
	var result := PackedInt32Array()
	result.resize(count)
	for i in count:
		result[i] = i
	return result

## The production StaticBatch append step rebases the authored transform
## around the destination cell centre before transforming all source vertices.
## Check exact contiguous REAL vertex and index data, never just coincident
## AABBs, material IDs, cell coordinates or an approximate model-name match.
func _matches(original: Dictionary, object: Dictionary) -> Array:
	var src: Array = original.arrays
	var dst: Array = object.arrays
	var src_verts: PackedVector3Array = src[Mesh.ARRAY_VERTEX]
	var verts: PackedVector3Array = dst[Mesh.ARRAY_VERTEX]
	if src_verts.is_empty() or verts.size() < src_verts.size():
		return []
	var source_indexes := _indexes(src, src_verts.size())
	var indexes := _indexes(dst, verts.size())
	if indexes.size() < source_indexes.size() or source_indexes.is_empty():
		return []
	var target: Transform3D = object.transform
	var placement: Transform3D = original.transform
	var expected: PackedVector3Array
	# Unjoined original surfaces use their authored local transform unchanged.
	if placement == target:
		expected = src_verts
	elif target.basis == Basis.IDENTITY:
		placement.origin -= target.origin
		expected = placement * src_verts
	else:
		return []
	var matches: Array = []
	var cursor := 0
	while cursor <= verts.size() - expected.size():
		var vi := verts.find(expected[0], cursor)
		if vi < 0 or vi + expected.size() > verts.size():
			break
		cursor = vi + 1
		if verts.slice(vi, vi + expected.size()) != expected:
			continue
		var shifted := PackedInt32Array()
		shifted.resize(source_indexes.size())
		for i in source_indexes.size():
			shifted[i] = source_indexes[i] + vi
		var ic := 0
		while ic <= indexes.size() - shifted.size():
			var ii := indexes.find(shifted[0], ic)
			if ii < 0 or ii + shifted.size() > indexes.size():
				break
			ic = ii + 1
			if indexes.slice(ii, ii + shifted.size()) == shifted:
				matches.append([vi, vi + expected.size(), ii, ii + shifted.size()])
	return matches

func _covers_exactly(spans: Array, count: int, lo: int, hi: int) -> bool:
	var ordered := spans.duplicate()
	ordered.sort_custom(func(a: Array, b: Array) -> bool: return a[lo] < b[lo])
	var next := 0
	for span in ordered:
		if span[lo] != next or span[hi] <= span[lo]:
			return false
		next = span[hi]
	return next == count

func _surface_receipt(node: MeshInstance3D) -> Array:
	var data: Array = []
	for s in node.mesh.get_surface_count():
		data.append(digest(node.mesh.surface_get_arrays(s)))
	return [node.transform, node.name, node.visible, node.visibility_range_end,
		node.visibility_range_end_margin, node.cast_shadow,
		node.get_meta("kit_landmark_cell", 0), node.get_meta("join_spread", 0.0),
		node.get_aabb(), data]

func _physics_receipt(world: Node3D) -> String:
	var colliders: Array = []
	for body in world.find_children("*", "StaticBody3D", true, false):
		var shapes: Array = []
		for child in body.get_children():
			if child is CollisionShape3D:
				shapes.append([child.get_instance_id(), child.transform, child.disabled,
					child.shape.get_instance_id() if child.shape != null else 0])
		colliders.append([body.get_instance_id(), body.transform, body.collision_layer,
			body.collision_mask, shapes])
	var patches: Array = []
	for item in world.world_stream.records:
		patches.append([item.center, item.transforms, item.factory.get_bound_arguments(), item.shadows])
	var scenery: RefCounted = world.scenery_builder
	return digest([colliders, scenery.keep, scenery.keep_cells, scenery.rng.state, Biome.trees, patches])

## Conservative sphere/AABB guard in actual camera coordinates. All candidates
## are shadow-off. A camera is never allowed to cross a visible boundary with
## a detached mesh. Prototype only - callers are not wired into game travel.
func _far_from_camera(node: MeshInstance3D, camera_position: Vector3) -> bool:
	var box: AABB = node.transform * node.get_aabb()
	var closest := camera_position.clamp(box.position, box.end)
	var reach := node.visibility_range_end + node.visibility_range_end_margin + 2.0
	return reach > 2.0 and closest.distance_to(camera_position) > reach

## Atomic rehearsal: preflight retained exact node references before any tree
## edit; a deliberately unavailable destination returns false without changing
## any positions, physical state or existing visuals. Reuse original child
## order and geometry rather than cloning/rebaking mixed cells.
func _prepare_all(world: Node3D, parked: Array, blocked: bool) -> bool:
	if blocked:
		return false
	for item in parked:
		if not is_instance_valid(item.node) or item.node.get_parent() != null \
				or item.node.mesh == null or _surface_receipt(item.node) != item.receipt:
			return false
	parked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.child_index < b.child_index)
	for item in parked:
		world.add_child(item.node)
		world.move_child(item.node, item.child_index)
	return true

func _run() -> void:
	output = OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if not DirAccess.dir_exists_absolute(output) or "--world-url=off" not in OS.get_cmdline_user_args():
		printerr("SECTOR_B1_FAIL isolated evidence root and offline world required")
		quit(2)
		return
	root.size = Vector2i(1280, 720)
	var world := FixtureHost.new()
	root.add_child(world)
	var scenery := Scenery.new()
	world.scenery_builder = scenery
	world.world_stream = WorldStream.new()
	world.world_stream.setup(world)
	scenery.world = world
	scenery.rng.seed = 77
	for i in range(2, 7):
		scenery.call("_willowmere_batch%d" % i)
	var records: Array = scenery.reedmarsh_visual_records()
	check(records.size() == 60, "actual packed pilot registry 60 placements")
	var before_story := world.get_child_count()
	scenery.call("_willowmere_story")
	var story_nodes: Array = []
	for child in world.get_children().slice(before_story):
		if child is MeshInstance3D:
			story_nodes.append(child)
	check(story_nodes.size() == 11, "actual packed story set 11 nonpilot landmark meshes")
	check(not world.world_stream.records.is_empty(), "actual story flora registered in production WorldStream")
	var story_sources: Array = []
	for node: MeshInstance3D in story_nodes:
		for i in node.mesh.get_surface_count():
			var arrays := node.mesh.surface_get_arrays(i)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var box := AABB()
			for vi in verts.size():
				var pos: Vector3 = node.transform * verts[vi]
				box = AABB(pos, Vector3.ZERO) if vi == 0 else box.expand(pos)
			story_sources.append({"id": str(node.name), "surface": i,
				"transform": node.transform, "bounds": box, "arrays": arrays})
	var physics_pre_join := _physics_receipt(world)
	var registry_pre_join := digest(records)
	var before_visual_count := 0
	for child in world.get_children():
		if child is MeshInstance3D:
			before_visual_count += 1
	check(before_visual_count == 71, "actual 60 pilot plus 11 story visual nodes before join")
	StaticBatch.cull_unmerged(world, 0)
	var joined_count := StaticBatch.join_kit_landmarks(world, 0, false, 58.0, -1.0,
		"--lite" in OS.get_cmdline_user_args())
	StaticBatch.shadow_off_ground_hugging(world, 0)
	check(_physics_receipt(world) == physics_pre_join and digest(scenery.reedmarsh_visual_records()) == registry_pre_join,
		"actual cull/join/shadow pass preserves fixture colliders, keep, RNG, patch registry")
	var sector: AABB = scenery.reedmarsh_visual_bounds()
	var source: Array = []
	for record in records:
		var mesh: Mesh = scenery.meshes.get(record.id)
		check(mesh != null, record.id + " exact source mesh still resident")
		if mesh == null:
			continue
		for i in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(i)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var surface_bounds := AABB()
			for vi in verts.size():
				var pos: Vector3 = record.transform * verts[vi]
				surface_bounds = AABB(pos, Vector3.ZERO) if vi == 0 else surface_bounds.expand(pos)
			source.append({"id": record.id, "surface": i,
				"transform": record.transform, "bounds": surface_bounds, "arrays": arrays})
	# Positive/negative exact matching controls on one actual imported row,
	# including a foreign triangle appended to an otherwise exact batch.
	if not source.is_empty():
		var sample: Dictionary = source[0]
		var data: Array = sample.arrays.duplicate(true)
		var v: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var ids := _indexes(data, v.size())
		var expected := [0, v.size(), 0, ids.size()]
		check(_matches(sample, {"arrays": data, "transform": sample.transform}) == [expected],
			"actual imported source surface exact self-match control")
		var longer := data.duplicate(true)
		var foreign := v.duplicate()
		var base := v.size()
		foreign.append_array(PackedVector3Array([Vector3(810, 0, 810), Vector3(811, 0, 810), Vector3(810, 0, 811)]))
		var foreign_ids := ids.duplicate()
		foreign_ids.append_array(PackedInt32Array([base, base + 1, base + 2]))
		longer[Mesh.ARRAY_VERTEX] = foreign
		longer[Mesh.ARRAY_INDEX] = foreign_ids
		var matches := _matches(sample, {"arrays": longer, "transform": sample.transform})
		check(matches == [expected] and not _covers_exactly(matches, foreign.size(), 0, 1)
			and not _covers_exactly(matches, foreign_ids.size(), 2, 3),
			"foreign triangle prevents exact whole-batch ownership despite matching original source")
	var nodes := {}
	var surfaces: Array = []
	for node in world.get_children():
		if not node is MeshInstance3D or node.mesh == null or node.get_child_count() != 0:
			continue
		if not (node.transform * node.get_aabb()).grow(0.005).intersects(sector):
			continue
		var entry := {"node": node, "surfaces": [], "closed": true}
		for i in node.mesh.get_surface_count():
			var arrays: Array = node.mesh.surface_get_arrays(i)
			var v: Variant = arrays[Mesh.ARRAY_VERTEX]
			if v == null or v.is_empty():
				entry.closed = false
				continue
			var object := {"owner": node.get_instance_id(), "surface": i,
				"transform": node.transform, "bounds": node.transform * node.get_aabb(),
				"arrays": arrays, "spans": []}
			entry.surfaces.append(object)
			surfaces.append(object)
		nodes[node.get_instance_id()] = entry
	# Unique membership is a requirement, not an assumption. Even one missing
	# or multiply matched surface prevents eligibility for the entire pilot.
	var unclassified: Array = []
	var resolved := 0
	for original in source:
		var found: Array = []
		for object in surfaces:
			if not (object.bounds as AABB).grow(0.005).encloses(original.bounds):
				continue
			for span in _matches(original, object):
				found.append({"object": object, "span": span})
		if found.size() == 1:
			var match_info: Dictionary = found[0]
			match_info.object.spans.append(match_info.span)
			resolved += 1
		else:
			unclassified.append({"id": original.id, "surface": original.surface,
				"matches": found.size()})
	# Independently match actual story source arrays against final batch arrays.
	var story_resolved := 0
	var story_unclassified: Array = []
	var story_owners := {}
	for original in story_sources:
		var found_story: Array = []
		for object in surfaces:
			if not (object.bounds as AABB).grow(0.005).encloses(original.bounds):
				continue
			for span in _matches(original, object):
				found_story.append({"owner": object.owner, "surface": object.surface, "span": span})
		if found_story.size() == 1:
			story_resolved += 1
			var owner: int = found_story[0].owner
			story_owners[owner] = story_owners.get(owner, 0) + 1
		else:
			story_unclassified.append({"id": original.id, "surface": original.surface,
				"matches": found_story.size()})
	var mixed_story_owners := 0
	for owner in story_owners:
		for object in nodes[owner].surfaces:
			if not object.spans.is_empty():
				mixed_story_owners += 1
				break
	check(story_resolved + story_unclassified.size() == story_sources.size(),
		"all story source surfaces explicitly classified or rejected")
	var closed: Array = []
	var mixed: Array = []
	var untouched := 0
	for entry in nodes.values():
		var matched := 0
		var covered := 0
		for object in entry.surfaces:
			matched += object.spans.size()
			if object.spans.is_empty():
				entry.closed = false
				continue
			var v: PackedVector3Array = object.arrays[Mesh.ARRAY_VERTEX]
			var i := _indexes(object.arrays, v.size())
			if not _covers_exactly(object.spans, v.size(), 0, 1) \
					or not _covers_exactly(object.spans, i.size(), 2, 3):
				entry.closed = false
			for span in object.spans:
				covered += span[1] - span[0]
		if matched == 0:
			untouched += 1
			continue
		var node: MeshInstance3D = entry.node
		var receipt := {"node": str(node.name), "position": str(node.position),
			"bounds": str(node.transform * node.get_aabb()), "matched_surfaces": matched,
			"covered_vertices": covered, "joined_members": node.get_meta("kit_landmark_cell", 0)}
		if not entry.closed:
			mixed.append(receipt)
		elif unclassified.is_empty() \
				and story_unclassified.is_empty() and not story_owners.has(node.get_instance_id()) \
				and node.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF \
				and node.get_script() == null and node.get_groups().is_empty():
			closed.append({"node": node, "child_index": node.get_index(), "receipt": _surface_receipt(node)})
		else:
			mixed.append(receipt)
	check(resolved + unclassified.size() == source.size(), "all source surfaces explicitly classified or rejected")
	check((unclassified.is_empty() and story_unclassified.is_empty()) or closed.is_empty(), "unclassified pilot or story sources fail closed; no candidate")
	check(_covers_exactly([[0, 2, 0, 3], [2, 4, 3, 6]], 4, 0, 1),
		"adjacent exact coverage positive control")
	check(not _covers_exactly([[0, 2, 0, 3], [1, 4, 3, 6]], 4, 0, 1)
		and not _covers_exactly([[0, 2, 0, 3], [3, 4, 3, 6]], 4, 0, 1),
		"overlap and gap negative controls")
	var physics_before := _physics_receipt(world)
	var fixture_starter_position := Vector3(0, 0, 0)
	var original_order := world.get_children().map(func(n: Node): return n.get_instance_id())
	var camera_before := fixture_starter_position + Vector3(0, 9.5, 17.0)
	var parked: Array = []
	for item in closed:
		check(not story_owners.has(item.node.get_instance_id()), "closed candidate excludes every exact matched story owner")
		if _far_from_camera(item.node, camera_before):
			parked.append(item)
			world.remove_child(item.node)
	var closed_rows: Array = []
	for item in parked:
		closed_rows.append({"name": str(item.node.name), "child_index": item.child_index,
			"bounds": str(item.node.transform * item.node.get_aabb()),
			"joined_members": item.node.get_meta("kit_landmark_cell", 0)})
		check(item.node.get_parent() == null and _surface_receipt(item.node) == item.receipt,
			"offscreen visual retained exactly without attached render node " + str(item.node.name))
	var parked_order := world.get_children().map(func(n: Node): return n.get_instance_id())
	check(not _prepare_all(world, parked, true), "simulated unavailable destination fails preflight")
	check(world.get_children().map(func(n: Node): return n.get_instance_id()) == parked_order
		and _physics_receipt(world) == physics_before,
		"denied destination preserves scene order, fixture physical/registry/RNG state")
	var near := 0
	for item in parked:
		if not _far_from_camera(item.node, item.node.position + Vector3(0, 9.5, 17.0)):
			near += 1
	check(near == parked.size(), "all deferred cells required before close camera")
	check(_prepare_all(world, parked, false), "synchronous preflight restores exact retained visuals")
	for item in parked:
		check(item.node.get_parent() == world and _surface_receipt(item.node) == item.receipt,
			"destination visual exact original transform/mesh/range/shadow " + str(item.node.name))
	check(world.get_children().map(func(n: Node): return n.get_instance_id()) == original_order
		and _physics_receipt(world) == physics_before,
		"restored original child order and unchanged fixture colliders/keep/RNG/patches")
	var payload := {"lite": "--lite" in OS.get_cmdline_user_args(), "source_surfaces": source.size(),
		"resolved_surfaces": resolved, "unclassified": unclassified, "candidate_node_count": nodes.size(),
		"untouched_nodes": untouched, "mixed_or_rejected": mixed, "closed_nodes": closed.size(),
		"detached_at_starter": parked.size(), "detached_rows": closed_rows,
		"checks": passed, "failures": failed, "joined_count": joined_count, "story_source_surfaces": story_sources.size(), "story_resolved_surfaces": story_resolved, "story_unclassified": story_unclassified, "mixed_story_owners": mixed_story_owners, "fixture_physics_digest": physics_before, "fixture_registry_digest": registry_pre_join, "fixture_colliders": world.find_children("*", "StaticBody3D", true, false).size(), "fixture_keep_points": scenery.keep.size(), "fixture_patch_count": world.world_stream.records.size(), "fixture_rng_state": str(scenery.rng.state), "scope": "constrained actual packed fixture only; not Main, real route, renderer or full-world eligibility; no pack/runtime change"}
	var file := FileAccess.open(output.path_join("sector_b1_fixture_result.json"), FileAccess.WRITE)
	if file == null:
		printerr("SECTOR_B1_FAIL cannot write receipt")
		failed += 1
	else:
		file.store_string(JSON.stringify(payload, "\t"))
		file.close()
	world.queue_free()
	await process_frame
	print("SECTOR_B1_RESULT ", passed, " passes; ", failed, " failures; ",
		resolved, "/", source.size(), " exact surfaces; ", mixed.size(), " mixed/rejected; ",
		parked.size(), " detached/remounted")
	quit(1 if failed else 0)
