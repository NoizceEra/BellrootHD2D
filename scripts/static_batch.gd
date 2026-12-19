extends RefCounted
## Merges authored static boxes, cylinders, prisms and spheres that look the same into one mesh
## per material and 8 m map cell. Colliders are separate nodes and are not touched.
## A piece is left alone if code could find it again: named, grouped, carrying meta, hidden, or
## with a script or children. Cells stay small so culling and per-object light limits still work.
const CELL := 8.0
const MAX_SIZE := 14.0
static var _properties: Array[StringName] = []

static func merge(parent: Node, first := 0) -> void:
	var buckets := {}
	var prints := {}
	for child in parent.get_children().slice(first):
		if not _is_static(child):
			continue
		var piece := child as MeshInstance3D
		var material := piece.material_override as StandardMaterial3D
		var id := material.get_instance_id()
		if not prints.has(id):
			prints[id] = _fingerprint(material)
		var key := [prints[id], piece.cast_shadow, floori(piece.position.x / CELL), floori(piece.position.z / CELL)]
		if not buckets.has(key):
			buckets[key] = []
		buckets[key].append(piece)
	for pieces: Array in buckets.values():
		if pieces.size() > 1:
			_join(parent, pieces)
		else:
			# Draw-call ratchet (foundry 22:00): a singleton bucket (one
			# piece alone in its material/shadow/8 m cell) used to stay
			# unculled forever, drawing at any distance on the mainland
			# (incl. dense Orchard/Roots), in Lebellia/Cloudgrove and in
			# streamed regions/rooms — while merged cells cull at 58 m.
			# _is_static already guarantees the piece is an unnamed,
			# opaque primitive under MAX_SIZE, so it is never a far
			# backdrop; give it the merged-cell range in place. Position,
			# shadow mode and visuals inside the range are unchanged.
			# Merge calls are one-shot per build step (later calls slice
			# from an offset past these children), so the range cannot
			# block a later intended merge.
			var piece := pieces[0] as MeshInstance3D
			piece.visibility_range_end = 58.0
			piece.visibility_range_end_margin = 6.0

static func _is_static(node: Node) -> bool:
	if not node is MeshInstance3D or node.get_script() != null or node.get_child_count() > 0:
		return false
	var piece := node as MeshInstance3D
	if not str(piece.name).begins_with("@") or not piece.get_groups().is_empty() or not piece.get_meta_list().is_empty():
		return false
	var material := piece.material_override as StandardMaterial3D
	if not piece.visible or piece.visibility_range_end > 0.0 or material == null or material.next_pass != null:
		return false
	# Object-space effects would change once the vertices move into a shared mesh.
	if material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or material.normal_enabled \
			or material.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED or (material.uv1_triplanar and not material.uv1_world_triplanar):
		return false
	var mesh := piece.mesh as PrimitiveMesh
	if mesh == null or mesh.material != null:
		return false
	var s := piece.scale
	return is_equal_approx(s.x, s.y) and is_equal_approx(s.y, s.z) and s.x > 0.0 and mesh.get_aabb().size.length() * s.x < MAX_SIZE

static func _fingerprint(material: StandardMaterial3D) -> String:
	if _properties.is_empty():
		for p in material.get_property_list():
			if p.usage & PROPERTY_USAGE_STORAGE and not str(p.name).begins_with("resource_"):
				_properties.append(StringName(p.name))
	var values := PackedStringArray()
	for name in _properties:
		var value: Variant = material.get(name)
		values.append(str(value.get_instance_id()) if value is Object else var_to_str(value))
	return "|".join(values)

static func _join(parent: Node, pieces: Array) -> void:
	var centre := Vector3.ZERO
	for piece: MeshInstance3D in pieces:
		centre += piece.position
	centre /= pieces.size()
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for piece: MeshInstance3D in pieces:
		var arrays := (piece.mesh as PrimitiveMesh).get_mesh_arrays()
		var place := piece.transform
		place.origin -= centre
		var base := vertices.size()
		vertices.append_array(place * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array))
		normals.append_array(Transform3D(place.basis.orthonormalized()) * (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array))
		uvs.append_array(arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array)
		for index in arrays[Mesh.ARRAY_INDEX] as PackedInt32Array:
			indices.append(base + index)
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_TEX_UV] = uvs
	data[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	var merged := MeshInstance3D.new()
	merged.mesh = mesh
	merged.material_override = (pieces[0] as MeshInstance3D).material_override
	merged.cast_shadow = (pieces[0] as MeshInstance3D).cast_shadow
	# Draw-call ratchet (foundry 20:00): merged 8 m cells were the last
	# unculled placement family — every cell on the mainland / in Lebellia /
	# Cloudgrove / streamed rooms drew at any distance, while single-prop
	# placers range-cull at 58 m. Same range + fade margin as scenery
	# landmarks; pieces are <14 m in an 8 m cell, so nothing here is a
	# far backdrop. Guarded by tools/draw_call_cull_smoke.gd and
	# tools/draw_call_census.py.
	merged.visibility_range_end = 58.0
	merged.visibility_range_end_margin = 6.0
	merged.position = centre
	parent.add_child(merged)
	for piece: MeshInstance3D in pieces:
		parent.remove_child(piece)
		piece.queue_free()
