extends RefCounted
## Final Cloudgrove build step: folds loose, static primitive meshes (posts, planters, trim, rails...) into one mesh per
## material per 40 m chunk, so the district costs a few hundred draw calls fewer. Anything tagged, scripted, animated,
## shader-driven or with children stays untouched.
const CHUNK := 40.0
static var disabled := false

static func batch(world: Node3D, centre: Vector3) -> Dictionary:
	if disabled:
		return {"merged": 0, "batches": 0}
	var groups := {}
	var removed: Array = []
	var stack: Array = [world]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if not (n is MeshInstance3D) or n == world:
			continue
		var mi := n as MeshInstance3D
		if not _eligible(mi, world, centre):
			continue
		var mesh: Mesh = mi.mesh
		var xf: Transform3D = world.global_transform.affine_inverse() * mi.global_transform
		var mid: Vector3 = mi.global_position - centre
		var cx := floori(mid.x / CHUNK)
		var cz := floori(mid.z / CHUNK)
		var used := false
		for s in mesh.get_surface_count():
			var mat: Material = mi.get_active_material(s)
			if mat == null or mat is ShaderMaterial:
				continue
			var arrays: Array = mesh.surface_get_arrays(s)
			if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX] == null or arrays[Mesh.ARRAY_INDEX] == null:
				continue
			var flags := "%d%d" % [1 if arrays[Mesh.ARRAY_TEX_UV] != null else 0, 1 if arrays[Mesh.ARRAY_COLOR] != null else 0]
			var key := "%d|%d|%d|%d|%s" % [mat.get_instance_id(), cx, cz, mi.cast_shadow, flags]
			if not groups.has(key):
				groups[key] = {"mat": mat, "shadow": mi.cast_shadow, "uv": flags[0] == "1", "col": flags[1] == "1", "v": PackedVector3Array(), "n": PackedVector3Array(), "u": PackedVector2Array(), "c": PackedColorArray(), "i": PackedInt32Array()}
			var g: Dictionary = groups[key]
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var base: int = (g.v as PackedVector3Array).size()
			var nb: Basis = xf.basis.inverse().transposed()
			var vv: PackedVector3Array = g.v
			var nn: PackedVector3Array = g.n
			var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] if arrays[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
			for k in verts.size():
				vv.append(xf * verts[k])
				nn.append((nb * norms[k]).normalized() if norms.size() == verts.size() else Vector3.UP)
			# Packed arrays are copy-on-write: appends must be written
			# back to the group dict (u/c were not, so UV/colour prims
			# built invalid surfaces — placement 2026-12-21).
			var uu: PackedVector2Array = g.u
			if g.uv:
				uu.append_array(arrays[Mesh.ARRAY_TEX_UV])
			var cc: PackedColorArray = g.c
			if g.col:
				cc.append_array(arrays[Mesh.ARRAY_COLOR])
			var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var ii: PackedInt32Array = g.i
			for k in idx.size():
				ii.append(idx[k] + base)
			g.v = vv
			g.n = nn
			g.u = uu
			g.c = cc
			g.i = ii
			used = true
		if used:
			removed.append(mi)
	var made := 0
	for key in groups:
		var g: Dictionary = groups[key]
		# Draw-call ratchet (placement 2026-12-21): batch nodes sat at
		# the world origin with no range cull, so every 40 m chunk drew
		# from anywhere in the district. Recentring the node on the
		# cell AABB centre + 58 m/spread cull (CloudRim convention in
		# cloudgrove.gd) keeps every vertex's world transform identical;
		# far chunks stop paying the draw.
		var verts: PackedVector3Array = g.v
		var lo := verts[0]
		var hi := verts[0]
		for v in verts:
			lo = lo.min(v)
			hi = hi.max(v)
		var cell_centre := (lo + hi) * 0.5
		var spread := Vector2(hi.x - lo.x, hi.z - lo.z).length() * 0.5
		var local := PackedVector3Array()
		local.resize(verts.size())
		for k in verts.size():
			local[k] = verts[k] - cell_centre
		var arr: Array = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = local
		arr[Mesh.ARRAY_NORMAL] = g.n
		if g.uv:
			arr[Mesh.ARRAY_TEX_UV] = g.u
		if g.col:
			arr[Mesh.ARRAY_COLOR] = g.c
		arr[Mesh.ARRAY_INDEX] = g.i
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		am.surface_set_material(0, g.mat)
		var node := MeshInstance3D.new()
		node.name = "CloudgroveBatch"
		node.mesh = am
		node.cast_shadow = g.shadow
		node.position = cell_centre
		node.visibility_range_end = 58.0 + ceilf(spread)
		node.visibility_range_end_margin = 6.0
		world.add_child(node)
		made += 1
	for mi in removed:
		var par: Node = (mi as Node).get_parent()
		if par != null:
			par.remove_child(mi)
		(mi as Node).queue_free()
	return {"merged": removed.size(), "batches": made}

static func _eligible(mi: MeshInstance3D, world: Node3D, centre: Vector3) -> bool:
	if mi.mesh == null or mi.get_script() != null or mi.get_child_count() > 0 or mi.get_meta_list().size() > 0:
		return false
	if not mi.visible or mi.visibility_range_end > 0.0 or mi.visibility_range_begin > 0.0 or mi.layers != 1 or mi.transparency > 0.0:
		return false
	if mi.name.begins_with("Island") or mi.name.begins_with("Cloudgrove"):
		return false
	if not mi.get_groups().is_empty() or mi.material_override != null and mi.material_override is ShaderMaterial:
		return false
	var p: Vector3 = mi.global_position - centre
	if absf(p.x) > 330.0 or absf(p.z) > 70.0 or mi.global_position.y < -3.0:
		return false
	var a: Node = mi.get_parent()
	while a != null and a != world:
		if a.get_script() != null or a.get_meta_list().size() > 0 or not (a is Node3D):
			return false
		a = a.get_parent()
	return a == world
