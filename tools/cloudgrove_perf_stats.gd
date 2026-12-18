extends SceneTree
## Counts Cloudgrove scene nodes and draw calls so batching work can be measured:
##   godot --path . --resolution 1280x720 --script res://tools/cloudgrove_perf_stats.gd
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	root.size = Vector2i(1280, 720)
	if "--nobatch" in OS.get_cmdline_user_args():
		load("res://scripts/cloudgrove_batch.gd").disabled = true
	var w: Node = load("res://main.tscn").instantiate()
	root.add_child(w)
	var g: Node = w.game
	g.save_path = "user://perf_stats.json"
	g.new_game("bellstaff")
	if w.arrival != null:
		w.arrival.elapsed = 999.0
		w.arrival._process(0.01)
	var cg = load("res://scripts/cloudgrove.gd")
	var spots := {"academy": Vector3(120, 0, 22), "market": Vector3(40, 0, 10), "aerie": Vector3(234, 0, 20)}
	for k in spots:
		g.player.global_position = cg.CENTRE + spots[k]
		await create_timer(7.0).timeout
		var calls: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		var prims: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		print("PERF ", k, " draw_calls=", calls, " prims=", prims, " fps=", Engine.get_frames_per_second())
	var meshes := 0
	var multi := 0
	var by_mat := {}
	var by_kind := {}
	var tri_rows: Array = []
	var stack: Array = [w]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if n is MultiMeshInstance3D:
			multi += 1
			var mm: MultiMesh = (n as MultiMeshInstance3D).multimesh
			if mm != null and mm.mesh != null:
				var mt: int = _tris(mm.mesh) * mm.visible_instance_count if mm.visible_instance_count >= 0 else _tris(mm.mesh) * mm.instance_count
				var mk: String = "MM %s x%d (%d tris each) %s" % [mm.mesh.get_class(), mm.instance_count, _tris(mm.mesh), (n as MultiMeshInstance3D).name]
				tri_rows.append([mt, mk])
		elif n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var mi := n as MeshInstance3D
			var p: Vector3 = mi.global_position - cg.CENTRE
			if absf(p.x) > 330 or absf(p.z) > 70 or mi.global_position.y < -3.0:
				continue
			meshes += 1
			tri_rows.append([_tris(mi.mesh), "MI " + mi.mesh.get_class() + " " + str(mi.name).left(24)])
			var par: Node = mi.get_parent()
			var kind: String = mi.mesh.get_class() + " parent=" + par.get_class() + (" tagged" if par.get_meta_list().size() > 0 or mi.get_meta_list().size() > 0 else "") + (" script" if par.get_script() != null or mi.get_script() != null else "") + (" vr" if mi.visibility_range_end > 0.0 else "") + (" kids" if mi.get_child_count() > 0 else "")
			by_kind[kind] = int(by_kind.get(kind, 0)) + 1
			var mat: Material = mi.get_active_material(0)
			var key: String = mat.resource_path if mat != null and mat.resource_path != "" else (mat.get_class() + ":" + str(mat.get_instance_id() % 100000) if mat != null else "none")
			by_mat[key] = int(by_mat.get(key, 0)) + 1
	var keys := by_mat.keys()
	keys.sort_custom(func(a, b): return by_mat[a] > by_mat[b])
	print("PERF meshes=", meshes, " multimeshes=", multi, " materials=", by_mat.size())
	for k in keys.slice(0, 12):
		print("PERF mat ", by_mat[k], " ", k)
	var kk := by_kind.keys()
	kk.sort_custom(func(a, b): return by_kind[a] > by_kind[b])
	for k in kk.slice(0, 14):
		print("PERF kind ", by_kind[k], " ", k)
	tri_rows.sort_custom(func(a, b): return a[0] > b[0])
	var total := 0
	for r in tri_rows:
		total += r[0]
	print("PERF total_tris=", total)
	for r in tri_rows.slice(0, 22):
		print("PERF tri ", r[0], " ", r[1])
	quit()

func _tris(m: Mesh) -> int:
	var t := 0
	for s in m.get_surface_count():
		var a: Array = m.surface_get_arrays(s)
		if a.size() > Mesh.ARRAY_INDEX and a[Mesh.ARRAY_INDEX] != null:
			t += (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		elif a.size() > 0 and a[Mesh.ARRAY_VERTEX] != null:
			t += (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return t
